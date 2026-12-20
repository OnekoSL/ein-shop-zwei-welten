class_name ChanceRules
extends RefCounted
## An event belongs to one local day. Previewing a choice does not consume
## a random draw or reserve materials. Each speaker remembers one decision.

const PERIOD := 28
const FIRST := 5
const PRICE_PERCENT := 75
const LOTS := {"real": ["pine", "steel_nails"], "fantasy": ["spruce", "magic_nails"]}
const CLOTH := {"real": "linen", "fantasy": "wool"}
const TITLES := {
	"copy": "Dein Entwurf macht Schule",
	"wedding": "Eine Hochzeit auf dem Schloss",
	"lot": "Die letzte Kiste",
	"mage": "Unter der Lupe",
	"storm": "Unwetter vor dem Stadtfest"
}
const CHOICES := {
	"copy": ["share", "guard"], "lot": ["wood", "nails", "pass"],
	"wedding": ["chair", "chest", "letter"], "mage": ["sample", "describe"],
	"storm": ["cover", "secure"]
}
## Button, immediate reply, later recollection, bond with speaker and colleague.
enum { CAPTION, REPLY, MEMORY, SPEAKER, COLLEAGUE }
const LINES := {
	"share": ["Plan teilen", "Danke! Unsere beiden Werkstattzeichen kommen unter das erste Stück.",
		"Beim gemeinsamen Entwurf passte schon die erste Schablone. Das erlebe ich selten.", 1, 0],
	"guard": ["Plan behalten", "Dann nehme ich selbst Maß und probiere es in Ruhe. Deine Zeichnung bleibt bei dir.",
		"Ich habe drei Schablonen zersägt, bis die Form endlich stimmte. Jetzt hat sie meine Handschrift.", 0, 0],
	"wood": ["Holz kaufen", "Hier ist das Holz. Ein Brett aus derselben Lieferung liegt schon auf meiner Hobelbank.",
		"Das Holz aus der letzten Kiste hatte eine schöne Maserung. Hast du schon etwas daraus gebaut?", 0, 0],
	"nails": ["Nägel kaufen", "Eine ganze Schachtel, noch versiegelt. Die Nägel gehören dir.",
		"Von der letzten Lieferung reden alle noch. Meine Schachtel war in zwei Tagen leer.", 0, 0],
	"pass": ["Vorrang lassen", "Dann nehme ich die Kiste für meine Lehrlinge. Danke, dass du an uns gedacht hast.",
		"Die Lehrlinge haben aus dem Restposten ein kleines Theater für die Kinder gebaut.", 1, 0],
	"chair": ["Stuhl schenken", "Ich schnitze die Namen in die Lehne. Unten ist Platz für unsere beiden Werkstattzeichen.",
		"Der Ringträger saß so stolz auf deinem Stuhl, dass er fast seinen Einsatz verpasst hätte.", 2, 0],
	"chest": ["Truhe schenken", "Ich hole die zweite Werkstatt dazu. Wir verzieren deine Truhe gemeinsam.",
		"Die Truhe war am Abend voller Briefe. Das Paar will jedes Jahr einen davon öffnen.", 1, 1],
	"letter": ["Gruß schreiben", "Ich nehme deine Karte mit hinauf zum Schloss. Das Paar freut sich bestimmt.",
		"Deine Karte hängt jetzt an der Schlosstür zwischen all den guten Wünschen.", 0, 0],
	"sample": ["Probe abgeben", "Die Probe geht mit deinem Werkstattzeichen ins Archiv. Ich darf bei der Untersuchung dabei sein!",
		"Unter der Lupe sah unsere Probe aus wie eine Karte mit lauter kleinen Straßen.", 2, 0],
	"describe": ["Nur beschreiben", "Ich zeichne es für ihn auf. Die Herkunft bleibt unter uns.",
		"Der Gelehrte hat meine Zeichnung eingerahmt. Die Frage nach der Herkunft hat er gestrichen.", 1, 0],
	"cover": ["Stoff spenden", "Damit bekommen wir beide Pavillons dicht. Ich bringe den Stoff gleich zum Festplatz.",
		"Unter deinem Stoff sind sogar die Papierlaternen trocken geblieben.", 1, 1],
	"secure": ["Seile festziehen", "Halt die Leine, ich setze den Pflock. Gut, dass du da bist!",
		"Der Wind hat das große Schild verdreht. Unser Pavillon stand wie eine Eins.", 1, 0]
}


