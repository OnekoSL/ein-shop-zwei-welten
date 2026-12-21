class_name FernStory
extends RefCounted
## The two leaves are unique keepsakes in the journal. Both are used once,
## independently of the material provided for a customer's commission.

const PAGES := ["fern_touch", "fern_door", "fern_answer"]
const DOOR := [
	"Ich lege das Ohr an die Eiche. Erst knarrt das Holz. Dann höre ich, ganz dicht an meiner Wange, Omas Stimme.\n\n„Mein Schatz, rückst du noch ein Stück zur Seite? Wir brauchen Platz für zwei.“",
	"Im Mondholz sehe ich Oma auf der Kinderbank sitzen. Sie rückt zur Seite und klopft auf das Kissen neben sich.\n\nIn der Mitte des Kissens bildet sich eine Mulde. Oma lehnt den Kopf an eine Schulter, die ich nicht sehen kann."
]
const ANSWERS := [
	"„Oma?“, rufe ich. „Das lange Ende ist noch da!“\n\nEine Weile passiert gar nichts. Dann höre ich das vertraute Schaben ihrer Schürze am Holz. Sie summt die ersten Takte unseres Liedes. Den Rest singe ich.",
	"„Willkommen“, sage ich und rücke ein Stück zur Seite.\n\nEin kleines Gewicht lässt das Brett unter mir nachgeben. Über das Holz wandern zwei Reihen nasser Fußspuren. Sie enden genau da, wo früher meine Füße in der Luft baumelten."
]
const FAREWELL := [
	"Beim Abschließen summst du euer Lied. Von der Bank kommt die zweite Stimme. Diesmal singt Oma bis zum Ende mit.",
	"Auf der Bank ist jetzt jeden Abend ein Stück neben dir warm. Du erzählst deinem Gast vom Tag in der Werkstatt."
]


static func initial() -> Dictionary:
	return {}


static func _closed(data: Dictionary, world: String) -> bool:
	return not data.inheritance.is_empty() and data.worlds[world].day >= InheritanceRules.DUE_DAY


static func stage(state: GameState, world: String) -> String:
	var data := state.data
	var book: Dictionary = data.journal
	if world not in GameState.WORLDS or not book.pages.has("archive_3") or data.skills.enchant != 1:
		return ""
	if data.magic.fern.has("choice"):
		return "done"
	if not state.ending().is_empty() or _closed(data, world):
		return ""
	if book.has("_fern_touch"):
		return "wait"
	if not book.pages.has("fern_touch"):
		return "touch" if world == "real" else "wait"
	return "answer" if world == "fantasy" or _closed(data, "fantasy") else "wait"


static func _door(state: GameState) -> int:
	return state.data.restoration.jobs.get("door", {}).get("route", -1)


static func prompt(state: GameState, world: String) -> String:
	var data := state.data
	var book: Dictionary = data.journal
	if not book.pages.has("archive_3"):
		if _closed(data, "real"):
			return "Die Spur führte ins Kinderheim. Der Laden in unserer Welt ist schon abgerechnet."
		if data.worlds.real.day > YearEvents.last_day("real", "home"):
			return "Hol die fehlenden Blätter bei einem Besuch in unserer Welt über die Rathausmappe ab. Lies sie nach dem Tagesabschluss."
		return "Eine Kinderbank trägt drei Kerben. Verfolge Omas Spur im Werkstattbuch bis Weihnachten im Kinderheim."
	if data.skills.enchant != 1:
		if _closed(data, "fantasy"):
			return "Das frische Farnblatt bleibt im Brief. Die Fantasybibliothek ist für diese Partie nicht mehr erreichbar."
		return "Lerne in der Fantasybibliothek Verzauberung. Nimm dann beide Farnblätter zur Werkbank in unserer Welt mit."
	match stage(state, world):
		"touch":
			return "Auf der Kinderbank erkennst du die drei Kerben aus dem Foto. Das Farnblatt vom Rathausauftrag ist trocken. Das zweite aus Omas Brief glänzt noch feucht. Was geschieht, wenn sich die beiden berühren?"
		"wait":
			if book.has("_fern_touch"):
				if _closed(data, "fantasy") and data.worlds.real.day == InheritanceRules.DUE_DAY - 1:
					return "Drei kurze Schläge gehen durch die Bank. Für heute hältst du den Klang in Omas Werkstattbuch fest."
				var destination := "morgen wieder in unseren Laden" if _closed(data, "fantasy") else "als Nächstes in den Fantasyladen"
				return "Drei kurze Schläge gehen durch die Bank. Komm %s und öffne „Omas Farnblatt“." % destination
			if not book.pages.has("fern_touch"):
				return "Nimm die beiden Blätter zur Kinderbank in unserer Welt mit." if not _closed(data, "real") else "Die Kinderbank ist in unserer Welt geblieben. Der Laden dort ist bereits abgerechnet."
			return "Im Fantasyladen klopft es unter der Theke. Öffne dort „Omas Farnblatt“ an der Werkbank."
		"answer":
			var sound := "Unter der Theke antworten drei Schläge." if world == "fantasy" else "Drei Schläge klingen im Holz der Bank nach."
			var evidence := [
				"Die Eiche trägt Omas Stimme zu dir. „Mein Schatz, rückst du noch ein Stück zur Seite?“",
				"Im Mondholz siehst du Oma auf der Bank. Neben ihr drückt sich ein zweites Kissen ein."
			]
			var route := _door(state)
			var hint: String = evidence[route] if route >= 0 else "Die Kerben der Bank leuchten auf. Im Licht erkennst du den Umriss einer winzigen Tür."
			return sound + " " + hint + " Ein Platz ist noch frei. Was sagst du?"
		"done":
			return ANSWERS[data.magic.fern.choice]
	return "Das Farnblatt ruht in Omas Werkstattbuch."


