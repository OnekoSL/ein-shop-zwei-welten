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
	_recipes()
	_exception_cases()
	_chest()
	_shop()
	_journal_variants()
	for world in GameState.WORLDS:
		_library(world)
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
	# Independent value formula including the collector cap and mixed rocking chairs.
	var recipe: Dictionary = GameCatalog.RECIPES[piece.recipe_id]
	var worth: float = piece.quality * recipe[world + "_value"]
	if piece.recipe_id == "rocking_chair":
		var origins := {}
		for id in piece.material_ids:
			origins[GameCatalog.material(id).world] = true
		if origins.size() == 2:
			worth += 800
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
	check(total == 23200 and changed.real > 0 and changed.fantasy > 0, "Every recipe, material combination and skill in both worlds")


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


func _recipes() -> void:
	var state := GameState.new()
	var shelf := _piece(["spruce", "steel_nails"], "bookshelf")
	check(shelf.quality == 15 and TradeRules.limit(shelf) == 4 and TradeRules.costs(shelf, state) == \
		{"eur_cent": 600, "fantasy_pfennig": 800}, "Two spruce lots, one nail lot, equal quality weights")
	check(ReputationRules.comparison_cost(shelf, state, "real") == 1600, "A local bookshelf comparison also includes double wood")
	var bed := _piece(["pine", "magic_nails", "wool"], "canopy_bed")
	check(bed.quality == 13 and TradeRules.limit(bed) == 3 and TradeRules.costs(bed, state) == \
		{"eur_cent": 500, "fantasy_pfennig": 1600}, "Canopy bed needs two cloth lots in their own currency")
	check(ReputationRules.comparison_cost(bed, state, "real") == 1900, "Canopy bed dumping threshold counts both cloth lots")
	var special := _piece(["moonwood", "rune_nails", "phoenix_silk"], "canopy_bed", 10)
	check(TradeRules.limit(special) == 1 and TradeRules.costs(special, state) == {"eur_cent": 0, "fantasy_pfennig": 0},
		"A unique canopy bed cannot be reproduced or charged twice")
	var luxury := _piece(["moonwood", "rune_nails", "fairy_silk"], "canopy_bed", 10)
	check(luxury.quality == 48 and TradeRules.limit(luxury) == 1 and TradeRules.value(luxury, "fantasy") == 19200,
		"A bed above its production base remains sellable once a day")
	var mixed := _piece(["pine", "real_iron_nails", "wool"], "rocking_chair")
	var local := _piece(["pine", "real_iron_nails", "linen"], "rocking_chair")
	check(TradeRules.value(mixed, "real") == 5000 and TradeRules.value(mixed, "fantasy") == 5200,
		"A mixed rocking chair earns exactly one design premium on both price labels")
	check(TradeRules.value(local, "real") == 4200 and TradeRules.value(local, "fantasy") == 4900,
		"An entirely imported rocking chair has no mixed design premium")
	# Snapshot production funding before any sales. The second shelf is too expensive.
	state.data.prototypes.p1 = shelf
	state.data.worlds.real.display[0] = {"prototype_id": "p1", "price_minor": 8000}
	state.data.money.fantasy_pfennig = 1599
	var day := TradeRules.settle(state, "real", {"p1": 4})
	check(day.rows[0].sold == 1 and day.costs == {"eur_cent": 600, "fantasy_pfennig": 800} \
		and day.state.data.money.fantasy_pfennig == 799, "Repeated production finances whole shelves only")


