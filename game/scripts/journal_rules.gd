class_name JournalRules
extends RefCounted
## The book stores references to completed visits, never copies of prices or
## dialogue. A visitor's confidence is personal and independent of paid work.

const CHOICES := ["show", "evade", "withdraw"]
const PEOPLE := {"real": "oskar", "fantasy": "yuna"}
const TITLES := {
	"craft": "Der krumme Nagel", "local": "Vor der Haustür",
	"sale": "Die erste Münze", "market": "Eine Handvoll Kirschen",
	"oskar": "Ein Stuhl summt", "yuna": "Ein Tropfen Wasser",
	"oskar_return": "Oskars Schlagwerk", "yuna_return": "Yunas Laterne",
	"swallow": "Die Messingschwalbe", "clockwork": "Oskars kleine Feder",
	"starlight": "Das Irrlicht", "lantern": "Ein Licht für den Heimweg",
	"first_visitor": "Der erste Besucher",
	"restored_oskar": RestorationStories.JOBS.oskar.title,
	"restored_tarek": RestorationStories.JOBS.tarek.title,
	"restored_borin": RestorationStories.JOBS.borin.title,
	"restored_nela": RestorationStories.JOBS.nela.title,
	"restored_door": "Die kleine Tür unter der Theke",
	"enchanted_lotta": EnchantmentRules.JOBS.lotta.title,
	"enchanted_shelf": EnchantmentRules.JOBS.shelf.title,
	"enchanted_watch": EnchantmentRules.JOBS.watch.title,
	"enchanted_chest": EnchantmentRules.JOBS.chest.title,
	"archive_0": "Der 24. Mai", "archive_1": "Drei schräge Kerben",
	"archive_2": "Das leere Kästchen", "archive_3": "Noch ein Platz",
	"fern_touch": "Das silberne Farnblatt", "fern_door": "Unter der Theke",
	"fern_answer": "Der freie Platz"
}
const PARTS := {"real": "clockwork", "fantasy": "starlight"}
const SUPPLIES := {"real": ["amber", "stainless_nails"], "fantasy": ["star_crystal", "fairy_silk"]}
const FIRST_VISITOR := {
	"remember": "Dreimal hast du von unten gegen die Theke geklopft. Dreimal hat Lumi von oben geantwortet. Am nächsten Morgen wusstest du nichts mehr davon. Doch jeden Abend, kaum war die Ladentür zu, klopften deine Finger von allein.",
	"door": "Die kleine Tür unter der Theke hast du mit meinem Schlüssel ins Holz geritzt. „Damit Lumi immer reinkann“, hast du gesagt. Ich wollte dir so oft davon erzählen. Dann hätte ich dir aber meine Worte gegeben, wo du doch eines Tages Lumis eigene hören solltest."
}
const NOTES := {
	"clockwork": "Oskar hat die Feder in meiner alten Uhr versteckt. Dreh sie nur so weit, bis die Schwalbe den Kopf hebt. Hörst du das leise Klicken? Jetzt fehlt dem Schlagwerk kein Zahn mehr.",
	"starlight": "Yuna hat mir beigebracht, wie man ein Irrlicht in Feenseide bettet. Lass ihm zwischen den Fäden ein Fenster zum Sternenkristall. Es schläft lieber, wenn es den Himmel sieht.",
	"lantern": "Als du klein warst, hast du mich gefragt, warum die Schwalbe zum Feierabend läutet. Damit ich die Arbeit aus der Hand lege, mein Schatz. Und damit du auch von der anderen Seite der Tür den Weg zu mir findest.",
	"sale": "Meine erste Münze sollte für immer in der Schublade bleiben. Am nächsten Morgen brauchte ich Nägel. Jetzt liegt dort ein kleiner runder Zettel, auf den ich die Münze abgezeichnet habe.\n\nVon den Edelstahlnägeln für meine Holztruhe wollte ich Yuna einen mitbringen. Ob sie wohl herausfindet, warum die so blank bleiben?",
	"craft": "Meinen ersten krummen Nagel trage ich noch in der Schürzentasche. Oskar hört gleich, wenn ich magische Nägel in einen Stuhl schlage. Dann hält er die Taschenuhr ans Holz und lauscht.",
	"market": "Am ersten Markttag habe ich drei Stunden mit meiner Nachbarin geplaudert. Verkauft haben wir beide wenig. Auf dem Heimweg haben wir ihre letzten Kirschen geteilt.",
	"swallow": "Oskar hat das Schlagwerk gebaut, Yuna das Licht hineingezaubert. Ich hängte die Laterne über die Werkbank im Lager. Wenn die Schwalbe zum Feierabend läutete, hörte ich schon deine kleinen Füße auf der Treppe."
}
const LOCAL := {
	"real": "Für deine erste Fußbank reichte ein Brett vom Sägewerk um die Ecke. Du hast beide Füße daraufgestellt und feierlich erklärt, jetzt könntest du den Mond erreichen.",
	"fantasy": "Aus einem Rest Fichtenholz vom Sägewerk habe ich dir ein Boot geschnitzt. Ein Blatt als Segel, ein Nagel als Mast. Den ganzen Nachmittag bin ich am Bach hinterhergelaufen."
}
const EPISODES := {
	"real": {
		"question": "Hörst du das? Die Nägel im Stuhl summen genau im Takt meiner Uhr. Das habe ich zuletzt bei deiner Oma gehört. Wie hast du sie eingeschlagen?",
		"show": [
			"Nur ein leichter Schlag, und schon summt der ganze Sitz! Darf ich dir beim nächsten Mal etwas aus meiner Werkstatt zeigen?",
			"Lotta hat das Summen vor der Tür gehört. Jetzt will sie wissen, ob ein Stuhl auch die Stunde schlagen kann. Dir vertraue ich meinen alten Entwurf an. Für deine Oma baute ich ein Schlagwerk ohne Zeiger. Auf den Hammer gravierte ich eine Schwalbe."
		],
		"evade": [
			"Die Maserung? Ja, die ist schön. Ich sehe schon, bei den Nägeln frag ich besser nicht weiter.",
			"Dein Geheimnis bleibt bei dir. Eines von meinen darfst du wissen. Für deine Oma baute ich ein Schlagwerk ohne Zeiger. Auf dem winzigen Hammer saß eine eingravierte Schwalbe."
		],
		"withdraw": [
			"Schon wieder im Lager? Ich nehme die Uhr von der Werkbank. Du brauchst mir nichts zu erklären.",
			"Ich hätte erst fragen sollen, bevor ich meine Uhr an deinen Stuhl halte. Heute habe ich nur eine Zeichnung dabei. Omas Schlagwerk hatte keine Zeiger. Auf den Hammer hatte ich eine Schwalbe graviert."
		]
	},
	"fantasy": {
		"question": "Ein einziger Tropfen Wasser genügt, um einen Schutzbann sichtbar zu machen. Aber auf den Beschlägen deiner Truhe tut sich gar nichts. Wie hältst du das Metall so blank?",
		"show": [
			"Du polierst nur den Kopf des Nagels? Ich habe die ganze Zeit auf eine Rune gewartet! Dann zeige ich dir bald auch einen meiner Kniffe.",
			"Jetzt wollen meine Lehrlinge alle einen Blick auf den Stahl werfen. Dir verrate ich, wie ich Omas Laterne entzündet habe. Ein einziges Irrlicht schlief unter dem Flügel einer Messingschwalbe. Ein leiser Schlag weckte es."
		],
		"evade": [
			"Ja, der Deckel schließt wunderbar leise. Über den Stahl schweigst du dich aus. Das kann ich verstehen.",
			"Du darfst dein Geheimnis behalten. Deine Oma hat mir auch nie erzählt, warum ihre Laterne tickte. Unter dem Flügel einer Messingschwalbe habe ich ein Irrlicht gebettet. Bei jedem Schlag wachte es auf."
		],
		"withdraw": [
			"Ich wische den Tropfen ab, bevor du die Truhe wegstellst. Verzeih, die Neugier ist mit mir durchgegangen.",
			"Ich lasse die Finger von deiner Auslage. Ich wollte dir nur erzählen, was deine Oma damals im Lager aufbewahrte. Eine tickende Laterne! Unter dem Flügel ihrer Messingschwalbe schlief mein kleinstes Irrlicht."
		]
	}
}
const LASTING_MEMORIES := {
	"oskar": ["Oskar hat die Höhe von Lottas erstem Stuhl an der Werkbank markiert.",
		"Oskar und Lotta finden jedes noch so kleine Zahnrad auf Anhieb.", "Oskar zieht Lottas Uhr jeden Abend vor dem Schlafengehen auf."],
	"mina": ["Mina schickt dir die erste reife Tomate aus dem Gewächshaus.",
		"Mina hat für dich einen Minzableger in einen Topf gesetzt.", "Mina legt jedes Frühjahr ein Samentütchen mit deinem Namen beiseite."],
	"tarek": ["Tarek bringt der Straßenmusikerin jeden Mittag einen Kaffee.",
		"Tarek hält dir freitags den Platz neben der Bühne frei.", "Tarek zeigt neuen Gästen deine Unterschrift im Liederbuch."],
	"nela": ["Nela muss beim Anblick des verkehrten Wegzeichens immer noch lachen.",
		"Nela nennt den Weg unter der Brücke deinen Pfad.", "Nela schickt dir einen Brief aus dem Nebeltal."],
	"kuno": ["Kuno erzählt noch heute, wie die ganze Gasse beim Zwiebelschälen weinte.",
		"Kuno schreibt das Rezept für sein süßes Pfefferbrot für dich auf.", "Kuno stellt dir jeden Abend die erste Schale Suppe hin."],
	"yuna": ["Yuna winkt dem ersten Irrlicht jeden Abend vom Fenster aus zu.",
		"Yuna zeigt den Kindern am Fluss, wie man dem Flüstern der Lichter lauscht.", "Yuna zündet die erste Laterne am Fluss für dich an."]
}


