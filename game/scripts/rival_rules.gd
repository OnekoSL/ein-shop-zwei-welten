class_name RivalRules
extends RefCounted
## Each world keeps its own relationships. A promotion uses only settled
## sales. Neither the calendar preview nor the conversations advance RNG.

const PERIOD := 28
const FIRST_SALE := 8
const SALES_WINDOW := 7
const MIN_UNITS := 5
const BASE_DISCOUNT := 3
const MAX_DISCOUNT := 5
const FIRST_HELP := 5
const HELP_BONUS_PERCENT := 10
const QUANTITY := 5
const MAX_BONUS := 800
const MATERIAL := {"real": "oak", "fantasy": "ironwood"}
const STORES := ["Alltagsmöbel", "Feine Möbel"]
const MODEL_NAMES := {
	"real": [["Schulhof", "Gartenlaube", "Landhaus"], ["Rosengarten", "Sonntag", "Morgenrot"]],
	"fantasy": [["Bergwacht", "Feuerstein", "Erzader"], ["Mondsichel", "Abendstern", "Himmelsbogen"]]
}
const LAUNCH := {"": 8, "share": 6, "guard": 14}
const PEOPLE := {
	"real": [
		{
			"name": "Frank",
			"intro": "Wenn ein Stuhl auch noch die nächste Generation trägt, hab ich meine Arbeit gut gemacht.",
			"talk": "Gut, dass wir mal reden. An der alten Hobelbank deiner Oma habe ich meinen ersten geraden Schnitt geschafft.",
			"friendly": "Samstags bringe ich den Lehrlingen das Schreinern bei. Diesmal möchte ich ihnen deine Stühle zeigen.",
			"reserved": "Die Sache mit den Schulbänken ist noch nicht vergessen. Aber es tut gut, wieder miteinander zu reden.",
			"title": "Die Schulbänke müssen fertig werden",
			"story": "Der Laster steht mit einer Panne auf der Landstraße. Ohne Eichenholz werde ich mit den Schulbänken nicht rechtzeitig fertig.",
			"fair": "Damit ist der Montag gerettet. Beim nächsten Schulfest zeig ich dir, wo dein Holz steckt.",
			"premium": "Gut, ich zahle den Aufpreis. Bei der nächsten Kalkulation weiß ich jetzt, woran ich bin.",
			"decline": "Dann muss ich die Schulleitung anrufen. Schade, ich hatte auf dich gezählt."
		},
		{
			"name": "Isabel",
			"intro": "Bei mir dürfen die Kunden jedes Möbelstück von allen Seiten betrachten. Auch von unten.",
			"talk": "Ich erkenne die Handschrift deiner Werkstatt an den Kanten. Deine Oma hat sie genauso sorgfältig gebrochen.",
			"friendly": "Ich habe eine neue Politur ausprobiert. Komm nach dem Markt vorbei, dann zeige ich dir die Mischung.",
			"reserved": "Seit der Hochzeitstafel war es still zwischen uns. Ich bin froh, dass du den ersten Schritt machst.",
			"title": "Eine Hochzeit ohne Tafel",
			"story": "Der Lieferant hat die falsche Holzart geschickt. Für die Hochzeitstafel brauche ich dringend Eiche.",
			"fair": "Wie großzügig von dir. Ich werde dem Paar erzählen, wem es die fertige Tafel verdankt.",
			"premium": "Die Hochzeit wartet nicht. Den Aufpreis merke ich mir allerdings.",
			"decline": "Dann muss die Familie mit zwei kleineren Tischen vorliebnehmen. Ich hatte mir mehr erhofft."
		}
	],
	"fantasy": [
		{
			"name": "Brina",
			"intro": "Bei mir wird jeder Hocker einem echten Zwergentest unterzogen. Mein Bruder setzt sich mit voller Rüstung drauf.",
			"talk": "Die Händler tuscheln über unsere Werkstätten. Lass sie reden. Mir ist ein ehrlicher Plausch mit dir lieber.",
			"friendly": "Die Bergwacht hat mich zum Essen eingeladen. Wenn du mitkommst, brauchst du keine Angst vor meinem Gesang zu haben.",
			"reserved": "Die Bänke haben mich einige Nerven gekostet. Komm, wir lassen den Ärger für heute ruhen.",
			"title": "Bänke für die Bergwacht",
			"story": "Ein Steinschlag hat den Pass verschüttet. Mein Eisenholz steckt dahinter fest, und die Wache braucht neue Bänke.",
			"fair": "So halten wir hier zusammen! Die erste Bank kommt vor das Tor, damit die Nachtwache kurz verschnaufen kann.",
			"premium": "Ein stolzer Aufpreis. Na gut, die Wache braucht ihre Bänke.",
			"decline": "Dann werde ich wohl meine eigenen Regale zerlegen müssen. Auf dich kann ich heute nicht bauen."
		},
		{
			"name": "Silvan",
			"intro": "Das Licht fällt am Abend anders auf die Maserung. Deshalb schließe ich meine Werkstatt erst bei Mondaufgang.",
			"talk": "Deine Oma und ich haben oft über die schönste Maserung gestritten. Es freut mich, wieder jemanden dafür zu haben.",
			"friendly": "Auf dem Weg hierher habe ich ein Stück Mondholz entdeckt, das wie ein Sternenhimmel aussieht. Möchtest du es sehen?",
			"reserved": "Über die Sache mit der Sternwarte sollten wir in Ruhe sprechen. Danke, dass du vorbeischaust.",
			"title": "Der Lesesaal der Sternwarte",
			"story": "Das Holzfloß ist im Nebel verschwunden. Ohne Eisenholz kann ich die Lesepulte für die Sternwarte nicht vollenden.",
			"fair": "Du hast die Eröffnung gerettet. Über dem ersten Pult werde ich unsere beiden Werkstattzeichen anbringen.",
			"premium": "Ich nehme das Holz. Meine Hoffnung auf eine freundschaftliche Geste war wohl verfrüht.",
			"decline": "Dann bleibt der Lesesaal vorerst geschlossen. Ich hätte mir eine andere Antwort gewünscht."
		}
	]
}


