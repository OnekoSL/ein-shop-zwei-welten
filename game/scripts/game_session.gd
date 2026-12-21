class_name GameSession
extends RefCounted
## The only entry point for day progression. Nothing commits before saving.

signal changed
signal save_failed(message: String)
signal action_failed(message: String)

enum Phase { WORLD_SELECTION, CITY_MAP, VISIT, EVENT, SUMMARY, GAME_OVER, LETTER, SETTLEMENT }

var state: GameState
var phase := Phase.WORLD_SELECTION
var world_id := ""
var location_id := ""
var saves: SaveService
var _busy := false
var learned_today := false
var notice := ""
var event_id := ""
var new_pages: Array[String] = []
var _day_start_money: Dictionary = {}
var _transactions: Array = []
var _delivered: Dictionary = {}
var _pending: GameState


func _init(service: SaveService) -> void:
	saves = service


func _adopt(next_state: GameState, settled_world: String = "") -> void:
	state = next_state
	world_id = ""
	location_id = ""
	phase = Phase.WORLD_SELECTION
	if not state.ending().is_empty():
		phase = Phase.GAME_OVER
	elif not state.data.inheritance.is_empty() and not state.data.inheritance.letter_read:
		phase = Phase.LETTER
	elif not settled_world.is_empty():
		phase = Phase.SETTLEMENT
		world_id = settled_world
	_reset_day()
	changed.emit()


func _reset_day() -> void:
	new_pages.clear()
	learned_today = false
	notice = ""
	event_id = ""
	_transactions = []
	_delivered = {}
	_day_start_money = state.data.money.duplicate()
	_pending = null


func _commit(next_state: GameState, settled_world: String = "") -> bool:
	if _busy:
		return false
	_busy = true
	var error := saves.save_game(next_state)
	_busy = false
	if not error.is_empty():
		save_failed.emit(error)
		return false
	_adopt(next_state, settled_world)
	return true


func new_game(difficulty: String = "normal") -> bool:
	if not difficulty in InheritanceRules.LEVELS:
		return false
	return _commit(InheritanceRules.start(difficulty))


func read_letter() -> bool:
	if phase != Phase.LETTER:
		return false
	var next := state.copy()
	next.data.inheritance.letter_read = true
	return _commit(next)


func continue_game() -> String:
	var result := saves.load_game()
	if result.state == null:
		return result.error
	_adopt(result.state)
	return ""


func choose_world(id: String, quick_shop: bool = false) -> bool:
	if state == null or _busy or phase != Phase.WORLD_SELECTION or not id in GameState.WORLDS or not state.ending().is_empty():
		return false
	if quick_shop:
		if state.data.worlds[id].display.count(null) == 3:
			return false
		if not state.data.inheritance.is_empty() and (state.data.inheritance.results[id] != "open" or state.data.worlds[id].day >= InheritanceRules.DUE_DAY):
			return false
	if not state.data.inheritance.is_empty():
		match state.data.inheritance.results[id]:
			"paid":
				_adopt(state, id)
				return true
			"lost", "abandoned":
				return false
		# Entering day 366 settles the debt before prices, visits or sales.
		if state.data.worlds[id].day == InheritanceRules.DUE_DAY:
			return _commit(InheritanceRules.settle(state, id), id)
	world_id = id
	var week: int = (int(state.data.worlds[id].day) - 1) / 7
	state.data.worlds[id].price_week = week
	state.data.worlds[id].prices = TownEvents.prices(TownEvents.today(state, id), ReputationRules.prices(state, id, week))
	if quick_shop:
		location_id = "shop"
		phase = Phase.VISIT
	else:
		phase = Phase.CITY_MAP
	changed.emit()
	return true


func resume_journey() -> bool:
	if phase != Phase.SETTLEMENT:
		return false
	_adopt(state)
	return true


func stay_here() -> bool:
	if phase != Phase.SETTLEMENT or state.data.inheritance.results[world_id] != "paid":
		return false
	var next := state.copy()
	next.data.inheritance.results[InheritanceRules.other(world_id)] = "abandoned"
	return _commit(next)


