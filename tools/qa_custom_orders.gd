extends SceneTree
## Godot --headless --path game --script <absolute>/tools/qa_custom_orders.gd -- <isolated output>
## Play through the library, conversations, crafting, handover and saving.
## Only the explicit boundary and corruption probes alter detached data.

const REAL := "real"
const FANTASY := "fantasy"
const CHEST := "wooden_chest"
const PADDED := "padded_chair"
var directory: String
var saves: RejectOnce
var session: GameSession
var passed: Array[String] = []
var failed: Array[String] = []


class RejectOnce extends SaveService:
	var reject := false

	func save_game(state: GameState, preserve_backup: bool = false) -> String:
		if reject:
			reject = false
			return "Simulierter Schreibfehler"
		return super.save_game(state, preserve_backup)


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or args[0].is_empty():
		printerr("An isolated output directory is required.")
		quit(1)
		return
	directory = args[0].path_join("run-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		quit(1)
		return
	_run.call_deferred()


func _check(ok: bool, label: String) -> bool:
	if ok:
		passed.append(label)
	else:
		failed.append(label)
		printerr("FAIL: ", label)
	return ok


func _run() -> void:
	var done := _check(_play(), "Inclusive deadline and two different outcomes")
	if done:
		_check(_corrupt(), "Malformed terms, proof of delivery, guest bond, report and transaction")
		_check(_expiry(), "Expired commission resolves once even on a supplier day")
	_check(_limits(), "Communication, recipe, skill, day 365 and historical free play")
	var output := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if output == null:
		quit(1)
		return
	output.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	output.close()
	print("CUSTOM ORDERS QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _enter(world: String, place: String = "shop") -> bool:
	return session.choose_world(world) and session.visit(place)


func _end() -> bool:
	return session.end_round() and session.finish_event() and session.next_round()


func _reload() -> bool:
	var before := session.state.data.duplicate(true)
	session = GameSession.new(saves)
	return session.continue_game().is_empty() and session.state.data == before


func _setup(key: String) -> bool:
	saves = RejectOnce.new(directory.path_join(key))
	session = GameSession.new(saves)
	if not session.new_game("normal") or not session.read_letter():
		return false
	for day in range(1, 6):
		if not _enter(REAL):
			return false
		if day == 1 and not session.exhibit("p000001", 0, 2000):
			return false
		if day == 2 and not (session.craft("kitchen_chair", ["pine", "real_iron_nails"]) \
				and session.exhibit(session.state.data.inventory.prototype_ids.back(), 0, 2000)):
			return false
		if not _end():
			return false
	if not _enter(REAL, "library") or session.learn("communication") or not session.buy_recipe(CHEST) \
			or not session.buy_recipe(PADDED) or not _end():
		return false
	if not _enter(REAL, "sawmill") or not session.buy_material("pine", 2) or not session.buy_material("beech", 2) or not _end():
		return false
	if not _enter(REAL, "smith") or not session.buy_material("real_iron_nails", 2) \
			or not session.buy_material("stainless_nails", 2) or not _end():
		return false
	if not _enter(REAL, "tailor") or not session.buy_material("velvet", 1) or not _end():
		return false
	if not _enter(FANTASY, "library") or not session.learn("communication") or not _end() or not _enter(FANTASY):
		return false
	return session.state.data.worlds.fantasy.day == 2


func _offer_view() -> bool:
	var view := _view()
	var term := view.find_child("CustomDays_fenja", true, false) as OptionButton
	var price := view.find_child("CustomPrice_fenja", true, false) as LineEdit
	var submit := view.find_child("CustomOffer_fenja", true, false) as Button
	var sent := []
	view.command_requested.connect(func(action, args): sent.append([action, args]))
	var valid := term != null and price != null and submit != null and submit.disabled
	if valid:
		price.text = "108,01"
		price.text_changed.emit(price.text)
		valid = not submit.disabled
		term.select(1)
		term.item_selected.emit(1)
		valid = valid and submit.disabled
		price.text = "101,01"
		price.text_changed.emit(price.text)
		valid = valid and not submit.disabled
		submit.pressed.emit()
	view.free()
	return valid and sent == [["offer_custom", ["fenja", 10101, 7]]]


func _view() -> TradeView:
	var view := TradeView.new()
	view.theme = load("res://ui/shop_theme.tres")
	view.world_id = FANTASY
	view.location_id = "shop"
	view.state = session.state
	view._body = UiHelpers.column(view)
	CustomOrdersView.show_orders(view)
	return view


func _play() -> bool:
	if not _check(_setup("delivery"), "Earn money, buy supplies and learn communication in Fantasy"):
		return false
	if not _check(not session.offer_custom("fenja", 10000, 3) and session.answer_spirit("share") \
			and not session.offer_custom("borin", 5000, 7) and not session.offer_custom("missing", 100, 3),
			"Only a familiar visitor can agree"):
		return false
	var before := session.state.data.duplicate(true)
	for pair in [[0, 3], [-1, 7], [12001, 3], [10801, 7], [9601, 14], [1, 0], [1, 8]]:
		if session.offer_custom("fenja", pair[0], pair[1]):
			return false
	if not _check(_offer_view() and session.state.data == before, "Quote reacts to term and decimal price without mutating state"):
		return false
	if not _check(session.offer_custom("fenja", 10101, 7) and not session.offer_custom("fenja", 10100, 3) \
			and _end() and _reload() and session.state.data.last_summary.custom == {"fenja": "accepted"} \
			and session.state.data.money == before.money and CustomOrders.next_due(session.state) == 9,
			"Price locked once, no advance, agreement survives reload"):
		return false
	if not _enter(REAL) or session.offer_custom("fenja", 10, 3) or session.deliver_custom("fenja", "p000002") or not _end():
		return false
	if not _check(session.state.data.worlds.fantasy.day == 3 and not session.state.data.last_summary.has("custom"),
			"Our world does not advance Fantasy deadlines"):
		return false
	if not _enter(FANTASY) or not session.craft(PADDED, ["pine", "real_iron_nails", "velvet"]):
		return false
	var low: String = session.state.data.inventory.prototype_ids.back()
	if not _check(session.exhibit(low, 0, 2000) and not session.deliver_custom("fenja", low) \
			and session.withdraw(0) and not session.deliver_custom("fenja", "p000002"),
			"Only unreserved pieces of the correct recipe"):
		return false
	var view := _view()
	var hint := view.find_child("CustomReaction_fenja", true, false) as Label
	var button := view.find_child("CustomDeliver_fenja", true, false) as Button
	var warning := hint != null and "enttäuscht" in hint.text and button != null and "50 S · 51 Pf" in button.text
	view.free()
	if not _check(warning and session.deliver_custom("fenja", low) and not session.deliver_custom("fenja", low) \
			and _end() and _reload(), "Low quality warning, explicit handover and single rounded half-price payment"):
		return false
	var report: Dictionary = session.state.data.last_summary
	if not _check(report.custom == {"fenja": "disappointed"} and report.transactions.size() == 1 \
			and report.transactions.front().amount == 5051 and report.income.fantasy_pfennig == 0 \
			and session.state.data.worlds.fantasy.reputation == 99 and SpiritGuests.bond(session.state, "fenja") == 0 \
			and not session.state.data.prototypes.has(low), "Disappointment affects friendship, reputation and commission revenue"):
		return false
	if not _enter(FANTASY) or not _end() or not _enter(FANTASY) or not session.answer_spirit("ask") \
			or not session.offer_custom("borin", 16000, 3) or not _end():
		return false
	if not _enter(FANTASY) or not session.craft(CHEST, ["beech", "real_iron_nails"]):
		return false
	var wrong: String = session.state.data.inventory.prototype_ids.back()
	if not _check(not session.deliver_custom("borin", wrong) and session.craft(CHEST, ["beech", "stainless_nails"]),
			"Right shape but wrong fittings cannot be handed over"):
		return false
	var exact: String = session.state.data.inventory.prototype_ids.back()
	if not _end() or not _enter(FANTASY, "weekly") or session.deliver_custom("borin", exact) or not _end() or not _reload():
		return false
	if not _enter(FANTASY) or CustomOrders.next_due(session.state) != 8:
		return false
	var full := session.state.copy()
	full.data.money.fantasy_pfennig = GameState.MAX_VALUE - 15999
	var detached := full.data.duplicate(true)
	if not _check(CustomOrders.deliver(full, "borin", exact).is_empty() and full.data == detached,
			"Full wallet refuses before consuming a piece or reputation"):
		return false
	if not _check(session.deliver_custom("borin", exact) and not session.deliver_custom("borin", wrong) \
			and CustomOrders.next_due(session.state) == 0 and session.state.data.money.fantasy_pfennig == 21051 \
			and SpiritGuests.bond(session.state, "borin") == 2 and session.state.data.worlds.fantasy.reputation == 100,
			"Quality exactly at the agreed standard, full price and recovery on due day"):
		return false
	if not _check(CustomOrders.risk(session.state, REAL) == 0 and CustomOrders.risk(session.state, FANTASY) == 1 \
			and ChaosRules.prepare_day(session.state, FANTASY).diagnostics.offered == 1,
			"Unusual handover contributes only to today's Fantasy event"):
		return false
	saves.reject = true
	if not _check(session.end_round() and not session.finish_event() and session.phase == GameSession.Phase.EVENT \
			and saves.load_game().state.data.money.fantasy_pfennig == 5051 and session.finish_event() \
			and session.next_round() and _reload(), "Write error retains old save and retry commits once"):
		return false
	var ledger := LedgerRules.summarize(session.state.data.ledger.entries)
	return _check(ledger.fantasy_pfennig.orders == 21051 and ledger.fantasy_pfennig.profit == 21051 \
		and session.state.data.money.fantasy_pfennig == 21051 and CustomOrders.risk(session.state, FANTASY) == 0 \
		and session.state.data.last_summary.custom == {"borin": "delivered"} \
		and not session.state.data.prototypes.has(exact) and wrong in session.state.data.inventory.prototype_ids,
		"Cash and ledger reconcile, next day has no leftover exposure")


func _corrupt() -> bool:
	var saved: Dictionary = session.state.data
	for key in ["excess", "term", "guest", "future", "material", "bond", "event", "duplicate", "price", "missing", "history"]:
		var data := saved.duplicate(true)
		var order: Dictionary = data.worlds.fantasy.custom.borin
		var report: Dictionary = data.last_summary
		match key:
			"excess": order.price = 16001
			"term": order.due += 1
			"guest": data.worlds.fantasy.custom.ghost = order
			"future": order.delivery.day = 9
			"material": order.delivery.variant = "wooden_chest:beech,steel_nails"
			"bond": data.spirits.borin.bond = 3
			"event": report.custom.borin = "expired"
			"duplicate": report.transactions.append(report.transactions.front().duplicate())
			"price": report.transactions.front().amount -= 1
			"missing": report.erase("custom")
			"history": data.worlds.fantasy.custom.fenja.delivery.day = 4
		if not _check(not GameState.validate(data).is_empty(), "Reject altered " + key):
			return false
	return true


func _expiry() -> bool:
	if not _setup("expired") or not session.answer_spirit("ask") or not session.offer_custom("fenja", 12000, 3) or not _end():
		return false
	for day in range(3, 6):
		if not _enter(FANTASY, "smith") or not _end():
			return false
	if not _check(_reload() and session.state.data.last_summary.custom == {"fenja": "expired"} \
			and CustomOrders.next_due(session.state) == 0 and session.state.data.worlds.fantasy.reputation == 98 \
			and SpiritGuests.bond(session.state, "fenja") == 0, "Missed deadline with no payout"):
		return false
	for day in range(6, 16):
		if not _enter(FANTASY) or not _end():
			return false
	return _enter(FANTASY) and session.answer_spirit("join") and not session.offer_custom("fenja", 100, 7) \
		and session.state.data.worlds.fantasy.reputation == 98 and session.state.data.money.fantasy_pfennig == 0 \
		and _end() and _reload()


func _limits() -> bool:
	var state := InheritanceRules.start("easy")
	state.data.inheritance.letter_read = true
	state.data.worlds.fantasy.day = 5
	if CustomOrders.propose(state, "borin", 100, 3):
		return false
	state.data.skills.communication = 1
	if not SpiritGuests.answer(state, FANTASY, "ask") or CustomOrders.propose(state, "borin", 100, 3):
		return false
	state.data.recipes.append(CHEST)
	state.data.worlds.fantasy.day = 355
	if not _check(CustomOrders.available_terms(state, "borin") == [3, 7], "Reject a deadline after the inheritance"):
		return false
	state.data.worlds.fantasy.day = 362
	state.data.recipes.append("side_table")
	if not _check(SpiritGuests.answer(state, FANTASY, "share") and CustomOrders.propose(state, "lumi", 1, 3) \
			and CustomOrders.next_due(state) == 365, "A final due day of 365 is legal"):
		return false
	var old := GameState.new().data
	old.format_version = 12
	old.erase("spirits")
	old.skills.erase("communication")
	old.worlds.fantasy.erase("custom")
	var migrated: GameState = GameState.decode(old).state
	if migrated == null or not migrated.data.worlds.fantasy.custom.is_empty():
		return false
	migrated.data.worlds.fantasy.day = 369
	migrated.data.skills.communication = 1
	migrated.data.recipes.append(CHEST)
	return SpiritGuests.answer(migrated, FANTASY, "ask") and CustomOrders.propose(migrated, "borin", 100, 14)
