class_name LedgerRules
extends RefCounted
## One compact row per committed visit. All amounts are nonnegative minor units.
## Sales, refunds, purchases and recipes use the visited world's currency.
## Production can affect both wallets, even on a single sale.

enum { WORLD, DAY, PLACE, SALES, RESALE, PURCHASES, RECIPES, EURO_COSTS, SILVER_COSTS, RENT, STALL, ORDERS, MARKET_WIDTH }
const WIDTH := RENT # Keep ordinary days and format-7 history compact.
enum { VARIANT, PRICE, UNITS, QUALITY, APPRAISAL, ANALYZED_WIDTH }
const OFFER_WIDTH := QUALITY


static func entry(report: Dictionary, prototypes: Variant = null, before: GameState = null) -> Array:
	var local := GameCatalog.currency(report.world_id)
	var row := [report.world_id, report.day, report.location_id, report.income[local],
		0, 0, 0, report.costs.eur_cent, report.costs.fantasy_pfennig]
	var at_market: bool = report.location_id == "weekly"
	if at_market:
		row.append_array([0, 0, 0])
	for transaction in report.transactions:
		match transaction.get("kind", ""):
			"material_sale", "rival_supply": row[RESALE] += transaction.amount
			"stall_rent": row[RENT] += transaction.amount
			"stall_sale": row[STALL] += transaction.amount
			"order_advance", "order_delivery", "regular_delivery", "custom_delivery":
				if row.size() == WIDTH:
					row.append_array([0, 0, 0])
				row[ORDERS] += transaction.amount
			_: row[RECIPES if report.location_id == "library" else PURCHASES] += transaction.amount
	# Snapshot the offered variant before a sold prototype disappears. Zero
	# units means an unsuccessful offer. No extra column means older history.
	if prototypes != null and (report.location_id == "shop" or (at_market and row[RENT] > 0)):
		var offers := []
		for sale in (report.weekly.results if at_market else report.sales):
			var piece: Dictionary = WeeklyMarket.piece(before, sale.prototype_id) if before != null and at_market else prototypes[sale.prototype_id]
			var offer := [ChaosRules.variant_key(piece), sale.price_minor, _units(sale, at_market)]
			# Capture the same price basis that customers saw, before today's learning.
			if before != null and piece.analyzed:
				offer.append_array([piece.quality, TradeRules.value(piece, report.world_id, before)])
			offers.append(offer)
		row.append(offers)
	return row


static func _units(sale: Dictionary, at_market: bool) -> int:
	if at_market:
		return 1 if sale.sold else 0
	return 1 if sale.prototype_sold else int(sale.sold)


static func has_offers(row: Array) -> bool:
	return row.size() in [WIDTH + 1, MARKET_WIDTH + 1]


static func _valid_offers(row: Array, variants: Dictionary, source_version: int) -> bool:
	var at_market: bool = row[PLACE] == "weekly"
	if not (row[PLACE] == "shop" or (at_market and row[RENT] > 0)):
		return false
	var offers: Variant = row.back()
	if not offers is Array or offers.size() > 3:
		return false
	var revenue := 0
	for offer in offers:
		if not offer is Array or not offer.size() in [OFFER_WIDTH, ANALYZED_WIDTH] or not offer[VARIANT] is String \
			or not GameState.is_integer(offer[PRICE], 1) or not GameState.is_integer(offer[UNITS]):
			return false
		if offer.size() == ANALYZED_WIDTH:
			var q: Variant = offer[QUALITY]
			var worth: Variant = offer[APPRAISAL]
			if source_version < 11 or not (q is int or q is float) or not is_finite(q) or q < 0 or q > GameState.MAX_VALUE \
					or not (worth is int or worth is float) or not is_finite(worth) or worth < 0 or worth != floor(worth) or worth > GameState.MAX_VALUE * 1000:
				return false
		var key: String = offer[VARIANT]
		if key.begins_with("restored_") and (not at_market or source_version < 14 or offer.size() != OFFER_WIDTH):
			return false
		if not variants.has(key):
			var prototype := ChaosRules.prototype_from_key(key)
			if prototype.is_empty():
				return false
			variants[key] = 1 if RestorationRules.is_find(prototype.recipe_id) or TradeRules.is_unique(prototype) else GameCatalog.RECIPES[prototype.recipe_id].basis
		if offer[UNITS] > (1 if at_market else variants[key]):
			return false
		revenue += int(offer[PRICE]) * int(offer[UNITS])
	return revenue == row[STALL if at_market else SALES]


