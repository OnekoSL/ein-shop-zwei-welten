class_name GameState
extends RefCounted
## Serializable domain data. UI nodes and the unfinished day never enter a save.

const FORMAT_VERSION := 16
const WORLDS := ["real", "fantasy"]
const LOCATIONS := ["shop", "smith", "sawmill", "tailor", "library"]
const MAX_VALUE := 1_000_000_000_000

var data: Dictionary


func _init() -> void:
	data = {
		"format_version": FORMAT_VERSION,
		"inheritance": {},
		"journal": JournalRules.initial(),
		"ledger": {"migrated": false, "entries": []},
		"event_seed": randi(),
		"money": {"eur_cent": 10000, "fantasy_pfennig": 10000},
		"inventory": {"materials": {}, "prototype_ids": []},
		"prototypes": {},
		"skills": {"carpentry": 1, "analysis": 0, "communication": 0, "repair": 0, "enchant": 0},
		"magic": EnchantmentRules.initial(),
		"restoration": RestorationRules.initial(),
		"year": YearEvents.initial(),
		"spirits": SpiritGuests.initial(),
		"next_prototype_id": 1,
		"recipes": ["kitchen_chair"],
		"worlds": {
			"real": {"day": 1, "display": [null, null, null], "price_week": 0, "prices": GameCatalog.prices("real", 0), "chaos": 0, "recovery_days": 0, "familiarity": {}, "reputation": ReputationRules.INITIAL_REPUTATION, "dumping_materials": {}},
			"fantasy": {"day": 1, "display": [null, null, null], "price_week": 0, "prices": GameCatalog.prices("fantasy", 0), "chaos": 0, "recovery_days": 0, "familiarity": {}, "reputation": ReputationRules.INITIAL_REPUTATION, "dumping_materials": {}}
		},
		"last_summary": {}
	}
	data.worlds.fantasy.custom = CustomOrders.initial()
	for world in data.worlds.values():
		world.order = {}
		world.fair_days = 0
		world.regulars = RegularCustomers.initial()
		world.rivals = RivalRules.initial()
		world.festival = FestivalRules.initial()
		world.chance = ChanceRules.initial()


func copy() -> GameState:
	var result := GameState.new()
	result.data = data.duplicate(true)
	return result


func ending() -> String:
	if not chaos_defeat_worlds().is_empty():
		return "chaos"
	if data.inheritance.is_empty() or "open" in data.inheritance.results.values():
		return ""
	match data.inheritance.results.values().count("paid"):
		2: return "good"
		1: return "partial"
		_: return "debt"


func chaos_defeat_worlds() -> Array[String]:
	# The saved chaos values are the source of truth, including older saves.
	var result: Array[String] = []
	for world in WORLDS:
		if data.worlds[world].chaos >= ChaosRules.MAX_CHAOS:
			result.append(world)
	return result


static func is_integer(value: Variant, minimum: int = 0) -> bool:
	return (value is int or value is float) and is_finite(float(value)) \
		and float(value) == floor(float(value)) and value >= minimum and value <= MAX_VALUE


static func _id(value: Variant) -> bool:
	return value is String and not value.strip_edges().is_empty()


static func _id_list(value: Variant) -> bool:
	if not value is Array:
		return false
	var seen: Dictionary = {}
	for entry in value:
		if not _id(entry) or seen.has(entry):
			return false
		seen[entry] = true
	return true


