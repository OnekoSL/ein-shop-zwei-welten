extends SceneTree
## Godot --headless --path game --script <absolute>/tools/qa_ledger.gd -- <output dir>
var passed: Array[String] = []
var failed: Array[String] = []
var directory: String
var metrics := {}

class RejectSave extends SaveService:
	var reject := false
	func _replace_file(source: String, destination: String) -> Error:
		return ERR_CANT_CREATE if reject and destination == path else super._replace_file(source, destination)


class FastForward extends SaveService:
	# Only for building the large fixture. The full save and backup use the real service.
	func save_game(_state: GameState, _preserve_backup: bool = false) -> String:
		return ""


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		quit(1)
		return
	directory = args[0].path_join("run-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(directory)
	_run.call_deferred()


func check(ok: bool, label: String) -> bool:
	(passed if ok else failed).append(label)
	if not ok:
		printerr("FAIL: " + label)
	return ok


func _run() -> void:
	_test_trade()
	_test_migration()
	_test_shortcuts()
	_test_campaign()
	await _test_view()
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed": passed, "failed": failed, "metrics": metrics}, "\t"))
	file.close()
	print("LEDGER QA: %d passed, %d failed. %s" % [passed.size(), failed.size(), metrics])
	quit(0 if failed.is_empty() else 1)


func _finish(s: GameSession) -> bool:
	return s.end_round() and s.finish_event() and s.next_round()


func _test_trade() -> void:
	var service := RejectSave.new(directory.path_join("trade"))
	var s := GameSession.new(service)
	if not check(service.save_game(GameState.new()).is_empty() and s.continue_game().is_empty(), "Load free play"):
		return
	check(s.state.data.ledger == {"migrated": false, "entries": []}, "Fresh history")
	check(s.choose_world("real") and s.visit("sawmill") and s.buy_material("oak", 2) and s.sell_material("oak", 1), "Purchase and resale on one day")
	if not check(s.end_round() and s.state.data.ledger.entries.is_empty(), "Nothing posted at the event"):
		return
	service.reject = true
	check(not s.finish_event() and not s.finish_event() and s.state.data.ledger.entries.is_empty(), "Write failure does not post")
	service.reject = false
	if not check(s.finish_event() and not s.finish_event() and s.next_round(), "Retry commits exactly once"):
		return
	check(s.state.data.ledger.entries == [["real", 1, "sawmill", 0, 500, 2000, 0, 0, 0]], "Purchases and sales remain distinct")
	check(s.choose_world("fantasy") and s.visit("smith") and s.buy_material("magic_nails", 1) and _finish(s), "Fantasy purchase")
	check(s.choose_world("fantasy") and s.visit("shop") and s.craft("kitchen_chair", ["oak", "magic_nails"])
		and s.exhibit("p000001", 0, 4000) and _finish(s), "Mixed production")
	check(s.choose_world("real") and s.visit("library") and s.buy_recipe("side_table") and _finish(s), "Recipe purchase")
	check(s.choose_world("real") and s.visit("library") and _finish(s), "A quiet day also counts")
	check(s.choose_world("real") and s.visit("smith") and s.end_round() and s.continue_game().is_empty(), "Discard event and reload")
	var rows: Array = s.state.data.ledger.entries
	if not check(rows.size() == 5, "Five persisted visits"):
		return
	check(rows[2] == ["fantasy", 2, "shop", 20000, 0, 0, 0, 5000, 5000], "Shop revenue and both costs")
	check(rows[3][LedgerRules.RECIPES] == 1500 and rows[4][LedgerRules.RECIPES] == 0, "Recipes split from ordinary purchases")
	var book := LedgerRules.summarize(rows)
	check(book.eur_cent.profit == -8000 and book.fantasy_pfennig.profit == 14000, "Independent currency results")
	check(book.eur_cent.history == [-1500, -1500, -6500, -8000, -8000], "Cumulative EUR result")
	check(book.fantasy_pfennig.history == [0, -1000, 14000, 14000, 14000], "Cumulative fantasy result")
	var fantasy := LedgerRules.summarize(rows, "fantasy")
	check(fantasy.entries.size() == 2 and fantasy.eur_cent.profit == -5000 and fantasy.fantasy_pfennig.profit == 14000, "World filter preserves import costs")
	check(s.state.data.money.eur_cent == 10000 + book.eur_cent.profit and s.state.data.money.fantasy_pfennig == 10000 + book.fantasy_pfennig.profit, "Both wallets reconcile")
	for value in [null, true, [], {}, {"entries": [], "migrated": 5}]:
		var bad := s.state.copy()
		bad.data.ledger = value
		check(GameState.decode(bad.data).state == null, "Reject malformed ledger " + str(value))
	for row in [null, {}, [], ["real", 1], ["unknown", 1, "shop", 0, 0, 0, 0, 0, 0], ["real", 1, "shop", 0, 1, 0, 0, 0, 0]]:
		var bad := s.state.copy()
		bad.data.ledger.entries[0] = row
		check(GameState.decode(bad.data).state == null, "Reject malformed entry " + str(row))
	for value in [null, -1, 0.1, "1", true, INF, GameState.MAX_VALUE + 1]:
		var bad := s.state.copy()
		bad.data.ledger.entries[2][LedgerRules.SALES] = value
		check(GameState.decode(bad.data).state == null, "Reject invalid amount " + str(value))
	var duplicate := s.state.copy()
	duplicate.data.ledger.entries.insert(1, rows[0])
	check(GameState.decode(duplicate.data).state == null, "Reject repeated day")
	var conflict := s.state.copy()
	conflict.data.ledger.entries.back()[LedgerRules.RECIPES] = 100
	check(GameState.decode(conflict.data).state == null, "Reject conflicting final report")
	var old := s.state.data.duplicate(true)
	old.erase("ledger")
	old.format_version = 6
	var resumed := GameState.decode(old)
	check(resumed.state != null and resumed.state.data.ledger.entries.is_empty() and resumed.state.data.last_summary == old.last_summary, "Old summary is preserved separately")


func _test_migration() -> void:
	for version in range(1, 7):
		var old := GameState.new().data
		old.format_version = version
		old.erase("ledger")
		if version < 6:
			old.erase("inheritance")
		if version == 1:
			for world in old.worlds.values():
				world.display = []
		old.worlds.real.day = 51
		var service := SaveService.new(directory.path_join("format-%d" % version))
		DirAccess.make_dir_recursive_absolute(service.path.get_base_dir())
		var file := FileAccess.open(service.path, FileAccess.WRITE)
		file.store_string(JSON.stringify(old))
		file.close()
		var original := FileAccess.get_file_as_bytes(service.path)
		var s := GameSession.new(service)
		if not check(s.continue_game().is_empty(), "Load format %d" % version):
			continue
		check(s.state.data.ledger == {"migrated": true, "entries": []} and FileAccess.get_file_as_bytes(service.path) == original, "No invented past or premature write %d" % version)
		check(s.choose_world("real") and s.visit("shop") and _finish(s) and s.continue_game().is_empty(), "First post-migration visit %d" % version)
		check(s.state.data.ledger.entries == [["real", 51, "shop", 0, 0, 0, 0, 0, 0]] and FileAccess.get_file_as_bytes(service.path + ".bak") == original, "History begins on actual visit %d" % version)


func _test_campaign() -> void:
	var service := SaveService.new(directory.path_join("campaign"))
	var s := GameSession.new(service)
	if not check(s.new_game("easy") and s.read_letter() and s.state.data.ledger.entries.is_empty(), "New game and letter create no rows"):
		return
	check(s.choose_world("real") and s.visit("shop") and s.exhibit("p000001", 0, 2000) and _finish(s), "Inherited prototype sold")
	check(s.state.data.ledger.entries == [["real", 1, "shop", 2000, 0, 0, 0, 0, 0]], "Prototype sale has no second costs")
	s.saves = FastForward.new()
	check(s.choose_world("fantasy") and s.visit("shop") and s.exhibit("p000002", 0, 1500) and _finish(s), "Fantasy prototype sold")
	check(s.choose_world("real") and s.visit("shop") and s.craft("kitchen_chair", ["pine", "real_iron_nails"])
		and s.exhibit("p000003", 0, 2000) and _finish(s), "Rebuild first local chair")
	check(s.choose_world("fantasy") and s.visit("shop") and s.craft("kitchen_chair", ["spruce", "fantasy_iron_nails"])
		and s.exhibit("p000004", 0, 1500) and _finish(s), "Rebuild second local chair")
	for day in range(3, 364):
		for world in GameState.WORLDS:
			if not s.choose_world(world, true) or not _finish(s):
				check(false, "Shortcut failed in %s at day %d" % [world, day])
				return
	check(s.choose_world("real") and s.visit("smith") and s.buy_material("real_iron_nails", 1) and _finish(s), "Import nails")
	check(s.choose_world("fantasy") and s.visit("sawmill") and s.buy_material("spruce", 1) and _finish(s), "Buy spruce")
	check(s.choose_world("real", true) and _finish(s), "Final real opening")
	check(s.choose_world("fantasy", true) and s.withdraw(0) and s.craft("kitchen_chair", ["spruce", "real_iron_nails"])
		and s.exhibit("p000005", 0, 2000) and _finish(s), "Final mixed sale")
	var state := s.state.copy()
	s.saves = service
	if not check(service.save_game(state).is_empty() and s.continue_game().is_empty(), "730 visits save and reload"):
		return
	var start := Time.get_ticks_usec()
	check(service.save_game(state).is_empty(), "Full save with full backup")
	metrics.full_save_ms = (Time.get_ticks_usec() - start) / 1000.0
	metrics.save_bytes = FileAccess.get_file_as_bytes(service.path).size()
	var before: Dictionary = s.state.data.ledger.duplicate(true)
	check(s.choose_world("real") and s.resume_journey() and s.choose_world("fantasy"), "Settle both debts")
	check(s.state.ending() == "good" and s.continue_game().is_empty() and s.state.data.ledger == before, "No payment in business history")
	var book := LedgerRules.summarize(before.entries)
	check(book.eur_cent.profit == s.state.data.money.eur_cent + s.state.data.inheritance.amounts.real
		and book.fantasy_pfennig.profit == s.state.data.money.fantasy_pfennig + s.state.data.inheritance.amounts.fantasy, "Payment and operating results reconcile independently")


func _test_shortcuts() -> void:
	var service := SaveService.new(directory.path_join("shortcuts"))
	var s := GameSession.new(service)
	check(not s.choose_world("real", true) and not s.can_combine_event(), "No shortcuts without a game")
	check(s.new_game() and not s.choose_world("real", true) and s.read_letter(), "Letter blocks shortcut")
	var original: Dictionary = s.state.data.duplicate(true)
	check(not s.choose_world("real", true) and not s.choose_world("invalid", true)
		and s.state.data == original and s.world_id.is_empty(), "Empty or invalid world rejected without mutation")
	check(s.choose_world("real") and s.visit("shop") and s.exhibit("p000001", 2, 2000)
		and not s.choose_world("real", true), "Cannot skip an ongoing visit")
	check(s.end_round() and s.event_id == "quiet" and not s.can_combine_event(), "First creditor visit stays visible")
	check(s.finish_event() and s.next_round(), "First day committed")
	check(s.choose_world("real") and s.visit("shop") and s.craft("kitchen_chair", ["pine", "real_iron_nails"])
		and s.exhibit("p000003", 2, 2000) and s.end_round() and s.can_combine_event(), "Quiet second day can be combined")
	check(s.finish_event() and not s.can_combine_event() and s.next_round(), "No repeated combination")
	var ready := s.state.copy()
	ready.data.worlds.real.day = 8
	ready.data.last_summary = {}
	ready.data.ledger.entries = []
	check(service.save_game(ready).is_empty() and s.continue_game().is_empty(), "Prepare price-week boundary")
	var normal := GameSession.new(service)
	check(normal.continue_game().is_empty() and normal.choose_world("real") and normal.visit("shop"), "Regular visit")
	var signals := []
	var observe := func(): signals.append(s.phase)
	s.changed.connect(observe)
	check(s.choose_world("real", true) and s.location_id == "shop" and signals == [GameSession.Phase.VISIT], "Shortcut emits only the visit")
	s.changed.disconnect(observe)
	check(s.state.data == normal.state.data and s.state.data.worlds.real.prices.pine == 550, "Both routes refresh prices identically")
	check(s.set_price(2, 1) and s.end_round() and not s.can_combine_event(), "Dumping remains visible")
	ready.data.worlds.real.day = 366
	check(service.save_game(ready).is_empty() and s.continue_game().is_empty(), "Prepare due world")
	check(not s.choose_world("real", true) and s.state.data == ready.data and s.phase == GameSession.Phase.WORLD_SELECTION, "Shortcut cannot settle a due debt")
	ready.data.inheritance.results.real = "paid"
	check(service.save_game(ready).is_empty() and s.continue_game().is_empty() and not s.choose_world("real", true)
		and s.phase == GameSession.Phase.WORLD_SELECTION, "Paid world cannot reopen")
	ready.data.inheritance = {}
	ready.data.worlds.real.day = 500
	check(service.save_game(ready).is_empty() and s.continue_game().is_empty() and s.choose_world("real", true), "Free-play shortcut after 365")
	check(s.end_round() and s.can_combine_event(), "No creditors in free play")
	ready.data.worlds.real.day = 1
	ready.data.recipes.append("padded_chair")
	for index in 3:
		var id := "test%d" % index
		ready.data.prototypes[id] = {"recipe_id": "padded_chair", "material_ids": ["moonwood", "rune_nails", "fairy_silk"],
			"quality": 30, "analyzed": false, "created_order": ready.data.next_prototype_id}
		ready.data.next_prototype_id += 1
		ready.data.worlds.real.display[index] = {"prototype_id": id, "price_minor": 18000}
		if index == 0:
			check(service.save_game(ready).is_empty() and s.continue_game().is_empty() and s.choose_world("real", true)
				and s.end_round() and s.event_id == "curiosity" and not s.can_combine_event(), "Special events stay visible")
	ready.data.prototypes.erase("p000003")
	ready.data.worlds.real.chaos = 99
	for seed in 1000:
		ready.data.event_seed = seed
		if ChaosRules.roll_for(ready, "real") >= 95:
			break
	check(service.save_game(ready).is_empty() and s.continue_game().is_empty() and s.choose_world("real", true)
		and s.end_round() and s.event_id == "quiet" and not s.can_combine_event(), "Even a quiet defeat retains its event")
	check(s.finish_event() and s.next_round() and s.state.ending() == "chaos" and s.state.data.ledger.entries.size() == 1, "Final chaos day posts once")


func _test_view() -> void:
	var state: GameState = SaveService.new(directory.path_join("campaign")).load_game().state
	if state == null:
		return
	var view := LedgerView.new()
	view.theme = load("res://ui/shop_theme.tres")
	view.state = state
	view.size = Vector2(1130, 535)
	view.position = Vector2(45, 70)
	root.add_child(view)
	var snapshot: Dictionary = state.data.duplicate(true)
	await _frame("summary")
	check(view.find_child("LedgerEuroProfit", true, false) != null and view.find_child("LedgerSilverProfit", true, false) != null, "Separate opening results")
	check(view.find_child("LedgerSettlement", true, false).text.count("bezahlt") == 2, "Both payments displayed separately")
	var toggle := view.find_child("LedgerBookings", true, false) as Button
	toggle.pressed.emit()
	await _frame("bookings")
	var list := view.find_child("LedgerList", true, false) as ItemList
	check(list.item_count == 730 and list.get_item_text(0).contains("365"), "All days newest first")
	list.item_selected.emit(729)
	var fantasy := view.find_child("LedgerFantasy", true, false) as Button
	fantasy.pressed.emit()
	list = view.find_child("LedgerList", true, false) as ItemList
	check(list.item_count == 365 and list.get_item_text(364).contains("Tag 1 "), "Fantasy bookings, both endpoints")
	toggle.pressed.emit()
	var euros := view.find_child("LedgerEuroProfit", true, false) as Label
	check(euros.text == UiHelpers.money_change(-state.data.last_summary.costs.eur_cent)
		and euros.text.begins_with("−"), "Fantasy filter shows negative EUR costs")
	await _frame("filtered")
	check(state.data == snapshot, "Reading and filtering never change game data")
	root.remove_child(view)
	view.queue_free()


func _frame(label: String) -> void:
	for i in 4:
		await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(directory.path_join(label + ".png"))
