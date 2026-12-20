class_name RegularCustomers
extends RefCounted
## A personal request belongs to one local calendar. No random draw, payment,
## reservation or reputation change takes place just because a guest appears.

const TERM := 7
const BASE_PRICES := {"real": [4000, 6000, 8000], "fantasy": [3000, 4800, 7200]}
const WOOD_BONUS := {"real": 800, "fantasy": 600}
const CHAIR := "kitchen_chair"
const PROFILES := {
	"real": [
		{
			"id": "oskar", "name": "Oskar", "role": "Uhrmacher",
			"decline": "Dann räume ich erst mal die Werkbank auf. Bis zum nächsten Mal!",
			"reunion": "Hörst du das Ticken? Lotta hat mir ihre erste eigene Uhr mitgegeben.",
			"friend": "Sie möchte dir zeigen, wie man sie aufzieht.",
			"steps": [
				{"title": "Die kleine Uhrmacherin", "recipe": CHAIR, "wood": "pine",
					"story": "Meine Enkelin Lotta steht jeden Samstag neben meiner Werkbank. Es wird Zeit für einen eigenen Platz.",
					"thanks": "Jetzt kann Lotta mir auf die Finger schauen, ohne auf den Zehenspitzen zu stehen."},
				{"title": "Das verschwundene Zahnrad", "recipe": "wooden_chest", "wood": "oak",
					"story": "Wir haben ein Zahnrad im Zuckertopf gefunden. Lottas Werkzeug braucht dringend einen festen Platz.",
					"thanks": "Sie hat sogar schon Etiketten für die kleinen Schachteln geschrieben."},
				{"title": "Pünktlich zum Geburtstag", "recipe": "side_table", "wood": "beech",
					"story": "Lotta baut heimlich eine Uhr für ihre Mutter. Für die letzten Handgriffe richten wir ihr eine eigene Ecke ein.",
					"thanks": "Punkt zwölf soll ein kleiner Vogel herauskommen. Du hast uns gerade noch rechtzeitig geholfen."}
			]
		},
		{
			"id": "mina", "name": "Mina", "role": "Gärtnerin",
			"decline": "Macht nichts. Die Erde muss ohnehin noch ein wenig wärmer werden.",
			"reunion": "Die erste Sonnenblume ist größer als ich! Der ganze Hof hat sie zusammen großgezogen.",
			"friend": "Deinen Platz am Gartentor halten wir dir frei.",
			"steps": [
				{"title": "Ein Hof wird grün", "recipe": CHAIR, "wood": "beech",
					"story": "Hinter dem Haus steht ein leeres Gewächshaus. Ich würde dort gern im Sitzen die ersten Samen sortieren.",
					"thanks": "Der Platz direkt am Fenster gehört jetzt mir und zwölf kleinen Tomatenpflanzen."},
				{"title": "Die erste Tauschbörse", "recipe": "side_table", "wood": "pine",
					"story": "Alle Nachbarn bringen Ableger vorbei. Am Eingang möchte ich eine kleine Pflanzentauschbörse einrichten.",
					"thanks": "Kaum steht das Schild, ist die erste Minze schon gegen eine Erdbeere getauscht."},
				{"title": "Samen für den Frühling", "recipe": "wooden_chest", "wood": "oak",
					"story": "Aus den Tontöpfen ist ein ganzer Garten geworden. Für unsere Saatguttüten richte ich eine trockene Ecke ein.",
					"thanks": "Jede Tüte trägt jetzt den Namen der Person, die sie im Frühjahr wieder aussäen wird."}
			]
		},
		{
			"id": "tarek", "name": "Tarek", "role": "Cafébesitzer",
			"decline": "Kein Problem. Ich schiebe die Tische erst mal ein bisschen zusammen.",
			"reunion": "Gestern hat das ganze Café bis zur letzten Strophe mitgesungen. Sogar der Mann, der sonst immer Zeitung liest.",
			"friend": "Den Fensterplatz halte ich dir für Freitag frei.",
			"steps": [
				{"title": "Ein Platz am Fenster", "recipe": CHAIR, "wood": "oak",
					"story": "Eine Straßenmusikerin spielt jeden Mittag vor dem Café. Morgen möchte ich sie zum Kaffee hereinbitten.",
					"thanks": "Sie hat zugesagt! Und die Gitarre bringt sie gleich mit."},
				{"title": "Freitagsmusik", "recipe": "padded_chair", "wood": "beech",
					"story": "Aus einem Lied ist ein ganzer Abend geworden. Für die langen Auftritte will ich ihr einen bequemeren Platz bieten.",
					"thanks": "Sie probiert den Platz schon aus. Die Gäste klopfen den Takt auf die Tische."},
				{"title": "Das gemeinsame Liederbuch", "recipe": "side_table", "wood": "oak",
					"story": "Die Gäste schreiben ihre Lieblingslieder auf. Neben der Bühne fehlt noch ein Platz für unsere kleine Sammlung.",
					"thanks": "Auf der ersten Seite haben alle unterschrieben, die den Abend möglich gemacht haben. Du gehörst dazu."}
			]
		}
	],
	"fantasy": [
		{
			"id": "nela", "name": "Nela", "role": "Kartografin",
			"decline": "Eine Karte lässt sich auch auf dem Boden zeichnen. Bis zur nächsten Reise!",
			"reunion": "Der verschwundene Pfad steht wieder auf jeder Karte. Gestern ist die erste Post aus dem Nebeltal angekommen.",
			"friend": "Auf meiner eigenen Karte habe ich deinen Laden mit einem goldenen Stern markiert.",
			"steps": [
				{"title": "Die Lücke auf der Karte", "recipe": CHAIR, "wood": "spruce",
					"story": "Auf meiner Karte fehlt ein ganzes Tal. Ich brauche einen ruhigen Platz, um die alten Wegzeichen zu entziffern.",
					"thanks": "Beim letzten Zeichen musste ich schmunzeln. Es steht auf dem Kopf!"},
				{"title": "Zwei halbe Wege", "recipe": "side_table", "wood": "ironwood",
					"story": "Eine Fährfrau brachte mir die zweite Kartenhälfte. Für den Vergleich richte ich einen Platz am großen Fenster ein.",
					"thanks": "Im Gegenlicht passen die Linien zusammen. Der Weg beginnt unter der Brücke."},
				{"title": "Post ins Nebeltal", "recipe": "wooden_chest", "wood": "moonwood",
					"story": "Ich kenne den Weg! In der Poststation soll ein Platz für alle Briefe entstehen, die jahrelang liegen blieben.",
					"thanks": "Die erste Botin ist aufgebrochen. In ihrer Tasche stecken Briefe aus drei Generationen."}
			]
		},
		{
			"id": "kuno", "name": "Kuno", "role": "Zwergenkoch",
			"decline": "Dann schnipple ich eben im Stehen. Der Eintopf wartet auf niemanden!",
			"reunion": "Jeden Abend steht jemand anderes am Kessel. Meine geheime Zutat kennt inzwischen die ganze Gasse.",
			"friend": "Nur du weißt, dass ich das genau so geplant hatte.",
			"steps": [
				{"title": "Der größte Suppentopf", "recipe": CHAIR, "wood": "ironwood",
					"story": "Ich koche für die ganze Gasse. Vor mir liegt ein Berg Zwiebeln. Beim Schälen würde ich gern sitzen.",
					"thanks": "Schon nach der dritten Zwiebel kam jemand zum Helfen. Vielleicht lag es an den Tränen."},
				{"title": "Ein Gewürz zu viel", "recipe": "wooden_chest", "wood": "spruce",
					"story": "Jetzt kochen wir zu fünft. Seit der Zucker im Pfeffertöpfchen war, planen wir eine eigene Gewürzecke.",
					"thanks": "Endlich hat jedes Töpfchen seinen Platz. Das süße Pfefferbrot behalten wir trotzdem auf der Karte."},
				{"title": "Suppe für alle", "recipe": "side_table", "wood": "ironwood",
					"story": "Heute öffnen wir die Küche zum Hof. Für die Ausgabe am Kessel fehlt uns noch ein stabiles Möbelstück.",
					"thanks": "Die erste Schale ist für dich. Vorsicht, der Löffel ist noch heiß!"}
			]
		},
		{
			"id": "yuna", "name": "Yuna", "role": "Magierin",
			"decline": "Verstehe. Ich lasse das Licht noch eine Weile über meinem Schreibtisch schweben.",
			"reunion": "Heute Nacht leuchteten alle Laternen am Fluss. Zum ersten Mal fand jedes Irrlicht allein nach Hause.",
			"friend": "Das kleinste hat sich ausgerechnet deine Tür als Lieblingsplatz ausgesucht.",
			"steps": [
				{"title": "Ein verirrtes Licht", "recipe": CHAIR, "wood": "spruce",
					"story": "Ein Irrlicht folgt mir bis nach Hause. Ich möchte mich heute Nacht ans Fenster setzen und beobachten, wohin es schaut.",
					"thanks": "Kaum saß ich still, zeichnete es kleine Kreise in Richtung Fluss."},
				{"title": "Wache am Fluss", "recipe": "padded_chair", "wood": "moonwood",
					"story": "Am Ufer warten noch mehr Lichter. Meine Nachtwache wird lang, also richte ich mir dort einen bequemen Platz ein.",
					"thanks": "Kurz vor Sonnenaufgang konnte ich ihr Flüstern verstehen. Sie suchen die alten Laternen."},
				{"title": "Laternen für die Heimkehr", "recipe": "side_table", "wood": "moonwood",
					"story": "Ich repariere die Laternen Stück für Stück. Neben dem Fluss brauche ich dafür einen richtigen Arbeitsplatz.",
					"thanks": "Sieh nur, das erste Licht wohnt schon wieder in seiner Laterne!"}
			]
		}
	]
}