func visit(id: String) -> bool:
	if phase != Phase.CITY_MAP or not state.chaos_defeat_worlds().is_empty():
		return false
	if id == "weekly":
		if not WeeklyMarket.is_open(state.data.worlds[world_id].day):
			return false
		state.data.weekly = WeeklyMarket.visit()
		state.data.weekly.world = world_id
	elif not id in GameState.LOCATIONS:
		return false
	location_id = id
	phase = Phase.VISIT
	changed.emit()
	return true


func end_round() -> bool:
	if phase != Phase.VISIT or _busy or not state.chaos_defeat_worlds().is_empty():
		return false
	if location_id == "weekly" and state.data.weekly.rented and state.data.weekly.choice.is_empty():
		return _reject("Entscheide dich am Stand noch für oder gegen den Auftrag.")
	var effects := ChaosRules.prepare_day(state, world_id)
	event_id = effects.event_id
	var news := TownEvents.today(state, world_id)
	var affected_slot := 0
	var settled := {"state": effects.state, "rows": [], "costs": {"eur_cent": 0, "fantasy_pfennig": 0}, "income": {"eur_cent": 0, "fantasy_pfennig": 0}}
	if location_id == "shop":
		var demand := ChaosRules.affected_demand(state, world_id, event_id)
		affected_slot = TownEvents.apply(news, state, world_id, demand)
		settled = TradeRules.settle(effects.state, world_id, demand)
	_pending = settled.state
	# Observe today's offered prices, including a prototype sold in this settlement.
	# Supplier responses affect future price publication, never today's financing.
	var dumping := ReputationRules.apply_response(state, _pending, world_id, location_id)
	var transactions := _transactions.duplicate(true)
	var weekly := WeeklyMarket.settle(_pending, world_id, transactions, _delivered, state)
	# A sold last prototype interrupts exposure, but today's completed learning stays.
	ChaosRules.reset_absent_streaks(_pending, world_id)
	_pending.data.last_summary = {"world_id": world_id, "location_id": location_id, "day": state.data.worlds[world_id].day,
		"start_money": _day_start_money.duplicate(), "end_money": _pending.data.money.duplicate(),
		"transactions": transactions, "sales": settled.rows, "costs": settled.costs, "income": settled.income,
		"event_id": event_id, "chaos": effects.diagnostics, "dumping": dumping}
	if not weekly.is_empty():
		_pending.data.last_summary.weekly = weekly
	var report: Dictionary = _pending.data.last_summary
	if not news.is_empty():
		report.town = {"id": news, "slot": affected_slot, "seasonal": TownEvents.SEASONS_ENABLED}
	if news in TownEvents.SURCHARGE:
		# The surcharge ends tonight, including for imports bought by the other shop.
		_pending.data.worlds[world_id].prices = ReputationRules.prices(state, world_id, state.data.worlds[world_id].price_week)
	var rival := RivalRules.close_day(_pending, world_id)
	if not rival.is_empty():
		report.rival = rival
	var chance := ChanceRules.close_day(_pending, world_id)
	if not chance.is_empty():
		report.chance = chance
	var regular := RegularCustomers.close_day(_pending, world_id)
	if not regular.is_empty():
		report.regular = regular
	var spirit := SpiritGuests.close_day(_pending, world_id)
	if not spirit.is_empty():
		report.spirit = spirit
	var custom := CustomOrders.close_day(_pending, world_id)
	if not custom.is_empty():
		report.custom = custom
	var reaction := CustomerReactions.for_report(state, report)
	if not reaction.is_empty():
		report.reaction = reaction
	var highlight := YearEvents.close_day(_pending, world_id)
	if not highlight.is_empty():
		report.highlight = highlight
	EnchantmentRules.close_day(_pending, report)
	new_pages = JournalRules.close_day(_pending, report)
	_pending.data.ledger.entries.append(LedgerRules.entry(report, state.data.prototypes, state))
	_pending.data.worlds[world_id].day += 1
	phase = Phase.EVENT
	changed.emit()
	return true


func can_combine_event() -> bool:
	return phase == Phase.EVENT and _pending != null and is_quiet_report(_pending, _pending.data.last_summary)