static func validate(value: Variant, source_version: int = FORMAT_VERSION) -> String:
	if not value is Dictionary:
		return "Der Spielstand enthält kein gültiges Zustandsobjekt."
	if source_version < 1 or source_version > FORMAT_VERSION or not is_integer(value.get("format_version"), 1) or value.format_version != source_version:
		return "Diese Spielstandversion wird nicht unterstützt (lesbar: 1 bis %d)." % FORMAT_VERSION
	if value.has("weekly"):
		return "Ein laufender Marktbesuch darf nicht gespeichert werden."
	var legacy := source_version == 1
	var pre_chaos := source_version <= 2
	if not legacy and not pre_chaos and (not is_integer(value.get("event_seed")) or value.event_seed > 4294967295):
		return "Der gespeicherte Ereigniszufall ist ungültig."
	for field in ["money", "inventory", "prototypes", "skills", "worlds", "last_summary"]:
		if not value.get(field) is Dictionary:
			return "Im Spielstand fehlt ein gültiger Bereich: " + field
	for currency in ["eur_cent", "fantasy_pfennig"]:
		if not is_integer(value.money.get(currency)):
			return "Der Spielstand enthält einen ungültigen Geldbestand."
	if not value.inventory.get("materials") is Dictionary or not _id_list(value.inventory.get("prototype_ids")):
		return "Der Lagerbestand ist ungültig."
	for material in value.inventory.materials:
		if not _id(material) or not is_integer(value.inventory.materials[material], 1):
			return "Der Materialbestand ist ungültig."
		if GameCatalog.material(material).is_empty() or (source_version < 8 and GameCatalog.is_exotic(material)):
			return "Unbekanntes Material im Spielstand: " + material
	if not _id_list(value.get("recipes")):
		return "Die bekannten Rezepte sind ungültig."
	for recipe in value.recipes:
		if not GameCatalog.RECIPES.has(recipe):
			return "Unbekanntes Rezept im Spielstand: " + recipe
	if not is_integer(value.skills.get("carpentry"), 1):
		return "Die Tischlerfähigkeit ist ungültig."
	if not legacy and (not is_integer(value.skills.get("analysis")) or not is_integer(value.get("next_prototype_id"), 1)):
		return "Analysefähigkeit oder Exemplar-Zähler fehlt."
	if source_version >= 13 and (not is_integer(value.skills.get("communication")) or value.skills.communication > 1):
		return "Die Angabe zu Kommunikation ist ungültig."
	for skill in value.skills:
		if not _id(skill) or not is_integer(value.skills[skill]):
			return "Der Fähigkeitsstand ist ungültig."
	var creation_orders: Dictionary = {}
	for prototype_id in value.prototypes:
		var prototype: Variant = value.prototypes[prototype_id]
		if not _id(prototype_id) or not prototype is Dictionary:
			return "Ein gebautes Exemplar ist ungültig."
		if not _id(prototype.get("recipe_id")) or not _id_list(prototype.get("material_ids")):
			return "Rezept oder Materialien eines Exemplars sind ungültig."
		if not GameCatalog.materials_match(prototype.recipe_id, prototype.material_ids):
			return "Rezept und Materialien eines Exemplars sind nicht kompatibel."
		if source_version < 8 and TradeRules.is_unique(prototype):
			return "Dieses Spielstandformat kennt noch keine Einzelstücke."
		var quality: Variant = prototype.get("quality")
		if not (quality is int or quality is float) or not is_finite(float(quality)) or quality < 0 or quality > MAX_VALUE:
			return "Die gespeicherte Qualität eines Exemplars ist ungültig."
		if not legacy:
			if not prototype.get("analyzed") is bool or not is_integer(prototype.get("created_order"), 1):
				return "Analysefreigabe oder Erstellreihenfolge eines Exemplars fehlt."
			if creation_orders.has(prototype.created_order) or prototype.created_order >= value.next_prototype_id:
				return "Die Erstellreihenfolge der Exemplare ist ungültig."
			creation_orders[prototype.created_order] = true
	if value.worlds.size() != WORLDS.size():
		return "Der Spielstand muss genau zwei Welten enthalten."
	var owners: Dictionary = {}
	for prototype_id in value.inventory.prototype_ids:
		owners[prototype_id] = true
	for world_id in WORLDS:
		var world: Variant = value.worlds.get(world_id)
		if not world is Dictionary or not is_integer(world.get("day"), 1) or not world.get("display") is Array:
			return "Welttag oder Auslage ist ungültig: " + world_id
		if world.display.size() > 3 or (not legacy and world.display.size() != 3):
			return "Die Auslage benötigt drei Plätze; bestehende zusätzliche Plätze werden nicht gelöscht."
		if not legacy:
			if not is_integer(world.get("price_week")) or not world.get("prices") is Dictionary:
				return "Die Materialpreise der Welt fehlen: " + world_id
			var expected := GameCatalog.prices(world_id, 0)
			if world.prices.size() != expected.size():
				return "Die Materialpreisliste ist unvollständig."
			for material_id in expected:
				if not is_integer(world.prices.get(material_id), 1):
					return "Ungültiger Materialpreis: " + material_id
		if not legacy and not pre_chaos:
			var chaos_error := _validate_chaos(world, world_id, source_version)
			if not chaos_error.is_empty():
				return chaos_error
		if source_version >= 4:
			var reputation_error := ReputationRules.validate_world(world, world_id, source_version >= 8)
			if not reputation_error.is_empty():
				return reputation_error
		for slot in world.display:
			if slot == null and not legacy:
				continue
			if not slot is Dictionary or not _id(slot.get("prototype_id")) or not is_integer(slot.get("price_minor")):
				return "Ein Auslagenplatz ist ungültig."
			if owners.has(slot.prototype_id):
				return "Ein Exemplar befindet sich an mehreren Orten."
			owners[slot.prototype_id] = true
	if owners.size() != value.prototypes.size():
		return "Die Zuordnung der gebauten Exemplare ist unvollständig."
	for prototype_id in owners:
		if not value.prototypes.has(prototype_id):
			return "Ein zugeordnetes Exemplar fehlt im Spielstand."
	if source_version >= 6:
		var inheritance_error := InheritanceRules.validate(value)
		if not inheritance_error.is_empty():
			return inheritance_error
	if source_version >= 8:
		for world_id in WORLDS:
			var world: Dictionary = value.worlds[world_id]
			if not WeeklyMarket.valid_order(world.get("order"), world_id, world.day, not value.inheritance.is_empty()):
				return "Ein gespeicherter Wochenmarktauftrag ist ungültig."
			if not world.order.is_empty() and not world.order.recipe_id in value.recipes:
				return "Das Rezept für den gespeicherten Auftrag fehlt."
			if source_version >= 9:
				var invalid := RegularCustomers.validate(world, world_id, not value.inheritance.is_empty(), value.recipes)
				if not invalid.is_empty():
					return invalid
			if source_version >= 10:
				var rival_error := RivalRules.validate(world, world_id)
				if not rival_error.is_empty():
					return rival_error
			if source_version >= 12:
				var chance_error := ChanceRules.validate(world, world_id, value.event_seed)
				if not chance_error.is_empty():
					return chance_error
				var festival_error := FestivalRules.validate(world, world_id, value)
				if not festival_error.is_empty():
					return festival_error
	if source_version >= 16:
		var magic_error := EnchantmentRules.validate(value)
		if not magic_error.is_empty():
			return magic_error
	if source_version >= 15:
		var year_error := YearEvents.validate(value)
		if not year_error.is_empty():
			return year_error
	if source_version >= 14:
		var repair_error := RestorationRules.validate(value)
		if not repair_error.is_empty():
			return repair_error
	if source_version >= 11:
		var journal_error := JournalRules.validate(value)
		if not journal_error.is_empty():
			return journal_error
	if source_version >= 13:
		var visitor_error := SpiritGuests.validate(value)
		if not visitor_error.is_empty():
			return visitor_error
	var summary: Dictionary = value.last_summary
	if not summary.is_empty():
		var weekly: bool = source_version >= 8 and summary.get("location_id") == "weekly"
		if not summary.get("world_id") in WORLDS or (not weekly and not summary.get("location_id") in LOCATIONS) or not is_integer(summary.get("day"), 1):
			return "Der letzte Tagesabschluss ist ungültig."
		if summary.day != value.worlds[summary.world_id].day - 1:
			return "Tageszähler und letzter Tagesabschluss stimmen nicht überein."
		if source_version >= 9 and not _valid_visitors(summary, value.event_seed):
			return "Kundenbericht oder Stadtnachrichten sind ungültig."
		if summary.has("transactions"):
			var report_error := _validate_report(summary, source_version)
			if not report_error.is_empty():
				return report_error
		if source_version >= 13 and not SpiritGuests.valid_report(summary, value):
			return "Der Besuch passt nicht zum Tagesbericht."
		if source_version >= 10 and not RivalRules.valid_report(summary, value.event_seed):
			return "Die Angaben zur Aushilfe stimmen nicht mit der Abrechnung überein."
		if source_version >= 12 and (not ChanceRules.valid_report(summary, value.event_seed) \
				or not ChanceRules.matches_saved(summary, value.worlds[summary.world_id])):
			return "Das Stadtereignis stimmt nicht mit dem Tagesbericht überein."
		if weekly or summary.has("weekly"):
			if source_version < 8 or not summary.has("transactions") or not WeeklyMarket.valid_report(summary, value):
				return "Der Bericht zum Wochenmarkt ist ungültig."
		if not legacy and not pre_chaos and (summary.has("chaos") or summary.has("event_id")):
			var trace: Variant = summary.get("chaos")
			if not summary.get("event_id") in ChaosRules.EVENTS or not trace is Dictionary:
				return "Das gespeicherte Tagesereignis ist ungültig."
			for key in ["offered", "before", "after", "risk", "roll"]:
				if not is_integer(trace.get(key)):
					return "Der gespeicherte Chaosverlauf ist ungültig."
			if trace.roll > 99 or trace.risk != maxi(trace.offered, trace.after):
				return "Ereignis und Chaosverlauf stimmen nicht überein."
			var old_rules: bool = source_version < 5 or trace.get("rules_version") == 1
			var current: Dictionary = value.worlds[summary.world_id]
			if old_rules:
				if trace.after != trace.before + (1 if trace.before < trace.offered else 0) \
					or (mini(ChaosRules.MAX_CHAOS, trace.after) if source_version >= 5 else trace.after) != current.chaos \
					or summary.event_id != ChaosRules.legacy_event_for(trace.risk, trace.roll):
					return "Der historische Chaosverlauf ist ungültig."
			else:
				if not is_integer(trace.get("rules_version"), 2) or trace.rules_version != 2:
					return "Die Chaosregelversion fehlt."
				for key in ["offered", "before", "after", "risk"]:
					if trace[key] > ChaosRules.MAX_CHAOS:
						return "Der Chaosverlauf überschreitet die Obergrenze."
				for key in ["recovery_before", "recovery_after"]:
					if not is_integer(trace.get(key)) or trace[key] >= ChaosRules.RECOVERY_DAYS:
						return "Der Erholungsverlauf ist ungültig."
				var expected := ChaosRules.evolution(trace.before, trace.offered, trace.recovery_before)
				if trace.after != expected.chaos or trace.recovery_after != expected.recovery_days \
					or current.chaos != trace.after or current.recovery_days != trace.recovery_after \
					or summary.event_id != ChaosRules.event_for(trace.risk, trace.roll, trace.offered):
					return "Ereignis, Erholung und Chaosverlauf stimmen nicht überein."
		if source_version >= 4 and summary.has("dumping"):
			var dumping_error := ReputationRules.validate_report(summary.dumping, summary.world_id)
			if not dumping_error.is_empty():
				return dumping_error
	if source_version >= 13:
		var custom_error := CustomOrders.validate(value)
		if not custom_error.is_empty():
			return custom_error
	if source_version >= 7:
		var ledger_error := LedgerRules.validate(value, source_version)
		if not ledger_error.is_empty():
			return ledger_error
	if source_version >= 16 and not EnchantmentRules.valid_visits(value):
		return "Verzauberung und Wiedersehen passen nicht zu den Ladenbesuchen."
	if source_version >= 15 and not YearEvents.valid_visits(value):
		return "Kalender, Tagesbericht und Jahreschronik stimmen nicht überein."
	return ""