static func initial() -> Dictionary:
	return {"trust": [0, 0, 0], "chapters": [0, 0, 0], "order": {}, "last": {}}


static func profile(world_id: String, index: int) -> Dictionary:
	if not PROFILES.has(world_id) or index < 0 or index >= PROFILES[world_id].size():
		return {}
	var person: Dictionary = PROFILES[world_id][index]
	return {"id": person.id, "index": index, "name": person.name, "role": person.role}


static func bond_label(trust: int) -> String:
	return ["Neu in deinem Laden", "Bekannt", "Vertraut", "Gut vertraut", "Befreundet",
		"Eng befreundet", "Eng befreundet"][clampi(trust, 0, 6)]


static func _scheduled(day: int) -> int:
	# Two opportunities per local week. Each person appears both at the shop
	# and on a market day over a three-week rotation.
	var offset := day % 7
	if day < 1 or offset not in [3, 0]:
		return -1
	@warning_ignore("integer_division")
	var week := (day - 1) / 7
	return (week * 2 + (1 if offset == 0 else 0)) % 3


static func _contract(world: String, index: int, chapter: int, start: int, recipe: String, personal: bool) -> Dictionary:
	var person: Dictionary = PROFILES[world][index]
	var step: Dictionary = person.steps[chapter - 1]
	var amount: int = BASE_PRICES[world][chapter - 1]
	return {"id": person.id, "name": person.name, "index": index, "chapter": chapter,
		"start": start, "due": start + TERM, "recipe_id": recipe,
		"material_id": step.wood if personal else "", "personal": personal,
		"amount": amount + WOOD_BONUS[world] if personal else amount}


