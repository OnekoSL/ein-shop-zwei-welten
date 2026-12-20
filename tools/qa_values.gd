extends SceneTree
## Godot --headless --path game --script <absolute>/tools/qa_values.gd -- <output dir>
## Check both price labels independently of wallets and of the player's asking price.

var passed: Array[String] = []
var failed: Array[String] = []
var directory: String
var samples := {}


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


func check(ok: bool, label: String) -> void:
	(passed if ok else failed).append(label)
	if not ok:
		printerr("FAIL: " + label)


func _run() -> void:
	_catalog()
	_exception_cases()
	_chest()
	_shop()
	for world in GameState.WORLDS:
		_progress(world)
		_demand(world)
		_stall(world)
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify({"passed": passed, "failed": failed, "samples": samples}, "\t"))
	file.close()
	print("VALUE QA: %d passed, %d failed (%s)" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _piece(ids: Array, recipe: String = "kitchen_chair", skill: int = 1) -> Dictionary:
	return {"recipe_id": recipe, "material_ids": ids, "quality": TradeRules.quality(ids, skill),
		"created_order": 1, "analyzed": true}


func _fixture(world: String) -> GameState:
	var state := GameState.new()
	state.data.event_seed = 170
	state.data.skills.analysis = 1
	state.data.next_prototype_id = 2
	state.data.prototypes["p1"] = _piece(["pine", "rune_nails"] if world == "real" else ["pine", "steel_nails"])
	state.data.worlds[world].display[0] = {"prototype_id": "p1", "price_minor": 99000}
	return state


func _learn(state: GameState, piece: Dictionary, world: String, streak: int = 0) -> void:
	var steps := ChaosRules.base_risk(piece, world)
	var progress := {"reduction": steps if streak == 0 else 0, "streak": streak}
	state.data.worlds[world].familiarity[ChaosRules.variant_key(piece)] = progress


func _legacy(piece: Dictionary, world: String, include_import: bool) -> int:
	# Independent 0.11.0 reference including the old collector cap.
	var recipe: Dictionary = GameCatalog.RECIPES[piece.recipe_id]
	var worth: float = piece.quality * recipe[world + "_value"]
	if include_import:
		for id in piece.material_ids:
			var material := GameCatalog.material(id)
			if material.world != world:
				var tier := floori(material.quality / 10.0)
				worth += 500 * tier if world == "fantasy" else 1000 * (tier - 1)
	if TradeRules.is_unique(piece):
		return mini(roundi(worth) + 1200, GameCatalog.MARKET[recipe.category][world][2])
	return roundi(worth)


func _catalog() -> void:
	var groups := {"wood": [], "nails": [], "fabric": []}
	for row in GameCatalog.ALL_MATERIAL_ROWS:
		groups[row[4]].append(row[0])
	var state := GameState.new()
	var total := 0
	var changed := {"real": 0, "fantasy": 0}
	for recipe in GameCatalog.RECIPES:
		var fabrics: Array = groups.fabric if "fabric" in GameCatalog.RECIPES[recipe].groups else [""]
		for wood in groups.wood:
			for nail in groups.nails:
				for fabric in fabrics:
					var materials := [wood, nail] if fabric == "" else [wood, nail, fabric]
					for skill in range(1, 11):
						var piece := _piece(materials, recipe, skill)
						total += 1
						if not _valid_pair(state, piece, changed):
							check(false, "Price or gap outside bounds: " + JSON.stringify(piece))
							return
	samples.catalog = {"pairs": total, "reduced": changed}
	check(total == 8800 and changed.real > 0 and changed.fantasy > 0, "Every recipe, material combination and skill in both worlds")


func _valid_pair(state: GameState, piece: Dictionary, changed: Dictionary) -> bool:
	var trends := {}
	for world in GameState.WORLDS:
		_learn(state, piece, world)
		var trend := TradeRules.value_trend(piece, world, state)
		trends[world] = trend
		if trend.initial != _legacy(piece, world, true) or trend.current < _legacy(piece, world, false) \
				or trend.change != trend.current - trend.initial or trend.change > 0:
			return false
		if trend.change < 0:
			if ChaosRules.base_risk(piece, world) == 0:
				return false
			changed[world] += 1
	var gap: int = trends.real.initial - trends.fantasy.initial
	var after: int = trends.real.current - trends.fantasy.current
	return after >= mini(gap, 0) and after <= maxi(gap, 0)


func _exception_cases() -> void:
	var state := _fixture("fantasy")
	var ordinary := _piece(["pine", "real_iron_nails"])
	state.data.prototypes.p1 = ordinary
	for day in 7:
		state = ChaosRules.prepare_day(state, "fantasy").state
	check(state.data.worlds.fantasy.familiarity.is_empty() and TradeRules.value(ordinary, "fantasy", state) == 2500 \
		and TradeRules.value(ordinary, "real", state) == 2000, "Tier-one imports keep the old premium without any exposure risk")
	check(_sale_comment(state, "fantasy", 2500).contains("passt gut"), "Harmless imports are not presented as a novelty")
	var mixed := _piece(["ironwood", "steel_nails"])
	for world in GameState.WORLDS:
		_learn(state, mixed, world)
	check(TradeRules.value(mixed, "real", state) == 4900 and TradeRules.value(mixed, "fantasy", state) == 4000,
		"Two risky destinations, only the higher price label falls")
	var expensive := _piece(["ebony", "titanium", "cashmere"], "padded_chair", 10)
	_learn(state, expensive, "fantasy")
	check(TradeRules.value(expensive, "fantasy", state) == 12000, "Collector cap below base leaves no import premium to remove")
	var unique := _piece(["ebony", "titanium"])
	_learn(state, unique, "fantasy")
	check(TradeRules.value(unique, "real", state) == 8800 and TradeRules.value(unique, "fantasy") == 10400 \
		and TradeRules.value(unique, "fantasy", state) == 10050, "Only the imported material premium on the unique chair decays")
	var custom := _piece(["moonwood", "rune_nails"])
	custom.quality = 13.125
	check(TradeRules.value(custom, "real") == _legacy(custom, "real", true), "Legacy fractional quality remains supported")


func _sale_comment(state: GameState, world: String, price: int) -> String:
	state.data.worlds[world].display[0].price_minor = price
	var sales: Array = TradeRules.settle(state, world).rows
	return CustomerReactions.for_report(state, {"world_id": world, "location_id": "shop", "day": 2, "sales": sales}).get("text", "")


func _chest() -> void:
	var state := _fixture("fantasy")
	var piece := _piece(["beech", "stainless_nails"], "wooden_chest")
	state.data.prototypes.p1 = piece
	state.data.worlds.fantasy.display[0].price_minor = 13999
	check(TradeRules.value(piece, "fantasy", state) == 10500 and MarketRules.demand(state, "fantasy").p1 == 2,
		"Fresh import sells two chests for 139.99 each")
	_learn(state, piece, "fantasy")
	check(TradeRules.value(piece, "fantasy", state) == 10200 and MarketRules.demand(state, "fantasy").p1 == 1,
		"Familiar import sells one chest at the old price")
	state.data.worlds.fantasy.display[0].price_minor = 13599
	check(MarketRules.demand(state, "fantasy").p1 == 2, "At 135.99 two chest buyers return")
	state.data.worlds.fantasy.display[0].price_minor += 1
	check(MarketRules.demand(state, "fantasy").p1 == 1, "One extra pfennig crosses the allocation boundary")


func _shop() -> void:
	var state := _fixture("fantasy")
	var piece := _piece(["beech", "stainless_nails"], "wooden_chest")
	state.data.prototypes.p1 = piece
	state.data.recipes.append("wooden_chest")
	state.data.worlds.fantasy.display[0].price_minor = 13999
	state.data.worlds.fantasy.day = 3
	_learn(state, piece, "fantasy", 2)
	var service := SaveService.new(directory.path_join("shop"))
	var session := GameSession.new(service)
	if not service.save_game(state).is_empty() or not session.continue_game().is_empty():
		check(false, "Cannot load chest fixture")
		return
	for day in [3, 4]:
		if not session.choose_world("fantasy", true) or not session.end_round() or not session.finish_event():
			check(false, "Cannot finish chest sale on day %d" % day)
			return
		var report: Dictionary = session.state.data.last_summary
		var units := 2 if day == 3 else 1
		check(report.sales[0].sold == units and report.income.fantasy_pfennig == units * 13999,
			"Exposure day %d settles at the morning value" % day)
		var old: Dictionary = JSON.parse_string(JSON.stringify(session.state.data))
		old.format_version = 9
		for local in old.worlds.values():
			local.erase("rivals")
		var decoded := GameState.decode(old)
		check(decoded.error.is_empty() and decoded.state.data.last_summary == report \
			and TradeRules.value(piece, "fantasy", decoded.state) == 10487, "Format 9 preserves history and applies the learned discount on day %d" % (day + 1))
		if not session.continue_game().is_empty():
			check(false, "Cannot reload chest sale")
			return


func _progress(world: String) -> void:
	var state := _fixture(world)
	var piece: Dictionary = state.data.prototypes.p1
	var local := 6000 if world == "real" else 3750
	var drop := 200 if world == "real" else 150
	var steps := ChaosRules.base_risk(piece, world)
	var other := "fantasy" if world == "real" else "real"
	var trace := []
	for day in range(steps * 3 + 4):
		var trend := TradeRules.value_trend(piece, world, state)
		var expected := local - roundi(drop * mini(day / 3, steps) / float(steps))
		if trend.current != expected or trend.initial != local or TradeRules.value(piece, other, state) != TradeRules.value(piece, other):
			check(false, "Unexpected price on day %d in %s" % [day + 1, world])
			return
		if day % 3 == 0:
			trace.append(trend.current)
		state = ChaosRules.prepare_day(state, world).state
	samples[world] = trace
	check(state.data.worlds[world].display[0].price_minor == 99000, "Only the value changes after every third day " + world)
	var replacement := piece.duplicate(true)
	replacement.material_ids.reverse()
	replacement.quality += 2
	check(TradeRules.value_trend(replacement, world, state).change == -drop, "Reordered replacement with different quality inherits learning " + world)
	var decoded := GameState.decode(JSON.parse_string(JSON.stringify(state.data)))
	check(decoded.error.is_empty() and TradeRules.value(piece, world, decoded.state) == local - drop, "Price survives JSON round trip " + world)
	check(_sale_comment(state, world, local).contains("kenne ich inzwischen"), "Customer recognizes a familiar piece " + world)


func _demand(world: String) -> void:
	var fresh := _fixture(world)
	var known := fresh.copy()
	var piece: Dictionary = fresh.data.prototypes.p1
	_learn(known, piece, world)
	var trend := TradeRules.value_trend(piece, world, known)
	var boundary := ceili(trend.current * piece.quality / 10.0)
	check(MarketRules.can_attract(piece, world, boundary) and not MarketRules.can_attract(piece, world, boundary, known),
		"Eligibility uses the current value " + world)
	known.data.worlds[world].display[0].price_minor = boundary
	var rows: Array = TradeRules.settle(known, world).rows
	var response := CustomerReactions.for_report(known, {"world_id": world, "location_id": "shop", "day": 1, "sales": rows})
	check(response.get("text", "").contains("zu teuer"), "The price rejection uses today's value " + world)
	var threshold: int = trend.initial * 4 / 5
	check(ReputationRules.assessment(piece, threshold, fresh, world).below_value and not ReputationRules.assessment(piece, threshold, known, world).below_value,
		"Dumping uses the same current reference " + world)
	var changed := false
	for price in range(trend.initial, boundary, 10):
		fresh.data.worlds[world].display[0].price_minor = price
		known.data.worlds[world].display[0].price_minor = price
		if TradeRules.settle(fresh, world).rows[0].sold > TradeRules.settle(known, world).rows[0].sold:
			changed = true
			break
	check(changed, "Fewer units sold at identical asking price " + world)


func _stall(world: String) -> void:
	var state := _fixture(world)
	var local: Dictionary = state.data.worlds[world]
	local.day = 7
	var piece: Dictionary = state.data.prototypes.p1
	_learn(state, piece, world, 2)
	var quote := WeeklyMarket.limit(state, world, "p1")
	var service := SaveService.new(directory.path_join(world))
	var session := GameSession.new(service)
	# An identical piece in the shop preserves the streak until market close.
	state.data.prototypes["p2"] = piece.duplicate(true)
	state.data.prototypes.p2.created_order = 2
	state.data.next_prototype_id = 3
	state.data.inventory.prototype_ids.append("p2")
	var error := service.save_game(state)
	if not error.is_empty() or not session.continue_game().is_empty() or not session.choose_world(world) \
			or not session.visit("weekly") or not session.rent_stall() or not session.answer_order("decline"):
		check(false, "Cannot open market in " + world + " " + error)
		return
	if not session.stall_exhibit("p2", 0, quote) or not session.end_round() or not session.finish_event():
		check(false, "Cannot close market in " + world)
		return
	check(session.state.data.last_summary.weekly.results[0].sold and WeeklyMarket.limit(session.state, world, "p1") < quote,
		"Sell at the quoted price, apply learned discount tomorrow " + world)
	check(session.continue_game().is_empty() and WeeklyMarket.limit(session.state, world, "p1") < quote, "Reload the new stand quote " + world)