static func initial() -> Dictionary:
	return {"pages": {}, "stories": {"real": {}, "fantasy": {}}}


static func _matching_slot(state: GameState, world: String) -> int:
	var display: Array = state.data.worlds[world].display
	for index in display.size():
		if display[index] == null:
			continue
		var piece: Dictionary = state.data.prototypes[display[index].prototype_id]
		if world == "real" and piece.recipe_id in ["kitchen_chair", "padded_chair"] and "magic_nails" in piece.material_ids:
			return index
		if world == "fantasy" and piece.recipe_id == "wooden_chest" and "stainless_nails" in piece.material_ids:
			return index
	return -1


static func encounter(state: GameState, world: String) -> Dictionary:
	if not world in PEOPLE or not state.ending().is_empty():
		return {}
	var day: int = state.data.worlds[world].day
	if not state.data.inheritance.is_empty() and day >= InheritanceRules.DUE_DAY:
		return {}
	var trace: Dictionary = state.data.journal.stories[world]
	var guest := RegularCustomers.profile(world, 0 if world == "real" else 2)
	var scene: Dictionary = EPISODES[world]
	guest.merge({"status": "question", "slot": -1, "choice": "", "trusted": false,
		"title": TITLES[guest.id], "story": scene.question, "mood": "neutral", "bond": "Neugierig"})
	if trace.is_empty():
		guest.slot = _matching_slot(state, world)
		return guest if guest.slot >= 0 else {}
	if trace.followup != 0:
		return {}
	var later: bool = day > trace.day
	guest.status = "followup" if later else "answered"
	guest.choice = trace.choice
	guest.trusted = trace.choice == "show"
	guest.story = scene[trace.choice][1 if later else 0]
	if later:
		guest.title = TITLES[guest.id + "_return"]
	match trace.choice:
		"show":
			guest.mood = "happy"
			guest.bond = "Vertraut dir"
		"evade":
			guest.bond = "Wahrt dein Geheimnis"
		"withdraw":
			guest.mood = "neutral" if later else "worried"
			guest.bond = "Hält Abstand"
	return guest