static func _matches_last_offers(row: Array, data: Dictionary) -> bool:
	var at_market: bool = row[PLACE] == "weekly"
	var report: Dictionary = data.last_summary
	var sales: Array = report.weekly.results if at_market else report.sales
	var offers: Array = row.back()
	if offers.size() != sales.size():
		return false
	for i in offers.size():
		var sale: Dictionary = sales[i]
		var offer: Array = offers[i]
		if not offer[VARIANT].begins_with(sale.recipe_id + ":") or offer[PRICE] != sale.price_minor \
			or offer[UNITS] != _units(sale, at_market):
			return false
		if RestorationRules.is_find(sale.recipe_id):
			var lot: Dictionary = data.restoration.finds[sale.prototype_id]
			if offer[VARIANT] != ChaosRules.variant_key(RestorationRules.market_piece(lot)):
				return false
			continue
		var prototype: Dictionary = data.prototypes.get(sale.get("prototype_id", ""), {})
		if not prototype.is_empty() and offer[VARIANT] != ChaosRules.variant_key(prototype):
			return false
		if not prototype.is_empty() and offer.size() == ANALYZED_WIDTH and (not prototype.analyzed or prototype.quality != offer[QUALITY]):
			return false
	return true


static func validate(data: Dictionary, source_version: int = GameState.FORMAT_VERSION) -> String:
	var ledger: Variant = data.get("ledger")
	if not ledger is Dictionary or not ledger.get("entries") is Array or not ledger.get("migrated") is bool:
		return "Das Geschäftsbuch ist unvollständig."
	var previous := {"real": 0, "fantasy": 0}
	var variants := {}
	var tracking := false
	for row in ledger.entries:
		if not row is Array or not row.size() in [WIDTH, WIDTH + 1, MARKET_WIDTH, MARKET_WIDTH + 1] or not row[WORLD] in GameState.WORLDS:
			return "Eine Buchung im Geschäftsbuch ist ungültig."
		if not GameState.is_integer(row[DAY], 1) or row[DAY] <= previous[row[WORLD]] or row[DAY] >= data.worlds[row[WORLD]].day:
			return "Die Welttage im Geschäftsbuch sind ungültig."
		previous[row[WORLD]] = row[DAY]
		var width: int = MARKET_WIDTH if row.size() >= MARKET_WIDTH else WIDTH
		for i in range(SALES, width):
			if not GameState.is_integer(row[i]):
				return "Ein Betrag im Geschäftsbuch ist ungültig."
		if width == MARKET_WIDTH:
			if source_version < 8 or not row[PLACE] in ["weekly", "shop"]:
				return "Die Marktbuchung passt nicht zum besuchten Ort."
			if row[PLACE] == "weekly":
				if not WeeklyMarket.is_open(row[DAY]) or not int(row[RENT]) in [0, WeeklyMarket.rent(row[WORLD])] or (row[STALL] and not row[RENT]):
					return "Standmiete oder Standverkauf ist ungültig."
			elif row[STALL] or row[RENT] or not row[ORDERS]:
				return "Die Auftragslieferung ist ungültig."
		elif not row[PLACE] in GameState.LOCATIONS:
			return "Der Ort im Geschäftsbuch ist ungültig."
		if has_offers(row):
			if source_version < 9 or not _valid_offers(row, variants, source_version):
				return "Preise oder Stückzahlen im Geschäftsbuch sind ungültig."
			tracking = true
		elif tracking and (row[PLACE] == "shop" or (row[PLACE] == "weekly" and row[RENT])):
			return "Die Angebote dieses Tages fehlen im Geschäftsbuch."
		if (row[PLACE] != "shop" and (row[SALES] or row[EURO_COSTS] or row[SILVER_COSTS])) \
			or (row[PLACE] != "library" and row[RECIPES]) \
			or ((row[PLACE] == "library" or (source_version < 12 and row[PLACE] == "shop")) and row[PURCHASES]) \
			or (row[RESALE] and row[PLACE] == "library"):
			return "Die Buchung passt nicht zum besuchten Ort."
		if row[PLACE] == "shop" and row[PURCHASES] and not ChanceRules.valid_purchase(data.event_seed, row[WORLD], row[DAY], row[PURCHASES]):
			return "Dieser Restposten gehört nicht zum Besuch."
		if row[RESALE] and row[PLACE] in ["shop", "weekly"]:
			if source_version < 10 or not RivalRules.valid_payment(data.event_seed, row[WORLD], row[DAY], row[RESALE]):
				return "Die Holzlieferung passt nicht zur Bitte der Konkurrenz."
	if ledger.entries.is_empty():
		if not ledger.migrated and not data.last_summary.is_empty():
			return "Der letzte Tag fehlt im Geschäftsbuch."
	elif not data.last_summary.has("transactions"):
		return "Geschäftsbuch und letzter Tagesbericht stimmen nicht überein."
	else:
		# Compare numbers individually. JSON parses integral values as floats.
		var expected := entry(data.last_summary)
		var actual: Array = ledger.entries.back()
		if actual.size() != expected.size() + int(has_offers(actual)):
			return "Geschäftsbuch und letzter Tagesbericht stimmen nicht überein."
		for i in expected.size():
			if actual[i] != expected[i]:
				return "Geschäftsbuch und letzter Tagesbericht stimmen nicht überein."
		if has_offers(actual) and not _matches_last_offers(actual, data):
			return "Die Angebote stimmen nicht mit dem letzten Tagesbericht überein."
	if source_version >= 14 and (not data.restoration.finds.is_empty() or variants.keys().any(RestorationRules.is_variant)) \
			and not RestorationRules.valid_history(data):
		return "Kauf, Reparatur und Standverkauf stimmen nicht mit dem Geschäftsbuch überein."
	return ""


