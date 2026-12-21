class_name RestorationView
extends RefCounted

const TABS := ["Erinnerungsstücke", "Fundstücke", "Dekoration"]


static func label_for(state: GameState, id: String) -> String:
	var lot: Dictionary = state.data.restoration.finds[id]
	return "%s · %s · Tag %d" % [RestorationRules.GOODS[lot.kind][0], UiHelpers.WORLD_NAMES[lot.origin], lot.bought]


static func revisit(view: TradeView, parent: Control, id: String) -> void:
	var record: Dictionary = view.state.data.restoration.jobs.get(id, {})
	if record.get("route", -1) < 0 or record.day >= view.state.data.worlds[view.world_id].day:
		return
	var job: Dictionary = RestorationStories.JOBS[id]
	UiHelpers.label(parent, "„%s“" % job.responses[record.route], 18, true).name = "RepairReunion"


static func dealer(view: TradeView) -> void:
	var lot := RestorationRules.offer(view.state, view.world_id)
	var row := view._row(view._body)
	var portrait := TextureRect.new()
	portrait.texture = load("res://assets/troedler.png")
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(225, 340)
	portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	portrait.size_flags_stretch_ratio = 0.65
	row.add_child(portrait)
	var text := UiHelpers.column(row, 10)
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	UiHelpers.label(text, "Jost am Brunnen", 27)
	UiHelpers.label(text, "Trödelhändler auf Wanderschaft", 18, true)
	if lot.is_empty():
		UiHelpers.label(text, "„Das war mein letztes Stück. Wer weiß, was ich beim nächsten Mal dabei habe!“", 21)
		UiHelpers.small_button(text, "Zur Marktgasse", "BackToLane", view._change_tab.bind("Marktgasse"))
		return
	var good: Array = RestorationRules.GOODS[lot.kind]
	var item := view._row(text)
	var art := FurnitureArt.new()
	art.prototype = {"recipe_id": good[1], "material_ids": ["oak"], "damage": true}
	art.custom_minimum_size = Vector2(108, 108)
	item.add_child(art)
	var caption := UiHelpers.column(item, 5)
	caption.alignment = BoxContainer.ALIGNMENT_CENTER
	UiHelpers.label(caption, good[0], 22)
	UiHelpers.label(caption, good[2], 17, true)
	UiHelpers.label(text, "„Ein Schatz oder ein Festmahl für Holzwürmer? Das erfährst du erst an der Werkbank.“", 20)
	UiHelpers.label(text, "Keine Rückgabe. Untersuche das Stück nach dem Kauf im Laden." if view.state.data.skills.repair else "Keine Rückgabe. Für die Untersuchung brauchst du Reparatur aus der Fantasybibliothek.", 17, true)
	var price := UiHelpers.money(lot.price, view.world_id == "fantasy")
	var button := UiHelpers.button(text, "Kaufen · " + price, "BuyFind", view.command_requested.emit.bind("buy_find", [lot.id]))
	button.disabled = view.state.data.money[GameCatalog.currency(view.world_id)] < lot.price
	if button.disabled:
		UiHelpers.label(text, "Dafür reicht deine Kasse heute nicht.", 18, true)
	UiHelpers.label(view._body, "Restaurierte Einzelstücke lassen sich in beiden Läden aufstellen oder am eigenen Marktstand verkaufen.", 18, true)


static func _switch(view: TradeView, tab: String) -> void:
	view.memory.bench_tab = tab
	view.memory.erase("before")
	view.memory.reset_scroll = true
	view.refresh_requested.emit()


static func _select(view: TradeView, tab: String, key: String, ids: Array, labels: Array) -> String:
	var row := view._row(view._body)
	var selector := view._select(row, key, ids, labels)
	selector.item_selected.connect(func(_index: int) -> void: _switch(view, tab))
	var index := ids.find(view.memory[key])
	for offset in [-1, 1]:
		var id: String = ids[posmod(index + offset, ids.size())]
		var arrow := UiHelpers.small_button(row, "‹" if offset < 0 else "›", "PrevPiece" if offset < 0 else "NextPiece", func() -> void:
			view.memory[key] = id
			_switch(view, tab))
		arrow.custom_minimum_size = Vector2(56, 48)
		arrow.disabled = ids.size() < 2
	return view.memory[key]