static func initial() -> Dictionary:
	return {"study": {}, "models": [{}, {}], "memories": [{}, {}]}


static func _storm(seed_value: int, world: String, day: int) -> int:
	for festival in range(day + 1, day + 3):
		if FestivalRules.scheduled(festival) >= 0:
			var date: int = festival - 1 - posmod(hash(["storm", seed_value, world, festival]), 2)
			if RivalRules._visitor(seed_value, world, date) >= 0:
				date = festival - (1 if date == festival - 2 else 2)
			return date
	return 0


static func _schedule(seed_value: int, world: String, day: int) -> Dictionary:
	if day < FIRST or FestivalRules.scheduled(day) >= 0:
		return {}
	var offset := posmod(day - 1, PERIOD) + 1
	var base := day - offset
	var key := hash(["chance", seed_value, world, base])
	var index := posmod(hash([key, day]), 2)
	if day == _storm(seed_value, world, day):
		return {"id": "storm", "index": index}
	# One reserved window for a successful design. The other windows rotate
	# between three occasional encounters, with a quieter month after launch.
	var windows := [[FIRST, 7], [15, 19], [22, 25], [10, 13]]
	for i in windows.size():
		if offset < windows[i][0] or offset > windows[i][1]:
			continue
		if base > 0 and i == posmod(key, 3):
			return {}
		var dates: Array[int] = []
		for date in range(base + windows[i][0], base + windows[i][1] + 1):
			if FestivalRules.scheduled(date) < 0 and date != _storm(seed_value, world, date) \
					and RivalRules._visitor(seed_value, world, date) < 0:
				dates.append(date)
		if dates.is_empty() or day != dates[posmod(hash([key, i]), dates.size())]:
			return {}
		if i == 3:
			return {"id": "copy", "index": RivalRules.observer(base + RivalRules.FIRST_SALE)}
		return {"id": ["lot", "wedding", "mage"][posmod(i + hash([key, "order"]), 3)], "index": index}
	return {}


static func _story(local: Dictionary, world: String, id: String) -> String:
	match id:
		"copy":
			var study: Dictionary = local.chance.study
			return "Dein Modell „%s“ hat sich gut verkauft. Ich möchte eine eigene Variante bauen. Zeigst du mir deinen Plan? Ohne Antwort ist mein Entwurf ab Tag %d zu haben." % [
				GameCatalog.name_for(study.recipe_id), study.start + RivalRules.LAUNCH[""]]
		"lot":
			return "Ein Händler räumt sein Lager. Einen Posten darfst du zum Sonderpreis kaufen. Wenn du mir den Vortritt lässt, bekommen meine Lehrlinge die Kiste."
		"wedding":
			return "Der Graf wünscht sich zur Hochzeit einen Ehrenplatz für den kleinen Ringträger oder eine Truhe für die Briefe der Gäste. Schenken wir ihm ein Stück aus deinem Lager? Ein Honorar gibt es dafür nicht."
		"mage":
			if world == "real":
				return "Ein Gelehrter nennt sich Magier und fragt nach den seltsamen Werkstoffen in unserer Stadt. Darf er eine Probe aus deinem Lager unter die Lupe nehmen?"
			return "Ein Magier der Akademie sammelt Stoffe, Hölzer und Metalle, die es hier sonst nirgends gibt. Darf er eine Probe aus deinem Lager untersuchen?"
		"storm":
			var festival := FestivalRules.scheduled(local.day + 1)
			if festival < 0:
				festival = FestivalRules.scheduled(local.day + 2)
			return "Der Wind reißt an den Planen! Hast du Stoff für beide Werkstätten übrig? Sonst könnten wir zusammen meinen Pavillon sichern. Das Fest „%s“ findet wie geplant statt." % FestivalRules.NAMES[world][festival]
	return ""


