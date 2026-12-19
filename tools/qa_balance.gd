extends SceneTree
## Play three full campaigns from the inheritance through both payments.
## Use only public game actions and isolated on-disk saves, never seeded balances.

const REAL := "real"
const FANTASY := "fantasy"
const CHAIR := "kitchen_chair"
const TABLE := "side_table"
const CHEST := "wooden_chest"
const PADDED := "padded_chair"
const CURRENCIES := ["eur_cent", "fantasy_pfennig"]

var directory: String
var session: GameSession
var run: Dictionary
var runs: Array[Dictionary] = []
var passed: Array[String] = []
var failed: Array[String] = []


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or args[0].is_empty():
		printerr("Pass an isolated output directory after --")
		quit(1)
		return
	directory = args[0].path_join("run-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		printerr("Cannot create " + directory)
		quit(1)
		return
	_run.call_deferred()


func _run() -> void:
	for level in ["easy", "normal", "hard"]:
		_campaign(level)
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if file == null:
		printerr("Cannot write balance report")
		quit(1)
		return
	file.store_string(JSON.stringify({"passed": passed, "failed": failed, "campaigns": runs}, "\t"))
	file.close()
	print("BALANCE QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _check(ok: bool, label: String) -> bool:
	var line: String = run.level + " / " + label
	if ok:
		passed.append(line)
	else:
		failed.append(line)
		printerr("FAIL: " + line)
	return ok


func _campaign(level: String) -> void:
	run = {"level": level, "turns": 0, "shop_days": {"real": 0, "fantasy": 0}, "first_funded_day": 0,
		"import_days": 0, "opening_days_per_week": 6 if level == "hard" else 5}
	runs.append(run)
	var saves := SaveService.new(directory.path_join(level))
	session = GameSession.new(saves)
	session.save_failed.connect(func(message: String): printerr(message))
	session.action_failed.connect(func(message: String): printerr(message))
	if not _check(not saves.has_files() and session.new_game(level) and session.read_letter(), "New game and letter"):
		return
	var inheritance: Dictionary = session.state.data.inheritance
	run.amounts = inheritance.amounts.duplicate()
	if not _check(inheritance.difficulty == level and session.state.data.money == {"eur_cent": 0, "fantasy_pfennig": 0}, "Selected difficulty and empty wallets"):
		return
	if not _check(_start_trading(), "Inherited chairs, replacement stock and first five days"):
		return
	if level == "normal" and not _check(_local_furniture(), "Three local products at analyzed prices"):
		return
	if level == "hard" and not _check(_imports(), "Three cross-world offers per shop"):
		return
	var first: int = session.state.data.worlds.real.day
	if not _check(first == session.state.data.worlds.fantasy.day, "Both shops set up by day %d" % (first - 1)):
		return
	for day in range(first, 366):
		var place := "shop" if (day - first) % 7 < run.opening_days_per_week else "library"
		for world in GameState.WORLDS:
			if not (_enter(world, place) and _finish()):
				_check(false, "%s day %d at %s" % [world, day, place])
				return
		var money: Dictionary = session.state.data.money
		if run.first_funded_day == 0 and money.eur_cent >= run.amounts.real and money.fantasy_pfennig >= run.amounts.fantasy:
			run.first_funded_day = day
	if not _check(run.turns == 730 and session.state.data.worlds.real.day == 366 and session.state.data.worlds.fantasy.day == 366, "365 ordinary days in each world"):
		return
	if not _check((run.import_days > 0) == (level == "hard"), "Foreign production costs only on hard"):
		return
	run.before_payment = session.state.data.money.duplicate()
	if not _check(run.first_funded_day > 0 and session.state.data.inheritance.results == {"real": "open", "fantasy": "open"}, "Both debts funded and still open"):
		return
	_settle(level != "easy")


func _enter(world: String, place: String) -> bool:
	return session.choose_world(world) and session.visit(place)


func _finish() -> bool:
	if not (session.end_round() and session.finish_event() and session.next_round()):
		return false
	var report: Dictionary = session.state.data.last_summary
	if session.phase != GameSession.Phase.WORLD_SELECTION or not report.dumping.offers.is_empty():
		return false
	run.turns += 1
	if report.location_id == "shop":
		run.shop_days[report.world_id] += 1
	var foreign := "fantasy_pfennig" if report.world_id == REAL else "eur_cent"
	if report.costs[foreign] > 0:
		run.import_days += 1
	# All transactions in these strategies are purchases. Check the two currencies independently.
	var expected: Dictionary = report.start_money.duplicate()
	for entry in report.transactions:
		expected[entry.currency] -= entry.amount
	for currency in CURRENCIES:
		expected[currency] += report.income[currency] - report.costs[currency]
	return expected == report.end_money and expected == session.state.data.money


func _materials(world: String) -> Array:
	return ["pine", "real_iron_nails"] if world == REAL else ["spruce", "fantasy_iron_nails"]


func _put(recipe: String, materials: Array, slot: int, price: int = 0) -> bool:
	if not session.craft(recipe, materials):
		return false
	var id: String = session.state.data.inventory.prototype_ids.back()
	if price == 0:
		if not session.analyze(id):
			return false
		price = TradeRules.value(session.state.data.prototypes[id], session.world_id)
	return session.exhibit(id, slot, price)


func _buy(world: String, merchant: String, items: Dictionary) -> bool:
	if not _enter(world, merchant):
		return false
	for id in items:
		if not session.buy_material(id, items[id]):
			return false
	return _finish()


func _library(world: String, books: Array = [], skill: String = "carpentry") -> bool:
	if not _enter(world, "library") or (skill != "" and not session.learn(skill)):
		return false
	for recipe in books:
		if not session.buy_recipe(recipe):
			return false
	return _finish()


func _start_trading() -> bool:
	for day in range(1, 6):
		for world in GameState.WORLDS:
			if not _enter(world, "shop"):
				return false
			var price := 2000 if world == REAL else 1500
			if day == 1 and not session.exhibit("p000001" if world == REAL else "p000002", 0, price):
				return false
			if day == 2 and not _put(CHAIR, _materials(world), 0, price):
				return false
			if not _finish():
				return false
	return session.state.data.money == {"eur_cent": 29600, "fantasy_pfennig": 12000}


func _local_furniture() -> bool:
	if not _library(REAL, [TABLE, CHEST]) or not _library(FANTASY, [], "analysis"):
		return false
	for index in 4:
		if not _library(REAL) or not _library(FANTASY):
			return false
	for world in GameState.WORLDS:
		var ids := _materials(world)
		if not _buy(world, "sawmill", {ids[0]: 3}) or not _buy(world, "smith", {ids[1]: 3}):
			return false
		if not _enter(world, "shop") or not session.withdraw(0):
			return false
		if not _put(CHAIR, ids, 0) or not _put(TABLE, ids, 1) or not _put(CHEST, ids, 2) or not _finish():
			return false
	return true


func _imports() -> bool:
	if not _buy(REAL, "sawmill", {"pine": 2, "oak": 2, "beech": 1}):
		return false
	if not _buy(REAL, "smith", {"real_iron_nails": 2, "steel_nails": 1, "stainless_nails": 1}):
		return false
	if not _buy(REAL, "tailor", {"linen": 2}):
		return false
	for index in 3:
		if not _enter(REAL, "shop") or not _finish():
			return false
	# Build each prototype at its intended skill. Later training affects only new goods.
	if not _library(FANTASY, [CHEST], "") or not _enter(FANTASY, "shop") or not session.withdraw(0):
		return false
	if not _put(CHEST, ["beech", "stainless_nails"], 0, 13999) or not _finish():
		return false
	if not _buy(FANTASY, "smith", {"rune_nails": 2}) or not _buy(FANTASY, "sawmill", {"spruce": 1}):
		return false
	if not _library(FANTASY, [PADDED, TABLE]):
		return false
	for index in 4:
		if not _library(FANTASY):
			return false
	if not _enter(REAL, "shop") or not session.withdraw(0) or not _put(CHEST, ["pine", "rune_nails"], 0, 14666) or not _finish():
		return false
	if not _library(REAL) or not _library(REAL) or not _enter(REAL, "shop"):
		return false
	if not _put(TABLE, ["oak", "rune_nails"], 1, 20000) or not _finish() or not _library(REAL):
		return false
	if not _enter(FANTASY, "shop") or not _put(PADDED, ["pine", "real_iron_nails", "linen"], 1, 12000) or not _finish():
		return false
	if not _enter(REAL, "shop") or not _put(PADDED, ["spruce", "real_iron_nails", "linen"], 2, 11829) or not _finish():
		return false
	return _library(FANTASY) and _enter(FANTASY, "shop") and _put(TABLE, ["oak", "steel_nails"], 2, 16000) and _finish()


func _reload(phase: int) -> bool:
	var before := session.state.data.duplicate(true)
	session = GameSession.new(session.saves)
	return session.continue_game().is_empty() and session.phase == phase and session.state.data == before


func _settle(reload: bool) -> void:
	if reload and not _check(_reload(GameSession.Phase.WORLD_SELECTION), "Continue before first payment"):
		return
	var expected: Dictionary = run.before_payment.duplicate()
	expected.eur_cent -= run.amounts.real
	if not _check(session.choose_world(REAL) and session.phase == GameSession.Phase.SETTLEMENT, "First creditor visit"):
		return
	if not _check(session.state.data.money == expected and session.state.data.inheritance.results == {"real": "paid", "fantasy": "open"}, "First payment debits only euros"):
		return
	if reload:
		if not _check(_reload(GameSession.Phase.WORLD_SELECTION) and session.choose_world(REAL) and session.phase == GameSession.Phase.SETTLEMENT and session.state.data.money == expected, "Review after reload without another payment"):
			return
	if not _check(session.resume_journey() and session.phase == GameSession.Phase.WORLD_SELECTION, "Continue to second creditor"):
		return
	expected.fantasy_pfennig -= run.amounts.fantasy
	if not _check(session.choose_world(FANTASY) and session.phase == GameSession.Phase.GAME_OVER and session.state.ending() == "good", "Good ending"):
		return
	if not _check(session.state.data.money == expected and session.state.data.inheritance.results == {"real": "paid", "fantasy": "paid"}, "Both claims paid exactly once"):
		return
	run.after_payment = session.state.data.money.duplicate()
	run.ending = session.state.ending()
	_check(_reload(GameSession.Phase.GAME_OVER) and session.state.ending() == "good", "Good ending persists")
	print(JSON.stringify(run))
