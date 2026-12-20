class_name ChaosRules
extends RefCounted
## Hidden world effects. Pure day preparation; only a successful save commits it.

const HABITUATION_DAYS := 3
const RECOVERY_DAYS := 3
const MAX_CHAOS := 100
const ATTENTION_MIN := 20
const ATTENTION_MAX := 40
# Test balance: [our world, fantasy world]. Ordinary local materials are harmless.
const LEGACY_MATERIAL_RISK := {
	"pine": [0, 0], "oak": [0, 0], "beech": [0, 0],
	"real_iron_nails": [0, 0], "steel_nails": [0, 1], "stainless_nails": [0, 3],
	"linen": [0, 0], "cotton": [0, 0], "velvet": [0, 1],
	"spruce": [0, 0], "ironwood": [2, 0], "moonwood": [6, 0],
	"fantasy_iron_nails": [0, 0], "magic_nails": [4, 0], "rune_nails": [6, 0],
	"wool": [0, 0], "spider_silk": [3, 0], "fairy_silk": [6, 0]
}
const MATERIAL_RISK := {
	"pine": [0, 0], "oak": [0, 0], "beech": [0, 0],
	"real_iron_nails": [0, 0], "steel_nails": [0, 8], "stainless_nails": [0, 24],
	"linen": [0, 0], "cotton": [0, 0], "velvet": [0, 12],
	"spruce": [0, 0], "ironwood": [4, 0], "moonwood": [12, 0],
	"fantasy_iron_nails": [0, 0], "magic_nails": [8, 0], "rune_nails": [12, 0],
	"wool": [0, 0], "spider_silk": [6, 0], "fairy_silk": [12, 0],
	"ebony": [0, 20], "titanium": [0, 16], "cashmere": [0, 14], "amber": [0, 18],
	"dragonwood": [20, 0], "mithril": [16, 0], "phoenix_silk": [14, 0], "star_crystal": [18, 0]
}
const EVENTS := {
	"curiosity": {"demand_percent": 120, "title": "Neugier auf deine Waren",
		"real": "Deine ungewöhnlichen Waren machen neugierig. Zusätzliche Interessenten schauen sich diese Angebote an.",
		"fantasy": "Deine ungewöhnlichen Waren sind auf dem Markt im Gespräch. Zusätzliche Interessenten suchen nach diesen Angeboten."},
	"quiet": {"demand_percent": 100, "title": "Ein ruhiger Abend",
		"real": "Die Straßen werden still. Heute gibt es keine außergewöhnlichen Vorkommnisse.",
		"fantasy": "Die Laternen gehen an. Händler packen zusammen, und der Abend bleibt friedlich."},
	"rumors": {"demand_percent": 80, "title": "Gerüchte in der Nachbarschaft",
		"real": "Vor deinem Schaufenster wird getuschelt. Manche halten Abstand; heute interessieren sich weniger Menschen für deine Waren.",
		"fantasy": "Auf dem Platz erzählt man sich seltsame Dinge über deinen Laden. Einige Käufer bleiben heute lieber fern."},
	"concern": {"demand_percent": 50, "title": "Misstrauen macht die Runde",
		"real": "Die Nachbarn diskutieren über die ungewöhnlichen Waren. Viele Kunden wenden sich heute vorsichtshalber anderen Geschäften zu.",
		"fantasy": "Eine Warnung vor deinen Waren geht durch die Stadt. Viele Kunden suchen heute lieber vertraute Händler auf."},
	"inspection": {"demand_percent": 0, "title": "Unangenehme Aufmerksamkeit",
		"real": "Eine Untersuchung deiner Auslage zieht Schaulustige an. Heute kommt in deinem Laden kein Verkauf zustande.",
		"fantasy": "Die Stadtwache lässt deine Auslage untersuchen. Heute kommt in deinem Laden kein Verkauf zustande."}
}

static func variant_key(prototype: Dictionary) -> String:
	var ids: Array = prototype.material_ids.duplicate()
	ids.sort()
	return prototype.recipe_id + ":" + ",".join(ids)

static func prototype_from_key(key: String) -> Dictionary:
	var parts := key.split(":")
	if parts.size() != 2:
		return {}
	var ids: Array = Array(parts[1].split(","))
	if RestorationRules.is_find(parts[0]) and ids.size() == 1 and ids[0] in ["pine", "spruce", "moonwood", "oak"]:
		return {"recipe_id": parts[0], "material_ids": ids}
	if not GameCatalog.materials_match(parts[0], ids):
		return {}
	var prototype := {"recipe_id": parts[0], "material_ids": ids}
	return prototype if variant_key(prototype) == key else {}

static func base_risk(prototype: Dictionary, world: String, legacy: bool = false) -> int:
	var total := 0
	for id in prototype.material_ids:
		var risk: Array = LEGACY_MATERIAL_RISK.get(id, [0, 0]) if legacy else MATERIAL_RISK[id]
		total += risk[0 if world == "real" else 1]
	return total