static func _material(world: String, choice: String) -> String:
	match choice:
		"wood": return LOTS[world][0]
		"nails": return LOTS[world][1]
		"cover": return CLOTH[world]
	return ""


static func _price(world: String, choice: String) -> int:
	if choice not in ["wood", "nails"]:
		return 0
	return roundi(GameCatalog.material(_material(world, choice)).base_price * PRICE_PERCENT / 100.0)


static func _stock_item(state: GameState, world: String, choice: String) -> String:
	# No collector pieces, imports or exhibits are taken for a gift.
	var recipe := "kitchen_chair" if choice == "chair" else "wooden_chest"
	for id in state.data.inventory.prototype_ids:
		var item: Dictionary = state.data.prototypes[id]
		if item.recipe_id != recipe or TradeRules.is_unique(item):
			continue
		var domestic := true
		for material in item.material_ids:
			if GameCatalog.material(material).world != world:
				domestic = false
		if domestic:
			return id
	return ""


static func _option(state: GameState, world: String, index: int, choice: String) -> Dictionary:
	var local: Dictionary = state.data.worlds[world]
	var stock: Dictionary = state.data.inventory.materials
	var option := {"choice": choice, "label": LINES[choice][CAPTION], "detail": "", "enabled": true,
		"cost": _price(world, choice), "material": _material(world, choice), "piece": ""}
	match choice:
		"share", "guard":
			option.detail = "Variante ab Tag %d" % (local.chance.study.start + RivalRules.LAUNCH[choice])
		"wood", "nails":
			option.detail = "1 × %s · %s" % [GameCatalog.name_for(option.material), UiHelpers.money(option.cost, world == "fantasy")]
			if stock.get(option.material, 0) >= GameState.MAX_VALUE:
				option.enabled = false
				option.detail += " · Lager voll"
			elif state.data.money[GameCatalog.currency(world)] < option.cost:
				option.enabled = false
				option.detail += " · Geld fehlt"
		"chair", "chest":
			option.piece = _stock_item(state, world, choice)
			if option.piece.is_empty():
				option.enabled = false
				option.detail = "Kein heimisches Standardstück im Lager"
			else:
				var item: Dictionary = state.data.prototypes[option.piece]
				var names: Array[String] = []
				for id in item.material_ids:
					names.append(GameCatalog.name_for(id))
				option.detail = "Abgabe · %s · %s" % [option.piece, " + ".join(names)]
		"sample", "cover":
			if choice == "sample":
				for row in GameCatalog.MATERIAL_ROWS:
					if row[2] != world and stock.get(row[0], 0) > 0:
						option.material = row[0]
						break
			option.enabled = stock.get(option.material, 0) > 0
			if option.material.is_empty():
				option.detail = "Kein fremder Standardrohstoff im Lager"
			else:
				option.detail = "Abgabe · 1 × " + GameCatalog.name_for(option.material)
				if not option.enabled:
					option.detail += " fehlt"
		"describe", "letter", "secure", "pass":
			option.detail = "Keine Abgabe"
	for person in 2:
		var gain: int = LINES[choice][SPEAKER if person == index else COLLEAGUE]
		if gain > 0:
			var bond := RivalRules.relationship(local.rivals.relations[person] + gain)
			option.detail += " · %s → %s" % [RivalRules.PEOPLE[world][person].name, bond]
	return option


