extends SceneTree
## Godot --headless --path game --script <absolute>/tools/qa_chance.gd -- <isolated output>
## Campaigns verify competitor development. Decisions use a free-play save
## with a known seed and real purchases, construction, settlement and reload.

var directory: String
var passed: Array[String] = []
var failed: Array[String] = []
var metrics := {}
var rendered := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or args[0].is_empty():
		printerr("An isolated output directory is required.")
		quit(1)
		return
	directory = args[0].path_join("run-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		quit(1)
		return
	_run.call_deferred()


func _check(ok: bool, label: String) -> bool:
	(passed if ok else failed).append(label)
	if not ok:
		printerr("FAIL: ", label)
	return ok


func _run() -> void:
	for world in GameState.WORLDS:
		_check(_calendar(world), world + " seeded schedule and bounded lots")
		_check(_models(world), world + " new recipes and unchanged rival price segments")
		for choice in ["share", "guard", ""]:
			_check(_campaign(world, choice), world + " launch " + choice)
		for id in ["lot", "wedding", "mage", "storm"]:
			for choice in ChanceRules.CHOICES[id] + [""]:
				_check(_route(world, id, choice), world + " " + id + " " + choice)
		_check(_route(world, "lot", "nails", "weekly"), world + " market purchase")
		_check(_limits(world), world + " safeguards and migration")
		await _view(world)
	_check(rendered == 10, "All five encounters rendered in both worlds")
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify({"passed": passed, "failed": failed, "metrics": metrics}, "\t"))
	file.close()
	print("CHANCE QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _calendar(world: String) -> bool:
	var schedules := {}
	for initial in 12:
		var storms := []
		var blocks := {}
		var dates := []
		for day in range(1, 366):
			var event := ChanceRules._schedule(initial, world, day)
			if event.is_empty():
				continue
			if day < 5 or event != ChanceRules._schedule(initial, world, day) or day in FestivalRules.DAYS \
					or day % 28 == 8 or RivalRules._visitor(initial, world, day) >= 0:
				return false
			var key := "%d/%s" % [floori((day - 1) / 28.0), event.id]
			if blocks.has(key):
				return false
			blocks[key] = day
			dates.append(day)
			if event.id == "storm":
				storms.append(day)
		if storms.size() != FestivalRules.DAYS.size():
			return false
		for i in storms.size():
			if FestivalRules.DAYS[i] - storms[i] not in [1, 2]:
				return false
		schedules[str(dates)] = true
	return schedules.size() > 1


func _models(world: String) -> bool:
	for recipe in GameCatalog.RECIPES:
		for index in 2:
			var state := GameState.new()
			var local: Dictionary = state.data.worlds[world]
			local.day = 8 + 28 * index
			var row := [world, local.day - 1, "shop", 0, 0, 0, 0, 0, 0, [[recipe + ":wood,nails", 100, 4]]]
			state.data.ledger.entries.append(row)
			RivalRules.develop(state, world)
			if not local.chance.study.is_empty():
				return false
			row.back()[0][LedgerRules.UNITS] = 5
			RivalRules.develop(state, world)
			if local.chance.study.get("recipe_id") != recipe:
				return false
			local.day += 7
			RivalRules.develop(state, world)
			local.day += 1
			var design := RivalRules.preview(state, world, index)
			if design.get("recipe_id") != recipe or not GameCatalog.materials_match(recipe, design.material_ids) \
					or TradeRules.quality(design.material_ids, 1) != (10 if index == 0 else 30):
				return false
			for category in GameCatalog.MARKET:
				var current := MarketRules.competitors(world, category, state)
				var base := MarketRules.competitors(world, category)
				if category == GameCatalog.RECIPES[recipe].category:
					if current[index].recipe_id != recipe or current[index].get("model_name", "").is_empty():
						return false
					current[index].recipe_id = base[index].recipe_id
					current[index].erase("model_name")
				if current != base:
					return false
	return true


func _enter(s: GameSession, world: String, place: String = "shop") -> bool:
	return s.choose_world(world) and s.visit(place)


func _next(s: GameSession) -> bool:
	return s.end_round() and s.finish_event() and s.next_round()


func _open(state: GameState, label: String) -> GameSession:
	var service := SaveService.new(directory.path_join(label))
	var s := GameSession.new(service)
	s.save_failed.connect(func(message: String): printerr(message))
	if not service.save_game(state).is_empty() or not s.continue_game().is_empty():
		return null
	return s


func _campaign(world: String, choice: String) -> bool:
	var tag := world + "-copy-" + choice
	var state := InheritanceRules.start("normal")
	state.data.event_seed = 777
	var s := _open(state, tag)
	if s == null or not s.read_letter():
		return false
	var price := 2000 if world == "real" else 1500
	var materials := ["pine", "real_iron_nails"] if world == "real" else ["spruce", "fantasy_iron_nails"]
	var launch := 8 + int(RivalRules.LAUNCH[choice])
	var visited := false
	for day in range(1, launch):
		if not _enter(s, world):
			return false
		if day == 1 and not s.exhibit("p000001" if world == "real" else "p000002", 0, price):
			return false
		if day == 2 and not (s.craft("kitchen_chair", materials) and s.exhibit(s.state.data.inventory.prototype_ids.back(), 0, price)):
			return false
		var scene := ChanceRules.encounter(s.state, world)
		if scene.get("id") == "copy":
			if not _check(not visited and day in [10, 11, 12, 13] and scene.story.contains("Küchenstuhl"), tag + " observed product"):
				return false
			visited = true
			if not choice.is_empty() and not s.answer_chance(choice):
				return false
		if MarketRules.competitors(world, "chairs", s.state)[0].has("model_name") or not _next(s):
			return false
		if day == 8 and not _check(s.state.data.worlds[world].chance.study.get("start") == 8, tag + " delayed debut"):
			return false
		if day == 9:
			var plans: Dictionary = s.state.data.worlds[world].chance.duplicate(true)
			if not _enter(s, InheritanceRules.other(world), "library") or not _next(s) or s.state.data.worlds[world].chance != plans:
				return false
		if not s.continue_game().is_empty():
			return false
	var model: Dictionary = MarketRules.competitors(world, "chairs", s.state)[0]
	metrics[tag] = {"day": launch, "model": model.get("model_name", "")}
	return visited and model.has("model_name") and model.model_name.ends_with(" Duo") == (choice == "share") \
		and s.state.data.worlds[world].rivals.relations[0] == int(choice == "share")


func _date(world: String, id: String, market: bool = false) -> Dictionary:
	for initial in 512:
		for day in range(5, 28):
			if (not market or day == 7) and ChanceRules._schedule(initial, world, day).get("id") == id:
				return {"day": day, "seed": initial}
	return {}


func _prepare(s: GameSession, world: String, choice: String) -> bool:
	var real := world == "real"
	if choice == "sample":
		return _enter(s, InheritanceRules.other(world), "sawmill") and s.buy_material("spruce" if real else "pine", 1) and _next(s)
	if choice == "cover":
		return _enter(s, world, "tailor") and s.buy_material(ChanceRules.CLOTH[world], 1) and _next(s)
	if choice not in ["chair", "chest"]:
		return true
	var recipe := "wooden_chest" if choice == "chest" else "kitchen_chair"
	var wood := "pine" if real else "spruce"
	var nails := "real_iron_nails" if real else "fantasy_iron_nails"
	if choice == "chest" and not (_enter(s, world, "library") and s.buy_recipe(recipe) and _next(s)):
		return false
	return _enter(s, world, "sawmill") and s.buy_material(wood, 1) and _next(s) \
		and _enter(s, world, "smith") and s.buy_material(nails, 1) and _next(s) \
		and _enter(s, world) and s.craft(recipe, [wood, nails]) and _next(s)


func _route(world: String, id: String, choice: String, place: String = "shop") -> bool:
	var tag := "-".join([world, id, choice, place])
	var target := _date(world, id, place == "weekly")
	if target.is_empty():
		return false
	var state := GameState.new()
	state.data.event_seed = target.seed
	var s := _open(state, tag)
	if s == null or not _prepare(s, world, choice):
		return false
	while s.state.data.worlds[world].day < target.day:
		if not _enter(s, world, "library") or s.answer_chance(choice) or not _next(s):
			return false
	var scene := ChanceRules.encounter(s.state, world)
	if not _check(scene.get("id") == id and s.continue_game().is_empty() and _enter(s, world, place) \
			and ChanceRules.encounter(s.state, world) == scene, tag + " preview and reload"):
		return false
	var before := s.state.data.duplicate(true)
	if s.answer_chance("bogus") or before != s.state.data:
		return false
	var money: Dictionary = before.money.duplicate()
	var cost := 0
	if not choice.is_empty():
		if not _check(s.answer_chance(choice) and not s.answer_chance(choice), tag + " single decision"):
			return false
		var answer := ChanceRules.encounter(s.state, world)
		if answer.choice != choice or answer.reply.is_empty() or not answer.options.is_empty():
			return false
		if choice in ["wood", "nails"]:
			cost = 375 if world == "real" and choice == "wood" else (450 if world == "real" else (300 if choice == "wood" else 750))
			money[GameCatalog.currency(world)] -= cost
			if answer.cost != cost or s.state.data.inventory.materials.get(ChanceRules._material(world, choice)) != 1:
				return false
		if choice in ["chair", "chest", "sample", "cover"] and s.state.data.inventory != {"prototype_ids": [], "materials": {}}:
			return false
	if not _next(s) or not s.continue_game().is_empty():
		return false
	var report: Dictionary = s.state.data.last_summary
	var memory := ChanceRules.recollection(s.state, world, scene.index)
	if not _check(report.has("chance") == (choice != "") and memory.is_empty() == choice.is_empty() \
			and s.state.data.money == money and s.state.data.ledger.entries.back()[LedgerRules.PURCHASES] == cost \
			and s.state.data.worlds[InheritanceRules.other(world)].chance == ChanceRules.initial(), tag + " money, memory and ledger"):
		return false
	if cost:
		var bad := report.duplicate(true)
		bad.transactions[0].amount += 1
		bad.chance.cost += 1
		if ChanceRules.valid_report(bad, target.seed):
			return false
		bad = report.duplicate(true)
		bad.transactions.append(bad.transactions[0])
		if ChanceRules.valid_report(bad, target.seed):
			return false
		bad = report.duplicate(true)
		bad.erase("chance")
		if ChanceRules.valid_report(bad, target.seed):
			return false
	metrics[tag] = {"day": target.day, "seed": target.seed, "cost": cost}
	return true


func _limits(world: String) -> bool:
	var state := GameState.new()
	var local: Dictionary = state.data.worlds[world]
	for test in [["lot", "wood"], ["wedding", "chair"], ["mage", "sample"], ["storm", "cover"]]:
		var event := _date(world, test[0])
		local.day = event.day
		state.data.event_seed = event.seed
		state.data.money[GameCatalog.currency(world)] = 0
		var before := state.data.duplicate(true)
		if ChanceRules.answer(state, world, test[1]) or state.data != before:
			return false
	for broken in [{}, null, {"models": [], "memories": []}, {"day": 7, "id": "copy", "choice": "steal"}]:
		var detached := local.duplicate(true)
		detached.chance.memories[0] = broken
		if not broken == {} and ChanceRules.validate(detached, world, state.data.event_seed).is_empty():
			return false
	var legacy := GameState.new().data
	legacy.format_version = 11
	for city in legacy.worlds.values():
		city.erase("chance")
		city.erase("festival")
	var decoded := GameState.decode(legacy)
	return decoded.state != null and decoded.state.data.worlds[world].chance == ChanceRules.initial()


func _view(world: String) -> void:
	for id in ["wedding", "mage", "lot", "storm", "copy"]:
		var view := TradeView.new()
		view.state = GameState.new()
		view.world_id = world
		view.location_id = "shop"
		var target := _date(world, id)
		view.state.data.event_seed = target.seed
		view.state.data.worlds[world].day = target.day
		if id == "copy":
			view.state.data.worlds[world].chance.study = {"start": 8, "recipe_id": "rocking_chair", "choice": ""}
		var page := VBoxContainer.new()
		page.theme = load("res://ui/shop_theme.tres")
		page.size = Vector2(620, 600)
		root.add_child(page)
		view._body = UiHelpers.column(page)
		RivalView.show_rivals(view)
		await process_frame
		await process_frame
		var choice: String = ChanceRules.CHOICES[id].back()
		var button := page.find_child("ChanceChoice_" + choice, true, false) as Button
		var actions := []
		view.command_requested.connect(func(action: String, args: Array): actions.append([action, args]))
		if button != null:
			button.pressed.emit()
		_check(button != null and not button.disabled and actions == [["answer_chance", [choice]]] \
			and page.get_combined_minimum_size().x <= 620, world + " " + id + " accessible action at 620 px")
		if id == "copy":
			_check(page.find_child("RivalDesignArt_0", true, false) != null, world + " visible development preview")
		rendered += 1
		page.free()
		view.free()
