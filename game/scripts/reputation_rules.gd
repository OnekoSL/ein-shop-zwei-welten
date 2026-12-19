class_name ReputationRules
extends RefCounted
## Local dumping assessment and supplier responses; no currency conversion.

const INITIAL_REPUTATION := 100
const SURCHARGE_STEP := 10
const MAX_SURCHARGE := 50
const MAX_WARNINGS := 6

static func local_equivalent(material_id: String, world: String) -> String:
	var material := GameCatalog.material(material_id)
	if material.world == world:
		return material_id
	var best := ""
	var distance := 1000000
	for row in GameCatalog.MATERIAL_ROWS:
		if row[2] == world and row[4] == material.group:
			var difference := absi(int(row[6]) - int(material.quality))
			if difference < distance:
				best = row[0]
				distance = difference
	return best

static func comparison_cost(prototype: Dictionary, state: GameState, world: String) -> int:
	# Regular current-week prices prevent retaliation from creating its own trigger.
	var regular := GameCatalog.prices(world, state.data.worlds[world].price_week)
	var total := 0
	for material_id in prototype.material_ids:
		total += regular[local_equivalent(material_id, world)]
	return total

static func assessment(prototype: Dictionary, price: int, state: GameState, world: String) -> Dictionary:
	var worth := TradeRules.value(prototype, world)
	var cost := comparison_cost(prototype, state, world)
	# Inclusive 20% discount, strict under-cost check; exact minor-unit arithmetic.
	return {"product_value": worth, "comparison_cost": cost,
		"below_value": price * 5 <= worth * 4, "below_cost": price < cost}

static func surcharge(warnings: int) -> int:
	return mini(MAX_SURCHARGE, maxi(0, warnings - 1) * SURCHARGE_STEP)

static func prices(state: GameState, world: String, week: int) -> Dictionary:
	var result := GameCatalog.prices(world, week)
	for id in state.data.worlds[world].dumping_materials:
		var percent := surcharge(state.data.worlds[world].dumping_materials[id])
		# Round to the nearest minor unit without floating point.
		result[id] = (int(result[id]) * (100 + percent) + 50) / 100
	return result

static func apply_response(source: GameState, next: GameState, world: String, location: String) -> Dictionary:
	var report := {"offers": [], "raised_materials": []}
	if location != "shop":
		return report
	var affected: Dictionary = {}
	for index in range(3):
		var slot: Variant = source.data.worlds[world].display[index]
		if slot == null:
			continue
		var prototype: Dictionary = source.data.prototypes[slot.prototype_id]
		var result := assessment(prototype, slot.price_minor, source, world)
		if not result.below_value and not result.below_cost:
			continue
		result.merge({"slot": index + 1, "recipe_id": prototype.recipe_id, "price_minor": slot.price_minor})
		report.offers.append(result)
		for id in prototype.material_ids:
			if GameCatalog.material(id).world == world:
				affected[id] = true
	if report.offers.is_empty():
		return report
	var target: Dictionary = next.data.worlds[world]
	target.reputation = maxi(0, target.reputation - 1)
	# One warning per required material and opening day, regardless of duplicate slots.
	for id in affected:
		var previous: int = target.dumping_materials.get(id, 0)
		var count := mini(MAX_WARNINGS, previous + 1)
		target.dumping_materials[id] = count
		if surcharge(count) > surcharge(previous):
			report.raised_materials.append(id)
	return report

static func validate_world(world: Dictionary, world_id: String) -> String:
	if not GameState.is_integer(world.get("reputation")) or world.reputation > INITIAL_REPUTATION \
		or not world.get("dumping_materials") is Dictionary:
		return "Händleransehen oder Rohstoffreaktionen sind ungültig."
	for id in world.dumping_materials:
		if not id is String:
			return "Eine Rohstoffreaktion hat keine gültige Material-ID."
		var material := GameCatalog.material(id)
		if material.is_empty() or material.world != world_id:
			return "Eine Händlerreaktion betrifft einen unbekannten oder fremden Rohstoff."
		if not GameState.is_integer(world.dumping_materials[id], 1) or world.dumping_materials[id] > MAX_WARNINGS:
			return "Die Stärke einer Händlerreaktion ist ungültig."
	return ""

static func validate_report(report: Variant, world_id: String) -> String:
	if not report is Dictionary or not report.get("offers") is Array or not report.get("raised_materials") is Array:
		return "Der Bericht zu Händlerreaktionen ist unvollständig."
	var slots: Array = []
	for offer in report.offers:
		if not offer is Dictionary:
			return "Ein Dumpingangebot ist ungültig."
		for key in ["slot", "price_minor", "product_value", "comparison_cost"]:
			if not GameState.is_integer(offer.get(key)):
				return "Ein Dumpingangebot enthält ungültige Werte."
		if offer.slot < 1 or offer.slot > 3 or offer.slot in slots or not GameCatalog.RECIPES.has(offer.get("recipe_id")):
			return "Die Zuordnung eines Dumpingangebots ist ungültig."
		slots.append(offer.slot)
		if not offer.get("below_value") is bool or not offer.get("below_cost") is bool \
			or not (offer.below_value or offer.below_cost) \
			or offer.below_value != (offer.price_minor * 5 <= offer.product_value * 4) \
			or offer.below_cost != (offer.price_minor < offer.comparison_cost):
			return "Die Begründung eines Dumpingangebots ist ungültig."
	var seen: Array = []
	for id in report.raised_materials:
		if not id is String:
			return "Der Bericht nennt einen ungültigen Rohstoff."
		var material := GameCatalog.material(id)
		if material.is_empty() or material.world != world_id or id in seen or report.offers.is_empty():
			return "Der Bericht nennt eine ungültige Rohstoffreaktion."
		seen.append(id)
	return ""