static func _summary(world: String, day: int, event: Dictionary, choice: String) -> Dictionary:
	var cost := _price(world, choice)
	return {"id": event.id, "day": day, "name": RivalRules.PEOPLE[world][event.index].name,
		"index": event.index, "title": TITLES[event.id], "choice": choice, "cost": cost,
		"label": "Restposten · 1 × " + GameCatalog.name_for(_material(world, choice)) if cost else "",
		"story": LINES[choice][REPLY] if not choice.is_empty() else ""}


static func encounter(state: GameState, world: String) -> Dictionary:
	if not world in GameState.WORLDS or not state.ending().is_empty():
		return {}
	var local: Dictionary = state.data.worlds[world]
	if not state.data.inheritance.is_empty() and local.day >= InheritanceRules.DUE_DAY:
		return {}
	var event := _schedule(state.data.event_seed, world, local.day)
	if event.is_empty() or (event.id == "copy" and local.chance.study.is_empty()):
		return {}
	var memory: Dictionary = local.chance.memories[event.index]
	var chosen: String = memory.choice if memory.get("day") == local.day else ""
	var scene := _summary(world, local.day, event, chosen)
	scene.reply = scene.story
	scene.story = _story(local, world, event.id)
	scene.options = []
	if chosen.is_empty():
		for choice in CHOICES[event.id]:
			scene.options.append(_option(state, world, event.index, choice))
	return scene


static func answer(state: GameState, world: String, choice: String) -> bool:
	var scene := encounter(state, world)
	var selected := {}
	for item in scene.get("options", []):
		if item.choice == choice and item.enabled:
			selected = item
			break
	if selected.is_empty():
		return false
	var local: Dictionary = state.data.worlds[world]
	var stock: Dictionary = state.data.inventory.materials
	if selected.cost:
		state.data.money[GameCatalog.currency(world)] -= selected.cost
		stock[selected.material] = stock.get(selected.material, 0) + 1
	elif not selected.material.is_empty():
		stock[selected.material] -= 1
		if stock[selected.material] == 0:
			stock.erase(selected.material)
	elif not selected.piece.is_empty():
		state.data.inventory.prototype_ids.erase(selected.piece)
		state.data.prototypes.erase(selected.piece)
	if scene.id == "copy":
		local.chance.study.choice = choice
	RivalRules.change_relation(local.rivals, scene.index, LINES[choice][SPEAKER])
	RivalRules.change_relation(local.rivals, 1 - scene.index, LINES[choice][COLLEAGUE])
	local.chance.memories[scene.index] = {"day": local.day, "id": scene.id, "choice": choice}
	return true


static func recollection(state: GameState, world: String, index: int) -> String:
	var local: Dictionary = state.data.worlds[world]
	var memory: Dictionary = local.chance.memories[index]
	if memory.is_empty() or memory.day >= local.day or local.day > memory.day + PERIOD:
		return ""
	return LINES[memory.choice][MEMORY]


static func close_day(state: GameState, world: String) -> Dictionary:
	var local: Dictionary = state.data.worlds[world]
	RivalRules.develop(state, world)
	for index in 2:
		var memory: Dictionary = local.chance.memories[index]
		if memory.get("day") == local.day:
			return _summary(world, local.day, {"id": memory.id, "index": index}, memory.choice)
	return {}


static func _valid_model(model: Variant, day: int, index: int = -1) -> bool:
	if not model is Dictionary:
		return false
	if model.is_empty():
		return true
	if model.size() != 3 or not GameState.is_integer(model.get("start"), RivalRules.FIRST_SALE) \
			or model.start >= day or (int(model.start) - RivalRules.FIRST_SALE) % RivalRules.PERIOD != 0 \
			or model.get("recipe_id") not in GameCatalog.RECIPES or model.get("choice") not in RivalRules.LAUNCH:
		return false
	if index == -1:
		return RivalRules.launch_day(model) > day
	return RivalRules.observer(model.start) == index and RivalRules.launch_day(model) <= day


