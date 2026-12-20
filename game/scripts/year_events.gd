class_name YearEvents
extends RefCounted
## Once per adventure. A project belongs to one local calendar and takes
## two distinct visits. Its first choice identifies the partner workshop.

const SPAN := 7
const IDS := {"real": ["hall", "jubilee", "flood", "home"], "fantasy": ["spirits", "royal", "dragon", "stars"]}
const DAYS := {"real": [43, 134, 225, 330], "fantasy": [57, 148, 239, 344]}
const EVENTS := {
	"hall": {
		"title": "Das alte Rathaus öffnet wieder", "material": "pine",
		"intro": "Beim Abschleifen der Türen fällt ein Zettel aus dem Rahmen. Darauf steht die Nummer einer Kinderbank. Im Saal warten zwei Tischlereien auf dich.",
		"paths": [
			{
				"caption": "Die Kinderbank freilegen",
				"task": "Frank findet eine niedrige Bank hinter der Rednertribüne. Mehrere Schichten Lack verdecken eine eingeschnitzte Schwalbe.",
				"action": "Lack abtragen",
				"work": "Ihr legt mit den Ziehklingen Feder für Feder frei. Bei der Eröffnung erkennt der Bürgermeister seinen alten Platz.",
				"give": "Eine Sitzleiste stiften",
				"gift": "Frank passt die Leiste ein. Auf der Bank ist jetzt Platz für drei. Ein Kind zeigt auf die Schwalbe und pfeift.",
				"later": "Vom Rathaus hat Frank die Maße der Bank mitgebracht. Sie passen genau auf den Festwagen."
			},
			{
				"caption": "Die Fensternische öffnen",
				"task": "Isabel löst den Vorhang vor einem vergessenen Fenster. Zwischen der Wand und einer Kinderbank liegt ein versiegelter Umschlag.",
				"action": "Die Fensterläden lösen",
				"work": "Ihr hebt die Läden aus den Angeln. Die erste Sonne trifft auf das Siegel mit der Schwalbe.",
				"give": "Eine Fensterbank stiften",
				"gift": "Auf dem neuen Brett richtet Isabel eine kleine Ausstellung ein. Die erste Leihgabe ist ein Brief aus deiner Werkstatt.",
				"later": "Durch das freigelegte Rathausfenster fällt Licht auf die alten Stadtaufnahmen. Isabel hat eine davon für dich aufgehoben."
			}
		]
	},
	"jubilee": {
		"title": "Das große Stadtjubiläum", "material": "real_iron_nails",
		"intro": "Ein hölzernes Modell der Stadt soll den Umzug anführen. Auf den alten Fotos am Straßenrand fehlt ausgerechnet die Gasse mit Omas Laden.",
		"paths": [
			{
				"caption": "Den Werkstattwagen bauen",
				"task": "Frank braucht einen Platz für eine winzige Hobelbank. Beim ersten Probelauf klappert die ganze Altstadt.",
				"action": "Den Wagen ausrichten",
				"work": "Ihr setzt die kleinen Häuser auf Filz. Beim Umzug hört man nur noch das Ticken der Rathaussuhr.",
				"give": "Die Dächer befestigen",
				"gift": "Frank nagelt die Häuser fest. Als der Wagen über das Pflaster rumpelt, winkt ein hölzerner Kuckuck aus dem Turm.",
				"later": "Die Umzugsräder tragen jetzt einen Handwagen. Frank stellt ihn für die Bergung bereit."
			},
			{
				"caption": "Die Bilder ergänzen",
				"task": "Isabel hat die fehlende Gasse entdeckt. Ein alter Abzug klebt auf der Rückseite eines Familienfotos.",
				"action": "Die Fotos ablösen",
				"work": "Mit ruhigen Händen trennt ihr die Bilder. Omas Werkstattschild kommt zum Vorschein. Bald drängen sich die Leute vor der Aufnahme.",
				"give": "Eine Bilderwand bauen",
				"gift": "Isabel befestigt drehbare Rahmen. Von beiden Seiten sieht man dieselbe Straße, einmal heute und einmal vor fünfzig Jahren.",
				"later": "Dank Isabels Bilderwand erkennt ihr auf einem alten Foto den höher gelegenen Seiteneingang zum Archiv."
			}
		]
	},
	"flood": {
		"title": "Das Jahrhunderthochwasser", "material": "pine",
		"intro": "Nach drei Tagen Regen steht der Uferweg unter Wasser. Vom trockenen Rathausplatz aus teilt die Feuerwehr die Helfer ein. Oben auf den Stufen stapeln sich nasse Kisten.",
		"paths": [
			{
				"caption": "Die Bänke sichern",
				"task": "Frank hat alle Möbel ins obere Stockwerk bringen lassen. Nun müssen die feuchten Füße der Kinderbank trocknen.",
				"action": "Die Möbel aufbocken",
				"work": "Ihr sortiert die Bänke nach Größe und hebt sie auf Böcke. Unter einem Fuß kommt die Marke eurer Tischlerei zum Vorschein.",
				"give": "Trockenleisten zusägen",
				"gift": "Aus deinem Holz entstehen Abstandshalter. Am nächsten Morgen hat sich keine einzige Sitzfläche verzogen.",
				"later": "Frank bringt die gerettete Kinderbank ins Heim. Fast alle Kerben sind noch zu sehen."
			},
			{
				"caption": "Das Archiv retten",
				"task": "Isabel bittet dich an die trockene Übergabestelle. Die alten Mappen müssen aus den feuchten Kisten, bevor die Blätter zusammenkleben.",
				"action": "Die Blätter auslegen",
				"work": "In der Turnhalle breitet ihr die Unterlagen auf Tischen aus. Zwischen zwei Seiten findet sich ein Durchschlag.",
				"give": "Ein Trockengestell stiften",
				"gift": "Ihr spannt Schnüre um das neue Gestell. Über Nacht trocknen die Baupläne wie Wäsche im Wind.",
				"later": "Die alten Briefe aus dem Archiv sind trocken. Isabel bringt eine Schachtel davon zur Weihnachtsfeier."
			}
		]
	},
	"home": {
		"title": "Weihnachten für das Kinderheim", "material": "linen",
		"intro": "Im Kinderheim soll jedes Kind einen eigenen Platz am Weihnachtsabend finden. Am Fenster hängt ein schiefer Papierstern. Darauf steht der Name deiner Oma.",
		"paths": [
			{
				"caption": "Eine Sternenwerkstatt einrichten",
				"task": "Frank hat Holzreste aufgehoben. Eine kleine Besucherin möchte eine Schwalbe sägen, die man in den Baum hängen kann.",
				"action": "Mit den Kindern schnitzen",
				"work": "Ein ganzer Schwarm zieht in den Tannenbaum ein. Auf einem Flügel steht mit Bleistift ein Dankeschön an dich.",
				"give": "Stoffbänder beisteuern",
				"gift": "Aus Leinen reißt ihr Aufhänger und lange Schneeschleifen. Der kleinste Holzvogel bekommt die längste Schleife.",
				"later": "Noch im Frühjahr hängen die Schwalben über der Werkbank des Kinderheims."
			},
			{
				"caption": "Eine Lesenacht vorbereiten",
				"task": "Isabel ordnet Kissen um die alte Bank. In einem Märchenbuch liegt ein Umschlag mit einem vertrauten Siegel.",
				"action": "Den Kindern vorlesen",
				"work": "Als du das Buch zuklappst, erzählen die Kinder die Geschichte einfach weiter. Aus dem Saal wird ein Wald voller Türen.",
				"give": "Einen Vorhang nähen",
				"gift": "Isabel näht eine kleine Bühne. Als der Vorhang aufgeht, huscht der Schatten einer Schwalbe über die Wand.",
				"later": "Der letzte Freitag im Monat gehört seither den Geschichten auf der Kinderbank."
			}
		]
	},
	"spirits": {
		"title": "Die Rückkehr der Waldgeister", "material": "spruce",
		"intro": "Zum ersten Mal seit dreißig Frühlingen stehen leuchtende Hufspuren vor der Stadt. Sie führen zu einer riesigen Wurzel. Dahinter warten die kleinsten Waldgeister.",
		"paths": [
			{
				"caption": "Eine Wurzeltreppe zimmern",
				"task": "Brina hat ein Kitz mit Zweigen im Geweih entdeckt. Die unterste Stufe ist selbst für einen Zwerg zu hoch.",
				"action": "Die Stufen anpassen",
				"work": "Ihr schiebt die Stufen näher zusammen. Ein Kitz setzt vorsichtig den ersten Huf darauf und der Wald leuchtet auf.",
				"give": "Ein Trittbrett stiften",
				"gift": "Das frische Holz duftet nach Harz. Kaum liegt das Brett, hüpft eine ganze Herde darüber.",
				"later": "Die Waldgeister benutzen Brinas Treppe, um einen Platz am Tisch der Königin zu ergattern."
			},
			{
				"caption": "Den alten Pfad beleuchten",
				"task": "Silvan hält eine Laterne hoch. Im Licht tauchen winzige Pfade im Moos auf. Welcher führt zu den jüngsten Tieren?",
				"action": "Mit der Laterne vorausgehen",
				"work": "Ihr geht langsam von Wurzel zu Wurzel. Als ihr euch umdreht, folgt euch eine lange Reihe tanzender Lichter.",
				"give": "Laternenpfähle setzen",
				"gift": "Silvan bindet Leuchten an die Pfähle. Auf jedem Pfosten wächst über Nacht ein neuer Zweig.",
				"later": "Silvans Weglichter führen die Kutsche der Königin durch den Wald bis vor die Werkstätten."
			}
		]
	},
	"royal": {
		"title": "Besuch der königlichen Familie", "material": "fantasy_iron_nails",
		"intro": "Die Königin hat den Thronsaal verlassen. Sie möchte mit den Lehrlingen essen. Ihre Eskorte sucht verzweifelt nach einer Tafel, an die alle passen.",
		"paths": [
			{
				"caption": "Die lange Tafel decken",
				"task": "Brina stellt die Tische der Zünfte zusammen. Zwischen dem höchsten und dem niedrigsten fehlt eine gute Handbreit.",
				"action": "Die Beine unterfüttern",
				"work": "Die Königin reicht Brina den ersten Teller. Als niemand mehr weiß, wo das Kopfende ist, erklärt sie die Tafel für perfekt.",
				"give": "Die Tische verbinden",
				"gift": "Aus vielen Brettern entsteht eine einzige lange Tafel. Auf ihrem Ende hinterlassen die Lehrlinge ihre Zeichen.",
				"later": "Die Lehrlinge der königlichen Tafel kommen wieder zusammen. Diesmal bringen sie Werkzeug für den Drachen mit."
			},
			{
				"caption": "Den Thron zerlegen",
				"task": "Silvan schlägt vor, den schweren Reisethron in mehrere Hocker zu verwandeln. Die Königin leiht ihm lächelnd ihren Schraubenschlüssel.",
				"action": "Die Polster teilen",
				"work": "Ihr löst die Kissen aus dem Rahmen. Die Königin sitzt auf dem kleinsten Hocker und lässt sich von den Lehrlingen Geschichten erzählen.",
				"give": "Klappfüße befestigen",
				"gift": "Beim Aufbruch verstauen die Wachen zwölf Hocker in einer einzigen Kiste. Der Hof möchte den Bauplan mitnehmen.",
				"later": "Ein königlicher Klapphocker steht am Ofen. Darauf liegt ein Brief mit dem Siegel des Hofes, der den Drachen unter Schutz stellt."
			}
		]
	},
	"dragon": {
		"title": "Die Ankunft eines Drachen", "material": "spruce",
		"intro": "Beim ersten Licht liegt ein kupferroter Drache um den alten Brennofen. Er faucht jedes Mal, wenn jemand den Ofen anheizen will. Unter seinem Flügel zittert etwas.",
		"paths": [
			{
				"caption": "Ein Nest bauen",
				"task": "Brina entdeckt ein Ei. Zwischen den Steinen des kalten Ofens findet es keinen Halt. Der Drache beobachtet jeden deiner Handgriffe.",
				"action": "Die Mulde auspolstern",
				"work": "Ihr legt das Ei auf weiche Hobelspäne. Beim ersten Knacken rückt der Drache ganz vorsichtig näher.",
				"give": "Einen Nestrand zimmern",
				"gift": "Das Ei liegt sicher im neuen Rahmen. Eine winzige goldene Klaue bricht durch die Schale.",
				"later": "Ein junger Drache folgt Brina zur Sternwarte. Auf ihrem Handschuh knistert ein Funke."
			},
			{
				"caption": "Mit dem Drachen sprechen",
				"task": "Silvan zeigt auf die Kratzspuren am Ofen. Sie wiederholen sich wie Noten. Vielleicht singt der Drache seinem Jungen ein Lied.",
				"action": "Den Rhythmus klopfen",
				"work": "Auf drei leise Schläge antwortet ein hoher Ton aus dem Ei. Der große Drache schließt zum ersten Mal die Augen.",
				"give": "Ein Klangbrett bauen",
				"gift": "Silvan streicht über das Holz und der Ofen summt. Mutter und Junges antworten im selben Ton.",
				"later": "Aus der Ferne hört ihr die Melodie vom Brennofen. Silvan stimmt die Glocken der Sternwarte danach."
			}
		]
	},
	"stars": {
		"title": "Die Nacht der tausend Sterne", "material": "wool",
		"intro": "Alle hundert Jahre steht der Himmel der anderen Welt für eine Nacht offen. In der Sternwarte drehen sich die Fernrohre von selbst. Unten im Tal warten die Menschen im Schnee.",
		"paths": [
			{
				"caption": "Den Himmel ins Tal holen",
				"task": "Brina möchte das Licht mit einem Spiegel in den Hof der Bergwacht lenken. Die Leute im Tal sollen den Sternenregen sehen können.",
				"action": "Den Spiegel ausrichten",
				"work": "Die ersten Lichtpunkte huschen über das Pflaster. Ein Kind hält beide Hände auf und fängt einen Stern.",
				"give": "Den Spiegelrahmen polstern",
				"gift": "Der Spiegel steht trotz des Windes still. Auf den verschneiten Dächern zieht ein goldener Komet vorbei.",
				"later": "In der Bergwacht hängt nun eine Karte der Sterne, gezeichnet von den Kindern im Tal."
			},
			{
				"caption": "Die Sternenuhr stellen",
				"task": "Silvans Sternenuhr hat einen Zeiger zu viel. Er zeigt auf eine Stelle, an der gestern noch kein Stern stand.",
				"action": "Die Zahnräder zählen",
				"work": "Ihr stellt das Werk nach Gehör. Als die Glocke schlägt, zeichnet der zusätzliche Zeiger die Umrisse einer Schwalbe.",
				"give": "Die Glocken dämpfen",
				"gift": "In der Stille hört ihr ein leises Klopfen aus der Uhr. Genau im Takt leuchtet ein neuer Stern auf.",
				"later": "Seither trägt ein kleiner Stern in Silvans Verzeichnis den Namen deiner Werkstatt."
			}
		]
	}
}


