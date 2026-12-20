extends SceneTree
## Godot --headless --path game --script <absolute>/tools/qa_regulars.gd -- <isolated output>
## Real campaigns exercise actions and saves. Boundary and malformed-save checks
## run only on detached state copies.

const REAL := "real"
const FANTASY := "fantasy"
var directory: String
var passed: Array[String] = []
var failed: Array[String] = []
var details := {}


class RejectOnce extends SaveService:
	var reject := false
	func save_game(state: GameState, preserve_backup: bool = false) -> String:
		if reject:
			reject = false
			return "Simulierter Speicherfehler"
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
	_check(_timing(), "Accepted requests survive a world switch through the inclusive deadline")
	_check(_decline_and_expiry(), "Declining and missing a request do not advance the story")
	_check(_stand(), "A reserved item cannot be handed over twice")
	_check(_stories(), "All 18 personal chapters paid once, then six reunions")
	_check(_retry(), "Retry after a failed save pays and advances the story once")
	_check(_limits(), "Boundaries and malformed saves")
	var output := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if output == null:
		quit(1)
		return
	output.store_string(JSON.stringify({"passed": passed, "failed": failed, "details": details}, "\t"))
	output.close()
	print("REGULARS QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _start(label: String) -> GameSession:
	var session := GameSession.new(SaveService.new(directory.path_join(label)))
	session.save_failed.connect(func(message: String): printerr(message))
	_check(session.new_game("normal") and session.read_letter(), "Campaign " + label)
	return session


func _enter(session: GameSession, world: String, place: String = "shop") -> bool:
	return session.choose_world(world) and session.visit(place)


func _next(session: GameSession) -> bool:
	return session.end_round() and session.finish_event() and session.next_round()


func _pass_days(session: GameSession, world: String, count: int) -> bool:
	for i in count:
		if not _enter(session, world, "library") or not _next(session):
			return false
	return true


func _guest(session: GameSession) -> Dictionary:
	return RegularCustomers.visit(session.state, session.world_id, session.location_id)


func _timing() -> bool:
	var s := _start("date")
	if not _pass_days(s, REAL, 2) or not _enter(s, REAL):
		return false
	var before := s.state.data.duplicate(true)
	var offer := _guest(s)
	if not _check(offer.get("id") == "oskar" and offer.status == "offer" and offer.due == 10 \
			and _guest(s) == offer and s.state.data == before, "Looking at an offer is read-only"):
		return false
	if not _check(s.answer_regular("personal") and not s.answer_regular("accept") \
			and not s.answer_regular("decline") and s.state.data.money == before.money, "No advance or repeated choices"):
		return false
	if not _check(RegularCustomers.candidates(s.state, REAL) == ["p000001"] and not s.deliver_regular("p000002"),
			"Specific wood is required even for the correct recipe"):
		return false
	if not _check(s.exhibit("p000001", 0, 2000) and not s.deliver_regular("p000001") \
			and s.withdraw(0), "Shop display excluded until withdrawal"):
		return false
	if not _next(s) or s.state.data.last_summary.regular.status != "accepted":
		return false
	var terms: Dictionary = s.state.data.worlds.real.regulars.order.duplicate()
	if not _pass_days(s, FANTASY, 3):
		return false
	s = GameSession.new(s.saves)
	if not _check(s.continue_game().is_empty() and s.state.data.worlds.real.day == 4 \
			and s.state.data.worlds.real.regulars.order == terms, "Other calendar and save preserve the order"):
		return false
	for field in ["amount", "material_id", "name", "due", "start", "id", "recipe_id"]:
		var corrupt := s.state.data.duplicate(true)
		corrupt.worlds.real.regulars.order[field] = 1000000
		_check(GameState.decode(corrupt).state == null, "Reject altered order field " + field)
	if not _pass_days(s, REAL, 6) or not _enter(s, REAL):
		return false
	if not _check(_guest(s).status == "active" and s.deliver_regular("p000001") and not s.deliver_regular("p000001") \
			and not s.answer_regular("accept") and _guest(s).status == "delivered", "One successful delivery on day 10"):
		return false
	if not _next(s):
		return false
	var local: Dictionary = s.state.data.worlds.real.regulars
	var summary: Dictionary = s.state.data.last_summary
	if not _check(local.order.is_empty() and local.trust == [2, 0, 0] and local.chapters == [1, 0, 0] \
		and summary.regular.status == "delivered" and summary.transactions.size() == 1 \
		and summary.transactions[0].kind == "regular_delivery" and s.state.data.money.eur_cent == offer.personal_amount \
		and s.state.data.money.fantasy_pfennig == 0, "One ledger payment and two trust steps for personal work"):
		return false
	if not _pass_days(s, REAL, 3) or not _enter(s, REAL):
		return false
	if not _check(_guest(s).id == "oskar" and _guest(s).chapter == 2 and _guest(s).recipe_id == "kitchen_chair" \
			and s.answer_regular("accept") and _next(s), "Unknown preferred recipe falls back to a known chair"):
		return false
	if not _enter(s, REAL, "library") or not s.buy_recipe("wooden_chest") or not _next(s):
		return false
	return _check(_enter(s, REAL) and _guest(s).recipe_id == "kitchen_chair" and s.deliver_regular("p000002") \
			and _next(s), "Learning the preferred recipe never changes existing terms")


func _decline_and_expiry() -> bool:
	var s := _start("expiry")
	if not _pass_days(s, FANTASY, 2) or not _enter(s, FANTASY):
		return false
	if not _check(s.answer_regular("decline") and _guest(s).mood == "worried" and not s.answer_regular("personal") \
			and _next(s) and s.state.data.last_summary.regular.status == "declined", "Individual decline response"):
		return false
	if not _pass_days(s, FANTASY, 3) or not _enter(s, FANTASY) or not s.answer_regular("accept"):
		return false
	if not _check(_guest(s).id == "kuno" and RegularCustomers.candidates(s.state, FANTASY).size() == 2, "Free choice of wood"):
		return false
	if not _next(s) or not _pass_days(s, FANTASY, 7):
		return false
	var data: Dictionary = s.state.data
	if not _check(data.last_summary.regular.status == "expired" and data.worlds.fantasy.regulars == RegularCustomers.initial() \
			and data.inventory.prototype_ids.size() == 2 and data.money.fantasy_pfennig == 0, "Expiry without payment or loss of stock"):
		return false
	return _pass_days(s, FANTASY, 2) and _enter(s, FANTASY) and _guest(s).id == "kuno" and _guest(s).chapter == 1


func _capital(s: GameSession, world: String, days: int) -> bool:
	var price := 2000 if world == REAL else 1500
	var wood := "pine" if world == REAL else "spruce"
	var nails := "real_iron_nails" if world == REAL else "fantasy_iron_nails"
	for day in range(1, days + 1):
		if not _enter(s, world):
			return false
		if day == 1 and not s.exhibit("p000001" if world == REAL else "p000002", 0, price):
			return false
		if day == 2 and not (s.craft("kitchen_chair", [wood, nails]) and s.exhibit(s.state.data.inventory.prototype_ids.back(), 0, price)):
			return false
		if not _next(s) or s.state.data.last_summary.has("regular"):
			return false
	return s.state.data.worlds[world].regulars == RegularCustomers.initial()


func _stand() -> bool:
	var s := _start("market")
	if not _capital(s, REAL, 5) or not _enter(s, REAL) or not s.withdraw(0) or not _next(s):
		return false
	var id: String = s.state.data.inventory.prototype_ids.back()
	if not _check(_enter(s, REAL, "weekly") and _guest(s).is_empty() and not s.answer_regular("accept") \
			and s.rent_stall() and _guest(s).id == "mina", "Visiting the market alone does not rent a stand"):
		return false
	if not _check(s.answer_order("accept") and s.answer_regular("accept") and s.stall_exhibit(id, 0, 1800) \
			and not s.deliver_regular(id) and s.stall_withdraw(0), "Market order, stand reservation and personal request coexist"):
		return false
	var start: int = s.state.data.money.eur_cent
	var price: int = _guest(s).amount
	if not _check(s.deliver_regular(id) and not s.stall_exhibit(id, 0, 1800) and not s.deliver_order(id) \
			and s.state.data.money.eur_cent == start + price and _next(s), "Free delivery price, consumed item no longer for sale"):
		return false
	var last: Dictionary = s.state.data.last_summary
	return _check(s.state.data.worlds.real.regulars.trust == [0, 1, 0] and last.regular.status == "delivered" \
			and last.weekly.choice == "accept" and not s.state.data.worlds.real.order.is_empty(), "Weekly commission still open")


func _supplies(s: GameSession, world: String) -> bool:
	if not _capital(s, world, 12) or not _enter(s, world, "sawmill"):
		return false
	for wood in GameCatalog.materials_for(world, "sawmill"):
		if not s.buy_material(wood, 5):
			return false
	if not _next(s) or not _enter(s, world, "smith") or not s.buy_material(GameCatalog.materials_for(world, "smith")[0], 9):
		return false
	if not _next(s) or not _enter(s, world, "tailor") or not s.buy_material(GameCatalog.materials_for(world, "tailor")[0], 2):
		return false
	if not _next(s) or not _enter(s, world, "library"):
		return false
	for recipe in GameCatalog.RECIPES:
		if not recipe in s.state.data.recipes and not s.buy_recipe(recipe):
			return false
	return _next(s)


func _stories() -> bool:
	var s := _start("stories")
	var stories := {}
	for world in GameState.WORLDS:
		if not _check(_supplies(s, world), "Earned materials and recipes, ignored guests " + world):
			return false
		var currency := GameCatalog.currency(world)
		var total := 0
		var reunions := []
		for day in range(17, 57):
			if not _enter(s, world):
				return false
			var guest := _guest(s)
			if not guest.is_empty() and guest.status == "offer":
				if not _check(not stories.has(guest.title) and s.answer_regular("personal"), "New chapter " + guest.title):
					return false
				stories[guest.title] = guest.id
				var ingredients := [guest.material_id, GameCatalog.materials_for(world, "smith")[0]]
				if guest.recipe_id == "padded_chair":
					ingredients.append(GameCatalog.materials_for(world, "tailor")[0])
				if not _check(s.craft(guest.recipe_id, ingredients), "Build " + guest.recipe_id + " for " + guest.name):
					return false
				var id: String = s.state.data.inventory.prototype_ids.back()
				var before: int = s.state.data.money[currency]
				if not _check(s.deliver_regular(id) and _guest(s).mood == "happy" and _guest(s).story != guest.story \
						and s.state.data.money[currency] == before + guest.personal_amount, "Pay once " + guest.title):
					return false
				total += guest.personal_amount
			elif not guest.is_empty():
				if not _check(guest.status == "reunion" and guest.amount == 0 and not s.answer_regular("accept") \
						and not s.answer_regular("personal"), "Completed story, no new reward for " + guest.name):
					return false
				if not guest.id in reunions:
					reunions.append(guest.id)
			if not _next(s):
				return false
		var book: Dictionary = s.state.data.worlds[world].regulars
		if not _check(book.trust == [6, 6, 6] and book.chapters == [3, 3, 3] and reunions.size() == 3 \
				and total == (61200 if world == REAL else 50400), "Finite payout and three reunions in " + world):
			return false
		details[world] = {"payout_minor": total, "reunions": reunions}
		s = GameSession.new(s.saves)
		if not _check(s.continue_game().is_empty() and s.state.data.worlds[world].regulars == book, "Persist completed stories " + world):
			return false
	return stories.size() == 18


func _retry() -> bool:
	var saves := RejectOnce.new(directory.path_join("retry"))
	var s := GameSession.new(saves)
	if not s.new_game("easy") or not s.read_letter() or not _pass_days(s, REAL, 2) or not _enter(s, REAL):
		return false
	var price: int = _guest(s).amount
	if not s.answer_regular("accept") or not s.deliver_regular("p000001") or not s.end_round():
		return false
	saves.reject = true
	if not _check(not s.finish_event() and s.phase == GameSession.Phase.EVENT, "Failed save allows retry"):
		return false
	var saved: GameState = saves.load_game().state
	if not _check(saved.data.money.eur_cent == 0 and saved.data.worlds.real.regulars == RegularCustomers.initial() \
			and saved.data.prototypes.has("p000001"), "Failed save retains stock and old balance on disk"):
		return false
	if not s.finish_event() or not s.next_round():
		return false
	saved = saves.load_game().state
	return saved.data.money.eur_cent == price and saved.data.worlds.real.regulars.chapters == [1, 0, 0] \
		and not saved.data.prototypes.has("p000001") and saved.data.last_summary.transactions.size() == 1


func _limits() -> bool:
	var state := InheritanceRules.start("easy")
	var local: Dictionary = state.data.worlds.real
	local.day = 357
	if not _check(RegularCustomers.visit(state, REAL, "shop").due == 364, "Last campaign offer"):
		return false
	local.day = 360
	if not _check(RegularCustomers.visit(state, REAL, "shop").is_empty(), "No deadline after settlement"):
		return false
	state.data.inheritance = {}
	if not _check(RegularCustomers.visit(state, REAL, "shop").due == 367, "Free game continues across day 366"):
		return false
	local.day = 3
	if not RegularCustomers.accept(state, REAL, "shop"):
		return false
	state.data.money.eur_cent = GameState.MAX_VALUE
	var before := state.data.duplicate(true)
	if not _check(RegularCustomers.deliver(state, REAL, "shop", "p000001") == 0 and state.data == before, "Overflow remains atomic"):
		return false
	local.day = 4
	for invalid in [null, {}, false, {"chapters": [1, 0, 0], "trust": [3, 0, 0], "order": {}, "last": {}},
			{"chapters": [0, 0, 4], "trust": [0, 0, 5], "order": {}, "last": {}}]:
		var broken := local.duplicate(true)
		broken.regulars = invalid
		if not _check(not RegularCustomers.validate(broken, REAL).is_empty(), "Reject invalid progress " + str(invalid)):
			return false
	return RegularCustomers.validate(local, REAL).is_empty()
