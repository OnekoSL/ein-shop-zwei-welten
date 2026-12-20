class_name SpiritGuests
extends RefCounted
## Two conversations per guest. Lumi's memory can interrupt either conversation
## or follow the reunion. Only answered questions are recorded.

const IDS := ["fenja", "borin", "aelira", "lumi"]
const DAYS := [2, 5, 9, 12]
const FIRST := ["share", "ask"]
const SECOND := ["join", "private"]
const SECRET := ["remember", "door"]
const PROFILES := {
	"fenja": {
		"name": "Fenja", "role": "Fuchsmenschin", "fragment": "Rrrái … ssa, ssatá?",
		"question": "Der Stoff an deinem Ärmel! So glatt, dass keine Fuchshaare daran hängen bleiben. Was würdest du einem Fuchs fürs Winterfell empfehlen?",
		"share": ["Von den Stoffen deiner Welt erzählen", "Samt hat also auch einen Strich? Dann weißt du ja, wie man mir über die Ohren streicht.",
			"Mein Bruder hat den Samt gegen den Strich gebürstet. Jetzt sieht das Kissen aus wie er gleich nach dem Aufstehen."],
		"ask": ["Nach ihrem Winterfell fragen", "Im Herbst finde ich mein Fell sogar im Brot. Ein Kissen mit abnehmbarem Bezug wäre ein Anfang.",
			"Ich habe das Kissen mit zwei Knöpfen genäht. Jetzt schüttle ich den Bezug draußen aus. Die Meisen bauen schon Nester daraus!"],
		"again": "Ich will das Schnittmuster mit einem Fuchsschwanz signieren. Machst du mit?",
		"join": ["Eine kleine Pfote dazusetzen", "Da ist noch Platz für deinen Daumen. Einmal ins Stempelkissen, bitte!",
			"Die ganze Gasse näht nach unserem Muster. Die Kleinen erkennen deine Pfote neben meiner."],
		"private": ["Fenja allein unterschreiben lassen", "Dann bekommt der Schwanz eben eine besonders große Quaste.",
			"Meine erste eigene Kollektion trägt einen roten Fuchsschwanz. Du darfst sie als Erstes sehen."]
	},
	"borin": {
		"name": "Borin", "role": "Zwerg", "fragment": "Krrum … takk, takk! Durûn?",
		"question": "Ein blanker Nagel ohne Schmiedemarke? Bei uns hält ein ordentlicher Nagel drei Generationen. Wie prüft ihr eure?",
		"share": ["Den Rostversuch erklären", "Eine Schüssel Salzwasser gegen einen Nagel aus Edelstahl. Die Wette gilt!",
			"Sieben Nächte im Salzbad. Euer Nagel glänzt noch immer. Meiner hat jetzt die Farbe von Großvaters Bart."],
		"ask": ["Nach der Zwergenprobe fragen", "Wir treiben ihn quer ins härteste Holz und ziehen ihn wieder heraus. Gerade muss er bleiben.",
			"Den blanken Nagel habe ich dreimal eingeschlagen. Der ist noch gerade. Mein Hammer braucht einen neuen Stiel."],
		"again": "Der Lehrling will einen Prüfstand bauen. Wie nennen wir ihn?",
		"join": ["„Borins Nagelprobe“ vorschlagen", "Bei meinem Bart, das kommt in großen Buchstaben über die Tür!",
			"Die halbe Zunft steht für Borins Nagelprobe an. Deinen Platz am Schraubstock halte ich frei."],
		"private": ["Die Lehrlinge entscheiden lassen", "Die grinsen schon. Ob ich das morgen bereue?",
			"Jetzt heißt der Prüfstand „Bartbrecher“. Meine Lehrlinge sind mächtig stolz darauf."]
	},
	"aelira": {
		"name": "Aelira", "role": "Elfe", "fragment": "Aél … vaë, silá?",
		"question": "Auf deiner Schürze liegt ein Span, der nach einem fremden Wald riecht. Wo wachsen bei euch die Eichen?",
		"share": ["Vom Weg durch den Eichenwald erzählen", "Du zählst die Kurven am Bach? Ich zähle dort die Nester. Erzähl weiter, ich zeichne mit.",
			"Hier ist mein Plan von deinem Wald. Die Biegung am Bach sieht aus wie ein schlafender Fuchs."],
		"ask": ["Nach der Spur im Holz fragen", "In einem trockenen Sommer stehen die Ringe eng zusammen. Dieser Baum hat fünf solcher Sommer erlebt.",
			"Ich habe fünf schmale Ringe in meinem Wald gefunden. Vielleicht regnet es bei uns zur selben Zeit."],
		"again": "In mein Waldbuch kommt heute die erste Eiche deiner Welt. Was schreibe ich darunter?",
		"join": ["Eine gemeinsame Widmung diktieren", "Für alle, die den Bach einmal mit uns entlanggehen. Ja, so gefällt es mir.",
			"Die Kinder kennen unsere Widmung auswendig. Sie möchten mit uns zum Bach."],
		"private": ["Den Platz für ein Blatt freihalten", "Dann lege ich zwei dünne Bögen Papier dazwischen. So behält es seine Farbe.",
			"Für das erste Eichenblatt habe ich die schönste Seite freigelassen. Wir haben Zeit."]
	},
	"lumi": {
		"name": "Lumi", "role": "Irrlicht", "fragment": "Tili … lí, lí … ting!",
		"question": "Wenn ich an deinem Fenster vorbeischwebe, klingt die Glocke drinnen beinahe wie ein Lied. Kennst du die zweite Stimme?",
		"share": ["Eine Melodie summen", "Genau! Auf dem letzten Ton muss man mit dem Licht wackeln. Wie machst du das bloß ohne Licht?",
			"Deine Melodie ist bis zum Fluss gewandert. Gestern hat sie mir ein Frosch vorgesungen."],
		"ask": ["Lumi vorsingen lassen", "Hör auf die Pause zwischen den beiden Schlägen. Da singe ich. Ganz leise.",
			"Ich habe gestern extra eine lange Pause für dich gelassen. Sogar der Wind war still."],
		"again": "Heute Abend üben die kleinen Irrlichter am Ufer. Wem spielen wir unser Lied vor?",
		"join": ["Das Fenster zur Gasse öffnen", "Ich hole die Kleinen ans Fenster. Gleich wird der ganze Laden funkeln!",
			"Wenn ich abends unser Lied anstimme, öffnen sich alle Fenster in der Gasse."],
		"private": ["Am stillen Ufer zuhören", "Dann setz dich zu mir ins Schilf. Ich leuchte dir den Weg.",
			"Unter dem Steg hat unser Lied ein Echo. Komm nach Ladenschluss wieder ans Ufer."]
	}
}
const MEMORY := {
	"question": "Du bist aber groß geworden! Damals konntest du noch nicht einmal über die Ladentheke schauen.",
	"remember": ["„Warum erinnere ich mich nicht?“", "Du hast die Augen immer fest zugedrückt. Aber deine Finger wussten den Weg. Klopf dreimal von unten gegen die Theke."],
	"door": ["„Warum hat Oma mir nie von dir erzählt?“", "Sie wollte, dass du mich selbst verstehst. Unter der Theke hat sie etwas für dich versteckt. Dort, wo die kleine Tür eingeritzt ist."]
}