## GameSession restricts this action to a shop visit.
static func step(state: GameState, world: String, choice: int) -> bool:
	match stage(state, world):
		"touch":
			if choice != -1:
				return false
			state.data.journal["_fern_touch"] = true
		"answer":
			if choice not in [0, 1]:
				return false
			state.data.magic.fern["choice"] = choice
		_:
			return false
	return true


## Called before the current visit is committed. A late repair can unlock
## the additional memory even after the player has answered.
static func collect(state: GameState, report: Dictionary) -> Array[String]:
	var found: Array[String] = []
	var book: Dictionary = state.data.journal
	if book.erase("_fern_touch"):
		found.append("fern_touch")
	elif book.pages.has("fern_touch"):
		if (report.world_id == "fantasy" or _closed(state.data, "fantasy")) and _door(state) >= 0 and not book.pages.has("fern_door"):
			found.append("fern_door")
		if state.data.magic.fern.has("choice") and not book.pages.has("fern_answer"):
			found.append("fern_answer")
	return found


static func note(state: GameState, id: String) -> String:
	match id:
		"fern_touch":
			return "Das trockene Farnblatt vom alten Auftrag knistert. Ich lege das feuchte Blatt aus Omas Brief daneben. Genau über den drei Kerben berühren sich die Spitzen.\n\nDreimal klopft es im Holz. Unter meiner Handfläche öffnen sich die beiden Blätter wie eine kleine Tür."
		"fern_door":
			return DOOR[_door(state)]
		"fern_answer":
			var pages: Dictionary = state.data.journal.pages
			var intro := ""
			if pages.get("fern_door", pages.fern_answer + 1) > pages.fern_answer:
				intro = "In den drei Kerben der Bank leuchtet der Umriss einer Tür. Ich streiche über den leeren Platz.\n\n"
			return intro + ANSWERS[state.data.magic.fern.choice]
	return ""


static func farewell(state: GameState) -> String:
	return FAREWELL[state.data.magic.fern.choice] if state.data.journal.pages.has("fern_answer") else ""


## Page indexes and referenced rows are checked first in JournalRules.
static func valid(data: Dictionary) -> bool:
	var pages: Dictionary = data.journal.pages
	if data.format_version < 16:
		return not pages.has("fern_touch") and not pages.has("fern_door") and not pages.has("fern_answer")
	if not data.get("magic") is Dictionary or not data.magic.get("fern") is Dictionary:
		return false
	var record: Dictionary = data.magic.fern
	if not pages.has("fern_touch"):
		return not pages.has("fern_door") and not pages.has("fern_answer") and record.is_empty()
	var touch: int = pages.fern_touch
	var entries: Array = data.ledger.entries
	if data.skills.get("enchant") != 1 or pages.get("archive_3", touch) >= touch or entries[touch][LedgerRules.WORLD] != "real":
		return false
	var answered := pages.has("fern_answer")
	if answered:
		if record.size() != 1 or not GameState.is_integer(record.get("choice")) or record.choice > 1 or pages.fern_answer <= touch:
			return false
	elif not record.is_empty():
		return false
	var answer: int = pages.get("fern_answer", -1)
	var door: int = pages.get("restored_door", entries.size())
	var expected := -1
	var real_only := _closed(data, "fantasy")
	# Walk backwards so a later settlement never authorizes an earlier
	# answer in our world. A migrated save can begin with fantasy closed.
	for i in range(entries.size() - 1, touch, -1):
		var row: Variant = entries[i]
		if not row is Array or row.size() < LedgerRules.WIDTH or row[LedgerRules.WORLD] not in GameState.WORLDS:
			return false
		if row[LedgerRules.WORLD] == "fantasy":
			real_only = false
		elif not real_only:
			if i == answer:
				return false
			continue
		if i >= door:
			expected = i
	return pages.get("fern_door", -1) == expected
