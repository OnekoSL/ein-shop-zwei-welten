class_name FestivalRules
extends RefCounted
## Fourth local market of each season. No fee, stall or sale is implied.
const DAYS := [28, 119, 210, 301]
const NAMES := {
	"real": ["Frühlingsmesse", "Handwerkertage", "Erntedankfest", "Weihnachtsmarkt"],
	"fantasy": ["Kirschblütenfest", "Fest der Elemente", "Drachenmondfest", "Sternenlichtfest"]
}
const THEMES := [
	["Ein Platz unter Blüten", ["kitchen_chair", "padded_chair", "rocking_chair"]],
	["Ein Tisch für Ideen", ["side_table", "desk"]],
	["Schätze aufbewahren", ["wooden_chest", "bookshelf"]],
	["Ein warmer Rückzugsort", ["padded_chair", "rocking_chair", "canopy_bed"]]
]
const PICKS := {"real": ["beech", "oak", "ebony", "velvet"], "fantasy": ["moonwood", "ironwood", "dragonwood", "fairy_silk"]}
const PLANS := ["desk", "bookshelf", "canopy_bed", "rocking_chair"]
const JURY := [
	"Die Jury stellt dein Stück unter den Blütenbogen. Auf dem Heimweg siehst du die Kinder im Dorf schon seine Verzierungen nachzeichnen.",
	"Die Lehrlinge scharen sich um deine Arbeit. Selbst die alten Meister gehen in die Hocke, um die Verbindungen von unten zu betrachten.",
	"Zum Abschluss legt die Marktmeisterin eine goldene Ähre auf dein Werk. „Den Namen dieser Werkstatt merke ich mir.“",
	"Die letzte Laterne ist längst angezündet. Vor deinem Stück bleiben die Leute noch immer stehen."
]


static func initial() -> Dictionary:
	return {"entries": {}, "display": ""}


static func scheduled(day: int) -> int:
	if not WeeklyMarket.is_open(day):
		return -1
	var index := Seasons.index(day)
	var offset := posmod(day - 1, Seasons.YEAR) + 1
	return index if offset <= DAYS[index] and offset > DAYS[index] - 7 else -1


static func upcoming(state: GameState, world: String) -> int:
	var day: int = state.data.worlds[world].day
	for target in range(day + posmod(-day, 7), day + 15, 7):
		if not state.data.inheritance.is_empty() and target >= InheritanceRules.DUE_DAY:
			break
		if scheduled(target) >= 0:
			return target
	return 0


static func banner(world: String, index: int) -> String:
	return "res://assets/fest-%s-%d.png" % [world, index]


static func tip(world: String, index: int) -> String:
	var recipes: Array[String] = []
	for id in THEMES[index][1]:
		recipes.append(GameCatalog.name_for(id))
	return " · ".join(recipes) + "   /   Besonders gefragt ist " + GameCatalog.name_for(PICKS[world][index]) + "."


static func eligible(state: GameState, id: String) -> bool:
	if not id in state.data.inventory.prototype_ids:
		return false
	# Both inherited chairs are the only pieces the heir did not make.
	return state.data.inheritance.is_empty() or state.data.prototypes[id].created_order > 2


static func award(recipes: Array, index: int) -> String:
	for i in PLANS.size():
		var id: String = PLANS[(index + i) % PLANS.size()]
		if not id in recipes:
			return id
	return ""


static func scores(world: String, day: int, piece: Dictionary, event_seed: int) -> Dictionary:
	var index := scheduled(day)
	var origins := {}
	var best := 0
	for material in piece.material_ids:
		var item := GameCatalog.material(material)
		origins[item.world] = true
		best = maxi(best, item.quality)
	var quality := clampi(roundi(piece.quality), 0, 40)
	var material_points := (10 if PICKS[world][index] in piece.material_ids else 0) + mini(10, best / 3)
	var idea := (10 if TradeRules.is_unique(piece) else 0) + (10 if origins.size() > 1 else 0)
	var theme := 20 if piece.recipe_id in THEMES[index][1] else 0
	var total := quality + material_points + idea + theme
	var participants := []
	var rank := 1
	for i in 2:
		var points := 43 + index * 3 + i * 11 + posmod(hash("fest-%s-%s-%s-%s" % [event_seed, world, day, i]), 7)
		participants.append({"name": RivalRules.PEOPLE[world][i].name, "points": points, "recipe": THEMES[index][1][i]})
		if points > total:
			rank += 1
	return {"quality": quality, "materials": material_points, "idea": idea, "theme": theme,
		"total": total, "rivals": participants, "rank": rank}


