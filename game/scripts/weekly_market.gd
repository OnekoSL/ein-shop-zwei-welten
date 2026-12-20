class_name WeeklyMarket
extends RefCounted
## The local calendar, never the number of views or visits, determines the market.
## Stall pieces leave the warehouse temporarily. Unsold pieces return at closing.

const FANTASY_LIMIT := 20000
const FANTASY_MAX_ORDER := 7200
const FANTASY_RENT := 4000
const REAL_LIMIT := 24000
const REAL_MAX_ORDER := 9000
const REAL_RENT := 5000
const LATE_PENALTY := 5
const MERCHANTS := {
	"real": ["Mira", "Konrad", "Gerrit", "Amara", "Helene", "Bruno"],
	"fantasy": ["Neris", "Orwin", "Fenn", "Zahra", "Elva", "Borin"]
}
const CUSTOMERS := {
	"real": ["Die Sammlerin", "Der Gastwirt", "Die Kauffrau"],
	"fantasy": ["Die Reliktiensammlerin", "Der Tavernenwirt", "Die Karawanenführerin"]
}
const TRANSACTION_NAMES := {
	"material_sale": "Rohstoffverkauf", "weekly_purchase": "Markteinkauf",
	"stall_rent": "Standmiete", "stall_sale": "Standverkauf",
	"order_advance": "Vorschuss", "order_delivery": "Restzahlung",
	"regular_delivery": "Stammkundschaft", "custom_delivery": "Maßanfertigung", "rival_supply": "Aushilfe", "chance_purchase": "Restposten"
}


static func is_open(day: int) -> bool:
	return day > 0 and day % 7 == 0


static func rent(world: String) -> int:
	return REAL_RENT if world == "real" else FANTASY_RENT


static func is_credit(kind: String) -> bool:
	return kind in ["material_sale", "stall_sale", "order_advance", "order_delivery", "regular_delivery", "custom_delivery", "rival_supply"]


static func visit() -> Dictionary:
	return {"rented": false, "slots": [null, null, null], "choice": "", "bought": {}}


static func _week(state: GameState, world: String) -> int:
	return int(state.data.worlds[world].day) / 7


static func offers(state: GameState, world: String) -> Array:
	if not is_open(state.data.worlds[world].day):
		return []
	var week := _week(state, world)
	var offset: int = state.data.event_seed + (3 if world == "fantasy" else 0)
	var ids := GameCatalog.materials_for(world, "market")
	var bought: Dictionary = state.data.get("weekly", {}).get("bought", {})
	var result: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%s:%d" % [state.data.event_seed, world, week])
	var merchants := [0, 1, 2, 3, 4, 5]
	# Exclude one of the four materials. On exotic commission days the wood
	# at index zero must always be for sale, even before a stall is rented.
	var skip := (offset + week / 2) % 4
	if week % 2 == 0 and skip == 0:
		skip = 1 + (offset + week) % 3
	for index in 3:
		var id: String = ids[(skip + 1 + index) % 4]
		var merchant: int = merchants.pop_at(rng.randi_range(0, merchants.size() - 1))
		var stock := 2 if (week + offset) % 3 == index else 1
		result.append({"merchant": merchant, "name": MERCHANTS[world][merchant], "id": id,
			"price": GameCatalog.material(id).base_price, "stock": stock - int(bought.get(id, 0))})
	return result


static func _customer_index(state: GameState, world: String) -> int:
	return (int(state.data.event_seed) + _week(state, world) + (1 if world == "fantasy" else 0)) % 3


static func customer(state: GameState, world: String) -> String:
	return CUSTOMERS[world][_customer_index(state, world)]


static func collector(state: GameState, world: String) -> bool:
	return _customer_index(state, world) == 0


static func preference(state: GameState, world: String) -> String:
	return ["Einzelstücke", "Stühle", "Tische und Wohnmöbel"][_customer_index(state, world)]


static func prefers(state: GameState, world: String, piece: Dictionary) -> bool:
	var chairs: bool = GameCatalog.RECIPES[piece.recipe_id].category == "chairs"
	return [TradeRules.is_unique(piece), chairs, not chairs][_customer_index(state, world)]


static func piece(state: GameState, id: String) -> Dictionary:
	if id in state.data.restoration.finds:
		return RestorationRules.market_piece(state.data.restoration.finds[id])
	return state.data.prototypes[id]


static func limit(state: GameState, world: String, prototype_id: String) -> int:
	if prototype_id in state.data.restoration.finds:
		return RestorationRules.price_limit(state, world, prototype_id)
	if not state.data.prototypes.has(prototype_id):
		return 0
	var piece: Dictionary = state.data.prototypes[prototype_id]
	var preferred := prefers(state, world, piece)
	var worth := TradeRules.value(piece, world, state)
	return mini(REAL_LIMIT if world == "real" else FANTASY_LIMIT, worth * 6 / 5 if preferred else worth)


