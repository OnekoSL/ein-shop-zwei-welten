class_name CustomOrdersView
extends RefCounted
## All inputs stay local until TradeView forwards an explicit agreement or
## delivery to GameSession. Neither the quality score nor risk is displayed.


static func show_orders(view: TradeView) -> void:
	if view.world_id != "fantasy" or view.location_id != "shop" or not view.state.data.skills.communication:
		return
	var local: Dictionary = view.state.data.worlds.fantasy
	var visitor := SpiritGuests.visitor(local.day)
	if not visitor.is_empty() and not local.custom.has(visitor) and SpiritGuests.bond(view.state, visitor) > 0:
		_offer(view, visitor)
	var done: Array[String] = []
	for id in local.custom:
		var order: Dictionary = local.custom[id]
		if order.delivery.is_empty() and order.due >= local.day:
			_delivery(view, id, order)
			continue
		var name: String = SpiritGuests.profile(id).name
		if order.delivery.is_empty():
			done.append("%s · Frist verpasst" % name)
		elif order.delivery.day == local.day:
			var status := "delivered" if order.delivery.quality >= CustomOrders.WISHES[id].quality else "disappointed"
			UiHelpers.label(view._body, CustomOrders.summary({id: status}), 20)
		else:
			done.append("%s · %s" % [name, "erfüllt" if order.delivery.quality >= CustomOrders.WISHES[id].quality else "enttäuscht"])
	if not done.is_empty():
		UiHelpers.label(view._body, "Maßanfertigungen   /   " + "   /   ".join(done), 17, true)


static func _details(card: Control, wish: Dictionary) -> void:
	var material := GameCatalog.name_for(wish.material)
	var quantity := GameCatalog.amount(wish.recipe, GameCatalog.material(wish.material).group)
	UiHelpers.label(card, "%s  ·  %d × %s  ·  %s" % [GameCatalog.name_for(wish.recipe), quantity, material, wish.grade], 20)
	UiHelpers.label(card, "Die übrigen Materialien wählst du selbst. Bessere Rohstoffe und Übung im Tischlern helfen bei der Qualität.", 17, true)


static func _offer(view: TradeView, id: String) -> void:
	var wish: Dictionary = CustomOrders.WISHES[id]
	var card := view._card("Ein Wunsch von " + SpiritGuests.profile(id).name)
	UiHelpers.label(card, "„%s“" % wish.wish, 20)
	_details(card, wish)
	var terms := CustomOrders.available_terms(view.state, id)
	if terms.is_empty():
		UiHelpers.label(card, "Für eine neue Maßanfertigung bleibt zu wenig Zeit.", 18)
		return
	if not wish.recipe in view.state.data.recipes:
		UiHelpers.label(card, "Besorge dir erst das Rezept in der Bibliothek. Beim nächsten Besuch kannst du ein Angebot machen.", 18)
		return
	UiHelpers.label(card, "Je früher du lieferst, desto mehr darf es kosten. Nach Ablauf der Frist verfällt der Auftrag. Dann sinken Bindung und Ansehen.", 18)
	var day: int = view.state.data.worlds.fantasy.day
	var choices: Array[String] = []
	for days in terms:
		choices.append("%d Tage · bis Tag %d" % [days, day + days])
	var row := view._row(card)
	var selector := view._select(row, "CustomDays_" + id, terms, choices)
	var price := view._price_input(row, "CustomPrice_" + id)
	var reply := UiHelpers.label(card, "", 18)
	reply.name = "CustomReply_" + id
	var offer := UiHelpers.small_button(card, "Preis und Liefertermin vereinbaren", "CustomOffer_" + id, func() -> void:
		view.command_requested.emit("offer_custom", [id, TradeView.parse_price(price.text), selector.get_selected_metadata()]), false)
	var refresh := func(_value: Variant) -> void:
		var amount := TradeView.parse_price(price.text)
		var budget := CustomOrders.limit(id, selector.get_selected_metadata())
		offer.disabled = amount < 1 or amount > budget
		if amount > budget:
			reply.text = "„So viel kann ich nicht zahlen. Für diesen Termin habe ich höchstens %s.“" % UiHelpers.money(budget, true)
		elif amount < 1:
			reply.text = "Dein Preis in Silber, z. B. 75,50. Für diesen Termin sind bis zu %s möglich." % UiHelpers.money(budget, true)
		else:
			reply.text = "„Für %s sind wir uns einig. Ich bezahle bei der Übergabe.“" % UiHelpers.money(amount, true)
	selector.item_selected.connect(refresh)
	price.text_changed.connect(refresh)
	refresh.call(null)


static func _delivery(view: TradeView, id: String, order: Dictionary) -> void:
	var wish: Dictionary = CustomOrders.WISHES[id]
	var card := view._card("%s  ·  bis einschließlich Tag %d" % [SpiritGuests.profile(id).name, order.due])
	_details(card, wish)
	var days: int = order.due - view.state.data.worlds.fantasy.day
	var time := "Letzter Tag" if days == 0 else ("Noch ein Tag" if days == 1 else "Noch %d Tage" % days)
	UiHelpers.label(card, "%s  ·  %s  ·  Übergabe hier im Laden, auch ohne Besuch." % [time, UiHelpers.money(order.price, true)], 18)
	var matches := CustomOrders.candidates(view.state, id)
	if matches.is_empty():
		UiHelpers.label(card, "Kein passendes Stück im Lager. Nimm es aus der Auslage oder stelle ein neues her.", 18, true)
	else:
		var labels: Array[String] = []
		for key in matches:
			labels.append(view._piece_name(key))
		var selector := view._select(card, "CustomPiece_" + id, matches, labels)
		var reaction := UiHelpers.label(card, "", 18)
		reaction.name = "CustomReaction_" + id
		var deliver := UiHelpers.small_button(card, "", "CustomDeliver_" + id, func() -> void:
			view.command_requested.emit("deliver_custom", [id, selector.get_selected_metadata()]), false)
		var refresh := func(_index: int) -> void:
			var result := CustomOrders.preview(view.state, id, selector.get_selected_metadata())
			var price := UiHelpers.money(result.payment.amount, true)
			deliver.disabled = not result.payable
			if not result.payable:
				deliver.text = "Kasse voll"
				reaction.text = "Für diese Zahlung fehlt Platz in der Fantasykasse."
			elif result.satisfied:
				deliver.text = "Für %s liefern" % price
				reaction.text = "Das Stück erfüllt den Wunsch. Die Lieferung stärkt Bindung und Ansehen."
			else:
				deliver.text = "Trotzdem für %s liefern" % price
				reaction.text = "Die Qualität reicht nicht. Dein Gast wäre enttäuscht. Du bekommst nur den halben Preis und verlierst Bindung und Ansehen."
		selector.item_selected.connect(refresh)
		refresh.call(selector.selected)
	UiHelpers.small_button(card, "Zur Herstellung", "CustomCraft_" + id, func() -> void:
		view.memory.CraftRecipe = wish.recipe
		view.memory["Material_" + GameCatalog.material(wish.material).group] = wish.material
		view._change_tab("Herstellen"))
