class_name CustomerReactions
extends RefCounted
## Pick one remark after settlement. The original state still has the sold pieces.
## Only the public caption and quote leave this class, never budgets or scores.

const VOICES := {
	"real": ["Eine Nachbarin", "Ein Besucher", "Eine Kundin", "Ein Passant"],
	"fantasy": ["Eine Reisende", "Ein Dorfältester", "Eine Kräuterfrau", "Ein Wanderer"]
}


static func for_report(before: GameState, report: Dictionary) -> Dictionary:
	var world: String = report.get("world_id", "")
	var rows: Array
	var stall: bool = report.get("location_id") == "weekly"
	if stall and report.get("weekly", {}).get("rented", false):
		rows = report.weekly.results
	elif report.get("location_id") == "shop":
		rows = report.get("sales", [])
	if rows.is_empty() or not world in GameState.WORLDS:
		return {}

	# Only attribute demand to an event when it actually changed the allocation.
	var event: String = report.get("event_id", "quiet")
	var ordinary := MarketRules.demand(before, world) if not stall and event in ["rumors", "concern", "curiosity"] else {}
	var town_slot: int = report.get("town", {}).get("slot", 0)
	var day: int = report.day
	var best := {}
	var rank := 0
	for index in rows.size():
		# Rotate equally informative remarks instead of always choosing slot one.
		var row: Dictionary = rows[(day - 1 + index) % rows.size()]
		var piece: Dictionary = before.data.prototypes.get(row.get("prototype_id", ""), {})
		if piece.is_empty() or piece.recipe_id != row.recipe_id:
			continue
		var speaker: String
		var remark: Dictionary
		if stall:
			speaker = report.weekly.customer
			remark = _stall(before, world, piece, row)
		else:
			# The town can remove the last customer or add one after chaos.
			# Do not credit either change to the original event or the price.
			if row.slot == town_slot and row.demand == 0:
				continue
			speaker = VOICES[world][(day + int(row.slot)) % VOICES[world].size()]
			var source_event := "quiet" if row.slot == town_slot else event
			remark = _shop(before, world, piece, row, source_event, ordinary.get(row.prototype_id, row.demand), day)
		if remark.is_empty() or remark.rank <= rank:
			continue
		rank = remark.rank
		best = {"slot": row.slot, "recipe_id": row.recipe_id, "speaker": speaker, "text": "„%s“" % remark.line}
	return best


static func _foreign_material(piece: Dictionary, world: String) -> String:
	var name := ""
	for id in piece.material_ids:
		var item := GameCatalog.material(id)
		if item.world != world:
			name = item.name
			if GameCatalog.is_exotic(id):
				break
	return name


static func _familiar_remark(before: GameState, world: String, piece: Dictionary, material: String) -> String:
	# An imported ingredient alone need not make a piece unusual.
	if ChaosRules.base_risk(piece, world) == 0:
		return "%s? Das passt gut zu diesem Stück." % material
	var key := ChaosRules.variant_key(piece)
	if before.data.worlds[world].familiarity.get(key, {}).get("reduction", 0) > 0:
		return "%s! Die Machart kenne ich inzwischen." % material
	return ""


