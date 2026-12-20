class_name WeeklyView
extends TradeView
## A market visit shares the normal trade command path and ends only on request.

const PORTRAITS := {
	"real": "res://assets/markthaendler-alltag.png",
	"fantasy": "res://assets/markthaendler-magie.png"
}

func _amount(value: int) -> String:
	return UiHelpers.money(value, world_id == "fantasy")


func _populate() -> void:
	var market: Dictionary = state.data.weekly
	var rent := WeeklyMarket.rent(world_id)
	var hint := "Standmiete " + _amount(rent) if not market.rented else "Stand gemietet · %d von 3 belegt" % (3 - market.slots.count(null))
	UiHelpers.label(navigation, hint, 18)
	UiHelpers.label(navigation, "Dein Laden bleibt heute zu.", 17, true)
	match memory.tab:
		"Marktgasse": _offers()
		"Trödel": RestorationView.dealer(self)
		"Stadtfest": FestivalView.fair(self)
		"Mein Stand": _stall()
		"Auftrag": _commission()
		"Markt": _market()
		"Stammgäste": CustomerView.show_guests(self)


func _offers() -> void:
	var index := FestivalRules.scheduled(state.data.worlds[world_id].day)
	var panorama := MarketCalendar.banner(_body, world_id, 200, index)
	if index >= 0:
		UiHelpers.small_button(_body, FestivalRules.NAMES[world_id][index] + "   ·   Zum Wettbewerb", "OpenFestival", _change_tab.bind("Stadtfest"), false)
	CustomerView.invite(self, panorama)
	if not RestorationRules.offer(state, world_id).is_empty():
		UiHelpers.small_button(_body, "Heute am Brunnen  ·  Zum Trödelhändler", "VisitDealer", _change_tab.bind("Trödel"), false)
	var cards := _row(_body)
	var sheet := load(PORTRAITS[world_id]) as Texture2D
	var cell := sheet.get_size() / Vector2(3, 2)
	for deal in WeeklyMarket.offers(state, world_id):
		var panel := PanelContainer.new()
		panel.theme_type_variation = &"ItemPanel"
		panel.size_flags_horizontal = SIZE_EXPAND_FILL
		var frame := panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
		frame.set_content_margin_all(12)
		var magic := world_id == "fantasy"
		frame.bg_color = Color("fbf6fc") if magic else Color("fffaf1")
		frame.border_color = MarketCalendar.PURPLE if magic else MarketCalendar.GREEN
		panel.add_theme_stylebox_override("panel", frame)
		cards.add_child(panel)
		var card := UiHelpers.column(panel, 6)
		var row := _row(card)
		var region := AtlasTexture.new()
		region.atlas = sheet
		region.region = Rect2(Vector2(deal.merchant % 3, floori(deal.merchant / 3.0)) * cell, cell).grow(-2)
		var portrait := TextureRect.new()
		portrait.name = "MarketPortrait_%d" % deal.merchant
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.custom_minimum_size = Vector2(95, 95)
		portrait.texture = region
		row.add_child(portrait)
		var who := UiHelpers.column(row, 5)
		who.alignment = BoxContainer.ALIGNMENT_CENTER
		UiHelpers.label(who, deal.name, 22)
		UiHelpers.label(who, "Noch %d" % deal.stock if deal.stock else "Vergriffen", 17, true)
		var item := GameCatalog.material(deal.id)
		UiHelpers.label(card, item.name, 21)
		var category: String = {"wood": "Holz", "nails": "Beschläge", "fabric": "Bezug"}[item.group]
		UiHelpers.label(card, "%s · Lager %d" % [category, state.data.inventory.materials.get(deal.id, 0)], 16, true)
		var info := UiHelpers.label(card, item.description, 16, true)
		info.size_flags_vertical = SIZE_EXPAND_FILL
		var action := UiHelpers.small_button(card, "Kaufen · " + _amount(deal.price), "WeeklyBuy_" + deal.id,
			func() -> void: command_requested.emit("buy_weekly", [deal.id, 1]), false)
		action.disabled = deal.stock <= 0
		action.tooltip_text = "Ein Posten für das gemeinsame Lager"
	UiHelpers.label(_body, "Schon eine dieser Zutaten macht das Möbel zum Einzelstück. Die Händler kaufen ihre Marktwaren nicht zurück.", 18, true)


func _stall() -> void:
	var market: Dictionary = state.data.weekly
	var panorama := MarketCalendar.banner(_body, world_id, 126 if market.rented else 205)
	CustomerView.invite(self, panorama)
	var visitor := WeeklyMarket.customer(state, world_id)
	var preference := WeeklyMarket.preference(state, world_id)
	var welcome := _card(visitor + " sucht " + preference)
	if not market.rented:
		UiHelpers.label(welcome, "Miete für heute drei Plätze. Du kannst fertige Möbel aus dem gemeinsamen Lager verkaufen und zusätzlich einen Kundenauftrag übernehmen.", 19)
		UiHelpers.label(welcome, "Die Miete wird sofort fällig. Unverkaufte Waren kommen am Abend ins Lager zurück.", 18, true)
		UiHelpers.button(welcome, "Stand mieten · " + _amount(WeeklyMarket.rent(world_id)), "RentStall",
			func() -> void: command_requested.emit("rent_stall", []))
		return
	if market.choice.is_empty():
		UiHelpers.label(welcome, "Jemand hat eine Bitte an dich. Entscheide vor dem Tagesabschluss, ob du den Auftrag annimmst.", 19)
		UiHelpers.small_button(welcome, "Zum Auftrag", "ReviewOrder", _change_tab.bind("Auftrag"), false)
	else:
		var message: String = {
			"farewell": "Dein letzter Markttag vor der Abrechnung. Heute gibt es keinen neuen Auftrag.",
			"decline": "Du hast den Auftrag abgelehnt. Dein Stand bleibt geöffnet.",
			"reminder": "Heute ist die letzte Gelegenheit, deine Bestellung abzugeben.",
			"delivered": "Deine Bestellung ist ausgeliefert. Die Restzahlung liegt in deiner Kasse."
		}.get(market.choice, "Den Liefertermin findest du im Kalender.")
		UiHelpers.label(welcome, message, 18, true)
	UiHelpers.label(welcome, "Jedes ausgestellte Möbel gibt es nur einmal. Die Kundschaft entscheidet am Abend anhand deines Preises.", 18, true)
	for index in 3:
		_stall_slot(index, market.slots[index])


