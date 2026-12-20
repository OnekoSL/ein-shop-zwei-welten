extends SceneTree
## Godot --headless --path game --script <absolute>/tools/qa_archive.gd --
## <isolated output> [<0.16.0 Tuer save>]
## Boundary tests jump local days in free play. The two optional demo saves
## use only ordinary visits and purchases from the supplied game onward.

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
	for path in 2:
		_check(await _route(path), "Four seasons / %d" % path)
	_check(await _missed(), "Catching up after declining or missing an event")
	_check(_overlap(), "Simultaneous recovery and project completion")
	_check(_late(), "Old free play beyond the first year")
	_check(_other_world(), "No premature or cross-world clues")
	if args.size() > 1:
		_check(_demos(args[1]), "Playable 0.16.0 continuation")
	var report := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if report == null:
		quit(1)
		return
	report.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	report.close()
	print("ARCHIVE QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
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


func _enter(s: GameSession, place := "shop", world := "real") -> bool:
	return s.choose_world(world) and s.visit(place)


func _next(s: GameSession) -> bool:
	if not s.end_round() or not s.finish_event() or not s.next_round():
		return false
	var pages := JournalRules.pages(s.state)
	return s.continue_game().is_empty() and pages == JournalRules.pages(s.state)


func _route(path: int) -> bool:
	var start := GameState.new()
	start.data.inventory.materials = {"pine": 2, "linen": 1, "real_iron_nails": 1}
	var s := _copy("path-%d" % path, start)
	if s == null:
		return false
	var places := ["smith", "sawmill", "tailor", "library"] if path else ["shop", "weekly", "shop", "weekly"]
	for i in 4:
		var id: String = YearEvents.IDS.real[i]
		var page: String = ArchiveStory.PAGES[i]
		s.state.data.worlds.real.day = YearEvents.DAYS.real[i]
		if not _enter(s) or not s.start_highlight(id, path) or not _next(s):
			return false
		if not _check(not s.state.data.journal.pages.has(page), "Start alone grants no page / " + id):
			return false
		if places[i] == "weekly":
			s.state.data.worlds.real.day = YearEvents.last_day("real", id)
		if not _enter(s, places[i]) or not s.finish_highlight(id, "gift" if path else "work") \
				or s.state.data.journal.pages.has(page) or not _next(s):
			return false
		var note: Dictionary = JournalRules.pages(s.state).back()
		_check(note.id == page and note.day == s.state.data.worlds.real.day - 1 \
			and note.text.begins_with(ArchiveStory.DISCOVERY[i][path]), "Project-specific paper / " + id)
		var bad := s.state.data.duplicate(true)
		bad.journal.pages.erase(page)
		_check(not JournalRules.validate(bad).is_empty(), "Reject missing project page / " + id)
		bad = s.state.data.duplicate(true)
		bad.journal.pages[page] -= 1
		_check(not JournalRules.validate(bad).is_empty(), "Reject page on start day / " + id)
		await _view(s.state, i, i)
	var end := s.state.copy()
	end.data.inheritance = {"results": {"real": "paid", "fantasy": "abandoned"}}
	var closing := JournalRules.epilogue(end)
	return not ArchiveStory.can_read(s.state, "real") and closing.contains("Lesenacht" if path else "Sternenwerkstatt")


func _missed() -> bool:
	var start := GameState.new()
	start.data.worlds.real.day = 43
	var s := _copy("missed", start)
	if s == null or not _enter(s) or not s.start_highlight("hall", 0) or not _next(s):
		return false
	s.state.data.worlds.real.day = 49
	if not _enter(s, "weekly") or s.read_archive() or not _next(s):
		return false
	if not _check(ArchiveStory.can_read(s.state, "real") and not s.read_archive() \
			and _enter(s, "tailor") and s.read_archive() and not s.read_archive() \
			and not s.state.data.journal.pages.has("archive_0"), "Optional once from day 50, during visits only"):
		return false
	s.saves.reject = true
	if not _check(s.end_round() and not s.finish_event() and not s.state.data.journal.pages.has("archive_0") \
			and s.finish_event() and s.next_round() and s.continue_game().is_empty(), "Retry after failed save"):
		return false
	if not _check(s.state.data.journal.pages.archive_0 == 2 and not s.state.data.journal.has("_archive") \
			and ArchiveStory.note(s.state, "archive_0").begins_with(ArchiveStory.DISCOVERY[0][2]) \
			and s.state.data.year.real.hall.finish == 0 and not ArchiveStory.can_read(s.state, "real"),
			"Keep unfinished event, no backdated help"):
		return false
	var bad := s.state.data.duplicate(true)
	bad.journal.pages.archive_0 = 1
	_check(not JournalRules.validate(bad).is_empty(), "Reject copy before day 50")
	s.state.data.worlds.real.day = 330
	if not _enter(s) or not s.start_highlight("home", 1) or not _next(s):
		return false
	if not _check(not s.state.data.journal.pages.has("archive_1") and _enter(s, "library") \
			and s.finish_highlight("home", "work") and _next(s), "Last project brings the missing papers"):
		return false
	await _view(s.state, 1, 3)
	var pages: Dictionary = s.state.data.journal.pages
	return pages.archive_0 == 2 and pages.archive_1 == pages.archive_2 and pages.archive_2 == pages.archive_3 \
		and s.state.data.year.real.size() == 2 and not ArchiveStory.can_read(s.state, "real")


func _overlap() -> bool:
	var start := GameState.new()
	start.data.worlds.real.day = 134
	var s := _copy("overlap", start)
	if s == null or not _enter(s) or not s.start_highlight("jubilee", 0) or not _next(s):
		return false
	if not _enter(s, "smith") or not s.read_archive() or not s.finish_highlight("jubilee", "work") \
			or not s.end_round() or s.new_pages != [JournalRules.TITLES.archive_0, JournalRules.TITLES.archive_1] \
			or not s.finish_event() or not s.next_round() or not s.continue_game().is_empty():
		return false
	var pages := JournalRules.pages(s.state)
	return pages.size() == 2 and pages[0].day == 135 and pages[1].day == 135 \
		and pages[0].text.begins_with(ArchiveStory.DISCOVERY[0][2]) and pages[1].text.begins_with(ArchiveStory.DISCOVERY[1][0])


func _late() -> bool:
	var data := GameState.new().data
	data.format_version = 14
	data.erase("year")
	data.worlds.real.day = 730
	var old := GameState.decode(data)
	if old.state == null:
		return false
	var s := _copy("late", old.state)
	if s == null or not _enter(s, "sawmill") or not _next(s) or not s.state.data.journal.pages.is_empty():
		return false
	if not _enter(s, "smith") or not s.read_archive() or not _next(s):
		return false
	var bad := s.state.data.duplicate(true)
	bad.journal.pages.erase("archive_2")
	_check(not JournalRules.validate(bad).is_empty(), "Reject a missing middle page")
	bad = s.state.data.duplicate(true)
	bad.journal.pages.archive_0 = 0
	_check(not JournalRules.validate(bad).is_empty(), "Reject a split bundle of simultaneous copies")
	bad = s.state.data.duplicate(true)
	bad.ledger.entries[1][LedgerRules.WORLD] = "fantasy"
	_check(not JournalRules.validate(bad).is_empty(), "Reject a fantasy ledger row")
	return s.state.data.year.real.is_empty() and s.state.data.journal.pages.size() == 4 \
		and not ArchiveStory.can_read(s.state, "real") and s.state.data.worlds.real.day == 732


func _other_world() -> bool:
	var start := GameState.new()
	start.data.worlds.real.day = 57
	start.data.worlds.fantasy.day = 57
	var s := _copy("spirits", start)
	if s == null or not _enter(s, "shop", "fantasy") or s.read_archive() \
			or not s.start_highlight("spirits", 0) or not _next(s) or not _enter(s, "shop", "fantasy") \
			or not s.finish_highlight("spirits", "work") or not _next(s):
		return false
	var due := InheritanceRules.start("normal")
	due.data.worlds.real.day = InheritanceRules.DUE_DAY
	return s.state.data.journal.pages.is_empty() and ArchiveStory.can_read(s.state, "real") \
		and not ArchiveStory.can_read(due, "real")


func _view(state: GameState, first: int, last: int) -> void:
	var book := JournalView.new()
	book.theme = load("res://ui/shop_theme.tres")
	book.state = state
	book.size = Vector2(1024, 600)
	root.add_child(book)
	for i in range(first, last + 1):
		await process_frame
		await process_frame
		var title := book.find_child("JournalTitle", true, false) as Label
		var next := book.find_child("NextArchive", true, false) as Button
		_check(title != null and title.text == JournalRules.TITLES[ArchiveStory.PAGES[i]] \
			and book.get_combined_minimum_size().x <= 1024, "Open paper / %d" % i)
		if i == 0:
			var art := book.find_child("ArchiveMemory", true, false) as TextureRect
			_check(art != null and art.texture != null and art.size.y >= 120 and art.size.x >= 300, "Visible town hall")
		if i < last:
			if not _check(next != null, "Next paper / %d" % i):
				break
			next.pressed.emit()
		elif i < 3:
			_check(book.find_child("ArchiveHint", true, false) != null \
				and book.find_child("Page_" + ArchiveStory.PAGES[i + 1], true, false) == null, "Hint without spoilers / %d" % i)
		else:
			_check(next == null and book.find_child("ArchiveHint", true, false) == null, "Final page")
	book.free()


func _demos(path: String) -> bool:
	var old := SaveService.decode_text(FileAccess.get_file_as_string(path))
	if old.state == null or old.state.data.worlds.real.day != 42:
		return false
	var s := _copy("rathaus", old.state)
	if s == null or not _enter(s) or not s.craft("wooden_chest", ["beech", "stainless_nails"]):
		return false
	var id: String = s.state.data.inventory.prototype_ids.back()
	var price := TradeRules.value(s.state.data.prototypes[id], "real", s.state)
	if not s.analyze(id) or not s.exhibit(id, 2, price) or not _next(s):
		return false
	_check(s.state.data.worlds.real.day == 43 and s.state.data.year.real.is_empty(), "Ready for the town hall")
	s = _copy("weihnachten", s.state)
	if s == null:
		return false
	while s.state.data.worlds.real.day < 330:
		var day: int = s.state.data.worlds.real.day
		var index: int = YearEvents.DAYS.real.find(day)
		if not _enter(s):
			return false
		if index >= 0 and not s.start_highlight(YearEvents.IDS.real[index], index % 2):
			return false
		index = YearEvents.DAYS.real.find(day - 1)
		if index >= 0 and not s.finish_highlight(YearEvents.IDS.real[index], "work"):
			return false
		if not s.end_round() or not s.finish_event() or not s.next_round():
			printerr("Failed to complete day ", day)
			return false
	if not s.continue_game().is_empty():
		return false
	for route in 2:
		var branch := _copy("christmas-%d" % route, s.state)
		if branch == null or not _enter(branch) or not branch.start_highlight("home", route) or not _next(branch) \
				or not _enter(branch) or not branch.finish_highlight("home", "gift" if route else "work") or not _next(branch):
			return false
		if not _enter(branch, "shop", "fantasy") or not branch.restore_piece("door", route) or not _next(branch):
			return false
		var end := branch.state.copy()
		end.data.inheritance.results = {"real": "paid", "fantasy": "paid"}
		var closing := JournalRules.epilogue(end)
		_check(closing.contains(ArchiveStory.farewell(end)) and closing.ends_with(RestorationStories.farewell(end)),
			"Both stories recalled on last page / %d" % route)
	return s.state.data.worlds.real.day == 330 and s.state.data.worlds.fantasy.day == 45 \
		and s.state.data.year.real.size() == 3 and JournalRules.pages(s.state).back().id == "archive_2"