func _library(world: String) -> void:
	var service := SaveService.new(directory.path_join("plans-" + world))
	var s := GameSession.new(service)
	var state := GameState.new()
	var currency := GameCatalog.currency(world)
	state.data.money[currency] = 50000
	state.data.inventory.materials = {"pine": 1, "steel_nails": 4, "linen": 1}
	if not service.save_game(state).is_empty() or not s.continue_game().is_empty() or not s.choose_world(world) or not s.visit("library"):
		check(false, "Cannot enter library in " + world)
		return
	var plans := ["bookshelf", "desk", "canopy_bed", "rocking_chair"]
	var fees := [3000, 4500, 8000, 5500] if world == "real" else [2500, 3800, 6500, 4500]
	for i in plans.size():
		var before: int = s.state.data.money[currency]
		check(s.buy_recipe(plans[i]) and not s.buy_recipe(plans[i]) and before - s.state.data.money[currency] == fees[i],
			"Pay exactly once in %s for %s" % [world, plans[i]])
	var other := InheritanceRules.other(world)
	if not s.end_round() or not s.finish_event() or not s.continue_game().is_empty() or not s.choose_world(other) or not s.visit("shop"):
		check(false, "Cannot reopen plans in " + other)
		return
	var pair := ["pine", "steel_nails"]
	var triple := pair + ["linen"]
	var stock: Dictionary = s.state.data.inventory.duplicate(true)
	check(not s.craft("desk", pair) and not s.craft("bookshelf", pair) and not s.craft("canopy_bed", triple) \
		and s.state.data.inventory == stock, "No ingredients consumed below skill level or with only one lot in " + other)
	if not s.end_round() or not s.finish_event() or not s.next_round() or not s.choose_world("real") \
			or not s.visit("library") or not s.learn("carpentry") or not s.end_round() or not s.finish_event() or not s.next_round():
		check(false, "Cannot learn desk construction")
		return
	for purchase in [["sawmill", "pine", 4], ["tailor", "linen", 2]]:
		if not s.choose_world("real") or not s.visit(purchase[0]) or not s.buy_material(purchase[1], purchase[2]) \
				or not s.end_round() or not s.finish_event() or not s.next_round():
			check(false, "Cannot complete second stock purchase")
			return
	check(s.choose_world(other) and s.visit("shop") and s.craft("bookshelf", pair) and s.craft("desk", pair) \
		and s.craft("canopy_bed", triple) and s.craft("rocking_chair", triple) and s.end_round() and s.finish_event() \
		and s.continue_game().is_empty() and s.state.data.inventory.materials.is_empty() and s.state.data.prototypes.size() == 4,
		"All plans work across worlds, consume five wood, four nails, three cloth and persist in " + other)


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
		old.erase("journal")
		# Format 9 stored only variant, price and units, without appraisal snapshots.
		for row in old.ledger.entries:
			if LedgerRules.has_offers(row):
				for offer in row.back():
					offer.resize(LedgerRules.OFFER_WIDTH)
		for local in old.worlds.values():
			local.erase("rivals")
		var decoded := GameState.decode(old)
		check(decoded.error.is_empty() and decoded.state.data.last_summary == report \
			and TradeRules.value(piece, "fantasy", decoded.state) == 10487, "Format 9 preserves history and applies the learned discount on day %d" % (day + 1))
		if decoded.error.is_empty():
			var missing := _journal_summary(decoded.state, piece, "fantasy")
			check(not missing.is_empty() and missing.last.is_empty() and missing.offers == 0 and missing.total == 0 and missing.current == 10487,
				"Format 9 has no invented appraisal for the historical sale on day %d" % day)
		if not session.continue_game().is_empty():
			check(false, "Cannot reload chest sale")
			return
		var view := _journal_summary(session.state, piece, "fantasy")
		check(not view.is_empty() and view.initial == 10500 and view.current == 10487 and view.offers == day - 2 and view.total == day - 1 \
			and view.last == {"day": day, "location": "shop", "worth": 10500 if day == 3 else 10487, "price": 13999, "units": units},
			"Chest appraisal is the morning value, separate from the asking price and actual sales on day %d" % day)
	# Day six is the second familiarity step. Now initial, last and current
	# values are all different, even though no one accepted the last price.
	for day in [5, 6]:
		if not session.choose_world("fantasy", true) or not session.set_price(0, 99000) or not session.end_round() \
				or not session.finish_event() or not session.continue_game().is_empty():
			check(false, "Cannot reload overpriced chest on day %d" % day)
			return
	var history: Dictionary = JournalAnalysis.collect(session.state).get(JournalAnalysis.key(piece), {})
	if history.is_empty():
		check(false, "Missing appraised chest after zero sales")
		return
	var latest := JournalAnalysis.summary(history, "fantasy", session.state)
	check(latest.initial == 10500 and latest.current == 10475 and latest.last == \
		{"day": 6, "location": "shop", "worth": 10487, "price": 99000, "units": 0},
		"An unsold offer records its pre-learning value, not today's or the original value")
	check(latest.total == 3 and latest.offers == 4 and history.fantasy.back().worth == 10500,
		"Zero sales count as offers without erasing earlier units or rewriting their appraisal")
	var other := JournalAnalysis.summary(history, "real", session.state)
	check(other.last.is_empty() and other.total == 0 and other.offers == 0 and other.initial == 9000 and other.current == 9000,
		"Missing history in the other world is distinct from a recorded offer with zero sales")