static func _order(world: String, day: int, negotiated: bool) -> Dictionary:
	var maximum := REAL_MAX_ORDER if world == "real" else FANTASY_MAX_ORDER
	var total := maximum if negotiated else maximum * 5 / 6
	var wood := "oak" if world == "real" else "spruce"
	if day % 14 == 0:
		wood = "ebony" if world == "real" else "dragonwood"
	return {"recipe_id": "kitchen_chair", "material_id": wood, "advance": total / 4,
		"total": total, "start": day, "due": day + (3 if negotiated else 7)}


static func offer(state: GameState, world: String, negotiated: bool = false) -> Dictionary:
	var local: Dictionary = state.data.worlds[world]
	if not is_open(local.day) or not local.order.is_empty() or not state.data.get("weekly", {}).get("choice", "").is_empty():
		return {}
	if local.day + 7 > GameState.MAX_VALUE or (not state.data.inheritance.is_empty() and local.day + 7 >= InheritanceRules.DUE_DAY):
		return {}
	var request := _order(world, local.day, negotiated)
	var preferred: String = ["wooden_chest", "kitchen_chair", "side_table"][_customer_index(state, world)]
	# Don't demand a recipe the player has not yet learned. A later purchase
	# at the library must not change the terms of a signed order.
	if preferred in state.data.recipes:
		request.recipe_id = preferred
	return request


static func can_deliver(state: GameState, world: String) -> bool:
	var local: Dictionary = state.data.worlds[world]
	return not local.order.is_empty() and local.order.start < local.day and local.day <= local.order.due


static func matches(prototype: Dictionary, order: Dictionary) -> bool:
	return not order.is_empty() and prototype.recipe_id == order.recipe_id and order.material_id in prototype.material_ids


static func valid_order(order: Variant, world: String, today: int, campaign: bool) -> bool:
	if not order is Dictionary:
		return false
	if order.is_empty():
		return true
	if not GameState.is_integer(order.get("start"), 7) or not is_open(order.start) \
		or not GameState.is_integer(order.get("due")) or today <= order.start or today > order.due \
		or (campaign and order.due >= InheritanceRules.DUE_DAY):
		return false
	if not order.get("recipe_id") in ["wooden_chest", "kitchen_chair", "side_table"]:
		return false
	var expected := _order(world, order.start, order.due == order.start + 3)
	expected.recipe_id = order.recipe_id
	for key in expected:
		if order.get(key) != expected[key]:
			return false
	return order.size() == expected.size()


static func valid_report(report: Dictionary, data: Dictionary) -> bool:
	var market: Variant = report.get("weekly")
	var world: String = report.world_id
	var day: int = report.day
	var visit_market: bool = report.location_id == "weekly"
	if not market is Dictionary or not market.get("rented") is bool or not market.get("expired") is bool \
		or not market.get("results") is Array or not market.get("delivered") is Dictionary \
		or not market.get("customer") in CUSTOMERS[world]:
		return false
	if visit_market and (not is_open(day) or not report.sales.is_empty()):
		return false
	if not visit_market and not market.expired and market.delivered.is_empty():
		return false
	if market.rented:
		if not visit_market or not market.get("choice") in ["accept", "negotiate", "decline", "reminder", "delivered", "farewell"]:
			return false
	elif not market.results.is_empty() or not market.get("choice") in ["", "delivered"]:
		return false
	var order: Dictionary = data.worlds[world].order
	var deliveries: Dictionary = market.delivered.duplicate()
	var expected := {"order_advance": 0, "stall_rent": rent(world) if market.rented else 0, "order_delivery": 0}
	if not deliveries.is_empty():
		if not report.location_id in ["weekly", "shop"] or not order.is_empty() or market.expired \
			or market.choice != ("delivered" if visit_market else "") or not GameState.is_integer(deliveries.get("payment"), 1):
			return false
		expected.order_delivery = deliveries.payment
		deliveries.erase("payment")
		if deliveries.is_empty() or not valid_order(deliveries, world, day, not data.inheritance.is_empty()) \
			or not deliveries.recipe_id in data.recipes \
			or expected.order_delivery != deliveries.total - deliveries.advance:
			return false
	elif market.choice == "delivered":
		return false
	if market.expired and (not order.is_empty() or not market.choice in ["", "reminder"]):
		return false
	if market.choice == "reminder" and not market.expired:
		return false
	if market.expired and not (is_open(day) or is_open(day - 3)):
		return false
	if market.choice in ["accept", "negotiate"]:
		if order.is_empty() or order.start != day or order.due != day + (3 if market.choice == "negotiate" else 7):
			return false
		expected.order_advance = order.advance
	elif not order.is_empty() and order.start == day:
		return false
	return _valid_bookings(report, data, expected)