static func initial() -> Dictionary:
	var result := {}
	for id in IDS:
		result[id] = {"bond": 0, "log": []}
	return result


static func visitor(day: int) -> String:
	var index := DAYS.find((day - 1) % 14 + 1)
	return IDS[index] if day > 0 and index >= 0 else ""


static func next_day(day: int, id := "") -> int:
	for offset in 14:
		var guest := visitor(day + offset)
		if not guest.is_empty() and (id.is_empty() or guest == id):
			return day + offset
	return 0


static func profile(id: String) -> Dictionary:
	if not id in IDS:
		return {}
	return {"id": id, "name": PROFILES[id].name, "role": PROFILES[id].role}


static func bond(state: GameState, id: String) -> int:
	return state.data.spirits[id].bond if id in IDS else 0


static func adjust_bond(state: GameState, id: String, delta: int) -> void:
	if id in IDS:
		state.data.spirits[id].bond = clampi(bond(state, id) + delta, 0, 3)


static func _open(state: GameState) -> bool:
	return state.ending().is_empty() and (state.data.inheritance.is_empty() \
		or state.data.worlds.fantasy.day < InheritanceRules.DUE_DAY)


static func can_talk(state: GameState, id: String) -> bool:
	return id in IDS and state.data.skills.communication == 1 and _open(state) \
		and visitor(state.data.worlds.fantasy.day) == id


static func spoken_today(state: GameState, id: String) -> bool:
	if not id in IDS:
		return false
	var history: Array = state.data.spirits[id].log
	return not history.is_empty() and history.back().day == state.data.worlds.fantasy.day


static func _reply(id: String, choice: String) -> String:
	return MEMORY[choice][1] if choice in SECRET else PROFILES[id][choice][1]


static func visit(state: GameState, world: String) -> Dictionary:
	if world != "fantasy" or not _open(state):
		return {}
	var id := visitor(state.data.worlds.fantasy.day)
	if id.is_empty():
		return {}
	var person: Dictionary = PROFILES[id]
	var guest := profile(id)
	guest.merge({"status": "fragment", "story": person.fragment, "bond": bond(state, id), "choices": {}, "choice": ""})
	if not can_talk(state, id):
		return guest
	var history: Array = state.data.spirits[id].log
	if spoken_today(state, id):
		guest.status = "answered"
		guest.choice = history.back().choice
		guest.story = _reply(id, guest.choice)
		return guest
	var book: Dictionary = state.data.journal.pages
	var turns := history.filter(func(turn): return not turn.choice in SECRET)
	var options := FIRST
	guest.status = "question"
	if id == "lumi" and book.has("lantern") and not book.has("first_visitor"):
		guest.status = "memory"
		guest.story = MEMORY.question
		options = SECRET
		person = MEMORY
	elif turns.is_empty():
		guest.story = person.question
	elif turns.size() == 1:
		guest.story = person[turns.front().choice][2] + " " + person.again
		options = SECOND
	else:
		guest.status = "reunion"
		guest.story = person[turns.back().choice][2]
		return guest
	for choice in options:
		guest.choices[choice] = person[choice][0]
	return guest