static func show_bench(view: TradeView) -> void:
	var state := view.state
	var tab: String = view.memory.get("bench_tab", TABS[0])
	var strip := view._row(view._body)
	for section in TABS:
		var button := UiHelpers.small_button(strip, section, "Bench_" + section, _switch.bind(view, section), section != tab)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 44
	var magic := UiHelpers.small_button(strip, "Verzaubern", "BenchMagic", view.magic_requested.emit.bind(""), state.data.skills.enchant == 0)
	magic.custom_minimum_size.y = 44
	magic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if tab == TABS[2]:
		_decor(view)
		return
	var ids := []
	var labels := []
	if tab == TABS[0]:
		for id in ["door", "oskar", "tarek", "borin", "nela"]:
			var info := RestorationRules.piece(state, view.world_id, id)
			if not info.is_empty():
				ids.append(id)
				labels.append("%s · %s%s" % [info.name, info.title, " · fertig" if info.route >= 0 else ""])
	else:
		var lots: Array = state.data.restoration.finds.keys()
		lots.reverse()
		for id in lots:
			var lot: Dictionary = state.data.restoration.finds[id]
			if lot.sold != "":
				continue
			ids.append(id)
			var status := ""
			if lot.route == -1 and RestorationRules.condition(state, lot) == "worm":
				status = " · Holzschaden"
			labels.append(label_for(state, id) + (" · fertig" if lot.route >= 0 else status))
	if ids.is_empty():
		UiHelpers.label(view._body, "Du hast keine Fundstücke. Halte auf dem Wochenmarkt nach Jost Ausschau. An Tag 7 und Tag 35 kommt er sicher.", 20)
		return
	var id := _select(view, tab, "BenchJob" if tab == TABS[0] else "BenchFind", ids, labels)
	var info := RestorationRules.piece(state, view.world_id, id)
	var body := view._row(view._body)
	var left := UiHelpers.column(body, 6)
	var art := BenchArt.new()
	art.name = "BenchArt"
	art.info = info
	art.finishing = view.memory.erase("finishing") and info.route >= 0
	art.previous = view.memory.get("before", false)
	left.add_child(art)
	if info.route >= 0:
		UiHelpers.small_button(left, "Nachher ansehen" if art.previous else "Vorher ansehen", "CompareRepair", func() -> void:
			view.memory.before = not art.previous
			view.refresh_requested.emit()).custom_minimum_size.y = 44
	var text := UiHelpers.column(body, 9)
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.size_flags_stretch_ratio = 1.1
	UiHelpers.label(text, info.title, 24)
	if id == "borin" and not state.data.skills.communication:
		UiHelpers.label(text, "Yuna hat Borins Brief für dich übersetzt.", 16, true)
	if info.route == RestorationRules.NOT_SEEN:
		UiHelpers.label(text, "„%s“" % info.request if tab == TABS[0] else info.request, 19)
		if not state.data.skills.repair:
			UiHelpers.label(text, "Lerne in der Fantasybibliothek Reparatur. Danach kannst du hier Schäden und alte Handwerkszeichen erkennen.", 18, true)
			return
		var knock := id == "door"
		var count: int = view.memory.get("knocks", 0)
		var caption := "Anklopfen · %d / 3" % count if knock else "Untersuchen"
		var examine := func() -> void:
			if knock and count < 2:
				view.memory.knocks = count + 1
				view.refresh_requested.emit()
			else:
				view.command_requested.emit("inspect_piece", [id])
		UiHelpers.button(text, caption, "InspectPiece", examine)
		var touch := Button.new()
		touch.name = "TouchPiece"
		touch.flat = true
		touch.focus_mode = Control.FOCUS_NONE
		touch.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		touch.pressed.connect(examine)
		touch.accessibility_name = caption
		art.add_child(touch)
		touch.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	elif info.route == RestorationRules.EXAMINED:
		UiHelpers.label(text, info.clue, 18)
		if not info.get("broken", false):
			_choices(view, text, id, info)
	else:
		_finished(view, text, id, info)


