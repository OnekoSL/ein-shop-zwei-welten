extends SceneTree
## Godot --headless --path game --script <absolute>/tools/qa_stories.gd --
## <isolated output> [<qa_journal lamp save> [<0.15.0 Lumi save>]]
## Never modifies the input saves. The optional third argument also produces
## a playable continuation with both door materials and no committed repairs.

var directory := ""
var passed: Array[String] = []
var failed: Array[String] = []


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or args[0].is_empty():
		printerr("Please supply an isolated output directory.")
		quit(1)
		return
	directory = args[0].path_join("run-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		quit(1)
		return
	_run.call_deferred(args)


func _check(success: bool, label: String) -> bool:
	if success:
		passed.append(label)
	else:
		printerr("FAIL: ", label)
		failed.append(label)
	return success


func _run(args: PackedStringArray) -> void:
	for route in 2:
		_check(await _customers(route), "Four restored heirlooms / %d" % route)
	if args.size() > 1:
		for choice in SpiritGuests.SECRET:
			_check(await _memory(args[1], choice), "Lumi and both repairs / " + choice)
	else:
		print("SKIPPED the secret door. Pass a qa_journal lamp save as second argument.")
	if args.size() > 2:
		_check(await _memory(args[2], "remember", true), "Playable 0.15.0 continuation")
	var output := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if output == null:
		quit(1)
		return
	output.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	output.close()
	print("STORIES QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _copy(id: String, state: GameState) -> GameSession:
	var s := GameSession.new(SaveService.new(directory.path_join(id)))
	s.save_failed.connect(func(message): printerr(message))
	if not s.saves.save_game(state).is_empty() or not s.continue_game().is_empty():
		return null
	return s


func _enter(s: GameSession, world: String, location := "shop") -> bool:
	return s.choose_world(world) and s.visit(location)


func _next(s: GameSession) -> bool:
	if not s.end_round() or not s.finish_event() or not s.next_round():
		return false
	var pages := JournalRules.pages(s.state)
	return s.continue_game().is_empty() and pages == JournalRules.pages(s.state)


func _buy(s: GameSession, material: String) -> bool:
	var item := GameCatalog.material(material)
	return _enter(s, item.world, item.merchant) and s.buy_material(material, 1) and _next(s)


func _customers(route: int) -> bool:
	var s := _copy("guests-%d" % route, GameState.new())
	if s == null or not _enter(s, "fantasy", "library") or not s.learn("repair") or not _next(s):
		return false
	if not _check(_enter(s, "fantasy") and not s.inspect_piece("door") and _next(s), "Door hidden without Lumi"):
		return false
	var invalid := s.state.data.duplicate(true)
	invalid.restoration.jobs["door"] = {"day": 2, "route": -1}
	_check(not JournalRules.validate(invalid).is_empty(), "Reject inspection before the memory")
	for id in ["oskar", "tarek", "borin", "nela"]:
		var info: Dictionary = RestorationStories.JOBS[id]
		if not _buy(s, info.materials[route]) or not _enter(s, info.world) or not s.inspect_piece(id) or not _next(s):
			return false
		var page := "restored_" + String(id)
		if not _check(not s.state.data.journal.pages.has(page) and _enter(s, info.world) and s.restore_piece(id, route) \
				and not s.state.data.journal.pages.has(page) and _next(s), "Wait for close / " + id):
			return false
		var note: Dictionary = JournalRules.pages(s.state).back()
		if not _check(note.id == page and note.person_id == id and note.world_id == info.world \
				and note.text == info.notes[route] and note.text != info.notes[1 - route] \
				and note.day == s.state.data.worlds[info.world].day - 1, "Material and day / " + id):
			return false
		await _view(s.state, page)
		_invalid(s.state, id)
	return JournalRules.pages(s.state).size() == 4


func _memory(path: String, choice: String, demo := false) -> bool:
	var old: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not old is Dictionary or not old.journal.pages.has("lantern"):
		return false
	var loaded := GameState.decode(old)
	if loaded.state == null:
		return false
	var label := "door-demo" if demo else "lantern-" + choice
	var s := _copy(label, loaded.state)
	if s == null:
		return false
	if not s.state.data.skills.communication:
		if not _enter(s, "fantasy", "library") or not s.learn("communication") or not _next(s):
			return false
	var next := SpiritGuests.next_day(s.state.data.worlds.fantasy.day, "lumi")
	while s.state.data.worlds.fantasy.day < next:
		if not _enter(s, "fantasy", "library") or not _next(s):
			return false
	if not _check(_enter(s, "fantasy") and s.answer_spirit(choice) and not RestorationStories.available(s.state, "door") \
			and _next(s) and RestorationStories.available(s.state, "door"), "Lumi opens the route next morning"):
		return false
	await _view(s.state, "first_visitor")
	if not _enter(s, "fantasy", "library") or not s.learn("repair") or not _next(s):
		return false
	if demo:
		for material in ["linen", "fairy_silk", "pine", "fantasy_iron_nails"]:
			if not _buy(s, material):
				return false
		for item in RestorationStories.JOBS.values():
			for material in item.materials:
				if not _check(s.state.data.inventory.materials.get(material, 0) > 0, "Demo material / " + material):
					return false
	else:
		for material in RestorationStories.JOBS.door.materials:
			if not _buy(s, material):
				return false
	if not _check(_enter(s, "fantasy") and s.inspect_piece("door") and _next(s) \
			and s.state.data.restoration.jobs.door.route == -1 and not s.state.data.journal.pages.has("restored_door"),
			"Examination alone leaves the story open"):
		return false
	for route in 2:
		var branch := _copy("%s-%d" % [label, route], s.state)
		if branch == null or not _enter(branch, "fantasy") or not branch.restore_piece("door", route) or not _next(branch):
			return false
		var note: Dictionary = JournalRules.pages(branch.state).back()
		if not _check(note.id == "restored_door" and note.text.contains("Lumi") \
				and note.text.contains("Dreimal klopfen" if choice == "remember" else "Zeichnung") \
				and note.text.contains("Ohr an die Eiche" if route == 0 else "Mondholz"), "Remember earlier and current choice"):
			return false
		await _view(branch.state, note.id)
		_invalid(branch.state, "door")
		var end := branch.state.copy()
		end.data.inheritance.results = {"real": "paid", "fantasy": "paid"}
		_check(JournalRules.epilogue(end).ends_with(RestorationStories.farewell(end)), "Door changes last page")
		if not _check(_enter(branch, "fantasy") and not branch.inspect_piece("door") \
				and not branch.restore_piece("door", 1 - route) and _next(branch) \
				and JournalRules.pages(branch.state).back() == note, "Only one page and one repair"):
			return false
	return true


func _view(state: GameState, page: String) -> void:
	var book := JournalView.new()
	book.theme = load("res://ui/shop_theme.tres")
	book.state = state
	book.size = Vector2(1024, 600)
	root.add_child(book)
	await process_frame
	await process_frame
	_check(book.find_child("Page_" + page, true, false) != null and book.find_child("JournalText", true, false) != null \
		and book.get_combined_minimum_size().x <= 1024, "Open page / " + page)
	if page == "first_visitor":
		_check(book.find_child("DoorHint", true, false) != null, "Next step after memory")
	elif page == "restored_door":
		var art := book.find_child("GrandmaMemory", true, false) as TextureRect
		_check(art != null and art.texture != null and art.size.y >= 120 and art.size.x >= 300, "Visible childhood memory")
	elif page == "restored_borin":
		_check(book.find_child("SpiritPortrait_borin", true, false) != null, "Dwarf portrait")
	book.free()


func _invalid(state: GameState, id: String) -> void:
	var key := "restored_" + id
	var bad := state.data.duplicate(true)
	bad.journal.pages.erase(key)
	_check(not JournalRules.validate(bad).is_empty(), "Reject missing page / " + id)
	bad = state.data.duplicate(true)
	bad.restoration.jobs[id].route = -1
	_check(not JournalRules.validate(bad).is_empty(), "Reject page for pending work / " + id)
	bad = state.data.duplicate(true)
	bad.restoration.jobs[id].day -= 1
	_check(not JournalRules.validate(bad).is_empty(), "Reject wrong visit / " + id)
