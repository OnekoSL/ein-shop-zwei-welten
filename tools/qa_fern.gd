extends SceneTree
## --headless --path game --script <absolute>/tools/qa_fern.gd --
## <isolated output> [<0.17.0 Weihnachten save>]
## Only the boundary tests jump dates. All demo progress uses normal visits.

var directory := ""
var passed: Array[String] = []
var failed: Array[String] = []


class RetrySave extends SaveService:
	var reject := false

	func save_game(state: GameState, preserve_backup: bool = false) -> String:
		if reject:
			reject = false
			return "Simulierter Speicherfehler"
		return super.save_game(state, preserve_backup)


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
	for choice in 2:
		_check(await _archive(choice), "Free play with no little door / %d" % choice)
	_check(await _closed(), "Reaction when the other shop has already been settled")
	_check(await _combined(), "Simultaneous commissions and clues")
	_check(await _commission(), "Enchanted item, return visit and intact journal")
	if args.size() > 1:
		_check(await _demos(args[1]), "Playable continuation from Christmas")
	var report := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if report == null:
		quit(1)
		return
	report.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	report.close()
	print("FERN QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _copy(id: String, state: GameState) -> GameSession:
	var s := GameSession.new(RetrySave.new(directory.path_join(id)))
	var error := s.saves.save_game(state)
	if not error.is_empty():
		printerr(error)
		return null
	if not s.continue_game().is_empty():
		return null
	return s


func _enter(s: GameSession, world := "real", place := "shop") -> bool:
	return s.choose_world(world) and s.visit(place)


func _next(s: GameSession) -> bool:
	if not s.end_round() or not s.finish_event() or not s.next_round():
		return false
	var pages := JournalRules.pages(s.state)
	return s.continue_game().is_empty() and pages == JournalRules.pages(s.state)


func _archive(choice: int) -> bool:
	var start := GameState.new()
	start.data.worlds.real.day = 731
	var s := _copy("archive-%d" % choice, start)
	if s == null or not _enter(s) or s.fern_step(-1) or not s.read_archive() or not _next(s):
		return false
	if not _check(s.state.data.journal.pages.has("archive_3") and FernStory.stage(s.state, "real").is_empty() \
			and not s.fern_step(-1), "Need skill and workshop / %d" % choice):
		return false
	if not _enter(s, "fantasy", "library") or not s.learn("enchant") or s.fern_step(-1) or not _next(s):
		return false
	if not _check(_enter(s, "fantasy") and not s.fern_step(-1) and not s.fern_step(choice) and _next(s), "Cannot reverse order"):
		return false
	if not _enter(s) or FernStory.stage(s.state, "real") != "touch":
		return false
	var before: Dictionary = s.state.data.inventory.duplicate(true)
	if not _check(not s.fern_step(0) and s.fern_step(-1) and not s.fern_step(-1) \
			and not s.fern_step(choice) and s.state.data.inventory == before, "Exactly one pair of story leaves"):
		return false
	_check(FernStory.stage(s.state, "real") == "wait" and not s.state.data.journal.pages.has("fern_touch"), "Only pending on touch day")
	s.saves.reject = true
	if not _check(s.end_round() and not s.finish_event() and not s.state.data.journal.pages.has("fern_touch") \
			and s.finish_event() and s.next_round() and s.continue_game().is_empty(), "Save retry commits one touch"):
		return false
	_check(s.state.data.journal.pages.fern_touch == 3 and not s.state.data.journal.has("_fern_touch"), "Touch stored in ledger")
	await _view(s.state, "fern_touch", "FernMemory")
	if not _enter(s) or s.fern_step(choice) or not _next(s) or not _enter(s, "fantasy"):
		return false
	_check(FernStory.stage(s.state, "fantasy") == "answer" and FernStory.prompt(s.state, "fantasy").contains("Kerben"), "Bank hints at the missing door")
	if not _check(not s.fern_step(-1) and not s.fern_step(2) and s.fern_step(choice) and not s.fern_step(1 - choice) \
			and FernStory.stage(s.state, "fantasy") == "done" and _next(s), "Choose one answer in the other shop"):
		return false
	if not _check(JournalRules.pages(s.state).back().text.contains(FernStory.ANSWERS[choice]) \
			and not s.state.data.journal.pages.has("fern_door"), "Independent ending in the journal"):
		return false
	_bad_pages(s.state)
	var end := s.state.copy()
	end.data.inheritance = {"results": {"real": "paid", "fantasy": "abandoned"}}
	return JournalRules.epilogue(end).ends_with(FernStory.FAREWELL[choice])


func _bad_pages(state: GameState) -> void:
	for choice in [-1, 2, 0.5, "0", true, null, [], {}]:
		var data := state.data.duplicate(true)
		data.magic.fern.choice = choice
		_check(not GameState.validate(data).is_empty(), "Reject corrupt answer %s" % str(choice))
	for id in ["archive_3", "fern_touch", "fern_answer"]:
		var data := state.data.duplicate(true)
		data.journal.pages.erase(id)
		_check(not GameState.validate(data).is_empty(), "Reject missing page / " + id)
	for visit in [0, 3, 4]:
		var data := state.data.duplicate(true)
		data.journal.pages.fern_answer = visit
		_check(not GameState.validate(data).is_empty(), "Reject out-of-order or real answer / %d" % visit)
	var bad := state.data.duplicate(true)
	bad.journal.pages.fern_door = bad.journal.pages.fern_answer
	_check(not GameState.validate(bad).is_empty(), "No extra scene without a repair")
	bad = state.data.duplicate(true)
	bad.skills.enchant = 0
	_check(not GameState.validate(bad).is_empty(), "Cannot use the leaves before the lesson")
	bad = state.data.duplicate(true)
	bad.format_version = 15
	bad.erase("magic")
	_check(not GameState.validate(bad, 15).is_empty(), "Old format cannot introduce fern pages")


func _closed() -> bool:
	var start := InheritanceRules.start("normal")
	start.data.inheritance.letter_read = true
	start.data.worlds.real.day = 338
	start.data.worlds.fantasy.day = 365
	start.data.money.fantasy_pfennig = start.data.inheritance.amounts.fantasy
	var s := _copy("closed", start)
	if s == null or not _enter(s, "fantasy", "library") or not s.learn("enchant") or not _next(s):
		return false
	if not _check(s.choose_world("fantasy") and s.resume_journey() and _enter(s) and s.read_archive() and _next(s), "Archive after first payment"):
		return false
	if not _enter(s) or not s.fern_step(-1) or not _next(s) or not _enter(s):
		return false
	if FernStory.stage(s.state, "real") != "answer" or not s.fern_step(1) or not _next(s):
		return false
	await _view(s.state, "fern_answer")
	return s.state.data.journal.pages.has("fern_answer") and s.state.data.magic.fern.choice == 1


func _combined() -> bool:
	var start := GameState.new()
	start.data.worlds.real.day = 338
	var s := _copy("combined", start)
	if s == null or not _enter(s, "fantasy", "library") or not s.learn("enchant") or not _next(s):
		return false
	if not _enter(s) or not s.enchant_piece("lotta", 1) or not s.read_archive() or s.fern_step(-1) or not _next(s):
		return false
	_check(JournalRules.pages(s.state).back().id == "archive_3", "New clues stay together after a commission")
	await _view(s.state, "archive_0", "ArchiveMemory")
	if not _enter(s) or not s.fern_step(-1) or not s.enchant_piece("shelf", 0) or not _next(s):
		return false
	var pages: Dictionary = s.state.data.journal.pages
	_check(pages.fern_touch == pages.enchanted_shelf and s.state.data.magic.jobs.lotta.followup == 339, "Touch, second spell and first reunion on one day")
	if not _enter(s, "fantasy") or not s.enchant_piece("watch", 1) or not s.fern_step(0) or not _next(s):
		return false
	pages = s.state.data.journal.pages
	_check(pages.fern_answer == pages.enchanted_watch, "Answer with another spell")
	return pages.size() == 9 and s.state.data.money == start.data.money and s.state.data.inventory == start.data.inventory


func _commission() -> bool:
	var s := _copy("spell", GameState.new())
	if s == null or not _enter(s, "fantasy", "library") or not s.learn("enchant") or not _next(s):
		return false
	if not _enter(s) or not s.enchant_piece("lotta", 0) or not _next(s):
		return false
	var old: Dictionary = JournalRules.pages(s.state).back()
	await _view(s.state, "enchanted_lotta", "SpellMemory")
	if not _enter(s) or not _next(s):
		return false
	var updated: Dictionary = JournalRules.pages(s.state).back()
	_check(old.id == updated.id and old.day == updated.day and updated.text != old.text, "Return visit adds to one page")
	var data := s.state.data.duplicate(true)
	data.journal.pages.enchanted_lotta = data.ledger.entries.size() - 1
	_check(not GameState.validate(data).is_empty(), "Cannot move commission to the follow-up visit")
	data.journal.pages.erase("enchanted_lotta")
	_check(not GameState.validate(data).is_empty(), "Missing commission page")
	for id in ["shelf", "watch", "chest"]:
		if not _enter(s, EnchantmentRules.JOBS[id].world) or not s.enchant_piece(id, 1) or not _next(s):
			return false
		await _view(s.state, "enchanted_" + id, "SpellMemory")
	return s.state.data.journal.pages.size() == 4


func _view(state: GameState, id: String, image_id := "") -> void:
	var book := JournalView.new()
	book.theme = load("res://ui/shop_theme.tres")
	book.state = state
	book.show_new_pages = true
	book.size = Vector2(1024, 600)
	root.add_child(book)
	await process_frame
	await process_frame
	var title := book.find_child("JournalTitle", true, false) as Label
	var note := book.find_child("JournalText", true, false) as Label
	_check(title != null and title.text == JournalRules.TITLES[id] and note != null and not note.text.is_empty() \
		and book.get_combined_minimum_size().x <= 1024, "Journal opens / " + id)
	if not image_id.is_empty():
		var memory := book.find_child(image_id, true, false) as TextureRect
		_check(memory != null and memory.texture != null and memory.size.x >= 300 and memory.size.y >= 120, "Visible illustration / " + id)
	if id == "fern_door" and state.data.journal.pages.has("fern_answer"):
		var next := book.find_child("NextFern", true, false) as Button
		if _check(next != null, "Continue through the door"):
			next.pressed.emit()
			await process_frame
			title = book.find_child("JournalTitle", true, false) as Label
			_check(title != null and title.text == JournalRules.TITLES.fern_answer, "Next page shows the chosen answer")
	book.free()


func _demos(path: String) -> bool:
	var original := SaveService.decode_text(FileAccess.get_file_as_string(path))
	if original.state == null or original.state.data.worlds.real.day != 330:
		return false
	var s := _copy("farnblatt", original.state)
	if s == null or not _enter(s) or not s.start_highlight("home", 1) or not _next(s) \
			or not _enter(s) or not s.finish_highlight("home", "work") or not _next(s):
		return false
	if not _enter(s, "fantasy", "library") or not s.learn("enchant") or not _next(s):
		return false
	if not _check(s.state.data.worlds.real.day == 332 and s.state.data.worlds.fantasy.day == 46 \
			and FernStory.stage(s.state, "real") == "touch" and s.state.data.restoration.jobs.door.route == -1, "First demo ready"):
		return false
	for route in 2:
		var b := _copy("mondholz" if route else "eiche", s.state)
		if b == null or not _enter(b, "fantasy") or not b.restore_piece("door", route) or not _next(b) \
				or not _enter(b) or not b.fern_step(-1) or not _next(b):
			return false
		_check(not b.state.data.journal.pages.has("fern_door") and b.state.data.worlds.real.day == 333 \
			and b.state.data.worlds.fantasy.day == 47 and FernStory.stage(b.state, "fantasy") == "answer", "Second demo ready / %d" % route)
		for choice in 2:
			var branch := _copy("answered-%d-%d" % [route, choice], b.state)
			if branch == null or not _enter(branch, "fantasy"):
				return false
			_check(FernStory.prompt(branch.state, "fantasy").contains("Mondholz" if route else "Eiche"), "Material changes the scene")
			if not branch.fern_step(choice) or not _next(branch):
				return false
			var pages: Dictionary = branch.state.data.journal.pages
			_check(pages.has("fern_door") and pages.fern_door == pages.fern_answer \
				and FernStory.note(branch.state, "fern_door") == FernStory.DOOR[route], "Book remembers the route")
			await _view(branch.state, "fern_door")
			var closing := branch.state.copy()
			closing.data.inheritance.results = {"real": "paid", "fantasy": "paid"}
			_check(JournalRules.epilogue(closing).ends_with(FernStory.FAREWELL[choice]), "Choice in the epilogue")
		var delayed := _copy("later-%d" % route, b.state)
		if delayed == null or not _enter(delayed, "fantasy", "smith") or not _next(delayed):
			return false
		_check(delayed.state.data.journal.pages.has("fern_door") and not delayed.state.data.journal.pages.has("fern_answer") \
			and FernStory.stage(delayed.state, "fantasy") == "answer", "Non-shop visit records memory, choice remains open")
		if not _enter(delayed, "fantasy") or not delayed.fern_step(0) or not _next(delayed):
			return false
		var corrupt := delayed.state.data.duplicate(true)
		corrupt.journal.pages.fern_door += 1
		_check(not GameState.validate(corrupt).is_empty(), "Cannot move the door scene to a later visit")
		var late := _copy("late-repair-%d" % route, s.state)
		if late == null or not _enter(late) or not late.fern_step(-1) or not _next(late) \
				or not _enter(late, "fantasy") or not late.fern_step(1) or not _next(late):
			return false
		var answer := FernStory.note(late.state, "fern_answer")
		if not _enter(late, "fantasy") or not late.restore_piece("door", route) or not _next(late):
			return false
		_check(late.state.data.journal.pages.fern_door > late.state.data.journal.pages.fern_answer \
			and answer == FernStory.note(late.state, "fern_answer") and late.state.data.magic.fern.choice == 1, "Later repair adds a scene and never rewrites the earlier choice")
		corrupt = late.state.data.duplicate(true)
		corrupt.journal.pages.erase("fern_door")
		_check(not GameState.validate(corrupt).is_empty(), "Late scene must be present")
	return true