static func _view(world: String, book: Dictionary, order: Dictionary, status: String) -> Dictionary:
	var index: int = order.index
	var person: Dictionary = PROFILES[world][index]
	var step: Dictionary = person.steps[order.chapter - 1]
	var result := order.duplicate()
	result.status = status
	result.role = person.role
	result.title = step.title
	result.bond = bond_label(book.trust[index])
	result.mood = "neutral"
	result.story = step.story
	result.personal_amount = 0
	result.choice_text = ""
	match status:
		"offer":
			result.material_id = step.wood
			result.personal_amount = order.amount + WOOD_BONUS[world]
			result.choice_text = "Mit %s erfüllst du einen persönlichen Wunsch und gewinnst mehr Vertrauen." % GameCatalog.name_for(step.wood)
			if book.trust[index] >= 2:
				result.mood = "happy"
		"accepted", "active":
			result.mood = "happy"
			result.story = "Danke, dass du den Auftrag übernimmst. Ich freue mich schon auf das neue Stück!"
			if order.personal:
				result.story = "Du hast dir sogar meinen Wunsch nach %s gemerkt. Danke!" % GameCatalog.name_for(step.wood)
		"declined":
			result.mood = "worried"
			result.story = person.decline
		"delivered":
			result.mood = "happy"
			result.story = step.thanks
		"expired":
			result.mood = "worried"
			result.story = "Die Frist ist vorbei. Wenn wir uns wiedersehen, frage ich noch einmal nach."
		"reunion":
			result.mood = "happy"
			result.title = "Ein Wiedersehen"
			result.story = person.reunion
			if book.trust[index] >= 5:
				result.story += " " + person.friend
	return result


