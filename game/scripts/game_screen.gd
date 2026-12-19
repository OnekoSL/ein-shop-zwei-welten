extends Control
## Views emit commands and only receive a snapshot of the persisted state.
signal world_requested(id: String)
signal visit_requested(id: String)
signal end_requested
signal finish_requested
signal next_requested
signal back_requested
signal new_requested
signal trade_requested(action: String, arguments: Array)
signal refresh_requested
var state: GameState
var phase: GameSession.Phase
var world_id := ""
var location_id := ""
var _selected_location := ""
var _enter_button: Button
var _selection_label: Label
var learned_today := false
var notice := ""
var event_id := ""
var view_memory: Dictionary = {}
var trade_view: TradeView

func _ready() -> void:
	%MoneyLabel.text = "%s   /   %s" % [UiHelpers.money(state.data.money.eur_cent), UiHelpers.money(state.data.money.fantasy_pfennig, true)]
	%BackButton.pressed.connect(func() -> void: back_requested.emit())
	var phase_names := ["Weltwahl", "Stadtkarte", "Besuch", "Ereignis", "Tagesabschluss"]
	%ProgressLabel.text = "Partie beendet" if phase == GameSession.Phase.GAME_OVER else "  ›  ".join(phase_names.slice(0, phase + 1))
	match phase:
		GameSession.Phase.WORLD_SELECTION: _world_selection()
		GameSession.Phase.CITY_MAP: _city_map()
		GameSession.Phase.VISIT: _visit()
		GameSession.Phase.EVENT: _event()
		GameSession.Phase.SUMMARY: _summary()
		GameSession.Phase.GAME_OVER: _game_over()
	if view_memory.get("focus", "").is_empty():
		if is_instance_valid(trade_view):
			trade_view.focus_initial()
		elif phase == GameSession.Phase.CITY_MAP:
			UiHelpers.focus_first(%Content.find_child("CityMap", true, false))
		elif phase == GameSession.Phase.GAME_OVER:
			%BackButton.grab_focus.call_deferred()
		else:
			UiHelpers.focus_first(%Content)

func remember_view() -> void:
	if is_instance_valid(trade_view):
		trade_view.remember_view()

func restore_view() -> void:
	if is_instance_valid(trade_view):
		trade_view.restore_view()

func _world_selection() -> void:
	%Heading.text = "Wo beginnt dein nächster Tag?"
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	%Content.add_child(row)
	for id in GameState.WORLDS:
		var card := UiHelpers.panel(row)
		UiHelpers.label(card, "ALLTAG & HANDWERK" if id == "real" else "MAGIE & MÖGLICHKEITEN", 16, true)
		UiHelpers.label(card, UiHelpers.WORLD_NAMES[id], 32)
		UiHelpers.label(card, "Tag %d" % state.data.worlds[id].day, 48)
		var space := Control.new()
		space.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.add_child(space)
		UiHelpers.label(card, "Ein neuer Tag für deinen Laden.\nDie andere Welt wartet auf dich.", 20, true)
		UiHelpers.button(card, "Welt wählen", "RealWorldButton" if id == "real" else "FantasyWorldButton", func() -> void: world_requested.emit(id))
	if not state.data.last_summary.is_empty():
		var last: Dictionary = state.data.last_summary
		UiHelpers.label(%Content, "Zuletzt: %s · Tag %d · %s" % [UiHelpers.WORLD_NAMES[last.world_id], last.day, UiHelpers.LOCATION_NAMES[last.location_id]], 18, true)

func _world_heading() -> String:
	return "%s · Tag %d" % [UiHelpers.WORLD_NAMES[world_id], state.data.worlds[world_id].day]

func _city_map() -> void:
	%Heading.text = UiHelpers.WORLD_NAMES[world_id]
	var columns := _reading_columns()
	UiHelpers.label(columns.sidebar, "Tag %d" % state.data.worlds[world_id].day, 22, true)
	_selection_label = UiHelpers.label(columns.sidebar, "Wähle einen Ort für deinen heutigen Besuch.", 20, true)
	var map := CityMap.new()
	map.name = "CityMap"
	map.fantasy = world_id == "fantasy"
	map.location_selected.connect(_select_location)
	columns.body.add_child(map)
	_enter_button = _sidebar_actions(columns.sidebar, "Betreten", "EnterButton", func() -> void: visit_requested.emit(_selected_location))
	_enter_button.disabled = true

func _select_location(id: String) -> void:
	_selected_location = id
	_selection_label.text = UiHelpers.LOCATION_NAMES[id] + " · Dein einziger Ortsbesuch heute"
	_enter_button.disabled = false