func _stall_slot(index: int, slot: Variant) -> void:
	var card := _card("Standplatz %d" % (index + 1))
	var key := "StallPrice_%d" % index
	if slot == null:
		var choices: Array = state.data.inventory.prototype_ids + RestorationRules.for_sale(state)
		if choices.is_empty():
			UiHelpers.label(card, "Keine weiteren Möbel im Lager.", 18, true)
			return
		var labels: Array = []
		for id in choices:
			labels.append(_piece_name(id))
		var selector := _select(card, "StallChoice_%d" % index, choices, labels)
		var row := _row(card)
		var edit := _price_input(row, key)
		UiHelpers.button(row, "Anbieten", "StallOffer_%d" % index, func() -> void:
			command_requested.emit("stall_exhibit", [selector.get_selected_metadata(), index, parse_price(edit.text)]))
		return
	var piece := WeeklyMarket.piece(state, slot.prototype_id)
	var header := _row(card)
	var icon := FurnitureArt.new()
	icon.prototype = piece
	icon.custom_minimum_size = Vector2(112, 108)
	header.add_child(icon)
	var info := UiHelpers.column(header, 6)
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	UiHelpers.label(info, _piece_name(slot.prototype_id), 18)
	UiHelpers.label(info, "Aktueller Preis " + _amount(slot.price_minor), 20)
	if piece.analyzed:
		_analysis(info, slot.prototype_id)
	elif state.data.skills.analysis and RestorationRules.is_find(piece.recipe_id):
		UiHelpers.label(info, "Analyse · Marktwert " + _amount(WeeklyMarket.limit(state, world_id, slot.prototype_id)), 18, true)
	var row := _row(card)
	var edit := _price_input(row, key, _price_text(slot.price_minor))
	UiHelpers.button(row, "Preis setzen", "StallSet_%d" % index, func() -> void:
		command_requested.emit("stall_price", [index, parse_price(edit.text)]))
	UiHelpers.button(row, "Ins Lager", "StallBack_%d" % index, func() -> void:
		command_requested.emit("stall_withdraw", [index]), true)


func _commission() -> void:
	MarketCalendar.banner(_body, world_id, 148)
	var market: Dictionary = state.data.weekly
	if not state.data.worlds[world_id].order.is_empty():
		_order()
		return
	var proposal := WeeklyMarket.offer(state, world_id)
	var visitor := WeeklyMarket.customer(state, world_id)
	if proposal.is_empty():
		var card := _card("Am Marktstand")
		var text: String = {
			"decline": "Du hast den Auftrag abgelehnt. Die Kundschaft sieht sich weiter auf dem Markt um.",
			"delivered": "Dein Auftrag ist erledigt. Die Restzahlung hast du erhalten."
		}.get(market.choice, "Die Abrechnung steht kurz bevor. Heute nimmt niemand eine neue Bestellung auf.")
		UiHelpers.label(card, text, 20)
		return
	var card := _card(visitor)
	var wood := GameCatalog.name_for(proposal.material_id)
	var wish: String = {
		"wooden_chest": "Für meine Sammlung brauche ich eine Holztruhe",
		"side_table": "Für meine nächste Reise suche ich einen Beistelltisch",
		"kitchen_chair": "Ich hätte gern einen Küchenstuhl"
	}[proposal.recipe_id]
	UiHelpers.label(card, "„%s aus %s. Für eine schnelle Lieferung zahle ich mehr. Was meinst du?“" % [wish, wood], 21)
	if not market.rented:
		UiHelpers.label(card, "Mit einem eigenen Stand kannst du den Auftrag annehmen oder verhandeln.", 18, true)
		UiHelpers.button(card, "Zum Stand", "ToStand", _change_tab.bind("Mein Stand"))
		return
	var choices := _row(card)
	for choice in ["accept", "negotiate"]:
		var terms := WeeklyMarket.offer(state, world_id, choice == "negotiate")
		var option := UiHelpers.column(choices, 4)
		UiHelpers.label(option, "%s bis Tag %d" % [_amount(terms.total), terms.due], 20)
		UiHelpers.label(option, "Davon sofort " + _amount(terms.advance), 18, true)
		UiHelpers.button(option, "Annehmen" if choice == "accept" else "Verhandeln", "Order_" + choice,
			func() -> void: command_requested.emit("answer_order", [choice]), choice != "accept")
	UiHelpers.label(card, "Lieferung ab morgen im Laden oder am Markt dieser Welt. Verpasst du die Frist, leidet dein Ansehen.", 18, true)
	UiHelpers.small_button(card, "Auftrag ablehnen", "Order_decline", func() -> void: command_requested.emit("answer_order", ["decline"]))