static func _choices(view: TradeView, text: Control, id: String, info: Dictionary) -> void:
	var busy := RestorationRules.busy(view.state, view.world_id)
	if busy:
		UiHelpers.label(text, "Heute schon repariert. Beim nächsten Ladenbesuch kannst du hier weitermachen.", 17, true)
	else:
		UiHelpers.label(text, "Wähle einen Posten. Eine Reparatur je Ladenbesuch.", 16, true)
	for route in 2:
		var material := GameCatalog.material(info.materials[route])
		var units: int = view.state.data.inventory.materials.get(material.id, 0)
		var label: String = ("Original · " if route == 0 else "Umbau · ") + material.name
		var button := UiHelpers.small_button(text, label, "Repair_%d" % route, func() -> void:
			view.memory.finishing = true
			view.memory.erase("before")
			view.command_requested.emit("restore_piece", [id, route]), route != 0)
		button.custom_minimum_size.y = 46
		button.disabled = busy or units == 0
		var note := "%s · %s · Lager %d" % [UiHelpers.LOCATION_NAMES[material.merchant], UiHelpers.WORLD_NAMES[material.world], units]
		UiHelpers.label(text, note, 16, true)


static func _finished(view: TradeView, text: Control, id: String, info: Dictionary) -> void:
	var state := view.state
	UiHelpers.label(text, "Restauriert mit %s · Tag %d" % [GameCatalog.name_for(info.materials[info.route]), info.day], 17, true)
	if id in RestorationStories.JOBS:
		if state.data.worlds[view.world_id].day == info.day:
			UiHelpers.label(text, "Dein Werk ist fertig. Heute Abend findest du eine neue Seite in Omas Werkstattbuch.", 19)
		else:
			UiHelpers.label(text, "%s · „%s“" % [info.name, info.responses[info.route]], 19)
		return
	UiHelpers.label(text, info.clue, 18)
	var place := RestorationRules.placed(state, id)
	if not place.is_empty():
		UiHelpers.label(text, "Steht als Dekoration im Laden · " + UiHelpers.WORLD_NAMES[place], 18, true)
		return
	UiHelpers.label(text, "Dieses Einzelstück kannst du am Marktstand verkaufen oder im Laden aufstellen.", 17, true)
	if state.data.skills.analysis:
		var limit := RestorationRules.price_limit(state, view.world_id, id)
		UiHelpers.label(text, "Heutiger Richtwert · " + UiHelpers.money(limit, view.world_id == "fantasy"), 18)
	else:
		UiHelpers.label(text, "Mit Analyse siehst du hier einen Richtwert.", 16, true)
	UiHelpers.small_button(text, "Zur Dekoration", "DecorateFind", func() -> void:
		view.memory.DecorationChoice = id
		_switch(view, TABS[2]))


static func _decor(view: TradeView) -> void:
	var state := view.state
	var available := RestorationRules.for_sale(state)
	var choices := []
	for id in available:
		choices.append(label_for(state, id))
	if available.is_empty():
		UiHelpers.label(view._body, "Restauriere einen Trödelfund oder nimm ein Stück aus der Dekoration, um es hier aufzustellen.", 18, true)
	else:
		view._select(view._body, "DecorationChoice", available, choices)
	var row := view._row(view._body)
	for index in 2:
		var id: String = state.data.restoration.decor[view.world_id][index]
		var column := UiHelpers.column(row, 9)
		UiHelpers.label(column, "Am Fenster" if index == 0 else "Am Stoffregal", 21)
		if id != "":
			var art := FurnitureArt.new()
			art.custom_minimum_size.y = 150
			art.prototype = WeeklyMarket.piece(state, id)
			column.add_child(art)
			UiHelpers.label(column, label_for(state, id), 17, true)
			UiHelpers.small_button(column, "Verstauen", "Store_%d" % index, view.command_requested.emit.bind("decorate", ["", index]))
		else:
			UiHelpers.label(column, "Freier Platz", 18, true)
		if not available.is_empty():
			UiHelpers.button(column, "Aufstellen" if id == "" else "Ersetzen", "Place_%d" % index, func() -> void:
				view.command_requested.emit("decorate", [view.memory.DecorationChoice, index]))
	UiHelpers.label(view._body, "Dekoration siehst du in der Auslage. Verstaue das Stück vor dem Verkauf wieder im Lager.", 17, true)
	UiHelpers.small_button(view._body, "Zur Auslage", "SeeDecoration", view._change_tab.bind("Auslage"))