static func initial() -> Dictionary:
	return {"real": {}, "fantasy": {}}


static func image_path(world: String, index: int) -> String:
	return "res://assets/jahr-%s-%d.png" % [world, index]


static func active(world: String, day: int) -> String:
	for i in DAYS[world].size():
		var first: int = DAYS[world][i]
		if day >= first and day < first + SPAN:
			return IDS[world][i]
	return ""


static func last_day(world: String, id: String) -> int:
	return DAYS[world][IDS[world].find(id)] + SPAN - 1


static func status(state: GameState, world: String, id: String) -> String:
	var day: int = state.data.worlds[world].day
	var first: int = DAYS[world][IDS[world].find(id)]
	var entry: Dictionary = state.data.year[world].get(id, {})
	if day < first:
		return "upcoming"
	if entry.get("finish", 0) > 0:
		return "done"
	if day >= first + SPAN:
		return "missed"
	if entry.is_empty():
		return "start" if day < first + SPAN - 1 else "late"
	return "waiting" if day == entry.start else "finish"


static func start(state: GameState, world: String, id: String, path: int) -> bool:
	if path not in [0, 1] or id not in IDS[world] or status(state, world, id) != "start":
		return false
	state.data.year[world][id] = {"start": state.data.worlds[world].day, "path": path, "finish": 0, "help": ""}
	return true