static func _valid_bookings(report: Dictionary, data: Dictionary, expected: Dictionary) -> bool:
	var world: String = report.world_id
	var visit_market: bool = report.location_id == "weekly"
	var slots: Array = []
	var ids: Array = []
	var sales: Array = []
	for result in report.weekly.results:
		if not result is Dictionary or not GameState.is_integer(result.get("slot"), 1) or result.slot > 3 or result.slot in slots \
			or not result.get("prototype_id") is String or result.prototype_id.is_empty() or result.prototype_id in ids \
			or not GameState.is_integer(result.get("price_minor"), 1) \
			or not result.get("sold") is bool:
			return false
		var restored := RestorationRules.is_find(result.get("recipe_id"))
		if restored:
			if data.format_version < 14:
				return false
			var lot: Dictionary = data.restoration.finds.get(result.prototype_id, {})
			if lot.is_empty() or lot.route < 0 or result.recipe_id != "restored_" + lot.kind \
					or (result.sold and (lot.sold != world or lot.sale_day != report.day)) \
					or (not result.sold and lot.sold != ""):
				return false
		elif not GameCatalog.RECIPES.has(result.get("recipe_id")):
			return false
		slots.append(result.slot)
		ids.append(result.prototype_id)
		if result.sold:
			if data.prototypes.has(result.prototype_id) or result.price_minor > (REAL_LIMIT if world == "real" else FANTASY_LIMIT):
				return false
			sales.append(result.price_minor)
		elif not restored and (not result.prototype_id in data.inventory.prototype_ids or data.prototypes[result.prototype_id].recipe_id != result.recipe_id):
			return false
	# Reconcile the original daily balance, even if a later debt payment has
	# already changed the current wallets. Market proceeds are transactions.
	var balance: Dictionary = report.start_money.duplicate()
	for transaction in report.transactions:
		var kind: String = transaction.get("kind", "")
		if expected.has(kind):
			if expected[kind] != transaction.amount:
				return false
			expected[kind] = 0
		elif kind == "stall_sale":
			if sales.is_empty() or sales.pop_front() != transaction.amount:
				return false
		elif not kind in ["regular_delivery", "rival_supply", "chance_purchase"] and (kind == "weekly_purchase") != visit_market:
			return false
		balance[transaction.currency] += transaction.amount if is_credit(kind) else -transaction.amount
		if balance[transaction.currency] < 0 or balance[transaction.currency] > GameState.MAX_VALUE:
			return false
	for currency in ["eur_cent", "fantasy_pfennig"]:
		if visit_market and (report.costs[currency] or report.income[currency]):
			return false
		if balance[currency] - report.costs[currency] + report.income[currency] != report.end_money[currency]:
			return false
	return sales.is_empty() and expected.values().count(0) == expected.size()


static func settle(state: GameState, world: String, transactions: Array, delivered: Dictionary, before: GameState = null) -> Dictionary:
	var local: Dictionary = state.data.worlds[world]
	var expired: bool = not local.order.is_empty() and local.day >= local.order.due
	if expired:
		local.order = {}
		local.reputation = maxi(0, local.reputation - LATE_PENALTY)
		local.fair_days = 0
	if not state.data.has("weekly") and not expired and delivered.is_empty():
		return {}
	var market: Dictionary = state.data.get("weekly", visit())
	var report := {"rented": market.rented, "customer": customer(state, world), "choice": market.choice,
		"expired": expired, "delivered": delivered.duplicate(), "results": []}
	var currency := GameCatalog.currency(world)
	# Today's exposure affects tomorrow's value, never this morning's quote.
	var prices := before if before != null else state
	for index in 3:
		var slot: Variant = market.slots[index]
		if slot == null:
			continue
		var id: String = slot.prototype_id
		var recipe: String = piece(state, id).recipe_id
		var sold: bool = slot.price_minor <= limit(prices, world, id) and state.data.money[currency] + slot.price_minor <= GameState.MAX_VALUE
		report.results.append({"slot": index + 1, "prototype_id": id, "recipe_id": recipe, "price_minor": slot.price_minor, "sold": sold})
		if sold:
			state.data.money[currency] += slot.price_minor
			if id in state.data.restoration.finds:
				var lot: Dictionary = state.data.restoration.finds[id]
				lot.sold = world
				lot.sale_day = local.day
			else:
				state.data.prototypes.erase(id)
			transactions.append({"kind": "stall_sale", "label": "Platz %d · %s" % [index + 1, GameCatalog.name_for(recipe)],
				"currency": currency, "amount": slot.price_minor})
		elif id not in state.data.restoration.finds:
			state.data.inventory.prototype_ids.append(id)
	state.data.erase("weekly")
	return report