static func _account() -> Dictionary:
	return {"sales": 0, "resale": 0, "purchases": 0, "recipes": 0, "production": 0, "rent": 0, "stall": 0, "orders": 0,
		"income": 0, "expenses": 0, "profit": 0, "history": []}


static func summarize(entries: Array, world: String = "", days: int = 0) -> Dictionary:
	var result := {"entries": [], "eur_cent": _account(), "fantasy_pfennig": _account()}
	var last_day := {"real": 0, "fantasy": 0}
	if days > 0:
		for row in entries:
			last_day[row[WORLD]] = row[DAY]
	for row in entries:
		if not world.is_empty() and row[WORLD] != world:
			continue
		if days > 0 and row[DAY] <= last_day[row[WORLD]] - days:
			continue
		result.entries.append(row)
		var local: Dictionary = result[GameCatalog.currency(row[WORLD])]
		local.sales += row[SALES]
		local.resale += row[RESALE]
		local.purchases += row[PURCHASES]
		local.recipes += row[RECIPES]
		if row.size() >= MARKET_WIDTH:
			local.rent += row[RENT]
			local.stall += row[STALL]
			local.orders += row[ORDERS]
		result.eur_cent.production += row[EURO_COSTS]
		result.fantasy_pfennig.production += row[SILVER_COSTS]
		for account in [result.eur_cent, result.fantasy_pfennig]:
			account.income = account.sales + account.resale + account.stall + account.orders
			account.expenses = account.purchases + account.recipes + account.production + account.rent
			account.profit = account.income - account.expenses
			account.history.append(account.profit)
	return result


## Demand and production limits are intentionally absent. Only actual sales
## count, and a price paid at a stall is kept apart from the same shop price.
static func products(entries: Array, world: String) -> Dictionary:
	var variants := {}
	var result := {"items": [], "units": 0, "offers": 0, "revenue": 0, "missing": 0}
	for row in entries:
		if row[WORLD] != world:
			continue
		if not has_offers(row):
			if row[PLACE] == "shop" or (row[PLACE] == "weekly" and row[RENT] > 0):
				result.missing += 1
			continue
		for offer in row.back():
			var key: String = offer[VARIANT]
			var price: int = offer[PRICE]
			var units: int = offer[UNITS]
			var revenue := units * price
			if not variants.has(key):
				variants[key] = {"key": key, "prototype": ChaosRules.prototype_from_key(key),
					"offers": 0, "units": 0, "revenue": 0, "prices": {}}
			var item: Dictionary = variants[key]
			var price_key := "%s/%d" % [row[PLACE], price]
			if not item.prices.has(price_key):
				item.prices[price_key] = {"price": price, "place": row[PLACE], "offers": 0,
					"units": 0, "revenue": 0, "first": row[DAY], "last": row[DAY]}
			var point: Dictionary = item.prices[price_key]
			point.last = row[DAY]
			for stats in [result, item, point]:
				stats.offers += 1
				stats.units += units
				stats.revenue += revenue
	for item in variants.values():
		item.prices = item.prices.values()
		item.prices.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			if a.last != b.last:
				return a.last > b.last
			return a.price < b.price)
		result.items.append(item)
	result.items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a.units != b.units:
			return a.units > b.units
		return a.key < b.key)
	return result


## This projection uses the actual wallet and active local days, independent
## of the selected history window. Today counts until its visit is committed.
static func daily_target(state: GameState, world: String) -> Dictionary:
	var contract: Dictionary = state.data.inheritance
	if contract.is_empty() or contract.results[world] != "open" or not state.ending().is_empty():
		return {}
	var remaining := maxi(0, InheritanceRules.DUE_DAY - int(state.data.worlds[world].day))
	var shortfall := maxi(0, contract.amounts[world] - state.data.money[GameCatalog.currency(world)])
	@warning_ignore("integer_division")
	var daily := (shortfall + remaining - 1) / remaining if remaining > 0 else 0
	return {"days": remaining, "shortfall": shortfall, "daily": daily}