static func initial() -> Dictionary:
	return {"relations": [0, 0], "talked": [0, 0], "choice": ""}


static func validate(world_data: Dictionary, world_id: String) -> String:
	var data: Variant = world_data.get("rivals")
	if not PEOPLE.has(world_id) or not data is Dictionary or not data.get("relations") is Array \
			or data.relations.size() != 2 or not data.get("talked") is Array or data.talked.size() != 2 \
			or not data.get("choice") is String or not data.choice.is_empty() \
			or not GameState.is_integer(world_data.get("day"), 1):
		return "Die Angaben zu den beiden Tischlereien sind unvollständig."
	for index in 2:
		var level: Variant = data.relations[index]
		if not (level is int or level is float) or level < -2 or level > 2 or level != floor(level):
			return "Das Verhältnis zur Konkurrenz ist ungültig."
		var day: Variant = data.talked[index]
		if not GameState.is_integer(day) or day >= world_data.day or (day > 0 and not WeeklyMarket.is_open(day)):
			return "Das gespeicherte Marktgespräch liegt außerhalb des Kalenders."
	return ""


static func relationship(value: int) -> String:
	return ["Verärgert", "Kühl", "Neutral", "Freundlich", "Herzlich"][clampi(value + 2, 0, 4)]


static func change_relation(book: Dictionary, index: int, delta: int) -> void:
	book.relations[index] = clampi(book.relations[index] + delta, -2, 2)


static func talk(state: GameState, world: String, index: int) -> bool:
	if not PEOPLE.has(world) or index < 0 or index >= 2 or not state.data.has("weekly"):
		return false
	var local: Dictionary = state.data.worlds[world]
	var book: Dictionary = local.rivals
	if not WeeklyMarket.is_open(local.day) or book.talked[index] == local.day:
		return false
	book.talked[index] = local.day
	change_relation(book, index, 1)
	return true


static func _bestseller(state: GameState, world: String, day: int) -> Dictionary:
	var entries: Array = state.data.ledger.entries
	var counts := {}
	for i in range(entries.size() - 1, -1, -1):
		var row: Array = entries[i]
		if row[LedgerRules.WORLD] != world or row[LedgerRules.DAY] >= day:
			continue
		if row[LedgerRules.DAY] < day - SALES_WINDOW:
			break
		if not LedgerRules.has_offers(row):
			continue # Older saves have no reliable sales counts.
		for offer in row.back():
			var recipe: String = offer[LedgerRules.VARIANT].get_slice(":", 0)
			counts[recipe] = counts.get(recipe, 0) + int(offer[LedgerRules.UNITS])
	# Stable catalog order resolves ties, regardless of which slot sold first.
	var best := {}
	for recipe in GameCatalog.RECIPES:
		var units: int = counts.get(recipe, 0)
		if units >= MIN_UNITS and units > best.get("units", 0):
			best = {"recipe_id": recipe, "units": units, "category": GameCatalog.RECIPES[recipe].category}
	return best