static func is_quiet_report(result: GameState, report: Dictionary) -> bool:
	if report.get("event_id") != "quiet" or (not result.data.inheritance.is_empty() and report.day == 1):
		return false
	var weekly: Dictionary = report.get("weekly", {})
	if weekly.get("rented", false) or weekly.get("expired", false) or not weekly.get("delivered", {}).is_empty():
		return false
	return result.chaos_defeat_worlds().is_empty() and report.get("dumping", {}).get("offers", []).is_empty()


func finish_event() -> bool:
	if phase != Phase.EVENT or _busy or _pending == null:
		return false
	_busy = true
	var error := saves.save_game(_pending)
	_busy = false
	if not error.is_empty():
		save_failed.emit(error)
		return false
	state = _pending
	_pending = null
	phase = Phase.SUMMARY
	changed.emit()
	return true


func next_round() -> bool:
	if phase != Phase.SUMMARY:
		return false
	# A completed final day still shows its report; it cannot start another day.
	_adopt(state)
	return true


func has_unfinished_day() -> bool:
	return phase in [Phase.CITY_MAP, Phase.VISIT, Phase.EVENT]


func _reject(message: String) -> bool:
	action_failed.emit(message)
	return false


func _at(place: String) -> bool:
	return state != null and phase == Phase.VISIT and location_id == place and not _busy and state.chaos_defeat_worlds().is_empty()


func _accept(message: String) -> bool:
	notice = message
	changed.emit()
	return true


func buy_material(id: String, quantity: int) -> bool:
	var item := GameCatalog.material(id)
	if item.is_empty() or GameCatalog.is_exotic(id) or not _at(item.merchant) or item.world != world_id:
		return _reject("Dieses Material kannst du hier nicht kaufen.")
	if quantity < 1 or quantity > 1_000_000:
		return _reject("Wähle eine ganze Menge zwischen 1 und 1.000.000.")
	var currency := GameCatalog.currency(world_id)
	var amount: int = quantity * state.data.worlds[world_id].prices[id]
	if state.data.money[currency] < amount:
		return _reject("Für diesen Einkauf fehlen " + UiHelpers.money(amount - state.data.money[currency], world_id == "fantasy") + ".")
	var stock: int = state.data.inventory.materials.get(id, 0)
	if stock + quantity > GameState.MAX_VALUE:
		return _reject("Der Materialbestand ist zu groß.")
	state.data.money[currency] -= amount
	state.data.inventory.materials[id] = stock + quantity
	_transactions.append({"label": "%d × %s" % [quantity, item.name], "currency": currency, "amount": amount})
	return _accept("%d × %s liegt jetzt im gemeinsamen Lager." % [quantity, item.name])


func _use_material(id: String, quantity: int) -> void:
	state.data.inventory.materials[id] -= quantity
	if state.data.inventory.materials[id] == 0:
		state.data.inventory.materials.erase(id)


func sell_material(id: String, quantity: int) -> bool:
	var item := GameCatalog.material(id)
	if item.is_empty() or GameCatalog.is_exotic(id) or not _at(item.merchant) or item.world != world_id:
		return _reject("Du kannst diesen Rohstoff nur beim ursprünglichen Händler verkaufen.")
	if quantity < 1 or quantity > 1_000_000:
		return _reject("Wähle eine ganze Menge zwischen 1 und 1.000.000.")
	var stock: int = state.data.inventory.materials.get(id, 0)
	if quantity > stock:
		return _reject("Von %s sind nur %d Posten im Lager." % [item.name, stock])
	var currency := GameCatalog.currency(world_id)
	var amount := quantity * GameCatalog.resale_price(id)
	if state.data.money[currency] + amount > GameState.MAX_VALUE:
		return _reject("Der Erlös würde den maximalen Geldbestand überschreiten.")
	_use_material(id, quantity)
	state.data.money[currency] += amount
	var description := "%d × %s" % [quantity, item.name]
	_transactions.append({"kind": "material_sale", "label": description, "currency": currency, "amount": amount})
	return _accept("%s verkauft für %s." % [description, UiHelpers.money(amount, world_id == "fantasy")])


