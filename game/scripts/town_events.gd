class_name TownEvents
extends RefCounted
## A separate draw from the chaos system. The calendar of the other world stands still.

const PERIOD := 14
const FIRST := 6
const LAST := 12
const SEASONS_ENABLED := true
const ORIGINAL := ["feast", "repair", "boards", "rain", "journey", "delay"]
const BY_SEASON := [
	["feast", "journey", "blossom", "repair", "rain", "mud"],
	["tourists", "summer_market", "journey", "fire", "rain", "delay"],
	["harvest", "caravan", "boards", "shortage", "repair", "delay"],
	["gifts", "hearth", "boards", "snow", "ice", "repair"]
]
const SURCHARGE := {"fire": 10, "shortage": 10, "snow": 5}
const NEWS := {
	"feast": ["chairs", 1, "Hochzeit am Fluss", "Ein ganzer Tisch voller Verwandter hat sich nachgemeldet.", "Fest der Glühwürmchen", "Die Elfen stellen beim Festessen noch einen Stuhl für einen späten Gast dazu."],
	"repair": ["chairs", -1, "Reparaturcafé", "Im Gemeindehaus lernt man heute, wackelige Stühle selbst zu reparieren.", "Zauberleim", "Der Alchemist flickt heute lose Stuhlbeine mit einem Tropfen Harz."],
	"boards": ["tables", 1, "Spieleabend", "Der Schachverein hat mehr Anmeldungen als Spieltische.", "Turnier der Runen", "Die Runenspieler brauchen Platz für eine weitere Partie."],
	"rain": ["tables", -1, "Platzregen", "Die Cafés räumen ihre Terrassen für heute leer.", "Sturm über den Zinnen", "Die Tavernenwirte verzichten heute auf Tische im Freien."],
	"journey": ["chests", 1, "Umzugstag", "Die ersten Familien ziehen in die neuen Häuser am Hang.", "Die Karawane bricht auf", "Ein Händler sucht noch eine Truhe für seine Kristalle."],
	"delay": ["chests", -1, "Zugausfall", "Die Reisenden verschieben den Kauf ihres Gepäcks.", "Nebel am Hafen", "Die Fährleute legen heute nicht ab. Das Gepäck kann warten."],
	"blossom": ["tables", 1, "Frühlingsfest", "Die Gärtnerei braucht einen Tisch für ihre Setzlinge.", "Blütenzauber", "Eine Elfe sucht einen Tisch für ihren Stand mit duftenden Blütentränken."],
	"mud": ["chests", -1, "Hochwasser", "Der Möbelwagen kommt nicht zum Umzug. Die Familie wartet mit der Truhe.", "Tauwetter im Tal", "Der Pfad zum Pass ist aufgeweicht. Ein Reisender lässt seine Truhe hier."],
	"tourists": ["chairs", 1, "Ferien am Fluss", "Die Pension stellt ein zusätzliches Gedeck zum Frühstück bereit.", "Gäste aus dem Süden", "Ein Wandermagier bleibt über Nacht. Der Wirt sucht noch einen Stuhl."],
	"summer_market": ["tables", 1, "Stadtfest", "Für die Tombola fehlt dem Verein noch ein Tisch.", "Fest der Sonnenwende", "Die Tänzer brauchen einen Platz für ihre Masken und Laternen."],
	"fire": ["chairs", -1, "Waldbrand am Hang", "Der Biergarten bleibt zu. Die Holztransporte müssen einen Umweg nehmen.", "Brand im Feenwald", "Die Waldschenke schließt. Die Fuhrleute weichen auf den Bergpass aus."],
	"harvest": ["tables", 1, "Erntedank", "Zum Mostfest soll ein Tisch für die Apfelkuchen her.", "Fest der ersten Garbe", "Die Bäuerinnen suchen einen Tisch für das große Erntebrot."],
	"caravan": ["chests", 1, "Herbstmesse", "Eine Händlerin braucht eine Truhe für die Heimfahrt.", "Die Seidenkarawane", "Eine Händlerin aus der Wüste sucht eine Truhe für kostbare Stoffe."],
	"shortage": ["tables", -1, "Holzknappheit", "Die Sägerei bekommt weniger Holz. Der Wirt verschiebt den Umbau.", "Leere Holzlager", "Die Flößer stecken fest. Der Tavernenwirt wartet mit dem Anbau."],
	"gifts": ["chests", 1, "Weihnachtsmarkt", "Eine Familie möchte die Geschenke in einer Truhe verstecken.", "Markt der Wintersterne", "Ein Zauberer sucht eine Truhe für seine gläsernen Sterne."],
	"hearth": ["chairs", 1, "Adventslesung", "Die Bibliothek hat mehr Zuhörer als Sitzplätze.", "Märchen am Herdfeuer", "Zur längsten Geschichte des Jahres fehlt ein Platz am Feuer."],
	"snow": ["chests", -1, "Schneesturm", "Lieferwagen kommen kaum durch. Ein Umzug fällt aus.", "Schnee am Drachenpass", "Der Pass ist zugeschneit. Ein Händler verschiebt seine Reise."],
	"ice": ["tables", -1, "Glatteis", "Die Lieferung eines neuen Tisches wäre heute zu riskant.", "Eis auf dem Kanal", "Eine Wirtin wartet, bis der Kahn wieder Möbel bringen kann."]
}
const GOODS := {"chairs": "Stühlen", "tables": "Tischen", "chests": "Wohnmöbeln"}


