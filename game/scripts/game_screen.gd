extends Control
## Views emit commands and only receive a snapshot of the persisted state.
signal world_requested(id: String)
signal quick_shop_requested(id: String)
signal letter_read
signal resume_requested
signal stay_requested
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
var new_pages: Array[String] = []
var view_memory: Dictionary = {}
var trade_view: TradeView
var _reading: Control
var _previous_focus: Control

func _ready() -> void:
	%MoneyLabel.text = "%s   /   %s" % [UiHelpers.money(state.data.money.eur_cent), UiHelpers.money(state.data.money.fantasy_pfennig, true)]
	var top := %MoneyLabel.get_parent()
	top.add_theme_constant_override("separation", 10)
	$Margin/Layout/TopBar/Brand.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if phase != GameSession.Phase.LETTER:
		if not state.data.inheritance.is_empty():
			UiHelpers.small_button(top, "Omas Brief", "LetterButton", _open_reading.bind("Omas Brief"))
		UiHelpers.small_button(top, "Werkstattbuch", "JournalButton", _open_reading.bind("Omas Werkstattbuch"))
		UiHelpers.small_button(top, "Kalender", "CalendarButton", _open_reading.bind("Kalender"))
		UiHelpers.small_button(top, "Geschäftsbuch", "LedgerButton", _open_reading.bind("Geschäftsbuch"))
	%BackButton.pressed.connect(func() -> void: back_requested.emit())
	var phase_names := ["Weltwahl", "Stadtkarte", "Besuch", "Ereignis", "Tagesabschluss"]
	%ProgressLabel.text = "  ›  ".join(phase_names.slice(0, phase + 1))
	if phase == GameSession.Phase.GAME_OVER:
		%ProgressLabel.text = "Partie beendet"
	elif phase in [GameSession.Phase.LETTER, GameSession.Phase.SETTLEMENT]:
		%ProgressLabel.text = "OMAS ERBE   /   " + InheritanceRules.NAMES[state.data.inheritance.difficulty].to_upper()
	elif phase == GameSession.Phase.WORLD_SELECTION:
		%ProgressLabel.text += "   /   " + ("Freies Spiel" if state.data.inheritance.is_empty() else "Omas Erbe · " + InheritanceRules.NAMES[state.data.inheritance.difficulty])
	match phase:
		GameSession.Phase.LETTER: _letter()
		GameSession.Phase.SETTLEMENT: _settlement()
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
		elif phase == GameSession.Phase.SUMMARY:
			_enter_button.grab_focus.call_deferred()
		else:
			UiHelpers.focus_first(%Content)

func remember_view() -> void:
	if is_instance_valid(trade_view):
		trade_view.remember_view()

func restore_view() -> void:
	if is_instance_valid(trade_view):
		trade_view.restore_view()
		if view_memory.has("magic_id"):
			var spell: String = view_memory.magic_id
			view_memory.erase("magic_id")
			_open_reading.call_deferred("Verzaubern", spell)
		if view_memory.has("year_id"):
			var id: String = view_memory.year_id
			view_memory.erase("year_id")
			_open_reading.call_deferred("Jahreschronik", id)

func _letter() -> void:
	%Heading.text = "Ein Brief im Lager"
	var columns := _reading_columns()
	var paper := UiHelpers.panel(columns.body)
	paper.alignment = BoxContainer.ALIGNMENT_CENTER
	_letter_text(paper)
	UiHelpers.label(columns.sidebar, "Dein erster Verkauf", 22)
	UiHelpers.label(columns.sidebar, "Wähle deinen Laden und öffne die Auslage. Dort kannst du einen der beiden Küchenstühle anbieten.", 19, true)
	_sidebar_actions(columns.sidebar, "Zur Weltwahl", "ReadLetterButton", func() -> void: letter_read.emit())


func _letter_text(paper: VBoxContainer) -> void:
	UiHelpers.label(paper, "Mein Schatz,", 30)
	UiHelpers.label(paper, "Wenn du das hier liest, gehört die Tischlerei dir. Geh einmal quer durchs Lager. Die Tür auf der anderen Seite führt in eine andere Welt. Auch der Laden dort ist jetzt deiner.", 22)
	UiHelpers.label(paper, "Die Kassen sind leer. Für einen Kiefernstuhl habe ich bei uns zuletzt 20 Euro bekommen, für einen Fichtenstuhl drüben 15 Silbergroschen. Zwei Stühle stehen noch im Lager, dazu Holz und Nägel für die nächsten beiden.", 22)
	UiHelpers.label(paper, "Sei vorsichtig mit dem, was du durch diese Tür trägst. Ich habe damit schon genug Chaos angerichtet. Und wenn sie wegen meiner Schulden kommen, denk daran, dass du ein ganzes Jahr Zeit hast.", 22)
	UiHelpers.label(paper, "In Liebe, deine Oma", 24, true)


