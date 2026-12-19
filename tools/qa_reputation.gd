extends SceneTree
## Dumping boundaries, local cost comparisons, supplier effects and persistence.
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

func offer(state: GameState, index: int = 0, ids: Array = ["oak", "real_iron_nails"], world: String = "real", price: int = 2400) -> String:
	var order: int = state.data.next_prototype_id
	var id := "p%d" % order
	state.data.next_prototype_id += 1
	state.data.prototypes[id] = {"recipe_id": "kitchen_chair", "material_ids": ids, "quality": TradeRules.quality(ids, 1), "created_order": order, "analyzed": false}
	state.data.worlds[world].display[index] = {"prototype_id": id, "price_minor": price}
	return id

func day(s: GameSession, world: String = "real", location: String = "shop") -> void:
	check(s.choose_world(world) and s.visit(location) and s.end_round() and s.finish_event() and s.next_round(), "Complete " + world + " " + location)

func _run() -> void:
	var state := GameState.new()
	var mixed := {"recipe_id": "kitchen_chair", "material_ids": ["oak", "magic_nails"], "quality": 20}
	check(ReputationRules.comparison_cost(mixed, state, "real") == 1600, "10 EUR oak plus local steel nails yields 16 EUR comparison")
	check(ReputationRules.comparison_cost(mixed, state, "fantasy") == 2400, "Fantasy compares ironwood plus magic nails at 24 S")
	check(TradeRules.costs(mixed, state) == {"eur_cent": 1000, "fantasy_pfennig": 1000}, "Actual mixed-currency costs remain separate")
	for world in GameState.WORLDS:
		for row in GameCatalog.MATERIAL_ROWS:
			var equivalent := GameCatalog.material(ReputationRules.local_equivalent(row[0], world))
			check(equivalent.world == world and equivalent.group == row[4] and equivalent.quality == row[6], "Comparable local material " + world + row[0])
	for pair in [[3999, true], [4000, true], [4001, false], [5000, false]]:
		var result := ReputationRules.assessment(mixed, pair[0], state, "real")
		check(result.below_value == pair[1], "Exact 20 percent boundary at " + str(pair[0]))
	var odd_value: Dictionary = mixed.duplicate(true)
	odd_value.quality = 20.005
	check(TradeRules.value(odd_value, "real") == 5001, "Fractional legacy quality gives odd minor-unit value")
	check(ReputationRules.assessment(odd_value, 4000, state, "real").below_value and not ReputationRules.assessment(odd_value, 4001, state, "real").below_value, "No rounding ambiguity at non-divisible 80 percent value")
	var costly := {"recipe_id": "kitchen_chair", "material_ids": ["beech", "stainless_nails"], "quality": 1}
	for pair in [[2699, true], [2700, false], [2701, false]]:
		var result := ReputationRules.assessment(costly, pair[0], state, "real")
		check(result.below_cost == pair[1] and not result.below_value, "Cost criterion works independently at " + str(pair[0]))
	state.data.worlds.real.dumping_materials = {"oak": 6, "steel_nails": 6}
	state.data.worlds.real.prices = ReputationRules.prices(state, "real", 0)
	check(state.data.worlds.real.prices.oak == 1500 and ReputationRules.comparison_cost(mixed, state, "real") == 1600, "Supplier surcharge cannot inflate its own dumping threshold")
	state.data.worlds.real.price_week = 1
	check(ReputationRules.comparison_cost(mixed, state, "real") == 1640, "Regular weekly changes still affect local comparison")
	for pair in [[0, 0], [1, 0], [2, 10], [3, 20], [6, 50], [20, 50]]:
		check(ReputationRules.surcharge(pair[0]) == pair[1], "Bounded surcharge for warnings " + str(pair[0]))

	var saves := SaveService.new(directory.path_join("flow"))
	var s := GameSession.new(saves)
	check(s.saves.save_game(GameState.new()).is_empty() and s.continue_game().is_empty(), "New supplier-response game")
	s.state.data.money = {"eur_cent": 1000000, "fantasy_pfennig": 1000000}
	var id := offer(s.state)
	var original_other: Dictionary = s.state.data.worlds.fantasy.duplicate(true)
	day(s)
	check(s.state.data.worlds.real.reputation == 99 and s.state.data.worlds.real.dumping_materials == {"oak": 1, "real_iron_nails": 1}, "First dumping opening day warns only the required suppliers")
	check(s.state.data.last_summary.dumping.raised_materials.is_empty(), "First warning has no surcharge")
	offer(s.state, 1)
	day(s)
	check(s.state.data.worlds.real.reputation == 98 and s.state.data.worlds.real.dumping_materials.oak == 2, "Duplicate offers count once per day for reputation and materials")
	check(s.state.data.worlds.real.prices.oak == 1000, "Reaction never changes the day just settled")
	check(s.state.data.last_summary.dumping.raised_materials.size() == 2, "Second day announces exact two affected materials")
	check(s.state.data.worlds.fantasy == original_other, "No cross-world supplier or reputation reaction")
	check(s.choose_world("real") and s.visit("sawmill"), "Visit supplier on following day")
	check(s.state.data.worlds.real.prices.oak == 1100 and s.state.data.worlds.real.prices.pine == 500 and s.state.data.worlds.real.prices.real_iron_nails == 330, "Ten percent targets only required materials")
	var before_buy: int = s.state.data.money.eur_cent
	check(s.buy_material("oak", 2) and s.state.data.money.eur_cent == before_buy - 2200, "Purchase pays the actual surcharged price")
	check(TradeRules.costs(s.state.data.prototypes[id], s.state).eur_cent == 1430, "Subsequent production uses both supplier surcharges")
	check(s.end_round() and s.finish_event() and s.next_round(), "Complete supplier day")
	check(s.state.data.worlds.real.reputation == 98 and s.state.data.worlds.real.dumping_materials.oak == 2, "Closed shop does not add dumping warnings")
	var frozen: Dictionary = s.state.data.worlds.real.duplicate(true)
	day(s, "fantasy", "library")
	check(s.state.data.worlds.real == frozen, "Inactive supplier world fully pauses")
	s.state.data.worlds.real.day = 8
	check(s.choose_world("real") and s.visit("shop"), "Activate next price week")
	check(s.state.data.worlds.real.prices.oak == 1210 and s.state.data.worlds.real.prices.real_iron_nails == 297, "Surcharge multiplies new regular weekly prices")
	check(s.set_price(0, 3000) and s.set_price(1, 3000), "Raise both offers to fair prices")
	check(s.end_round() and s.finish_event() and s.next_round(), "Commit fair pricing")
	check(s.state.data.worlds.real.reputation == 98 and s.state.data.last_summary.dumping.offers.is_empty(), "Fair prices stop new reactions without erasing old ones")
	var exact := s.state.data.duplicate(true)
	check(s.continue_game().is_empty() and s.state.data == exact, "Supplier state round-trips exactly")

	# Import comparison does not give a local supplier control over foreign inputs.
	state = GameState.new()
	offer(state, 0, ["oak", "magic_nails"], "real", 4000)
	var next := state.copy()
	var report := ReputationRules.apply_response(state, next, "real", "shop")
	check(report.offers.size() == 1 and next.data.worlds.real.dumping_materials == {"oak": 1}, "Mixed import only marks the actually required local input")
	check(not next.data.worlds.real.dumping_materials.has("steel_nails") and next.data.worlds.fantasy.dumping_materials.is_empty(), "Comparison equivalents and foreign suppliers are not surcharged")
	state.data.money = {"eur_cent": 0, "fantasy_pfennig": 0}
	var liquidated := TradeRules.settle(state, "real", {"p1": 1})
	report = ReputationRules.apply_response(state, liquidated.state, "real", "shop")
	check(not liquidated.state.data.prototypes.has("p1") and report.offers.size() == 1, "Sold prototype is still evaluated from today's offer snapshot")
	# An event blocking sales does not hide public dumping prices on an opening day.
	var closed := TradeRules.settle(state, "real", {"p1": 0})
	report = ReputationRules.apply_response(state, closed.state, "real", "shop")
	check(report.offers.size() == 1 and closed.rows[0].sold == 0, "No-sales dumping offer still observed")
	state = GameState.new()
	offer(state, 0, ["oak", "real_iron_nails"], "real", 1)
	for index in range(110):
		next = state.copy()
		ReputationRules.apply_response(state, next, "real", "shop")
		state = next
	check(state.data.worlds.real.reputation == 0 and state.data.worlds.real.dumping_materials.oak == 6, "Long-term counters and surcharge remain bounded")
	check(ReputationRules.prices(state, "real", 0).oak == 1500, "Repeated dumping caps at fifty percent")
	_test_migration()
	_test_retry()
	_test_validation(exact)
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	file.close()
	print("REPUTATION QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)

func _test_migration() -> void:
	var old := GameState.new().data
	old.format_version = 3
	old.event_seed = 123
	old.worlds.real.chaos = 9
	old.worlds.real.familiarity = {"kitchen_chair:magic_nails,oak": {"reduction": 2, "streak": 1}}
	for world in old.worlds.values():
		world.erase("reputation")
		world.erase("dumping_materials")
	var saves := SaveService.new(directory.path_join("migration"))
	DirAccess.make_dir_recursive_absolute(saves.path.get_base_dir())
	var file := FileAccess.open(saves.path, FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	var bytes := FileAccess.get_file_as_bytes(saves.path)
	var loaded: GameState = saves.load_game().state
	check(loaded != null and loaded.data.format_version == GameState.FORMAT_VERSION, "Format three migrates to current format")
	if loaded == null:
		return
	check(loaded.data.event_seed == 123 and loaded.data.worlds.real.chaos == 9 and loaded.data.worlds.real.familiarity["kitchen_chair:magic_nails,oak"] == {"reduction": 4, "streak": 1}, "Migration preserves chaos and event randomness and scales familiarity")
	check(loaded.data.worlds.real.reputation == 100 and loaded.data.worlds.real.dumping_materials.is_empty(), "Old games start without retroactive punishment")
	check(FileAccess.get_file_as_bytes(saves.path) == bytes and saves.save_game(loaded).is_empty() and FileAccess.get_file_as_bytes(saves.path + ".bak") == bytes, "Migration is read-only until save and preserves original backup")
	old.worlds.real.erase("chaos")
	check(GameState.decode(old).state == null, "Broken chaos data is never repaired by reputation migration")

func _test_retry() -> void:
	var saves := RejectSave.new(directory.path_join("retry"))
	var s := GameSession.new(saves)
	check(s.saves.save_game(GameState.new()).is_empty() and s.continue_game().is_empty(), "New retry fixture")
	offer(s.state)
	day(s)
	var original := s.state.data.duplicate(true)
	var bytes := FileAccess.get_file_as_bytes(saves.path)
	check(s.choose_world("real") and s.visit("shop") and s.end_round(), "Prepare second dumping day")
	saves.reject = true
	check(not s.finish_event() and not s.finish_event(), "Repeated failed saves")
	check(s.state.data == original and FileAccess.get_file_as_bytes(saves.path) == bytes, "Failed saves do not commit supplier warnings or reputation")
	check(s.continue_game().is_empty() and s.state.data == original, "Discard restores full supplier boundary")
	check(s.choose_world("real") and s.visit("shop") and s.end_round(), "Replay dumping day")
	saves.reject = false
	check(s.finish_event() and not s.finish_event(), "Retry commits exactly once")
	check(s.state.data.worlds.real.reputation == 98 and s.state.data.worlds.real.dumping_materials.oak == 2, "No duplicated penalty on retry")

func _test_validation(valid: Dictionary) -> void:
	for invalid in [-1, 101, 1.5, true, "99", null]:
		var bad := valid.duplicate(true)
		bad.worlds.real.reputation = invalid
		check(GameState.decode(bad).state == null, "Invalid reputation rejected: " + str(invalid))
	for invalid in [0, 7, 1.5, true, "2", null]:
		var bad := valid.duplicate(true)
		bad.worlds.real.dumping_materials.oak = invalid
		check(GameState.decode(bad).state == null, "Invalid material warnings rejected: " + str(invalid))
	for id in ["unknown", "magic_nails"]:
		var bad := valid.duplicate(true)
		bad.worlds.real.dumping_materials[id] = 2
		check(GameState.decode(bad).state == null, "Invalid local supplier rejected: " + id)
	for field in ["reputation", "dumping_materials"]:
		var bad := valid.duplicate(true)
		bad.worlds.real.erase(field)
		check(GameState.decode(bad).state == null, "Missing reputation field rejected: " + field)
	var bad := valid.duplicate(true)
	bad.last_summary.dumping = {"offers": [], "raised_materials": ["oak"]}
	check(GameState.decode(bad).state == null, "Unjustified supplier reaction report rejected")
