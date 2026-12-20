class_name CustomOrders
extends RefCounted
## One private commission per guest. Keep the agreed terms and the actual
## delivered variant. Money, reactions and deadlines follow from that record.

const BUDGETS := {"fenja": 12000, "borin": 16000, "aelira": 14000, "lumi": 10000}
const TERMS := {"3": 100, "7": 90, "14": 80}
const WISHES := {
	"fenja": {
		"recipe": "padded_chair", "material": "velvet", "quality": 25, "grade": "fein gepolstert",
		"wish": "Wenn ich nach dem Tanz die Stiefel ausziehe, möchte ich die Füße unterziehen. Dieser Samt aus deiner Welt wäre so weich an den Zehen.",
		"thanks": "Schau, sogar mein Schwanz findet neben mir Platz!",
		"regret": "An der Kante drückt etwas durch den Samt. Da lege ich noch ein Kissen hin."
	},
	"borin": {
		"recipe": "wooden_chest", "material": "stainless_nails", "quality": 30, "grade": "besonders robust",
		"wish": "Das Grubenwasser frisst mir die Nägel aus der Werkzeugtruhe. Hält dieser Edelstahl aus deiner Welt, was er verspricht?",
		"thanks": "Kein Knarzen, obwohl alle vier Hämmer drinliegen. Genauso hab ich mir das vorgestellt.",
		"regret": "Der Deckel sitzt schief. Für meine Feilen wird es reichen."
	},
	"aelira": {
		"recipe": "bookshelf", "material": "oak", "quality": 28, "grade": "sorgfältig gefügt",
		"wish": "Eine Eichel aus deinem Wald hat bei uns Wurzeln geschlagen. Die Aufzeichnungen über ihren Wuchs möchte ich in einem Regal aus demselben Holz sammeln.",
		"thanks": "Die Jahresringe laufen über zwei Böden weiter. Fast wie die Zeilen in meinem Buch.",
		"regret": "Ein paar Splitter stehen ab. Ich werde die Böden mit Filz auslegen."
	},
	"lumi": {
		"recipe": "side_table", "material": "rune_nails", "quality": 20, "grade": "standfest",
		"wish": "Früher stand hier eine Laterne. Ich möchte ihr Licht an diesem Platz nachzeichnen. Die Runen im Tisch könnten es für mich festhalten.",
		"thanks": "Da! Vier kleine Sterne, mitten am Tag. Oma hätte sie sofort gezählt.",
		"regret": "Das Licht zittert, wenn der Tisch wackelt. Ich versuche es mit einem Keil."
	}
}


static func initial() -> Dictionary:
	return {}


static func limit(id: String, days: int) -> int:
	@warning_ignore("integer_division")
	return int(BUDGETS.get(id, 0)) * int(TERMS.get(str(days), 0)) / 100


static func _latest(data: Dictionary) -> int:
	return GameState.MAX_VALUE - 1 if data.inheritance.is_empty() else InheritanceRules.DUE_DAY - 1


static func next_due(state: GameState) -> int:
	var local: Dictionary = state.data.worlds.fantasy
	var due := 0
	for order in local.custom.values():
		if order.delivery.is_empty() and local.day <= order.due and (due == 0 or order.due < due):
			due = order.due
	return due


static func available_terms(state: GameState, id: String) -> Array[int]:
	var result: Array[int] = []
	var local: Dictionary = state.data.worlds.fantasy
	if not WISHES.has(id) or local.custom.has(id) or not SpiritGuests.can_talk(state, id) \
			or SpiritGuests.bond(state, id) < 1:
		return result
	for days in TERMS:
		if local.day + int(days) <= _latest(state.data):
			result.append(int(days))
	return result


static func propose(state: GameState, id: String, price: int, days: int) -> bool:
	if not days in available_terms(state, id) or not WISHES[id].recipe in state.data.recipes \
			or price < 1 or price > limit(id, days):
		return false
	var local: Dictionary = state.data.worlds.fantasy
	local.custom[id] = {"start": local.day, "due": local.day + days, "price": price, "delivery": {}}
	return true


static func _matches(piece: Dictionary, id: String) -> bool:
	return piece.get("recipe_id") == WISHES[id].recipe and WISHES[id].material in piece.material_ids


