extends SceneTree
## Hidden effects, consecutive exposure, probability boundaries and save atomicity.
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
		quit(1)
		return
	directory = args[0].path_join("run-%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(directory)
	_run.call_deferred()

func check(condition: bool, label: String) -> void:
	(passed if condition else failed).append(label)
	if not condition:
		printerr("FAIL: " + label)

func add_offer(state: GameState, world: String, index: int, ids: Array, recipe: String = "kitchen_chair") -> String:
	var order: int = state.data.next_prototype_id
	var id := "p%d" % order
	state.data.next_prototype_id += 1
	state.data.prototypes[id] = {"recipe_id": recipe, "material_ids": ids, "quality": TradeRules.quality(ids, 1), "created_order": order, "analyzed": false}
	state.data.worlds[world].display[index] = {"prototype_id": id, "price_minor": 4000}
	return id

func day(s: GameSession, world: String, place: String = "library") -> void:
	check(s.choose_world(world) and s.visit(place) and s.end_round() and s.finish_event() and s.next_round(), "Complete " + world + " " + place)

func _run() -> void:
	var state := GameState.new()
	check(ChaosRules.MATERIAL_RISK.size() == GameCatalog.ALL_MATERIAL_ROWS.size(), "All materials have test risk values")
	var ordinary := {"recipe_id": "kitchen_chair", "material_ids": ["oak", "real_iron_nails"]}
	check(ChaosRules.base_risk(ordinary, "real") == 0 and ChaosRules.base_risk(ordinary, "fantasy") == 0, "Ordinary wood is safe across worlds")
	var a := add_offer(state, "real", 0, ["oak", "magic_nails"])
	add_offer(state, "real", 1, ["oak", "real_iron_nails", "spider_silk"], "padded_chair")
	check(ChaosRules.offer_risk(state, "real") == 14 and ChaosRules.offer_risk(state, "fantasy") == 0, "Two offers add to fourteen only in their target world")
	var before := state.data.duplicate(true)
	var prepared := ChaosRules.prepare_day(state, "real")
	check(prepared.diagnostics == {"rules_version": 2, "offered": 14, "before": 0, "after": 1, "risk": 14, "roll": ChaosRules.roll_for(state, "real"), "recovery_before": 0, "recovery_after": 0}, "First-day example on new scale")
	check(state.data == before, "Preparation does not mutate the live state")
	check(prepared.state.data.worlds.fantasy == state.data.worlds.fantasy, "Inactive world remains byte-equivalent")
	state = prepared.state
	prepared = ChaosRules.prepare_day(state, "real")
	check(prepared.diagnostics.after == 2 and prepared.diagnostics.risk == 14, "Second-day example on new scale")
	state = prepared.state
	for slot in state.data.worlds.real.display:
		if slot != null:
			state.data.inventory.prototype_ids.append(slot.prototype_id)
	state.data.worlds.real.display = [null, null, null]
	prepared = ChaosRules.prepare_day(state, "real")
	check(prepared.diagnostics.offered == 0 and prepared.diagnostics.after == 2 and prepared.diagnostics.risk == 2, "Emptying shop preserves accumulated unrest")
	check(ChaosRules.offer_risk(state, "real") == 0, "Warehouse goods never contribute risk")

	# Reduction earned on day three affects day four, including at zero demand.
	state = GameState.new()
	a = add_offer(state, "real", 0, ["oak", "magic_nails"])
	state.data.worlds.real.display[0].price_minor = 999999
	var key := ChaosRules.variant_key(state.data.prototypes[a])
	check(MarketRules.demand(state, "real")[a] == 0, "Exposure fixture has zero sales demand")
	for index in range(1, 61):
		var prior := state.copy()
		prepared = ChaosRules.prepare_day(state, "real")
		state = prepared.state
		state.data.worlds.real.day += 1
		check(prepared.diagnostics.offered == maxi(0, 8 - (index - 1) / 3), "Pre-reduction risk day %d" % index)
		check(state.data.worlds.real.familiarity[key].reduction == mini(8, index / 3), "One habituation point every three days %d" % index)
		check(absi(state.data.worlds.real.chaos - prior.data.worlds.real.chaos) <= 1, "World chaos changes by at most one %d" % index)
	check(ChaosRules.offer_risk(state, "real") == 0 and state.data.worlds.real.chaos == 0, "Full habituation eventually allows complete recovery")
	check(GameState.validate(state.data).is_empty(), "Fully habituated state valid")
	var prototype: Dictionary = state.data.prototypes[a].duplicate(true)
	prototype.material_ids.reverse()
	prototype.quality = 99
	check(ChaosRules.variant_key(prototype) == key, "Material ordering and quality do not erase familiarity")

	# Duplicate displays count twice as exposure, but learning advances once per type.
	state = GameState.new()
	a = add_offer(state, "real", 0, ["oak", "magic_nails"])
	add_offer(state, "real", 1, ["magic_nails", "oak"])
	check(ChaosRules.offer_risk(state, "real") == 16, "Two display slots both contribute")
	prepared = ChaosRules.prepare_day(state, "real")
	check(prepared.state.data.worlds.real.familiarity[key].streak == 1, "Duplicate goods do not accelerate learning")

	var saves := SaveService.new(directory.path_join("continuity"))
	var s := GameSession.new(saves)
	check(s.saves.save_game(GameState.new()).is_empty() and s.continue_game().is_empty(), "New continuity game")
	s.state = state
	day(s, "real")
	var frozen: Dictionary = s.state.data.worlds.real.duplicate(true)
	day(s, "fantasy")
	check(s.state.data.worlds.real == frozen, "Other-world day neither learns nor interrupts streak")
	day(s, "real", "smith")
	check(s.state.data.worlds.real.familiarity[key].streak == 2 and s.state.data.last_summary.sales.is_empty(), "Closed shop learns while merchants do not trigger sales")
	check(s.choose_world("real") and s.visit("shop"), "Visit to interrupt learning")
	check(s.withdraw(0) and s.state.data.worlds.real.familiarity[key].streak == 2, "Remaining identical offer preserves continuity")
	check(s.withdraw(1) and s.state.data.worlds.real.familiarity[key].streak == 0, "Removing last identical offer resets streak immediately")
	check(s.exhibit(a, 0, 999999), "Reintroduce same-day offer")
	check(s.end_round() and s.finish_event() and s.next_round(), "Commit interrupted exposure")
	check(s.state.data.worlds.real.familiarity[key].reduction == 0 and s.state.data.worlds.real.familiarity[key].streak == 1, "Same-day removal cannot complete previous streak")
	day(s, "real")
	day(s, "real")
	check(s.state.data.worlds.real.familiarity[key].reduction == 1, "Three new consecutive days earn reduction")
	check(s.choose_world("real") and s.visit("shop") and s.withdraw(0), "Remove familiar prototype")
	var replacement := add_offer(s.state, "real", 0, ["oak", "magic_nails"])
	check(replacement != a and ChaosRules.offer_risk(s.state, "real") == 7, "New identical prototype inherits earned familiarity")
	check(s.end_round() and s.finish_event() and s.next_round(), "Save new prototype")
	var exact := s.state.data.duplicate(true)
	check(s.continue_game().is_empty() and s.state.data == exact, "Chaos, familiarity, event and seed round-trip exactly")
	check(s.choose_world("real") and s.visit("shop") and s.withdraw(0), "Unsaved interruption")
	check(s.continue_game().is_empty() and s.state.data == exact, "Discard restores previous familiarity and display")

	_test_events()
	_test_curiosity_sales()
	_test_scale_and_recovery()
	_test_dialogue()
	_test_migration()
	_test_retry()
	_test_validation(exact)
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	file.close()
	print("CHAOS QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)

func _test_events() -> void:
	var levels := {"quiet": 0, "rumors": 1, "concern": 2, "inspection": 3}
	var monotonic := true
	for roll in range(100):
		var previous := 0
		for risk in range(101):
			var level: int = levels[ChaosRules.event_for(risk, roll)]
			monotonic = monotonic and level >= previous
			previous = level
		check(ChaosRules.event_for(0, roll) == "quiet", "Risk zero stays peaceful roll %d" % roll)
	check(monotonic, "All 10100 negative risk/draw pairs are monotonic in severity")
	check(ChaosRules.event_for(54, 80) == "quiet", "Even high chaos retains a peaceful outcome")
	check(ChaosRules.event_for(70, 0) != "inspection" and ChaosRules.event_for(71, 0) == "inspection", "Severe events unlock above seventy")
	for risk in [20, 30, 40]:
		for roll in range(100):
			check(ChaosRules.event_for(risk, roll, risk) == "curiosity", "Beneficial band has no damaging event %d/%d" % [risk, roll])
	check(ChaosRules.event_for(19, 0, 19) == "quiet" and ChaosRules.event_for(41, 0, 41) == "rumors", "Band boundaries")
	check(ChaosRules.event_for(30, 0, 0) == "quiet" and ChaosRules.event_for(41, 99, 30) != "curiosity", "Residual unrest cannot award attention")
	var state := GameState.new()
	state.data.money = {"eur_cent": 100000, "fantasy_pfennig": 100000}
	var id := add_offer(state, "real", 0, ["oak", "magic_nails"])
	var normal: int = MarketRules.demand(state, "real")[id]
	check(normal == 8, "Event fixture starts with eight buyers")
	var expected := {"curiosity": 10, "quiet": 8, "rumors": 6, "concern": 4, "inspection": 0}
	for event_id in ChaosRules.EVENTS:
		var demand := ChaosRules.affected_demand(state, "real", event_id)
		check(demand[id] == expected[event_id], "Event scales demand: " + event_id)
		var settled := TradeRules.settle(state, "real", demand)
		check(settled.rows[0].demand == demand[id] and settled.rows[0].sold <= demand[id], "Settlement respects event: " + event_id)
	state.data.money = {"eur_cent": 0, "fantasy_pfennig": 0}
	var closure := TradeRules.settle(state, "real", ChaosRules.affected_demand(state, "real", "inspection"))
	check(closure.rows[0].sold == 0 and not closure.rows[0].prototype_sold and closure.state.data.prototypes.has(id), "Inspection does not sell unfunded prototype at zero demand")
	var s := GameSession.new(SaveService.new(directory.path_join("sold-prototype")))
	check(s.saves.save_game(GameState.new()).is_empty() and s.continue_game().is_empty(), "New liquidation game")
	id = add_offer(s.state, "real", 0, ["oak", "magic_nails"])
	s.state.data.money = {"eur_cent": 0, "fantasy_pfennig": 0}
	var key := ChaosRules.variant_key(s.state.data.prototypes[id])
	s.state.data.worlds.real.familiarity[key] = {"reduction": 1, "streak": 1}
	day(s, "real", "shop")
	check(not s.state.data.prototypes.has(id) and s.state.data.worlds.real.familiarity[key] == {"reduction": 1, "streak": 0}, "Selling last prototype interrupts only unfinished streak")

func _test_curiosity_sales() -> void:
	var s := GameSession.new(SaveService.new(directory.path_join("curiosity")))
	check(s.saves.save_game(GameState.new()).is_empty() and s.continue_game().is_empty(), "New curiosity game")
	var id := add_offer(s.state, "real", 0, ["moonwood", "magic_nails"])
	s.state.data.worlds.real.display[0].price_minor = 8000
	s.state.data.money.fantasy_pfennig = 17000 # Five chairs at 34 S each.
	var source := s.state.copy()
	var normal := TradeRules.settle(source, "real")
	check(normal.rows[0].demand == 3 and normal.rows[0].sold == 3, "Single 80 EUR chair sells three without curiosity")
	check(ChaosRules.affected_demand(source, "real", "concern")[id] == 1, "Concern still floors 1.5 buyers")
	day(s, "real", "shop")
	var report: Dictionary = s.state.data.last_summary
	var sale: Dictionary = report.sales[0]
	check(report.event_id == "curiosity" and report.chaos.offered == 20, "Single chair triggers curiosity at the lower boundary")
	check(sale.demand == 4 and sale.sold == 4 and sale.limit == 4 and sale.affordable == 5, "Rounded curiosity sells a fourth chair")
	check(report.costs == {"eur_cent": 0, "fantasy_pfennig": 13600} and report.income == {"eur_cent": 32000, "fantasy_pfennig": 0}, "Four chairs cost 136 S and bring in 320 EUR")
	check(s.continue_game().is_empty() and s.state.data.last_summary == report, "Rounded curiosity report survives reload")

	# Before 0.7.1, curiosity left demand at three for the same chair.
	var old := s.state.copy()
	old.data.format_version = 5
	old.data.erase("ledger")
	old.data.erase("inheritance")
	old.data.money = normal.state.data.money
	old.data.last_summary.merge({"sales": normal.rows, "end_money": old.data.money, "costs": normal.costs, "income": normal.income}, true)
	var loaded := GameState.decode(old.data)
	check(loaded.state != null and loaded.state.data.last_summary == old.data.last_summary, "Earlier curiosity sales remain as recorded")

	var partial := source.copy()
	partial.data.money.fantasy_pfennig = 6800
	var limited := TradeRules.settle(partial, "real", ChaosRules.affected_demand(partial, "real", "curiosity"))
	check(limited.rows[0].demand == 4 and limited.rows[0].sold == 2 and limited.state.data.prototypes.has(id), "Partial financing still limits sales and keeps the prototype")
	check(limited.state.data.money == {"eur_cent": 26000, "fantasy_pfennig": 0}, "Two chairs use only the available 68 S")

	# Price in cents, market demand, rounded demand, sales after the production cap.
	for sample in [[7000, 4, 5, 4], [10000, 2, 2, 2], [14000, 1, 1, 1], [17000, 0, 0, 0]]:
		var priced := source.copy()
		priced.data.worlds.real.display[0].price_minor = sample[0]
		var demand := ChaosRules.affected_demand(priced, "real", "curiosity")
		var settled := TradeRules.settle(priced, "real", demand)
		check(MarketRules.demand(priced, "real")[id] == sample[1] and demand[id] == sample[2] and settled.rows[0].sold == sample[3], "Rounded demand and capped sales at %d cents" % sample[0])

	var local := add_offer(source, "real", 1, ["pine", "real_iron_nails"], "side_table")
	source.data.worlds.real.display[1].price_minor = 2500
	var familiar := add_offer(source, "real", 2, ["oak", "magic_nails"], "wooden_chest")
	var key := ChaosRules.variant_key(source.data.prototypes[familiar])
	source.data.worlds.real.familiarity[key] = {"reduction": 8, "streak": 0}
	var base := MarketRules.demand(source, "real")
	var bonus := ChaosRules.affected_demand(source, "real", "curiosity")
	check(bonus[id] == 4 and base[local] >= 3 and bonus[local] == base[local], "Curiosity skips ordinary goods with buyers")
	check(base[familiar] >= 3 and bonus[familiar] == base[familiar], "Curiosity skips fully familiar goods with buyers")

func _test_migration() -> void:
	var legacy := GameState.new().data
	legacy.format_version = 4
	legacy.worlds.real.chaos = 1
	legacy.worlds.real.day = 2
	legacy.worlds.real.familiarity["padded_chair:fairy_silk,moonwood,rune_nails"] = {"reduction": 18, "streak": 0}
	legacy.worlds.fantasy.familiarity["kitchen_chair:oak,stainless_nails"] = {"reduction": 1, "streak": 2}
	for world in legacy.worlds.values():
		world.erase("recovery_days")
	legacy.last_summary = {"world_id": "real", "location_id": "library", "day": 1, "event_id": "inspection", "chaos": {"offered": 18, "before": 0, "after": 1, "risk": 18, "roll": 0}}
	var conversion := GameState.decode(legacy)
	check(conversion.state != null, "Format four with historic inspection migrates")
	if conversion.state != null:
		var migrated: GameState = conversion.state
		check(migrated.data.worlds.real.familiarity["padded_chair:fairy_silk,moonwood,rune_nails"].reduction == 36, "Fully learned old products stay fully learned")
		check(migrated.data.worlds.fantasy.familiarity["kitchen_chair:oak,stainless_nails"] == {"reduction": 8, "streak": 2}, "Partial familiarity scales proportionally and keeps its streak")
		check(migrated.data.last_summary.event_id == "inspection" and migrated.data.last_summary.chaos.rules_version == 1, "Historical event is not rewritten to new probabilities")
		check(GameState.decode(migrated.data).state != null and not legacy.worlds.real.has("recovery_days"), "Migrated history validates without mutating old source")
	legacy.last_summary = {}
	legacy.worlds.real.chaos = 120
	check(GameState.decode(legacy).state.data.worlds.real.chaos == 100, "Legacy unrest above new maximum is capped")
	var old := GameState.new().data
	old.format_version = 2
	old.erase("event_seed")
	for world in old.worlds.values():
		world.erase("chaos")
		world.erase("familiarity")
	var saves := SaveService.new(directory.path_join("migration"))
	DirAccess.make_dir_recursive_absolute(saves.path.get_base_dir())
	var file := FileAccess.open(saves.path, FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	var bytes := FileAccess.get_file_as_bytes(saves.path)
	var loaded: GameState = saves.load_game().state
	check(loaded != null and loaded.data.format_version == GameState.FORMAT_VERSION, "Format two migrates to current format")
	if loaded == null:
		return
	check(loaded.data.worlds.real.chaos == 0 and loaded.data.worlds.fantasy.familiarity.is_empty(), "Migration starts chaos and familiarity at zero")
	check(saves.load_game().state.data == loaded.data and FileAccess.get_file_as_bytes(saves.path) == bytes, "Repeated old loads keep same seed without rewriting")
	check(saves.save_game(loaded).is_empty() and FileAccess.get_file_as_bytes(saves.path + ".bak") == bytes, "First new save preserves format-two backup")
	old.worlds.real.erase("prices")
	check(GameState.decode(old).state == null, "Broken format-two fields are not silently repaired")

func _test_retry() -> void:
	var saves := RejectSave.new(directory.path_join("retry"))
	var s := GameSession.new(saves)
	check(s.saves.save_game(GameState.new()).is_empty() and s.continue_game().is_empty(), "New retry game")
	for index in range(3):
		add_offer(s.state, "real", index, ["moonwood", "rune_nails", "fairy_silk"], "padded_chair")
	# Select a repeatable severe event through a legitimate saved random seed.
	for seed in range(1000):
		s.state.data.event_seed = seed
		if ChaosRules.event_for(100, ChaosRules.roll_for(s.state, "real"), 100) == "inspection":
			break
	check(saves.save_game(s.state).is_empty(), "Save severe-event fixture")
	var original := s.state.data.duplicate(true)
	var bytes := FileAccess.get_file_as_bytes(saves.path)
	check(s.choose_world("real") and s.visit("shop") and s.end_round(), "Prepare severe event")
	check(s.event_id == "inspection" and s.state.data == original, "Event shown before any live-state mutation")
	var event_id := s.event_id
	saves.reject = true
	check(not s.finish_event() and not s.finish_event(), "Repeated saves fail")
	check(s.event_id == event_id and s.state.data == original and FileAccess.get_file_as_bytes(saves.path) == bytes, "Retry preserves event and original save bytes")
	saves.reject = false
	check(s.continue_game().is_empty() and s.choose_world("real") and s.visit("shop") and s.end_round(), "Replay after discard")
	check(s.event_id == event_id, "Reload cannot reroll today's event")
	check(s.finish_event() and not s.finish_event(), "Exactly one successful commit")
	check(s.state.data.worlds.real.chaos == 1 and s.state.data.worlds.real.day == 2, "Retry advances chaos and day exactly once")
	check(s.state.data.money == original.money and s.state.data.last_summary.sales[0].demand == 0, "Severe event suppresses actual sales")

func _test_validation(valid: Dictionary) -> void:
	for invalid in [-1, 101, 0.5, "1", true, null, INF]:
		var bad := valid.duplicate(true)
		bad.worlds.real.chaos = invalid
		check(GameState.decode(bad).state == null, "Invalid chaos rejected: " + str(invalid))
	for field in ["chaos", "familiarity", "recovery_days"]:
		var bad := valid.duplicate(true)
		bad.worlds.real.erase(field)
		check(GameState.decode(bad).state == null, "Missing world field rejected: " + field)
	for entry in [{"reduction": -1, "streak": 0}, {"reduction": 9, "streak": 0}, {"reduction": 0, "streak": 3}, {"reduction": 8, "streak": 1}, {"reduction": 1}]:
		var bad := valid.duplicate(true)
		bad.worlds.real.familiarity["kitchen_chair:magic_nails,oak"] = entry
		check(GameState.decode(bad).state == null, "Invalid familiarity rejected: " + str(entry))
	var bad := valid.duplicate(true)
	bad.worlds.real.familiarity["kitchen_chair:unknown,oak"] = {"reduction": 0, "streak": 0}
	check(GameState.decode(bad).state == null, "Unknown familiarity materials rejected")
	bad = valid.duplicate(true)
	bad.last_summary.chaos.roll = 100
	check(GameState.decode(bad).state == null, "Invalid stored event roll rejected")
	for invalid in [-1, 3, 0.5, true, null]:
		bad = valid.duplicate(true)
		bad.worlds.real.recovery_days = invalid
		check(GameState.decode(bad).state == null, "Invalid recovery counter rejected " + str(invalid))
	for field in ["offered", "before", "after", "risk", "recovery_before", "recovery_after", "rules_version"]:
		bad = valid.duplicate(true)
		bad.last_summary.chaos[field] = 101
		check(GameState.decode(bad).state == null, "Invalid trace rejected " + field)

func _test_scale_and_recovery() -> void:
	for world in GameState.WORLDS:
		var state := GameState.new()
		state.data.money = {"eur_cent": 1000000, "fantasy_pfennig": 1000000}
		var ids: Array = ["moonwood", "rune_nails", "fairy_silk"] if world == "real" else ["oak", "stainless_nails", "velvet"]
		var id := add_offer(state, world, 0, ids, "padded_chair")
		check(ChaosRules.offer_risk(state, world) == 36, "Single unusual item reaches beneficial band " + world)
		var normal_id := add_offer(state, world, 1, ["oak", "real_iron_nails"])
		var normal := MarketRules.demand(state, world)
		var bonus := ChaosRules.affected_demand(state, world, "curiosity")
		check(normal[id] >= 5 and bonus[id] > normal[id], "Attention has measurable demand benefit " + world)
		check(bonus[normal_id] == normal[normal_id], "Ordinary companion offers get no novelty bonus " + world)
		var prepared := ChaosRules.prepare_day(state, world)
		check(prepared.event_id == "curiosity", "Low unrest and unusual offer produce positive event " + world)
		state.data.inventory.prototype_ids.append(normal_id)
		add_offer(state, world, 1, ids, "padded_chair")
		add_offer(state, world, 2, ids, "padded_chair")
		check(ChaosRules.offer_risk(state, world) == 100, "Extreme offer total is capped at one hundred " + world)
		state.data.worlds[world].chaos = 99
		prepared = ChaosRules.prepare_day(state, world)
		check(prepared.diagnostics.after == 100, "World reaches maximum with sufficient exposure " + world)
		prepared = ChaosRules.prepare_day(prepared.state, world)
		check(prepared.diagnostics.after == 100, "World never grows beyond maximum " + world)

		state = GameState.new()
		state.data.worlds[world].chaos = 2
		var s := GameSession.new(SaveService.new(directory.path_join("recovery-" + world)))
		check(s.saves.save_game(GameState.new()).is_empty() and s.continue_game().is_empty(), "New recovery game " + world)
		s.state = state
		day(s, world)
		day(s, world)
		check(s.state.data.worlds[world].chaos == 2 and s.state.data.worlds[world].recovery_days == 2, "Two lower-offer days do not yet reduce unrest " + world)
		check(s.continue_game().is_empty() and s.state.data.worlds[world].recovery_days == 2, "Recovery counter survives reload " + world)
		day(s, "fantasy" if world == "real" else "real")
		check(s.state.data.worlds[world].recovery_days == 2, "Inactive world pauses recovery " + world)
		day(s, world)
		check(s.state.data.worlds[world].chaos == 1 and s.state.data.worlds[world].recovery_days == 0, "Third lower-offer day reduces world by one " + world)
		for index in range(3):
			day(s, world)
		check(s.state.data.worlds[world].chaos == 0, "Even a one-point gap recovers completely " + world)
		day(s, world)
		check(s.state.data.worlds[world].chaos == 0, "Recovery never falls below zero " + world)
	check(ChaosRules.evolution(20, 20, 2) == {"chaos": 20, "recovery_days": 0}, "Equal offer resets recovery streak")
	check(ChaosRules.evolution(20, 21, 2) == {"chaos": 21, "recovery_days": 0}, "Higher offer resets recovery and grows only once")
	var failing := RejectSave.new(directory.path_join("recovery-retry"))
	var retry := GameSession.new(failing)
	check(retry.saves.save_game(GameState.new()).is_empty() and retry.continue_game().is_empty(), "New recovery retry game")
	retry.state.data.worlds.real.chaos = 1
	retry.state.data.worlds.real.recovery_days = 2
	check(retry.choose_world("real") and retry.visit("smith") and retry.end_round(), "Prepare recovery on third day")
	failing.reject = true
	check(not retry.finish_event() and not retry.finish_event() and retry.state.data.worlds.real.chaos == 1, "Failed saves do not commit recovery")
	failing.reject = false
	check(retry.finish_event() and retry.state.data.worlds.real.chaos == 0, "Successful retry commits recovery exactly once")

func _test_dialogue() -> void:
	for world in GameState.WORLDS:
		var state := GameState.new()
		var id := add_offer(state, world, 0, ["moonwood", "rune_nails", "fairy_silk"] if world == "real" else ["oak", "stainless_nails", "velvet"], "padded_chair")
		for merchant in ["smith", "sawmill", "tailor"]:
			var before := state.data.duplicate(true)
			var lines := " ".join(MerchantDialogue.lines(state, world, merchant))
			check(lines.contains("zusätzliche Interessenten") and not lines.contains("Chaos") and not lines.contains("36"), "Conversation explains attention without numbers " + world + merchant)
			check(state.data == before, "Conversation never mutates day or world " + world + merchant)
		state.data.worlds[world].chaos = 80
		check(" ".join(MerchantDialogue.lines(state, world, "smith")).contains("trauen sich kaum"), "Dialogue reflects severe unrest " + world)
		state.data.worlds[world].recovery_days = 1
		state.data.worlds[world].familiarity[ChaosRules.variant_key(state.data.prototypes[id])] = {"reduction": 1, "streak": 0}
		var lines := " ".join(MerchantDialogue.lines(state, world, "smith"))
		check(lines.contains("legt sich die Unruhe") and lines.contains("gewöhnt"), "Dialogue explains recovery and habituation " + world)
		var local: String = GameCatalog.materials_for(world, "smith")[0]
		state.data.worlds[world].dumping_materials[local] = 1
		check(" ".join(MerchantDialogue.lines(state, world, "smith")).contains("Machst du so weiter"), "Dialogue explains first supplier warning " + world)
		state.data.worlds[world].dumping_materials[local] = 2
		check(" ".join(MerchantDialogue.lines(state, world, "smith")).contains("höhere Preise"), "Dialogue explains actual surcharges " + world)
