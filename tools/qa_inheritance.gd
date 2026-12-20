extends SceneTree
## Boundary cases around the two debts. Full-length campaigns live in qa_balance.gd.

const REAL := "real"
const FANTASY := "fantasy"
const Phase := GameSession.Phase
const CLAIMS := {
	"easy": {"real": 2_000_000, "fantasy": 1_200_000},
	"normal": {"real": 8_000_000, "fantasy": 6_000_000},
	"hard": {"real": 18_000_000, "fantasy": 26_000_000},
	"impossible": {"real": 29_100_000, "fantasy": 32_600_000}
}

var passed: Array[String] = []
var failed: Array[String] = []
var directory: String


class RejectSave extends SaveService:
	var reject := false
	func _replace_file(source: String, destination: String) -> Error:
		return ERR_CANT_CREATE if reject and destination == path else super._replace_file(source, destination)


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


func check(ok: bool, label: String) -> void:
	(passed if ok else failed).append(label)
	if not ok:
		printerr("FAIL: " + label)


func _run() -> void:
	check(GameState.FORMAT_VERSION == 14 and InheritanceRules.DUE_DAY == 366, "Format fourteen, due on day 366")
	check(InheritanceRules.LEVELS == CLAIMS and InheritanceRules.NAMES.impossible == "Unmöglich", "All four advertised debt pairs")
	for level in CLAIMS:
		_test_start(level)
	for first in GameState.WORLDS:
		for paid in [true, false]:
			for other_paid in [true, false]:
				_test_debts(first, paid, other_paid)
		for deferred in [false, true]:
			_test_stay(first, deferred)
	_test_last_sale()
	_test_shop_loss()
	_test_chaos()
	_test_retry()
	_test_validation()
	_test_restore()
	_test_free_play()
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	file.close()
	print("INHERITANCE QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _load(saves: SaveService, initial: GameState) -> GameSession:
	var s := GameSession.new(saves)
	var error := saves.save_game(initial)
	if error.is_empty():
		error = s.continue_game()
	check(error.is_empty(), "Load fixture " + saves.path.get_base_dir().get_file())
	if not error.is_empty():
		printerr(error)
	return s


func _reload(s: GameSession, phase: int) -> bool:
	var before := s.state.data.duplicate(true)
	var bytes := FileAccess.get_file_as_bytes(s.saves.path)
	return s.continue_game().is_empty() and s.phase == phase and s.state.data == before and FileAccess.get_file_as_bytes(s.saves.path) == bytes


func _day(s: GameSession, world: String, place: String) -> bool:
	return s.choose_world(world) and s.visit(place) and s.end_round() and s.finish_event() and s.next_round()


func _terminal(s: GameSession, ending: String, label: String) -> void:
	check(s.phase == Phase.GAME_OVER and s.state.ending() == ending, "Ending " + ending + " / " + label)
	var before := s.state.data.duplicate(true)
	check(not s.choose_world(REAL) and not s.choose_world(FANTASY) and not s.visit("shop") and not s.end_round(), "No further turns / " + label)
	check(not s.read_letter() and not s.stay_here() and not s.resume_journey() and not s.next_round(), "No further decisions / " + label)
	check(s.state.data == before and _reload(s, Phase.GAME_OVER) and s.state.ending() == ending, "Persistent ending / " + label)


func _test_start(level: String) -> void:
	var saves := SaveService.new(directory.path_join("letter-" + level))
	var s := GameSession.new(saves)
	check(not s.new_game("typo") and not saves.has_files(), "Unknown difficulty creates no save / " + level)
	check(s.new_game(level) and s.phase == Phase.LETTER, "Letter before world selection / " + level)
	var data := s.state.data
	check(data.inheritance.difficulty == level and data.inheritance.amounts == CLAIMS[level], "Advertised debts / " + level)
	check(data.inheritance.results == {"real": "open", "fantasy": "open"} and not data.inheritance.letter_read, "Both claims open / " + level)
	check(data.money == {"eur_cent": 0, "fantasy_pfennig": 0} and data.skills.carpentry == 1, "No starting cash, skill one / " + level)
	check(data.inventory.materials == {"pine": 1, "real_iron_nails": 1, "spruce": 1, "fantasy_iron_nails": 1}, "Two sets of materials / " + level)
	check(data.inventory.prototype_ids == ["p000001", "p000002"] and data.prototypes.size() == 2, "Two chairs in storage / " + level)
	check(data.prototypes.p000001.material_ids == ["pine", "real_iron_nails"] and data.prototypes.p000002.material_ids == ["spruce", "fantasy_iron_nails"], "One chair of each origin / " + level)
	check(not s.choose_world(REAL) and not s.visit("shop") and not s.stay_here() and not s.has_unfinished_day(), "Cannot bypass letter / " + level)
	check(_reload(s, Phase.LETTER) and s.read_letter() and not s.read_letter(), "Unread letter reloads and can be acknowledged once / " + level)
	check(_reload(s, Phase.WORLD_SELECTION) and s.state.data.inheritance.letter_read and s.state.data.worlds == data.worlds, "Letter saves without advancing time / " + level)
	check(not s.new_game("other") and _reload(s, Phase.WORLD_SELECTION), "Invalid restart preserves campaign / " + level)
	check(_day(s, FANTASY, "library") and s.state.data.worlds.real.day == 1 and s.state.data.worlds.fantasy.day == 2, "First visit uses only its local day / " + level)


func _fixture() -> GameState:
	var state := InheritanceRules.start("normal")
	var data := state.data
	data.inheritance.letter_read = true
	data.money = {"eur_cent": CLAIMS.normal.real, "fantasy_pfennig": CLAIMS.normal.fantasy}
	for world in GameState.WORLDS:
		data.worlds[world].day = 366
		var id: String = data.inventory.prototype_ids.pop_front()
		data.worlds[world].display[1] = {"prototype_id": id, "price_minor": 2000 if world == REAL else 1500}
	# A third chair is stored in the shared warehouse and belongs to neither shop.
	data.prototypes["stored"] = data.prototypes.p000001.duplicate(true)
	data.prototypes.stored.created_order = 3
	data.next_prototype_id = 4
	data.inventory.prototype_ids.append("stored")
	return state


func _test_debts(first: String, paid: bool, other_paid: bool) -> void:
	var other := FANTASY if first == REAL else REAL
	var currency := GameCatalog.currency(first)
	var second_currency := GameCatalog.currency(other)
	var label := "%s-%s-%s" % [first, str(paid), str(other_paid)]
	var state := _fixture()
	state.data.worlds[other].day = 365
	state.data.money[currency] -= 0 if paid else 1
	state.data.money[second_currency] += 57 if other_paid else -1
	var s := _load(SaveService.new(directory.path_join(label)), state)
	var before := s.state.data.duplicate(true)
	var display_id: String = before.worlds[first].display[1].prototype_id
	check(s.choose_world(first) and s.phase == Phase.SETTLEMENT and s.world_id == first, "Settlement before any action / " + label)
	check(not s.visit("shop") and not s.withdraw(1) and not s.end_round() and not s.has_unfinished_day(), "Settlement is not a shop day / " + label)
	check(s.state.ending().is_empty() and s.state.data.inheritance.results[first] == ("paid" if paid else "lost"), "One outcome remains open / " + label)
	check(s.state.data.money[currency] == (0 if paid else before.money[currency]) and s.state.data.money[second_currency] == before.money[second_currency], "Exact funds or one unit short / " + label)
	check(s.state.data.worlds[first].day == 366 and s.state.data.worlds[first].prices == before.worlds[first].prices and s.state.data.last_summary.is_empty(), "No price refresh, sale or day 367 / " + label)
	check(s.state.data.worlds[other] == before.worlds[other] and s.state.data.inventory == before.inventory and s.state.data.prototypes.has("stored"), "Preserve warehouse and remaining time / " + label)
	check(s.state.data.prototypes.has(display_id) == paid and s.state.data.worlds[first].display.count(null) == (2 if paid else 3), "Only unpaid shop loses its stock / " + label)
	check(s.saves.load_backup().state.data == before, "Backup holds pre-payment save / " + label)
	if not paid:
		check(not s.stay_here(), "Cannot stay in lost world / " + label)
	check(s.resume_journey() and not s.resume_journey() and _reload(s, Phase.WORLD_SELECTION), "Continue with second claim open / " + label)
	var settled := s.state.data.duplicate(true)
	if paid:
		check(s.choose_world(first) and s.phase == Phase.SETTLEMENT and s.resume_journey(), "Revisit paid world / " + label)
	else:
		check(not s.choose_world(first), "Lost world remains closed / " + label)
	check(s.state.data == settled, "Closed world cannot charge twice / " + label)
	check(_day(s, other, "library") and s.state.data.worlds[other].day == 366, "Second world can use its last day / " + label)
	check(s.state.data.worlds[first] == settled.worlds[first] and s.state.data.inheritance.results[other] == "open", "Other clock frozen and no early collection / " + label)
	check(s.choose_world(other) and s.state.data.inheritance.results[other] == ("paid" if other_paid else "lost"), "Second payment result / " + label)
	check(s.state.data.money[second_currency] == (57 if other_paid else before.money[second_currency]) and s.state.data.money[currency] == settled.money[currency], "Only second currency touched / " + label)
	var ending := "partial" if paid != other_paid else ("good" if paid else "debt")
	_terminal(s, ending, label)


func _test_stay(first: String, deferred: bool) -> void:
	var label := "stay-%s-%s" % [first, str(deferred)]
	var other := FANTASY if first == REAL else REAL
	var state := _fixture()
	state.data.worlds[other].day = 60
	var s := _load(SaveService.new(directory.path_join(label)), state)
	check(s.choose_world(first) and s.phase == Phase.SETTLEMENT, "Offer voluntary ending / " + label)
	if deferred:
		check(s.resume_journey() and not s.stay_here() and _day(s, other, "library"), "Use remaining time before decision / " + label)
		check(_reload(s, Phase.WORLD_SELECTION) and s.choose_world(first) and s.phase == Phase.SETTLEMENT, "Return to earlier settlement / " + label)
	var before := s.state.data.duplicate(true)
	check(s.stay_here() and s.state.data.inheritance.results[other] == "abandoned", "Explicitly give up second shop / " + label)
	check(s.state.data.money == before.money and s.state.data.worlds == before.worlds, "No second debit or time advance / " + label)
	_terminal(s, "partial", label)


func _test_last_sale() -> void:
	var state := _fixture()
	state.data.worlds.real.day = 365
	state.data.money.eur_cent -= 1
	var s := _load(SaveService.new(directory.path_join("last-sale")), state)
	check(_day(s, REAL, "shop") and s.state.data.last_summary.day == 365, "Day 365 still allows a normal sale")
	var report: Dictionary = s.state.data.last_summary.duplicate(true)
	var balance: int = s.state.data.money.eur_cent
	check(balance > CLAIMS.normal.real and s.state.data.inheritance.results.real == "open", "Final day's revenue can cover the debt")
	check(_reload(s, Phase.WORLD_SELECTION) and s.choose_world(REAL) and s.state.data.money.eur_cent == balance - CLAIMS.normal.real, "Collection uses saved closing balance")
	check(s.state.data.last_summary == report, "Settlement does not rewrite the last trade report")


func _test_shop_loss() -> void:
	var state := _fixture()
	state.data.worlds.fantasy.day = 70
	state.data.money.eur_cent -= 1
	for index in [0, 2]:
		var id := "mixed%d" % index
		state.data.prototypes[id] = {"recipe_id": "kitchen_chair", "material_ids": ["oak", "magic_nails"],
			"quality": 20, "created_order": state.data.next_prototype_id, "analyzed": false}
		state.data.next_prototype_id += 1
		state.data.worlds.real.display[index] = {"prototype_id": id, "price_minor": 5000}
	var key := ChaosRules.variant_key(state.data.prototypes.mixed0)
	state.data.worlds.real.familiarity[key] = {"reduction": 3, "streak": 2}
	var s := _load(SaveService.new(directory.path_join("full-shop")), state)
	check(s.choose_world(REAL) and s.resume_journey() and _reload(s, Phase.WORLD_SELECTION), "Persist loss of a full shop")
	check(s.state.data.worlds.real.display == [null, null, null] and s.state.data.prototypes.size() == 2, "All three displayed prototypes removed")
	check(s.state.data.worlds.real.familiarity[key] == {"reduction": 3, "streak": 0}, "Loss interrupts only the unfinished familiarity streak")
	check(s.state.data.prototypes.has("stored") and s.state.data.prototypes.has("p000002"), "Storage and opposite display remain usable")
	check(s.choose_world(FANTASY) and s.visit("shop") and s.withdraw(1), "Continue trade in remaining world")
	check(s.craft("kitchen_chair", ["pine", "fantasy_iron_nails"]), "Use shared warehouse after shop loss")
	var id: String = s.state.data.inventory.prototype_ids.back()
	check(s.exhibit(id, 0, 2000) and s.end_round() and s.finish_event() and s.next_round(), "Use both balances for mixed production")
	check(s.state.data.money.eur_cent < state.data.money.eur_cent and s.state.data.worlds.real.day == 366, "Remaining euros fund sales without reopening the lost shop")


func _test_chaos() -> void:
	var state := _fixture()
	state.data.worlds.real.day = 365
	state.data.worlds.real.chaos = 99
	state.data.inventory.prototype_ids.append("p000001")
	for index in 3:
		var id := "risk%d" % index
		state.data.prototypes[id] = {"recipe_id": "padded_chair", "material_ids": ["moonwood", "rune_nails", "fairy_silk"],
			"quality": 30, "created_order": 4 + index, "analyzed": false}
		state.data.worlds.real.display[index] = {"prototype_id": id, "price_minor": 10000}
	state.data.next_prototype_id = 7
	var s := _load(SaveService.new(directory.path_join("chaos")), state)
	check(s.choose_world(FANTASY) and s.resume_journey(), "First debt already paid before chaos")
	check(_day(s, REAL, "library") and s.state.data.worlds.real.day == 366 and s.state.data.worlds.real.chaos == 100, "Chaos reaches 100 as second debt comes due")
	check(s.state.data.inheritance.results.real == "open" and s.state.data.money.eur_cent == CLAIMS.normal.real, "Chaos prevents final collection")
	_terminal(s, "chaos", "chaos outranks earlier payment")


func _reject_twice(s: GameSession, action: Callable, label: String) -> void:
	var saves := s.saves as RejectSave
	var bytes := FileAccess.get_file_as_bytes(saves.path)
	var before := s.state.data.duplicate(true)
	var phase := s.phase
	var world := s.world_id
	saves.reject = true
	check(not action.call() and not action.call(), "Repeated write failures / " + label)
	check(s.phase == phase and s.world_id == world and s.state.data == before, "Live state unchanged / " + label)
	check(FileAccess.get_file_as_bytes(saves.path) == bytes and saves.load_game().state.data == before, "Save remains intact / " + label)
	saves.reject = false
	check(action.call() and saves.load_game().state.data == s.state.data, "Successful retry / " + label)


func _test_retry() -> void:
	var saves := RejectSave.new(directory.path_join("retry"))
	var s := GameSession.new(saves)
	saves.reject = true
	check(not s.new_game() and s.state == null and not saves.has_files(), "Failed initial save creates no campaign")
	saves.reject = false
	check(s.new_game() and s.state.data.inheritance.difficulty == "normal", "Retry starts on normal by default")
	_reject_twice(s, s.read_letter, "letter")
	check(s.phase == Phase.WORLD_SELECTION and not s.read_letter(), "Letter acknowledged exactly once")
	s = _load(saves, _fixture())
	_reject_twice(s, s.choose_world.bind(REAL), "first payment")
	check(s.state.data.money.eur_cent == 0 and s.state.data.inheritance.results.real == "paid", "Retry debits euros once")
	_reject_twice(s, s.stay_here, "voluntary ending")
	_terminal(s, "partial", "voluntary retry")
	_reject_twice(s, s.new_game.bind("hard"), "restart from ending")
	check(s.phase == Phase.LETTER and s.state.data.inheritance.amounts == CLAIMS.hard, "Restart resets campaign and changes difficulty")
	var insolvent := _fixture()
	insolvent.data.money.fantasy_pfennig -= 1
	s = _load(saves, insolvent)
	_reject_twice(s, s.choose_world.bind(FANTASY), "lost shop")
	check(not s.state.data.prototypes.has("p000002") and s.state.data.prototypes.has("stored"), "Retry removes only the lost shop's display")
	check(s.resume_journey(), "Continue after failed debt")
	_reject_twice(s, s.choose_world.bind(REAL), "final payment")
	_terminal(s, "partial", "final retry")


func _invalid(state: GameState, label: String) -> void:
	var decoded := GameState.decode(state.data)
	check(decoded.state == null and not decoded.error.is_empty(), "Reject invalid " + label)


func _test_validation() -> void:
	var state := _fixture()
	state.data.erase("inheritance")
	_invalid(state, "missing inheritance data")
	for value in [null, 1, [], "free"]:
		state = _fixture()
		state.data.inheritance = value
		_invalid(state, "contract type " + str(value))
	for field in ["difficulty", "letter_read", "amounts", "results"]:
		state = _fixture()
		state.data.inheritance.erase(field)
		_invalid(state, "missing " + field)
	for change in [{"difficulty": "heroic"}, {"difficulty": "easy"}, {"letter_read": 1}, {"letter_read": false},
			{"amounts": []}, {"amounts": {"real": 8000000}}, {"results": {"real": "open"}}, {"results": null}]:
		state = _fixture()
		state.data.inheritance.merge(change, true)
		_invalid(state, str(change))
	for world in GameState.WORLDS:
		for amount in [0, -1, 0.5, "12", null, CLAIMS.normal[world] + 1]:
			state = _fixture()
			state.data.inheritance.amounts[world] = amount
			_invalid(state, "%s amount %s" % [world, str(amount)])
		for result in ["won", "abandoned", "lost", 1, null]:
			state = _fixture()
			state.data.inheritance.results[world] = result
			_invalid(state, "%s result %s with full display and other claim open" % [world, str(result)])
		state = _fixture()
		state.data.worlds[world].day = 367
		_invalid(state, "past due date " + world)
		state.data.worlds[world].day = 365
		state.data.inheritance.results[world] = "paid"
		_invalid(state, "early payment " + world)
		state = _fixture()
		state.data.money[GameCatalog.currency(world)] = 0
		state = InheritanceRules.settle(state, world)
		state.data.worlds[world].day = 365
		_invalid(state, "early default " + world)


func _test_restore() -> void:
	var saves := SaveService.new(directory.path_join("restore"))
	var state := _fixture()
	var s := _load(saves, state)
	check(s.choose_world(REAL) and s.resume_journey(), "Save first payment with a valid recovery copy")
	var before := s.state.data.duplicate(true)
	var invalid := before.duplicate(true)
	invalid.inheritance.amounts.real = 0
	var file := FileAccess.open(saves.path, FileAccess.WRITE)
	file.store_string(JSON.stringify(invalid))
	file.close()
	check(not s.continue_game().is_empty() and s.state.data == before, "Corrupted claim cannot replace a live campaign")
	check(saves.load_backup().state.data == state.data and saves.restore_backup().is_empty(), "Restore valid pre-payment save")
	check(s.continue_game().is_empty() and s.state.data == state.data, "Restoration brings back the original debt and full wallet")
	check(s.choose_world(REAL) and s.state.data == before, "Collection after restore reproduces a single payment")


func _test_free_play() -> void:
	var saves := SaveService.new(directory.path_join("legacy"))
	var old := _fixture().data
	old.erase("inheritance")
	old.format_version = 5
	old.worlds.fantasy.day = 500
	DirAccess.make_dir_recursive_absolute(saves.path.get_base_dir())
	var file := FileAccess.open(saves.path, FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	var bytes := FileAccess.get_file_as_bytes(saves.path)
	var s := GameSession.new(saves)
	check(s.continue_game().is_empty() and s.phase == Phase.WORLD_SELECTION and s.state.data.inheritance.is_empty(), "Format five loads into free play without letter")
	check(s.state.data.money == old.money and s.state.data.worlds == old.worlds and s.state.data.inventory == old.inventory, "Migration preserves clocks, cash and goods")
	check(FileAccess.get_file_as_bytes(saves.path) == bytes, "Loading leaves format five on disk")
	check(_day(s, REAL, "library") and s.state.data.worlds.real.day == 367 and s.state.data.money == old.money, "Free play crosses day 366 without collection")
	check(FileAccess.get_file_as_bytes(saves.path + ".bak") == bytes and _reload(s, Phase.WORLD_SELECTION), "First format six save preserves the format five backup")
	check(_day(s, FANTASY, "shop") and s.state.data.worlds.fantasy.day == 501 and s.state.data.last_summary.income.fantasy_pfennig > 0, "Migrated fantasy shop trades after day 500")
	check(s.state.ending().is_empty() and s.state.data.inheritance.is_empty() and _reload(s, Phase.WORLD_SELECTION), "Free play stays free after restart")