static func candidates(state: GameState, id: String) -> Array[String]:
	var matches: Array[String] = []
	var local: Dictionary = state.data.worlds.fantasy
	var order: Dictionary = local.custom.get(id, {})
	if order.is_empty() or local.day > order.due or not order.delivery.is_empty() or not state.ending().is_empty():
		return matches
	for key in state.data.inventory.prototype_ids:
		if _matches(state.data.prototypes[key], id):
			matches.append(key)
	return matches


static func _payment(id: String, order: Dictionary, quality: float) -> Dictionary:
	var amount := int(order.price)
	if quality < WISHES[id].quality:
		@warning_ignore("integer_division")
		amount = (amount + 1) / 2
	var label: String = SpiritGuests.profile(id).name + " · " + GameCatalog.name_for(WISHES[id].recipe)
	return {"kind": "custom_delivery", "label": label, "amount": amount, "currency": GameCatalog.currency("fantasy")}


static func preview(state: GameState, id: String, piece_id: String) -> Dictionary:
	if not piece_id in candidates(state, id):
		return {}
	var piece: Dictionary = state.data.prototypes[piece_id]
	var payment := _payment(id, state.data.worlds.fantasy.custom[id], piece.quality)
	return {"payment": payment, "satisfied": piece.quality >= WISHES[id].quality,
		"payable": state.data.money.fantasy_pfennig + payment.amount <= GameState.MAX_VALUE}


static func _reaction(state: GameState, id: String, reputation: int) -> void:
	SpiritGuests.adjust_bond(state, id, signi(reputation))
	var local: Dictionary = state.data.worlds.fantasy
	local.reputation = clampi(local.reputation + reputation, 0, ReputationRules.INITIAL_REPUTATION)
	if reputation < 0:
		local.fair_days = 0


static func deliver(state: GameState, id: String, piece_id: String) -> Dictionary:
	var result := preview(state, id, piece_id)
	if not result.get("payable", false):
		return {}
	var local: Dictionary = state.data.worlds.fantasy
	var piece: Dictionary = state.data.prototypes[piece_id]
	local.custom[id].delivery = {"day": local.day, "variant": ChaosRules.variant_key(piece), "quality": piece.quality}
	state.data.inventory.prototype_ids.erase(piece_id)
	state.data.prototypes.erase(piece_id)
	state.data.money.fantasy_pfennig += result.payment.amount
	_reaction(state, id, 1 if result.satisfied else -1)
	return result.payment


static func risk(state: GameState, world: String) -> int:
	if world != "fantasy":
		return 0
	var local: Dictionary = state.data.worlds.fantasy
	var exposure := 0
	for order in local.get("custom", {}).values():
		if order.delivery.get("day") == local.day:
			var piece := ChaosRules.prototype_from_key(order.delivery.variant)
			if ChaosRules.product_risk(state, world, piece) > 0:
				exposure += 1
	return mini(3, exposure)


static func _events(orders: Dictionary, day: int) -> Dictionary:
	var result := {}
	for id in orders:
		var order: Dictionary = orders[id]
		if order.delivery.get("day") == day:
			result[id] = "delivered" if order.delivery.quality >= WISHES[id].quality else "disappointed"
		elif order.delivery.is_empty() and order.due == day:
			result[id] = "expired"
		elif order.start == day:
			result[id] = "accepted"
	return result


static func close_day(state: GameState, world: String) -> Dictionary:
	if world != "fantasy":
		return {}
	var local: Dictionary = state.data.worlds.fantasy
	var events := _events(local.custom, local.day)
	for id in events:
		if events[id] == "expired":
			_reaction(state, id, -2)
	return events


static func summary(events: Dictionary) -> String:
	var lines: Array[String] = []
	for id in events:
		var guest: String = SpiritGuests.profile(id).name
		match events[id]:
			"accepted": lines.append("%s hat dein Angebot angenommen." % guest)
			"expired": lines.append("%s hat vergeblich gewartet. Der Auftrag ist verfallen. Bindung und Ansehen sinken." % guest)
			"delivered": lines.append("%s freut sich über die Maßanfertigung. „%s“" % [guest, WISHES[id].thanks])
			"disappointed": lines.append("%s ist enttäuscht und bezahlt den halben Preis. „%s“" % [guest, WISHES[id].regret])
	return "\n".join(lines)


