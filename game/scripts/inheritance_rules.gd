class_name InheritanceRules
extends RefCounted
## The two clocks advance independently. Amounts are in Cent and Pfennig.

const DUE_DAY := 366
const LEVELS := {
	"easy": {"real": 2_000_000, "fantasy": 1_200_000},
	"normal": {"real": 8_000_000, "fantasy": 6_000_000},
	"hard": {"real": 18_000_000, "fantasy": 26_000_000},
	"impossible": {"real": 29_100_000, "fantasy": 32_600_000}
}
const NAMES := {"easy": "Leicht", "normal": "Normal", "hard": "Schwer", "impossible": "Unmöglich"}


static func start(difficulty: String) -> GameState:
	var state := GameState.new()
	state.data.inheritance = {
		"difficulty": difficulty, "amounts": LEVELS[difficulty].duplicate(),
		"letter_read": false, "results": {"real": "open", "fantasy": "open"}
	}
	state.data.money = {"eur_cent": 0, "fantasy_pfennig": 0}
	for materials in [["pine", "real_iron_nails"], ["spruce", "fantasy_iron_nails"]]:
		for material in materials:
			state.data.inventory.materials[material] = 1
		var order: int = state.data.next_prototype_id
		var id := "p%06d" % order
		state.data.prototypes[id] = {"recipe_id": "kitchen_chair", "material_ids": materials,
			"quality": TradeRules.quality(materials, 1), "created_order": order, "analyzed": false}
		state.data.inventory.prototype_ids.append(id)
		state.data.next_prototype_id += 1
	return state


static func other(world: String) -> String:
	return "fantasy" if world == "real" else "real"


static func settle(state: GameState, world: String) -> GameState:
	var next := state.copy()
	var contract: Dictionary = next.data.inheritance
	var currency := GameCatalog.currency(world)
	if next.data.money[currency] >= contract.amounts[world]:
		next.data.money[currency] -= contract.amounts[world]
		contract.results[world] = "paid"
	else:
		contract.results[world] = "lost"
		var shop: Dictionary = next.data.worlds[world]
		for slot in shop.display:
			if slot != null:
				next.data.prototypes.erase(slot.prototype_id)
		shop.display.fill(null)
		ChaosRules.reset_absent_streaks(next, world)
	return next


static func validate(data: Dictionary) -> String:
	var contract: Variant = data.get("inheritance")
	if not contract is Dictionary:
		return "Die Angaben zu Omas Erbe fehlen."
	if contract.is_empty():
		return "" # Pre-0.8.0 games continue without a deadline.
	if not contract.get("difficulty") in LEVELS or not contract.get("letter_read") is bool \
		or not contract.get("results") is Dictionary or contract.results.size() != 2 \
		or not contract.get("amounts") is Dictionary or contract.amounts.size() != 2:
		return "Die Angaben zu Omas Erbe sind ungültig."
	for world in GameState.WORLDS:
		var amount: Variant = contract.amounts.get(world)
		if not GameState.is_integer(amount, 1) or amount != LEVELS[contract.difficulty][world]:
			return "Die Forderung passt nicht zum Schwierigkeitsgrad."
		var result: Variant = contract.results.get(world)
		var shop: Dictionary = data.worlds[world]
		if not result in ["open", "paid", "lost", "abandoned"] or shop.day > DUE_DAY \
			or (not contract.letter_read and shop.day != 1) \
			or (result in ["paid", "lost"] and shop.day != DUE_DAY) \
			or (result == "abandoned" and contract.results.get(other(world)) != "paid") \
			or (result == "lost" and shop.display.count(null) != 3):
			return "Welttag und Abrechnung stimmen nicht überein."
	return ""