func _visit() -> void:
	%Heading.text = UiHelpers.LOCATION_NAMES[location_id]
	var columns := _reading_columns()
	trade_view = TradeView.new()
	trade_view.name = "TradeView"
	trade_view.state = state
	trade_view.world_id = world_id
	trade_view.location_id = location_id
	trade_view.learned_today = learned_today
	trade_view.notice = notice
	trade_view.memory = view_memory
	trade_view.navigation = columns.sidebar
	trade_view.command_requested.connect(func(action: String, arguments: Array) -> void: trade_requested.emit(action, arguments))
	trade_view.refresh_requested.connect(func() -> void: refresh_requested.emit())
	columns.body.add_child(trade_view)
	_sidebar_actions(columns.sidebar, "Runde beenden", "EndRoundButton", func() -> void: end_requested.emit())

func _reading_columns() -> Dictionary:
	var split := HBoxContainer.new()
	split.name = "ReadingColumns"
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 28)
	%Content.add_child(split)
	var sidebar := VBoxContainer.new()
	sidebar.name = "VisitSidebar"
	sidebar.custom_minimum_size.x = 300
	sidebar.add_theme_constant_override("separation", 12)
	split.add_child(sidebar)
	%ProgressLabel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	%ProgressLabel.reparent(sidebar)
	%Heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	%Heading.reparent(sidebar)
	var body := UiHelpers.column(split, 12)
	body.name = "ReadingBody"
	return {"sidebar": sidebar, "body": body}

func _sidebar_actions(sidebar: VBoxContainer, text: String, button_name: String, action: Callable) -> Button:
	var space := Control.new()
	space.custom_minimum_size.y = 12
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sidebar.add_child(space)
	var button := UiHelpers.button(sidebar, text, button_name, action)
	var footer := %BackButton.get_parent()
	var hint := footer.get_node("Hint") as Label
	%BackButton.reparent(sidebar)
	hint.reparent(sidebar)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	footer.hide()
	return button

func _event() -> void:
	%Heading.text = "Der Tag klingt aus"
	var body := UiHelpers.panel(%Content)
	UiHelpers.label(body, _world_heading(), 18, true)
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	var event: Dictionary = ChaosRules.EVENTS.get(event_id, ChaosRules.EVENTS.quiet)
	UiHelpers.label(body, event.title, 30)
	UiHelpers.label(body, event[world_id], 22, true)
	if location_id != "shop" and event_id != "quiet":
		UiHelpers.label(body, "Dein Laden war heute geschlossen. Interessenten konnten deshalb nichts kaufen." if event_id == "curiosity" else "Dein Laden war heute geschlossen. Die Unruhe bleibt dennoch in der Stadt spürbar.", 18, true)
	UiHelpers.button(%Content, "Weiter zum Tagesabschluss", "FinishEventButton", func() -> void: finish_requested.emit())

func _balance_row(grid: GridContainer, title: String, euros: String, silver: String, size: int, muted: bool = false) -> void:
	UiHelpers.label(grid, title, size, muted).custom_minimum_size.x = 135
	for amount in [euros, silver]:
		var cell := UiHelpers.label(grid, amount, size, muted)
		cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if amount.begins_with("−"):
			cell.add_theme_color_override("font_color", Color(0.61, 0.21, 0.14))
		elif amount.begins_with("+"):
			cell.add_theme_color_override("font_color", Color(0.09, 0.38, 0.26))

func _daily_balance(body: Control, last: Dictionary) -> void:
	var grid := GridContainer.new()
	grid.name = "DailyBalance"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 6)
	body.add_child(grid)
	_balance_row(grid, "Tagesbilanz", UiHelpers.WORLD_NAMES.real, UiHelpers.WORLD_NAMES.fantasy, 19)
	var end_money: Dictionary = last.get("end_money", state.data.money)
	if last.has("start_money"):
		var start: Dictionary = last.start_money
		_balance_row(grid, "Tagesbeginn", UiHelpers.money(start.eur_cent), UiHelpers.money(start.fantasy_pfennig, true), 18, true)
		_balance_row(grid, "Änderung", UiHelpers.money_change(end_money.eur_cent - start.eur_cent),
			UiHelpers.money_change(end_money.fantasy_pfennig - start.fantasy_pfennig, true), 21)
	_balance_row(grid, "Endbestand", UiHelpers.money(end_money.eur_cent), UiHelpers.money(end_money.fantasy_pfennig, true), 21)