static func _shop(before: GameState, world: String, piece: Dictionary, row: Dictionary, event: String, ordinary: int, day: int) -> Dictionary:
	var material := _foreign_material(piece, world)
	var variant: int = (day + int(row.slot)) % 3
	if event == "inspection":
		return {"rank": 6, "line": "Solange die Stadtwache vor der Tür steht, gehe ich lieber weiter." if world == "fantasy" else "Bei dem Auflauf vor dem Schaufenster komme ich lieber morgen wieder."}
	if row.demand == 0:
		if ordinary > 0:
			return {"rank": 6, "line": "Gestern hätte ich noch zugegriffen. Aber was man heute so hört …"}
		if not MarketRules.can_attract(piece, world, row.price_minor, before):
			return {"rank": 5, "line": [
				"Für den Preis bleibt das gute Stück hier.",
				"So viel wollte ich heute wirklich nicht ausgeben.",
				"Ich hätte es gern mitgenommen, aber das ist mir zu teuer."
			][variant]}
		return {"rank": 4, "line": [
			"Ich sehe mich erst noch bei den anderen Tischlern um.",
			"Schön gearbeitet. Für das Geld möchte ich aber noch vergleichen.",
			"Ich schlafe lieber noch eine Nacht darüber."
		][variant]}

	var sold: int = row.sold + int(row.prototype_sold)
	if sold == 0:
		return {}
	if event == "curiosity" and row.demand > ordinary and not material.is_empty():
		return {"rank": 6, "line": "%s! Jetzt verstehe ich, warum alle davon reden." % material}
	if row.get("unique", false):
		return {"rank": 4, "line": "%s an einem Einzelstück? Das kommt mit!" % material if not material.is_empty() else "Ein Einzelstück! Gut, dass ich heute vorbeigekommen bin."}
	if not material.is_empty() and (row.demand <= sold or variant == 0):
		var familiar := _familiar_remark(before, world, piece, material)
		if not familiar.is_empty():
			return {"rank": 4, "line": familiar}
		return {"rank": 4, "line": [
			"%s? So etwas bekommt man bei uns selten zu sehen.",
			"%s! Wo habt ihr das aufgetrieben?",
			"%s? Das muss ich zu Hause zeigen!"
		][variant] % material}
	if row.prototype_sold:
		return {"rank": 4, "line": "Das Stück aus dem Schaufenster? Das nehme ich gleich mit!"}
	if row.demand > sold:
		return {"rank": 4, "line": [
			"Ich hätte auch gern eins gehabt. Wann gibt es wieder welche?",
			"So viele vor mir in der Schlange! Heute gehe ich wohl leer aus.",
			"Schon alles vergeben? Beim nächsten Mal komme ich früher."
		][variant]}
	var category: String = GameCatalog.RECIPES[piece.recipe_id].category
	if row.price_minor < MarketRules.competitors(world, category, before)[0].price:
		return {"rank": 3, "line": "Günstiger als bei Alltagsmöbel! Da musste ich einfach zugreifen."}
	return {"rank": 2, "line": [
		"Genau so eins hat uns zu Hause noch gefehlt.",
		"Das passt zu uns. Der Preis auch!",
		"Ich weiß schon, wo das gute Stück stehen soll."
	][variant]}


static func _stall(before: GameState, world: String, piece: Dictionary, row: Dictionary) -> Dictionary:
	var preferred := WeeklyMarket.prefers(before, world, piece)
	var material := _foreign_material(piece, world)
	if not row.sold:
		# A sale can also have failed because the receiving wallet was full.
		if row.price_minor <= WeeklyMarket.limit(before, world, row.prototype_id):
			return {}
		if preferred:
			return {"rank": 5, "line": "Genau so etwas suche ich. Könnt ihr mir beim Preis entgegenkommen?"}
		if not material.is_empty():
			return {"rank": 5, "line": "%s? Schön anzusehen, aber so viel zahle ich nicht." % material}
		return {"rank": 5, "line": "Für den Preis gehe ich lieber noch eine Runde über den Markt."}
	if preferred:
		if TradeRules.is_unique(piece) and WeeklyMarket.collector(before, world):
			return {"rank": 4, "line": "Für ein Einzelstück wie dieses öffne ich gern den Geldbeutel."}
		if GameCatalog.RECIPES[piece.recipe_id].category == "chairs":
			return {"rank": 4, "line": "Endlich ein guter Platz für meine Gäste! Den Stuhl nehme ich."}
		return {"rank": 4, "line": "Da passen all meine Stoffballen hinein. Die Truhe nehme ich!" if piece.recipe_id == "wooden_chest" else "Der Tisch ist genau richtig für meine Waren. Abgemacht!"}
	if not material.is_empty():
		var familiar := _familiar_remark(before, world, piece, material)
		return {"rank": 3, "line": familiar if not familiar.is_empty() else "%s sehe ich hier selten. Ich nehme das Stück!" % material}
	return {"rank": 2, "line": "Eigentlich suchte ich etwas anderes. Bei dem Preis greife ich zu."}
