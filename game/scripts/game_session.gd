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
var _day_start_money: Dictionary = {}
var _transactions: Array = []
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
	learned_today = false
	notice = ""
	event_id = ""
	_transactions = []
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
	state.data.worlds[id].prices = ReputationRules.prices(state, id, week)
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
	if phase != Phase.CITY_MAP or not id in GameState.LOCATIONS or not state.chaos_defeat_worlds().is_empty():
		return false
	location_id = id
	phase = Phase.VISIT
	changed.emit()
	return true


func end_round() -> bool:
	if phase != Phase.VISIT or not state.chaos_defeat_worlds().is_empty():
		return false
	var effects := ChaosRules.prepare_day(state, world_id)
	event_id = effects.event_id
	var settled := {"state": effects.state, "rows": [], "costs": {"eur_cent": 0, "fantasy_pfennig": 0}, "income": {"eur_cent": 0, "fantasy_pfennig": 0}}
	if location_id == "shop":
		settled = TradeRules.settle(effects.state, world_id, ChaosRules.affected_demand(state, world_id, event_id))
	_pending = settled.state
	# Observe today's offered prices, including a prototype sold in this settlement.
	# Supplier responses affect future price publication, never today's financing.
	var dumping := ReputationRules.apply_response(state, _pending, world_id, location_id)
	# A sold last prototype interrupts exposure, but today's completed learning stays.
	ChaosRules.reset_absent_streaks(_pending, world_id)
	_pending.data.last_summary = {"world_id": world_id, "location_id": location_id, "day": state.data.worlds[world_id].day,
		"start_money": _day_start_money.duplicate(), "end_money": _pending.data.money.duplicate(),
		"transactions": _transactions.duplicate(true), "sales": settled.rows, "costs": settled.costs, "income": settled.income,
		"event_id": event_id, "chaos": effects.diagnostics, "dumping": dumping}
	_pending.data.ledger.entries.append(LedgerRules.entry(_pending.data.last_summary))
	_pending.data.worlds[world_id].day += 1
	phase = Phase.EVENT
	changed.emit()
	return true


func can_combine_event() -> bool:
	return phase == Phase.EVENT and _pending != null and is_quiet_report(_pending, _pending.data.last_summary)


static func is_quiet_report(result: GameState, report: Dictionary) -> bool:
	if report.get("event_id") != "quiet" or (not result.data.inheritance.is_empty() and report.day == 1):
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
	if item.is_empty() or not _at(item.merchant) or item.world != world_id:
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
	if item.is_empty() or not _at(item.merchant) or item.world != world_id:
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
	else:
		return _reject("Diese Fähigkeit ist nicht verfügbar.")
	learned_today = true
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
	for id in material_ids:
		if state.data.inventory.materials.get(id, 0) < 1:
			return _reject("Im Lager fehlt: " + GameCatalog.name_for(id))
	var order: int = state.data.next_prototype_id
	while state.data.prototypes.has("p%06d" % order):
		order += 1
	if order >= GameState.MAX_VALUE:
		return _reject("Der Exemplar-Zähler ist ausgeschöpft.")
	var id := "p%06d" % order
	for material_id in material_ids:
		_use_material(material_id, 1)
	state.data.prototypes[id] = {"recipe_id": recipe_id, "material_ids": material_ids.duplicate(),
		"quality": TradeRules.quality(material_ids, state.data.skills.carpentry), "created_order": order, "analyzed": false}
	state.data.inventory.prototype_ids.append(id)
	state.data.next_prototype_id = order + 1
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
