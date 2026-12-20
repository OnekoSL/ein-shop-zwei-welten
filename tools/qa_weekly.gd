extends SceneTree
## Godot --headless --path game --script <absolute>/tools/qa_weekly.gd -- <output dir>
var passed: Array[String] = []
var failed: Array[String] = []
var directory: String


class RetrySave extends SaveService:
	var reject := false
	func _replace_file(source: String, destination: String) -> Error:
		return ERR_CANT_CREATE if reject and destination == path else super._replace_file(source, destination)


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
	_calendar()
	for world in GameState.WORLDS:
		_visit(world)
		_foreign_stall(world)
		_orders(world)
		_late(world)
		_deadline(world)
	_migration()
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	file.close()
	print("WEEKLY QA: %d passed, %d failed (%s)" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _fixture(world: String, day: int = 7) -> GameState:
	var state := GameState.new()
	state.data.worlds[world].day = day
	state.data.event_seed = 123456
	state.data.money = {"eur_cent": 100000, "fantasy_pfennig": 100000}
	var wood := "oak" if world == "real" else "spruce"
	var nails := "real_iron_nails" if world == "real" else "fantasy_iron_nails"
	state.data.inventory.materials[nails] = 2
	for index in 4:
		var id := "test%d" % index
		state.data.prototypes[id] = {"recipe_id": "kitchen_chair", "material_ids": [wood, nails], "quality": 15, "created_order": index + 1, "analyzed": false}
		if index == 3:
			state.data.worlds[world].display[0] = {"prototype_id": id, "price_minor": 2000}
		else:
			state.data.inventory.prototype_ids.append(id)
	state.data.next_prototype_id = 5
	return state


func _start(state: GameState, label: String) -> GameSession:
	var service := RetrySave.new(directory.path_join(label))
	var s := GameSession.new(service)
	check(service.save_game(state).is_empty() and s.continue_game().is_empty(), "Load fixture " + label)
	return s


func _finish(s: GameSession) -> bool:
	return s.end_round() and s.finish_event() and s.next_round()


func _calendar() -> void:
	var state := _fixture("real", 1)
	var s := _start(state, "calendar")
	check(s.choose_world("real") and not s.visit("weekly") and s.phase == GameSession.Phase.CITY_MAP, "No extra location on ordinary days")
	for world in GameState.WORLDS:
		var combinations := {}
		var goods := {}
		var customers := {}
		var valid := true
		for week in range(1, 201):
			state.data.worlds[world].day = week * 7
			var offers := WeeklyMarket.offers(state, world)
			var merchants: Array = []
			var ids: Array = []
			customers[WeeklyMarket.customer(state, world)] = true
			valid = valid and offers.size() == 3 and offers == WeeklyMarket.offers(state, world)
			for item in offers:
				valid = valid and not item.merchant in merchants and not item.id in ids and item.stock in [1, 2]
				valid = valid and GameCatalog.material(item.id).world == world and GameCatalog.is_exotic(item.id)
				merchants.append(item.merchant)
				ids.append(item.id)
				goods[item.id] = true
			if week % 2 == 0:
				valid = valid and WeeklyMarket.offer(state, world).material_id in ids
			merchants.sort()
			combinations[str(merchants)] = true
		check(valid and goods.size() == 4 and customers.size() == 3 and combinations.size() == 20, "Market variety and repeatability " + world)


func _foreign_stall(world: String) -> void:
	var state := _fixture(world)
	var foreign := "dragonwood" if world == "real" else "ebony"
	state.data.prototypes.test0.material_ids[0] = foreign
	var s := _start(state, "foreign-" + world)
	check(s.choose_world(world) and s.visit("weekly") and s.rent_stall() and s.answer_order("decline"), "Rent for foreign offer")
	check(s.stall_exhibit("test0", 0, 999999) and ChaosRules.offer_risk(s.state, world) == 20, "Exotic offer affects the market")
	check(ChaosRules.offer_risk(s.state, InheritanceRules.other(world)) == 0, "Other world does not see market")
	check(s.stall_withdraw(0) and ChaosRules.offer_risk(s.state, world) == 0, "Retracted stand offer has no risk")
	check(s.stall_exhibit("test0", 1, 999999) and _finish(s) and s.continue_game().is_empty(), "Unsold market item survives reload")
	check(s.state.data.last_summary.chaos.offered == 20 and s.state.data.worlds[world].chaos == 1 and "test0" in s.state.data.inventory.prototype_ids, "Even unsold imports cause unrest")
	check(ChaosRules.offer_risk(s.state, world) == 0, "Stand closes at day end")


func _visit(world: String) -> void:
	var currency := GameCatalog.currency(world)
	var state := _fixture(world)
	var s := _start(state, "visit-" + world)
	check(s.choose_world(world) and s.visit("weekly"), "Visit weekly " + world)
	var offers := WeeklyMarket.offers(s.state, world)
	var item: Dictionary = offers[0]
	check(not s.buy_material(item.id, 1) and not s.sell_material(item.id, 1) and not s.buy_weekly(item.id, 0), "No exotic bypass")
	check(s.buy_weekly(item.id, item.stock) and not s.buy_weekly(item.id, 1) and WeeklyMarket.offers(s.state, world)[0].stock == 0, "Stock exhausted")
	check(not s.stall_exhibit("test0", 0, 100) and s.rent_stall() and not s.rent_stall(), "Single rent required")
	check(not s.end_round() and s.answer_order("decline") and not s.answer_order("accept"), "Choice required only once")
	var price := WeeklyMarket.limit(s.state, world, "test0")
	check(s.stall_exhibit("test0", 0, price) and not s.stall_exhibit("test0", 1, 1), "Single reservation")
	check(not s.stall_exhibit("test3", 1, 200) and not s.stall_exhibit("test1", 3, 200), "No access to shop or fourth slot")
	check(s.stall_exhibit("test1", 1, 1) and not s.stall_price(1, -1) and s.stall_price(1, price + 1), "Price revision")
	check(s.stall_exhibit("test2", 2, price) and s.stall_withdraw(2), "Withdraw third piece")
	var before := s.state.data.duplicate(true)
	var service := s.saves as RetrySave
	service.reject = true
	check(s.end_round() and not s.can_combine_event() and not s.finish_event() and s.state.data == before, "Save failure retains prepared market")
	check(WeeklyMarket.offers(service.load_game().state, world) == offers, "Reload has original stock")
	service.reject = false
	if not check(s.finish_event() and s.continue_game().is_empty(), "Exactly one successful commit"):
		return
	var data := s.state.data
	var delta: int = price - WeeklyMarket.rent(world) - item.price * item.stock
	check(data.money[currency] == 100000 + delta and not data.has("weekly") and data.inventory.materials[item.id] == item.stock, "Correct cash and inventory")
	check(not data.prototypes.has("test0") and "test1" in data.inventory.prototype_ids and "test2" in data.inventory.prototype_ids, "Unsold pieces return")
	check(data.last_summary.sales.is_empty() and data.worlds[world].display == state.data.worlds[world].display, "Shop closed")
	var book := LedgerRules.summarize(data.ledger.entries)[currency] as Dictionary
	check(book.stall == price and book.rent == WeeklyMarket.rent(world) and book.profit == delta and book.sales == 0, "Ledger separates stand from shop")
	var bad := data.duplicate(true)
	bad.last_summary.weekly.results[0].sold = false
	check(GameState.decode(bad).state == null, "Reject inconsistent market result")
	bad = data.duplicate(true)
	bad.ledger.entries[0][LedgerRules.RENT] += 1
	check(GameState.decode(bad).state == null, "Reject incorrect market rent")
	bad = data.duplicate(true)
	bad.last_summary.end_money[currency] += 1
	check(GameState.decode(bad).state == null, "Reject inconsistent daily balance")
	state.data.money[currency] = 0
	s = _start(state, "empty-" + world)
	check(s.choose_world(world) and s.visit("weekly") and not s.buy_weekly(item.id, 1) and not s.rent_stall() and s.state.data.money[currency] == 0 and _finish(s), "Cannot overdraft")


func _orders(world: String) -> void:
	var s := _start(_fixture(world, 14), "orders-" + world)
	check(s.choose_world(world) and s.visit("weekly") and s.rent_stall(), "Exotic order visit")
	var order := WeeklyMarket.offer(s.state, world, true)
	check(s.buy_weekly(order.material_id, 1) and s.answer_order("negotiate") and not s.deliver_order("test0") and _finish(s), "Negotiate and buy the special wood")
	var bad := s.state.data.duplicate(true)
	bad.worlds[world].order.total += 1
	check(GameState.decode(bad).state == null, "Invalid reward rejected")
	var other := InheritanceRules.other(world)
	check(s.choose_world(other) and s.visit("shop") and not s.deliver_order("test0") and _finish(s) and s.state.data.worlds[world].day == 15, "Inactive clock stops")
	var nails := "real_iron_nails" if world == "real" else "fantasy_iron_nails"
	check(s.choose_world(world) and s.visit("shop") and s.craft(order.recipe_id, [order.material_id, nails]), "Craft exotic order")
	check(not s.deliver_order("test0") and s.deliver_order("p000005") and not s.deliver_order("p000005"), "Delivery exactly once")
	if not check(s.end_round() and not s.can_combine_event() and s.finish_event() and s.continue_game().is_empty(), "Delivery persisted"):
		return
	var data := s.state.data
	check(data.last_summary.weekly.delivered.payment == order.total - order.advance and data.worlds[world].order.is_empty(), "Only remainder paid")
	check(LedgerRules.summarize(data.ledger.entries)[GameCatalog.currency(world)].orders == order.total, "Ledger records both payments")


func _late(world: String) -> void:
	var s := _start(_fixture(world), "late-" + world)
	check(s.choose_world(world) and s.visit("weekly") and s.rent_stall() and s.answer_order("negotiate") and _finish(s), "Short order")
	for day in [8, 9]:
		check(s.choose_world(world) and s.visit("library") and _finish(s) and not s.state.data.worlds[world].order.is_empty(), "Open order day %d" % day)
	check(s.choose_world(world) and s.visit("library") and s.end_round() and not s.can_combine_event() and s.finish_event(), "Expiration is visible")
	var local: Dictionary = s.state.data.worlds[world]
	check(local.order.is_empty() and local.reputation == 95 and s.state.data.last_summary.weekly.expired, "Local reputation penalty")


func _deadline(world: String) -> void:
	var s := _start(_fixture(world), "deadline-" + world)
	check(s.choose_world(world) and s.visit("weekly") and s.rent_stall() and s.answer_order("accept") and not s.deliver_order("test0") and _finish(s), "No same-day delivery")
	for day in range(8, 14):
		check(s.choose_world(world) and s.visit("library") and _finish(s), "Advance until market %d" % day)
	var due := s.state.copy()
	check(s.choose_world(world) and s.visit("weekly") and s.rent_stall() and s.state.data.weekly.choice == "reminder", "Existing order is the market event")
	check(not s.answer_order("accept") and s.deliver_order("test0") and _finish(s), "Delivery on final day")
	check(s.state.data.worlds[world].reputation == 100 and not s.state.data.last_summary.weekly.expired, "No late penalty on due day")
	s = _start(due, "delivery-" + world)
	check(s.choose_world(world) and s.visit("weekly") and s.deliver_order("test0") and _finish(s), "Deliver without renting a second stand")
	check(not s.state.data.last_summary.weekly.rented and s.state.data.last_summary.transactions.size() == 1, "Only the remaining payment was booked")
	s = _start(due, "reminder-" + world)
	check(s.choose_world(world) and s.visit("weekly") and s.rent_stall() and _finish(s) and s.state.data.last_summary.weekly.expired, "No replacement contract after missed deadline")
	var end := InheritanceRules.start("easy")
	end.data.inheritance.letter_read = true
	end.data.worlds[world].day = 364
	end.data.money[GameCatalog.currency(world)] = 10000
	s = _start(end, "last-" + world)
	check(s.choose_world(world) and s.visit("weekly") and s.rent_stall() and s.state.data.weekly.choice == "farewell" and not s.answer_order("accept") and _finish(s), "No contract past settlement")


func _migration() -> void:
	var fixture := InheritanceRules.start("easy")
	fixture.data.inheritance.letter_read = true
	fixture.data.worlds.real.day = 365
	fixture.data.worlds.fantasy.day = 7
	fixture.data.money.eur_cent = fixture.data.inheritance.amounts.real
	var previous := _start(fixture, "before-debt")
	check(previous.choose_world("real") and previous.visit("library") and _finish(previous), "Completed day 365 before upgrade")
	var data := previous.state.data
	data.format_version = 7
	for world in data.worlds.values():
		world.erase("order")
		world.erase("fair_days")
	var service := SaveService.new(directory)
	var file := FileAccess.open(service.path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	var original := FileAccess.get_file_as_bytes(service.path)
	var s := GameSession.new(service)
	check(s.continue_game().is_empty() and s.state.data.format_version == GameState.FORMAT_VERSION and s.state.data.worlds.real.order.is_empty() and s.state.data.worlds.fantasy.fair_days == 0, "Migrate 7 at deadline")
	check(s.state.data.ledger == data.ledger and s.state.data.last_summary == data.last_summary, "Existing format-7 history preserved")
	check(FileAccess.get_file_as_bytes(service.path) == original and s.choose_world("real") and s.phase == GameSession.Phase.SETTLEMENT and s.state.data.money.eur_cent == 0, "Settle once after migration")
	check(FileAccess.get_file_as_bytes(service.path + ".bak") == original and s.continue_game().is_empty() and s.choose_world("fantasy") and s.visit("weekly") and _finish(s), "Backup and second world intact")
	check(s.state.data.ledger.entries.size() == 2 and s.state.data.ledger.entries[0] == data.ledger.entries[0], "Append a market row to an old book")
