class_name LedgerView
extends VBoxContainer
## Read-only business results. Set state before adding the view to the tree.
var state: GameState
var _world := ""
var _book: Dictionary
var _filters: Dictionary = {}
var _toggle: Button
var _content: VBoxContainer
var _details: VBoxContainer
var _list: ItemList
var _bookings := false

const GREEN := Color("23594b")
const PURPLE := Color("755499")
const TEXT := Color("233b32")
const MUTED := Color("626e63")
const RED := Color("99442e")


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 10)
	var actions := _row(self, 10)
	for id in ["", "real", "fantasy"]:
		var title: String = UiHelpers.WORLD_NAMES.get(id, "Alle Besuche")
		var node_name: String = "Ledger" + ("All" if id.is_empty() else id.capitalize())
		var button := UiHelpers.button(actions, title, node_name, _filter.bind(id))
		_filters[id] = button
		button.add_theme_font_size_override("font_size", 19)
	_spacer(actions)
	_toggle = UiHelpers.button(actions, "Buchungen", "LedgerBookings", _toggle_bookings, true)
	_toggle.add_theme_font_size_override("font_size", 19)
	if state.data.ledger.migrated:
		UiHelpers.label(self, "Dieses Geschäftsbuch beginnt mit dem ersten abgeschlossenen Tag nach dem Update.", 17, true)
	_content = UiHelpers.column(self, 8)
	_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if not state.data.inheritance.is_empty():
		_settlement()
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
	for key in _filters:
		_filters[key].theme_type_variation = &"" if key == id else &"SecondaryButton"
	_book = LedgerRules.summarize(state.data.ledger.entries, id)
	_render()


func _toggle_bookings() -> void:
	_bookings = not _bookings
	_render()


func _render() -> void:
	_clear(_content)
	_toggle.text = "Übersicht" if _bookings else "Buchungen"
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
	elif _bookings:
		_show_bookings()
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
	var parts: Array[String] = ["Abrechnung an Tag %d" % InheritanceRules.DUE_DAY]
	var contract: Dictionary = state.data.inheritance
	for id in GameState.WORLDS:
		var amount := UiHelpers.debt(contract.amounts, id)
		match contract.results[id]:
			"paid": parts.append(amount + " bezahlt")
			"lost": parts.append(amount + " unbezahlt")
			"abandoned": parts.append(UiHelpers.WORLD_NAMES[id] + " aufgegeben")
			_: parts.append(amount + " offen")
	var label := UiHelpers.label(self, "   ·   ".join(parts), 18, true)
	label.name = "LedgerSettlement"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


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
		if key in ["stall", "orders", "rent"] and entry.size() == LedgerRules.WIDTH:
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


func _cell(grid: GridContainer, text: String, first: bool, color: Color = TEXT) -> void:
	var label := UiHelpers.label(grid, text, 18)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if first else HORIZONTAL_ALIGNMENT_RIGHT
	label.add_theme_color_override("font_color", color)