static func visit(state: GameState, world: String, place: String) -> Dictionary:
	if not PROFILES.has(world) or not state.ending().is_empty():
		return {}
	var local: Dictionary = state.data.worlds[world]
	var day: int = local.day
	if place != "shop" and not (place == "weekly" and WeeklyMarket.is_open(day) \
			and state.data.get("weekly", {}).get("rented", false)):
		return {}
	if not state.data.inheritance.is_empty() and day >= InheritanceRules.DUE_DAY:
		return {}
	var book: Dictionary = local.regulars
	if not book.last.is_empty():
		return book.last.duplicate()
	if not book.order.is_empty():
		return _view(world, book, book.order, "active") if day <= book.order.due else {}
	var index := _scheduled(day)
	if index < 0:
		return {}
	var chapter: int = book.chapters[index] + 1
	if chapter > 3:
		var reunion := _contract(world, index, 3, 0, CHAIR, false)
		reunion.merge({"recipe_id": "", "due": 0, "amount": 0}, true)
		return _view(world, book, reunion, "reunion")
	if day > GameState.MAX_VALUE - TERM or (not state.data.inheritance.is_empty() and day + TERM >= InheritanceRules.DUE_DAY):
		return {}
	var preferred: String = PROFILES[world][index].steps[chapter - 1].recipe
	var recipe := preferred if preferred in state.data.recipes else CHAIR
	return _view(world, book, _contract(world, index, chapter, day, recipe, false), "offer")


static func accept(state: GameState, world: String, place: String, personal: bool = false) -> bool:
	var guest := visit(state, world, place)
	if guest.get("status") != "offer":
		return false
	state.data.worlds[world].regulars.order = _contract(world, guest.index, guest.chapter, guest.start, guest.recipe_id, personal)
	return true


static func decline(state: GameState, world: String, place: String) -> bool:
	var guest := visit(state, world, place)
	if guest.get("status") != "offer":
		return false
	var book: Dictionary = state.data.worlds[world].regulars
	book.last = _view(world, book, guest, "declined")
	return true


static func candidates(state: GameState, world: String) -> Array[String]:
	var result: Array[String] = []
	if not PROFILES.has(world):
		return result
	var local: Dictionary = state.data.worlds[world]
	var order: Dictionary = local.regulars.order
	if order.is_empty() or local.day > order.due:
		return result
	for id in state.data.inventory.prototype_ids:
		var piece: Dictionary = state.data.prototypes[id]
		if piece.recipe_id == order.recipe_id and (not order.personal or order.material_id in piece.material_ids):
			result.append(id)
	return result


