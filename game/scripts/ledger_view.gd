class_name LedgerView
extends VBoxContainer
## Read-only business results. Set state before adding the view to the tree.
var state: GameState
var _world := ""
var _book: Dictionary
var _filters: Dictionary = {}
var _periods: Dictionary = {}
var _tabs: Dictionary = {}
var _days := 0
var _tab := "Overview"
var _settlement_label: Label
var _content: VBoxContainer
var _details: VBoxContainer
var _list: ItemList

const GREEN := Color("23594b")
const PURPLE := Color("755499")
const TEXT := Color("233b32")
const MUTED := Color("626e63")
const RED := Color("99442e")


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 10)
	var actions := HFlowContainer.new()
	actions.add_theme_constant_override("h_separation", 26)
	actions.add_theme_constant_override("v_separation", 8)
	add_child(actions)
	var tabs := _row(actions, 6)
	var worlds := _row(actions, 6)
	var periods := _row(actions, 6)
	for id in ["Overview", "Products", "Bookings"]:
		var title: String = {"Overview": "Übersicht", "Products": "Produkte", "Bookings": "Buchungen"}[id]
		_tabs[id] = UiHelpers.small_button(tabs, title, "Ledger" + id, _change_tab.bind(id))
	for id in ["", "real", "fantasy"]:
		var title: String = UiHelpers.WORLD_NAMES.get(id, "Beide Welten")
		var node_name: String = "Ledger" + ("All" if id.is_empty() else id.capitalize())
		_filters[id] = UiHelpers.small_button(worlds, title, node_name, _filter.bind(id))
	for days in [0, 7, 28]:
		var title := "Gesamt" if days == 0 else "%d Tage" % days
		var button := UiHelpers.small_button(periods, title, "LedgerDays" + ("All" if days == 0 else str(days)), _period.bind(days))
		button.tooltip_text = "Alle erfassten Besuche" if days == 0 else "Die letzten %d abgeschlossenen Tage je Welt" % days
		_periods[days] = button
	if state.data.ledger.migrated:
		UiHelpers.label(self, "Dieses Geschäftsbuch beginnt mit dem ersten abgeschlossenen Tag nach dem Update.", 17, true)
	_content = UiHelpers.column(self, 8)
	_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if not state.data.inheritance.is_empty():
		_settlement_label = UiHelpers.label(self, "", 18, true)
		_settlement_label.name = "LedgerSettlement"
		_settlement_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_filter("")


func _row(parent: Control, separation: int = 12) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", separation)
	parent.add_child(row)
	return row


func _spacer(parent: Control) -> void:
	var space := Control.new()
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(space)


func _clear(parent: Control) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()


func _filter(id: String) -> void:
	_world = id
	_book = LedgerRules.summarize(state.data.ledger.entries, id, _days)
	_render()


func _period(days: int) -> void:
	_days = days
	_filter(_world)


func _change_tab(id: String) -> void:
	_tab = id
	_render()


func _mark(group: Dictionary, selected: Variant) -> void:
	for key in group:
		var button: Button = group[key]
		var type := &"Button" if key == selected else &"SecondaryButton"
		button.theme_type_variation = type if key != selected else &""
		for style in ["normal", "hover", "pressed"]:
			var box := get_theme_stylebox(style, type).duplicate() as StyleBoxFlat
			box.set_content_margin_all(7)
			box.content_margin_left = 12
			box.content_margin_right = 12
			button.add_theme_stylebox_override(style, box)


func _render() -> void:
	_clear(_content)
	_mark(_filters, _world)
	_mark(_periods, _days)
	_mark(_tabs, _tab)
	if _settlement_label:
		_settlement()
	if _book.entries.is_empty():
		var empty := _panel(_content, GREEN)
		empty.alignment = BoxContainer.ALIGNMENT_CENTER
		var heading := UiHelpers.label(empty, "Noch keine Buchungen", 27)
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var text := "Mit dem Tagesabschluss erscheinen hier die Einnahmen und Ausgaben deines Geschäfts."
		if not _world.is_empty():
			text = "Für diese Welt wurde bisher kein Tagesabschluss erfasst."
		elif not state.ending().is_empty():
			text = "Für diese Partie liegen keine aufgezeichneten Tagesabschlüsse vor."
		UiHelpers.label(empty, text, 19, true).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	elif _tab == "Bookings":
		_show_bookings()
	elif _tab == "Products":
		_show_products()
	else:
		var scroll := _scroll(_content)
		var cards := _row(scroll, 18)
		cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_account(cards, _book.eur_cent, false)
		_account(cards, _book.fantasy_pfennig, true)