static func promotion(state: GameState, world: String) -> Dictionary:
	var local: Dictionary = state.data.worlds[world]
	var day: int = local.day
	if day < FIRST_SALE or (day - FIRST_SALE) % PERIOD != 0:
		return {}
	var sale := _bestseller(state, world, day)
	if sale.is_empty():
		return {}
	var index := observer(day)
	sale.index = index
	sale.name = PEOPLE[world][index].name
	sale.percent = clampi(BASE_DISCOUNT - int(local.rivals.relations[index]), 1, MAX_DISCOUNT)
	sale.start = day
	sale.end = day
	return sale


static func observer(start: int) -> int:
	@warning_ignore("integer_division")
	return ((start - FIRST_SALE) / PERIOD) % 2


static func launch_day(model: Dictionary) -> int:
	return int(model.start) + int(LAUNCH[model.choice])


static func model_name(world: String, model: Dictionary) -> String:
	var category: String = GameCatalog.RECIPES[model.recipe_id].category
	var line: String = MODEL_NAMES[world][observer(model.start)][["chairs", "tables", "chests"].find(category)]
	return line + (" Duo" if model.choice == "share" else "")


## Each workshop keeps its most recent design until the next is ready.
## A design replaces one piece within its category and price segment.
static func develop(state: GameState, world: String) -> void:
	var local: Dictionary = state.data.worlds[world]
	var plans: Dictionary = local.chance
	var sale := promotion(state, world)
	if not sale.is_empty():
		plans.study = {"start": sale.start, "recipe_id": sale.recipe_id, "choice": ""}
	if not plans.study.is_empty() and local.day + 1 >= launch_day(plans.study):
		plans.models[observer(plans.study.start)] = plans.study
		plans.study = {}


static func development(state: GameState, world: String, index: int) -> String:
	var plans: Dictionary = state.data.worlds[world].chance
	var model: Dictionary = plans.study
	if not model.is_empty() and observer(model.start) == index:
		return "In Arbeit · %s „%s“ ab Tag %d" % [GameCatalog.name_for(model.recipe_id), model_name(world, model), launch_day(model)]
	model = plans.models[index]
	if model.is_empty():
		return ""
	return "Seit Tag %d · %s" % [launch_day(model), "Gemeinsamer Entwurf" if model.choice == "share" else "Nach deinem Verkaufserfolg"]


static func preview(state: GameState, world: String, index: int) -> Dictionary:
	var plans: Dictionary = state.data.worlds[world].chance
	var model: Dictionary = plans.study
	if model.is_empty() or observer(model.start) != index:
		model = plans.models[index]
	if model.is_empty():
		return {}
	var materials: Array[String] = []
	var quality := 10 if index == 0 else 30
	for row in GameCatalog.MATERIAL_ROWS:
		if row[2] == world and row[4] in GameCatalog.RECIPES[model.recipe_id].groups and row[6] == quality:
			materials.append(row[0])
	return {"recipe_id": model.recipe_id, "material_ids": materials}


static func adjust(state: GameState, world: String, category: String, offers: Array) -> void:
	var plans: Dictionary = state.data.worlds[world].chance
	for index in 2:
		var model: Dictionary = plans.models[index]
		if not model.is_empty() and GameCatalog.RECIPES[model.recipe_id].category == category:
			offers[index].recipe_id = model.recipe_id
			offers[index].model_name = model_name(world, model)
	# MarketRules constructs a fresh pair of offers for every call. Always
	# derive the discount from today's base price, never from a saved discount.
	var sale := promotion(state, world)
	if sale.is_empty() or sale.category != category:
		return
	var item: Dictionary = offers[sale.index]
	item.price = maxi(1, roundi(item.price * (100 - sale.percent) / 100.0))


static func _visitor(event_seed: int, world: String, day: int) -> int:
	# One date per local four-week period. The first four days are reserved
	# for the opening, and no aid decision can change an active promotion.
	@warning_ignore("integer_division")
	var block := (day - 1) / PERIOD
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["rival", event_seed, world, block])
	var date := rng.randi_range(FIRST_HELP, PERIOD - 1)
	if date >= FIRST_SALE:
		date += 1
	return rng.randi_range(0, 1) if day == block * PERIOD + date else -1


