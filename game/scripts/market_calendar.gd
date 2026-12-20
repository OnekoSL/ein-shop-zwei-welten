class_name MarketCalendar
extends VBoxContainer
## Each column follows its own world's clock. Looking at the calendar costs no day.

const BANNERS := {"real": "res://assets/wochenmarkt-alltag.png", "fantasy": "res://assets/wochenmarkt-magie.png"}
const GREEN := Color("245748")
const PURPLE := Color("533c70")
const GOLD := Color("ffdf99")
const PAPER := Color("fff9ed")

var state: GameState


static func banner(parent: Control, world: String, height: int, festival := -1) -> TextureRect:
	var result := TextureRect.new()
	result.texture = load(FestivalRules.banner(world, festival) if festival >= 0 else BANNERS[world])
	result.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	result.custom_minimum_size.y = height
	result.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	result.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	result.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(result)
	if height >= 125 and festival < 0:
		var flags := MarketFlags.new()
		flags.magic = world == "fantasy"
		result.add_child(flags)
	return result


static func upcoming(state_now: GameState, world: String) -> String:
	var data: Dictionary = state_now.data.worlds[world]
	var active: int = data.day
	var next_market: int = active + posmod(-active, 7)
	var note := "Heute Wochenmarkt" if next_market == active else "Wochenmarkt an Tag %d" % next_market
	if not state_now.data.inheritance.is_empty() and next_market >= InheritanceRules.DUE_DAY:
		note = "Kein weiterer Markt"
	var index := FestivalRules.scheduled(active)
	if index >= 0:
		note = "Heute " + FestivalRules.NAMES[world][index]
	if not data.order.is_empty():
		note += "   ·   Auftrag bis Tag %d" % data.order.due
	return note


static func order_text(order: Dictionary) -> String:
	return "%s aus %s" % [GameCatalog.name_for(order.recipe_id), GameCatalog.name_for(order.material_id)]


func _ready() -> void:
	size_flags_vertical = SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 10)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiHelpers.keyboard_scroll(scroll)
	add_child(scroll)
	var columns := HBoxContainer.new()
	columns.size_flags_vertical = SIZE_EXPAND_FILL
	columns.size_flags_horizontal = SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 20)
	scroll.add_child(columns)
	for id in GameState.WORLDS:
		_world(columns, id)
	UiHelpers.label(self, "Nur die besuchte Welt zählt weiter. Am Markttag kannst du auf der Stadtkarte den Wochenmarkt wählen.", 19, true)


