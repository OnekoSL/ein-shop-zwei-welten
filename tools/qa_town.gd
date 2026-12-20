extends SceneTree
## Run with -- <isolated output path>. Exercise all types and the day boundary.

var passed: Array[String] = []
var failed: Array[String] = []
var directory: String


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or args[0].is_empty():
		quit(1)
		return
	directory = args[0].path_join("run-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		quit(1)
		return
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if ok:
		passed.append(label)
	else:
		failed.append(label)
		printerr("FAIL: ", label)


func _run() -> void:
	for world in GameState.WORLDS:
		var schedules := {}
		for initial in [0, 101, 202, 303, 404, 505, 4294967295]:
			var schedule := {}
			for day in range(1, 366):
				var id := TownEvents.draw(initial, world, day)
				if not id.is_empty():
					schedule[day] = id
			_check(schedule.size() == 26 and schedule.keys().min() >= 6, "26 news days after opening week %s %d" % [world, initial])
			schedules[hash(schedule)] = true
		_check(schedules.size() == 7, "Different town schedules " + world)
		for id in TownEvents.NEWS:
			_test_event(world, id)
		_test_session(world)
	var report := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	report.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	report.close()
	print("TOWN QA: %d passed, %d failed" % [passed.size(), failed.size()])
	quit(0 if failed.is_empty() else 1)


func _test_event(world: String, id: String) -> void:
	var state := GameState.new()
	var category: String = TownEvents.NEWS[id][0]
	var recipe: String = GameCatalog.MARKET[category].recipe
	var delta: int = TownEvents.NEWS[id][1]
	var display: Array = state.data.worlds[world].display
	var label := world + " " + id
	for index in 3:
		var key := str(index)
		display[index] = {"prototype_id": key}
		state.data.prototypes[key] = {"recipe_id": recipe}
	var demand := {"0": 0, "1": 1, "2": 1}
	_check(TownEvents.apply(id, state, world, demand) == 2 and demand == {"0": 0, "1": 1 + delta, "2": 1}, "One eligible slot " + label)
	demand = {"0": 0, "1": 0, "2": 0}
	_check(TownEvents.apply(id, state, world, demand) == 0 and demand.values().count(0) == 3, "Inspection and overpriced offers " + label)
	state.data.prototypes["0"].recipe_id = "side_table" if category == "chairs" else "kitchen_chair"
	_check(TownEvents.apply(id, state, world, {"0": 2}) == 0, "Other category " + label)
	_check(TownEvents.title(id, world) != TownEvents.title(id, InheritanceRules.other(world)), "Local headline " + label)


func _test_session(world: String) -> void:
	var fixture := InheritanceRules.start("normal")
	fixture.data.inheritance.letter_read = true
	var local: Dictionary = fixture.data.worlds[world]
	local.day = 10
	var chair := "p000001" if world == "real" else "p000002"
	fixture.data.inventory.prototype_ids.erase(chair)
	local.display[0] = {"prototype_id": chair, "price_minor": 2000 if world == "real" else 1500}
	for initial in 1000:
		if TownEvents.draw(initial, world, 10) == "feast":
			fixture.data.event_seed = initial
			break
	var old := fixture.data.duplicate(true)
	old.format_version = 8
	for place in old.worlds.values():
		place.erase("regulars")
		place.erase("rivals")
	var migrated := GameState.decode(JSON.parse_string(JSON.stringify(old)))
	_check(migrated.state != null and migrated.state.data == fixture.data, "Format 8 preserves calendar, wallets, display and seed " + world)
	var session := GameSession.new(SaveService.new(directory.path_join(world)))
	_check(session.saves.save_game(fixture).is_empty() and session.continue_game().is_empty(), "Restore " + world)
	var other := InheritanceRules.other(world)
	_check(session.choose_world(other) and session.visit("library") and session.end_round() and session.finish_event() and session.next_round(), "Visit other world " + world)
	_check(session.continue_game().is_empty() and TownEvents.today(session.state, world) == "feast", "Paused world retains news on reload " + world)
	var before: int = MarketRules.demand(session.state, world)[chair]
	_check(session.choose_world(world, true) and session.end_round() and session.finish_event(), "Direct shop route " + world)
	var summary: Dictionary = session.state.data.last_summary
	_check(summary.town == {"id": "feast", "slot": 1, "seasonal": true} and summary.sales[0].demand == before + 1 and summary.sales[0].prototype_sold, "No extra copy when unfunded " + world)
	_check(session.continue_game().is_empty() and session.state.data.last_summary == summary, "Report round-trip " + world)
	var broken := session.state.data.duplicate(true)
	broken.last_summary.town.id = "repair"
	_check(not GameState.validate(broken).is_empty(), "Reject altered news " + world)
