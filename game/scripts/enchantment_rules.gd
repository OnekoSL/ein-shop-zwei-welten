class_name EnchantmentRules
extends RefCounted
## Each commission comes with its own single-use material. Accepting either
## variant hands over the piece. No tradable items enter the shared inventory.

const IDS := {"real": ["lotta", "shelf"], "fantasy": ["watch", "chest"]}
const JOBS := {
	"lotta": {
		"title": "Lottas Kerben", "world": "real", "short": "Lotta", "spell": "Nachklang",
		"piece": "Oskars Schreibtisch", "material": "Buchenleiste",
		"request": "Lotta streicht über die Striche am Schreibtisch. „Opa hat mich immer hier gemessen. Kann ich hören, wie klein ich mal war?“",
		"options": ["Oskars Stimme bewahren", "Lottas Lied aufnehmen"],
		"preview": ["Jede Kerbe spielt einen Satz von Oskar ab.", "Für jeden Zentimeter bekommt Lottas Lied einen neuen Ton."],
		"result": ["„Gerade stehen, Spatz!“ Lotta lässt die Finger auf der untersten Kerbe ruhen. „Da musste ich noch auf die Zehenspitzen.“", "Lotta summt in die erste Kerbe. Als sie den Finger hebt, summt der Tisch den zweiten Ton dazu."],
		"return": ["Lotta hält dir ein Band hin. „Opa hat sich heute selbst gemessen. Jetzt sagt der Tisch auch zu ihm Spatz.“", "Lotta spielt dir ihr Lied vor. Der letzte Ton fehlt noch. „Bis zu meinem Geburtstag schaff ich den.“"]
	},
	"shelf": {
		"title": "Licht für die Leseecke", "world": "real", "short": "Leseecke", "spell": "Leselicht",
		"piece": "Regal im Kinderheim", "material": "Leinenband",
		"request": "Im Kinderheim geht um acht das Licht aus. Manche Kinder sind dann schon müde. Den anderen fehlen noch zwei Seiten bis zum Ende.",
		"options": ["Nur das Buch erhellen", "Die Leseecke erhellen"],
		"preview": ["Das Licht folgt der Seite und erlischt beim Zuklappen.", "Ein goldener Schein über dem Regal reicht für die ganze Runde."],
		"result": ["Der erste Lichtfaden läuft vom Regal zum offenen Buch. Als ein Kind umblättert, hüpft er über den Falz.", "Das Licht steigt durch die Maserung bis zum obersten Brett. Drei kleine Schatten rücken auf dem Teppich zusammen."],
		"return": ["Ein kleiner Leser gibt dir ein Lesezeichen. „Mein Bruder hat durchgeschlafen. Sogar beim Drachen.“", "Aus dem Heim kommt eine Einladung. „Heute liest der Hausmeister vor. Er kann die besten Drachenstimmen.“"]
	},
	"watch": {
		"title": "Aeliras Nachtwache", "world": "fantasy", "short": "Aelira", "spell": "Herdwärme",
		"piece": "Bank der Bergwacht", "material": "Wollstoff",
		"request": "Aelira stellt ihre Tasse ab. Auf der Bank der Bergwacht gefriert nachts sogar der Tee. Kurz vor dem Morgengrauen kommt die Ablösung.",
		"options": ["Einen Platz warm halten", "Die Wärme teilen"],
		"preview": ["Ein Platz speichert die Wärme bis zum Morgen.", "Die ganze Bank wird warm, bis die Ablösung da ist."],
		"result": ["Aelira setzt sich und hält die Hände über das Holz. Ein schmaler Streifen Raureif schmilzt unter ihren Fingern.", "Zwei warme Linien treffen sich in der Mitte. Aelira stellt neben ihre Tasse einen zweiten Becher."],
		"return": ["Aelira bringt einen winzigen Handschuh. „Ein Waldgeist hat auf dem warmen Platz geschlafen. Bis Sonnenaufgang.“", "Aelira lächelt. „Die Ablösung kam gestern eine Stunde früher. Wir haben uns die ganze Nacht Geschichten erzählt.“"]
	},
	"chest": {
		"title": "Lumis Klopfzeichen", "world": "fantasy", "short": "Lumi", "spell": "Nachklang",
		"piece": "Lumis kleine Truhe", "material": "Fichtenleiste",
		"request": "Lumi schwebt vor einer Truhe und klopft dreimal. Dann wartet das kleine Licht und neigt den Kopf. Die Truhe bleibt still.",
		"options": ["Drei Schläge bewahren", "Einen vierten ergänzen"],
		"preview": ["Der Deckel gibt Lumis vertrautes Zeichen zurück.", "Auf die drei Schläge antwortet die Truhe mit einem eigenen Ton."],
		"result": ["Drei Schläge hinein, drei zurück. Lumi tanzt so schnell um den Deckel, dass seine Schwalbe wie eine Münze blitzt.", "Der vierte Schlag klingt tiefer als die ersten drei. Lumi hält inne und klopft ganz vorsichtig noch einmal."],
		"return": ["Lumi schiebt eine Haselnuss über die Theke. Aus der Schale klopft es dreimal. Jemand übt schon mit.", "Lumi bringt eine kleine Feder. Beim vierten Ton wippt sie genau im Takt. Das ist jetzt euer Gruß."]
	}
}