func _world(parent: Control, id: String) -> void:
	var world: Dictionary = state.data.worlds[id]
	var today: int = world.day
	var contract: Dictionary = state.data.inheritance
	var fantasy := id == "fantasy"
	var accent := PURPLE if fantasy else GREEN
	var column := UiHelpers.panel(parent)
	column.add_theme_constant_override("separation", 8)
	var personal: Dictionary = world.regulars.order
	var fair := FestivalRules.upcoming(state, id)
	var index := FestivalRules.scheduled(fair)
	var show_fair := fair > 0 and state.ending().is_empty()
	banner(column, id, 42 if show_fair else (95 if personal.is_empty() else 48), index if show_fair else -1)
	var heading := UiHelpers.label(column, UiHelpers.WORLD_NAMES[id] + "   ·   Tag %d" % today, 25)
	heading.add_theme_color_override("font_color", accent)
	if not state.ending().is_empty() or (not contract.is_empty() and today >= InheritanceRules.DUE_DAY):
		var message := "Diese Partie ist beendet."
		if state.ending().is_empty():
			message = "Die Abrechnung steht an." if contract.results[id] == "open" else "Dieser Laden ist abgerechnet."
		UiHelpers.label(column, message, 20)
		return
	_seasons(column, today, accent)
	for i in 4:
		var key: String = YearEvents.IDS[id][i]
		var until := YearEvents.last_day(id, key)
		if today <= until:
			var title: String = YearEvents.EVENTS[key].title
			var dates := "Tag %d–%d" % [YearEvents.DAYS[id][i], until]
			var project := UiHelpers.label(column, dates + "   ·   " + title, 18)
			project.name = "YearDate_" + id
			project.add_theme_color_override("font_color", accent)
			break
	if show_fair:
		var info := UiHelpers.label(column, "Tag %d   ·   %s" % [fair, FestivalRules.NAMES[id][index]], 19)
		info.name = "FestivalDate_" + id
		info.add_theme_color_override("font_color", accent)
		UiHelpers.label(column, FestivalRules.tip(id, index), 16, true)
	var grid := GridContainer.new()
	grid.columns = 7
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	column.add_child(grid)
	var custom_dates := {}
	if fantasy:
		for guest_id in world.custom:
			var item: Dictionary = world.custom[guest_id]
			if item.delivery.is_empty() and item.due >= today:
				var names: Array = custom_dates.get(item.due, [])
				names.append(SpiritGuests.profile(guest_id).name)
				custom_dates[item.due] = names
	var beginning := today - posmod(today - 1, 7)
	for day in range(beginning, beginning + 14):
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = SIZE_EXPAND_FILL
		panel.custom_minimum_size.y = 58
		var cell := StyleBoxFlat.new()
		cell.set_corner_radius_all(7)
		var past := day < today
		var closed := not contract.is_empty() and day >= InheritanceRules.DUE_DAY
		var due: bool = (not world.order.is_empty() and world.order.due == day) or (not personal.is_empty() and personal.due == day)
		due = due or custom_dates.has(day)
		var tag := "Heute" if day == today else ""
		if fantasy and not SpiritGuests.visitor(day).is_empty():
			tag = SpiritGuests.profile(SpiritGuests.visitor(day)).name
		if WeeklyMarket.is_open(day):
			tag = "Markt"
		if FestivalRules.scheduled(day) >= 0:
			tag = "Fest"
		if due:
			tag = "Frist"
		if closed:
			tag = "Fällig" if day == InheritanceRules.DUE_DAY else ""
		cell.bg_color = GOLD if not tag.is_empty() and not past else Color("eee9dd")
		if due:
			cell.bg_color = Color("ffc19e")
		if day == today:
			cell.bg_color = accent
		panel.add_theme_stylebox_override("panel", cell)
		grid.add_child(panel)
		var line := UiHelpers.column(panel, 0)
		line.alignment = BoxContainer.ALIGNMENT_CENTER
		var number := str(day) if not closed or day == InheritanceRules.DUE_DAY else "–"
		for label in [UiHelpers.label(line, number, 19), UiHelpers.label(line, tag, 14)]:
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.add_theme_color_override("font_color", PAPER if day == today else (Color("787770") if past else accent))
	UiHelpers.label(column, upcoming(state, id), 19)
	if not RestorationRules.offer(state, id).is_empty():
		UiHelpers.label(column, "Heute am Brunnen · Jost hat ein Fundstück dabei.", 17, true)
	if not personal.is_empty():
		var piece := order_text(personal) if personal.personal else GameCatalog.name_for(personal.recipe_id)
		UiHelpers.label(column, "%s   ·   %s bis Tag %d" % [personal.name, piece, personal.due], 18)
		UiHelpers.label(column, "Über „Stammgäste“ im Laden oder am Stand abgeben.", 16, true)
	for date in custom_dates:
		UiHelpers.label(column, "Maßanfertigung   ·   %s bis Tag %d" % [", ".join(custom_dates[date]), date], 18)
	var order: Dictionary = world.order
	if not order.is_empty():
		UiHelpers.label(column, order_text(order) + "   ·   Restzahlung " + UiHelpers.money(order.total - order.advance, fantasy), 19)
		UiHelpers.label(column, "Unter „Auftrag“ abgeben. Verzug schadet deinem Ansehen.", 17, true)
	elif personal.is_empty() and custom_dates.is_empty():
		UiHelpers.label(column, "Kein offener Auftrag. Auf dem Wochenmarkt kannst du einen Stand mit drei Plätzen mieten.", 18, true)
	if not contract.is_empty():
		UiHelpers.label(column, "Tag 366   ·   " + UiHelpers.debt(contract.amounts, id) + " fällig", 18, true)


func _seasons(column: Control, day: int, accent: Color) -> void:
	var strip := HBoxContainer.new()
	column.add_child(strip)
	for season in Seasons.NAMES.size():
		var current := season == Seasons.index(day)
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = SIZE_EXPAND_FILL
		var frame := StyleBoxFlat.new()
		frame.bg_color = Seasons.COLORS[season]
		frame.set_corner_radius_all(6)
		frame.set_border_width_all(2 if current else 0)
		frame.border_color = accent
		panel.add_theme_stylebox_override("panel", frame)
		strip.add_child(panel)
		var label := UiHelpers.label(panel, "%s\n%s" % [Seasons.NAMES[season], Seasons.dates(day, season)], 16)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_color_override("font_color", accent)