func _scroll(parent: Control) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiHelpers.keyboard_scroll(scroll)
	parent.add_child(scroll)
	return scroll


func _panel(parent: Control, accent: Color) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.theme_type_variation = &"ItemPanel"
	parent.add_child(panel)
	var style := panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	style.border_color = accent
	style.bg_color = Color("fbf8fc") if accent == PURPLE else Color("f9faf5")
	panel.add_theme_stylebox_override("panel", style)
	return UiHelpers.column(panel, 5)


func _account(parent: Control, account: Dictionary, fantasy: bool) -> void:
	var accent := PURPLE if fantasy else GREEN
	var card := _panel(parent, accent)
	# Display the same rows on both sides, including zeros, to align currencies.
	var show_stall: bool = _book.eur_cent.stall > 0 or _book.fantasy_pfennig.stall > 0
	var show_orders: bool = _book.eur_cent.orders > 0 or _book.fantasy_pfennig.orders > 0
	var show_rent: bool = _book.eur_cent.rent > 0 or _book.fantasy_pfennig.rent > 0
	var compact := show_stall or show_orders or show_rent
	if compact:
		card.add_theme_constant_override("separation", 2)
	var header := _row(card)
	var currency := UiHelpers.label(header, "SILBERGROSCHEN" if fantasy else "EURO", 16)
	currency.autowrap_mode = TextServer.AUTOWRAP_OFF
	currency.add_theme_color_override("font_color", accent)
	_spacer(header)
	var label := UiHelpers.label(header, "Betriebsergebnis", 17, true)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	var profit := UiHelpers.label(card, UiHelpers.money_change(account.profit, fantasy), 28)
	profit.name = "LedgerSilverProfit" if fantasy else "LedgerEuroProfit"
	profit.add_theme_color_override("font_color", RED if account.profit < 0 else accent)
	var chart := LedgerChart.new()
	chart.name = "LedgerSilverChart" if fantasy else "LedgerEuroChart"
	chart.history = account.history
	chart.entries = _book.entries
	chart.accent = accent
	chart.fantasy = fantasy
	chart.custom_minimum_size.y = 90 if compact else 112
	chart.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_child(chart)
	_line(card, "Einnahmen", account.income, fantasy, true)
	_line(card, "Ladenverkäufe", account.sales, fantasy)
	_line(card, "Rohstoffverkäufe", account.resale, fantasy)
	if show_stall:
		_line(card, "Standverkäufe", account.stall, fantasy)
	if show_orders:
		_line(card, "Aufträge", account.orders, fantasy)
	_line(card, "Ausgaben", account.expenses, fantasy, true)
	_line(card, "Materialeinkäufe", account.purchases, fantasy)
	_line(card, "Herstellung", account.production, fantasy)
	_line(card, "Rezepte", account.recipes, fantasy)
	if show_rent:
		_line(card, "Standmiete", account.rent, fantasy)


func _line(card: Control, title: String, amount: int, fantasy: bool, subtotal: bool = false) -> void:
	var row := _row(card)
	var font_size := 20 if subtotal else 17
	var label := UiHelpers.label(row, title if subtotal else "    " + title, font_size, not subtotal)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var value := UiHelpers.label(row, UiHelpers.money(amount, fantasy), font_size, not subtotal)
	value.autowrap_mode = TextServer.AUTOWRAP_OFF


func _settlement() -> void:
	var parts: Array[String] = []
	var contract: Dictionary = state.data.inheritance
	for id in GameState.WORLDS:
		if not _world.is_empty() and _world != id:
			continue
		var amount := UiHelpers.debt(contract.amounts, id)
		var target := LedgerRules.daily_target(state, id)
		match contract.results[id]:
			"paid": parts.append(amount + " bezahlt")
			"lost": parts.append(amount + " unbezahlt")
			"abandoned": parts.append(UiHelpers.WORLD_NAMES[id] + " aufgegeben")
			_:
				if target.is_empty():
					parts.append(amount + " offen")
				elif target.shortfall == 0:
					parts.append(amount + " gedeckt")
				elif target.days == 0:
					parts.append("Heute fällig · " + UiHelpers.money(target.shortfall, id == "fantasy") + " fehlen")
				else:
					parts.append("Noch %s Gewinn pro Tag · %d %s" % [UiHelpers.money(target.daily, id == "fantasy"),
						target.days, "Tag" if target.days == 1 else "Tage"])
	_settlement_label.text = "Omas Erbe   /   " + "      •      ".join(parts)
	_settlement_label.tooltip_text = "Benötigter Tagesgewinn bis Tag %d, aus aktuellem Kassenstand und verbleibenden Welttagen." % InheritanceRules.DUE_DAY


