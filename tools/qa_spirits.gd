extends SceneTree
## Godot --headless --path game --script <absolute>/tools/qa_spirits.gd --
## <isolated output> [<qa_journal run>/lantern-show/savegame.json]
## The optional second argument exercises both endings to Lumi's memory on a
## copy of a completed campaign chapter. The source file is never written.

var directory := ""
var lamp := ""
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
	if args.size() > 1:
		lamp = args[1]
	_run.call_deferred()


func _check(success: bool, label: String) -> bool:
	if success:
		passed.append(label)
	else:
		printerr("FAIL: ", label)
		failed.append(label)
	return success


func _run() -> void:
	_schedule()
	_check(await _lesson(), "Language barrier, optional visit and delayed answer")
	for path in 2:
		_check(await _route(path), "Full dialogue route %d" % path)
	if lamp.is_empty():
		print("SKIPPED Lumi's restored lantern. Pass the qa_journal lantern-show save as second argument.")
	else:
		for choice in SpiritGuests.SECRET:
			_check(await _memory(choice), "Lumi remembers the child / " + choice)
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if not file:
		quit(1)
		return
	file.store_string(JSON.stringify({"lantern": lamp, "passed": passed, "failed": failed}, "\t"))
	file.close()
	print("SPIRITS QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _start(id: String) -> GameSession:
	var session := GameSession.new(SaveService.new(directory.path_join(id)))
	session.save_failed.connect(func(message): printerr(message))
	return session


func _visit(session: GameSession, place := "shop", world := "fantasy") -> bool:
	return session.choose_world(world) and session.visit(place)


func _next(session: GameSession) -> bool:
	return session.end_round() and session.finish_event() and session.next_round()


func _ahead(session: GameSession, day: int) -> bool:
	while session.state.data.worlds.fantasy.day < day:
		if not _visit(session, "library") or not _next(session):
			return false
	return session.state.data.worlds.fantasy.day == day


func _reload(session: GameSession) -> bool:
	var before := session.state.data.duplicate(true)
	return session.continue_game().is_empty() and session.state.data == before


func _schedule() -> void:
	var result := []
	var independent := true
	for day in range(1, 366):
		var guest := SpiritGuests.visitor(day)
		if guest.is_empty():
			continue
		result.append(day)
		independent = independent and day % 7 in [2, 5] and RegularCustomers._scheduled(day) < 0 \
			and SpiritGuests.next_day(day + 1, guest) == day + 14
	_check(result.size() == 104 and result.slice(0, 4) == [2, 5, 9, 12] and independent, "104 distinct dates clear of regular customers")
	_check(SpiritGuests.visitor(0).is_empty() and SpiritGuests.next_day(13, "lumi") == 26, "No visitor before day one; next Lumi")
	var closed := InheritanceRules.start("normal")
	closed.data.worlds.fantasy.day = 366
	_check(SpiritGuests.visit(closed, "fantasy").is_empty(), "No guests at settlement even on Fenja's date")


func _lesson() -> bool:
	var s := _start("lesson")
	if not s.new_game() or not s.read_letter() or not _visit(s, "library", "real"):
		return false
	if not _check(not s.learn("communication") and _next(s) and _ahead(s, 2) and _visit(s), "Real library cannot teach communication"):
		return false
	var scene := SpiritGuests.visit(s.state, "fantasy")
	if not _check(scene.status == "fragment" and scene.choices.is_empty() and not s.answer_spirit("share") \
			and CustomOrders.available_terms(s.state, "fenja").is_empty(), "Fragment without translation or offer"):
		return false
	await _view(s.state, "fenja")
	if not _next(s) or not _reload(s) or not _visit(s, "library"):
		return false
	_check(s.state.data.spirits == SpiritGuests.initial() and not s.state.data.last_summary.has("spirit"), "Ignoring leaves no false history")
	if not s.learn("communication") or s.learn("analysis") or not _next(s) or not _reload(s) or not _visit(s, "library"):
		return false
	if not _check(not s.learn("communication") and not s.answer_spirit("share") and _next(s), "One lesson, shop only"):
		return false
	if not _visit(s, "shop", "real") or s.answer_spirit("share") or not _next(s) or not _visit(s, "sawmill"):
		return false
	if not _check(not s.answer_spirit("ask") and _next(s) and _ahead(s, 16) and _visit(s), "Neither the real shop nor a supplier hosts the conversation"):
		return false
	if not _check(SpiritGuests.visit(s.state, "fantasy").choices.keys() == SpiritGuests.FIRST and _next(s) \
			and _ahead(s, 30) and _visit(s), "Ignoring a translated question keeps it for next time"):
		return false
	return s.answer_spirit("ask") and _next(s) and _reload(s) and SpiritGuests.bond(s.state, "fenja") == 1


func _route(path: int) -> bool:
	var s := _start("route-%d" % path)
	if not s.new_game() or not s.read_letter() or not _visit(s, "library") or not s.learn("communication") or not _next(s):
		return false
	var first: String = SpiritGuests.FIRST[path]
	var second: String = SpiritGuests.SECOND[path]
	for chapter in 3:
		for id in SpiritGuests.IDS:
			var day := SpiritGuests.next_day(s.state.data.worlds.fantasy.day, id)
			if not _ahead(s, day) or not _visit(s):
				return false
			var scene := SpiritGuests.visit(s.state, "fantasy")
			var label := "%s day %d / %s" % [id, day, first]
			if not _check(scene.id == id and SpiritGuests.visit(s.state, "real").is_empty(), label + " expected guest"):
				return false
			if chapter == 2:
				_check(scene.status == "reunion" and scene.story == SpiritGuests.PROFILES[id][second][2] \
					and not s.answer_spirit(first) and not CustomOrders.available_terms(s.state, id).is_empty(), label + " reunion and deferred commission")
				if not _next(s) or s.state.data.last_summary.has("spirit"):
					return false
				continue
			if chapter == 1:
				_check(scene.story.begins_with(SpiritGuests.PROFILES[id][first][2]), label + " recalls first choice")
			var choice := first if chapter == 0 else second
			if path == 0:
				await _view(s.state, id, choice)
			var before := s.state.data.duplicate(true)
			if not _check(not s.answer_spirit("remember") and not s.answer_spirit("bad") and s.answer_spirit(choice) \
					and not s.answer_spirit(choice) and SpiritGuests.spoken_today(s.state, id), label + " single decision"):
				return false
			before.spirits = s.state.data.spirits
			_check(before == s.state.data and SpiritGuests.bond(s.state, id) == (2 if chapter == 1 and path == 0 else 1), label + " relationship only")
			var reply := SpiritGuests.visit(s.state, "fantasy")
			if not _check(reply.status == "answered" and _next(s) and _reload(s) and s.state.data.last_summary.spirit.story == reply.story, label + " saved answer"):
				return false
			if day == 2:
				_invalid(s.state)
	return true


func _invalid(state: GameState) -> void:
	for key in ["record", "day", "choice", "bond", "skill", "visitor", "reply", "report", "location"]:
		var data := state.data.duplicate(true)
		match key:
			"record": data.spirits.fenja.log[0] = null
			"day": data.spirits.fenja.log[0].day = 1
			"choice": data.spirits.fenja.log[0].choice = "remember"
			"bond": data.spirits.fenja.bond = 3
			"skill": data.skills.communication = 0
			"visitor": data.spirits.erase("lumi")
			"reply": data.last_summary.spirit.story = "..."
			"report": data.last_summary.erase("spirit")
			"location": data.ledger.entries.back()[LedgerRules.PLACE] = "library"
		_check(not GameState.validate(data).is_empty(), "Reject altered " + key)


func _memory(choice: String) -> bool:
	var s := _start("memory-" + choice)
	var original: Variant = JSON.parse_string(FileAccess.get_file_as_string(lamp))
	if not original is Dictionary or not original.journal.pages.has("lantern"):
		return false
	# Recreate format 12 by removing only the 0.15 additions from the older
	# campaign route. All dates, materials, stories and ledger records are real.
	original.format_version = 12
	original.erase("spirits")
	original.skills.erase("communication")
	original.worlds.fantasy.erase("custom")
	var migrated := GameState.decode(original)
	if not _check(migrated.state != null and JSON.parse_string(JSON.stringify(migrated.state.data.journal)) == original.journal \
			and migrated.state.data.spirits == SpiritGuests.initial(), "Carry forward the restored lantern from format 12"):
		return false
	if not s.saves.save_game(migrated.state).is_empty() or not s.continue_game().is_empty():
		return false
	# Detached domain check. Lumi can still recognize the player if both
	# ordinary conversations already happened before the lantern was hung.
	var known := s.state.copy()
	known.data.skills.communication = 1
	known.data.worlds.fantasy.day = SpiritGuests.next_day(known.data.worlds.fantasy.day + 28, "lumi")
	var today: int = known.data.worlds.fantasy.day
	known.data.spirits.lumi = {"bond": 2, "log": [{"day": today - 28, "choice": "ask"}, {"day": today - 14, "choice": "join"}]}
	_check(SpiritGuests.visit(known, "fantasy").status == "memory" and SpiritGuests.answer(known, "fantasy", choice) \
		and SpiritGuests.bond(known, "lumi") == 3, "The memory can follow both regular Lumi conversations")
	var day := SpiritGuests.next_day(s.state.data.worlds.fantasy.day, "lumi")
	if not _ahead(s, day) or not _visit(s) or SpiritGuests.visit(s.state, "fantasy").status != "fragment" \
			or not _next(s) or not _visit(s, "library") or not s.learn("communication") or not _next(s):
		return false
	day += 14
	if not _ahead(s, day) or not _visit(s) or not _check(SpiritGuests.visit(s.state, "fantasy").status == "memory" \
			and _next(s) and _reload(s) and not s.state.data.journal.pages.has("first_visitor"), "Lumi waits for an answer"):
		return false
	if not _ahead(s, day + 14) or not _visit(s):
		return false
	await _view(s.state, "lumi", choice)
	if not _check(s.answer_spirit(choice) and not s.answer_spirit(choice) and not s.state.data.journal.pages.has("first_visitor") \
			and _next(s) and _reload(s), "Memory committed only on successful day close"):
		return false
	var note: Dictionary = JournalRules.pages(s.state).back()
	if not _check(note.id == "first_visitor" and note.person_id == "lumi" and note.day == day + 14 \
			and note.text.contains(JournalRules.FIRST_VISITOR[choice]), "Choice appears on the page / " + choice):
		return false
	var book := JournalView.new()
	book.theme = load("res://ui/shop_theme.tres")
	book.state = s.state
	book.size = Vector2(1024, 600)
	root.add_child(book)
	await process_frame
	_check(book.find_child("Page_first_visitor", true, false) != null and book.find_child("SpiritPortrait_lumi", true, false) != null, "Lumi visible on the new page")
	book.free()
	for key in ["lantern", "first_visitor"]:
		var bad := s.state.data.duplicate(true)
		bad.journal.pages.erase(key)
		_check(not GameState.validate(bad).is_empty(), "Reject missing " + key)
	var wrong := s.state.data.duplicate(true)
	wrong.spirits.lumi.log[0].choice = "share"
	wrong.journal.pages.erase("first_visitor")
	_check(not SpiritGuests.validate(wrong).is_empty(), "The first translated answer after repair must address Lumi's memory")
	if not _ahead(s, day + 28) or not _visit(s):
		return false
	return SpiritGuests.visit(s.state, "fantasy").choices.keys() == SpiritGuests.FIRST and s.answer_spirit("ask") \
		and _next(s) and _reload(s) and JournalRules.pages(s.state).back() == note


func _view(state: GameState, id: String, choice := "") -> void:
	var view := TradeView.new()
	view.state = state
	view.world_id = "fantasy"
	view.location_id = "shop"
	view.memory = {"tab": "Gäste"}
	view.theme = load("res://ui/shop_theme.tres")
	view.size = Vector2(620, 600)
	var actions := []
	view.command_requested.connect(func(action: String, args: Array): actions.append([action, args]))
	root.add_child(view)
	await process_frame
	await process_frame
	var card := view.find_child("SpiritCard", true, false)
	var photo := card.find_child("SpiritPortrait_" + id, true, false) as TextureRect if card else null
	_check(photo != null and photo.texture != null and view._body.get_combined_minimum_size().x <= 600, id + " portrait and narrow layout / " + choice)
	if not choice.is_empty():
		var button := view.find_child("SpiritChoice_" + choice, true, false) as Button
		if button:
			button.pressed.emit()
		_check(actions == [["answer_spirit", [choice]]], id + " accessible response / " + choice)
	view.free()