static func _valid_visitors(report: Dictionary, event_seed: int) -> bool:
	if report.has("town"):
		var town: Variant = report.town
		if not town is Dictionary or not town.get("id") in TownEvents.NEWS or not is_integer(town.get("slot")) or town.slot > 3 \
				or not town.get("seasonal", false) is bool or town.id != TownEvents.draw(event_seed, report.world_id, report.day, town.get("seasonal", false)) \
				or (town.slot > 0 and report.location_id != "shop"):
			return false
	if report.has("reaction"):
		var reaction: Variant = report.reaction
		if not reaction is Dictionary or not is_integer(reaction.get("slot"), 1) or reaction.slot > 3 \
				or not reaction.get("recipe_id") in GameCatalog.RECIPES or not _id(reaction.get("speaker")) or not _id(reaction.get("text")):
			return false
	var payment := 0
	if report.get("transactions") is Array:
		for entry in report.transactions:
			if entry is Dictionary and entry.get("kind") == "regular_delivery":
				if payment > 0 or not is_integer(entry.get("amount"), 1):
					return false
				payment = entry.amount
	if not report.has("regular"):
		return payment == 0
	var guest: Variant = report.regular
	if not guest is Dictionary or not guest.get("status") in ["accepted", "declined", "delivered", "expired"] \
			or not _id(guest.get("name")) or not _id(guest.get("story")) or not guest.get("recipe_id") in GameCatalog.RECIPES \
			or not is_integer(guest.get("amount")) or not is_integer(guest.get("due")) or not guest.get("personal") is bool:
		return false
	return (payment > 0 and guest.amount == payment) if guest.status == "delivered" else payment == 0