static func finish(state: GameState, world: String, id: String, help: String) -> bool:
	if help not in ["work", "gift"] or id not in IDS[world] or status(state, world, id) != "finish":
		return false
	var record: Dictionary = state.data.year[world][id]
	if help == "gift":
		var stock: Dictionary = state.data.inventory.materials
		var material: String = EVENTS[id].material
		if stock.get(material, 0) < 1:
			return false
		stock[material] -= 1
		if stock[material] == 0:
			stock.erase(material)
	record.finish = state.data.worlds[world].day
	record.help = help
	return true


static func partner(world: String, record: Dictionary) -> String:
	return RivalRules.PEOPLE[world][record.path].name


static func outcome(id: String, record: Dictionary) -> String:
	var path: Dictionary = EVENTS[id].paths[record.path]
	return path[record.help] if record.finish else path.task


static func echo(state: GameState, world: String, index: int) -> String:
	if index < 1:
		return ""
	var id: String = IDS[world][index - 1]
	var last: Dictionary = state.data.year[world].get(id, {})
	return EVENTS[id].paths[last.path].later if last.get("finish", 0) else ""


static func _report(records: Dictionary, world: String, day: int) -> Dictionary:
	var id := active(world, day)
	if not records.has(id):
		return {}
	if records[id].start == day:
		return {"id": id, "stage": "start"}
	if records[id].finish == day:
		return {"id": id, "stage": "finish"}
	return {}


