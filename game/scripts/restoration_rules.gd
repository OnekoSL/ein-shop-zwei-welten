class_name RestorationRules
extends RefCounted
## Repairs never become repeatable shop prototypes. The travelling dealer's
## inventory and hidden defects depend on the original seed and local date.

const GOODS := {
	"rocker": ["Schaukelstuhl", "rocking_chair", "Eine Kufe ist gebrochen.", "Unter dem Lack liegt seltenes Edelholz. Die Maserung ist fast schwarz."],
	"chest": ["Alte Holztruhe", "wooden_chest", "Ein loser Boden klappert.", "Ein doppelter Boden! Unter der Platte verbirgt sich ein Geheimfach mit einem Messingstern."],
	"mirror": ["Wandspiegel", "mirror", "Der Rahmen hat einen Sprung.", "Im Glas ist es schon Abend. Der Spiegel fängt ein Stück vom Himmel der anderen Welt ein."],
	"desk": ["Schreibtisch", "desk", "Das rechte Bein wackelt.", "Zwischen den Schubladen klemmt ein gefalteter Bauplan für einen Schaukelstuhl."],
	"cabinet": ["Kleiderschrank", "cabinet", "Die Tür schleift am Boden.", "Hinter der Rückwand blühen geschnitzte Kirschzweige. Ein altes Meisterzeichen ist noch lesbar."]
}
const TIMBER := {"real": ["pine", "moonwood"], "fantasy": ["spruce", "oak"]}
const WORM := "Unter dem Furnier ist alles zerfressen. Der Holzwurm war schneller. Kein Holz zu retten."
const PLAIN := "Die alte Verbindung ist gebrochen. Im Holz steckt eine gewöhnliche Werkstattmarke."
const NOT_SEEN := -2
const EXAMINED := -1


static func initial() -> Dictionary:
	return {"jobs": {}, "finds": {}, "decor": {"real": ["", ""], "fantasy": ["", ""]}}


static func _roll(seed_value: int, world: String, day: int, purpose: String) -> int:
	# Drawing from the hash directly couples the last decimal digits of the four rolls.
	var rng := RandomNumberGenerator.new()
	rng.seed = ("%s/%d/%s/%d" % [purpose, seed_value, world, day]).hash()
	return rng.randi()


static func _stock(seed_value: int, world: String, day: int) -> Dictionary:
	if not WeeklyMarket.is_open(day) or day not in [7, 35] and _roll(seed_value, world, day, "visit") % 5 >= 2:
		return {}
	var kind: String = GOODS.keys()[_roll(seed_value, world, day, "piece") % GOODS.size()]
	var price := (16 + _roll(seed_value, world, day, "price") % 26) * 100
	return {"id": "find_%s_%d" % [world, day], "kind": kind, "price": price, "origin": world, "bought": day}


static func offer(state: GameState, world: String) -> Dictionary:
	var lot := _stock(state.data.event_seed, world, state.data.worlds[world].day)
	if lot.is_empty() or lot.id in state.data.restoration.finds:
		return {}
	return lot


static func purchase(lot: Dictionary) -> Dictionary:
	return {"origin": lot.origin, "bought": lot.bought, "kind": lot.kind, "route": NOT_SEEN,
		"world": "", "day": 0, "sold": "", "sale_day": 0}


static func _condition(seed_value: int, lot: Dictionary) -> String:
	var draw := _roll(seed_value, lot.origin, lot.bought, "inside") % 10
	if draw < 2 and int(lot.bought) not in [7, 35]:
		return "worm"
	return "rare" if draw >= 7 else "plain"


static func condition(state: GameState, lot: Dictionary) -> String:
	return _condition(state.data.event_seed, lot)


static func completed(state: GameState) -> int:
	var count := 0
	for section in [state.data.restoration.jobs, state.data.restoration.finds]:
		for item in section.values():
			if item.route >= 0:
				count += 1
	return count


static func busy(state: GameState, world: String) -> bool:
	var today: int = state.data.worlds[world].day
	var book: Dictionary = state.data.restoration
	for id in book.jobs:
		if RestorationStories.JOBS[id].world == world and book.jobs[id].route >= 0 and book.jobs[id].day == today:
			return true
	for item in book.finds.values():
		if item.world == world and item.route >= 0 and item.day == today:
			return true
	return false


static func piece(state: GameState, world: String, id: String) -> Dictionary:
	var book: Dictionary = state.data.restoration
	if id in book.finds:
		var lot: Dictionary = book.finds[id]
		if lot.sold != "":
			return {}
		var info: Array = GOODS[lot.kind]
		var inside := condition(state, lot)
		var clue: String = WORM if inside == "worm" else (info[3] if inside == "rare" else PLAIN)
		var tags := _stock(state.data.event_seed, lot.origin, lot.bought)
		return {"name": "Trödel", "title": info[0], "recipe": info[1], "materials": TIMBER[lot.origin],
			"request": "%s Gekauft an Tag %d für %s." % [info[2], lot.bought, UiHelpers.money(tags.price, lot.origin == "fantasy")],
			"clue": clue, "broken": inside == "worm", "route": lot.route, "day": lot.day}
	if not RestorationStories.available(state, id) or RestorationStories.JOBS[id].world != world:
		return {}
	var info: Dictionary = RestorationStories.JOBS[id].duplicate()
	info.route = book.jobs.get(id, {}).get("route", NOT_SEEN)
	info.day = book.jobs.get(id, {}).get("day", 0)
	return info


