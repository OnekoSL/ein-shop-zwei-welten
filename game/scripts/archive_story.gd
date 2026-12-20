class_name ArchiveStory
extends RefCounted
## One leaf for each season in our world. A later project brings along the
## missing papers. Copies never backdate participation or grant rewards.

const PAGES := ["archive_0", "archive_1", "archive_2", "archive_3"]
const DISCOVERY := [
	[
		"„Die Schwalbe kenne ich!“ Frank holt eine Mappe mit dem Zeichen der Kinderbank aus dem Archiv.",
		"Isabel reicht mir den Umschlag aus der Fensternische. Ich breche das Siegel mit der Schwalbe.",
		"In der Rathausmappe steckt ein vergilbter Auftrag für eine Kinderbank."
	],
	[
		"Als ich Frank auf dem Werkstattwagen die Gasse mit Omas Laden zeige, zieht er ein Foto aus der Tasche. „Schau mal, was die da tragen.“",
		"Auf Isabels Bilderwand entdecke ich Omas Werkstattschild. Isabel reicht mir ihre Lupe.",
		"Zwischen den Bildern vom Stadtjubiläum liegt ein Foto von Omas Werkstatt."
	],
	[
		"Als Frank die letzte Bank zum Trocknen auf die Seite kippt, fällt ein Wachstuchpäckchen aus der hohlen Lehne.",
		"Isabel hat die Baupläne aus dem Wasser gerettet. Darin steckt ein Wachstuchpäckchen.",
		"In der Mappe liegt ein Wachstuchpäckchen, das beim Hochwasser zum Vorschein kam."
	],
	[
		"Ein Mädchen aus Franks Sternenwerkstatt fährt mit dem Finger über die drei Kerben. „Hier kann man doch was aufmachen!“",
		"Im Umschlag aus Isabels Märchenbuch steckt eine Zeichnung der Bank. Ein Junge folgt dem Pfeil mit seiner Taschenlampe. „Da ist ein Schieber!“",
		"Der letzte Umschlag kommt aus dem Kinderheim. Die Kinder haben unter der Bank ein Geheimfach entdeckt."
	]
]
const CLUES := [
	"Auf der Zeichnung der Bank liegt ein getrocknetes silbernes Farnblatt. Ich drehe den Bogen um. „Eine Bank für die Kinder vom Heim.“ Darunter steht Omas Unterschrift. Der letzte Buchstabe hat die gleiche lange Schleife wie auf meinen Geburtstagskarten.\n\nDaneben steht der 24. Mai. Ein Wasserfleck hat die Zeile darüber verwischt. Ich hole den Zeitungsausschnitt aus meiner Tasche. Am 3. Mai ist Oma verschwunden. Wer hat drei Wochen später diesen Auftrag unterschrieben?",
	"Auf dem Foto tragen zwei Männer die Kinderbank kopfüber aus Omas Laden. Unter dem Sitz glänzen drei schräge Kerben.\n\nDie habe ich gemacht! Oma hielt meine Hand am Schnitzmesser. Als ich fragte, wofür die Striche gut seien, sagte sie nur „Damit du die Stelle wiederfindest.“",
	"Omas Durchschlag ist trocken geblieben. Der Eingangsstempel zeigt den 2. Mai. Dieselbe Unterschrift, dieselbe Schleife. Nur das Kästchen daneben ist leer. Über dem Feld steht in winziger Schrift „Am Tag der Übergabe vom Heim auszufüllen“.\n\nOma hatte die Bank schon vor ihrem Verschwinden verschenkt. Erst am 24. Mai haben die Kinder sie bekommen. Auf der Rückseite hat Oma drei schräge Striche gezeichnet.",
	"Unter den drei Kerben lag ein Brief für mich.\n\n„Mein Schatz,\n\nweißt du noch, wie wir die Bank vor der Werkstatt ausprobiert haben? Du bist so dicht an mich herangerutscht, dass ich dachte, du frierst. Ich wollte dir schon meine Jacke umlegen. Da hast du auf das freie Stück neben dir geklopft.\n\n›Vielleicht kommt ja noch jemand.‹\n\nDeshalb habe ich das lange Ende doch nicht abgesägt.\n\nDeine Oma“\n\nAus der Falte fällt ein zweites silbernes Farnblatt. Es riecht nach Regen. Der Stiel ist noch feucht."
]