static func _validate_chaos(world: Dictionary, world_id: String, source_version: int) -> String:
	if not is_integer(world.get("chaos")) or not world.get("familiarity") is Dictionary:
		return "Chaos oder Gewöhnung fehlt: " + world_id
	if source_version >= 5:
		if world.chaos > ChaosRules.MAX_CHAOS or not is_integer(world.get("recovery_days")) or world.recovery_days >= ChaosRules.RECOVERY_DAYS:
			return "Chaos oder Erholung liegt außerhalb des gültigen Bereichs."
	for key in world.familiarity:
		if not key is String:
			return "Die Warenart der Gewöhnung ist ungültig."
		var prototype := ChaosRules.prototype_from_key(key)
		var progress: Variant = world.familiarity[key]
		if prototype.is_empty() or not progress is Dictionary or (source_version < 8 and TradeRules.is_unique(prototype)):
			return "Die gespeicherte Gewöhnung ist ungültig."
		if not is_integer(progress.get("reduction")) or not is_integer(progress.get("streak")):
			return "Die Gewöhnungszähler sind ungültig."
		var base := ChaosRules.base_risk(prototype, world_id, source_version < 5)
		if progress.reduction > base or progress.streak >= ChaosRules.HABITUATION_DAYS \
			or (progress.reduction == base and progress.streak != 0):
			return "Die Gewöhnungszähler liegen außerhalb ihres Bereichs."
	return ""