static func draw(event_seed: int, world: String, day: int, seasonal: bool = SEASONS_ENABLED) -> String:
	var rng := RandomNumberGenerator.new()
	@warning_ignore("integer_division")
	var block := (day - 1) / PERIOD
	rng.seed = hash(["town", event_seed, world, block])
	if posmod(day - 1, PERIOD) + 1 != rng.randi_range(FIRST, LAST):
		return ""
	var pool: Array = BY_SEASON[Seasons.index(day)] if seasonal else ORIGINAL
	return pool[rng.randi_range(0, pool.size() - 1)]


static func today(state: GameState, world: String) -> String:
	return draw(state.data.event_seed, world, state.data.worlds[world].day)


static func title(id: String, world: String) -> String:
	return NEWS[id][2 if world == "real" else 4]


static func headline(id: String, world: String) -> String:
	var row: Array = NEWS[id]
	return "%s   ·   %s Nachfrage nach %s" % [title(id, world), "Mehr" if row[1] > 0 else "Weniger", GOODS[row[0]]]


static func description(id: String, world: String) -> String:
	var story: String = NEWS[id][3 if world == "real" else 5]
	return story + (" " + price_note(id) if id in SURCHARGE else "")


static func price_note(id: String) -> String:
	if not id in SURCHARGE:
		return ""
	return ("Reguläre Rohstoffe" if id == "snow" else "Holz") + " heute +" + str(SURCHARGE[id]) + " %."


## Only regular local suppliers and local repeat production pay this temporary
## markup. Session restores the published prices before handing off to another world.
static func prices(id: String, regular: Dictionary) -> Dictionary:
	var result := regular.duplicate()
	if id in SURCHARGE:
		for key in regular:
			if id == "snow" or GameCatalog.material(key).group == "wood":
				result[key] = (int(regular[key]) * (100 + int(SURCHARGE[id])) + 50) / 100
	return result


## The first matching offer with actual demand gains or loses one interested
## buyer. No sale above budget, no bypass of inspections or production caps.
static func apply(id: String, state: GameState, world: String, demand: Dictionary) -> int:
	if id.is_empty():
		return 0
	var row: Array = NEWS[id]
	var display: Array = state.data.worlds[world].display
	for index in display.size():
		var slot: Variant = display[index]
		if slot == null or demand.get(slot.prototype_id, 0) <= 0:
			continue
		var item: Dictionary = state.data.prototypes[slot.prototype_id]
		if GameCatalog.RECIPES[item.recipe_id].category == row[0]:
			demand[slot.prototype_id] += row[1]
			return index + 1
	return 0


static func outcome(id: String, slot: int, place: String) -> String:
	if place != "shop":
		return "Dein Laden blieb geschlossen. Die geänderte Nachfrage hatte keine Auswirkung."
	if slot == 0:
		return "Deine Auslage war davon nicht betroffen."
	return "Platz %d hatte dadurch einen Interessenten %s." % [slot, "mehr" if NEWS[id][1] > 0 else "weniger"]
