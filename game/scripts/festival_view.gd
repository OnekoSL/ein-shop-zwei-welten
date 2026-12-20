class_name FestivalView
extends RefCounted

const COLORS := [Color("c34256"), Color("1f7474"), Color("a13e20"), Color("544786")]


static func fair(view: TradeView) -> void:
	var world := view.world_id
	var local: Dictionary = view.state.data.worlds[world]
	var index := FestivalRules.scheduled(local.day)
	var frame := MarketCalendar.banner(view._body, world, 180, index)
	frame.name = "FestivalArt"
	var title := UiHelpers.label(view._body, "%s   /   %s" % [FestivalRules.NAMES[world][index], FestivalRules.THEMES[index][0]], 24)
	title.add_theme_color_override("font_color", COLORS[index])
	var result: Dictionary = local.festival.entries.get(str(local.day), {})
	if not result.is_empty():
		_results(view, result, index)
		return
	UiHelpers.label(view._body, FestivalRules.tip(world, index), 19)
	var card := view._card("Ein Möbel für die Jury")
	UiHelpers.label(card, "Du kannst heute einmal ein selbst gebautes Stück aus dem Lager zeigen. Es bleibt bei dir. Du brauchst keinen Stand.", 18, true)
	var plan := FestivalRules.award(view.state.data.recipes, index)
	var prize := "Ein Pokal für deine Auslage" + (" und der Bauplan für " + GameCatalog.name_for(plan) if not plan.is_empty() else "")
	UiHelpers.label(card, "1. Platz   ·   " + prize, 19)
	var ids := []
	var labels := []
	for id in view.state.data.inventory.prototype_ids:
		if FestivalRules.eligible(view.state, id):
			ids.append(id)
			labels.append(view._piece_name(id))
	if ids.is_empty():
		UiHelpers.label(card, "Heute fehlt ein eigener Beitrag im Lager. Omas geerbte Stühle zählen nicht. Lass vor dem nächsten Fest ein selbst gebautes Stück im Lager.", 18, true)
		return
	var selector := view._select(card, "FestivalPiece", ids, labels)
	var row := view._row(card)
	var art := FurnitureArt.new()
	art.custom_minimum_size = Vector2(102, 94)
	row.add_child(art)
	var detail := UiHelpers.column(row, 6)
	var description := UiHelpers.label(detail, "", 18)
	var update := func(_i: int) -> void:
		var piece: Dictionary = view.state.data.prototypes[selector.get_selected_metadata()]
		art.prototype = piece
		var text: Array[String] = []
		for material in piece.material_ids:
			text.append(GameCatalog.name_for(material))
		description.text = " + ".join(text)
	update.call(0)
	selector.item_selected.connect(update)
	UiHelpers.small_button(detail, "Zur Wertung einreichen", "FestivalSubmit", func() -> void:
		view.memory.scroll = 0
		view.command_requested.emit("festival_entry", [selector.get_selected_metadata()]), false)
	UiHelpers.label(card, "Die Jury vergibt bis zu 40 Punkte für die Verarbeitung und je 20 für Material, Originalität und Thema. Seltene Rohstoffe und eine Mischung beider Welten zählen zur Originalität. Bei Gleichstand hast du den Vorrang.", 17, true)


static func _results(view: TradeView, entry: Dictionary, index: int) -> void:
	var day: int = view.state.data.worlds[view.world_id].day
	var score := FestivalRules.scores(view.world_id, day, entry, view.state.data.event_seed)
	var card := view._card("Platz %d   ·   %s   ·   %d / 100 Punkte" % [entry.rank, GameCatalog.name_for(entry.recipe_id), score.total])
	card.name = "FestivalResult"
	UiHelpers.label(card, "Verarbeitung %d / 40   ·   Material %d / 20   ·   Originalität %d / 20   ·   Thema %d / 20" % [
		score.quality, score.materials, score.idea, score.theme], 17, true)
	for rival in score.rivals:
		UiHelpers.label(card, "%s   ·   %s   ·   %d Punkte" % [rival.name, GameCatalog.name_for(rival.recipe), rival.points], 18)
	if entry.rank == 1:
		UiHelpers.label(card, FestivalRules.JURY[index], 19)
		UiHelpers.label(card, "Dein Pokal steht im Laden. Unter „Andenken“ kannst du die Ausstellung ändern.", 18, true)
		if not entry.plan.is_empty():
			UiHelpers.label(card, "Neuer Bauplan für beide Welten   ·   " + GameCatalog.name_for(entry.plan), 19)
	else:
		var hint := "Nächstes Mal passt ein anderes Möbel besser zum Thema." if score.theme == 0 else "Versuche es einmal mit edleren Materialien oder einer anderen Kombination."
		UiHelpers.label(card, "Die Jury bedankt sich. " + hint, 18, true)