func _open_reading(title: String, piece_id: String = "") -> void:
	if is_instance_valid(_reading):
		return
	_previous_focus = get_viewport().gui_get_focus_owner()
	$Margin.hide()
	_reading = MarginContainer.new()
	_reading.name = "ReadingPage"
	_reading.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 32)
	add_child(_reading)
	var page := UiHelpers.column(_reading, 14)
	var top := HBoxContainer.new()
	page.add_child(top)
	UiHelpers.label(top, title, 34).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var back := UiHelpers.button(top, "Zurück", "CloseReading", close_reading, true)
	if title == "Omas Werkstattbuch":
		var book := JournalView.new()
		book.name = "JournalView"
		book.state = state
		book.piece_id = piece_id
		book.show_new_pages = phase == GameSession.Phase.SUMMARY and not new_pages.is_empty()
		page.add_child(book)
	elif title == "Verzaubern":
		var magic := EnchantmentView.new()
		magic.state = state
		magic.selection = piece_id
		magic.world = world_id
		magic.command_requested.connect(func(action: String, args: Array) -> void:
			view_memory.magic_id = magic.selection
			trade_requested.emit(action, args))
		page.add_child(magic)
	elif title == "Kalender":
		var link := UiHelpers.button(top, "Jahreschronik", "OpenYear", func() -> void:
			close_reading()
			_open_reading("Jahreschronik"))
		top.move_child(link, back.get_index())
		var calendar := MarketCalendar.new()
		calendar.name = "MarketCalendar"
		calendar.state = state
		page.add_child(calendar)
	elif title == "Jahreschronik":
		var album := YearView.new()
		album.name = "YearView"
		album.state = state
		album.selection = piece_id
		album.world = world_id if world_id in GameState.WORLDS else "real"
		if piece_id.is_empty() and world_id.is_empty() \
				and not YearEvents.active("fantasy", state.data.worlds.fantasy.day).is_empty() \
				and YearEvents.active("real", state.data.worlds.real.day).is_empty():
			album.world = "fantasy"
		if phase == GameSession.Phase.VISIT:
			album.visiting = world_id
			album.command_requested.connect(func(action: String, args: Array) -> void:
				view_memory.year_id = args[0]
				trade_requested.emit(action, args))
		page.add_child(album)
	elif title == "Omas Brief":
		var paper := UiHelpers.panel(page)
		paper.alignment = BoxContainer.ALIGNMENT_CENTER
		_letter_text(paper)
	else:
		var ledger := LedgerView.new()
		ledger.name = "LedgerView"
		ledger.size_flags_vertical = Control.SIZE_EXPAND_FILL
		ledger.state = state
		page.add_child(ledger)
	back.grab_focus.call_deferred()


func close_reading() -> bool:
	if not is_instance_valid(_reading):
		return false
	remove_child(_reading)
	_reading.queue_free()
	_reading = null
	$Margin.show()
	if is_instance_valid(_previous_focus) and _previous_focus.is_visible_in_tree():
		_previous_focus.grab_focus()
	return true