## GameSession verifies the shop visit and returns the selected display item
## to inventory immediately after a successful withdrawal decision.
static func answer(state: GameState, world: String, choice: String) -> bool:
	if not choice in CHOICES or encounter(state, world).get("status") != "question":
		return false
	state.data.journal.stories[world] = {"day": state.data.worlds[world].day, "choice": choice, "followup": 0}
	return true


## Called immediately after crafting. The piece can be sold or delivered
## before closing, so looking at the warehouse at night would miss it.
static func lantern_task(state: GameState, world: String) -> String:
	var book: Dictionary = state.data.journal
	if not book.pages.has("swallow") or book.pages.has("lantern") or book.has("_step"):
		return ""
	if not book.pages.has(PARTS[world]):
		return PARTS[world]
	return "lantern" if book.pages.has(PARTS[InheritanceRules.other(world)]) else ""


static func record_craft(state: GameState, world: String) -> void:
	var book: Dictionary = state.data.journal
	if book.pages.has("local"):
		return
	book["_crafted"] = true
	var piece: Dictionary = state.data.prototypes[state.data.inventory.prototype_ids.back()]
	for material in piece.material_ids:
		if GameCatalog.material(material).world != world:
			return
	book["_local"] = true


static func _sold_furniture(report: Dictionary) -> bool:
	if report.income[GameCatalog.currency(report.world_id)] > 0:
		return true
	for transaction in report.transactions:
		if transaction.get("kind") in ["stall_sale", "order_delivery", "regular_delivery", "custom_delivery"]:
			return true
	return false