static func _money_valid(value: Variant) -> bool:
	return value is Dictionary and is_integer(value.get("eur_cent")) and is_integer(value.get("fantasy_pfennig"))


static func _validate_report(report: Dictionary, source_version: int) -> String:
	for key in ["start_money", "end_money", "costs", "income"]:
		if not _money_valid(report.get(key)):
			return "Ungültige Geldbeträge im Handelsbericht."
	if not report.transactions is Array or not report.get("sales") is Array:
		return "Der Handelsbericht ist unvollständig."
	for entry in report.transactions:
		if not entry is Dictionary or not entry.get("label") is String or not entry.get("currency") in ["eur_cent", "fantasy_pfennig"] or not is_integer(entry.get("amount")):
			return "Eine Buchung im Handelsbericht ist ungültig."
		if entry.has("kind"):
			if entry.amount <= 0 or entry.currency != GameCatalog.currency(report.world_id):
				return "Der Buchungsbetrag passt nicht zu diesem Ort."
			if entry.kind == "material_sale":
				if not report.location_id in ["sawmill", "smith", "tailor"]:
					return "Ein Rohstoffverkauf im Handelsbericht ist ungültig."
			elif entry.kind == "custom_delivery":
				if source_version < 13 or report.world_id != "fantasy" or report.location_id != "shop":
					return "Die Maßanfertigung gehört in den Fantasyladen."
			elif entry.kind == "regular_delivery":
				if source_version < 9 or not report.location_id in ["shop", "weekly"]:
					return "Die persönliche Lieferung ist ungültig."
			elif entry.kind == "chance_purchase":
				if source_version < 12 or not report.location_id in ["shop", "weekly"]:
					return "Ein Restposten gehört in den Laden oder auf den Markt."
			elif entry.kind == "rival_supply":
				if source_version < 10 or not report.location_id in ["shop", "weekly"]:
					return "Die Aushilfe ist ungültig."
			elif source_version < 8 or not entry.kind in WeeklyMarket.TRANSACTION_NAMES or not report.has("weekly"):
				return "Eine Marktbuchung im Handelsbericht ist ungültig."
	for entry in report.sales:
		if not entry is Dictionary:
			return "Ein Verkauf im Handelsbericht ist ungültig."
		for key in ["slot", "demand", "limit", "affordable", "sold", "revenue", "price_minor"]:
			if not is_integer(entry.get(key)):
				return "Eine Verkaufszahl im Handelsbericht ist ungültig."
		if not GameCatalog.RECIPES.has(entry.get("recipe_id")) or not entry.get("prototype_sold") is bool or not _money_valid(entry.get("costs")):
			return "Ein Verkauf im Handelsbericht ist unvollständig."
		if entry.has("unique") and (source_version < 8 or not entry.unique is bool or not entry.unique or entry.sold != 0 \
			or entry.costs.eur_cent != 0 or entry.costs.fantasy_pfennig != 0 or entry.revenue != (entry.price_minor if entry.prototype_sold else 0)):
			return "Das Einzelstück wurde nicht als einmaliger Verkauf abgerechnet."
	return ""