func _journal_summary(state: GameState, piece: Dictionary, world: String) -> Dictionary:
	var item: Dictionary = JournalAnalysis.collect(state).get(JournalAnalysis.key(piece), {})
	return {} if item.is_empty() else JournalAnalysis.summary(item, world, state)


func _journal_variants() -> void:
	var state := GameState.new()
	state.data.event_seed = 170
	state.data.skills.analysis = 1
	state.data.inventory.materials = {"pine": 2, "rune_nails": 2, "oak": 1, "steel_nails": 1, "ebony": 1, "real_iron_nails": 1}
	var service := SaveService.new(directory.path_join("journal"))
	var s := GameSession.new(service)
	if not service.save_game(state).is_empty() or not s.continue_game().is_empty() or not s.choose_world("real") \
			or not s.visit("shop") or not s.craft("kitchen_chair", ["pine", "rune_nails"]) \
			or not s.craft("kitchen_chair", ["oak", "steel_nails"]) or not s.craft("kitchen_chair", ["ebony", "real_iron_nails"]) \
			or not s.analyze("p000001") or not s.analyze("p000003") or not s.exhibit("p000001", 0, 99000) \
			or not s.exhibit("p000002", 1, 98000) or not s.exhibit("p000003", 2, 6200) \
			or not s.end_round() or not s.finish_event() or not s.continue_game().is_empty():
		check(false, "Cannot prepare appraised and unappraised chairs")
		return
	var archive := JournalAnalysis.key(_piece(["ebony", "real_iron_nails"]))
	var items := JournalAnalysis.collect(s.state)
	if not items.has(archive):
		check(false, "Archived collector chair missing")
		return
	var archived := JournalAnalysis.summary(items[archive], "real", s.state)
	check(not s.state.data.prototypes.has("p000003") and items[archive].id.is_empty() and archived.total == 1 \
		and archived.initial == 6200 and archived.current == 6200 and archived.last == \
		{"day": 1, "location": "shop", "price": 6200, "worth": 6200, "units": 1},
		"Sold unique chair remains archived without a live prototype after reload")
	var oak := JournalAnalysis.key(_piece(["oak", "steel_nails"]))
	check(items.size() == 2 and not items.has(oak), "An unappraised chair is absent from the journal")
	if not s.choose_world("real") or not s.visit("library") or not s.learn("carpentry") or not s.end_round() \
			or not s.finish_event() or not s.next_round() or not s.choose_world("real", true) or not s.analyze("p000002") \
			or not s.craft("kitchen_chair", ["rune_nails", "pine"]) or not s.analyze("p000004") \
			or not s.exhibit("p000004", 2, 97000) or not s.end_round() or not s.finish_event() or not s.continue_game().is_empty():
		check(false, "Cannot record a second quality and a late appraisal")
		return
	var before := s.state.data.duplicate(true)
	items = JournalAnalysis.collect(s.state)
	var pine := JournalAnalysis.key(_piece(["pine", "rune_nails"]))
	var trained := JournalAnalysis.key(_piece(["pine", "rune_nails"], "kitchen_chair", 2))
	if items.size() != 4 or not items.has_all([archive, pine, oak, trained]):
		check(false, "Appraisals must group by exact material set and quality, regardless of ingredient order")
		return
	check(items[pine].id == "p000001" and items[pine].real.size() == 2 and items[pine].real[0].worth == 6000 \
		and items[trained].id == "p000004" and items[trained].real.size() == 1 and items[trained].real[0].worth == 6400,
		"Same materials at qualities 20 and 22 keep separate histories")
	check(items[oak].id == "p000002" and items[oak].real == [{"day": 3, "location": "shop", "price": 98000, "worth": 4000, "units": 0}],
		"Different materials at quality 20 stay separate and late analysis cannot backfill day one")
	check(s.state.data == before, "Collecting live and archived appraisals never mutates the saved game")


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
	var items := JournalAnalysis.collect(session.state)
	var item: Dictionary = items.get(JournalAnalysis.key(piece), {})
	var view := _journal_summary(session.state, piece, world)
	var worth := 6000 if world == "real" else 3750
	check(items.size() == 1 and item.get("id") == "p1" and view.offers == 1 and view.total == 1 and view.initial == worth \
		and view.current == (5983 if world == "real" else 3731) and view.last == \
		{"day": 7, "location": "weekly", "worth": worth, "price": quote, "units": 1},
		"Sold stall copy joins its identical live chair with the pre-learning value in " + world)
