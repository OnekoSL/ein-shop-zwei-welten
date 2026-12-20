class_name JournalAnalysis
extends RefCounted
## Only appraised offers carry a historical value. Keep qualities separate,
## including when the original prototype was sold and no longer exists.

static func key(piece: Dictionary) -> String:
	return ChaosRules.variant_key(piece) + "/" + str(float(piece.quality))


static func _item(piece: Dictionary) -> Dictionary:
	return {"piece": piece, "id": "", "real": [], "fantasy": []}


static func collect(state: GameState) -> Dictionary:
	var items := {}
	for id in state.data.prototypes:
		var piece: Dictionary = state.data.prototypes[id]
		if piece.analyzed:
			var code := key(piece)
			if not items.has(code):
				items[code] = _item(piece)
				items[code].id = id
	var rows: Array = state.data.ledger.entries
	for i in range(rows.size() - 1, -1, -1):
		var row: Array = rows[i]
		if not LedgerRules.has_offers(row):
			continue
		var world: String = row[LedgerRules.WORLD]
		for offer in row.back():
			if offer.size() != LedgerRules.ANALYZED_WIDTH:
				continue
			var variant: String = offer[LedgerRules.VARIANT]
			var code := variant + "/" + str(float(offer[LedgerRules.QUALITY]))
			if not items.has(code):
				var piece := ChaosRules.prototype_from_key(variant)
				piece.quality = offer[LedgerRules.QUALITY]
				items[code] = _item(piece)
			items[code][world].append({"day": row[LedgerRules.DAY], "location": row[LedgerRules.PLACE],
				"price": offer[LedgerRules.PRICE], "units": offer[LedgerRules.UNITS], "worth": offer[LedgerRules.APPRAISAL]})
	return items


static func summary(item: Dictionary, world: String, state: GameState) -> Dictionary:
	var records: Array = item[world]
	var units := 0
	for entry in records:
		units += int(entry.units)
	var current := TradeRules.value(item.piece, world, state)
	return {"current": current, "total": units, "offers": records.size(), "last": {} if records.is_empty() else records[0],
		"initial": TradeRules.value(item.piece, world)}