static func decode(value: Variant) -> Dictionary:
	if not value is Dictionary:
		return {"state": null, "error": "Der Spielstand enthält kein gültiges Zustandsobjekt."}
	if not is_integer(value.get("format_version"), 1):
		return {"state": null, "error": "Diese Spielstandversion wird nicht unterstützt (lesbar: 1 bis %d)." % FORMAT_VERSION}
	var source_version: int = value.format_version
	var legacy := source_version == 1
	var pre_chaos := source_version <= 2
	var error := validate(value, source_version)
	if not error.is_empty():
		return {"state": null, "error": error}
	# Save verification reads the entire history twice per day. Validate current
	# saves once, then normalize into independent data without a migration copy.
	if source_version == FORMAT_VERSION:
		return {"state": _from_validated(value), "error": ""}
	var migrated: Dictionary = value.duplicate(true)
	if legacy:
		migrated.format_version = FORMAT_VERSION
		migrated.skills["analysis"] = migrated.skills.get("analysis", 0)
		var order := 1
		for prototype in migrated.prototypes.values():
			prototype["created_order"] = order
			prototype["analyzed"] = false
			order += 1
		migrated["next_prototype_id"] = order
		for world_id in WORLDS:
			var world: Dictionary = migrated.worlds[world_id]
			while world.display.size() < 3:
				world.display.append(null)
			world["price_week"] = 0
			world["prices"] = GameCatalog.prices(world_id, 0)
	if legacy or pre_chaos:
		migrated.format_version = FORMAT_VERSION
		# Stable across repeated loads before the first save in the new format.
		migrated["event_seed"] = hash(JSON.stringify(value))
		for world in migrated.worlds.values():
			world["chaos"] = 0
			world["familiarity"] = {}
	if source_version < 4:
		migrated.format_version = FORMAT_VERSION
		for world in migrated.worlds.values():
			world["reputation"] = ReputationRules.INITIAL_REPUTATION
			world["dumping_materials"] = {}
	if source_version < 5:
		migrated.format_version = FORMAT_VERSION
		for world_id in WORLDS:
			var world: Dictionary = migrated.worlds[world_id]
			world.chaos = mini(ChaosRules.MAX_CHAOS, world.chaos)
			world["recovery_days"] = 0
			for key in world.familiarity:
				var prototype := ChaosRules.prototype_from_key(key)
				var old_base := ChaosRules.base_risk(prototype, world_id, true)
				var new_base := ChaosRules.base_risk(prototype, world_id)
				# Preserve the learned fraction, including fully familiar products.
				world.familiarity[key].reduction = int(world.familiarity[key].reduction) * new_base / old_base if old_base > 0 else 0
		if migrated.last_summary.has("chaos"):
			# Keep historical sales and events under the rules that produced them.
			migrated.last_summary.chaos["rules_version"] = 1
	if source_version < 6:
		migrated.format_version = FORMAT_VERSION
		migrated["inheritance"] = {}
	if source_version < 7:
		migrated.format_version = FORMAT_VERSION
		migrated["ledger"] = {"migrated": true, "entries": []}
	if source_version < 8:
		migrated.format_version = FORMAT_VERSION
		for world in migrated.worlds.values():
			world["order"] = {}
			world["fair_days"] = 0
	if source_version < 9:
		migrated.format_version = FORMAT_VERSION
		for world in migrated.worlds.values():
			world["regulars"] = RegularCustomers.initial()
	if source_version < 10:
		migrated.format_version = FORMAT_VERSION
		for world in migrated.worlds.values():
			world["rivals"] = RivalRules.initial()
	if source_version < 11:
		migrated.format_version = FORMAT_VERSION
		migrated["journal"] = JournalRules.initial()
	if source_version < 12:
		migrated.format_version = FORMAT_VERSION
		for world in migrated.worlds.values():
			world.festival = FestivalRules.initial()
			world.chance = ChanceRules.initial()
	if source_version < 13:
		migrated.format_version = FORMAT_VERSION
		migrated.skills["communication"] = 0
		migrated["spirits"] = SpiritGuests.initial()
		migrated.worlds.fantasy["custom"] = CustomOrders.initial()
	if source_version < 14:
		migrated.format_version = FORMAT_VERSION
		migrated.skills["repair"] = 0
		migrated["restoration"] = RestorationRules.initial()
	if source_version < 15:
		migrated.format_version = FORMAT_VERSION
		migrated["year"] = YearEvents.initial()
	if source_version < 16:
		migrated.format_version = FORMAT_VERSION
		migrated.skills["enchant"] = 0
		migrated["magic"] = EnchantmentRules.initial()
	error = validate(migrated)
	if not error.is_empty():
		return {"state": null, "error": error}
	return {"state": _from_validated(migrated), "error": ""}