static func close_day(pending: GameState, world: String) -> Dictionary:
	var local: Dictionary = pending.data.worlds[world]
	var records: Dictionary = pending.data.year[world]
	var report := _report(records, world, local.day)
	if report.get("stage") == "finish":
		var record: Dictionary = records[report.id]
		# Later discounts may change. Today's customers saw the old relationship.
		RivalRules.change_relation(local.rivals, record.path, 2 if record.help == "gift" else 1)
	return report


static func validate(data: Dictionary) -> String:
	var year: Variant = data.get("year")
	if not year is Dictionary or year.size() != 2:
		return "Die Jahreschronik fehlt."
	for world in IDS:
		if not year.get(world) is Dictionary:
			return "Die Chronik dieser Stadt fehlt."
		var today: int = data.worlds[world].day
		for id in year[world]:
			var record: Variant = year[world][id]
			if id not in IDS[world] or not record is Dictionary or record.size() != 4 \
					or not GameState.is_integer(record.get("path")) or record.path > 1 \
					or not GameState.is_integer(record.get("start"), 1) or not GameState.is_integer(record.get("finish")):
				return "Ein Projekt der Jahreschronik ist ungültig."
			if active(world, record.start) != id or record.start >= today or record.start >= last_day(world, id):
				return "Der Beginn passt nicht zur Veranstaltungswoche."
			if record.finish == 0:
				if not record.get("help") is String or record.help != "":
					return "Die Hilfe für dieses Projekt steht noch aus."
			elif record.get("help") not in ["work", "gift"] or record.finish <= record.start \
					or record.finish > last_day(world, id) or record.finish >= today:
				return "Der Abschluss des Projekts ist ungültig."
	return ""


## Only call after validating the ledger, including unique days per world.
static func valid_visits(data: Dictionary) -> bool:
	var expected := {}
	for world in IDS:
		for record in data.year[world].values():
			expected["%s/%d" % [world, record.start]] = true
			if record.finish:
				expected["%s/%d" % [world, record.finish]] = true
	var last: Dictionary = data.last_summary
	if last.is_empty():
		return expected.is_empty()
	var actual := _report(data.year[last.world_id], last.world_id, last.day)
	if not last.get("highlight", {}) is Dictionary or last.get("highlight", {}) != actual or (actual.is_empty() and last.has("highlight")):
		return false
	if not expected.is_empty():
		for row in data.ledger.entries:
			expected.erase("%s/%d" % [row[LedgerRules.WORLD], row[LedgerRules.DAY]])
			if expected.is_empty():
				break
	return expected.is_empty()
