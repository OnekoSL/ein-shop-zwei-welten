class_name LedgerRules
extends RefCounted
## One compact row per committed visit. All amounts are nonnegative minor units.
## Sales, refunds, purchases and recipes use the visited world's currency.
## Production can affect both wallets, even on a single sale.

enum { WORLD, DAY, PLACE, SALES, RESALE, PURCHASES, RECIPES, EURO_COSTS, SILVER_COSTS, RENT, STALL, ORDERS, MARKET_WIDTH }
const WIDTH := RENT # Keep ordinary days and format-7 history compact.


static func entry(report: Dictionary) -> Array:
	var local := GameCatalog.currency(report.world_id)
	var row := [report.world_id, report.day, report.location_id, report.income[local],
		0, 0, 0, report.costs.eur_cent, report.costs.fantasy_pfennig]
	if report.location_id == "weekly" or not report.get("weekly", {}).get("delivered", {}).is_empty():
		row.append_array([0, 0, 0])
	for transaction in report.transactions:
		match transaction.get("kind", ""):
			"material_sale": row[RESALE] += transaction.amount
			"stall_rent": row[RENT] += transaction.amount
			"stall_sale": row[STALL] += transaction.amount
			"order_advance", "order_delivery": row[ORDERS] += transaction.amount
			_: row[RECIPES if report.location_id == "library" else PURCHASES] += transaction.amount
	return row


static func validate(data: Dictionary, source_version: int = GameState.FORMAT_VERSION) -> String:
	var ledger: Variant = data.get("ledger")
	if not ledger is Dictionary or not ledger.get("entries") is Array or not ledger.get("migrated") is bool:
		return "Das Geschäftsbuch ist unvollständig."
	var previous := {"real": 0, "fantasy": 0}
	for row in ledger.entries:
		if not row is Array or not row.size() in [WIDTH, MARKET_WIDTH] or not row[WORLD] in GameState.WORLDS:
			return "Eine Buchung im Geschäftsbuch ist ungültig."
		if not GameState.is_integer(row[DAY], 1) or row[DAY] <= previous[row[WORLD]] or row[DAY] >= data.worlds[row[WORLD]].day:
			return "Die Welttage im Geschäftsbuch sind ungültig."
		previous[row[WORLD]] = row[DAY]
		for i in range(SALES, row.size()):
			if not GameState.is_integer(row[i]):
				return "Ein Betrag im Geschäftsbuch ist ungültig."
		if row.size() == MARKET_WIDTH:
			if source_version < 8 or not row[PLACE] in ["weekly", "shop"]:
				return "Die Marktbuchung passt nicht zum besuchten Ort."
			if row[PLACE] == "weekly":
				if not WeeklyMarket.is_open(row[DAY]) or row[RESALE] or not int(row[RENT]) in [0, WeeklyMarket.rent(row[WORLD])] or (row[STALL] and not row[RENT]):
					return "Standmiete oder Standverkauf ist ungültig."
			elif row[STALL] or row[RENT] or not row[ORDERS]:
				return "Die Auftragslieferung ist ungültig."
		elif not row[PLACE] in GameState.LOCATIONS:
			return "Der Ort im Geschäftsbuch ist ungültig."
		if (row[PLACE] != "shop" and (row[SALES] or row[EURO_COSTS] or row[SILVER_COSTS])) \
			or (row[PLACE] != "library" and row[RECIPES]) \
			or (row[PLACE] in ["shop", "library"] and (row[PURCHASES] or row[RESALE])):
			return "Die Buchung passt nicht zum besuchten Ort."
	if ledger.entries.is_empty():
		if not ledger.migrated and not data.last_summary.is_empty():
			return "Der letzte Tag fehlt im Geschäftsbuch."
	elif not data.last_summary.has("transactions"):
		return "Geschäftsbuch und letzter Tagesbericht stimmen nicht überein."
	else:
		# Compare numbers individually. JSON parses integral values as floats.
		var expected := entry(data.last_summary)
		var actual: Array = ledger.entries.back()
		if actual.size() != expected.size():
			return "Geschäftsbuch und letzter Tagesbericht stimmen nicht überein."
		for i in expected.size():
			if actual[i] != expected[i]:
				return "Geschäftsbuch und letzter Tagesbericht stimmen nicht überein."
	return ""


static func _account() -> Dictionary:
	return {"sales": 0, "resale": 0, "purchases": 0, "recipes": 0, "production": 0, "rent": 0, "stall": 0, "orders": 0,
		"income": 0, "expenses": 0, "profit": 0, "history": []}


static func summarize(entries: Array, world: String = "") -> Dictionary:
	var result := {"entries": [], "eur_cent": _account(), "fantasy_pfennig": _account()}
	for row in entries:
		if not world.is_empty() and row[WORLD] != world:
			continue
		result.entries.append(row)
		var local: Dictionary = result[GameCatalog.currency(row[WORLD])]
		local.sales += row[SALES]
		local.resale += row[RESALE]
		local.purchases += row[PURCHASES]
		local.recipes += row[RECIPES]
		if row.size() == MARKET_WIDTH:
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