static func submit(state: GameState, world: String, id: String) -> bool:
	var local: Dictionary = state.data.worlds[world]
	var index := scheduled(local.day)
	var key := str(local.day)
	if index < 0 or local.festival.entries.has(key) or not eligible(state, id):
		return false
	var piece: Dictionary = state.data.prototypes[id]
	var score := scores(world, local.day, piece, state.data.event_seed)
	var plan := ""
	if score.rank == 1:
		plan = award(state.data.recipes, index)
		if not plan.is_empty():
			state.data.recipes.append(plan)
		local.festival.display = key
	local.festival.entries[key] = {"visit": state.data.ledger.entries.size(), "recipe_id": piece.recipe_id,
		"material_ids": piece.material_ids.duplicate(), "quality": piece.quality, "rank": score.rank, "plan": plan}
	return true


static func podium(entry: Dictionary) -> String:
	var text := "%s · Platz %d" % [GameCatalog.name_for(entry.recipe_id), entry.rank]
	if entry.rank == 1:
		text += " · Pokal"
	if not entry.plan.is_empty():
		text += " und Bauplan für " + GameCatalog.name_for(entry.plan)
	return text


static func display(state: GameState, world: String, key: String) -> bool:
	var festival: Dictionary = state.data.worlds[world].festival
	if key == festival.display or (not key.is_empty() and festival.entries.get(key, {}).get("rank") != 1):
		return false
	festival.display = key
	return true


static func validate(local: Dictionary, world: String, data: Dictionary) -> String:
	var box: Variant = local.get("festival")
	if not box is Dictionary or box.size() != 2 or not box.get("entries") is Dictionary or not box.get("display") is String:
		return "Die Festchronik fehlt."
	if box.entries.is_empty() and box.display.is_empty():
		return ""
	if not data.get("ledger") is Dictionary or not data.ledger.get("entries") is Array:
		return "Das Geschäftsbuch zur Festchronik fehlt."
	var visits: Array = data.ledger.entries
	for key in box.entries:
		var entry: Variant = box.entries[key]
		if not key is String or str(int(key)) != key or int(key) >= local.day or scheduled(int(key)) < 0 \
				or not entry is Dictionary or entry.size() != 6 or not GameState.is_integer(entry.get("visit")) or entry.visit >= visits.size():
			return "Dieses Fest wurde nicht besucht."
		var row: Variant = visits[entry.visit]
		if not row is Array or row.size() < LedgerRules.WIDTH or row[LedgerRules.PLACE] != "weekly" \
				or row[LedgerRules.WORLD] != world or row[LedgerRules.DAY] != int(key):
			return "Der Marktbesuch zum Wettbewerb fehlt."
		if not entry.get("recipe_id") in data.recipes or not entry.get("material_ids") is Array \
				or not GameCatalog.materials_match(entry.recipe_id, entry.material_ids) or not entry.get("plan") is String \
				or not (entry.get("quality") is int or entry.get("quality") is float) or not is_finite(entry.quality) \
				or entry.quality < 0 or entry.quality > GameState.MAX_VALUE:
			return "Das Wettbewerbsstück ist ungültig."
		for material in entry.material_ids:
			if not material is String:
				return "Ein Festmaterial ist ungültig."
		if scores(world, int(key), entry, data.event_seed).rank != entry.get("rank") or (not entry.plan.is_empty() \
				and (entry.rank != 1 or not entry.plan in PLANS or not entry.plan in data.recipes)):
			return "Die Platzierung oder der Festpreis ist ungültig."
	if not box.display.is_empty() and box.entries.get(box.display, {}).get("rank") != 1:
		return "Dieser Pokal wurde nicht gewonnen."
	return ""