static func deliver(state: GameState, world: String, place: String, prototype_id: String) -> int:
	var guest := visit(state, world, place)
	if guest.get("status") != "active" or not prototype_id in candidates(state, world):
		return 0
	var currency := GameCatalog.currency(world)
	if state.data.money[currency] + guest.amount > GameState.MAX_VALUE:
		return 0
	# Only a physical item still in the warehouse may be handed over. Other
	# shops, reserved market items and the current display stay untouched.
	var book: Dictionary = state.data.worlds[world].regulars
	state.data.inventory.prototype_ids.erase(prototype_id)
	state.data.prototypes.erase(prototype_id)
	state.data.money[currency] += guest.amount
	book.chapters[guest.index] += 1
	book.trust[guest.index] += 2 if guest.personal else 1
	book.last = _view(world, book, book.order, "delivered")
	book.order = {}
	return guest.amount


static func close_day(state: GameState, world: String) -> Dictionary:
	var local: Dictionary = state.data.worlds[world]
	var book: Dictionary = local.regulars
	var summary: Dictionary = book.last
	book.last = {}
	if not book.order.is_empty():
		if local.day >= book.order.due:
			summary = _view(world, book, book.order, "expired")
			book.order = {}
		elif book.order.start == local.day:
			summary = _view(world, book, book.order, "accepted")
	if summary.is_empty():
		return {}
	var result := {}
	for key in ["id", "status", "name", "recipe_id", "amount", "personal", "due", "story"]:
		result[key] = summary[key]
	return result


static func validate(world_data: Dictionary, world_id: String, campaign: bool = false, recipes: Array = []) -> String:
	# Saved days never contain a pending reaction. Reconstruct the terms from
	# the chapter and the original choice rather than trusting a stored price.
	var book: Variant = world_data.get("regulars")
	if not PROFILES.has(world_id) or not book is Dictionary or not book.get("chapters") is Array \
			or book.chapters.size() != 3 or not book.get("trust") is Array or book.trust.size() != 3 \
			or not book.get("last") is Dictionary or not book.last.is_empty() or not book.get("order") is Dictionary \
			or not GameState.is_integer(world_data.get("day"), 1):
		return "Die Angaben zur Stammkundschaft sind unvollständig."
	for index in 3:
		var count: Variant = book.chapters[index]
		if not GameState.is_integer(count) or count > 3 or not GameState.is_integer(book.trust[index]) \
				or book.trust[index] < count or book.trust[index] > count * 2:
			return "Das Vertrauen passt nicht zu den erledigten Aufträgen."
	var order: Dictionary = book.order
	if order.is_empty():
		return ""
	if not GameState.is_integer(order.get("start"), 1) or order.start > GameState.MAX_VALUE - TERM \
			or order.start >= world_data.day or order.start + TERM < world_data.day \
			or (campaign and order.start + TERM >= InheritanceRules.DUE_DAY) or not order.get("personal") is bool:
		return "Die Frist des persönlichen Auftrags ist ungültig."
	var visitor := _scheduled(order.start)
	if visitor < 0 or book.chapters[visitor] >= 3:
		return "Die persönliche Bitte passt nicht zu diesem Besuch."
	var chapter: int = book.chapters[visitor] + 1
	var preferred: String = PROFILES[world_id][visitor].steps[chapter - 1].recipe
	if order.get("recipe_id") not in [CHAIR, preferred] or (not recipes.is_empty() and order.recipe_id not in recipes):
		return "Das Rezept für den persönlichen Auftrag ist ungültig."
	var expected := _contract(world_id, visitor, chapter, order.start, order.recipe_id, order.personal)
	for key in expected:
		var actual: Variant = order.get(key)
		# JSON decodes whole numbers as floats. Other type changes are invalid.
		var type_ok := GameState.is_integer(actual) if expected[key] is int else typeof(actual) == typeof(expected[key])
		if not type_ok or actual != expected[key]:
			return "Die gespeicherten Auftragsbedingungen stimmen nicht überein."
	return "" if order.size() == expected.size() else "Der persönliche Auftrag enthält unbekannte Angaben."