func learn(skill: String) -> bool:
	if not _at("library") or learned_today:
		return _reject("Du kannst einmal pro Bibliotheksbesuch lernen.")
	if skill == "carpentry":
		if state.data.skills.carpentry >= 10:
			return _reject("Tischlern hat für diesen Prototyp bereits die höchste Stufe erreicht.")
		state.data.skills.carpentry += 1
	elif skill == "analysis":
		if world_id != "fantasy" or state.data.skills.analysis > 0:
			return _reject("Analyse ist hier nicht mehr erlernbar.")
		state.data.skills.analysis = 1
	elif skill == "enchant":
		if world_id != "fantasy" or state.data.skills.enchant > 0:
			return _reject("Verzauberung ist hier nicht mehr erlernbar.")
		state.data.skills.enchant = 1
	elif skill == "repair":
		if world_id != "fantasy" or state.data.skills.repair > 0:
			return _reject("Reparatur ist hier nicht mehr erlernbar.")
		state.data.skills.repair = 1
	elif skill == "communication":
		if world_id != "fantasy" or state.data.skills.communication > 0:
			return _reject("Kommunikation ist hier nicht mehr erlernbar.")
		state.data.skills.communication = 1
	else:
		return _reject("Diese Fähigkeit ist nicht verfügbar.")
	learned_today = true
	if skill == "enchant":
		return _accept("Verzauberung erlernt. Öffne in einem deiner Läden die Werkbank und wähle „Verzaubern“.")
	if skill == "repair":
		return _accept("Reparatur erlernt. In beiden Läden wartet die Werkbank auf dich.")
	if skill == "communication":
		return _accept("Kommunikation erlernt. Im Fantasyladen verstehst du jetzt die Gäste.")
	return _accept("Analyse erlernt. Du kannst eigene Exemplare in beiden Läden untersuchen." if skill == "analysis" else "Tischlern verbessert. Neue Exemplare verwenden deine neue Stufe.")


func buy_recipe(id: String) -> bool:
	if not _at("library") or not GameCatalog.RECIPES.has(id):
		return _reject("Dieses Rezept kannst du hier nicht erwerben.")
	if id in state.data.recipes:
		return _reject("Dieses Rezept kennst du bereits in beiden Welten.")
	var currency := GameCatalog.currency(world_id)
	var price: int = GameCatalog.RECIPES[id][world_id + "_price"]
	if state.data.money[currency] < price:
		return _reject("Für das Rezept fehlen " + UiHelpers.money(price - state.data.money[currency], world_id == "fantasy") + ".")
	state.data.money[currency] -= price
	state.data.recipes.append(id)
	_transactions.append({"label": "Rezept: " + GameCatalog.name_for(id), "currency": currency, "amount": price})
	return _accept("Das Rezept ist jetzt in beiden Welten bekannt.")


func craft(recipe_id: String, material_ids: Array) -> bool:
	if not _at("shop") or not recipe_id in state.data.recipes or not GameCatalog.materials_match(recipe_id, material_ids):
		return _reject("Wähle ein bekanntes Rezept und ein passendes Material je Gruppe.")
	if state.data.skills.carpentry < GameCatalog.RECIPES[recipe_id].get("min_skill", 1):
		return _reject("Für den Schreibtisch brauchst du Tischlern auf Stufe 2.")
	for id in material_ids:
		if state.data.inventory.materials.get(id, 0) < GameCatalog.amount(recipe_id, GameCatalog.material(id).group):
			return _reject("Im Lager fehlt: " + GameCatalog.name_for(id))
	var order: int = state.data.next_prototype_id
	while state.data.prototypes.has("p%06d" % order):
		order += 1
	if order >= GameState.MAX_VALUE:
		return _reject("Der Exemplar-Zähler ist ausgeschöpft.")
	var id := "p%06d" % order
	for material_id in material_ids:
		_use_material(material_id, GameCatalog.amount(recipe_id, GameCatalog.material(material_id).group))
	state.data.prototypes[id] = {"recipe_id": recipe_id, "material_ids": material_ids.duplicate(),
		"quality": TradeRules.quality(material_ids, state.data.skills.carpentry), "created_order": order, "analyzed": false}
	state.data.inventory.prototype_ids.append(id)
	state.data.next_prototype_id = order + 1
	JournalRules.record_craft(state, world_id)
	return _accept(GameCatalog.name_for(recipe_id) + " · " + id + " wurde hergestellt und eingelagert.")