static func _copy_day(chapter: int) -> int:
	return YearEvents.last_day("real", YearEvents.IDS.real[chapter]) + 1


static func can_read(state: GameState, world: String) -> bool:
	if world != "real" or state.data.journal.has("_archive") or not state.ending().is_empty():
		return false
	var day: int = state.data.worlds.real.day
	if not state.data.inheritance.is_empty() and day >= InheritanceRules.DUE_DAY:
		return false
	for i in PAGES.size():
		if day >= _copy_day(i) and not state.data.journal.pages.has(PAGES[i]):
			return true
	return false


static func read(state: GameState, world: String) -> bool:
	if not can_read(state, world):
		return false
	state.data.journal["_archive"] = true
	return true


static func collect(state: GameState, report: Dictionary) -> Array[String]:
	var found: Array[String] = []
	var requested: bool = state.data.journal.erase("_archive")
	if report.world_id != "real":
		return found
	var event: Dictionary = report.get("highlight", {})
	var finished: int = YearEvents.IDS.real.find(event.get("id", "")) if event.get("stage") == "finish" else -1
	for i in PAGES.size():
		if i <= finished or (requested and report.day >= _copy_day(i)):
			if not state.data.journal.pages.has(PAGES[i]):
				found.append(PAGES[i])
	return found


static func _route(state: GameState, chapter: int) -> int:
	var event: Dictionary = state.data.year.real.get(YearEvents.IDS.real[chapter], {})
	return event.path if event.get("finish", 0) > 0 else 2


static func note(state: GameState, id: String) -> String:
	var chapter := PAGES.find(id)
	return DISCOVERY[chapter][_route(state, chapter)] + "\n\n" + CLUES[chapter]


static func farewell(state: GameState) -> String:
	if not state.data.journal.pages.has(PAGES.back()):
		return ""
	return [
		"Das Mädchen aus der Sternenwerkstatt hat ein Stück Kreide mitgebracht. Auf der Lehne von Omas Bank steht in großen Buchstaben „Hier ist noch frei“.",
		"Zur nächsten Lesenacht rücken die Kinder auf der Bank ein Stück zusammen. In die Lücke legen sie ein Buch für den nächsten Gast.",
		"Die Kinder haben dir ein Bild von Omas Bank geschickt. Auf der langen Sitzfläche ist noch genau ein Platz frei."
	][_route(state, 3)]


## JournalRules has already established that each page points to a ledger row.
static func valid(data: Dictionary) -> bool:
	var pages: Dictionary = data.journal.pages
	var events := {}
	if data.format_version >= 15:
		if not data.get("year") is Dictionary or not data.year.get("real") is Dictionary:
			return false
		events = data.year.real
	var previous := -1
	var previous_day := 0
	for i in PAGES.size():
		var event: Variant = events.get(YearEvents.IDS.real[i], {})
		if not event is Dictionary or not GameState.is_integer(event.get("finish", 0)):
			return false
		var finish: int = event.get("finish", 0)
		var available := _copy_day(i)
		if previous_day >= available and pages.get(PAGES[i]) != previous:
			return false
		if not pages.has(PAGES[i]):
			if finish > 0:
				return false
			continue
		var visit: int = pages[PAGES[i]]
		if data.format_version < 15 or visit < previous or (i > 0 and not pages.has(PAGES[i - 1])):
			return false
		var row: Array = data.ledger.entries[visit]
		var day: Variant = row[LedgerRules.DAY]
		if row[LedgerRules.WORLD] != "real" or not GameState.is_integer(day, 1):
			return false
		if (finish > 0 and day != finish) or (finish == 0 and day < available):
			return false
		previous = visit
		previous_day = day
	return true