static func inspect(state: GameState, world: String, id: String) -> bool:
	if not state.data.skills.repair or piece(state, world, id).get("route") != NOT_SEEN:
		return false
	var book: Dictionary = state.data.restoration
	if id in book.finds:
		book.finds[id].route = EXAMINED
	else:
		book.jobs[id] = {"day": state.data.worlds[world].day, "route": EXAMINED}
	return true


static func restore(state: GameState, world: String, id: String, route: int) -> String:
	if not state.data.skills.repair or route not in [0, 1]:
		return "Lerne zuerst Reparatur in der Fantasybibliothek."
	var info := piece(state, world, id)
	if info.get("route") != EXAMINED or info.get("broken", false):
		return "Untersuche zuerst ein reparierbares Stück."
	if busy(state, world):
		return "Die Werkbank wird beim nächsten Ladenbesuch wieder frei."
	var material: String = info.materials[route]
	var stock: Dictionary = state.data.inventory.materials
	if stock.get(material, 0) < 1:
		return "Im Lager fehlt " + GameCatalog.name_for(material) + "."
	stock[material] -= 1
	if stock[material] == 0:
		stock.erase(material)
	var book: Dictionary = state.data.restoration
	var item: Dictionary
	if id in book.finds:
		item = book.finds[id]
		item.world = world
		if item.kind == "desk" and condition(state, item) == "rare" and "rocking_chair" not in state.data.recipes:
			state.data.recipes.append("rocking_chair")
	else:
		item = book.jobs[id]
	item.day = state.data.worlds[world].day
	item.route = route
	return ""


static func placed(state: GameState, id: String) -> String:
	for world in GameState.WORLDS:
		if id in state.data.restoration.decor[world]:
			return world
	return ""


static func for_sale(state: GameState) -> Array:
	var result := []
	for id in state.data.restoration.finds:
		var lot: Dictionary = state.data.restoration.finds[id]
		if lot.route < 0 or lot.sold != "" or placed(state, id) != "":
			continue
		var displayed := false
		for slot in state.data.get("weekly", {}).get("slots", []):
			if slot != null and slot.prototype_id == id:
				displayed = true
		if not displayed:
			result.append(id)
	return result


static func decorate(state: GameState, world: String, id: String, index: int) -> bool:
	if index not in [0, 1] or (id != "" and id not in for_sale(state)):
		return false
	state.data.restoration.decor[world][index] = id
	return true


static func market_piece(lot: Dictionary) -> Dictionary:
	return {"recipe_id": "restored_" + lot.kind, "material_ids": [TIMBER[lot.origin][lot.route]], "analyzed": false}


static func is_variant(key: String) -> bool:
	return key.begins_with("restored_")


static func is_find(recipe: Variant) -> bool:
	return recipe is String and recipe.begins_with("restored_") and recipe.trim_prefix("restored_") in GOODS


static func price_limit(state: GameState, world: String, id: String) -> int:
	var lot: Dictionary = state.data.restoration.finds[id]
	if lot.route < 0 or lot.sold != "":
		return 0
	var price := 6500 if condition(state, lot) == "plain" else 14600
	if lot.route == 1:
		price += 3100
	if WeeklyMarket.collector(state, world):
		price = price * 6 / 5
	return mini(price, WeeklyMarket.REAL_LIMIT if world == "real" else WeeklyMarket.FANTASY_LIMIT)