static func validate(local: Dictionary, world: String, event_seed: int) -> String:
	var plans: Variant = local.get("chance")
	if world not in GameState.WORLDS or not GameState.is_integer(local.get("day"), 1) \
			or not plans is Dictionary or plans.size() != 3 or not plans.get("memories") is Array \
			or plans.memories.size() != 2 or not plans.get("models") is Array or plans.models.size() != 2 \
			or not _valid_model(plans.get("study"), local.day):
		return "Die Angaben zu den Entwürfen der Konkurrenz sind unvollständig."
	for index in 2:
		if not _valid_model(plans.models[index], local.day, index):
			return "Dieses Konkurrenzmodell passt nicht zum Kalender."
		var note: Variant = plans.memories[index]
		if not note is Dictionary:
			return "Die Erinnerung einer Tischlerei fehlt."
		if note.is_empty():
			continue
		if note.size() != 3 or not GameState.is_integer(note.get("day"), FIRST) or note.day >= local.day \
				or not note.get("id") in CHOICES or not note.get("choice") in CHOICES[note.id]:
			return "Die gespeicherte Entscheidung ist ungültig."
		var event := _schedule(event_seed, world, note.day)
		if event.get("index") != index or event.get("id") != note.id:
			return "Die Erinnerung passt nicht zu diesem Besuch."
		if note.id == "copy":
			var start := int(note.day) - posmod(int(note.day) - 1, PERIOD) + RivalRules.FIRST_SALE - 1
			for model in [plans.study, plans.models[index]]:
				if model.get("start") == start and model.choice != note.choice:
					return "Die Entscheidung zum Nachbau passt nicht zum Modell."
	return ""


static func valid_purchase(event_seed: int, world: String, day: int, cost: int) -> bool:
	return world in LOTS and _schedule(event_seed, world, day).get("id") == "lot" \
		and cost in [_price(world, "wood"), _price(world, "nails")]


static func valid_report(report: Dictionary, event_seed: int) -> bool:
	var payment := {}
	if not report.get("transactions", []) is Array:
		return false
	for transaction in report.get("transactions", []):
		if not transaction is Dictionary:
			return false
		if transaction.get("kind") == "chance_purchase":
			if not payment.is_empty():
				return false
			payment = transaction
	if not report.has("chance"):
		return payment.is_empty()
	var saved: Variant = report.chance
	if not saved is Dictionary or report.get("world_id") not in GameState.WORLDS \
			or not GameState.is_integer(report.get("day"), FIRST) or report.get("location_id") not in ["shop", "weekly"] \
			or (report.location_id == "weekly" and not WeeklyMarket.is_open(report.day)):
		return false
	var event := _schedule(event_seed, report.world_id, report.day)
	if event.is_empty() or saved.get("choice") not in CHOICES[event.id]:
		return false
	var expected := _summary(report.world_id, report.day, event, saved.choice)
	if saved.size() != expected.size():
		return false
	for key in expected:
		var value: Variant = saved.get(key)
		var valid_type := GameState.is_integer(value) if expected[key] is int else value is String
		if not valid_type or expected[key] != value:
			return false
	if not expected.cost:
		return payment.is_empty()
	return payment.get("currency") == GameCatalog.currency(report.world_id) and payment.get("label") == expected.label \
		and GameState.is_integer(payment.get("amount"), 1) and payment.amount == expected.cost


static func matches_saved(report: Dictionary, local: Dictionary) -> bool:
	for index in 2:
		var memory: Dictionary = local.chance.memories[index]
		if memory.has("day") and memory.day == report.get("day"):
			var saved: Variant = report.get("chance")
			return saved is Dictionary and saved.get("id") == memory.id and saved.get("index") == index \
				and saved.get("choice") == memory.choice and saved.get("day") == memory.day
	return not report.has("chance")