func _world_card(row: Control, id: String, status: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(panel)
	var surface := panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	surface.set_content_margin_all(15)
	panel.add_theme_stylebox_override("panel", surface)
	var card := UiHelpers.column(panel, 10)
	var banner := TextureRect.new()
	banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var today: int = state.data.worlds[id].day
	var closed: bool = not state.data.inheritance.is_empty() and today >= InheritanceRules.DUE_DAY
	var festival := FestivalRules.scheduled(today)
	banner.texture = load(FestivalRules.banner(id, festival)) if not closed and festival >= 0 else CityMap.texture_for(id, Seasons.YEAR if closed else today)
	var highlight := YearEvents.active(id, today)
	if not highlight.is_empty():
		banner.texture = load(YearEvents.image_path(id, YearEvents.IDS[id].find(highlight)))
	banner.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	banner.custom_minimum_size.y = 125
	banner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.clip_contents = true
	card.add_child(banner)
	if not closed:
		var badge := PanelContainer.new()
		var frame := StyleBoxFlat.new()
		frame.bg_color = Color("ffdb88") if WeeklyMarket.is_open(today) else Color("fff5dcf5")
		frame.set_content_margin_all(7)
		frame.content_margin_left = 12
		frame.content_margin_right = 12
		frame.set_corner_radius_all(7)
		badge.add_theme_stylebox_override("panel", frame)
		badge.position = Vector2(10, 10)
		var text := UiHelpers.label(badge, MarketCalendar.upcoming(state, id), 17)
		text.autowrap_mode = TextServer.AUTOWRAP_OFF
		banner.add_child(badge)
	var strip := PanelContainer.new()
	var shade := StyleBoxFlat.new()
	shade.bg_color = Color("183a33ec") if id == "real" else Color("332955ef")
	shade.set_content_margin_all(10)
	shade.content_margin_left = 16
	shade.content_margin_right = 16
	strip.add_theme_stylebox_override("panel", shade)
	banner.add_child(strip)
	strip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	strip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var heading := HBoxContainer.new()
	strip.add_child(heading)
	var name_label := UiHelpers.label(heading, UiHelpers.WORLD_NAMES[id], 25)
	name_label.add_theme_color_override("font_color", Color("fff7e2"))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var day_label := UiHelpers.label(heading, status if closed else Seasons.name_for(today) + "  ·  " + status, 21)
	day_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	day_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	day_label.add_theme_color_override("font_color", Color("ffdb88"))
	return card


func _rival_notice(parent: Control, id: String, on_map: bool = false) -> void:
	var request := RivalRules.decision(state, id)
	var text := ""
	if not request.is_empty():
		text = "%s braucht %d Posten %s" % [request.name, request.quantity, GameCatalog.name_for(request.material_id)]
		if on_map:
			var place := "Im Laden oder am Markt" if WeeklyMarket.is_open(state.data.worlds[id].day) else "Im Laden"
			text += " · " + place + " unter „Konkurrenz“ antworten."
	else:
		var sale := RivalRules.promotion(state, id)
		if not sale.is_empty():
			text = "%s gibt heute %d %% Rabatt auf %s" % [sale.name, sale.percent, GameCatalog.CATEGORY_NAMES[sale.category]]
	if not text.is_empty():
		var line := UiHelpers.label(parent, text, 18)
		line.name = "RivalNotice_" + id
		line.add_theme_color_override("font_color", MarketCalendar.PURPLE if id == "fantasy" else MarketCalendar.GREEN)


func _world_selection() -> void:
	%Heading.text = "In welche Welt möchtest du?"
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	%Content.add_child(row)
	for id in GameState.WORLDS:
		var day: int = state.data.worlds[id].day
		var contract: Dictionary = state.data.inheritance
		var result: String = "open" if contract.is_empty() else contract.results[id]
		var card := _world_card(row, id, "Tag %d" % day if result == "open" else ("Laden gerettet" if result == "paid" else "Laden verloren"))
		var caption := "Welt wählen"
		var note := "Ein neuer Tag für deinen Laden.\nDie andere Welt wartet auf dich."
		if not contract.is_empty():
			var amount := UiHelpers.debt(contract.amounts, id)
			match result:
				"paid":
					caption = "Zurückkehren"
					note = "%s bezahlt. Hier kannst du dich noch immer zum Bleiben entscheiden." % amount
				"lost":
					caption = "Geschlossen"
					note = "%s unbezahlt. Die Gläubiger haben den Laden auseinandergenommen." % amount
				"open":
					var due := day == InheritanceRules.DUE_DAY
					if due:
						caption = "Zur Abrechnung"
					var funds: int = state.data.money[GameCatalog.currency(id)]
					var missing: int = contract.amounts[id] - funds
					UiHelpers.label(card, amount + (" · jetzt fällig" if due else " · fällig an Tag 366"), 23)
					_funding_bar(card, funds, contract.amounts[id], id == "fantasy")
					note = "Es fehlen noch " + UiHelpers.money(missing, id == "fantasy") + "." if missing > 0 else "Die Summe liegt bereit."
		UiHelpers.label(card, note, 20, true)
		if result == "open" and (contract.is_empty() or day < InheritanceRules.DUE_DAY):
			var news := TownEvents.today(state, id)
			if not news.is_empty():
				var headline := UiHelpers.label(card, TownEvents.headline(news, id), 18)
				headline.name = "News_" + id
				headline.tooltip_text = TownEvents.description(news, id)
				if news in TownEvents.SURCHARGE:
					var goods: String = GameCatalog.CATEGORY_NAMES[TownEvents.NEWS[news][0]]
					headline.text = "%s · %s weniger gefragt · %s" % [TownEvents.title(news, id), goods, TownEvents.price_note(news)]
			var regular: Dictionary = state.data.worlds[id].regulars.order
			if not regular.is_empty():
				UiHelpers.label(card, "Stammgast   ·   %s bis Tag %d" % [GameCatalog.name_for(regular.recipe_id), regular.due], 18)
			if id == "fantasy" and CustomOrders.next_due(state) > 0:
				UiHelpers.label(card, "Maßanfertigung   ·   bis Tag %d" % CustomOrders.next_due(state), 18)
			_rival_notice(card, id)
			var highlight := YearEvents.active(id, day)
			if not highlight.is_empty():
				var title: String = YearEvents.EVENTS[highlight].title
				var stage := YearEvents.status(state, id, highlight)
				var note_day := "bis Tag %d" % YearEvents.last_day(id, highlight)
				if stage == "done":
					note_day = "Geholfen"
				elif stage == "late":
					note_day = "Anmeldung vorbei"
				var line := UiHelpers.label(card, "%s   ·   %s" % [title, note_day], 18)
				line.name = "YearNotice_" + id
				line.add_theme_color_override("font_color", MarketCalendar.PURPLE if id == "fantasy" else MarketCalendar.GREEN)
		var actions := HBoxContainer.new()
		actions.add_theme_constant_override("separation", 12)
		card.add_child(actions)
		var button := UiHelpers.button(actions, caption, "RealWorldButton" if id == "real" else "FantasyWorldButton", func() -> void: world_requested.emit(id), result != "open")
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.disabled = result == "lost"
		if result == "open" and (contract.is_empty() or day < InheritanceRules.DUE_DAY) and state.data.worlds[id].display.count(null) < 3:
			var quick := UiHelpers.button(actions, "Direkt zum Laden", "QuickShop_" + id, func() -> void: quick_shop_requested.emit(id), true)
			quick.add_theme_font_size_override("font_size", 19)
			quick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			quick.tooltip_text = "Verbraucht den heutigen Ortsbesuch. Du kannst die Auslage vor dem Verkauf noch ändern."
	if not state.data.last_summary.is_empty():
		var last: Dictionary = state.data.last_summary
		UiHelpers.label(%Content, "Zuletzt: %s · Tag %d · %s" % [UiHelpers.WORLD_NAMES[last.world_id], last.day, UiHelpers.LOCATION_NAMES[last.location_id]], 18, true)

func _funding_bar(parent: Control, money: int, amount: int, fantasy: bool) -> void:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y = 10
	bar.max_value = amount
	bar.value = money
	for part in ["background", "fill"]:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(5)
		style.bg_color = Color(0.89, 0.88, 0.93) if fantasy else Color(0.87, 0.90, 0.84)
		if part == "fill":
			style.bg_color = Color(0.49, 0.40, 0.65) if fantasy else Color(0.14, 0.34, 0.29)
		bar.add_theme_stylebox_override(part, style)
	parent.add_child(bar)

func _settlement() -> void:
	var paid: bool = state.data.inheritance.results[world_id] == "paid"
	%Heading.text = "Der Laden ist gerettet" if paid else "Der Laden ist verloren"
	var body := UiHelpers.panel(%Content)
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	UiHelpers.label(body, _world_heading(), 20, true)
	var amount := UiHelpers.debt(state.data.inheritance.amounts, world_id)
	if paid:
		UiHelpers.label(body, "Du hast die Forderung über %s beglichen." % amount, 28)
		UiHelpers.label(body, "Du kannst für immer hierbleiben und den anderen Laden aufgeben. Oder du versuchst, beide Läden zu retten. Solange die zweite Abrechnung aussteht, kannst du jederzeit über die Weltwahl hierher zurückkehren.", 22, true)
	else:
		UiHelpers.label(body, "Für die Forderung über %s hat das Geld nicht gereicht." % amount, 26)
		UiHelpers.label(body, "Die Gläubiger haben den Laden samt Auslage auseinandergenommen. Dein gemeinsames Lager ist unversehrt. In der anderen Welt kannst du Omas Erbe noch retten.", 22, true)
	var actions := HBoxContainer.new()
	%Content.add_child(actions)
	UiHelpers.button(actions, "Weiter zur Weltwahl", "ResumeButton", func() -> void: resume_requested.emit()).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if paid:
		UiHelpers.button(actions, "Für immer hierbleiben", "StayButton", func() -> void: stay_requested.emit(), true).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiHelpers.small_button(body, "Im Werkstattbuch weiterlesen", "ReadSettlement", _open_reading.bind("Omas Werkstattbuch")).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN


func _world_heading() -> String:
	return "%s · Tag %d" % [UiHelpers.WORLD_NAMES[world_id], state.data.worlds[world_id].day]

func _city_map() -> void:
	%Heading.text = UiHelpers.WORLD_NAMES[world_id]
	var columns := _reading_columns()
	var today: int = state.data.worlds[world_id].day
	UiHelpers.label(columns.sidebar, "%s · Tag %d" % [Seasons.name_for(today), today], 22, true)
	var news := TownEvents.today(state, world_id)
	if not news.is_empty():
		UiHelpers.label(columns.body, TownEvents.headline(news, world_id), 21)
		UiHelpers.label(columns.body, TownEvents.description(news, world_id), 18, true)
	_rival_notice(columns.body, world_id, true)
	var chance := ChanceRules.encounter(state, world_id)
	if not chance.is_empty():
		UiHelpers.label(columns.body, chance.title + "   ·   Im Laden unter „Konkurrenz“", 18).name = "ChanceHint"
	var guest := SpiritGuests.visit(state, world_id)
	if not guest.is_empty():
		var callout: String = "Im eigenen Laden wartet " + guest.name + " auf dich."
		if guest.status == "fragment":
			callout += " In der Bibliothek kannst du die Sprache lernen."
		elif guest.status == "memory":
			callout = "Die Messingschwalbe leuchtet. Lumi wartet im Laden."
		UiHelpers.label(columns.body, callout, 18).name = "SpiritHint"
	_selection_label = UiHelpers.label(columns.sidebar, "Wähle einen Ort für deinen heutigen Besuch.", 20, true)
	var map := CityMap.new()
	map.name = "CityMap"
	map.day = today
	map.fantasy = world_id == "fantasy"
	map.unrest = state.data.worlds[world_id].chaos
	map.location_selected.connect(_select_location)
	columns.body.add_child(map)
	if WeeklyMarket.is_open(today):
		var festival := FestivalRules.scheduled(today)
		MarketCalendar.banner(columns.sidebar, world_id, 90, festival)
		var title: String = "Wochenmarkt" if festival < 0 else FestivalRules.NAMES[world_id][festival]
		var market := UiHelpers.button(columns.sidebar, title, "Map_weekly", map.select_weekly, true)
		map.location_selected.connect(func(id: String) -> void:
			market.theme_type_variation = &"Button" if id == "weekly" else &"SecondaryButton")
	_enter_button = _sidebar_actions(columns.sidebar, "Betreten", "EnterButton", func() -> void: visit_requested.emit(_selected_location))
	_enter_button.disabled = true

func _select_location(id: String) -> void:
	_selected_location = id
	var notes := {"shop": "Möbel bauen, Preise festlegen und deine Auslage verkaufen.", "library": "Lernen und Rezepte für beide Läden kaufen.",
		"weekly": "Seltene Waren kaufen oder einen Stand mieten. Dein Laden bleibt heute zu."}
	if id == "weekly" and FestivalRules.scheduled(state.data.worlds[world_id].day) >= 0:
		notes.weekly = "Stadtfest mit Wettbewerb und Wochenmarkt. Dein Laden bleibt heute zu."
	elif id == "weekly" and not RestorationRules.offer(state, world_id).is_empty():
		notes.weekly = "Jost bietet Trödel an. Dein Laden bleibt heute zu."
	if id in ["smith", "sawmill", "tailor"]:
		var stock: Array[String] = []
		for material in GameCatalog.materials_for(world_id, id):
			stock.append(GameCatalog.name_for(material))
		_selection_label.text = MerchantDialogue.name_for(world_id, id) + "\n" + ", ".join(stock)
	else:
		_selection_label.text = UiHelpers.LOCATION_NAMES[id] + "\n" + notes[id]
	_enter_button.disabled = false

func _visit() -> void:
	%Heading.text = UiHelpers.LOCATION_NAMES[location_id]
	var columns := _reading_columns()
	var id_today := YearEvents.active(world_id, state.data.worlds[world_id].day)
	var copies := ArchiveStory.can_read(state, world_id)
	if not id_today.is_empty() or copies:
		var city := HBoxContainer.new()
		columns.body.add_child(city)
		if not id_today.is_empty():
			var stage := YearEvents.status(state, world_id, id_today)
			var action := "Stadtgeschehen   ·   " + str(YearEvents.EVENTS[id_today].title)
			UiHelpers.small_button(city, action, "YearButton", _open_reading.bind("Jahreschronik", id_today), stage not in ["start", "finish"])
		if copies:
			UiHelpers.small_button(city, "Rathausmappe", "ReadArchive", trade_requested.emit.bind("read_archive", []))
	trade_view = WeeklyView.new() if location_id == "weekly" else TradeView.new()
	trade_view.name = "TradeView"
	trade_view.state = state
	trade_view.world_id = world_id
	trade_view.location_id = location_id
	trade_view.learned_today = learned_today
	trade_view.notice = notice
	if location_id == "shop" and not view_memory.has("tab"):
		var stocked: bool = state.data.worlds[world_id].display.count(null) < 3 or not state.data.inventory.prototype_ids.is_empty()
		view_memory.tab = "Auslage" if stocked else "Herstellen"
	if location_id == "weekly" and state.data.weekly.rented and state.data.weekly.choice.is_empty() and not view_memory.has("introduced"):
		view_memory.introduced = true
		view_memory.tab = "Auftrag"
		view_memory.scroll = 0
		view_memory.focus = "Tab_Auftrag"
	trade_view.memory = view_memory
	trade_view.navigation = columns.sidebar
	trade_view.magic_requested.connect(func(id: String) -> void: _open_reading("Verzaubern", id))
	trade_view.journal_requested.connect(func(id: String) -> void: _open_reading("Omas Werkstattbuch", id))
	trade_view.command_requested.connect(func(action: String, arguments: Array) -> void: trade_requested.emit(action, arguments))
	trade_view.refresh_requested.connect(func() -> void: refresh_requested.emit())
	columns.body.add_child(trade_view)
	if location_id == "weekly" and state.data.weekly.rented and state.data.weekly.choice.is_empty():
		if view_memory.tab == "Auftrag":
			_sidebar_actions(columns.sidebar, "Antwort ausstehend", "AwaitChoice", func() -> void: pass).disabled = true
		else:
			_sidebar_actions(columns.sidebar, "Auftrag beantworten", "ReviewBeforeEnd", func() -> void:
				trade_view._change_tab("Auftrag"))
	else:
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
	sidebar.add_theme_constant_override("separation", 8)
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
	var first_visit: bool = not state.data.inheritance.is_empty() and state.data.worlds[world_id].day == 1
	if first_visit:
		%Heading.text = "Die Kredithaie sind da" if world_id == "real" else "Besuch von den Halsabschneidern"
		var demand := UiHelpers.debt(state.data.inheritance.amounts, world_id)
		UiHelpers.label(body, "„Deine Oma schuldet uns %s.“" % demand, 29)
		UiHelpers.label(body, "„Wir kommen an Tag 366 vor Ladenöffnung zurück. Dann nehmen wir das Geld. Fehlt auch nur ein bisschen, nehmen wir stattdessen den Laden auseinander.“", 22)
	var order: Dictionary = state.data.worlds[world_id].order
	var last_chance: bool = not order.is_empty() and order.due == state.data.worlds[world_id].day
	var rented: bool = location_id == "weekly" and state.data.weekly.rented
	if rented:
		%Heading.text = "Die Stände schließen"
		MarketCalendar.banner(body, world_id, 125)
		UiHelpers.label(body, WeeklyMarket.customer(state, world_id) + " hat sich an deinem Stand umgesehen.", 23)
		var reply: String = {
			"accept": "„Danke für die Zusage. Ich freue mich schon auf deine Arbeit!“",
			"negotiate": "„Abgemacht, der höhere Preis geht in Ordnung, wenn du in drei Tagen lieferst.“",
			"decline": "„Dann frage ich bei einer anderen Tischlerei nach.“",
			"delivered": "„Genau so habe ich mir das vorgestellt. Vielen Dank!“",
			"reminder": "„Ich habe den ganzen Tag auf die Lieferung gewartet.“",
			"farewell": "„Morgen ist dein letzter Handelstag. Viel Glück mit den Gläubigern!“"
		}.get(state.data.weekly.choice, "")
		UiHelpers.label(body, reply, 20, true)
	if last_chance:
		UiHelpers.label(body, "Die Lieferfrist ist verstrichen. Der nicht erfüllte Auftrag schadet deinem Ansehen.", 21)
	if (not rented and TownEvents.today(state, world_id).is_empty()) or event_id != "quiet":
		UiHelpers.label(body, event.title, 21 if first_visit or rented else 30)
		UiHelpers.label(body, event[world_id], 19 if first_visit or rented else 22, true)
	elif not rented:
		var news := TownEvents.today(state, world_id)
		UiHelpers.label(body, TownEvents.headline(news, world_id), 24)
		UiHelpers.label(body, TownEvents.description(news, world_id), 21, true)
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
	if sale.get("unique", false):
		var text := "Einzelstück verkauft. Der volle Verkaufspreis geht in deine Kasse." if sale.prototype_sold else "Das Einzelstück bleibt in deiner Auslage."
		UiHelpers.label(card, text, 20)
		return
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

func _sales_overview(body: Control, last: Dictionary) -> void:
	var total := 0
	var revenue := 0
	var lost: Array[String] = []
	var uniques: Array[String] = []
	for sale in last.sales:
		revenue += sale.revenue
		total += sale.sold
		if sale.prototype_sold:
			total += 1
			if sale.get("unique", false):
				uniques.append(str(sale.slot))
			else:
				lost.append(str(sale.slot))
	if total == 0:
		UiHelpers.label(body, "Heute hat niemand ein Möbelstück gekauft.", 20, true)
		return
	var row := HBoxContainer.new()
	body.add_child(row)
	var coins := ShopEffect.new()
	coins.name = "SaleEffect"
	row.add_child(coins)
	var text := "%d Stück verkauft · Erlös %s" % [total, UiHelpers.money(revenue, last.world_id == "fantasy")]
	var result := UiHelpers.label(row, text, 23)
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	result.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if not lost.is_empty():
		UiHelpers.label(body, "Für die Herstellung fehlte Geld. Prototyp verkauft auf Platz " + ", ".join(lost) + ".", 20)
	if not uniques.is_empty():
		UiHelpers.label(body, "Einzelstück verkauft auf Platz " + ", ".join(uniques) + ".", 20)

func _weekly_overview(body: Control, last: Dictionary) -> void:
	var market: Dictionary = last.weekly
	if market.rented:
		var sold := 0
		for slot in market.results:
			if slot.sold:
				sold += 1
		var row := HBoxContainer.new()
		body.add_child(row)
		if sold > 0:
			row.add_child(ShopEffect.new())
		var market_line := UiHelpers.label(row, "Marktstand · %d von %d Möbeln verkauft" % [sold, market.results.size()] if not market.results.is_empty() else "Der gemietete Stand blieb leer.", 21)
		market_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		market_line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		for slot in market.results:
			if not slot.sold:
				UiHelpers.label(body, "Platz %d · %s geht zurück ins Lager." % [slot.slot, GameCatalog.name_for(slot.recipe_id)], 18, true)
		if market.choice in ["accept", "negotiate"]:
			var order: Dictionary = state.data.worlds[last.world_id].order
			UiHelpers.label(body, "Auftrag · %s bis Tag %d" % [MarketCalendar.order_text(order), order.due], 20)
	if market.expired:
		UiHelpers.label(body, "Lieferfrist verpasst. Dein Ansehen ist gesunken.", 20)
	if not market.delivered.is_empty():
		UiHelpers.label(body, "Auftrag erfüllt · " + MarketCalendar.order_text(market.delivered), 20)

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
	if not new_pages.is_empty():
		var entry: String = "Neu im Werkstattbuch  ·  " + new_pages.back()
		if new_pages.size() > 1:
			entry += "  (+%d)" % (new_pages.size() - 1)
		UiHelpers.small_button(body, entry, "ReadNewPages", _open_reading.bind("Omas Werkstattbuch"))
	if last.location_id == "shop":
		for key in EnchantmentRules.IDS[last.world_id]:
			var job: Dictionary = state.data.magic.jobs.get(key, {})
			if job.get("followup", 0) == last.day:
				var response: String = EnchantmentRules.JOBS[key]["return"][job.choice]
				UiHelpers.label(body, "Wiedersehen   ·   " + response, 19).name = "MagicFollowup"
	if last.has("highlight"):
		var id: String = last.highlight.id
		var stage := "Zugesagt" if last.highlight.stage == "start" else "Geholfen"
		UiHelpers.small_button(body, "%s   ·   %s" % [stage, YearEvents.EVENTS[id].title], "YearOutcome", _open_reading.bind("Jahreschronik", id))
	if not last.get("sales", []).is_empty():
		_sales_overview(body, last)
	var festival: Dictionary = state.data.worlds[last.world_id].festival.entries.get(str(last.day), {})
	if not festival.is_empty():
		UiHelpers.label(body, FestivalRules.podium(festival), 22).name = "FestivalOutcome"
	if last.has("spirit"):
		UiHelpers.label(body, "%s   ·   „%s“" % [last.spirit.name, last.spirit.story], 19, true).name = "SpiritOutcome"
	if last.has("custom"):
		UiHelpers.label(body, CustomOrders.summary(last.custom), 19).name = "CustomOutcome"
	if last.has("chance"):
		UiHelpers.label(body, last.chance.title + "   ·   " + last.chance.name, 20).name = "ChanceOutcome"
		UiHelpers.label(body, "„%s“" % last.chance.story, 18, true)
	if last.has("weekly"):
		_weekly_overview(body, last)
	if last.has("regular"):
		var guest: Dictionary = last.regular
		var status: String = {"accepted": "Bestellung bis Tag %d" % guest.due, "declined": "Bitte abgelehnt",
			"delivered": "Geliefert für " + UiHelpers.money(guest.amount, last.world_id == "fantasy"), "expired": "Frist verpasst"}[guest.status]
		UiHelpers.label(body, "%s   ·   %s   ·   %s" % [guest.name, GameCatalog.name_for(guest.recipe_id), status], 20)
		UiHelpers.label(body, guest.story, 18, true)
	if last.has("reaction"):
		var feedback: Dictionary = last.reaction
		var quote := UiHelpers.label(body, "%s zu Platz %d   %s" % [feedback.speaker, feedback.slot, feedback.text], 19, true)
		quote.name = "CustomerReaction"
	_daily_balance(body, last)
	if not state.data.inheritance.is_empty() and last.day == 1:
		UiHelpers.label(body, "Omas Schulden · %s fällig an Tag 366 vor Ladenöffnung" % UiHelpers.debt(state.data.inheritance.amounts, last.world_id), 20)
	if last.has("town"):
		var news: String = last.town.id
		UiHelpers.label(body, TownEvents.title(news, last.world_id) + "   ·   " + TownEvents.description(news, last.world_id), 20)
		UiHelpers.label(body, TownEvents.outcome(news, last.town.slot, last.location_id), 18, true)
	if last.has("rival"):
		var rival: Dictionary = last.rival
		var message := "Bitte abgelehnt" if not rival.amount else "%d × %s für %s" % [rival.quantity, GameCatalog.name_for(rival.material_id), UiHelpers.money(rival.amount, last.world_id == "fantasy")]
		UiHelpers.label(body, rival.name + "   ·   " + message, 20).name = "RivalOutcome"
		UiHelpers.label(body, "„%s“" % rival.story, 18, true)
	if last.has("event_id") and (last.event_id != "quiet" or not last.has("town")):
		UiHelpers.label(body, "Ereignis: " + ChaosRules.EVENTS[last.event_id].title, 20)
		if last.location_id == "shop" and last.event_id != "quiet":
			UiHelpers.label(body, "Die heutige Nachfrage berücksichtigt die Reaktion der Kundschaft.", 18, true)
	if last.get("dumping", {}).get("recovered", false):
		UiHelpers.label(body, "Deine fairen Preise stärken das Vertrauen der Händler.", 19)
	if last.has("dumping") and not last.dumping.offers.is_empty():
		UiHelpers.label(body, "Andere Händler kritisieren deine niedrigen Verkaufspreise.", 20)
		if not last.dumping.raised_materials.is_empty():
			var materials: Array[String] = []
			for id in last.dumping.raised_materials:
				materials.append(GameCatalog.name_for(id))
			var reaction := "Die Händler haben höhere Preise angekündigt für: " if ended else "Ab dem nächsten Tag dieser Welt verlangen sie höhere Preise für: "
			UiHelpers.label(body, reaction + ", ".join(materials) + ".", 18, true)
	var transactions: Array = last.get("transactions", [])
	var sales: Array = last.get("sales", [])
	if last.location_id != "shop":
		UiHelpers.label(body, "Dein eigener Laden war heute geschlossen.", 18, true)
	elif sales.is_empty():
		UiHelpers.label(body, "Die Auslage war heute leer.", 20, true)
	var details := UiHelpers.column(body, 12)
	if GameSession.is_quiet_report(state, last) and (not transactions.is_empty() or not sales.is_empty()):
		details.hide()
		var toggle := UiHelpers.small_button(body, "Einzelheiten anzeigen", "ToggleDetailsButton", func() -> void:
			details.visible = not details.visible)
		details.visibility_changed.connect(func() -> void:
			toggle.text = "Einzelheiten ausblenden" if details.visible else "Einzelheiten anzeigen")
		body.move_child(toggle, details.get_index())
	for entry in transactions:
		var kind: String = entry.get("kind", "")
		var credit := WeeklyMarket.is_credit(kind)
		var amount := UiHelpers.money_change(entry.amount if credit else -entry.amount, entry.currency == "fantasy_pfennig")
		UiHelpers.label(details, "%s · %s · %s" % [WeeklyMarket.TRANSACTION_NAMES.get(kind, "Einkauf"), entry.label, amount], 20)
	for sale in sales:
		_sale_card(details, sale, last.world_id == "fantasy")
	var status := "Gespeichert"
	if ended:
		status += "\nPartie beendet"
	else:
		for id in GameState.WORLDS:
			var day: int = state.data.worlds[id].day
			var next := "Tag %d" % day
			if not state.data.inheritance.is_empty() and day == InheritanceRules.DUE_DAY:
				next = {"open": "Abrechnung", "paid": "gerettet", "lost": "verloren"}[state.data.inheritance.results[id]]
			status += "\n%s · %s" % [UiHelpers.WORLD_NAMES[id], next]
	UiHelpers.label(columns.sidebar, status, 18, true)
	_enter_button = _sidebar_actions(columns.sidebar, "Zum Spielende" if ended else "Nächste Runde", "GameOverButton" if ended else "NextRoundButton", func() -> void: next_requested.emit())

func _game_over() -> void:
	var body := UiHelpers.panel(%Content)
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	if state.ending() == "chaos":
		_chaos_ending(body)
	else:
		_debt_ending(body)
	UiHelpers.button(body, "Die letzte Seite in Omas Werkstattbuch", "ReadEpilogue", _open_reading.bind("Omas Werkstattbuch"), true).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	%BackButton.reparent(%Content)
	UiHelpers.button(%Content, "Neues Spiel", "NewGameButton", func() -> void: new_requested.emit(), true)

func _debt_ending(body: VBoxContainer) -> void:
	var contract: Dictionary = state.data.inheritance
	%ProgressLabel.text += "   /   Omas Erbe · " + InheritanceRules.NAMES[contract.difficulty]
	match state.ending():
		"good":
			%Heading.text = "Beide Läden gerettet"
			UiHelpers.label(body, "Omas Schulden sind bezahlt. Du schließt die Tür zur Werkstatt auf. Morgen werden auf beiden Seiten des Lagers wieder die ersten Kunden warten.", 24)
		"partial":
			%Heading.text = "Teilerfolg"
			var home := "in unserer Welt" if contract.results.real == "paid" else "in der Fantasywelt"
			UiHelpers.label(body, "Du bleibst %s. Als du die Tür zur anderen Welt zum letzten Mal schließt, gehört dieser Laden endgültig dir." % home, 24)
		"debt":
			%Heading.text = "Game Over"
			UiHelpers.label(body, "Beide Forderungen blieben offen. Die Gläubiger haben beide Läden samt Auslagen auseinandergenommen.", 24)
	for id in GameState.WORLDS:
		var result: String = contract.results[id]
		var status := {"paid": "bezahlt", "lost": "unbezahlt · Laden verloren", "abandoned": "freiwillig aufgegeben"}
		UiHelpers.label(body, "%s · %s · %s" % [UiHelpers.WORLD_NAMES[id], UiHelpers.debt(contract.amounts, id), status[result]], 20, true)

func _chaos_ending(body: VBoxContainer) -> void:
	%Heading.text = "Game Over"
	var names: Array[String] = []
	for world in state.chaos_defeat_worlds():
		names.append(UiHelpers.WORLD_NAMES[world])
	var affected := UiHelpers.label(body, " und ".join(names), 28)
	affected.name = "DefeatWorldsLabel"
	var reason := UiHelpers.label(body, "Die entstandene Unruhe hat den Weiterbetrieb deines Geschäfts unmöglich gemacht. Deine Reise als Händler zwischen den Welten ist zu Ende.", 22, true)
	reason.name = "DefeatReasonLabel"