static func keepsakes(view: TradeView) -> void:
	var local: Dictionary = view.state.data.worlds[view.world_id]
	if view.state.data.journal.pages.has("swallow"):
		_lantern(view)
	if local.festival.entries.is_empty():
		return
	var cabinet := view._card("Deine Handwerksfeste")
	var keys: Array = local.festival.entries.keys()
	keys.sort_custom(func(a, b): return int(a) > int(b))
	for key in keys:
		var entry: Dictionary = local.festival.entries[key]
		var index := FestivalRules.scheduled(int(key))
		var row := view._row(cabinet)
		var art := KeepsakeArt.new()
		art.season = index
		art.custom_minimum_size = Vector2(94, 88)
		art.visible = entry.rank == 1
		row.add_child(art)
		var details := UiHelpers.column(row, 4)
		UiHelpers.label(details, "Tag %s   ·   %s" % [key, FestivalRules.NAMES[view.world_id][index]], 20)
		UiHelpers.label(details, FestivalRules.podium(entry), 17, true)
		if entry.rank == 1:
			var current: bool = key == local.festival.display
			var action := UiHelpers.small_button(row, "Pokal verstauen" if current else "Pokal aufstellen", "Trophy_" + key,
				view.command_requested.emit.bind("festival_trophy", ["" if current else key]), current)
			action.size_flags_vertical = Control.SIZE_SHRINK_CENTER


static func _lantern(view: TradeView) -> void:
	var book: Dictionary = view.state.data.journal
	var card := view._card("Omas Messingschwalbe")
	var row := view._row(card)
	var lamp := KeepsakeArt.new()
	lamp.lantern = true
	lamp.lit = book.pages.has("lantern") or book.get("_step") == "lantern"
	lamp.custom_minimum_size = Vector2(160, 174)
	row.add_child(lamp)
	var body := UiHelpers.column(row, 9)
	if lamp.lit:
		UiHelpers.label(body, "Über der Werkbank hebt die Schwalbe die Flügel. Der kleine Hammer schlägt an, und ein Licht leuchtet auf beiden Seiten der Tür.", 21)
		UiHelpers.label(body, "Deine Laterne hängt in der Auslage beider Werkstätten.", 18, true)
		return
	var world := view.world_id
	var task := JournalRules.lantern_task(view.state, world)
	var ready := true
	for id in GameState.WORLDS:
		var part: String = JournalRules.PARTS[id]
		var complete: bool = book.pages.has(part) or book.get("_step") == part
		var name := "Oskars Schlagwerk" if id == "real" else "Yunas Irrlicht"
		UiHelpers.label(body, name + "   ·   " + ("Fertig" if complete else UiHelpers.WORLD_NAMES[id]), 20)
		if complete:
			continue
		var supplies: Array[String] = []
		for material in JournalRules.SUPPLIES[id]:
			var stock: int = view.state.data.inventory.materials.get(material, 0)
			supplies.append("%s (%d/1)" % [GameCatalog.name_for(material), stock])
			if stock == 0 and world == id:
				ready = false
		UiHelpers.label(body, " + ".join(supplies), 17, true)
	if task.is_empty():
		UiHelpers.label(card, "Nach dem Tagesabschluss kannst du weiterarbeiten." if book.has("_step") else "Der nächste Schritt wartet im Laden der anderen Welt.", 18, true)
		return
	var line := "Oskar öffnet seine Werkzeugrolle. „Mit einem Stück Bernstein und Nägeln, die nicht rosten, bekommen wir die Feder wieder fest.“"
	if task == "starlight":
		line = "Yuna hält dir ihre Hand hin. „Ein Sternenkristall für das Licht und ein weiches Bett aus Feenseide. Erinnerst du dich?“"
	if task == "lantern":
		line = "Die Feder sitzt. Das Irrlicht schläft. Nur ein Handgriff trennt euch vom ersten Glockenschlag."
	UiHelpers.label(card, line, 19)
	if task != "lantern":
		UiHelpers.label(card, "Bernstein und Sternenkristall findest du auf den Wochenmärkten. Beim Bau verbrauchst du je einen Posten der beiden Zutaten dieses Bauteils.", 17, true)
	var label: String = {"clockwork": "Mit Oskar das Schlagwerk bauen", "starlight": "Mit Yuna das Irrlicht betten", "lantern": "Laterne zusammensetzen und aufhängen"}[task]
	UiHelpers.small_button(card, label, "Lantern_" + task, view.command_requested.emit.bind("lantern_step", [task]), false).disabled = not ready


static func decorate(studio: WorkshopView, state: GameState, world: String) -> void:
	var key: String = state.data.worlds[world].festival.display
	if not key.is_empty():
		var prize := KeepsakeArt.new()
		prize.name = "PrizeCup"
		prize.season = FestivalRules.scheduled(int(key))
		studio.add_child(prize)
		prize.anchor_left = 0.81
		prize.anchor_right = 0.94
		prize.anchor_top = 0.015
		prize.anchor_bottom = 0.24
	var book: Dictionary = state.data.journal
	if book.pages.has("lantern") or book.get("_step") == "lantern":
		var lamp := KeepsakeArt.new()
		lamp.name = "SwallowLight"
		lamp.lantern = true
		lamp.lit = true
		studio.add_child(lamp)
		lamp.anchor_left = 0.425
		lamp.anchor_right = 0.575
		lamp.anchor_bottom = 0.31