static func product_risk(state: GameState, world: String, prototype: Dictionary) -> int:
	var reduction: int = state.data.worlds[world].familiarity.get(variant_key(prototype), {}).get("reduction", 0)
	return maxi(0, base_risk(prototype, world) - reduction)

static func _visible_slots(state: GameState, world: String) -> Array:
	var display: Array = state.data.worlds[world].display
	var visit: Dictionary = state.data.get("weekly", {})
	if visit.get("world") == world and visit.rented:
		return display + visit.slots
	return display

static func active_variants(state: GameState, world: String) -> Dictionary:
	var result: Dictionary = {}
	for slot in _visible_slots(state, world):
		if slot != null:
			var prototype := WeeklyMarket.piece(state, slot.prototype_id)
			result[variant_key(prototype)] = prototype
	return result

static func offer_risk(state: GameState, world: String) -> int:
	var total := 0
	for slot in _visible_slots(state, world):
		if slot == null:
			continue
		var prototype := WeeklyMarket.piece(state, slot.prototype_id)
		total += product_risk(state, world, prototype)
	return mini(MAX_CHAOS, total)

static func reset_absent_streaks(state: GameState, world: String) -> void:
	var present := active_variants(state, world)
	for key in state.data.worlds[world].familiarity:
		if not present.has(key):
			state.data.worlds[world].familiarity[key].streak = 0

static func legacy_event_for(risk: int, roll: int) -> String:
	# Cumulative thresholds: increasing risk never improves the same random draw.
	if roll < mini(20, maxi(0, risk - 10) * 2):
		return "inspection"
	if roll < mini(50, maxi(0, risk - 4) * 4):
		return "concern"
	if roll < mini(80, risk * 5):
		return "rumors"
	return "quiet"

static func event_for(risk: int, roll: int, offered: int = 0) -> String:
	risk = clampi(risk, 0, MAX_CHAOS)
	if risk <= ATTENTION_MAX:
		return "curiosity" if offered >= ATTENTION_MIN and offered <= ATTENTION_MAX else "quiet"
	# Negative outcomes grow monotonically above the beneficial range.
	if roll < mini(40, maxi(0, risk - 70) * 2):
		return "inspection"
	if roll < mini(75, maxi(0, risk - 50) * 2):
		return "concern"
	if roll < mini(95, (risk - ATTENTION_MAX) * 4):
		return "rumors"
	return "quiet"

static func evolution(before: int, offered: int, recovery: int) -> Dictionary:
	var after := clampi(before, 0, MAX_CHAOS)
	var streak := 0
	if after < offered:
		after = mini(MAX_CHAOS, after + 1)
	elif after > offered:
		streak = recovery + 1
		if streak >= RECOVERY_DAYS:
			after = maxi(offered, after - 1)
			streak = 0
	return {"chaos": after, "recovery_days": streak}

static func roll_for(state: GameState, world: String) -> int:
	# A saved seed and world-local day prevent rerolls on retries/reloads.
	var rng := RandomNumberGenerator.new()
	rng.seed = int(state.data.event_seed) + int(state.data.worlds[world].day) * 2 + (1 if world == "fantasy" else 0)
	return rng.randi_range(0, 99)

static func prepare_day(state: GameState, world: String) -> Dictionary:
	var next := state.copy()
	var target: Dictionary = next.data.worlds[world]
	# Unusual custom pieces attract attention only on the day of delivery.
	var offered := mini(MAX_CHAOS, offer_risk(state, world) + CustomOrders.risk(state, world))
	var before: int = target.chaos
	var recovery_before: int = target.recovery_days
	var evolved := evolution(before, offered, recovery_before)
	target.chaos = evolved.chaos
	target.recovery_days = evolved.recovery_days
	var risk := maxi(offered, target.chaos)
	var roll := roll_for(state, world)
	var event_id := event_for(risk, roll, offered)
	reset_absent_streaks(next, world)
	var variants := active_variants(state, world)
	for key in variants:
		var base := base_risk(variants[key], world)
		if base == 0:
			continue
		if not target.familiarity.has(key):
			target.familiarity[key] = {"reduction": 0, "streak": 0}
		var progress: Dictionary = target.familiarity[key]
		if progress.reduction < base:
			progress.streak += 1
			if progress.streak == HABITUATION_DAYS:
				progress.reduction += 1
				progress.streak = 0
	return {"state": next, "event_id": event_id,
		"diagnostics": {"rules_version": 2, "offered": offered, "before": before, "after": target.chaos, "risk": risk, "roll": roll,
			"recovery_before": recovery_before, "recovery_after": target.recovery_days}}

static func affected_demand(state: GameState, world: String, event_id: String) -> Dictionary:
	var demand := MarketRules.demand(state, world)
	var percent: int = EVENTS[event_id].demand_percent
	# Round curiosity to the nearest buyer. Negative events still round down.
	var rounding := 50 if event_id == "curiosity" else 0
	for id in demand:
		# Attention follows currently unusual goods, not harmless companion offers.
		if event_id == "curiosity" and product_risk(state, world, state.data.prototypes[id]) == 0:
			continue
		demand[id] = (int(demand[id]) * percent + rounding) / 100
	return demand