func exhibit(id: String, index: int, price: int) -> bool:
	if not _at("shop") or not id in state.data.inventory.prototype_ids or index < 0 or index >= 3:
		return _reject("Wähle ein Exemplar aus dem Lager und einen freien Platz.")
	if state.data.worlds[world_id].display[index] != null:
		return _reject("Dieser Platz ist belegt. Nimm das Exemplar zuerst ins Lager zurück.")
	if price < 1 or price > GameState.MAX_VALUE:
		return _reject("Gib einen positiven Preis mit höchstens zwei Nachkommastellen ein.")
	state.data.inventory.prototype_ids.erase(id)
	state.data.worlds[world_id].display[index] = {"prototype_id": id, "price_minor": price}
	return _accept("Exemplar auf Platz %d ausgestellt." % (index + 1))


func withdraw(index: int) -> bool:
	if not _at("shop") or index < 0 or index >= 3 or state.data.worlds[world_id].display[index] == null:
		return _reject("Dieser Auslagenplatz ist nicht verfügbar.")
	state.data.inventory.prototype_ids.append(state.data.worlds[world_id].display[index].prototype_id)
	state.data.worlds[world_id].display[index] = null
	ChaosRules.reset_absent_streaks(state, world_id)
	return _accept("Das Exemplar liegt wieder im gemeinsamen Lager.")


func set_price(index: int, price: int) -> bool:
	if not _at("shop") or index < 0 or index >= 3 or state.data.worlds[world_id].display[index] == null:
		return _reject("Dieser Auslagenplatz ist nicht verfügbar.")
	if price < 1 or price > GameState.MAX_VALUE:
		return _reject("Gib einen positiven Preis mit höchstens zwei Nachkommastellen ein.")
	state.data.worlds[world_id].display[index].price_minor = price
	return _accept("Verkaufspreis aktualisiert.")


func analyze(id: String) -> bool:
	if not _at("shop") or state.data.skills.analysis < 1:
		return _reject("Lerne Analyse in der Fantasybibliothek.")
	var accessible: bool = id in state.data.inventory.prototype_ids
	for slot in state.data.worlds[world_id].display:
		if slot != null and slot.prototype_id == id:
			accessible = true
	if not accessible:
		return _reject("Dieses Exemplar ist in diesem Laden nicht zugänglich.")
	state.data.prototypes[id].analyzed = true
	return _accept("Die Werte dieses Exemplars sind jetzt sichtbar.")


func _market_payment(kind: String, label: String, amount: int) -> bool:
	var currency := GameCatalog.currency(world_id)
	var balance: int = state.data.money[currency] + (amount if WeeklyMarket.is_credit(kind) else -amount)
	if balance < 0:
		return _reject("Dir fehlen " + UiHelpers.money(-balance, world_id == "fantasy") + ".")
	if balance > GameState.MAX_VALUE:
		return _reject("Die Zahlung würde den maximalen Geldbestand überschreiten.")
	state.data.money[currency] = balance
	_transactions.append({"kind": kind, "label": label, "currency": currency, "amount": amount})
	return true


func buy_weekly(id: String, quantity: int) -> bool:
	if not _at("weekly"):
		return false
	for item in WeeklyMarket.offers(state, world_id):
		if item.id != id:
			continue
		if quantity < 1 or quantity > item.stock:
			return _reject("Wähle mindestens einen Posten. Verfügbar sind noch %d." % item.stock)
		var stock: int = state.data.inventory.materials.get(id, 0)
		if stock + quantity > GameState.MAX_VALUE:
			return _reject("Der Materialbestand ist zu groß.")
		var label := "%d × %s" % [quantity, GameCatalog.name_for(id)]
		if not _market_payment("weekly_purchase", label, quantity * item.price):
			return false
		var bought: Dictionary = state.data.weekly.bought
		bought[id] = bought.get(id, 0) + quantity
		state.data.inventory.materials[id] = stock + quantity
		return _accept(label + " liegt jetzt im gemeinsamen Lager.")
	return _reject("Dieser Rohstoff wird heute nicht angeboten.")


