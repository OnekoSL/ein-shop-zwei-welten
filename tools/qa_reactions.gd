extends SceneTree
## Godot --headless --path game --script <absolute>/tools/qa_reactions.gd -- <output dir>
var passed: Array[String] = []
var failed: Array[String] = []
var examples: Array = []
var directory: String


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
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
	var empty := GameState.new()
	for place in GameState.LOCATIONS + ["weekly"]:
		check(CustomerReactions.for_report(empty, {"location_id": place, "world_id": "real"}).is_empty(), "No sales, no remark " + place)
	for world in GameState.WORLDS:
		_shop(world)
		_town(world)
		_stalls(world)
		_session(world)
	_foreign()
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed": passed, "failed": failed, "examples": examples}, "\t"))
	file.close()
	print("REACTION QA: %d passed, %d failed (%s)" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _chair(state: GameState, world: String, index: int, price: int, materials: Array = [], recipe: String = "kitchen_chair") -> String:
	var id := "test%d" % index
	if materials.is_empty():
		materials = ["pine", "real_iron_nails"] if world == "real" else ["spruce", "fantasy_iron_nails"]
	state.data.prototypes[id] = {"recipe_id": recipe, "material_ids": materials, "created_order": index + 1,
		"quality": TradeRules.quality(materials, 1), "analyzed": false}
	state.data.next_prototype_id = index + 2
	var slots: Array = state.data.weekly.slots if state.data.has("weekly") else state.data.worlds[world].display
	slots[index] = {"prototype_id": id, "price_minor": price}
	return id


func _report(state: GameState, world: String, event: String = "quiet", news: String = "") -> Dictionary:
	var demand := ChaosRules.affected_demand(state, world, event)
	var slot := TownEvents.apply(news, state, world, demand)
	var settled := TradeRules.settle(state, world, demand)
	var report := {"world_id": world, "location_id": "shop", "day": state.data.worlds[world].day,
		"event_id": event, "sales": settled.rows}
	if not news.is_empty():
		report.town = {"id": news, "slot": slot}
	return report


func _comment(state: GameState, report: Dictionary, label: String) -> String:
	var source := state.data.duplicate(true)
	var previous := report.duplicate(true)
	var remark := CustomerReactions.for_report(state, report)
	check(remark == CustomerReactions.for_report(state, report) and state.data == source and report == previous, label + " repeatable and read-only")
	var quote: String = remark.get("text", "")
	check(remark.size() == 4 and remark.get("slot", 0) in [1, 2, 3] and remark.get("recipe_id") in GameCatalog.RECIPES \
		and not remark.get("speaker", "").is_empty() and quote.begins_with("„") and quote.ends_with("“") and quote.length() < 100, label + " one short quote")
	var hidden := RegEx.new()
	hidden.compile("(?i)[0-9%]|chaos|qualität|risiko|reputation|limit|wert|budget|nachfrage")
	check(hidden.search(quote) == null, label + " no internal values")
	examples.append({"test": label, "reaction": remark})
	return quote


func _shop(world: String) -> void:
	var state := GameState.new()
	var price := 2000 if world == "real" else 1500
	var id := _chair(state, world, 0, price)
	var slot: Dictionary = state.data.worlds[world].display[0]
	var normal := _report(state, world)
	check(normal.sales[0].sold > 0, "Positive demand " + world)
	_comment(state, normal, "Shop purchase " + world)
	slot.price_minor = price * 2 - 1
	var comparison := _report(state, world)
	check(MarketRules.can_attract(state.data.prototypes[id], world, slot.price_minor) and comparison.sales[0].demand == 0, "No allocation despite eligibility " + world)
	check(_comment(state, comparison, "Compare " + world).contains("Nacht"), "No invented price rejection " + world)
	slot.price_minor = 99999
	var expensive := _report(state, world)
	check(not MarketRules.can_attract(state.data.prototypes[id], world, slot.price_minor) and expensive.sales[0].demand == 0, "Unaffordable " + world)
	check(_comment(state, expensive, "Costly " + world).contains("zu teuer"), "True price rejection " + world)
	var inspection := _comment(state, _report(state, world, "inspection"), "Inspection " + world)
	check(inspection.contains("Stadtwache" if world == "fantasy" else "Auflauf"), "Inspection supersedes price " + world)
	slot.price_minor = 1
	var crowd := _report(state, world)
	check(crowd.sales[0].demand > crowd.sales[0].sold and _comment(state, crowd, "Queue " + world).contains("vergeben"), "More requests than sales " + world)
	state.data.money[GameCatalog.currency(world)] = 0
	var last := _report(state, world)
	check(last.sales[0].prototype_sold and last.sales[0].sold == 0, "Prototype itself sold " + world)
	check(_comment(state, last, "Prototype sale " + world).contains("Schaufenster"), "Customer takes the actual prototype " + world)
	_chair(state, world, 1, 99999)
	_chair(state, world, 2, 99999)
	var selection := _report(state, world)
	check(CustomerReactions.for_report(state, selection).slot == 2, "One actionable comment across three slots " + world)
	state.data.worlds[world].day += 1
	check(CustomerReactions.for_report(state, _report(state, world)).slot == 2, "Consistent choice on next day " + world)
	state.data.worlds[world].day += 1
	check(CustomerReactions.for_report(state, _report(state, world)).slot == 3, "Rotate equivalent slot comments " + world)


func _town(world: String) -> void:
	var state := GameState.new()
	var id := _chair(state, world, 0, 1)
	var slot: Dictionary = state.data.worlds[world].display[0]
	for price in range(1500, 4000, 10):
		slot.price_minor = price
		if MarketRules.demand(state, world)[id] == 2:
			break
	var reduced := _report(state, world, "concern", "repair")
	check(reduced.town.slot == 1 and reduced.sales[0].demand == 0 and CustomerReactions.for_report(state, reduced).is_empty(), "Repair removes last buyer after concern " + world)
	_chair(state, world, 1, 99999)
	check(CustomerReactions.for_report(state, _report(state, world, "concern", "repair")).slot == 2, "Other slot can still speak " + world)
	state.data.worlds[world].display[1] = null
	for price in range(1500, 4000, 10):
		slot.price_minor = price
		if MarketRules.demand(state, world)[id] == 1:
			break
	var rumors := _report(state, world, "rumors")
	check(rumors.sales[0].demand == 0 and _comment(state, rumors, "Rumors " + world).contains("hört"), "Actual loss to rumors " + world)


func _foreign() -> void:
	var state := GameState.new()
	_chair(state, "real", 0, 4000, ["moonwood", "rune_nails"])
	var news := _report(state, "real", "curiosity")
	check(news.sales[0].demand > MarketRules.demand(state, "real").test0 and _comment(state, news, "Curiosity").contains("Runennägel"), "Actual curiosity bonus")
	var combined := _report(state, "real", "curiosity", "feast")
	check(combined.town.slot == 1 and not _comment(state, combined, "Town and curiosity").contains("alle davon reden"), "No attribution of town effects to curiosity")
	var unique := GameState.new()
	_chair(unique, "fantasy", 0, 3000, ["ebony", "fantasy_iron_nails"])
	var report := _report(unique, "fantasy")
	var quote := _comment(unique, report, "Imported single item")
	check(report.sales[0].prototype_sold and quote.contains("Ebenholz") and quote.contains("Einzelstück"), "Sold import named even when removed")


func _stalls(world: String) -> void:
	for customer in 3:
		var state := GameState.new()
		state.data.worlds[world].day = 7
		state.data.event_seed = customer + (2 if world == "real" else 1)
		state.data.weekly = WeeklyMarket.visit()
		state.data.weekly.rented = true
		state.data.weekly.choice = "decline"
		var materials := []
		if customer == 0:
			materials = ["ebony", "steel_nails"] if world == "real" else ["dragonwood", "magic_nails"]
		var recipe := "wooden_chest" if customer == 2 else "kitchen_chair"
		var id := _chair(state, world, 0, 1, materials, recipe)
		var limit := WeeklyMarket.limit(state, world, id)
		var label := WeeklyMarket.customer(state, world)
		check(WeeklyMarket.prefers(state, world, state.data.prototypes[id]) and limit > TradeRules.value(state.data.prototypes[id], world), label + " preference")
		for sold in [true, false]:
			state.data.weekly.slots[0].price_minor = limit if sold else limit + 1
			var report := _stand_report(state, world)
			var quote := _comment(state, report, label + (" sale" if sold else " high price"))
			check(report.weekly.results[0].sold == sold and CustomerReactions.for_report(state, report).speaker == label, label + " actual market visitor")
			check(quote.contains(["Einzelstück", "Stuhl", "Truhe"][customer] if sold else "Preis"), label + " truthful response")
		state.data.weekly.slots[0].price_minor = limit
		state.data.money[GameCatalog.currency(world)] = GameState.MAX_VALUE
		var full := _stand_report(state, world)
		check(not full.weekly.results[0].sold and CustomerReactions.for_report(state, full).is_empty(), label + " no price objection for a full wallet")


func _stand_report(state: GameState, world: String) -> Dictionary:
	var next := state.copy()
	var currency := GameCatalog.currency(world)
	var transactions := [{"kind": "stall_rent", "amount": WeeklyMarket.rent(world), "currency": currency}]
	var start: Dictionary = next.data.money.duplicate()
	if start[currency] < GameState.MAX_VALUE:
		next.data.money[currency] -= WeeklyMarket.rent(world)
		next.data.money[currency] += 500
		transactions.append({"kind": "regular_delivery", "amount": 500, "currency": currency})
	var weekly := WeeklyMarket.settle(next, world, transactions, {})
	var zero := {"eur_cent": 0, "fantasy_pfennig": 0}
	var report := {"day": 7, "location_id": "weekly", "world_id": world, "weekly": weekly, "sales": [],
		"transactions": transactions, "start_money": start, "end_money": next.data.money, "costs": zero, "income": zero}
	if start[currency] < GameState.MAX_VALUE:
		check(WeeklyMarket.valid_report(report, next.data), "Regular payment reconciled on market day " + world)
	return report


func _session(world: String) -> void:
	var service := SaveService.new(directory.path_join(world))
	var session := GameSession.new(service)
	var state := InheritanceRules.start("easy")
	state.data.inheritance.letter_read = true
	state.data.event_seed = 170
	state.data.money = {"eur_cent": 100000, "fantasy_pfennig": 100000}
	state.data.worlds[world].day = 7
	var wood := "oak" if world == "real" else "spruce"
	var nails := "real_iron_nails" if world == "real" else "fantasy_iron_nails"
	state.data.inventory.materials[wood] = 1
	var own := "p000001" if world == "real" else "p000002"
	var foreign := "p000002" if world == "real" else "p000001"
	check(service.save_game(state).is_empty() and session.continue_game().is_empty(), "Saved fixture " + world)
	check(session.choose_world(world) and session.visit("weekly") and session.rent_stall() and session.answer_order("accept"), "Market order accepted " + world)
	check(session.answer_regular("accept") and session.deliver_regular(own), "Independent regular delivery " + world)
	check(session.stall_exhibit(foreign, 2, 1000), "Offer imported piece " + world)
	var before := session.state.copy()
	check(session.end_round() and session.finish_event(), "Market save with regular payment " + world)
	var report: Dictionary = session.state.data.last_summary
	if not report.has("reaction"):
		check(false, "Market voice missing " + world)
		return
	check(report.regular.status == "delivered" and report.weekly.results[0].sold and report.reaction.slot == 3, "Distinct regular, stall sale and customer " + world)
	check(report.reaction == CustomerReactions.for_report(before, report) and not session.state.data.prototypes.has(foreign), "Sold item described before removal " + world)
	check(session.continue_game().is_empty() and session.state.data.last_summary == report, "Saved quote survives reload " + world)
	check(session.choose_world(world) and session.visit("shop"), "Shop after market " + world)
	check(session.craft("kitchen_chair", [wood, nails]) and session.deliver_order("p000003"), "Complete accepted commission " + world)
	check(session.end_round() and session.finish_event() and not session.state.data.last_summary.has("reaction"), "No voice for delivery alone " + world)
	var material := "dragonwood" if world == "real" else "ebony"
	state = GameState.new()
	state.data.event_seed = 170
	_chair(state, world, 0, 2500, [material, nails])
	check(service.save_game(state).is_empty() and session.continue_game().is_empty() and session.choose_world(world) and session.visit("shop"), "Shop fixture " + world)
	check(session.end_round() and session.finish_event() and session.continue_game().is_empty(), "Sold unique save and reload " + world)
	report = session.state.data.last_summary
	check(report.get("reaction", {}).get("text", "").contains(GameCatalog.name_for(material)) and not session.state.data.prototypes.has("test0"), "Removed unique still described in summary " + world)