func _sale_card(body: Control, sale: Dictionary, fantasy: bool) -> void:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"ItemPanel"
	body.add_child(panel)
	var card := UiHelpers.column(panel, 6)
	var header := HBoxContainer.new()
	card.add_child(header)
	var title := UiHelpers.label(header, "Platz %d · %s" % [sale.slot, GameCatalog.name_for(sale.recipe_id)], 22)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var price := UiHelpers.label(header, "Stückpreis " + UiHelpers.money(sale.price_minor, fantasy), 19)
	price.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UiHelpers.label(card, "Nachfrage: %d · Tageslimit: %d · Vorfinanzierbar: %d" % [sale.demand, sale.limit, sale.affordable], 18, true)
	var result := "%d zusätzliche Stücke verkauft" % sale.sold if sale.sold != 1 else "1 zusätzliches Stück verkauft"
	if sale.prototype_sold:
		result = "Geld für die Herstellung fehlte. Der Prototyp wurde verkauft."
	elif sale.demand == 0:
		result = "Keine Nachfrage. Der Prototyp bleibt in der Auslage."
	else:
		result += " · Prototyp bleibt in der Auslage."
	UiHelpers.label(card, result, 20)
	UiHelpers.label(card, "Materialkosten: %s + %s · Erlös: %s" % [UiHelpers.money(sale.costs.eur_cent), UiHelpers.money(sale.costs.fantasy_pfennig, true), UiHelpers.money(sale.revenue, fantasy)], 18)

func _summary() -> void:
	var last: Dictionary = state.data.last_summary
	var ended := not state.chaos_defeat_worlds().is_empty()
	%Heading.text = "Tag %d abgeschlossen" % last.day
	var columns := _reading_columns()
	UiHelpers.label(columns.sidebar, UiHelpers.WORLD_NAMES[last.world_id] + "\n" + UiHelpers.LOCATION_NAMES[last.location_id], 18, true)
	var scroll := ScrollContainer.new()
	scroll.name = "ReportScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	# Keyboard users can scroll long reports with the arrow keys.
	UiHelpers.keyboard_scroll(scroll)
	columns.body.add_child(scroll)
	var body := UiHelpers.column(scroll, 12)
	if ended:
		UiHelpers.label(body, "Deine Partie ist beendet. Die Unruhe hat den Weiterbetrieb deines Geschäfts unmöglich gemacht.", 22)
	_daily_balance(body, last)
	if last.has("event_id"):
		UiHelpers.label(body, "Ereignis: " + ChaosRules.EVENTS[last.event_id].title, 20)
		if last.location_id == "shop" and last.event_id != "quiet":
			UiHelpers.label(body, "Die heutige Nachfrage berücksichtigt die Reaktion der Kundschaft.", 18, true)
	if last.has("dumping") and not last.dumping.offers.is_empty():
		UiHelpers.label(body, "Andere Händler kritisieren deine niedrigen Verkaufspreise.", 20)
		if not last.dumping.raised_materials.is_empty():
			var materials: Array[String] = []
			for id in last.dumping.raised_materials:
				materials.append(GameCatalog.name_for(id))
			var reaction := "Die Händler haben höhere Preise angekündigt für: " if ended else "Ab dem nächsten Tag dieser Welt verlangen sie höhere Preise für: "
			UiHelpers.label(body, reaction + ", ".join(materials) + ".", 18, true)
	for entry in last.get("transactions", []):
		var credit: bool = entry.get("kind") == "material_sale"
		var amount := UiHelpers.money_change(entry.amount if credit else -entry.amount, entry.currency == "fantasy_pfennig")
		UiHelpers.label(body, "%s · %s · %s" % ["Rohstoffverkauf" if credit else "Einkauf", entry.label, amount], 20)
	for sale in last.get("sales", []):
		_sale_card(body, sale, last.world_id == "fantasy")
	if last.location_id != "shop":
		UiHelpers.label(body, "Dein eigener Laden war heute geschlossen.", 18, true)
	elif last.get("sales", []).is_empty():
		UiHelpers.label(body, "Die Auslage war leer. Heute gab es keine Verkäufe.", 20, true)
	UiHelpers.label(columns.sidebar, "Gespeichert\nPartie beendet" if ended else "Gespeichert\nNächster Tag: Unsere Welt %d / Fantasywelt %d" % [state.data.worlds.real.day, state.data.worlds.fantasy.day], 18, true)
	_sidebar_actions(columns.sidebar, "Zum Spielende" if ended else "Nächste Runde", "GameOverButton" if ended else "NextRoundButton", func() -> void: next_requested.emit())

func _game_over() -> void:
	%Heading.text = "Game Over"
	var body := UiHelpers.panel(%Content)
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	var names: Array[String] = []
	for world in state.chaos_defeat_worlds():
		names.append(UiHelpers.WORLD_NAMES[world])
	var affected := UiHelpers.label(body, " und ".join(names), 28)
	affected.name = "DefeatWorldsLabel"
	var reason := UiHelpers.label(body, "Die entstandene Unruhe hat den Weiterbetrieb deines Geschäfts unmöglich gemacht. Deine Reise als Händler zwischen den Welten ist zu Ende.", 22, true)
	reason.name = "DefeatReasonLabel"
	%BackButton.reparent(%Content)
	UiHelpers.button(%Content, "Neues Spiel", "NewGameButton", func() -> void: new_requested.emit(), true)
