extends SceneTree
## Collector sales, craftsmanship, risk, supplier recovery and persistence.

var passed: Array[String] = []
var failed: Array[String] = []
var directory: String

class RejectSave extends SaveService:
	var reject := false
	func _replace_file(source: String, destination: String) -> Error:
		return ERR_CANT_CREATE if reject else super._replace_file(source, destination)


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		printerr("Pass an isolated output directory after --")
		quit(1)
		return
	directory = args[0].path_join("run-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		quit(1)
		return
	_run.call_deferred()


func check(condition: bool, label: String) -> void:
	if condition:
		passed.append(label)
	else:
		failed.append(label)
		printerr("FAIL: " + label)


func display(state: GameState, world: String, materials: Array, slot: int, price: int, recipe := "kitchen_chair") -> String:
	var order: int = state.data.next_prototype_id
	var id := "p%06d" % order
	state.data.prototypes[id] = {"recipe_id": recipe, "material_ids": materials,
		"quality": TradeRules.quality(materials, 1), "created_order": order, "analyzed": false}
	state.data.next_prototype_id += 1
	state.data.worlds[world].display[slot] = {"prototype_id": id, "price_minor": price}
	return id


func test_material(id: String, world: String, risk: int) -> void:
	var other := "fantasy" if world == "real" else "real"
	var item := GameCatalog.material(id)
	var materials := ["pine", "real_iron_nails"] if world == "real" else ["spruce", "fantasy_iron_nails"]
	var recipe := "kitchen_chair"
	match item.group:
		"wood": materials[0] = id
		"nails": materials[1] = id
		"fabric":
			recipe = "padded_chair"
			materials.append(id)
	check(GameCatalog.is_exotic(id) and item.world == world and item.merchant == "market"
		and GameCatalog.materials_match(recipe, materials), id + " available for crafting")
	check(GameCatalog.resale_price(id) == 0 and not GameCatalog.prices(world, 1).has(id), id + " outside supplier prices")
	var state := GameState.new()
	var pid := display(state, world, materials, 0, 1, recipe)
	var p: Dictionary = state.data.prototypes[pid]
	var worth := TradeRules.value(p, world)
	var wallet := GameCatalog.currency(world)
	var zero := {"eur_cent": 0, "fantasy_pfennig": 0}
	check(TradeRules.is_unique(p) and TradeRules.limit(p) == 1 and TradeRules.costs(p, state) == zero, id + " single piece only")
	check(ChaosRules.base_risk(p, world) == 0 and ChaosRules.base_risk(p, other) == risk, id + " imported risk only")
	check(worth == p.quality * GameCatalog.RECIPES[recipe][world + "_value"] + 1200, id + " collector premium")
	check(TradeRules.value(p, other) > 0 and ReputationRules.comparison_cost(p, state, other) > 0, id + " foreign valuation")
	state.data.worlds[world].display[0].price_minor = GameCatalog.MARKET.chairs[world][2] + 1
	var unsold := TradeRules.settle(state, world)
	check(unsold.rows[0].demand == 0 and unsold.income == zero and unsold.state.data.prototypes.has(pid)
		and unsold.state.data.worlds[world].display[0] != null, id + " retained above budget")
	state.data.worlds[world].display[0].price_minor = worth
	for cash in [0, 500000]:
		state.data.money = {"eur_cent": cash, "fantasy_pfennig": cash}
		var sale := TradeRules.settle(state, world)
		var row: Dictionary = sale.rows[0]
		check(row.unique and row.demand > 0 and row.prototype_sold and row.sold == 0 and row.revenue == worth
			and sale.costs == zero and sale.income[wallet] == worth and sale.state.data.money[wallet] == cash + worth
			and sale.state.data.money[GameCatalog.currency(other)] == cash, "%s paid once with %d" % [id, cash])
		check(sale.state.data.worlds[world].display[0] == null and not sale.state.data.prototypes.has(pid)
			and TradeRules.settle(sale.state, world).income == zero and state.data.prototypes.has(pid), id + " no resale or source mutation")


func test_budgets() -> void:
	var state := GameState.new()
	var repeatable := display(state, "fantasy", ["spruce", "fantasy_iron_nails"], 1, 1500)
	var before := MarketRules.demand(state, "fantasy")
	var single := display(state, "fantasy", ["dragonwood", "star_crystal"], 0, 1)
	var after := MarketRules.demand(state, "fantasy")
	check(before[repeatable] > 0 and after[repeatable] == before[repeatable] and after[single] > 1, "Cheap single piece cannot boost mass production")
	check(TradeRules.value(state.data.prototypes[single], "fantasy") == 38 * 150 + 1200, "One premium for several exotics")
	state.data.worlds.fantasy.display[0].price_minor = 6900
	state.data.money.fantasy_pfennig = 0
	var sale := TradeRules.settle(state, "fantasy")
	check(sale.rows[0].prototype_sold and sale.rows[1].prototype_sold and sale.rows[1].sold == 0, "Collector revenue does not finance same-day production")
	for recipe in GameCatalog.RECIPES:
		var parts := ["ebony", "amber"]
		if recipe == "padded_chair":
			parts.append("cashmere")
		var p := {"recipe_id": recipe, "material_ids": parts, "quality": 100}
		check(TradeRules.value(p, "fantasy") == GameCatalog.MARKET[GameCatalog.RECIPES[recipe].category].fantasy[2]
			and TradeRules.value(p, "fantasy") <= 20000, recipe + " collector ceiling")


func response(state: GameState, place: String) -> Dictionary:
	var next := state.copy()
	var report := ReputationRules.apply_response(state, next, "real", place)
	state.data = next.data
	return report


func test_recovery() -> void:
	var state := GameState.new()
	display(state, "real", ["pine", "amber"], 0, 1)
	response(state, "shop")
	response(state, "shop")
	check(state.data.worlds.real.reputation == 98 and state.data.worlds.real.dumping_materials == {"pine": 2}
		and ReputationRules.prices(state, "real", 0).pine == 550, "Only regular components receive a surcharge")
	state.data.worlds.real.display[0].price_minor = 5800
	response(state, "shop")
	response(state, "shop")
	response(state, "smith")
	var slot: Dictionary = state.data.worlds.real.display[0]
	state.data.worlds.real.display[0] = null
	response(state, "shop")
	check(state.data.worlds.real.fair_days == 2 and state.data.worlds.real.reputation == 98, "Other visits and empty shop pause recovery")
	state.data.worlds.real.display[0] = slot
	var report := response(state, "shop")
	check(report.get("recovered", false) and ReputationRules.validate_report(report, "real").is_empty()
		and state.data.worlds.real.reputation == 99 and state.data.worlds.real.fair_days == 0
		and ReputationRules.prices(state, "real", 0).pine == 500, "Three fair shop days lift one warning and restore one reputation")
	response(state, "shop")
	state.data.worlds.real.display[0].price_minor = 1
	response(state, "shop")
	check(state.data.worlds.real.fair_days == 0 and state.data.worlds.real.reputation == 98, "Dumping interrupts recovery")
	state.data.worlds.real.display[0].price_minor = 5800
	for i in 7:
		response(state, "shop")
	check(state.data.worlds.real.reputation == 100 and state.data.worlds.real.dumping_materials.is_empty()
		and state.data.worlds.real.fair_days == 0, "Recovery capped and spent warnings cleared")
	for value in [-1, 3, 0.5, "1"]:
		state.data.worlds.real.fair_days = value
		check(not ReputationRules.validate_world(state.data.worlds.real, "real", true).is_empty(), "Invalid recovery counter %s" % value)


func test_session(world: String, parts: Array) -> void:
	var store := RejectSave.new(directory.path_join(world))
	var state := GameState.new()
	for id in parts:
		state.data.inventory.materials[id] = 1
	state.data.worlds[world].reputation = 99
	state.data.worlds[world].fair_days = 2
	var s := GameSession.new(store)
	check(store.save_game(state).is_empty() and s.continue_game().is_empty(), world + " saved exotic stock")
	if s.state == null:
		return
	check(s.choose_world(world) and s.visit("shop") and s.craft("kitchen_chair", parts)
		and s.state.data.inventory.materials.is_empty() and s.exhibit("p000001", 0, 7200), world + " crafted and displayed")
	check(s.end_round(), world + " sale prepared")
	store.reject = true
	check(not s.finish_event() and s.state.data.prototypes.has("p000001") and s.state.data.worlds[world].reputation == 99,
		world + " failed write does not commit sale or recovery")
	store.reject = false
	check(s.finish_event() and not s.finish_event() and s.continue_game().is_empty(), world + " retry and reload")
	var data := s.state.data
	check(data.money[GameCatalog.currency(world)] == 17200 and data.prototypes.is_empty()
		and data.worlds[world].display.count(null) == 3 and data.worlds[world].reputation == 100
		and data.worlds[world].fair_days == 0 and data.ledger.entries.size() == 1
		and data.ledger.entries[0][LedgerRules.SALES] == 7200, world + " permanent single credit, recovery and ledger entry")


func test_imported_sale() -> void:
	var store := SaveService.new(directory.path_join("imported"))
	var state := GameState.new()
	var pid := display(state, "fantasy", ["ebony", "titanium"], 0, 12001)
	var prototype: Dictionary = state.data.prototypes[pid]
	var key := ChaosRules.variant_key(prototype)
	check(TradeRules.value(prototype, "fantasy") == 10400 and ChaosRules.offer_risk(state, "fantasy") == 36,
		"Imported collector piece combines both foreign tiers and risks")
	var s := GameSession.new(store)
	check(store.save_game(state).is_empty() and s.continue_game().is_empty(), "Store imported exhibit")
	if s.state == null:
		return
	check(s.choose_world("fantasy", true) and s.end_round() and s.event_id == "curiosity"
		and s.finish_event() and s.continue_game().is_empty(), "Imported piece attracts curiosity even above budget")
	var data := s.state.data
	check(data.money == state.data.money and data.last_summary.sales[0].demand == 0
		and data.worlds.fantasy.display[0].prototype_id == pid and data.worlds.fantasy.familiarity[key].streak == 1
		and data.worlds.fantasy.chaos == 1 and data.worlds.real.chaos == 0, "Unsold piece and local exposure survive reload")
	check(s.choose_world("fantasy") and s.visit("shop") and s.set_price(0, 10400)
		and s.end_round() and s.finish_event() and s.continue_game().is_empty(), "Imported sale commits at revised price")
	data = s.state.data
	check(data.money == {"eur_cent": 10000, "fantasy_pfennig": 20400} and data.prototypes.is_empty()
		and data.worlds.fantasy.familiarity[key].streak == 0 and data.worlds.fantasy.chaos == 2
		and data.last_summary.sales[0].prototype_sold and data.last_summary.sales[0].unique,
		"Full foreign proceeds, sale ends exposure but retains accumulated chaos")


func test_workshop(world: String, width: int) -> void:
	var surface := SubViewport.new()
	surface.disable_3d = true
	surface.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(surface)
	var state := GameState.new()
	var ids := GameCatalog.materials_for(world, "market")
	display(state, world, [ids[0], ids[1]], 0, 7200)
	display(state, world, [ids[0], ids[3], ids[2]], 1, 12000, "padded_chair")
	display(state, world, [ids[0], ids[3]], 2, 14500, "wooden_chest")
	var view := WorkshopView.new()
	view.theme = load("res://ui/shop_theme.tres")
	view.state = state
	view.world_id = world
	view.size.x = width
	surface.add_child(view)
	await process_frame
	surface.size = Vector2i(view.size)
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := surface.get_texture().get_image()
	var key := "%s-%d" % [world, width]
	check(frame.save_png(directory.path_join(key + ".png")) == OK, "Exotic furniture / " + key)
	for slot in 3:
		var button := view.get_node("WorkshopSlot_%d" % slot) as Button
		check("Einzelstück" in button.accessibility_name and "Einzelstück" in button.tooltip_text,
			"Exotic furniture label / %s / %d" % [key, slot])
	surface.free()


func _run() -> void:
	create_timer(60).timeout.connect(func() -> void: printerr("Exotic QA timed out"); quit(1))
	check(GameCatalog.MATERIAL_ROWS.size() == 18 and GameCatalog.EXOTIC_ROWS.size() == 8, "Separate stock lists")
	for world in GameState.WORLDS:
		var ids := ["ebony", "titanium", "cashmere", "amber"] if world == "real" else ["dragonwood", "mithril", "phoenix_silk", "star_crystal"]
		check(GameCatalog.materials_for(world, "market") == ids and GameCatalog.prices(world, 0).size() == 9, world + " weekly merchant stock")
		for i in ids.size():
			test_material(ids[i], world, [20, 16, 14, 18][i])
		test_session(world, [ids[0], ids[1]])
		if DisplayServer.get_name() != "headless":
			for width in [620, 1040]:
				await test_workshop(world, width)
	test_budgets()
	test_recovery()
	test_imported_sale()
	var output := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if output == null:
		quit(1)
		return
	output.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	output.close()
	print("Exotics: %d passed, %d failed (%s)" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)
