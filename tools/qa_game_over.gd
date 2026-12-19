extends SceneTree
## Final-day settlement, terminal commands, existing saves and atomic retries.
var passed: Array[String] = []
var failed: Array[String] = []
var directory: String

class RejectSave extends SaveService:
	var reject := false
	func _replace_file(source: String, destination: String) -> Error:
		return ERR_CANT_CREATE if reject and destination == path else super._replace_file(source, destination)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		quit(1)
		return
	directory = args[0].path_join("run-%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(directory)
	_run.call_deferred()

func check(condition: bool, label: String) -> void:
	(passed if condition else failed).append(label)
	if not condition:
		printerr("FAIL: " + label)

func fixture(world: String, chaos: int = 99) -> GameState:
	var state := GameState.new()
	state.data.money = {"eur_cent": 1000000, "fantasy_pfennig": 1000000}
	state.data.worlds[world].chaos = chaos
	var ids: Array = ["moonwood", "rune_nails", "fairy_silk"] if world == "real" else ["spruce", "stainless_nails", "velvet"]
	for index in range(3):
		var id := "p%d" % (index + 1)
		state.data.prototypes[id] = {"recipe_id": "padded_chair", "material_ids": ids.duplicate(), "quality": 30, "created_order": index + 1, "analyzed": false}
		state.data.worlds[world].display[index] = {"prototype_id": id, "price_minor": 1}
	state.data.next_prototype_id = 4
	# A peaceful draw proves that the loss depends on world chaos, not event type.
	for seed in range(1000):
		state.data.event_seed = seed
		if ChaosRules.prepare_day(state, world).event_id == "quiet":
			break
	return state

func _run() -> void:
	check(GameState.FORMAT_VERSION == 5, "Save format stays five")
	for world in GameState.WORLDS:
		for location in ["shop", "smith"]:
			_test_final_day(world, location)
		_test_nonterminal(world)
	_test_loaded_games()
	_test_retry_and_discard()
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	file.close()
	print("GAME OVER QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)

func _test_final_day(world: String, location: String) -> void:
	var saves := SaveService.new(directory.path_join(world + "-" + location))
	var source := fixture(world)
	check(source.chaos_defeat_worlds().is_empty() and ChaosRules.offer_risk(source, world) == 100, "Offer alone is not loss " + world + location)
	check(saves.save_game(source).is_empty(), "Save final-day fixture " + world + location)
	var s := GameSession.new(saves)
	check(s.continue_game().is_empty() and s.phase == GameSession.Phase.WORLD_SELECTION, "World chaos 99 can continue " + world + location)
	check(s.choose_world(world) and s.visit(location), "Enter final visit " + world + location)
	var before := s.state.data.duplicate(true)
	var effects := ChaosRules.prepare_day(s.state, world)
	var expected := {"state": effects.state, "rows": [], "costs": {"eur_cent": 0, "fantasy_pfennig": 0}, "income": {"eur_cent": 0, "fantasy_pfennig": 0}}
	if location == "shop":
		expected = TradeRules.settle(effects.state, world, ChaosRules.affected_demand(s.state, world, effects.event_id))
	check(s.end_round() and s.phase == GameSession.Phase.EVENT and s.event_id == "quiet", "Normal event precedes terminal report " + world + location)
	check(s.state.data == before and saves.load_game().state.data == before, "Prepared loss is not committed early " + world + location)
	check(s.finish_event() and s.phase == GameSession.Phase.SUMMARY, "Final report after successful save " + world + location)
	check(s.state.chaos_defeat_worlds() == [world] and s.state.data.worlds[world].day == 2, "One world ends entire party at daily boundary " + world + location)
	check(s.state.data.worlds["fantasy" if world == "real" else "real"] == source.data.worlds["fantasy" if world == "real" else "real"], "Inactive world untouched by defeat " + world + location)
	check(s.state.data.last_summary.sales == expected.rows and s.state.data.money == expected.state.data.money, "Final trade is fully settled " + world + location)
	check(s.state.data.worlds[world].familiarity == expected.state.data.worlds[world].familiarity, "Final habituation is retained " + world + location)
	check(s.state.data.worlds[world].reputation == (99 if location == "shop" else 100), "Final supplier reaction is applied exactly once " + world + location)
	check(not s.finish_event() and not s.end_round() and not s.choose_world(world), "Final report cannot repeat settlement or choose world " + world + location)
	var saved := s.state.data.duplicate(true)
	var bytes := FileAccess.get_file_as_bytes(saves.path)
	check(s.next_round() and s.phase == GameSession.Phase.GAME_OVER, "Report leads to game over " + world + location)
	check(s.state.data == saved and FileAccess.get_file_as_bytes(saves.path) == bytes, "Game-over navigation changes no saved values " + world + location)
	_assert_terminal(s, world + location)
	var loaded := GameSession.new(saves)
	check(loaded.continue_game().is_empty() and loaded.phase == GameSession.Phase.GAME_OVER and loaded.state.data == saved, "Reload goes directly to same ending " + world + location)
	check(not loaded.has_unfinished_day(), "Ending can be left without discard warning " + world + location)
	check(loaded.new_game() and loaded.phase == GameSession.Phase.WORLD_SELECTION and loaded.state.chaos_defeat_worlds().is_empty(), "New game resets terminal state " + world + location)
	check(loaded.state.data.worlds.real.day == 1 and loaded.state.data.worlds.fantasy.day == 1, "New game starts with fresh world days " + world + location)

func _assert_terminal(s: GameSession, label: String) -> void:
	var before := s.state.data.duplicate(true)
	check(not s.choose_world("real") and not s.choose_world("fantasy"), "Both worlds blocked " + label)
	check(not s.visit("shop") and not s.end_round() and not s.finish_event() and not s.next_round(), "All progression commands blocked " + label)
	check(not s.buy_material("oak", 1) and not s.buy_recipe("side_table") and not s.learn("carpentry"), "Purchasing and learning blocked " + label)
	check(not s.craft("kitchen_chair", ["oak", "real_iron_nails"]) and not s.exhibit("p1", 0, 1000), "Crafting and exhibiting blocked " + label)
	check(not s.withdraw(0) and not s.set_price(0, 1000) and not s.analyze("p1"), "Remaining trade commands blocked " + label)
	check(s.state.data == before, "Blocked commands do not alter data " + label)

func _test_nonterminal(world: String) -> void:
	var saves := SaveService.new(directory.path_join("nonterminal-" + world))
	var state := fixture(world, 98)
	check(saves.save_game(state).is_empty(), "Save 98 fixture " + world)
	var s := GameSession.new(saves)
	check(s.continue_game().is_empty() and s.choose_world(world) and s.visit("library") and s.end_round() and s.finish_event(), "Complete 98 to 99 day " + world)
	check(s.state.data.worlds[world].chaos == 99 and s.state.chaos_defeat_worlds().is_empty() and s.next_round() and s.phase == GameSession.Phase.WORLD_SELECTION, "Offer 100 with world 99 permits another round " + world)
	state = fixture(world)
	for slot in state.data.worlds[world].display:
		state.data.inventory.prototype_ids.append(slot.prototype_id)
	state.data.worlds[world].display = [null, null, null]
	state.data.worlds[world].recovery_days = 2
	check(saves.save_game(state).is_empty() and s.continue_game().is_empty(), "Save empty-display recovery fixture " + world)
	check(s.choose_world(world) and s.visit("smith") and s.end_round() and s.finish_event() and s.next_round(), "Complete recovery below defeat threshold " + world)
	check(s.phase == GameSession.Phase.WORLD_SELECTION and s.state.data.worlds[world].chaos == 98, "Chaos 99 can still recover " + world)

func _test_loaded_games() -> void:
	for version in [3, 4, 5]:
		for affected in [["real"], ["fantasy"], ["real", "fantasy"]]:
			var old := GameState.new().data
			old.format_version = version
			for world in GameState.WORLDS:
				if world in affected:
					old.worlds[world].chaos = 100
					old.worlds[world].recovery_days = 2
				if version < 5:
					old.worlds[world].erase("recovery_days")
				if version < 4:
					old.worlds[world].erase("reputation")
					old.worlds[world].erase("dumping_materials")
			var saves := SaveService.new(directory.path_join("load-%d-%s" % [version, "-".join(affected)]))
			DirAccess.make_dir_recursive_absolute(saves.path.get_base_dir())
			var file := FileAccess.open(saves.path, FileAccess.WRITE)
			file.store_string(JSON.stringify(old))
			file.close()
			var bytes := FileAccess.get_file_as_bytes(saves.path)
			var s := GameSession.new(saves)
			check(s.continue_game().is_empty() and s.phase == GameSession.Phase.GAME_OVER, "Load terminal format %d %s" % [version, str(affected)])
			check(s.state.chaos_defeat_worlds() == affected and s.state.data.worlds.real.day == 1 and s.state.data.worlds.fantasy.day == 1, "Loaded ending lists all affected worlds without aging")
			check(FileAccess.get_file_as_bytes(saves.path) == bytes, "Loading old ending does not rewrite file")
			_assert_terminal(s, "loaded-%d-%s" % [version, str(affected)])

func _test_retry_and_discard() -> void:
	var saves := RejectSave.new(directory.path_join("retry"))
	check(saves.save_game(fixture("real")).is_empty(), "Save terminal retry fixture")
	var s := GameSession.new(saves)
	check(s.continue_game().is_empty() and s.choose_world("real") and s.visit("shop"), "Start terminal retry day")
	var original := s.state.data.duplicate(true)
	var bytes := FileAccess.get_file_as_bytes(saves.path)
	check(s.end_round(), "Prepare terminal retry day")
	saves.reject = true
	check(not s.finish_event() and not s.finish_event(), "Repeated final saves fail")
	check(s.phase == GameSession.Phase.EVENT and s.state.data == original and FileAccess.get_file_as_bytes(saves.path) == bytes, "Failed final save preserves original day and file")
	saves.reject = false
	check(s.continue_game().is_empty() and s.phase == GameSession.Phase.WORLD_SELECTION and s.state.data == original, "Discarding unsaved final day restores previous playable boundary")
	check(s.choose_world("real") and s.visit("shop") and s.end_round(), "Prepare terminal day after discard")
	saves.reject = true
	check(not s.finish_event(), "Fail final day before retry")
	saves.reject = false
	check(s.finish_event() and not s.finish_event() and s.state.data.worlds.real.chaos == 100 and s.state.data.worlds.real.day == 2, "Successful retry commits final day exactly once")
	check(s.state.data.worlds.real.reputation == 99, "Retry does not duplicate supplier penalty")
	var ended := s.state.data.duplicate(true)
	bytes = FileAccess.get_file_as_bytes(saves.path)
	saves.reject = true
	check(not s.new_game() and s.state.data == ended and FileAccess.get_file_as_bytes(saves.path) == bytes, "Failed new game preserves completed party")
	saves.reject = false
	check(s.continue_game().is_empty() and s.phase == GameSession.Phase.GAME_OVER, "Final save survives restart after failed new game")