func buy_find(id: String) -> bool:
	if not _at("weekly"):
		return false
	var lot := RestorationRules.offer(state, world_id)
	if lot.is_empty() or lot.id != id:
		return _reject("Dieses Fundstück gibt es heute nicht.")
	var label: String = "Trödel · " + RestorationRules.GOODS[lot.kind][0]
	if not _market_payment("weekly_purchase", label, lot.price):
		return false
	state.data.restoration.finds[id] = RestorationRules.purchase(lot)
	return _accept("Gekauft. Untersuche das Fundstück im Laden an der Werkbank.")


func inspect_piece(id: String) -> bool:
	if not _at("shop") or not RestorationRules.inspect(state, world_id, id):
		return _reject("Dieses Stück kannst du gerade nicht untersuchen.")
	return _accept("Untersuchung abgeschlossen.")


func restore_piece(id: String, route: int) -> bool:
	if not _at("shop"):
		return false
	var reason := RestorationRules.restore(state, world_id, id, route)
	if not reason.is_empty():
		return _reject(reason)
	return _accept("Restaurierung abgeschlossen. Die Werkbank ist beim nächsten Besuch wieder frei.")


func decorate(id: String, index: int) -> bool:
	if not _at("shop") or not RestorationRules.decorate(state, world_id, id, index):
		return _reject("Wähle ein freies Fundstück für diesen Laden.")
	return _accept("Dekoration verstaut." if id == "" else "Das Fundstück schmückt jetzt deinen Laden.")


func rent_stall() -> bool:
	if not _at("weekly") or state.data.weekly.rented:
		return false
	if not _market_payment("stall_rent", "Wochenmarkt", WeeklyMarket.rent(world_id)):
		return false
	var market: Dictionary = state.data.weekly
	market.rented = true
	if not _delivered.is_empty():
		market.choice = "delivered"
	elif not state.data.worlds[world_id].order.is_empty():
		market.choice = "reminder"
	elif WeeklyMarket.offer(state, world_id).is_empty():
		market.choice = "farewell"
	return _accept("Dein Stand ist für heute gemietet.")


func _stall(index: int) -> bool:
	return _at("weekly") and state.data.weekly.rented and index >= 0 and index < 3


func stall_exhibit(id: String, index: int, price: int) -> bool:
	if not _stall(index) or state.data.weekly.slots[index] != null \
			or (not id in state.data.inventory.prototype_ids and id not in RestorationRules.for_sale(state)):
		return _reject("Wähle ein Exemplar aus dem Lager und einen freien Standplatz.")
	if price < 1 or price > GameState.MAX_VALUE:
		return _reject("Gib einen positiven Preis mit höchstens zwei Nachkommastellen ein.")
	state.data.inventory.prototype_ids.erase(id)
	state.data.weekly.slots[index] = {"prototype_id": id, "price_minor": price}
	return _accept("Standplatz %d ist bestückt." % (index + 1))


func stall_withdraw(index: int) -> bool:
	if not _stall(index) or state.data.weekly.slots[index] == null:
		return false
	var id: String = state.data.weekly.slots[index].prototype_id
	if id not in state.data.restoration.finds:
		state.data.inventory.prototype_ids.append(id)
	state.data.weekly.slots[index] = null
	return _accept("Das Stück liegt wieder im Lager.")


func stall_price(index: int, price: int) -> bool:
	if not _stall(index) or state.data.weekly.slots[index] == null:
		return false
	if price < 1 or price > GameState.MAX_VALUE:
		return _reject("Gib einen positiven Preis mit höchstens zwei Nachkommastellen ein.")
	state.data.weekly.slots[index].price_minor = price
	return _accept("Standpreis aktualisiert.")


func answer_order(choice: String) -> bool:
	if not _at("weekly") or not state.data.weekly.rented or not choice in ["accept", "negotiate", "decline"]:
		return false
	var order := WeeklyMarket.offer(state, world_id, choice == "negotiate")
	if order.is_empty():
		return false
	if choice == "decline":
		state.data.weekly.choice = choice
		return _accept("Du hast den Auftrag abgelehnt.")
	if not _market_payment("order_advance", GameCatalog.name_for(order.recipe_id), order.advance):
		return false
	state.data.worlds[world_id].order = order
	state.data.weekly.choice = choice
	return _accept("Vorschuss erhalten. Liefere die Bestellung bis einschließlich Tag %d." % order.due)