func _show_bookings() -> void:
	var columns := _row(_content, 16)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list = ItemList.new()
	_list.name = "LedgerList"
	_list.custom_minimum_size.x = 330
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.size_flags_stretch_ratio = 0.65
	_list.add_theme_font_size_override("font_size", 18)
	_list.add_theme_color_override("font_color", TEXT)
	_list.add_theme_color_override("font_selected_color", Color.WHITE)
	_list.add_theme_constant_override("v_separation", 7)
	var panel := get_theme_stylebox("panel", "ItemPanel").duplicate() as StyleBoxFlat
	panel.bg_color = Color("f7f8f2")
	_list.add_theme_stylebox_override("panel", panel)
	var active := StyleBoxFlat.new()
	active.bg_color = GREEN
	active.set_corner_radius_all(4)
	for key in ["selected", "selected_focus"]:
		_list.add_theme_stylebox_override(key, active)
	columns.add_child(_list)
	for i in range(_book.entries.size() - 1, -1, -1):
		var entry: Array = _book.entries[i]
		var world: String = entry[LedgerRules.WORLD]
		var day: int = entry[LedgerRules.DAY]
		var place: String = UiHelpers.LOCATION_NAMES[entry[LedgerRules.PLACE]]
		var prefix: String = (UiHelpers.WORLD_NAMES[world] + "  ·  ") if _world.is_empty() else ""
		_list.add_item("%sTag %d  ·  %s" % [prefix, day, place])
	_details = UiHelpers.column(_scroll(columns), 6)
	_details.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.item_selected.connect(_select_entry)
	_list.select(0)
	_select_entry(0)


func _select_entry(index: int) -> void:
	_clear(_details)
	var entry: Array = _book.entries[_book.entries.size() - 1 - index]
	var world: String = entry[LedgerRules.WORLD]
	var card := _panel(_details, PURPLE if world == "fantasy" else GREEN)
	UiHelpers.label(card, "%s  ·  Tag %d" % [UiHelpers.WORLD_NAMES[world], entry[LedgerRules.DAY]], 18, true)
	UiHelpers.label(card, UiHelpers.LOCATION_NAMES[entry[LedgerRules.PLACE]], 25)
	var result := LedgerRules.summarize([entry])
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	card.add_child(grid)
	_cell(grid, "Buchung", true)
	_cell(grid, "Euro", false, GREEN)
	_cell(grid, "Silbergroschen", false, PURPLE)
	for pair in [["sales", "Ladenverkäufe"], ["resale", "Rohstoffverkäufe"], ["stall", "Standverkäufe"],
		["orders", "Aufträge"], ["purchases", "Materialeinkäufe"], ["production", "Herstellung"],
		["recipes", "Rezepte"], ["rent", "Standmiete"], ["profit", "Tagesergebnis"]]:
		var key: String = pair[0]
		if key in ["stall", "orders", "rent"] and entry.size() < LedgerRules.MARKET_WIDTH:
			continue
		var total := key == "profit"
		_cell(grid, pair[1], true, TEXT if total else MUTED)
		for fantasy in [false, true]:
			var account: Dictionary = result.fantasy_pfennig if fantasy else result.eur_cent
			var value: int = account[key]
			if key in ["purchases", "production", "recipes", "rent"]:
				value = -value
			var amount := UiHelpers.money_change(value, fantasy) if value != 0 or total else "–"
			_cell(grid, amount, false, RED if value < 0 else (TEXT if total else MUTED))
	if LedgerRules.has_offers(entry) and not entry.back().is_empty():
		UiHelpers.label(card, "Angebote und Absatz", 19)
		for offer in entry.back():
			var prototype := ChaosRules.prototype_from_key(offer[LedgerRules.VARIANT])
			var text := "%s · %s" % [GameCatalog.name_for(prototype.recipe_id), _materials(prototype)]
			UiHelpers.label(card, text, 17)
			var sold := "%d verkauft" % offer[LedgerRules.UNITS] if offer[LedgerRules.UNITS] else "Kein Verkauf"
			UiHelpers.label(card, "%s · %s je Stück" % [sold, UiHelpers.money(offer[LedgerRules.PRICE], world == "fantasy")], 17, true)


func _cell(grid: GridContainer, text: String, first: bool, color: Color = TEXT) -> void:
	var label := UiHelpers.label(grid, text, 18)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if first else HORIZONTAL_ALIGNMENT_RIGHT
	label.add_theme_color_override("font_color", color)


