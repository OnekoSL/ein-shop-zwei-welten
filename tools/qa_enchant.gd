extends SceneTree
## --headless --path game --script <absolute>/tools/qa_enchant.gd -- <isolated output>
## Play both choices for every commission and replay the same visits without magic.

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
	if args.size() != 1 or args[0].is_empty():
		printerr("Please supply an isolated output directory.")
		quit(1)
		return
	directory = args[0].path_join("run-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		quit(1)
		return
	_run.call_deferred()


func _check(success: bool, label: String) -> bool:
	if success:
		passed.append(label)
	else:
		printerr("FAIL: ", label)
		failed.append(label)
	return success


func _run() -> void:
	var s := GameSession.new(RetrySave.new(directory.path_join("migration")))
	if _check(_migration(s), "Playable format 15 save migrated to format 16"):
		for choice in 2:
			_check(_commissions(s.state, choice), "Four pieces and reunions / choice %d" % choice)
	var report := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if report == null:
		quit(1)
		return
	report.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	report.close()
	print("ENCHANT QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _enter(s: GameSession, world: String, place := "shop") -> bool:
	return s.choose_world(world) and s.visit(place)


func _close(s: GameSession, retry := false) -> bool:
	if not s.end_round() or s.enchant_piece("lotta", 0):
		return false
	if retry:
		var before := FileAccess.get_file_as_string(s.saves.path)
		s.saves.reject = true
		if not _check(not s.finish_event() and s.phase == GameSession.Phase.EVENT \
				and FileAccess.get_file_as_string(s.saves.path) == before, "Failed write preserves the previous day"):
			return false
	if not s.finish_event() or not s.next_round():
		return false
	var completed := s.state.data.duplicate(true)
	return s.continue_game().is_empty() and s.state.data == completed


func _format_15(state: GameState) -> Dictionary:
	var old := state.data.duplicate(true)
	old.format_version = 15
	old.erase("magic")
	old.skills.erase("enchant")
	return old


func _migration(s: GameSession) -> bool:
	if not s.new_game() or not s.read_letter():
		return false
	if not _check(_enter(s, "real", "library") and not s.learn("enchant") and _close(s), "No lesson at home"):
		return false
	if not _check(_enter(s, "fantasy", "library") and s.learn("analysis") and not s.learn("enchant") \
			and _close(s), "One lesson per day"):
		return false
	if not _check(_enter(s, "fantasy") and not s.enchant_piece("watch", 0) and _close(s), "Shop needs the skill"):
		return false
	var expected := s.state.data.duplicate(true)
	var old := JSON.stringify(_format_15(s.state))
	var file := FileAccess.open(s.saves.path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(old)
	file.close()
	if not _check(s.continue_game().is_empty() and s.state.data.format_version == 16 \
			and s.state.data.skills.enchant == 0 and s.state.data.magic == {"jobs": {}, "fern": {}} \
			and s.state.data == expected, "Preserve clocks, inventory, skills, ledger and inheritance"):
		return false
	if not _check(FileAccess.get_file_as_string(s.saves.path) == old and not s.enchant_piece("watch", 0) \
			and _enter(s, "fantasy", "library") and s.learn("enchant") and not s.learn("repair") \
			and not s.enchant_piece("watch", 0) and _close(s), "Learn once in the fantasy library, cast only in shops"):
		return false
	var backup := s.saves.load_backup()
	return FileAccess.get_file_as_string(s.saves.path + ".bak") == old and backup.state != null \
		and backup.state.data == expected and s.state.data.skills.enchant == 1 and s.state.data.skills.repair == 0


func _commissions(start: GameState, choice: int) -> bool:
	var magic := GameSession.new(RetrySave.new(directory.path_join("spells-%d" % choice)))
	var plain := GameSession.new(SaveService.new(directory.path_join("plain-%d" % choice)))
	for s in [magic, plain]:
		if not s.saves.save_game(start).is_empty() or not s.continue_game().is_empty():
			return false
	# Play in reverse order on the second pass. Neither piece depends on a repair.
	for visit in 5:
		for world in GameState.WORLDS:
			var ids: Array = EnchantmentRules.IDS[world].duplicate()
			if choice:
				ids.reverse()
			var place := "library" if visit == 1 else "shop"
			for s in [magic, plain]:
				if not _enter(s, world, place):
					return false
				if visit == 0 and not s.exhibit("p000001" if world == "real" else "p000002", 0, 1500):
					return false
			var reunion: String = ids[0] if visit == 2 else (ids[1] if visit == 3 else "")
			if visit == 1:
				if not _check(not magic.learn("enchant") and not magic.enchant_piece(ids[1], choice), "Detour / " + world):
					return false
			elif EnchantmentRules.reunion(magic.state, world) != reunion:
				return false
			var day: int = magic.state.data.worlds[world].day
			var id: String = ids[0] if visit == 0 else (ids[1] if visit == 2 else "")
			if not id.is_empty() and not _cast(magic, world, id, choice):
				return false
			if visit >= 3 and (magic.enchant_piece(ids[0], choice) or magic.enchant_piece(ids[1], choice)):
				return false
			if not _close(plain) or not _close(magic, choice == 0 and visit == 2):
				return false
			if visit == 1 and not _check(_page(magic.state, ids[0], choice, day - 1, 0), "Reunion still pending / " + ids[0]):
				return false
			if not id.is_empty() and not _check(_page(magic.state, id, choice, day, 0), "Handover / " + id):
				return false
			if not reunion.is_empty() and not _check(_page(magic.state, reunion, choice, day - (2 if visit == 2 else 1), day), "First local return / " + reunion):
				return false
			for key in ["money", "inventory", "prototypes", "worlds", "ledger", "last_summary"]:
				if magic.state.data[key] != plain.state.data[key]:
					return _check(false, "Unexpected change to " + key)
	if not _check(magic.state.data.money.eur_cent > 0 and magic.state.data.money.fantasy_pfennig > 0, "Both shops sold as usual"):
		return false
	if choice == 0:
		_bad_saves(magic.state)
		_check(_recover(magic.state), "Recover all commissions from backup after corrupt primary")
	return magic.state.data.magic.jobs.size() == 4 and magic.state.data.journal.pages.size() == plain.state.data.journal.pages.size() + 4


func _cast(s: GameSession, world: String, id: String, choice: int) -> bool:
	var wrong: String = EnchantmentRules.IDS[InheritanceRules.other(world)][0]
	var before := s.state.data.duplicate(true)
	if not _check(not s.enchant_piece(wrong, choice) and not s.enchant_piece("unknown", choice) \
			and not s.enchant_piece(id, -1) and not s.enchant_piece(id, 2) and s.state.data == before, "Reject invalid handovers / " + id):
		return false
	if not s.enchant_piece(id, choice) or not EnchantmentRules.busy(s.state, world):
		return false
	before.magic.jobs[id] = {"day": before.worlds[world].day, "choice": choice, "followup": 0}
	for other in EnchantmentRules.IDS[world]:
		if s.enchant_piece(other, 1 - choice):
			return false
	return _check(s.state.data == before, "One piece, no material or money transferred / " + id)


func _page(state: GameState, id: String, choice: int, day: int, followup: int) -> bool:
	var job: Dictionary = EnchantmentRules.JOBS[id]
	if state.data.magic.jobs.get(id) != {"day": day, "choice": choice, "followup": followup}:
		return false
	for page in JournalRules.pages(state):
		if page.id == "enchanted_" + id:
			return page.day == day and page.world_id == job.world and page.title == job.title \
				and page.text.contains(job.result[choice]) and page.text.contains(job["return"][choice]) == (followup > 0) \
				and not page.text.contains(job["return"][1 - choice])
	return false


func _reject(data: Dictionary, label: String) -> void:
	var result := SaveService.decode_text(JSON.stringify(data))
	_check(result.state == null and not result.error.is_empty(), "Reject " + label)


func _bad_saves(state: GameState) -> void:
	for key in ["choice", "followup", "day"]:
		var invalid := [-1, 0.5, "1", true, null, [], {}, 999]
		if key != "choice":
			invalid.append(0)
		for value in invalid:
			var data := state.data.duplicate(true)
			data.magic.jobs.lotta[key] = value
			_reject(data, "%s = %s" % [key, JSON.stringify(value)])
	for key in ["jobs", "fern", "unknown"]:
		var malformed := state.data.duplicate(true)
		malformed.magic[key] = []
		_reject(malformed, "malformed magic / " + key)
	for skill in [-1, 0, 2, 0.5, "1", null, true]:
		var untrained := state.data.duplicate(true)
		untrained.skills.enchant = skill
		_reject(untrained, "skill = %s" % JSON.stringify(skill))
	var bad := state.data.duplicate(true)
	bad.erase("magic")
	_reject(bad, "missing magic in format 16")
	bad = state.data.duplicate(true)
	bad.skills.erase("enchant")
	_reject(bad, "missing skill in format 16")
	bad = state.data.duplicate(true)
	bad.magic.jobs.lotta.erase("choice")
	_reject(bad, "missing choice")
	bad = state.data.duplicate(true)
	bad.magic.jobs.lotta.reward = 100
	_reject(bad, "extra reward on commission")
	bad = state.data.duplicate(true)
	bad.magic.jobs.lotta = []
	_reject(bad, "non-object commission")
	bad = state.data.duplicate(true)
	bad.magic.jobs.lotta.followup += 1
	_reject(bad, "skipped first reunion")
	bad = state.data.duplicate(true)
	bad.magic.jobs.lotta.followup -= 1
	_reject(bad, "library as reunion")
	bad = state.data.duplicate(true)
	bad.magic.jobs.shelf = bad.magic.jobs.lotta.duplicate()
	bad.journal.pages.enchanted_shelf = bad.journal.pages.enchanted_lotta
	_reject(bad, "two pieces in one visit")
	bad = state.data.duplicate(true)
	bad.journal.pages.enchanted_lotta = bad.journal.pages.enchanted_watch
	_reject(bad, "wrong world in journal")
	bad = state.data.duplicate(true)
	bad.magic.jobs.erase("lotta")
	_reject(bad, "orphan journal entry")
	bad = state.data.duplicate(true)
	bad.magic.jobs.unknown = bad.magic.jobs.lotta
	_reject(bad, "unknown commission")
	_reject(_format_15(state), "enchanted pages in format 15")


func _recover(state: GameState) -> bool:
	var saves := SaveService.new(directory.path_join("recovery"))
	if not saves.save_game(state).is_empty() or not saves.save_game(state).is_empty():
		return false
	var broken := state.copy()
	broken.data.magic.jobs.chest.followup = 0
	if not _check(not saves.save_game(broken).is_empty() and saves.load_game().state != null, "Refuse to overwrite with missing reunion"):
		return false
	var file := FileAccess.open(saves.path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(broken.data))
	file.close()
	var s := GameSession.new(saves)
	if s.continue_game().is_empty() or s.state != null or not saves.restore_backup().is_empty():
		return false
	return s.continue_game().is_empty() and s.state.data == state.data and JournalRules.pages(s.state) == JournalRules.pages(state)