static func from_data(value: Dictionary) -> GameState:
	assert(validate(value).is_empty())
	return _from_validated(value)


static func _from_validated(value: Dictionary) -> GameState:
	var result := GameState.new()
	result.data = _normalize_numbers(value)
	# JSON represents numbers without distinguishing integers and floats.
	for key in result.data.money:
		result.data.money[key] = int(result.data.money[key])
	for key in result.data.inventory.materials:
		result.data.inventory.materials[key] = int(result.data.inventory.materials[key])
	for key in result.data.skills:
		result.data.skills[key] = int(result.data.skills[key])
	for section in [result.data.restoration.jobs, result.data.restoration.finds]:
		for piece in section.values():
			piece.route = int(piece.route)
	for world in result.data.worlds.values():
		world.day = int(world.day)
		# Relationship levels can also be negative, unlike ordinary money fields.
		for i in world.rivals.relations.size():
			world.rivals.relations[i] = int(world.rivals.relations[i])
		world.price_week = int(world.price_week)
		for material_id in world.prices:
			world.prices[material_id] = int(world.prices[material_id])
		for slot in world.display:
			if slot != null:
				slot.price_minor = int(slot.price_minor)
	result.data.next_prototype_id = int(result.data.next_prototype_id)
	for prototype in result.data.prototypes.values():
		prototype.created_order = int(prototype.created_order)
	if not result.data.last_summary.is_empty():
		result.data.last_summary.day = int(result.data.last_summary.day)
	result.data.format_version = FORMAT_VERSION
	return result


static func _normalize_numbers(value: Variant) -> Variant:
	if value is Dictionary:
		var result: Dictionary = {}
		for key in value:
			result[key] = _normalize_numbers(value[key])
		return result
	if value is Array:
		var result: Array = []
		for entry in value:
			result.append(_normalize_numbers(entry))
		return result
	return int(value) if (value is float and is_integer(value)) else value