## Called on the pending state before LedgerRules appends this visit.
static func close_day(state: GameState, report: Dictionary) -> Array[String]:
	var book: Dictionary = state.data.journal
	var found: Array[String] = []
	var world: String = report.world_id
	if book.has("_step"):
		found.append(book._step)
		book.erase("_step")
	if book.erase("_crafted"):
		found.append("craft")
	if book.erase("_local"):
		found.append("local")
	if not book.pages.has("sale") and _sold_furniture(report):
		found.append("sale")
	if report.location_id == "weekly":
		found.append("market")
	if report.get("spirit", {}).get("choice") in SpiritGuests.SECRET:
		found.append("first_visitor")
	if report.location_id == "shop":
		for person in state.data.restoration.jobs:
			var job: Dictionary = state.data.restoration.jobs[person]
			if job.route >= 0 and job.day == report.day and RestorationStories.JOBS[person].world == world:
				found.append("restored_" + person)
	var trace: Dictionary = book.stories[world]
	if report.location_id == "shop" and not trace.is_empty():
		if trace.day == report.day:
			found.append(PEOPLE[world])
		elif trace.followup == 0:
			trace.followup = report.day
			found.append(PEOPLE[world] + "_return")
			if book.stories[InheritanceRules.other(world)].get("followup", 0) > 0:
				found.append("swallow")
	if report.location_id == "shop":
		for id in state.data.magic.jobs:
			var commission: Dictionary = state.data.magic.jobs[id]
			if commission.day == report.day and EnchantmentRules.JOBS[id].world == world:
				found.append("enchanted_" + id)
	found.append_array(ArchiveStory.collect(state, report))
	found.append_array(FernStory.collect(state, report))
	var titles: Array[String] = []
	for id in found:
		if not book.pages.has(id):
			book.pages[id] = state.data.ledger.entries.size()
			titles.append(TITLES[id])
	return titles


static func _text(state: GameState, world: String, id: String) -> String:
	var book: Dictionary = state.data.journal
	if id in ArchiveStory.PAGES:
		return ArchiveStory.note(state, id)
	if id in FernStory.PAGES:
		return FernStory.note(state, id)
	if id.begins_with("enchanted_"):
		return EnchantmentRules.note(state, id.trim_prefix("enchanted_"))
	if id.begins_with("restored_"):
		return RestorationStories.note(state, id.trim_prefix("restored_"))
	if id == "first_visitor":
		for turn in state.data.spirits.lumi.log:
			if turn.choice in FIRST_VISITOR:
				return "Mein Schatz,\n\ndu warst mein erster Gast im neuen Laden. Das Schild hing noch schief, als Lumi dir schon den Weg über die Schwelle leuchtete.\n\n" + FIRST_VISITOR[turn.choice]
		return ""
	if id == "local":
		return LOCAL[world]
	if id in NOTES:
		return NOTES[id]
	var choice: String = book.stories[world].choice
	var scene: Dictionary = EPISODES[world]
	if id.ends_with("_return"):
		return scene[choice][1]
	var act: String = {"show": "Du führst die Arbeit vor.", "evade": "Du wechselst das Thema.",
		"withdraw": "Du stellst das Stück ins Lager."}[choice]
	return scene.question + "\n\n" + act + "\n\n" + scene[choice][0]


