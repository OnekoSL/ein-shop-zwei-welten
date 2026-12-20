extends SceneTree
## Godot --headless --path game --script <absolute>/tools/qa_finds.gd -- <isolated output>
## Free-play fixtures choose the seed and starting cash. Purchases, repairs,
## storage, market transactions and all daily saves use the public session.

var directory := ""
var passed: Array[String] = []
var failed: Array[String] = []
const FUNDS := 80000


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or args[0].is_empty():
		quit(1)
		return
	directory = args[0].path_join("run-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		quit(1)
		return
	_run.call_deferred()


func _check(success: bool, label: String) -> bool:
	(passed if success else failed).append(label)
	if not success:
		printerr("FAIL: ", label)
	return success


func _run() -> void:
	_schedule()
	_check(_empty_wallet(), "No purchase without cash")
	_check(_defect(), "Irreparable woodworm")
	_check(_trio(), "Decorate, replace and sell alongside a new chair")
	_check(_twins(), "Two distinct finds can share one ledger variant")
	for path in [["real", "plain", "desk", 0], ["fantasy", "plain", "rocker", 1],
			["real", "rare", "desk", 1], ["fantasy", "rare", "rocker", 0],
			["real", "rare", "mirror", 1], ["fantasy", "rare", "cabinet", 1], ["real", "rare", "chest", 0]]:
		_check(_route(path[0], path[1], path[2], path[3]), "Complete sale / " + str(path))
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	file.close()
	print("FINDS QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _schedule() -> void:
	for world in GameState.WORLDS:
		var kinds := {}
		var variety := {}
		var state := GameState.new()
		var valid := true
		for roll in 80:
			state.data.event_seed = roll
			for day in range(1, 50):
				state.data.worlds[world].day = day
				var lot := RestorationRules.offer(state, world)
				if lot.is_empty():
					valid = valid and day not in [7, 35]
					if day % 7 == 0:
						variety["absent"] = true
					continue
				var inside := RestorationRules.condition(state, lot)
				valid = valid and day % 7 == 0 and lot == RestorationRules.offer(state.copy(), world) \
					and lot.origin == world and lot.bought == day and lot.price >= 1600 and lot.price <= 4100 \
					and not (day in [7, 35] and inside == "worm")
				kinds[lot.kind] = true
				variety[inside] = true
		_check(valid and kinds.size() == 5 and variety.size() == 4, "Both guaranteed dates, optional visits and variety / " + world)


func _seed(world: String, day: int, inside: String, kind := "") -> int:
	# Determine a suitable campaign before playing. There are no rerolls within a game.
	var state := GameState.new()
	state.data.worlds[world].day = day
	for seed_value in 5000:
		state.data.event_seed = seed_value
		var lot := RestorationRules.offer(state, world)
		if not lot.is_empty() and (kind == "" or lot.kind == kind) and RestorationRules.condition(state, lot) == inside:
			return seed_value
	return -1


func _start(id: String, seed_value: int, cash := FUNDS) -> GameSession:
	var initial := GameState.new()
	initial.data.event_seed = seed_value
	initial.data.money = {"eur_cent": cash, "fantasy_pfennig": cash}
	var s := GameSession.new(SaveService.new(directory.path_join(id)))
	s.save_failed.connect(func(message): printerr(message))
	if not s.saves.save_game(initial).is_empty() or not s.continue_game().is_empty():
		return null
	return s


func _enter(s: GameSession, world: String, location := "shop") -> bool:
	return s.choose_world(world) and s.visit(location)


func _next(s: GameSession) -> bool:
	if not s.end_round() or not s.finish_event() or not s.next_round():
		return false
	var snapshot := s.state.data.duplicate(true)
	return s.continue_game().is_empty() and snapshot == s.state.data


func _market(s: GameSession, world: String, day: int) -> bool:
	while s.state.data.worlds[world].day < day:
		if not _enter(s, world, "library") or not _next(s):
			return false
	return s.state.data.worlds[world].day == day and _enter(s, world, "weekly")


func _lesson(s: GameSession) -> bool:
	return _enter(s, "fantasy", "library") and s.learn("repair") and not s.learn("repair") and _next(s)


func _buy_material(s: GameSession, material: String, units := 1) -> bool:
	var item := GameCatalog.material(material)
	return _enter(s, item.world, item.merchant) and s.buy_material(material, units) and _next(s)


func _empty_wallet() -> bool:
	var s := _start("broke", 33, 0)
	if s == null or not _market(s, "real", 7):
		return false
	var id: String = RestorationRules.offer(s.state, "real").id
	var before := s.state.data.duplicate(true)
	return not s.buy_find(id) and before == s.state.data and _next(s) and s.state.data.restoration.finds.is_empty()


func _purchase(s: GameSession, world: String, day: int) -> String:
	if not _market(s, world, day):
		return ""
	var lot := RestorationRules.offer(s.state, world)
	if lot.is_empty():
		return ""
	var id: String = lot.id
	var currency := GameCatalog.currency(world)
	var before: int = s.state.data.money[currency]
	if not _check(not s.buy_find("other") and s.buy_find(id) and not s.buy_find(id) and not s.inspect_piece(id) \
			and RestorationRules.offer(s.state, world).is_empty() and _next(s), "One purchase / " + id):
		return ""
	var row: Array = s.state.data.ledger.entries.back()
	if not _check(s.state.data.money[currency] == before - lot.price and row[LedgerRules.PURCHASES] == lot.price \
			and row[LedgerRules.RENT] == 0 and s.state.data.restoration.finds[id].route == RestorationRules.NOT_SEEN \
			and id not in RestorationRules.for_sale(s.state), "Cash, receipt and hidden state / " + id):
		return ""
	return id


func _defect() -> bool:
	var s := _start("worm", _seed("fantasy", 14, "worm"))
	if s == null or not _lesson(s) or not _buy_material(s, "oak") or not _buy_material(s, "spruce"):
		return false
	var id := _purchase(s, "fantasy", 14)
	if id.is_empty() or not _enter(s, "real") or not s.inspect_piece(id):
		return false
	var before := s.state.data.duplicate(true)
	var info := RestorationRules.piece(s.state, "real", id)
	if not _check(info.broken and info.clue == RestorationRules.WORM and not s.restore_piece(id, 0) \
			and not s.restore_piece(id, 1) and not s.decorate(id, 0) and s.state.data == before and _next(s), "Defect costs no timber and cannot be placed"):
		return false
	var forged := s.state.data.duplicate(true)
	forged.restoration.finds[id].merge({"world": "real", "route": 1, "day": 2}, true)
	_check(not GameState.validate(forged).is_empty(), "Reject fabricated worm repair")
	return _market(s, "real", 7) and s.rent_stall() and s.answer_order("decline") \
		and not s.stall_exhibit(id, 0, 1) and _next(s) and RestorationRules.completed(s.state) == 0


func _route(origin: String, inside: String, kind: String, route: int) -> bool:
	var label := "%s-%s-%s" % [origin, inside, kind]
	var s := _start(label, _seed(origin, 7, inside, kind))
	if s == null:
		return false
	var id := _purchase(s, origin, 7)
	var world := InheritanceRules.other(origin)
	if not _check(id != "" and _enter(s, world) and not s.inspect_piece(id) and not s.restore_piece(id, route) \
			and _next(s) and _lesson(s), "Lesson needed / " + label):
		return false
	if not _check(_enter(s, world) and not s.buy_find(id) and not s.restore_piece(id, route) and s.inspect_piece(id) \
			and not s.inspect_piece(id) and not s.restore_piece(id, route) and not s.decorate(id, 0) and _next(s), "Examine, defer and resume / " + label):
		return false
	var info := RestorationRules.piece(s.state, origin, id)
	var expected: String = RestorationRules.PLAIN if inside == "plain" else RestorationRules.GOODS[kind][3]
	if not _check(info.route == -1 and info.clue == expected and not info.broken, "The clue survives a world change / " + label):
		return false
	var material: String = info.materials[route]
	if not _buy_material(s, material) or not _enter(s, world):
		return false
	if not _check(not s.restore_piece(id, 2) and s.restore_piece(id, route) and not s.restore_piece(id, route) \
			and not s.state.data.inventory.materials.has(material) and not s.exhibit(id, 0, 100) and not s.decorate(id, 2) \
			and s.decorate(id, 1) and not s.decorate(id, 0) and _next(s), "Use one unit, display only once / " + label):
		return false
	if not _check(RestorationRules.completed(s.state) == 1 and RestorationRules.placed(s.state, id) == world \
			and s.state.data.recipes.count("rocking_chair") == int(kind == "desk" and inside == "rare") \
			and not s.state.data.journal.pages.has("craft"), "Reward and no invented construction / " + label):
		return false
	var duplicate := s.state.data.duplicate(true)
	duplicate.restoration.decor[origin][1] = id
	_check(not GameState.validate(duplicate).is_empty(), "Reject duplicate decor / " + label)
	if not _enter(s, origin) or s.decorate(id, 0) or not _next(s) or not _enter(s, world) or not s.decorate("", 1) or not _next(s):
		return false
	for day in [14, 21]:
		if not _market(s, origin, day) or s.stall_exhibit(id, 0, 10) or not s.rent_stall() or not s.answer_order("decline"):
			return false
		var limit := WeeklyMarket.limit(s.state, origin, id)
		var quote := (14600 if inside == "rare" else 6500) + route * 3100
		if WeeklyMarket.collector(s.state, origin):
			quote = quote * 6 / 5
		var cap := WeeklyMarket.FANTASY_LIMIT if origin == "fantasy" else WeeklyMarket.REAL_LIMIT
		if not _check(limit == mini(cap, quote) and s.stall_exhibit(id, 1, limit) and not s.stall_exhibit(id, 2, limit) \
				and s.stall_withdraw(1) and id not in s.state.data.inventory.prototype_ids and s.stall_exhibit(id, 0, 1) \
				and s.stall_price(0, limit + int(day == 14)) and _next(s), "Only one offer at a time / %s / %d" % [label, day]):
			return false
		var sold: bool = day == 21
		var inventory: Dictionary = s.state.data.restoration.finds[id]
		var stats := LedgerRules.products(s.state.data.ledger.entries, origin)
		var entry: Array = s.state.data.ledger.entries.back()
		if not _check(inventory.sold == (origin if sold else "") and inventory.sale_day == (day if sold else 0) \
				and (id in RestorationRules.for_sale(s.state)) == (not sold) and entry[LedgerRules.STALL] == limit * int(sold) \
				and stats.offers == (2 if sold else 1) and stats.units == int(sold) and stats.revenue == limit * int(sold) \
				and stats.items[0].prototype.recipe_id == "restored_" + kind and stats.items[0].prototype.material_ids == [material] \
				and s.state.data.journal.pages.has("sale") == sold and JournalAnalysis.collect(s.state).is_empty(), "Offer and payment / %s / %d" % [label, day]):
			return false
	_invalid(s.state, id)
	var accounts := LedgerRules.summarize(s.state.data.ledger.entries)
	for currency in ["eur_cent", "fantasy_pfennig"]:
		_check(s.state.data.money[currency] == FUNDS + accounts[currency].profit, "Full reconciliation / %s / %s" % [label, currency])
	if not _enter(s, world) or s.decorate(id, 0) or s.inspect_piece(id) or s.restore_piece(id, route) \
			or not _next(s) or not RestorationRules.piece(s.state, origin, id).is_empty():
		return false
	_history(s.state, id)
	return true


func _invalid(state: GameState, id: String) -> void:
	for change in [{"route": 9}, {"bought": 8}, {"kind": "other"}, {"sale_day": 0}, {"sold": ""}, {"day": 0}]:
		var data := state.data.duplicate(true)
		data.restoration.finds[id].merge(change, true)
		_check(not GameState.validate(data).is_empty(), "Reject alteration / " + str(change))
	var display := state.data.duplicate(true)
	display.restoration.decor.real[0] = id
	_check(not GameState.validate(display).is_empty(), "Sold finds cannot remain on display")
	var bad := state.data.duplicate(true)
	bad.ledger.entries.back().back()[0][LedgerRules.VARIANT] = "restored_desk:velvet"
	_check(not GameState.validate(bad).is_empty(), "Reject a fabric-only repair in the ledger")
	bad = state.data.duplicate(true)
	bad.last_summary.weekly.results[0].sold = false
	_check(not GameState.validate(bad).is_empty(), "Reject a conflicting receipt")


## One more shop visit has replaced the most recent receipt. The ledger
## alone must still prevent a second sale or an impossible order of visits.
func _history(state: GameState, id: String) -> void:
	var lot: Dictionary = state.data.restoration.finds[id]
	for change in [{"sold": "", "sale_day": 0}, {"sale_day": 14}, {"route": 1 - lot.route}]:
		var data := state.data.duplicate(true)
		data.restoration.finds[id].merge(change, true)
		_check(not GameState.validate(data).is_empty(), "Reject stale sale / " + str(change))
	var missing := state.data.duplicate(true)
	missing.restoration.finds.erase(id)
	_check(not GameState.validate(missing).is_empty(), "Reject orphaned stall sales")
	var unpaid := state.data.duplicate(true)
	unpaid.ledger.entries[6][LedgerRules.PURCHASES] = 0
	_check(not GameState.validate(unpaid).is_empty(), "Reject unpaid market purchase")
	var duplicate := state.data.duplicate(true)
	for row in duplicate.ledger.entries:
		if row[LedgerRules.PLACE] == "weekly" and row[LedgerRules.DAY] == 14:
			row.back().append(row.back().front().duplicate())
	_check(not GameState.validate(duplicate).is_empty(), "Reject two simultaneous listings of one unsold find")
	# Visits to the second world begin after day 7 in the first. Moving those
	# visits as a block keeps each local calendar intact, but breaks causality.
	for before_purchase in [true, false]:
		var shifted := state.data.duplicate(true)
		var rows: Array = shifted.ledger.entries
		var other: Array = rows.filter(func(row): return row[LedgerRules.WORLD] != lot.origin)
		other.pop_back() # keep today's receipt last
		for row in other:
			rows.erase(row)
		var start := 6 if before_purchase else 14
		for i in other.size():
			rows.insert(start + i, other[i])
		if before_purchase:
			shifted.journal.pages.market += other.size()
		_check(not GameState.validate(shifted).is_empty(), "Reject repair before purchase" if before_purchase else "Reject an unsold listing before repair")


func _twins() -> bool:
	var state := GameState.new()
	for seed_value in 100:
		state.data.event_seed = seed_value
		state.data.worlds.real.day = 7
		var kind: String = RestorationRules.offer(state, "real").kind
		state.data.worlds.real.day = 35
		if RestorationRules.offer(state, "real").kind == kind:
			break
	var s := _start("twins", state.data.event_seed)
	if s == null or not _lesson(s) or not _buy_material(s, "pine", 2):
		return false
	var ids := []
	for day in [7, 35]:
		var id := _purchase(s, "real", day)
		if id == "" or not _enter(s, "real") or not s.inspect_piece(id) or not s.restore_piece(id, 0) or not _next(s):
			return false
		ids.append(id)
	if not _market(s, "real", 42) or not s.rent_stall() or not s.answer_order("decline") \
			or not s.stall_exhibit(ids[0], 0, 100000) or not s.stall_exhibit(ids[1], 1, 200) or not _next(s):
		return false
	if not _check(RestorationRules.for_sale(s.state) == [ids[0]], "Only the overpriced twin comes back"):
		return false
	if not _market(s, "real", 49) or not s.rent_stall() or not s.answer_order("decline") \
			or s.stall_exhibit(ids[1], 0, 100) or not s.stall_exhibit(ids[0], 0, 300) or not _next(s):
		return false
	var stats := LedgerRules.products(s.state.data.ledger.entries, "real")
	return stats.items.size() == 1 and stats.offers == 3 and stats.units == 2 and stats.revenue == 500 \
		and RestorationRules.for_sale(s.state).is_empty()


func _trio() -> bool:
	var s := _start("mixed", 1082)
	if s == null or not _lesson(s) or not _buy_material(s, "pine", 2) or not _buy_material(s, "spruce") \
			or not _buy_material(s, "real_iron_nails"):
		return false
	var first := _purchase(s, "real", 7)
	var second := _purchase(s, "fantasy", 7)
	if first == "" or second == "" or not _enter(s, "real") or not s.inspect_piece(first) or not s.inspect_piece(second):
		return false
	if not _check(s.restore_piece(first, 0) and not s.restore_piece(second, 0) and s.decorate(first, 0) \
			and _next(s) and _enter(s, "real") and s.restore_piece(second, 0) and s.decorate(second, 0) \
			and RestorationRules.for_sale(s.state) == [first], "Shared workbench and replaced decoration"):
		return false
	if not s.decorate("", 0) or not s.craft("kitchen_chair", ["pine", "real_iron_nails"]) or not _next(s):
		return false
	var chair: String = s.state.data.inventory.prototype_ids.front()
	if not _market(s, "fantasy", 14) or not s.rent_stall() or not s.answer_order("decline"):
		return false
	if not s.stall_exhibit(first, 0, 130) or not s.stall_exhibit(second, 1, 200) or not s.stall_exhibit(chair, 2, 100) or not _next(s):
		return false
	var stats := LedgerRules.products(s.state.data.ledger.entries, "fantasy")
	return stats.units == 3 and stats.offers == 3 and stats.revenue == 430 and s.state.data.prototypes.is_empty() \
		and RestorationRules.for_sale(s.state).is_empty() and s.state.data.journal.pages.has("sale")