func deliver_order(id: String) -> bool:
	if not (_at("shop") or _at("weekly")) or not WeeklyMarket.can_deliver(state, world_id):
		return false
	var order: Dictionary = state.data.worlds[world_id].order
	if not id in state.data.inventory.prototype_ids or not WeeklyMarket.matches(state.data.prototypes[id], order):
		return _reject("Wähle das passende Möbel aus " + GameCatalog.name_for(order.material_id) + " im Lager.")
	var payment: int = order.total - order.advance
	if not _market_payment("order_delivery", GameCatalog.name_for(order.recipe_id), payment):
		return false
	_delivered = order.duplicate()
	_delivered.payment = payment
	state.data.inventory.prototype_ids.erase(id)
	state.data.prototypes.erase(id)
	state.data.worlds[world_id].order = {}
	if location_id == "weekly":
		state.data.weekly.choice = "delivered"
	return _accept("Auftrag erfüllt. Du erhältst noch " + UiHelpers.money(payment, world_id == "fantasy") + ".")


func answer_regular(choice: String) -> bool:
	if not (_at("shop") or _at("weekly")):
		return false
	if choice == "decline" and RegularCustomers.decline(state, world_id, location_id):
		return _accept("Du hast die Bitte abgelehnt.")
	if choice in ["accept", "personal"] and RegularCustomers.accept(state, world_id, location_id, choice == "personal"):
		return _accept("Zugesagt. Den Liefertermin findest du im Kalender.")
	return _reject("Diese Bitte ist nicht mehr offen.")


func deliver_regular(id: String) -> bool:
	if not (_at("shop") or _at("weekly")):
		return false
	var guest := RegularCustomers.visit(state, world_id, location_id)
	var amount := RegularCustomers.deliver(state, world_id, location_id, id)
	if amount <= 0:
		return _reject("Wähle ein passendes Möbelstück aus deinem Lager.")
	var label: String = guest.name + " · " + GameCatalog.name_for(guest.recipe_id)
	_transactions.append({"kind": "regular_delivery", "label": label, "currency": GameCatalog.currency(world_id), "amount": amount})
	return _accept("%s hat dir %s bezahlt." % [guest.name, UiHelpers.money(amount, world_id == "fantasy")])


func enchant_piece(id: String, choice: int) -> bool:
	if not _at("shop") or not EnchantmentRules.cast(state, world_id, id, choice):
		return _reject("Hier kannst du heute kein weiteres Stück verzaubern.")
	return _accept("Das Werkstück ist übergeben. Beim nächsten Ladenbesuch erfährst du, wie es wirkt.")


func fern_step(choice: int) -> bool:
	if not _at("shop") or not FernStory.step(state, world_id, choice):
		return _reject("Die beiden Farnblätter geben hier gerade kein weiteres Zeichen.")
	return _accept("Am Abend findest du die Erinnerung in Omas Werkstattbuch.")


func start_highlight(id: String, path: int) -> bool:
	if not _at(location_id) or not YearEvents.start(state, world_id, id, path):
		return _reject("Du kannst dieses Projekt heute nicht beginnen.")
	return _accept("Zugesagt. Hilf ab morgen bis einschließlich Tag %d unter „Stadtgeschehen“." % YearEvents.last_day(world_id, id))


func finish_highlight(id: String, help: String) -> bool:
	if not _at(location_id) or not YearEvents.finish(state, world_id, id, help):
		return _reject("Prüfe den Termin und das benötigte Material für dieses Projekt.")
	return _accept("Geschafft! Die Jahreschronik im Kalender hält deine Entscheidung fest.")


func read_archive() -> bool:
	if not _at(location_id) or not ArchiveStory.read(state, world_id):
		return _reject("Die Rathausmappe enthält zurzeit keine neuen Spuren.")
	return _accept("Heute Abend kommen die Blätter aus dem Rathaus in Omas Werkstattbuch.")


func festival_entry(id: String) -> bool:
	if not _at("weekly") or not FestivalRules.submit(state, world_id, id):
		return _reject("Du brauchst ein eigenes Möbel im Lager und eine offene Anmeldung.")
	var local: Dictionary = state.data.worlds[world_id]
	return _accept(FestivalRules.podium(local.festival.entries[str(local.day)]))