static func _valid_order(data: Dictionary, id: String, order: Dictionary) -> bool:
	var today: int = data.worlds.fantasy.day
	if order.size() != 4 or not GameState.is_integer(order.get("start"), 1) or order.start >= today \
			or not GameState.is_integer(order.get("due"), order.start + 1) or order.due > _latest(data) \
			or not GameState.is_integer(order.get("price"), 1) or order.price > limit(id, order.due - order.start) \
			or not order.get("delivery") is Dictionary or not WISHES[id].recipe in data.recipes \
			or SpiritGuests.visitor(order.start) != id:
		return false
	var history: Array = data.spirits[id].log
	if history.is_empty() or history.front().day > order.start:
		return false
	var delivery: Dictionary = order.delivery
	var bond := history.filter(func(turn): return turn.choice != "private").size()
	if not delivery.is_empty():
		var quality: Variant = delivery.get("quality")
		if delivery.size() != 3 or not GameState.is_integer(delivery.get("day"), order.start) \
				or delivery.day > order.due or delivery.day >= today or not delivery.get("variant") is String \
				or not _matches(ChaosRules.prototype_from_key(delivery.variant), id) \
				or not (quality is int or quality is float) or not is_finite(quality) or quality < 0 or quality > GameState.MAX_VALUE:
			return false
		bond += 1 if quality >= WISHES[id].quality else -1
	elif today > order.due:
		bond -= 1
	return data.spirits[id].bond == clampi(bond, 0, 3)


static func _valid_report(orders: Dictionary, report: Dictionary) -> bool:
	if report.is_empty():
		return orders.is_empty()
	if not GameState.is_integer(report.get("day"), 1) or not report.get("transactions", []) is Array:
		return false
	var events := _events(orders, report.day) if report.get("world_id") == "fantasy" else {}
	if not report.get("custom", {}) is Dictionary or report.has("custom") == events.is_empty() \
			or report.get("custom", {}) != events:
		return false
	var expected := {}
	for id in events:
		if events[id] != "expired" and report.get("location_id") != "shop":
			return false
		if events[id] in ["delivered", "disappointed"]:
			var payment := _payment(id, orders[id], orders[id].delivery.quality)
			expected[payment.label] = payment.amount
	for row in report.get("transactions", []):
		if row is Dictionary and row.get("kind") == "custom_delivery":
			if row.size() != 4 or row.get("currency") != "fantasy_pfennig" or not GameState.is_integer(row.get("amount"), 1) \
					or not row.get("label") is String or expected.get(row.label) != row.amount:
				return false
			expected.erase(row.label)
	return expected.is_empty()


static func _matches_ledger(orders: Dictionary, ledger: Dictionary) -> bool:
	# Past reports are gone, but the ledger retains the visit and the day's
	# combined commission receipts. Other kinds of orders can add to them.
	if orders.is_empty():
		return true
	var visits := {}
	for id in orders:
		var order: Dictionary = orders[id]
		visits.get_or_add(int(order.start), 0)
		if not order.delivery.is_empty():
			var day := int(order.delivery.day)
			visits[day] = visits.get(day, 0) + _payment(id, order, order.delivery.quality).amount
	for row in ledger.entries:
		if not row is Array or row.size() < LedgerRules.WIDTH or not GameState.is_integer(row[LedgerRules.DAY], 1):
			return false
		var day := int(row[LedgerRules.DAY])
		if row[LedgerRules.WORLD] != "fantasy" or not visits.has(day):
			continue
		if row[LedgerRules.PLACE] != "shop" or (visits[day] > 0 and (row.size() < LedgerRules.MARKET_WIDTH \
				or not GameState.is_integer(row[LedgerRules.ORDERS], visits[day]))):
			return false
		visits.erase(day)
		if visits.is_empty():
			return true
	return false


static func validate(data: Dictionary) -> String:
	var orders: Variant = data.worlds.fantasy.get("custom")
	if not orders is Dictionary:
		return "Die Angaben zu Maßanfertigungen fehlen."
	for id in orders:
		if not WISHES.has(id) or not orders[id] is Dictionary or not _valid_order(data, id, orders[id]):
			return "Eine Maßanfertigung passt nicht zum Gast, zur Frist oder zur Lieferung."
	if not _valid_report(orders, data.last_summary):
		return "Der Tagesbericht passt nicht zu den Maßanfertigungen."
	if not _matches_ledger(orders, data.ledger):
		return "Im Geschäftsbuch fehlt ein Termin oder die Zahlung für eine Maßanfertigung."
	return ""