static func decision(state: GameState, world: String) -> Dictionary:
	var local: Dictionary = state.data.worlds[world]
	var day: int = local.day
	if not state.data.inheritance.is_empty() and day >= InheritanceRules.DUE_DAY:
		return {}
	return _request(state.data.event_seed, world, day, local.rivals.choice)


static func _request(event_seed: int, world: String, day: int, choice: String) -> Dictionary:
	var index := _visitor(event_seed, world, day)
	if index < 0:
		return {}
	var person: Dictionary = PEOPLE[world][index]
	var material: String = MATERIAL[world]
	# Compute the published regular price even before choosing a world.
	# Personal dumping surcharges cannot be turned into a larger payout.
	@warning_ignore("integer_division")
	var week := (day - 1) / 7
	var amount: int = GameCatalog.prices(world, week)[material] * QUANTITY
	var bonus := mini(MAX_BONUS, roundi(amount * HELP_BONUS_PERCENT / 100.0))
	return {"id": "%s-%d" % [world, day], "title": person.title, "story": person.story,
		"name": person.name, "index": index, "material_id": material, "quantity": QUANTITY,
		"amount": amount, "premium": amount + bonus, "choice": choice, "reply": person.get(choice, "")}


static func answer(state: GameState, world: String, choice: String) -> bool:
	if choice not in ["fair", "premium", "decline"]:
		return false
	var request := decision(state, world)
	if request.is_empty() or not request.choice.is_empty():
		return false
	if choice != "decline":
		var materials: Dictionary = state.data.inventory.materials
		var stock: int = materials.get(request.material_id, 0)
		var currency := GameCatalog.currency(world)
		var payment: int = request.amount if choice == "fair" else request.premium
		if stock < request.quantity or state.data.money[currency] + payment > GameState.MAX_VALUE:
			return false
		if stock == request.quantity:
			materials.erase(request.material_id)
		else:
			materials[request.material_id] = stock - request.quantity
		state.data.money[currency] += payment
	var book: Dictionary = state.data.worlds[world].rivals
	book.choice = choice
	change_relation(book, request.index, {"fair": 2, "premium": -1, "decline": -2}[choice])
	return true


static func close_day(state: GameState, world: String) -> Dictionary:
	var book: Dictionary = state.data.worlds[world].rivals
	if book.choice.is_empty():
		return {}
	var request := decision(state, world)
	book.choice = ""
	return _summary(request)


static func _summary(request: Dictionary) -> Dictionary:
	var amount := 0
	if request.choice != "decline":
		amount = request.amount if request.choice == "fair" else request.premium
	return {"choice": request.choice, "name": request.name, "index": request.index, "amount": amount,
		"material_id": request.material_id, "quantity": QUANTITY if amount else 0, "story": request.reply}


static func valid_payment(event_seed: int, world: String, day: int, amount: int) -> bool:
	var request := _request(event_seed, world, day, "")
	return not request.is_empty() and amount in [request.amount, request.premium]


static func valid_report(report: Dictionary, event_seed: int) -> bool:
	var transactions: Variant = report.get("transactions", [])
	if not transactions is Array:
		return false
	var shipment := {}
	for item in transactions:
		if not item is Dictionary or not item.get("kind", "") is String:
			return false
		if item.get("kind") == "rival_supply":
			if not shipment.is_empty():
				return false
			shipment = item
	if not report.has("rival"):
		return shipment.is_empty()
	var saved: Variant = report.rival
	if not saved is Dictionary or saved.get("choice") not in ["fair", "premium", "decline"] \
			or not PEOPLE.has(report.get("world_id")) or not GameState.is_integer(report.get("day"), 1) \
			or report.get("location_id") not in ["shop", "weekly"] \
			or (report.location_id == "weekly" and not WeeklyMarket.is_open(report.day)):
		return false
	var request := _request(event_seed, report.world_id, report.day, saved.choice)
	if request.is_empty():
		return false
	var expected := _summary(request)
	for key in expected:
		var actual: Variant = saved.get(key)
		var valid_type := GameState.is_integer(actual) if expected[key] is int else actual is String
		if not valid_type or actual != expected[key]:
			return false
	if saved.size() != expected.size():
		return false
	if saved.choice == "decline":
		return shipment.is_empty()
	return shipment.get("currency") is String and shipment.currency == GameCatalog.currency(report.world_id) \
		and GameState.is_integer(shipment.get("amount"), 1) and shipment.amount == expected.amount
