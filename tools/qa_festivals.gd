extends SceneTree
## Godot --headless --path game --script <absolute>/tools/qa_festivals.gd -- <isolated output>
var checks := 0
var failures: Array[String] = []
var directory: String

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not args[0].is_absolute_path():
		quit(1)
		return
	directory = args[0].path_join("run-%s-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(directory)
	_run.call_deferred()


func _check(ok: bool, label: String) -> bool:
	if not ok:
		printerr("FAIL: ", label)
		failures.append(label)
	else:
		checks += 1
	return ok


func _run() -> void:
	var dates := []
	for day in range(1, 366):
		if FestivalRules.scheduled(day) >= 0:
			dates.append(day)
	_check(dates == [28, 119, 210, 301], "All dates in the campaign")
	for world in GameState.WORLDS:
		for season in 4:
			_check(_contest(world, season), world + " contest " + str(season))
	_check(_rejection(), "Missed theme, no reward")
	_check(_repeat(), "Next prize when first plan already known")
	var report := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	report.store_string(JSON.stringify({"passed": checks, "failed": failures}))
	report.close()
	print("FESTIVAL QA: %d passed, %d failed" % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)


func _finish(s: GameSession) -> bool:
	return s.end_round() and s.finish_event() and s.next_round() and s.continue_game().is_empty()


func _session(world: String, season: int, winning := true, first_known := false) -> GameSession:
	var id := "fair-%s-%d-%s-%s" % [world, season, str(winning), str(first_known)]
	var s := GameSession.new(SaveService.new(directory.path_join(id)))
	var f := InheritanceRules.start("normal")
	f.data.inheritance.letter_read = true
	f.data.event_seed = 106
	var local: Dictionary = f.data.worlds[world]
	var day: int = FestivalRules.DAYS[season]
	local.day = day - 15
	_check(FestivalRules.upcoming(f, world) == 0, "Outside announcement window " + id)
	local.day += 1
	_check(FestivalRules.upcoming(f, world) == day and FestivalRules.upcoming(f, InheritanceRules.other(world)) == 0,
			"Only current world's calendar " + id)
	local.day = day - 1
	if first_known:
		f.data.recipes.append("desk")
	f.data.skills.carpentry = 10 if winning else 1
	var recipe: String = FestivalRules.THEMES[season][1][0] if winning else "kitchen_chair"
	if not recipe in f.data.recipes:
		f.data.recipes.append(recipe)
	var stock: Dictionary = f.data.inventory.materials
	var materials := ["pine", "real_iron_nails"]
	if winning:
		var favorite: String = FestivalRules.PICKS[world][season]
		materials = [favorite, "mithril" if world == "real" else "titanium"]
		if season == 3:
			materials = ["moonwood" if world == "fantasy" else "beech", materials[1], favorite]
	for material in materials:
		stock[material] = 2
	if not s.saves.save_game(f).is_empty() or not s.continue_game().is_empty() or not s.choose_world(world) \
			or not s.visit("shop") or not s.craft(recipe, materials) or s.festival_entry("p000003") or not _finish(s):
		return null
	if not s.choose_world(world) or not s.visit("weekly"):
		return null
	return s


func _contest(world: String, season: int) -> bool:
	var s := _session(world, season)
	if s == null:
		return false
	var day: int = FestivalRules.DAYS[season]
	var key := str(day)
	var local: Dictionary = s.state.data.worlds[world]
	var title: String = FestivalRules.NAMES[world][season]
	var wallet: Dictionary = s.state.data.money.duplicate()
	var inventory: Dictionary = s.state.data.inventory.duplicate(true)
	var art := FestivalRules.banner(world, season)
	_check(ResourceLoader.exists(art), "Picture " + title)
	_check(not s.festival_entry("p000001") and not s.festival_entry("p000002") and not s.festival_entry("missing"),
		"Inherited and missing " + title)
	if not _check(s.festival_entry("p000003") and not s.festival_entry("p000003"), "Once per festival " + title):
		return false
	var entry: Dictionary = local.festival.entries[key]
	var score := FestivalRules.scores(world, day, entry, s.state.data.event_seed)
	_check(score.rank == 1 and score.total == 100 and score.rivals.size() == 2, "All four scoring factors " + title)
	_check(s.state.data.money == wallet and inventory == s.state.data.inventory and not s.state.data.weekly.rented,
		"No payment, consumption or stall " + title)
	_check(entry.plan == FestivalRules.PLANS[season] and entry.plan in s.state.data.recipes, "New plan " + title)
	_check(s.saves.load_game().state.data.worlds[world].festival.entries.is_empty(), "Unconfirmed result is private " + title)
	if not _finish(s):
		return false
	var data := s.state.data
	_check(data.worlds[world].festival.display == key and data.worlds[InheritanceRules.other(world)].festival.display.is_empty(),
		"One workshop decorated " + title)
	_check(data.money == wallet and data.worlds[world].day == day + 1 and data.inventory == inventory, "End day exactly once " + title)
	for change in [{"visit": 0}, {"rank": 3}, {"recipe_id": "missing"}, {"quality": -2}, {"plan": "missing"}]:
		var broken := data.duplicate(true)
		broken.worlds[world].festival.entries[key].merge(change, true)
		_check(GameState.decode(broken).state == null, "Reject damaged entry " + title + str(change))
	if not s.choose_world(world) or not s.visit("shop") or not s.festival_trophy("") or s.festival_trophy("999"):
		return false
	return s.festival_trophy(key) and _finish(s) and s.state.data.worlds[world].festival.display == key


func _rejection() -> bool:
	var s := _session("fantasy", 2, false)
	if s == null or not s.festival_entry("p000003") or not _finish(s):
		return false
	var box: Dictionary = s.state.data.worlds.fantasy.festival
	return box.entries["210"].rank == 3 and box.entries["210"].plan.is_empty() and box.display.is_empty() \
		and s.choose_world("fantasy") and s.visit("shop") and not s.festival_trophy("210")


func _repeat() -> bool:
	var s := _session("real", 0, true, true)
	return s != null and s.festival_entry("p000003") and _finish(s) and s.state.data.worlds.real.festival.entries["28"].plan == "bookshelf"