static func answer(state: GameState, world: String, choice: String) -> bool:
	var guest := visit(state, world)
	if not choice in guest.get("choices", {}):
		return false
	var history: Array = state.data.spirits[guest.id].log
	history.append({"day": state.data.worlds.fantasy.day, "choice": choice})
	if choice != "private":
		adjust_bond(state, guest.id, 1)
	return true


static func _summary(id: String, turn: Dictionary) -> Dictionary:
	return {"id": id, "name": PROFILES[id].name, "day": turn.day, "choice": turn.choice, "story": _reply(id, turn.choice)}


static func close_day(state: GameState, world: String) -> Dictionary:
	if world != "fantasy":
		return {}
	var id := visitor(state.data.worlds.fantasy.day)
	return _summary(id, state.data.spirits[id].log.back()) if spoken_today(state, id) else {}


static func valid_report(report: Dictionary, data: Dictionary) -> bool:
	if report.world_id == "fantasy":
		var id := visitor(report.day)
		if not id.is_empty():
			var history: Array = data.spirits[id].log
			if not history.is_empty() and history.back().day == report.day:
				return report.location_id == "shop" and report.get("spirit") is Dictionary \
					and report.spirit == _summary(id, history.back())
	return not report.has("spirit")


static func validate(data: Dictionary) -> String:
	var guests: Variant = data.get("spirits")
	if not guests is Dictionary or guests.size() != IDS.size():
		return "Die Gästeliste der Fantasywelt ist unvollständig."
	var visits := {}
	var secret := -1
	for id in IDS:
		var guest: Variant = guests.get(id)
		if not guest is Dictionary or guest.size() != 2 or not GameState.is_integer(guest.get("bond")) \
				or guest.bond > 3 or not guest.get("log") is Array or guest.log.size() > 3:
			return "Die Angaben zu einem Gast der Fantasywelt sind ungültig."
		if guest.log.is_empty():
			if guest.bond != 0:
				return "Ein Gast kennt dich noch nicht."
			continue
		if data.skills.get("communication") != 1:
			return "Für die Gespräche fehlt die Fähigkeit Kommunikation."
		var last := 0
		var chapter := 0
		var trust := 0
		for turn in guest.log:
			if not turn is Dictionary or turn.size() != 2 or not GameState.is_integer(turn.get("day"), last + 1) \
					or turn.day >= data.worlds.fantasy.day or visitor(turn.day) != id:
				return "Ein Gespräch passt nicht zum Besuchstag."
			last = turn.day
			visits[last] = true
			if turn.get("choice") in SECRET and id == "lumi" and secret < 0:
				secret = last
			elif (chapter == 0 and turn.get("choice") in FIRST) or (chapter == 1 and turn.get("choice") in SECOND):
				chapter += 1
			else:
				return "Die Antworten an einen Gast passen nicht zusammen."
			if turn.choice != "private":
				trust += 1
		# CustomOrders replays delivery and deadline changes for its own guests.
		var orders: Variant = data.worlds.fantasy.get("custom")
		if orders is Dictionary and not orders.has(id) and guest.bond != trust:
			return "Die Bindung passt nicht zu den bisherigen Gesprächen."
	if not data.get("journal") is Dictionary or not data.journal.get("pages") is Dictionary \
			or not data.get("ledger") is Dictionary or not data.ledger.get("entries") is Array:
		return "Das Buch zu den Besuchen fehlt."
	var page: Variant = data.journal.pages.get("first_visitor")
	if (secret >= 0) != data.journal.pages.has("first_visitor"):
		return "Lumis Erinnerung und die Seite im Werkstattbuch passen nicht zusammen."
	if visits.is_empty():
		return ""
	var rows: Array = data.ledger.entries
	var lamp: Variant = data.journal.pages.get("lantern", rows.size())
	if not GameState.is_integer(lamp):
		return "Der Tag der Reparatur fehlt."
	for index in rows.size():
		var row: Variant = rows[index]
		if not row is Array or row.size() < LedgerRules.WIDTH or not GameState.is_integer(row[LedgerRules.DAY], 1):
			return "Der Besuch eines Gastes ist unvollständig."
		if row[LedgerRules.WORLD] != "fantasy" or row[LedgerRules.PLACE] != "shop":
			continue
		var day: int = row[LedgerRules.DAY]
		if not visits.erase(day):
			continue
		if day == secret and page != index:
			return "Lumis Erinnerung gehört zu einem anderen Tag."
		if visitor(day) == "lumi" and index > lamp and (secret < 0 or secret > day):
			return "Nach der Reparatur erkennt Lumi dich zuerst wieder."
		if visits.is_empty():
			break
	return "" if visits.is_empty() else "Zu einem Gespräch fehlt der Besuch im Laden."
