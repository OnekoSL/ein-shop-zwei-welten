extends SceneTree
## --headless --path game --script <absolute>/tools/qa_year.gd -- <isolated directory>
## Fixtures jump to local calendar boundaries. The transactions, day reports,
## relationship changes and disk writes all go through GameSession.

const DATES := {
	"real": {"hall": 43, "jubilee": 134, "flood": 225, "home": 330},
	"fantasy": {"spirits": 57, "royal": 148, "dragon": 239, "stars": 344}
}

var directory := ""
var passed: Array[String] = []
var failed: Array[String] = []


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


func _check(ok: bool, label: String) -> bool:
	if ok:
		passed.append(label)
	else:
		printerr("FAIL: ", label)
		failed.append(label)
	return ok


func _run() -> void:
	seed(1010)
	for world in DATES:
		for id in DATES[world]:
			_check(_window(world, id, DATES[world][id]), "Local calendar and deadlines / " + id)
	_check(_parallel(), "Two independent commitments and missed deadline")
	_check(_trade(), "Migration, sales, gift, persistence and future discount")
	var report := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if report == null:
		quit(1)
		return
	report.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	report.close()
	print("YEAR QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _window(world: String, id: String, first: int) -> bool:
	var state := GameState.new()
	var local: Dictionary = state.data.worlds[world]
	var last := first + 6
	if YearEvents.last_day(world, id) != last:
		return false
	for day in range(first - 1, last + 2):
		local.day = day
		var active := day >= first and day <= last
		var expected := "upcoming" if day < first else ("start" if day < last else ("late" if day == last else "missed"))
		if YearEvents.active(world, day) != (id if active else "") or YearEvents.status(state, world, id) != expected:
			return false
		if YearEvents.start(state.copy(), world, id, 0) != (expected == "start"):
			return false
	for day in [-1, 0, first + 365, GameState.MAX_VALUE]:
		local.day = day
		if not YearEvents.active(world, day).is_empty() or YearEvents.start(state, world, id, 0) \
				or YearEvents.status(state, world, id) != ("missed" if day > last else "upcoming"):
			return false
	return true


func _session(name: String, state: GameState) -> GameSession:
	var s := GameSession.new(SaveService.new(directory.path_join(name)))
	if not s.saves.save_game(state).is_empty() or not s.continue_game().is_empty():
		return null
	return s


func _next(s: GameSession) -> bool:
	if not s.end_round() or not s.finish_event() or not s.next_round():
		return false
	var snapshot := s.state.data
	return s.continue_game().is_empty() and s.state.data == snapshot


func _parallel() -> bool:
	var state := GameState.new()
	state.data.worlds.real.day = 48
	state.data.worlds.fantasy.day = 62
	var s := _session("parallel", state)
	if s == null or s.start_highlight("hall", 0) or not s.choose_world("real") or s.start_highlight("hall", 0) \
			or not s.visit("library"):
		return false
	var before := s.state.data.duplicate(true)
	_check(not s.start_highlight("hall", -1) and not s.start_highlight("hall", 2) and not s.start_highlight("missing", 0) \
			and not s.start_highlight("spirits", 1) and not s.start_highlight("home", 0) \
			and not s.finish_highlight("hall", "work") and s.state.data == before, "Reject wrong route, world, date or missing start")
	if not s.start_highlight("hall", 1):
		return false
	before = s.state.data.duplicate(true)
	_check(YearEvents.status(s.state, "real", "hall") == "waiting" and not s.start_highlight("hall", 0) \
			and not s.finish_highlight("hall", "work") and s.state.data == before, "No same-day completion or route change")
	if not _next(s) or not s.choose_world("fantasy") or not s.visit("smith") or not s.start_highlight("spirits", 0) or not _next(s):
		return false
	_check(YearEvents.status(s.state, "real", "hall") == "finish" and YearEvents.status(s.state, "fantasy", "spirits") == "finish" \
			and s.state.data.worlds.real.day == 49 and s.state.data.worlds.fantasy.day == 63, "Both windows remain open on the local last day")
	if not s.choose_world("fantasy") or not s.visit("weekly"):
		return false
	before = s.state.data.duplicate(true)
	_check(not s.finish_highlight("hall", "work") and not s.finish_highlight("spirits", "cash") \
			and not s.finish_highlight("spirits", "gift") and s.state.data == before, "Wrong world, unknown help and absent material preserve the offer")
	if not s.finish_highlight("spirits", "work") or not _next(s):
		return false
	_check(s.state.data.last_summary.has("weekly") and s.state.data.last_summary.highlight == {"id": "spirits", "stage": "finish"} \
			and s.state.data.worlds.fantasy.rivals.relations == [1, 0] and s.state.data.worlds.real.rivals.relations == [0, 0],
			"Market report and local relationship after personal help")
	if not s.choose_world("real") or not s.visit("weekly") or not _next(s):
		return false
	return not s.state.data.last_summary.has("highlight") and s.state.data.year.real.hall.finish == 0 \
		and YearEvents.status(s.state, "real", "hall") == "missed" and s.choose_world("real") and s.visit("shop") \
		and not s.finish_highlight("hall", "work") and not s.start_highlight("hall", 1) and _next(s)


func _migration(data: Dictionary) -> GameState:
	# Strip only fields introduced since these formats. Keep a real sale,
	# its ledger row, the inheritance and different local days.
	var migrated: GameState
	var old := data.duplicate(true)
	old.erase("year")
	for version in [14, 13]:
		old.format_version = version
		if version == 13:
			old.erase("restoration")
			old.skills.erase("repair")
		var result := SaveService.decode_text(JSON.stringify(old))
		if not _check(result.state != null and result.state.data == data \
				and result.state.data.year == {"real": {}, "fantasy": {}}, "Existing trade survives migration / %d" % version):
			return null
		if version == 14:
			migrated = result.state
	return migrated


func _trade() -> bool:
	# A sale before the project, one on each project visit and a rival
	# promotion the very next morning. Compare to the same shop without help.
	var state := InheritanceRules.start("impossible")
	state.data.inheritance.letter_read = true
	state.data.worlds.real.day = 43
	state.data.worlds.fantasy.day = 61
	state.data.money.fantasy_pfennig = 10000
	var s := _session("previous", state)
	if s == null or not s.choose_world("fantasy") or not s.visit("shop") or not s.exhibit("p000002", 0, 1500) or not _next(s):
		return false
	var migrated := _migration(s.state.data)
	if migrated == null:
		return false
	var control := _session("ordinary", migrated)
	s = _session("gift", migrated)
	if s == null or control == null:
		return false
	for stage in ["start", "finish"]:
		if not control.choose_world("fantasy", true) or not _next(control) or not s.choose_world("fantasy", true):
			return false
		if stage == "start":
			if not s.start_highlight("spirits", 0):
				return false
		else:
			if not s.finish_highlight("spirits", "gift"):
				return false
			_check(not s.finish_highlight("spirits", "work") and not s.start_highlight("spirits", 1) \
					and s.state.data.worlds.fantasy.rivals.relations == [0, 0] and not s.state.data.inventory.materials.has("spruce"),
					"Gift spent once, relationship still unchanged at closing time")
			var disk := s.saves.load_game()
			_check(disk.state != null and disk.state.data.inventory.materials.spruce == 1 \
					and disk.state.data.year.fantasy.spirits.finish == 0, "An unfinished day stays off disk")
		if not _next(s):
			return false
		var summary: Dictionary = s.state.data.last_summary.duplicate(true)
		_check(summary.get("highlight") == {"id": "spirits", "stage": stage}, "Report records the correct stage / " + stage)
		summary.erase("highlight")
		_check(summary == control.state.data.last_summary and not summary.sales.is_empty() and summary.income.fantasy_pfennig > 0 \
				and s.state.data.ledger == control.state.data.ledger and s.state.data.money == control.state.data.money,
				"Unchanged sales, ledger and wallets / " + stage)
	_reject_edits(s.state.data)
	var backup := s.saves.load_backup()
	_check(backup.state != null and backup.state.data.year.fantasy.spirits.finish == 0 \
			and backup.state.data.inventory.materials.spruce == 1, "Backup retains first visit and unspent gift")
	_check(YearEvents.status(s.state, "fantasy", "spirits") == "done" and s.state.data.year.fantasy.spirits \
			== {"start": 62, "finish": 63, "path": 0, "help": "gift"} and s.state.data.worlds.fantasy.rivals.relations == [2, 0] \
			and RivalRules.promotion(s.state, "fantasy").get("percent") == 1 \
			and RivalRules.promotion(control.state, "fantasy").get("percent") == 3, "Only the next promotion sees the gift")
	if not s.choose_world("fantasy", true) or s.finish_highlight("spirits", "gift") or not _next(s):
		return false
	return not s.state.data.last_summary.has("highlight") and s.state.data.worlds.fantasy.rivals.relations == [2, 0] \
		and YearEvents.echo(s.state, "fantasy", 1) == YearEvents.EVENTS.spirits.paths[0].later


func _reject(data: Dictionary, label: String) -> void:
	var decoded := SaveService.decode_text(JSON.stringify(data))
	_check(decoded.state == null and not decoded.error.is_empty(), "Reject altered save / " + label)


func _reject_edits(data: Dictionary) -> void:
	var bad := data.duplicate(true)
	bad.erase("year")
	_reject(bad, "missing chronicle in current format")
	bad = data.duplicate(true)
	bad.year.real = []
	_reject(bad, "wrong world structure")
	bad = data.duplicate(true)
	bad.year = null
	_reject(bad, "empty chronicle")
	bad = data.duplicate(true)
	bad.year.real.spirits = bad.year.fantasy.spirits
	_reject(bad, "project in another world")
	bad = data.duplicate(true)
	bad.year.fantasy.spirits = "complete"
	_reject(bad, "wrong record type")
	var invalid := {
		"path": [-1, 2, 0.5, "0", true], "start": [-1, 0, 56, 57, 63, 64, null, GameState.MAX_VALUE, 1e40],
		"finish": [-1, 0, 62, 64, 63.5, GameState.MAX_VALUE, 1e40],
		"help": ["", "cash", null, false, 0, [], {}], "bonus": [500]
	}
	for key in invalid:
		for value in invalid[key]:
			bad = data.duplicate(true)
			bad.year.fantasy.spirits[key] = value
			_reject(bad, "spirits.%s = %s" % [key, JSON.stringify(value)])
	for day in [-1, 0, GameState.MAX_VALUE, GameState.MAX_VALUE + 1, 1e40]:
		bad = data.duplicate(true)
		bad.worlds.fantasy.day = day
		_reject(bad, "local day = " + str(day))
	for help in [false, 0, ["gift"], {}, null]:
		bad = data.duplicate(true)
		bad.year.fantasy.spirits.finish = 0
		bad.year.fantasy.spirits.help = help
		bad.last_summary.erase("highlight")
		_reject(bad, "pending help = " + JSON.stringify(help))
	bad = data.duplicate(true)
	bad.ledger.entries.remove_at(1)
	_reject(bad, "start missing in ledger")
	bad = data.duplicate(true)
	bad.last_summary.erase("highlight")
	_reject(bad, "missing completion in report")
	for fake in [{}, {"id": "spirits", "stage": "start"}, {"id": "royal", "stage": "finish"},
			{"id": "spirits", "stage": "finish", "cash": 10}, {"id": 0, "stage": []}, "finish", [], null]:
		bad = data.duplicate(true)
		bad.last_summary.highlight = fake
		_reject(bad, "report = " + str(fake))
