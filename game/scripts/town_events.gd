class_name TownEvents
extends RefCounted
## A separate draw from the chaos system. The calendar of the other world stands still.

const PERIOD := 14
const FIRST := 6
const LAST := 12
const NEWS := {
	"feast": ["chairs", 1, "Hochzeit am Fluss", "Ein ganzer Tisch voller Verwandter hat sich nachgemeldet.", "Fest der Glühwürmchen", "Die Elfen stellen beim Festessen noch einen Stuhl für einen späten Gast dazu."],
	"repair": ["chairs", -1, "Reparaturcafé", "Im Gemeindehaus lernt man heute, wackelige Stühle selbst zu reparieren.", "Zauberleim", "Der Alchemist flickt heute lose Stuhlbeine mit einem Tropfen Harz."],
	"boards": ["tables", 1, "Spieleabend", "Der Schachverein hat mehr Anmeldungen als Spieltische.", "Turnier der Runen", "Die Runenspieler brauchen Platz für eine weitere Partie."],
	"rain": ["tables", -1, "Platzregen", "Die Cafés räumen ihre Terrassen für heute leer.", "Sturm über den Zinnen", "Die Tavernenwirte verzichten heute auf Tische im Freien."],
	"journey": ["chests", 1, "Umzugstag", "Die ersten Familien ziehen in die neuen Häuser am Hang.", "Die Karawane bricht auf", "Ein Händler sucht noch eine Truhe für seine Kristalle."],
	"delay": ["chests", -1, "Zugausfall", "Die Reisenden verschieben den Kauf ihres Gepäcks.", "Nebel am Hafen", "Die Fährleute legen heute nicht ab. Das Gepäck kann warten."]
}
const GOODS := {"chairs": "Stühlen", "tables": "Tischen", "chests": "Truhen"}


static func draw(event_seed: int, world: String, day: int) -> String:
	var rng := RandomNumberGenerator.new()
	@warning_ignore("integer_division")
	var block := (day - 1) / PERIOD
	rng.seed = hash(["town", event_seed, world, block])
	if posmod(day - 1, PERIOD) + 1 != rng.randi_range(FIRST, LAST):
		return ""
	return NEWS.keys()[rng.randi_range(0, NEWS.size() - 1)]


static func today(state: GameState, world: String) -> String:
	return draw(state.data.event_seed, world, state.data.worlds[world].day)


static func title(id: String, world: String) -> String:
	return NEWS[id][2 if world == "real" else 4]


static func headline(id: String, world: String) -> String:
	var row: Array = NEWS[id]
	return "%s   ·   %s Nachfrage nach %s" % [title(id, world), "Mehr" if row[1] > 0 else "Weniger", GOODS[row[0]]]


static func description(id: String, world: String) -> String:
	return NEWS[id][3 if world == "real" else 5]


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
		return "Dein Laden blieb geschlossen. Das Ereignis hatte keine Auswirkung."
	if slot == 0:
		return "Deine Auslage war davon nicht betroffen."
	return "Platz %d hatte dadurch einen Interessenten %s." % [slot, "mehr" if NEWS[id][1] > 0 else "weniger"]