static func validate(data: Dictionary) -> String:
	var book: Variant = data.get("restoration")
	if not GameState.is_integer(data.skills.get("repair")) or data.skills.repair > 1 \
			or not book is Dictionary or not book.get("jobs") is Dictionary or not book.get("finds") is Dictionary \
			or not book.get("decor") is Dictionary or book.decor.size() != 2:
		return "Die Angaben zur Werkbank fehlen."
	var used := {}
	for id in book.jobs:
		var job: Variant = book.jobs[id]
		if id not in RestorationStories.JOBS or not job is Dictionary or data.skills.repair != 1 \
				or not GameState.is_integer(job.get("route"), EXAMINED) or job.route > 1:
			return "Ein persönlicher Reparaturauftrag ist ungültig."
		var world: String = RestorationStories.JOBS[id].world
		if not GameState.is_integer(job.get("day"), 1) or job.day >= data.worlds[world].day:
			return "Das Datum einer Restaurierung ist ungültig."
		if job.route >= 0 and not _reserve(used, world, job.day):
			return "Die Werkbank ist doppelt belegt."
	for id in book.finds:
		var lot: Variant = book.finds[id]
		if not lot is Dictionary or lot.get("origin") not in GameState.WORLDS or not GameState.is_integer(lot.get("bought"), 1) \
				or lot.bought >= data.worlds[lot.origin].day or not GameState.is_integer(lot.get("route"), NOT_SEEN) or lot.route > 1 \
				or not GameState.is_integer(lot.get("day")) or not GameState.is_integer(lot.get("sale_day")) \
				or not lot.get("sold") is String or not lot.get("world") is String or id in data.prototypes:
			return "Ein Trödelfund ist ungültig."
		var original := _stock(data.event_seed, lot.origin, lot.bought)
		if original.is_empty() or original.id != id or lot.get("kind") != original.kind:
			return "Dieser Trödelfund war nicht im Angebot."
		if lot.route != NOT_SEEN and data.skills.repair != 1:
			return "Die Untersuchung erfordert Reparaturmagie."
		if lot.route < 0:
			if lot.day != 0 or lot.world != "" or lot.sold != "" or lot.sale_day != 0:
				return "Ein beschädigtes Möbel kann nicht verkauft werden."
			continue
		if lot.world not in GameState.WORLDS or lot.day < 1 or lot.day >= data.worlds[lot.world].day \
				or (lot.origin == lot.world and lot.day <= lot.bought) or _condition(data.event_seed, lot) == "worm" \
				or not _reserve(used, lot.world, lot.day):
			return "Die Restaurierung passt nicht zum Fundstück."
		if lot.sold == "" and lot.sale_day == 0:
			continue
		if lot.sold not in GameState.WORLDS or not WeeklyMarket.is_open(lot.sale_day) or lot.sale_day >= data.worlds[lot.sold].day \
				or (lot.sold == lot.world and lot.sale_day <= lot.day) or (lot.sold == lot.origin and lot.sale_day <= lot.bought):
			return "Der Verkauf des Fundstücks ist ungültig."
	var seen := []
	for world in GameState.WORLDS:
		var places: Variant = book.decor.get(world)
		if not places is Array or places.size() != 2:
			return "Die Dekorationsplätze sind ungültig."
		for id in places:
			if id == "":
				continue
			if id in seen or id not in book.finds or book.finds[id].route < 0 or book.finds[id].sold != "":
				return "Das Fundstück ist nicht als Dekoration verfügbar."
			seen.append(id)
	return ""


static func _reserve(used: Dictionary, world: String, day: int) -> bool:
	var key := "%s/%d" % [world, day]
	if used.has(key):
		return false
	used[key] = true
	return true

## Check the interleaved timeline, not just local dates. A buyer may use a
## different world's shop to restore a lot, then sell it on either market.
static func valid_history(data: Dictionary) -> bool:
	var visits := {}
	var rows: Array = data.ledger.entries
	var offers := {}
	var sold := {}
	for i in rows.size():
		var row: Array = rows[i]
		var key := "%s/%d" % [row[LedgerRules.WORLD], row[LedgerRules.DAY]]
		visits[key] = i
		if row[LedgerRules.PLACE] != "weekly" or not LedgerRules.has_offers(row):
			continue
		for entry in row.back():
			var variant: String = entry[LedgerRules.VARIANT]
			if not variant.begins_with("restored_"):
				continue
			if not offers.has(i):
				offers[i] = {}
			offers[i][variant] = offers[i].get(variant, 0) + 1
			if entry[LedgerRules.UNITS] > 0:
				var sale := key + "/" + variant
				sold[sale] = sold.get(sale, 0) + 1
	var stock := {}
	for lot in data.restoration.finds.values():
		var bought: int = visits.get("%s/%d" % [lot.origin, lot.bought], -1)
		if bought < 0 or rows[bought][LedgerRules.PLACE] != "weekly" \
				or rows[bought][LedgerRules.PURCHASES] < _stock(data.event_seed, lot.origin, lot.bought).price:
			return false
		if lot.route < 0:
			continue
		var done: int = visits.get("%s/%d" % [lot.world, lot.day], -1)
		if done <= bought or rows[done][LedgerRules.PLACE] != "shop":
			return false
		var variant := ChaosRules.variant_key(market_piece(lot))
		var last := rows.size()
		if lot.sold != "":
			var date := "%s/%d" % [lot.sold, lot.sale_day]
			var key := date + "/" + variant
			last = visits.get(date, -1)
			if last <= done or sold.get(key, 0) <= 0:
				return false
			sold[key] -= 1
			if sold[key] == 0:
				sold.erase(key)
		if not stock.has(variant):
			stock[variant] = []
		stock[variant].append(Vector2i(done, last))
	if not sold.is_empty():
		return false
	for day in offers:
		for variant in offers[day]:
			var available := 0
			for span in stock.get(variant, []):
				if day > span.x and day <= span.y:
					available += 1
			if offers[day][variant] > available:
				return false
	return true