static func pages(state: GameState) -> Array[Dictionary]:
	var book: Dictionary = state.data.journal
	var result: Array[Dictionary] = []
	# Sort from a fixed order so pages found together stay in order after JSON.
	var order := TITLES.keys()
	var ids: Array = book.pages.keys()
	ids.sort_custom(func(a, b):
		return order.find(a) < order.find(b) if book.pages[a] == book.pages[b] else book.pages[a] < book.pages[b])
	for id in ids:
		var row: Array = state.data.ledger.entries[book.pages[id]]
		var world: String = row[LedgerRules.WORLD]
		var person: String = PEOPLE[world] if id.begins_with(PEOPLE[world]) else ""
		if id.begins_with("restored_") and id != "restored_door":
			person = id.trim_prefix("restored_")
		result.append({"id": id, "title": TITLES[id], "text": _text(state, world, id),
			"world_id": world, "day": row[LedgerRules.DAY], "person_id": "lumi" if id == "first_visitor" else person})
	var last := epilogue(state)
	if not last.is_empty():
		result.append({"id": "epilogue", "title": "Die letzte Seite" if not state.ending().is_empty() else "Nach der ersten Abrechnung",
			"text": last, "world_id": "", "day": 0, "person_id": ""})
	return result


static func _remembered(state: GameState, world: String) -> Array[String]:
	var lines: Array[String] = []
	var trace: Dictionary = state.data.journal.stories[world]
	if not trace.is_empty():
		var memories := {
			"show": ["Oskar zeigt Lotta, wie behutsam du den Hammer geführt hast.", "Yuna erzählt ihren Lehrlingen von deiner ruhigen Hand."],
			"evade": ["Oskar summt die Melodie des Stuhls. Woher er sie kennt, sagt er niemandem.",
				"Yuna lässt das Geheimnis der blanken Nägel auf sich beruhen."],
			"withdraw": ["Oskar weiß noch, wie still es wurde, als du den Stuhl forttrugst.",
				"Yuna erinnert sich noch an den Wassertropfen auf dem Deckel der Truhe."]
		}
		lines.append(memories[trace.choice][0 if world == "real" else 1])
	var regulars: Dictionary = state.data.worlds[world].regulars
	for index in 3:
		var chapter: int = regulars.chapters[index]
		if chapter == 0:
			continue
		var person: Dictionary = RegularCustomers.PROFILES[world][index]
		if not trace.is_empty() and person.id == PEOPLE[world]:
			continue
		lines.append(LASTING_MEMORIES[person.id][chapter - 1])
	return lines


static func epilogue(state: GameState) -> String:
	var contract: Dictionary = state.data.inheritance
	var results: Dictionary = contract.get("results", {"real": "open", "fantasy": "open"})
	var ending := state.ending()
	if ending.is_empty() and results.values().count("open") == 2:
		return ""
	var lines: Array[String] = []
	if ending == "chaos":
		lines.append("Mitten im Lärm der Stadt verstummt die Werkstatt. Die Tür zwischen den Welten bleibt geschlossen.")
	for world in GameState.WORLDS:
		var place := "In unserer Welt" if world == "real" else "In der Fantasywelt"
		match results[world]:
			"paid":
				lines.append(place + " gehört dir Omas Werkstatt. " + ("Der Schuldschein liegt zerrissen auf der Werkbank."
					if world == "real" else "Die letzte Rune auf dem Schuldschein verglimmt. Du öffnest die Fenster zum Fluss."))
			"lost":
				lines.append(place + " haben die Gläubiger den Laden übernommen. " + ("Im Schaufenster steht kein einziges Möbelstück mehr."
					if world == "real" else "An der Tür hängt schon ein fremdes Wappen."))
			"abandoned": lines.append(place + " hast du dich von der Werkstatt verabschiedet. Du hast dich entschieden, auf der anderen Seite zu bleiben.")
			"open":
				if ending.is_empty():
					lines.append(place + " steht die Abrechnung noch aus.")
		lines.append_array(_remembered(state, world))
	if not ending.is_empty():
		var memory := ArchiveStory.farewell(state)
		if not memory.is_empty():
			lines.append(memory)
	if not ending.is_empty() and state.data.journal.pages.has("restored_door"):
		lines.append(RestorationStories.farewell(state))
	elif not ending.is_empty() and state.data.journal.pages.has("first_visitor"):
		lines.append("Im Licht der Messingschwalbe findest du die kleine Tür unter der Theke wieder. Deine Finger klopfen dreimal gegen das Holz. Drüben antwortet Lumi.")
	elif not ending.is_empty() and state.data.journal.pages.has("lantern"):
		lines.append("Die Messingschwalbe läutet. Du nimmst die Laterne vom Haken. Ihr Licht fällt über Omas Handschrift und wärmt deine Finger.")
	elif not ending.is_empty() and state.data.journal.pages.has("swallow"):
		lines.append("Zwischen den letzten beiden Seiten findest du eine kleine Messingschwalbe. In ihren Flügel hat Oma deinen Namen geritzt.")
	elif ending == "good":
		lines.append("Du legst beide Schlüssel in Omas Schublade. Zum ersten Mal seit einem Jahr schläfst du aus.")
	elif ending == "debt":
		lines.append("Omas Werkstattbuch darfst du behalten. Zwischen den Seiten hängt noch ein Span.")
	if not ending.is_empty() and state.data.journal.pages.has("fern_answer"):
		lines.append(FernStory.farewell(state))
	return "\n\n".join(lines)


