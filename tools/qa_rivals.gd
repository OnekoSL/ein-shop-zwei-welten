extends SceneTree
## Run in an imported QA copy with -- <isolated output directory>.
## Gameplay checks use GameSession, real files and an independent local clock.
## Detached fixtures cover deliberately bad data and threshold cases.

const REAL := "real"
var directory: String
var passed: Array[String] = []
var failed: Array[String] = []
var metrics := {}


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or args[0].is_empty():
		printerr("Pass an isolated output directory after --")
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
		_check(_calendar(world), world + " reproducible calendar and bounded payments")
		_check(_sales(world), world + " sales, talk and one-day promotion")
		_check(_pricing(world), world + " volume threshold, rival segment and quality")
		for place in ["shop", "weekly"]:
			for choice in ["fair", "premium", "decline", "ignore"]:
				_check(_aid(world, place, choice), "%s / %s / %s" % [world, place, choice])
		await _view(world)
	_limits()
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify({"passed": passed, "failed": failed, "metrics": metrics}, "\t"))
	file.close()
	print("RIVALS QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _calendar(world: String) -> bool:
	var state := GameState.new()
	var local: Dictionary = state.data.worlds[world]
	var patterns := {}
	var stories := {}
	for initial in 12:
		state.data.event_seed = initial
		var dates := []
		for day in range(1, 366):
			local.day = day
			var request := RivalRules.decision(state, world)
			if request.is_empty():
				continue
			if request != RivalRules.decision(state, world) or day % 28 == 8 or request.quantity != 5:
				return false
			@warning_ignore("integer_division")
			var prices := GameCatalog.prices(world, (day - 1) / 7)
			if request.amount != prices[request.material_id] * 5 \
					or request.premium != request.amount + mini(800, roundi(request.amount * 0.1)):
				return false
			@warning_ignore("integer_division")
			if (day - 1) / 28 != dates.size():
				return false
			dates.append(day)
			stories[request.story] = true
		if dates.size() != 13:
			return false
		patterns[str(dates)] = true
	return stories.size() >= 2 and patterns.size() > 1 and local.rivals == RivalRules.initial()


func _enter(s: GameSession, world: String, place: String) -> bool:
	return s.choose_world(world) and s.visit(place)


func _finish(s: GameSession) -> bool:
	return s.end_round() and s.finish_event() and s.next_round()


func _sales(world: String) -> bool:
	var s := GameSession.new(SaveService.new(directory.path_join("sales-" + world)))
	if not s.new_game("easy") or not s.read_letter():
		return false
	var price := 2000 if world == REAL else 1500
	var wood := "pine" if world == REAL else "spruce"
	var nails := "real_iron_nails" if world == REAL else "fantasy_iron_nails"
	for day in range(1, 7):
		if not _enter(s, world, "shop") or not RivalRules.promotion(s.state, world).is_empty() or s.talk_rival(0):
			return false
		if day == 1 and not s.exhibit("p000001" if world == REAL else "p000002", 0, price):
			return false
		if day == 2 and not (s.craft("kitchen_chair", [wood, nails]) and s.exhibit(s.state.data.inventory.prototype_ids.back(), 0, price)):
			return false
		if not _finish(s):
			return false
	if not _check(_enter(s, world, "weekly") and s.talk_rival(0) and not s.talk_rival(0) \
			and not s.talk_rival(2) and s.talk_rival(1) and _finish(s), world + " one chat per rival, no rental required"):
		return false
	s = GameSession.new(s.saves)
	if not s.continue_game().is_empty():
		return false
	var sale := RivalRules.promotion(s.state, world)
	if not _check(sale.get("category") == "chairs" and sale.recipe_id == "kitchen_chair" and sale.percent == 2 \
			and sale.index == 0 and sale.start == 8 and sale.end == 8, world + " conversation softens the next local discount"):
		return false
	var other := InheritanceRules.other(world)
	var snapshot: Dictionary = s.state.data.worlds[world].duplicate(true)
	if not _check(_enter(s, other, "library") and _finish(s) and snapshot == s.state.data.worlds[world] \
			and sale == RivalRules.promotion(s.state, world), world + " frozen while the other world is active"):
		return false
	if not _enter(s, world, "shop"):
		return false
	var current := MarketRules.competitors(world, "chairs", s.state)
	var regular := MarketRules.competitors(world, "chairs")
	if not _check(current[0].price == roundi(regular[0].price * 0.98) and current[1] == regular[1] \
			and MarketRules.competitors(world, "tables", s.state) == MarketRules.competitors(world, "tables"),
			world + " only the matching rival and category change"):
		return false
	# Compare the same display with and without sales history. Hold all
	# values fixed except the tested price and the resulting rival promotion.
	var probe := s.state.copy()
	var plain := probe.copy()
	plain.data.ledger.entries.clear()
	var id: String = probe.data.worlds[world].display[0].prototype_id
	var impact := false
	for test_price in range(500, 3001, 5):
		probe.data.worlds[world].display[0].price_minor = test_price
		plain.data.worlds[world].display[0].price_minor = test_price
		if MarketRules.demand(probe, world)[id] < MarketRules.demand(plain, world)[id]:
			impact = true
			break
	return _check(impact and _finish(s) and RivalRules.promotion(s.state, world).is_empty() \
		and MarketRules.competitors(world, "chairs", s.state) == regular, world + " real demand impact, normal price the next day")


func _pricing(world: String) -> bool:
	var state := GameState.new()
	var local: Dictionary = state.data.worlds[world]
	local.day = 36
	var offer := ["side_table:oak,steel_nails", 5000, 4]
	var ledger: Array = state.data.ledger.entries
	# The older row and rows for the other world must not fill a shortfall.
	ledger.append([world, 28, "shop", 20000, 0, 0, 0, 0, 0, [offer]])
	ledger.append([world, 29, "shop", 20000, 0, 0, 0, 0, 0, [offer]])
	ledger.append([InheritanceRules.other(world), 35, "shop", 20000, 0, 0, 0, 0, 0, [offer]])
	if not RivalRules.promotion(state, world).is_empty():
		return false
	ledger.append([world, 35, "weekly", 0, 0, 0, 0, 0, 0, 4000, 2500, 0, [["side_table:oak,steel_nails", 2500, 1]]])
	var regular := MarketRules.competitors(world, "tables")
	for score in range(-2, 3):
		local.rivals.relations[1] = score
		var sale := RivalRules.promotion(state, world)
		var fresh := MarketRules.competitors(world, "tables", state)
		if sale.get("units") != 5 or sale.index != 1 or fresh[0] != regular[0] or fresh[1].quality != regular[1].quality \
				or fresh[1].price != roundi(regular[1].price * (97 + score) / 100.0):
			return false
	return true



func _aid(world: String, place: String, choice: String) -> bool:
	var tag := "%s-%s-%s" % [world, place, choice]
	var state := GameState.new()
	var local: Dictionary = state.data.worlds[world]
	var expected := {}
	# Pick a clean free-game fixture with a matching first date. Purchase
	# all requested wood normally via the sawmill on day one.
	for initial in 64:
		state.data.event_seed = initial
		for day in range(5, 29):
			if WeeklyMarket.is_open(day) != (place == "weekly"):
				continue
			local.day = day
			expected = RivalRules.decision(state, world)
			if not expected.is_empty():
				break
		if not expected.is_empty():
			break
	if expected.is_empty():
		return false
	var target: int = local.day
	local.day = 1
	var saves := SaveService.new(directory.path_join(tag))
	if not saves.save_game(state).is_empty():
		return false
	var s := GameSession.new(saves)
	s.save_failed.connect(func(message: String): printerr(message))
	if not s.continue_game().is_empty() or not _enter(s, world, "sawmill") or s.answer_rival("decline"):
		return false
	if not s.buy_material(expected.material_id, 5) or not _finish(s):
		return false
	for day in range(2, target):
		if not _enter(s, world, "library") or not _finish(s):
			return false
	s = GameSession.new(saves)
	if not _check(s.continue_game().is_empty() and expected == RivalRules.decision(s.state, world) \
			and _enter(s, world, place) and expected == RivalRules.decision(s.state, world), tag + " stable preview"):
		return false
	var currency := GameCatalog.currency(world)
	var money: Dictionary = s.state.data.money.duplicate()
	var payment := 0
	if choice != "ignore":
		if not _check(not s.answer_rival("unknown") and s.answer_rival(choice) and not s.answer_rival("fair") \
				and not s.answer_rival("decline") and not RivalRules.decision(s.state, world).reply.is_empty(),
				tag + " one binding choice with response"):
			return false
		if choice != "decline":
			payment = expected.amount if choice == "fair" else expected.premium
	money[currency] += payment
	if not _check(_finish(s) and s.state.data.money == money \
			and s.state.data.inventory.materials.get(expected.material_id, 0) == (0 if payment else 5),
			tag + " exact materials and both wallets"):
		return false
	s = GameSession.new(saves)
	if not s.continue_game().is_empty():
		return false
	var report: Dictionary = s.state.data.last_summary
	var book: Dictionary = s.state.data.worlds[world].rivals
	var delta: int = {"fair": 2, "premium": -1, "decline": -2, "ignore": 0}[choice]
	if not _check(book.choice.is_empty() and book.relations[expected.index] == delta and book.relations[1 - expected.index] == 0 \
			and s.state.data.worlds[InheritanceRules.other(world)].rivals == RivalRules.initial() \
			and report.has("rival") == (choice != "ignore") and report.transactions.size() == int(payment > 0) \
			and s.state.data.ledger.entries.back()[LedgerRules.RESALE] == payment, tag + " persisted outcome"):
		return false
	if payment > 0:
		var changed := report.duplicate(true)
		changed.erase("rival")
		if RivalRules.valid_report(changed, state.data.event_seed):
			return false
		changed = report.duplicate(true)
		changed.transactions.append(report.transactions[0])
		if RivalRules.valid_report(changed, state.data.event_seed):
			return false
		changed = report.duplicate(true)
		changed.transactions[0].amount += 1
		changed.rival.amount += 1
		if RivalRules.valid_report(changed, state.data.event_seed):
			return false
		changed = report.duplicate(true)
		changed.day = 1
		if RivalRules.valid_report(changed, state.data.event_seed):
			return false
	metrics[tag] = {"day": target, "payment": payment, "supplier": expected.name}
	return true


func _limits() -> void:
	var state := GameState.new()
	var local: Dictionary = state.data.worlds.real
	for day in range(5, 29):
		local.day = day
		if not RivalRules.decision(state, REAL).is_empty():
			break
	state.data.inventory.materials.oak = 4
	var before := state.data.duplicate(true)
	_check(not RivalRules.answer(state, REAL, "fair") and state.data == before, "Insufficient inventory leaves state untouched")
	state.data.inventory.materials.oak = 6
	state.data.money.eur_cent = GameState.MAX_VALUE
	before = state.data.duplicate(true)
	_check(not RivalRules.answer(state, REAL, "premium") and state.data == before, "Overflow leaves state untouched")
	for broken in [null, {}, false, {"relations": [0, 3], "talked": [0, 0], "choice": ""},
			{"relations": [1, 0], "talked": [2, 0], "choice": ""},
			{"relations": [0, 0], "talked": [0, 0], "choice": "fair"}]:
		var data := local.duplicate(true)
		data.rivals = broken
		_check(not RivalRules.validate(data, REAL).is_empty(), "Invalid relationship data rejected " + str(broken))
	var legacy := GameState.new().data
	legacy.format_version = 9
	for city in legacy.worlds.values():
		city.erase("rivals")
	var decoded := GameState.decode(legacy)
	_check(decoded.state != null and decoded.state.data.worlds.real.rivals == RivalRules.initial() \
			and decoded.state.data.worlds.fantasy.rivals == RivalRules.initial(), "Format 9 migrates with neutral relationships")


func _view(world: String) -> void:
	# Check the tab body at a narrow width, independently of navigation.
	var view := TradeView.new()
	view.state = GameState.new()
	view.world_id = world
	view.location_id = "weekly"
	view.state.data.weekly = WeeklyMarket.visit()
	view.state.data.worlds[world].day = 7
	for initial in 256:
		view.state.data.event_seed = initial
		if not RivalRules.decision(view.state, world).is_empty():
			break
	var page := VBoxContainer.new()
	page.theme = load("res://ui/shop_theme.tres")
	page.size = Vector2(620, 600)
	root.add_child(page)
	view._body = UiHelpers.column(page)
	RivalView.show_rivals(view)
	await process_frame
	await process_frame
	var talk := page.find_child("RivalTalk_0", true, false) as Button
	var fair := page.find_child("RivalChoice_fair", true, false) as Button
	var decline := page.find_child("RivalChoice_decline", true, false) as Button
	_check(talk != null and not talk.disabled and fair != null and fair.disabled and decline != null and not decline.disabled,
		world + " market conversation and insufficient-stock controls")
	_check(page.find_child("RivalPrice_1_tables", true, false) != null and page.get_combined_minimum_size().x <= 620,
		world + " prices and decision fit the tab")
	var commands := []
	view.command_requested.connect(func(action: String, args: Array): commands.append([action, args]))
	if talk != null and decline != null:
		talk.pressed.emit()
		decline.pressed.emit()
	_check(commands == [["talk_rival", [0]], ["answer_rival", ["decline"]]], world + " tab routes both actions through the session")
	page.free()
	view.free()