static func initial() -> Dictionary:
	return {"jobs": {}, "fern": FernStory.initial()}


static func busy(state: GameState, world: String) -> bool:
	var jobs: Dictionary = state.data.magic.jobs
	for id in IDS[world]:
		if jobs.get(id, {}).get("day", 0) == state.data.worlds[world].day:
			return true
	return false


static func cast(state: GameState, world: String, id: String, choice: int) -> bool:
	if world not in IDS or id not in IDS[world] or choice not in [0, 1]:
		return false
	if state.data.skills.enchant != 1 or state.data.magic.jobs.has(id) or busy(state, world):
		return false
	state.data.magic.jobs[id] = {"day": state.data.worlds[world].day, "choice": choice, "followup": 0}
	return true


static func reunion(state: GameState, world: String) -> String:
	for id in IDS[world]:
		var entry: Dictionary = state.data.magic.jobs.get(id, {})
		if not entry.is_empty() and not entry.followup and entry.day < state.data.worlds[world].day:
			return id
	return ""


static func close_day(state: GameState, report: Dictionary) -> void:
	if report.location_id == "shop":
		var id := reunion(state, report.world_id)
		if not id.is_empty():
			state.data.magic.jobs[id].followup = report.day


static func memory(state: GameState, id: String) -> String:
	if id == "lotta":
		match state.data.restoration.jobs.get("oskar", {}).get("route", -1):
			0: return "Oskars alte Kerben hast du beim Reparieren gerettet."
			1: return "Lotta hat schon die erste neue Kerbe in deine Mondholzschiene geritzt."
	if id == "shelf" and state.data.year.real.get("home", {}).get("finish", 0):
		return "Neben dem Regal hängen noch die Holzschwalben vom Fest." if state.data.year.real.home.path == 0 else "Für die nächste Lesenacht habt ihr schon ein Buch ausgesucht."
	if id == "chest" and state.data.journal.pages.has("restored_door"):
		return "Du kennst die drei Schläge von der kleinen Tür unter der Theke."
	if id == "watch" and state.data.year.fantasy.get("stars", {}).get("finish", 0):
		return "Vom Turm aus kann man noch den Schweif des letzten Sterns sehen."
	return ""


static func note(state: GameState, id: String) -> String:
	var job: Dictionary = JOBS[id]
	var record: Dictionary = state.data.magic.jobs[id]
	var note_text: String = job.result[record.choice]
	if record.followup:
		note_text += "\n\nWiedersehen an Tag %d\n%s" % [record.followup, job["return"][record.choice]]
	return note_text


static func validate(data: Dictionary) -> String:
	var magic: Variant = data.get("magic")
	if not GameState.is_integer(data.skills.get("enchant")) or data.skills.enchant > 1:
		return "Die Angabe zur Verzauberung ist ungültig."
	if not magic is Dictionary or magic.size() != 2 or not magic.get("jobs") is Dictionary or not magic.get("fern") is Dictionary:
		return "Die Aufträge an der Zauberwerkbank fehlen."
	for id in magic.jobs:
		var record: Variant = magic.jobs[id]
		if not JOBS.has(id) or data.skills.enchant != 1 or not record is Dictionary or record.size() != 3:
			return "Dieses verzauberte Einzelstück ist unbekannt."
		if not GameState.is_integer(record.get("choice")) or record.choice > 1 or not GameState.is_integer(record.get("day"), 1) \
				or not GameState.is_integer(record.get("followup")) or record.day >= data.worlds[JOBS[id].world].day:
			return "Die Wahl oder der Tag der Verzauberung ist ungültig."
	return ""


## The first later shop opening in the same town is the promised reunion.
## Ignore the other world's clock and visits to any other location.
static func valid_visits(data: Dictionary) -> bool:
	var expected := {}
	for id in data.magic.jobs:
		var job: Dictionary = data.magic.jobs[id]
		var world: String = JOBS[id].world
		var key := "%s/%d" % [world, job.day]
		if expected.has(key):
			return false
		expected[key] = id
		var seen := false
		var follow := 0
		for row in data.ledger.entries:
			if row[LedgerRules.WORLD] != world or row[LedgerRules.PLACE] != "shop":
				continue
			if seen:
				follow = row[LedgerRules.DAY]
				break
			if row[LedgerRules.DAY] == job.day:
				seen = true
		if not seen or follow != job.followup:
			return false
	return true