static func _valid_trace(book: Dictionary, world: String, entries: Array) -> bool:
	var trace: Variant = book.stories.get(world)
	var id: String = PEOPLE[world]
	var later := id + "_return"
	if not trace is Dictionary:
		return false
	if trace.is_empty():
		return not book.pages.has(id) and not book.pages.has(later)
	if trace.size() != 3 or not trace.get("choice") in CHOICES or not GameState.is_integer(trace.get("day"), 1) \
			or not GameState.is_integer(trace.get("followup")) or not book.pages.has(id):
		return false
	if entries[book.pages[id]][LedgerRules.DAY] != trace.day:
		return false
	for i in range(int(book.pages[id]) + 1, entries.size()):
		var row: Variant = entries[i]
		if not row is Array or row.size() < LedgerRules.WIDTH:
			return false
		if row[LedgerRules.WORLD] == world and row[LedgerRules.PLACE] == "shop":
			return book.pages.get(later) == i and trace.followup > trace.day and row[LedgerRules.DAY] == trace.followup
	return trace.followup == 0 and not book.pages.has(later)


static func _has_payment(row: Array) -> bool:
	if GameState.is_integer(row[LedgerRules.SALES], 1):
		return true
	return row.size() >= LedgerRules.MARKET_WIDTH and (GameState.is_integer(row[LedgerRules.STALL], 1) \
		or GameState.is_integer(row[LedgerRules.ORDERS], 1))


## A page belongs to the workshop visit that finished the repair, never to
## the day the player examined the item. Older books have no repair jobs.
static func _valid_repairs(data: Dictionary, pages_found: Dictionary, entries: Array) -> bool:
	var jobs := {}
	if data.get("format_version", 0) >= 14:
		if not data.get("restoration") is Dictionary or not data.restoration.get("jobs") is Dictionary:
			return false
		jobs = data.restoration.jobs
	for person in RestorationStories.JOBS:
		var id := "restored_" + String(person)
		var job: Variant = jobs.get(person, {})
		if not job is Dictionary or pages_found.has(id) != (job.get("route") == 0 or job.get("route") == 1):
			return false
		if person == "door" and jobs.has(person):
			if not pages_found.has("first_visitor") or not GameState.is_integer(job.get("day"), 1):
				return false
			var first: Array = entries[pages_found.first_visitor]
			if not GameState.is_integer(first[LedgerRules.DAY], 1) or first[LedgerRules.DAY] >= job.day:
				return false
		if not pages_found.has(id):
			continue
		var visit: int = pages_found[id]
		var row: Array = entries[visit]
		if row[LedgerRules.WORLD] != RestorationStories.JOBS[person].world or row[LedgerRules.DAY] != job.get("day"):
			return false
		if person == "door" and pages_found.get("first_visitor", entries.size()) >= visit:
			return false
	return true