func festival_trophy(key: String) -> bool:
	if not _at("shop") or not FestivalRules.display(state, world_id, key):
		return _reject("Diesen Pokal kannst du hier nicht aufstellen.")
	return _accept("Pokal verstaut." if key.is_empty() else "Der Pokal steht in der Auslage.")


func lantern_step(step: String) -> bool:
	if not _at("shop") or step.is_empty() or step != JournalRules.lantern_task(state, world_id):
		return _reject("Dieser Arbeitsschritt ist noch nicht möglich.")
	if step != "lantern":
		var parts: Array = JournalRules.SUPPLIES[world_id]
		for id in parts:
			if not state.data.inventory.materials.has(id):
				return _reject("Im Lager fehlt " + GameCatalog.name_for(id) + ".")
		for id in parts:
			_use_material(id, 1)
	state.data.journal._step = step
	return _accept("Die Messingschwalbe leuchtet!" if step == "lantern" else "Bauteil fertig. Heute Abend wartet eine neue Seite auf dich.")


func answer_chance(choice: String) -> bool:
	if not (_at("shop") or _at("weekly")) or not ChanceRules.answer(state, world_id, choice):
		return _reject("Diese Antwort ist jetzt nicht möglich.")
	var encounter := ChanceRules.encounter(state, world_id)
	if encounter.get("cost", 0) > 0:
		_transactions.append({"kind": "chance_purchase", "label": encounter.label,
			"currency": GameCatalog.currency(world_id), "amount": encounter.cost})
	return _accept(encounter.get("title", "Entscheidung") + " · Antwort gegeben.")


func answer_spirit(choice: String) -> bool:
	if not _at("shop") or not SpiritGuests.answer(state, world_id, choice):
		return _reject("Dieses Gespräch ist gerade nicht möglich.")
	return _accept("Dein Gast wird sich an deine Antwort erinnern.")


func offer_custom(guest_id: String, price: int, days: int) -> bool:
	if not _at("shop") or world_id != "fantasy" or not CustomOrders.propose(state, guest_id, price, days):
		return _reject("Dein Angebot passt noch nicht. Prüfe Gast, Preis und Frist.")
	return _accept("Auftrag vereinbart. Liefere das Stück im Fantasyladen unter „Gäste“.")


func deliver_custom(guest_id: String, prototype_id: String) -> bool:
	if not _at("shop") or world_id != "fantasy":
		return _reject("Maßanfertigungen gibst du im Fantasyladen ab.")
	var payment := CustomOrders.deliver(state, guest_id, prototype_id)
	if payment.is_empty():
		return _reject("Die Lieferung passt nicht zum Auftrag.")
	_transactions.append(payment)
	return _accept("Maßanfertigung geliefert · " + UiHelpers.money(payment.amount, true))


func answer_story(choice: String) -> bool:
	if not _at("shop"):
		return false
	var scene := JournalRules.encounter(state, world_id)
	if scene.get("status") != "question" or not JournalRules.answer(state, world_id, choice):
		return _reject("Diese Begegnung ist bereits vorüber.")
	if choice == "withdraw":
		return withdraw(scene.slot)
	return _accept("Du führst die Arbeit vor." if choice == "show" else "Du behältst die Herkunft für dich.")


func talk_rival(index: int) -> bool:
	if not _at("weekly") or not RivalRules.talk(state, world_id, index):
		return false
	return _accept("Ihr habt euch auf dem Wochenmarkt unterhalten.")


func answer_rival(choice: String) -> bool:
	if not (_at("shop") or _at("weekly")):
		return false
	var request := RivalRules.decision(state, world_id)
	if not RivalRules.answer(state, world_id, choice):
		return _reject("Diese Aushilfe ist nicht möglich. Prüfe deinen Vorrat und die Anfrage.")
	if choice == "decline":
		return _accept("Du hast die Bitte abgelehnt.")
	var amount: int = request.amount if choice == "fair" else request.premium
	var label := "%s · %d × %s" % [request.name, request.quantity, GameCatalog.name_for(request.material_id)]
	_transactions.append({"kind": "rival_supply", "label": label, "currency": GameCatalog.currency(world_id), "amount": amount})
	return _accept("Holz übergeben. Du erhältst " + UiHelpers.money(amount, world_id == "fantasy") + ".")
