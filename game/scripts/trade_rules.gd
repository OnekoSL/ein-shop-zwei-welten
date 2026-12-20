class_name TradeRules
extends RefCounted
## Pure calculations. Settlement works on a copy, never on the live session.

const FAMILIARITY_ENABLED := true
const MAX_IMPORT_DECAY_PERCENT := 10
const ROCKING_CHAIR_BONUS := 800

static func is_unique(prototype: Dictionary) -> bool:
	for id in prototype.get("material_ids", []):
		if GameCatalog.is_exotic(id):
			return true
	return false

static func quality(material_ids: Array, skill: int) -> int:
	var sum := 0
	for id in material_ids:
		sum += GameCatalog.material(id).quality
	return roundi(float(sum) / material_ids.size()) + 2 * (skill - 1)

static func limit(prototype: Dictionary) -> int:
	if is_unique(prototype):
		return 1
	return maxi(1, floori(GameCatalog.RECIPES[prototype.recipe_id].basis / maxf(1.0, prototype.quality)))

static func value(prototype: Dictionary, world: String, state: GameState = null) -> int:
	var recipe: Dictionary = GameCatalog.RECIPES[prototype.recipe_id]
	var amount: float = prototype.quality * recipe[world + "_value"]
	var base := roundi(amount)
	var imported := 0
	for id in prototype.material_ids:
		var item := GameCatalog.material(id)
		if item.world != world:
			imported += 1
			var tier: int = int(item.quality) / 10
			amount += tier * 500 if world == "fantasy" else (tier - 1) * 1000
	# The design bonus belongs to the chair and does not wear off with exposure.
	if prototype.recipe_id == "rocking_chair" and imported > 0 and imported < prototype.material_ids.size():
		amount += ROCKING_CHAIR_BONUS
		base += ROCKING_CHAIR_BONUS
	# Keep legacy fractional qualities and the original rounding order intact.
	var initial := roundi(amount)
	var premium := initial - base
	if is_unique(prototype):
		# A unique piece keeps its local collector bonus even when familiar.
		var cap: int = GameCatalog.MARKET[recipe.category][world][2]
		base = mini(base + 1200, cap)
		initial = mini(initial + 1200, cap)
	if state == null or not FAMILIARITY_ENABLED or initial == base:
		return initial
	var key := ChaosRules.variant_key(prototype)
	var progress: int = state.data.worlds[world].familiarity.get(key, {}).get("reduction", 0)
	if progress == 0:
		return initial
	var steps := ChaosRules.base_risk(prototype, world)
	if steps == 0:
		return initial
	# Compare the two original price labels only to guard against a wider gap.
	# No conversion, no increase on the cheaper side, no circular dependency.
	var other := value(prototype, "fantasy" if world == "real" else "real")
	var room := maxi(0, initial - maxi(base, other))
	var decay := mini(room, roundi(premium * MAX_IMPORT_DECAY_PERCENT / 100.0))
	return initial - roundi(decay * mini(progress, steps) / float(steps))

static func value_trend(prototype: Dictionary, world: String, state: GameState) -> Dictionary:
	var initial := value(prototype, world)
	var current := value(prototype, world, state)
	return {"initial": initial, "current": current, "change": current - initial}

static func costs(prototype: Dictionary, state: GameState) -> Dictionary:
	var result := {"eur_cent": 0, "fantasy_pfennig": 0}
	if is_unique(prototype):
		return result # The only copy was built and paid for before display.
	for id in prototype.material_ids:
		var item := GameCatalog.material(id)
		result[GameCatalog.currency(item.world)] += state.data.worlds[item.world].prices[id] * GameCatalog.amount(prototype.recipe_id, item.group)
	return result

static func settle(state: GameState, world: String, demand_override: Dictionary = {}) -> Dictionary:
	var next := state.copy()
	var demand := MarketRules.demand(state, world) if demand_override.is_empty() else demand_override
	var budget: Dictionary = state.data.money.duplicate()
	var expense := {"eur_cent": 0, "fantasy_pfennig": 0}
	var income := {"eur_cent": 0, "fantasy_pfennig": 0}
	var rows: Array = []
	var currency := GameCatalog.currency(world)
	for index in range(3):
		var slot: Variant = state.data.worlds[world].display[index]
		if slot == null:
			continue
		var prototype: Dictionary = state.data.prototypes[slot.prototype_id]
		var unique := is_unique(prototype)
		var unit_cost := costs(prototype, state)
		var affordable: int = 0 if unique else GameState.MAX_VALUE
		for key in budget:
			if unit_cost[key] > 0:
				affordable = mini(affordable, int(budget[key]) / int(unit_cost[key]))
		var interested: int = demand.get(slot.prototype_id, 0)
		var maximum := limit(prototype)
		var count := mini(interested, mini(maximum, affordable))
		var sold_prototype := interested > 0 and affordable == 0
		var paid := {"eur_cent": 0, "fantasy_pfennig": 0}
		for key in budget:
			paid[key] = count * unit_cost[key]
			budget[key] -= paid[key]
			expense[key] += paid[key]
		var revenue: int = (1 if sold_prototype else count) * slot.price_minor
		income[currency] += revenue
		rows.append({"slot": index + 1, "prototype_id": slot.prototype_id, "recipe_id": prototype.recipe_id,
			"demand": interested, "limit": maximum, "affordable": affordable, "sold": count,
			"prototype_sold": sold_prototype, "costs": paid, "revenue": revenue, "price_minor": slot.price_minor})
		if unique:
			rows.back()["unique"] = true
		if sold_prototype:
			next.data.prototypes.erase(slot.prototype_id)
			next.data.worlds[world].display[index] = null
	# Receipts from every slot, including prototypes, become available only here.
	for key in budget:
		next.data.money[key] = budget[key] + income[key]
	return {"state": next, "rows": rows, "costs": expense, "income": income}
