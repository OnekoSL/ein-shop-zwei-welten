extends SceneTree
## Godot --headless --path game --script <absolute>/tools/qa_journal.gd -- <isolated output>
## Story routes play Omas Erbe through the public session and real JSON saves.
## Only the malformed files and end cards use detached boundary fixtures.

var directory: String
var passed: Array[String] = []
var failed: Array[String] = []
var runs: Array[Dictionary] = []


class RetrySave extends SaveService:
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
		printerr("FAIL: ", label)
		failed.append(label)
	return ok


func _run() -> void:
	_check(_market_first(), "Market before construction or sales")
	_check(_guest_first(), "A regular customer's order can be the first sale")
	for choice in JournalRules.CHOICES:
		_check(_play(choice), "Both stories via " + choice)
	_check(runs.size() == 3, "Three complete routes")
	if failed.is_empty():
		_check(_web_reference(), "Native reference for the web market and both settlement orders")
	var output := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if output == null:
		quit(1)
		return
	output.store_string(JSON.stringify({"passed": passed, "failed": failed, "routes": runs}, "\t"))
	output.close()
	print("JOURNAL QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


# Keep the 27-visit source intact. qa_web.cjs replays these same actions
# on the exported game and compares every field of the resulting saves.
func _web_reference() -> bool:
	var original := SaveService.new(directory.path_join("show")).load_game()
	var market := GameSession.new(SaveService.new(directory.path_join("market")))
	if original.state == null or not market.saves.save_game(original.state).is_empty() \
			or not market.continue_game().is_empty() or not _enter(market, "fantasy", "weekly") or not _next(market):
		return false
	var due := InheritanceRules.start("normal")
	due.data.inheritance.letter_read = true
	for world in GameState.WORLDS:
		due.data.worlds[world].day = InheritanceRules.DUE_DAY
		due.data.money[GameCatalog.currency(world)] = due.data.inheritance.amounts[world] + 57
	if not SaveService.new(directory.path_join("due")).save_game(due).is_empty():
		return false
	for first in GameState.WORLDS:
		var s := GameSession.new(SaveService.new(directory.path_join("end-" + first)))
		if not s.saves.save_game(due).is_empty() or not s.continue_game().is_empty() \
				or not s.choose_world(first) or not s.resume_journey() or not s.choose_world(InheritanceRules.other(first)) \
				or s.state.ending() != "good":
			return false
	return true


func _enter(s: GameSession, world: String, place: String = "shop") -> bool:
	return s.choose_world(world) and s.visit(place)


func _next(s: GameSession) -> bool:
	return s.end_round() and s.finish_event() and s.next_round()


func _reload(s: GameSession) -> bool:
	var before := s.state.data.duplicate(true)
	var pages := JournalRules.pages(s.state)
	return s.state.data == before and s.continue_game().is_empty() and JournalRules.pages(s.state) == pages


func _market_first() -> bool:
	var s := GameSession.new(SaveService.new(directory.path_join("market-first")))
	if not s.new_game() or not s.read_letter():
		return false
	for day in 6:
		if not _enter(s, "real", "library") or not _next(s):
			return false
	if not _check(_enter(s, "real", "weekly") and not s.answer_story("show") and _next(s) and _reload(s) \
			and s.state.data.journal.pages == {"market": 6}, "No rental required. No visit charged for reading"):
		return false
	if not _check(_enter(s, "real") and s.craft("kitchen_chair", ["pine", "real_iron_nails"]) \
			and JournalRules.pages(s.state).size() == 1 and _next(s) and _reload(s) \
			and s.state.data.journal.pages == {"market": 6, "craft": 7, "local": 7}, "Craft before sale, domestic note, ordered pages"):
		return false
	if not _check(_enter(s, "real") and s.exhibit("p000001", 0, 100000) and _next(s) \
			and not s.state.data.journal.pages.has("sale"), "No sales note for an unsold item"):
		return false
	if not _check(_enter(s, "real") and s.set_price(0, 2000) and _next(s) and _reload(s) \
			and s.state.data.journal.pages.sale == 9, "Actual sale unlocks its own page"):
		return false
	var legacy := s.state.data.duplicate(true)
	legacy.format_version = 10
	legacy.erase("journal")
	var decoded := GameState.decode(legacy)
	return _check(decoded.state != null and JournalRules.pages(decoded.state).is_empty() \
		and decoded.state.data.ledger == legacy.ledger, "Version 10 never gains invented past visits or notes")


func _guest_first() -> bool:
	var s := GameSession.new(SaveService.new(directory.path_join("guest-first")))
	if not s.new_game() or not s.read_letter() or not _enter(s, "real", "sawmill") \
			or not s.sell_material("pine", 1) or not _next(s):
		return false
	if not _check(JournalRules.pages(s.state).is_empty(), "A raw material refund does not count as a furniture sale"):
		return false
	if not _enter(s, "real", "library") or not _next(s) or not _enter(s, "real") \
			or not s.answer_regular("personal") or not s.deliver_regular("p000001") or not _next(s) or not _reload(s):
		return false
	if not _check(s.state.data.journal.pages == {"sale": 2} and s.state.data.journal.stories.real.is_empty(), \
			"Regular delivery is independent from the magic nails episode"):
		return false
	var fixture := s.state.copy()
	fixture.data.inheritance.results.real = "lost"
	var final := JournalRules.epilogue(fixture)
	return _check(final.contains("Oskar") and final.contains("Lotta") and not final.contains("Yuna"), \
			"The epilogue remembers a delivered request without inventing another visitor")


func _earn(s: GameSession, world: String) -> bool:
	var real := world == "real"
	var price := 2000 if real else 1500
	var materials := ["pine", "real_iron_nails"] if real else ["spruce", "fantasy_iron_nails"]
	if not _enter(s, world) or not s.exhibit("p000001" if real else "p000002", 0, price) or not _next(s):
		return false
	if real and not _check(s.state.data.journal.pages == {"sale": 0}, "Inherited chairs are not the player's work"):
		return false
	if not _enter(s, world) or not s.craft("kitchen_chair", materials) \
			or not s.exhibit(s.state.data.inventory.prototype_ids.back(), 0, price) \
			or not JournalRules.encounter(s.state, world).is_empty() or not _next(s):
		return false
	for i in 2:
		if not s.choose_world(world, true) or not _next(s):
			return false
	if not _enter(s, world, "smith") or not s.buy_material("stainless_nails" if real else "magic_nails", 1) or not _next(s):
		return false
	if not _enter(s, world, "sawmill") or not s.buy_material(materials[0], 1) or not _next(s):
		return false
	return _enter(s, world, "weekly") and _next(s) and _reload(s)


func _build(s: GameSession, world: String) -> String:
	# Display each new piece in its nails' home world first. Only the foreign
	# shop should trigger the corresponding scene.
	var real := world == "real"
	if not _enter(s, world) or not s.craft("wooden_chest" if real else "kitchen_chair",
			["pine", "stainless_nails"] if real else ["spruce", "magic_nails"]):
		return ""
	var id: String = s.state.data.inventory.prototype_ids.back()
	if not _check(s.exhibit(id, 1, 100000) and JournalRules.encounter(s.state, world).is_empty() \
			and not s.answer_story("show") and s.withdraw(1) and _next(s), "No scene in the wrong shop " + world):
		return ""
	return id


func _answer(s: GameSession, world: String, id: String, choice: String) -> bool:
	var label := world + " " + choice
	if not _enter(s, world) or not s.exhibit(id, 2, 100000):
		return false
	var before := s.state.data.duplicate(true)
	var scene := JournalRules.encounter(s.state, world)
	if not _check(scene.get("status") == "question" and scene.slot == 2 and scene.id == JournalRules.PEOPLE[world] \
			and not s.answer_story("unknown") and s.state.data == before, "Read-only encounter " + label):
		return false
	if not _check(_next(s) and _reload(s) and s.state.data.journal.stories[world].is_empty() \
			and s.choose_world(world, true), "Optional encounter survives deferral " + label):
		return false
	before = s.state.data.duplicate(true)
	if not _check(s.answer_story(choice) and not s.answer_story(choice), "One answer per encounter " + label):
		return false
	var response := JournalRules.encounter(s.state, world)
	if not _check(response.get("status") == "answered" and response.trusted == (choice == "show") \
			and response.choice == choice and response.story != scene.story, "Personal reaction " + label):
		return false
	var data := s.state.data
	if not _check(data.money == before.money and data.worlds[world].regulars == before.worlds[world].regulars \
			and data.worlds[world].chaos == before.worlds[world].chaos \
			and (id in data.inventory.prototype_ids) == (choice == "withdraw") \
			and (data.worlds[world].display[2] == null) == (choice == "withdraw"), "Only withdrawal moves the item " + label):
		return false
	if not s.end_round():
		return false
	var service := s.saves as RetrySave
	service.reject = true
	if not _check(not s.finish_event() and service.load_game().state.data.journal == before.journal \
			and s.finish_event() and s.next_round() and _reload(s), "Failed save and retry " + label):
		return false
	return _check(s.state.data.journal.pages.has(scene.id) and not s.state.data.journal.pages.has(scene.id + "_return") \
			and s.state.data.last_summary.sales.size() == (1 if choice == "withdraw" else 2), "Answer archived after settlement " + label)


func _followup(s: GameSession, world: String, choice: String) -> bool:
	var label := world + " " + choice
	if not _check(_enter(s, world, "library") and not s.answer_story(choice) and _next(s) and _reload(s) \
			and s.state.data.journal.stories[world].followup == 0, "Other buildings do not consume the return " + label):
		return false
	if not _enter(s, world):
		return false
	var scene := JournalRules.encounter(s.state, world)
	if not _check(scene.get("status") == "followup" and scene.choice == choice and scene.trusted == (choice == "show") \
			and not s.answer_story(choice) and _next(s) and _reload(s), "Later dialogue " + label):
		return false
	var pages := JournalRules.pages(s.state)
	var match_found := false
	for page in pages:
		if page.id == scene.id + "_return":
			match_found = page.text == scene.story and page.person_id == scene.id
	return _check(match_found and _enter(s, world) and JournalRules.encounter(s.state, world).is_empty() \
			and _next(s) and _reload(s) and JournalRules.pages(s.state) == pages, "Return archived exactly once " + label)


func _play(choice: String) -> bool:
	var s := GameSession.new(RetrySave.new(directory.path_join(choice)))
	if not s.new_game("normal"):
		return false
	# Reproduce the same daily events in the browser's market fixture.
	s.state.data.event_seed = 906910805
	if not s.read_letter() or not _earn(s, "real") or not _earn(s, "fantasy"):
		return false
	if not _check(JournalRules.pages(s.state).size() == 4 and _enter(s, "real", "library") \
			and s.buy_recipe("wooden_chest") and _next(s), "Both market visits share a single page " + choice):
		return false
	var chest := _build(s, "real")
	var chair := _build(s, "fantasy")
	if chest.is_empty() or chair.is_empty():
		return false
	var worlds := ["fantasy", "real"] if choice == "evade" else ["real", "fantasy"]
	for world in worlds:
		if not _answer(s, world, chair if world == "real" else chest, choice):
			return false
	for world in worlds:
		if not _followup(s, world, choice):
			return false
	var pages := JournalRules.pages(s.state)
	if not _check(pages.size() == 9 and pages.back().id == "swallow" and s.state.data.ledger.entries.size() == 27 \
			and JournalRules.epilogue(s.state).is_empty(), "Both clues meet in 27 visits " + choice):
		return false
	runs.append({"choice": choice, "visits": s.state.data.ledger.entries.size(), "pages": pages.size(),
		"money": s.state.data.money, "stories": s.state.data.journal.stories})
	_endings(s.state, choice)
	_invalid(s.state)
	return _lamp(s, choice)


func _lamp(original: GameSession, choice: String) -> bool:
	# Continue a separate copy of the real route. The web fixture must stay at day 14.
	var s := GameSession.new(SaveService.new(directory.path_join("lantern-" + choice)))
	var old := original.state.data.duplicate(true)
	old.format_version = 11
	for local in old.worlds.values():
		local.erase("festival")
		local.erase("chance")
	var loaded := GameState.decode(JSON.parse_string(JSON.stringify(old)))
	if not _check(loaded.state != null and loaded.state.data.format_version == GameState.FORMAT_VERSION and loaded.state.data.journal == original.state.data.journal,
			"Continue 0.13 journal " + choice):
		return false
	if not s.saves.save_game(loaded.state).is_empty() or not s.continue_game().is_empty():
		return false
	var order := ["fantasy", "real"] if choice == "withdraw" else ["real", "fantasy"]
	for world in order:
		var step: String = JournalRules.PARTS[world]
		var rare: String = JournalRules.SUPPLIES[world][0]
		var normal: String = JournalRules.SUPPLIES[world][1]
		if not _enter(s, world):
			return false
		var stock: Dictionary = s.state.data.inventory.materials.duplicate()
		if not _check(not s.lantern_step(step) and not s.lantern_step("lantern") and s.state.data.inventory.materials == stock and _next(s),
				"Missing parts cost nothing " + step):
			return false
		if not _enter(s, world, GameCatalog.material(normal).merchant) or not s.buy_material(normal, 1) or not _next(s):
			return false
		while not s.state.data.inventory.materials.has(rare):
			if s.state.data.worlds[world].day >= 50:
				return false
			if WeeklyMarket.is_open(s.state.data.worlds[world].day):
				if not _enter(s, world, "weekly"):
					return false
				for offer in WeeklyMarket.offers(s.state, world):
					if offer.id == rare and not s.buy_weekly(rare, 1):
						return false
			elif not _enter(s, world, "library"):
				return false
			if not _next(s):
				return false
		if not _enter(s, world) or not s.lantern_step(step) or s.lantern_step(step) or s.lantern_step("lantern"):
			return false
		if not _check(not s.state.data.inventory.materials.has(rare) and not s.state.data.inventory.materials.has(normal) and _next(s) and _reload(s) \
				and s.state.data.journal.pages.has(step), "Just one part and both materials " + step):
			return false
	if not _enter(s, order.front()) or not s.lantern_step("lantern") or not _next(s) or not _reload(s):
		return false
	var bad := s.state.data.duplicate(true)
	bad.journal.pages.erase("clockwork")
	return _check(not JournalRules.validate(bad).is_empty() and JournalRules.pages(s.state).back().id == "lantern" \
			and _enter(s, order.back()) and not s.lantern_step("lantern"), "Restore once, prerequisites enforced " + choice)


func _endings(state: GameState, choice: String) -> void:
	for variant in [["paid", "paid", "good"], ["lost", "paid", "partial"], ["paid", "abandoned", "partial"],
			["lost", "lost", "debt"], ["open", "open", "chaos"], ["paid", "open", ""]]:
		var fixture := state.copy()
		fixture.data.inheritance.results = {"real": variant[0], "fantasy": variant[1]}
		if variant[2] == "chaos":
			fixture.data.worlds.real.chaos = ChaosRules.MAX_CHAOS
		var before := fixture.data.duplicate(true)
		var last := JournalRules.pages(fixture).back() as Dictionary
		_check(fixture.ending() == variant[2] and last.id == "epilogue" and last.text.contains("Oskar") \
			and last.text.contains("Yuna") and fixture.data == before, "Read-only final page %s %s" % [choice, str(variant)])


func _invalid(state: GameState) -> void:
	var data := state.data.duplicate(true)
	for item in [{"day": 0}, {"choice": "other"}, {"followup": 0}, {"day": "12"}, {"gift": 100}]:
		data.journal = state.data.journal.duplicate(true)
		data.journal.stories.real.merge(item, true)
		_check(not JournalRules.validate(data).is_empty(), "Invalid answer data " + str(item))
	for item in [{"oskar": -1}, {"market": 0.6}, {"craft": []}, {"extra": 0}, {"swallow": 10000}, {"yuna": 0}]:
		data.journal = state.data.journal.duplicate(true)
		data.journal.pages.merge(item, true)
		_check(not JournalRules.validate(data).is_empty(), "Invalid journal page " + str(item))
	data.journal = state.data.journal.duplicate(true)
	data.journal.pages.oskar_return = data.journal.pages.oskar_return + 1
	data.journal.stories.real.followup += 1
	_check(not JournalRules.validate(data).is_empty(), "The follow-up cannot skip a shop visit")