func _materials(prototype: Dictionary) -> String:
	if RestorationRules.is_find(prototype.recipe_id):
		return "Restauriert · " + GameCatalog.name_for(prototype.material_ids[0])
	var names: Array[String] = []
	for group in GameCatalog.RECIPES[prototype.recipe_id].groups:
		for id in prototype.material_ids:
			var material := GameCatalog.material(id)
			if material.group == group:
				var title: String = material.name
				if id in ["real_iron_nails", "fantasy_iron_nails"]:
					title += " (%s)" % UiHelpers.WORLD_NAMES[material.world]
				names.append(title)
	return " · ".join(names)


func _show_products() -> void:
	var caption := "Nach Absatz je Welt. Jeder belegte Platz zählt pro Öffnungstag als ein Angebot. Ø zeigt die Stückzahl pro Angebot."
	UiHelpers.label(_content, caption, 17, true)
	var columns := _row(_scroll(_content), 16)
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for world in GameState.WORLDS:
		if not _world.is_empty() and _world != world:
			continue
		var fantasy: bool = world == "fantasy"
		var accent := PURPLE if fantasy else GREEN
		var stats := LedgerRules.products(_book.entries, world)
		var column := UiHelpers.column(columns, 10)
		var heading := _row(column)
		var title := UiHelpers.label(heading, UiHelpers.WORLD_NAMES[world], 22)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.add_theme_color_override("font_color", accent)
		var summary := UiHelpers.label(heading, "%d Stück · %s Umsatz" % [stats.units, UiHelpers.money(stats.revenue, fantasy)], 17, true)
		summary.autowrap_mode = TextServer.AUTOWRAP_OFF
		summary.name = "LedgerUnits" + world.capitalize()
		if stats.missing:
			UiHelpers.label(column, "Ältere Buchungen enthalten nur Geldbeträge. Der Vergleich beginnt mit den ersten erfassten Angeboten.", 17, true)
		if stats.items.is_empty():
			UiHelpers.label(column, "Für diesen Zeitraum sind keine Angebote erfasst.", 18)
			continue
		var high: int = stats.items.front().units
		var low: int = stats.items.back().units
		for item in stats.items:
			_product(column, item, high, low, fantasy)


func _product(parent: Control, item: Dictionary, high: int, low: int, fantasy: bool) -> void:
	var accent := PURPLE if fantasy else GREEN
	var card := _panel(parent, accent)
	card.get_parent().size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var heading := _row(card, 9)
	var art := FurnitureArt.new()
	art.prototype = item.prototype
	art.custom_minimum_size = Vector2(62, 70)
	heading.add_child(art)
	var nameplate := UiHelpers.column(heading, 2)
	var title := _row(nameplate, 8)
	var recipe := UiHelpers.label(title, GameCatalog.name_for(item.prototype.recipe_id), 20)
	recipe.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if high > low and item.units in [high, low]:
		var badge := UiHelpers.label(title, "Stärkster Absatz" if item.units == high else "Schwächster Absatz", 16)
		badge.autowrap_mode = TextServer.AUTOWRAP_OFF
		badge.add_theme_color_override("font_color", accent if item.units == high else RED)
	UiHelpers.label(nameplate, _materials(item.prototype), 16, true)
	var total := UiHelpers.label(nameplate, "%d verkauft · %s Umsatz" % [item.units, UiHelpers.money(item.revenue, fantasy)], 18)
	total.add_theme_color_override("font_color", accent)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 5)
	card.add_child(grid)
	for key in ["Zuletzt", "Stückpreis", "Angebote", "Verkauft", "Ø"]:
		_price_cell(grid, key, key == "Zuletzt", MUTED)
	for price in item.prices:
		var place := "Stand" if price.place == "weekly" else "Laden"
		var day := _price_cell(grid, "%s · Tag %d" % [place, price.last], true)
		day.tooltip_text = "Erstes Angebot zu diesem Preis im Zeitraum an Tag %d" % price.first
		_price_cell(grid, UiHelpers.money(price.price, fantasy), false)
		_price_cell(grid, str(price.offers), false)
		_price_cell(grid, str(price.units), false, accent if price.units else RED)
		_price_cell(grid, ("%.2f" % (float(price.units) / price.offers)).replace(".", ","), false)


func _price_cell(grid: GridContainer, text: String, first: bool, tint: Color = TEXT) -> Label:
	var label := UiHelpers.label(grid, text, 16)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if first else HORIZONTAL_ALIGNMENT_RIGHT
	label.add_theme_color_override("font_color", tint)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	return label