static func _valid_enchantments(data: Dictionary, pages_found: Dictionary, entries: Array) -> bool:
	var jobs := {}
	if data.format_version >= 16:
		if not data.get("magic") is Dictionary or not data.magic.get("jobs") is Dictionary:
			return false
		jobs = data.magic.jobs
	for id in EnchantmentRules.JOBS:
		var page := "enchanted_" + String(id)
		if jobs.has(id) != pages_found.has(page):
			return false
		if jobs.has(id):
			var row: Array = entries[pages_found[page]]
			if not jobs[id] is Dictionary or not GameState.is_integer(jobs[id].get("day"), 1) \
					or row[LedgerRules.WORLD] != EnchantmentRules.JOBS[id].world or row[LedgerRules.DAY] != jobs[id].day:
				return false
	return true


static func validate(data: Dictionary) -> String:
	var book: Variant = data.get("journal")
	if not book is Dictionary or book.size() != 2 or not book.get("pages") is Dictionary \
			or not book.get("stories") is Dictionary or book.stories.size() != 2 \
			or not data.get("ledger") is Dictionary or not data.ledger.get("entries") is Array:
		return "Omas Werkstattbuch ist unvollständig."
	var entries: Array = data.ledger.entries
	for id in book.pages:
		var visit: Variant = book.pages[id]
		if not id in TITLES or not GameState.is_integer(visit) or visit >= entries.size():
			return "Eine Seite in Omas Werkstattbuch ist ungültig."
		var row: Variant = entries[visit]
		if not row is Array or row.size() < LedgerRules.WIDTH or not row[LedgerRules.WORLD] in PEOPLE:
			return "Der zugehörige Besuch in Omas Werkstattbuch fehlt."
		var place: Variant = row[LedgerRules.PLACE]
		var world: String = row[LedgerRules.WORLD]
		if id in ArchiveStory.PAGES or id == "fern_door":
			if place != "weekly" and not place in GameState.LOCATIONS:
				return "Der Ort einer Spur im Werkstattbuch stimmt nicht."
		elif id == "sale":
			if not place in ["shop", "weekly"] or not _has_payment(row):
				return "Der erste Möbelverkauf passt nicht zum besuchten Ort."
		elif place != ("weekly" if id == "market" else "shop"):
			return "Der Ort einer Erinnerung stimmt nicht."
		if id in ["oskar", "oskar_return", "yuna", "yuna_return"] and not id.begins_with(PEOPLE[world]):
			return "Die Begegnung gehört in die andere Welt."
		if id in PARTS.values() and (id != PARTS[world] or book.pages.get("swallow", entries.size()) >= visit):
			return "Dieses Bauteil passt nicht zu Omas Laterne."
		if id == "lantern" and maxi(book.pages.get("clockwork", entries.size()), book.pages.get("starlight", entries.size())) >= visit:
			return "Omas Laterne fehlen noch Teile."
		if id == "first_visitor" and (data.get("format_version", 0) < 13 or world != "fantasy" \
				or not GameState.is_integer(book.pages.get("lantern")) or book.pages.lantern >= visit):
			return "Lumis Erinnerung setzt die reparierte Messingschwalbe voraus."
	if not ArchiveStory.valid(data):
		return "Eine Spur in der Rathausmappe passt nicht zu deinen Besuchen."
	if not _valid_repairs(data, book.pages, entries):
		return "Eine Seite im Werkstattbuch passt nicht zu deinen Restaurierungen."
	if not _valid_enchantments(data, book.pages, entries):
		return "Ein Zauberauftrag passt nicht zum Werkstattbuch."
	if not FernStory.valid(data):
		return "Die Spur des silbernen Farnblatts passt nicht zu deinen Besuchen."
	if book.pages.has("local") and book.pages.get("craft", entries.size()) > book.pages.local:
		return "Der erste eigene Bau fehlt im Werkstattbuch."
	for world in GameState.WORLDS:
		if not _valid_trace(book, world, entries):
			return "Die Antwort und der spätere Besuch passen nicht zusammen."
	if book.pages.has("oskar_return") and book.pages.has("yuna_return"):
		if book.pages.get("swallow") != maxi(book.pages.oskar_return, book.pages.yuna_return):
			return "Die gemeinsame Erinnerung an Oma fehlt."
	elif book.pages.has("swallow"):
		return "Zur gemeinsamen Erinnerung an Oma fehlen noch Begegnungen."
	return ""
