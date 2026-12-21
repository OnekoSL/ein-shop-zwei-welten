extends SceneTree
## Play full campaigns from the inheritance through both payments.
## Use only public game actions, never seeded balances.
## Pass -- <output directory> [--sensitivity | --legacy | --legacy-sensitivity | --rivals | --stories | --impossible | --festivals | --custom | --repairs | --year | --enchant].
## Legacy varies the hard-mode strategy only, never the active game rules.

const REAL := "real"
const FANTASY := "fantasy"
const CHAIR := "kitchen_chair"
const TABLE := "side_table"
const CHEST := "wooden_chest"
const PADDED := "padded_chair"
const SHELF := "bookshelf"
const CURRENCIES := ["eur_cent", "fantasy_pfennig"]
const FIRST_MARKET := 35
const LAST_MARKET := 364
const SAMPLE_SEEDS := [101, 202, 303, 404, 505]
const RESTORATIONS := {
	"real": {"oskar": "beech", "tarek": "linen"},
	"fantasy": {"borin": "fantasy_iron_nails", "nela": "ironwood"}
}
# Independent expectations for all eight dates and local donations.
const HIGHLIGHTS := {
	"real": {43: ["hall", "pine"], 134: ["jubilee", "real_iron_nails"], 225: ["flood", "pine"], 330: ["home", "linen"]},
	"fantasy": {57: ["spirits", "spruce"], 148: ["royal", "fantasy_iron_nails"], 239: ["dragon", "spruce"], 344: ["stars", "wool"]}
}
const MAGIC_JOBS := {"real": ["lotta", "shelf"], "fantasy": ["watch", "chest"]}
const LESSON_DAY := {"easy": 25, "normal": 26, "hard": 31, "impossible": 9}
const MAGIC_DAYS := [35, 42]
const FERN_DAY := 337
const STORY_DAY := 22
const STORY_CHOICES := ["show", "evade", "withdraw"]

var directory: String
var session: GameSession
var run: Dictionary
var runs: Array[Dictionary] = []
var passed: Array[String] = []
var failed: Array[String] = []
var next_stall: Dictionary
var fittings: Dictionary
var returned: Array[String] = []
var legacy := false
var neighbors := ""
var deliveries := {}
var story_choices := {}
var story_controls := {}
var control := ""
var festivals := false
var exhibits := {}
var custom := false
var repairs := false
var flea_market := false
var contribution := ""
var enchant := false


class InMemorySave extends SaveService:
	var save_story := false
	var save_repairs := false
	var save_magic := false

	# Keep ordinary turns in memory. Use real files for sample markets, a
	# delivery, the last day and both settlements, including validation.
	func save_game(state: GameState, preserve_backup: bool = false) -> String:
		var last: Dictionary = state.data.last_summary
		var sample: bool = last.has("weekly") and last.day in [35, 36, 42, 364]
		if save_story and last.get("day") in [STORY_DAY, STORY_DAY + 1]:
			sample = true
		if save_repairs and last.get("day") in [28, 29, 35, 36, 42]:
			sample = true
		if save_magic and last.get("day") in [35, 36, 42, 43, FERN_DAY]:
			sample = true
		if sample or last.has("highlight") or last.has("custom") or (state.data.worlds.real.day == 366 and state.data.worlds.fantasy.day == 366):
			var error := super.save_game(state, preserve_backup)
			if not error.is_empty():
				printerr("JSON round trip: ", GameState.decode(JSON.parse_string(JSON.stringify(state.data))).error)
			return error
		return ""


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or args[0].is_empty() or args[0].begins_with("--") or args.size() > 2 \
			or (args.size() == 2 and not args[1] in ["--sensitivity", "--legacy", "--legacy-sensitivity", "--rivals", "--stories", "--impossible", "--festivals", "--custom", "--repairs", "--year", "--enchant"]):
		printerr("Usage: -- <isolated output directory> [--sensitivity | --legacy | --legacy-sensitivity | --rivals | --stories | --impossible | --festivals | --custom | --repairs | --year | --enchant]")
		quit(1)
		return
	directory = args[0].path_join("run-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		printerr("Cannot create " + directory)
		quit(1)
		return
	legacy = args.size() == 2 and args[1].begins_with("--legacy")
	_run.call_deferred(args.size() == 2 and args[1].ends_with("sensitivity"))


func _run(sensitivity: bool) -> void:
	var summaries: Array[Dictionary] = []
	var finds := {}
	var compare := "--rivals" in OS.get_cmdline_user_args()
	var stories := "--stories" in OS.get_cmdline_user_args()
	var extreme := "--impossible" in OS.get_cmdline_user_args()
	var version := "0.12.0"
	if legacy:
		version = "0.11.0"
	elif stories:
		version = "0.13.0"
	festivals = "--festivals" in OS.get_cmdline_user_args()
	custom = "--custom" in OS.get_cmdline_user_args()
	repairs = "--repairs" in OS.get_cmdline_user_args()
	enchant = "--enchant" in OS.get_cmdline_user_args()
	if enchant:
		version = "0.18.0"
		for help in ["", "work", "gift"]:
			contribution = help
			for level in ["easy", "normal", "hard", "impossible"]:
				_campaign(level, false)
		# An additional lesson costs a selling day, even with donated supplies.
		control = "extra-lesson"
		_campaign("impossible", false)
	elif "--year" in OS.get_cmdline_user_args():
		version = "0.17.0"
		for help in ["work", "gift"]:
			contribution = help
			for level in ["easy", "normal", "hard", "impossible"]:
				_campaign(level, false)
		# Same donations, but buy the stock on three separate days per world.
		contribution = "gift"
		control = "stock"
		_campaign("impossible", false)
	elif repairs:
		version = "0.16.0"
		run = {"strategy": "dealer-calendar"}
		for world in GameState.WORLDS:
			finds[world] = _find_distribution(world)
		for with_find in [false, true]:
			flea_market = with_find
			for level in ["easy", "normal", "hard", "impossible"]:
				_campaign(level, false)
	elif custom:
		version = "0.15.0"
		for level in ["easy", "normal", "hard", "impossible"]:
			_campaign(level, false)
	elif festivals:
		version = "0.14.0"
		for level in ["easy", "normal", "hard", "impossible"]:
			if level == "impossible":
				control = "fairs"
			_campaign(level, false)
	elif extreme:
		version = "0.14.0"
		for initial in [1010] + SAMPLE_SEEDS:
			_campaign("impossible", false, false, initial)
		for variant in ["break", "chests"]:
			control = variant
			_campaign("impossible", false)
	else:
		_reference(summaries, sensitivity, compare, stories)
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if file == null:
		printerr("Cannot write balance report")
		quit(1)
		return
	file.store_string(JSON.stringify({"passed": passed, "failed": failed, "campaigns": runs, "sensitivity": summaries,
		"finds": finds, "strategy_version": version}, "\t"))
	file.close()
	print("BALANCE QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _find_distribution(world: String) -> Dictionary:
	# Independent calendar samples only. No campaign or wallet is modified.
	var counts := {"offers": 0, "safe": 0, "worm": 0, "rare": 0, "variety": 0, "kinds": {}}
	for initial in range(1, 1001):
		seed(initial)
		var calendar := GameState.new()
		var seen := {}
		for day in range(7, 366, 7):
			calendar.data.worlds[world].day = day
			var item := RestorationRules.offer(calendar, world)
			if item.is_empty():
				continue
			counts.offers += 1
			counts.kinds[item.kind] = counts.kinds.get(item.kind, 0) + 1
			seen[item.kind] = true
			var condition := RestorationRules.condition(calendar, item)
			if day in [7, 35] and condition != "worm":
				counts.safe += 1
			if condition in ["worm", "rare"]:
				counts[condition] += 1
		if seen.size() == RestorationRules.GOODS.size():
			counts.variety += 1
	# Broad tolerances catch correlations between the dealer's appearance,
	# stock and defects. The two guaranteed offers have no risk of damage.
	_check(counts.safe == 2000 and counts.offers >= 20000 and counts.offers <= 24000, world + " dealer frequency and safe offers")
	_check(counts.variety >= 900 and counts.kinds.values().all(func(n): return n >= 3700 and n <= 5100), world + " dealer variety")
	_check(counts.worm >= 3400 and counts.worm <= 4600 and counts.rare >= 5900 and counts.rare <= 7300, world + " dealer defects and rare finds")
	print("DEALER ", world, " ", JSON.stringify(counts))
	return counts


func _reference(summaries: Array[Dictionary], sensitivity: bool, compare: bool, stories: bool) -> void:
	for level in ["easy", "normal", "hard"]:
		if stories:
			# Same materials and schedule as the answered runs, with no dialogue.
			story_choices = {REAL: "ignore", FANTASY: "ignore"}
			_campaign(level, false)
			for oskar in STORY_CHOICES:
				for yuna in STORY_CHOICES:
					story_choices = {REAL: oskar, FANTASY: yuna}
					_campaign(level, false)
		elif compare:
			for action in ["fair", "premium", "decline", "talk"]:
				neighbors = action
				_campaign(level, true, false, 1010, 0, true)
		elif sensitivity:
			for percent in [100, 110]:
				for guests in [false, true]:
					summaries.append(_sample(level, percent, guests))
		else:
			_campaign(level, false)
			_campaign(level, true)
			_campaign(level, true, false, 1010, 0, true)
	if not sensitivity and not compare and not stories:
		# Counterexample check, not the proof. Only local ingredients on hard.
		_campaign("hard", true, true)


func _sample(level: String, percent: int, guests: bool) -> Dictionary:
	var euro: Array[int] = []
	var fantasy: Array[int] = []
	var unsold: Array[int] = []
	var good := 0
	for initial in SAMPLE_SEEDS:
		_campaign(level, true, false, initial, percent, guests)
		if not run.has("ending"):
			continue # An incomplete test is a QA failure, never a successful campaign.
		if run.ending == "good":
			good += 1
		euro.append(run.before_payment.eur_cent)
		fantasy.append(run.before_payment.fantasy_pfennig)
		unsold.append(run.unsold)
	_check(euro.size() == SAMPLE_SEEDS.size(), "All sensitivity campaigns reached settlement")
	var summary := {"level": level, "price_percent": percent, "guests": guests, "attempts": SAMPLE_SEEDS.size(),
		"completed": euro.size(), "good": good, "eur_cent": [euro.min(), euro.max()],
		"fantasy_pfennig": [fantasy.min(), fantasy.max()], "unsold": [unsold.min(), unsold.max()]}
	print("SENSITIVITY ", JSON.stringify(summary))
	return summary


func _check(ok: bool, label: String) -> bool:
	var line: String = run.strategy + " / " + label
	if ok:
		passed.append(line)
	else:
		failed.append(line)
		printerr("FAIL: " + line)
	return ok


func _campaign(level: String, market: bool, domestic_control: bool = false, initial: int = 1010, percent: int = 0, guests: bool = false) -> void:
	seed(initial) # Same initial RNG state for each pair, no edits to the game state.
	var strategy := level + ("-weekly" if market else "-shops") + ("-local" if domestic_control else "")
	if level == "impossible":
		strategy += "-%s-%d" % ["shelves" if control.is_empty() else control, initial]
	var historical := legacy and level == "hard" and not domestic_control
	if historical:
		strategy += "-legacy"
	if guests:
		strategy += "-regulars"
	if not neighbors.is_empty():
		strategy += "-" + neighbors
	if not story_choices.is_empty():
		strategy += "-stories-%s-%s" % [story_choices[REAL], story_choices[FANTASY]]
	if festivals:
		exhibits.clear()
		strategy += "-festivals"
	if custom:
		strategy += "-custom"
	if repairs:
		strategy += "-repairs-flea" if flea_market else "-repairs"
	if not contribution.is_empty():
		strategy += "-year-" + contribution
	if enchant:
		strategy += "-enchant"
	if percent > 0:
		strategy += "-%d-%d" % [percent, initial]
	next_stall = {}
	deliveries = {REAL: 0, FANTASY: 0}
	fittings = {}
	returned.clear()
	run = {"level": level, "turns": 0, "shop_days": {"real": 0, "fantasy": 0}, "first_funded_day": 0,
		"seed": initial, "price_percent": percent, "unsold": 0,
		"guests": guests, "personal": 0, "news": 0, "extra_buyers": 0, "fewer_buyers": 0,
		"strategy": strategy, "market_days": 0, "stall_sales": 0, "orders": 0, "delivered": 0,
		"order_recipes": {}, "talks": 0, "requests_answered": 0, "promotions": 0,
		"stall_slots": 3 if domestic_control else int(market or flea_market),
		"exotic_purchases": 0, "rents": 0,
		"import_days": 0, "imports_allowed": (level in ["hard", "impossible"] and not domestic_control) or not story_choices.is_empty(),
		"opening_days_per_week": 7 if level == "impossible" else (6 if level == "hard" else 5)}
	if not story_choices.is_empty():
		run.stories = {}
	if festivals:
		run.prizes = 0
		run.choices = {}
	if custom:
		run.custom_count = 0
		run.custom_revenue = 0
	if not contribution.is_empty():
		run.highlights = 0
		run.donations = 0
		run.donation_cost = {"eur_cent": 0, "fantasy_pfennig": 0}
		run.lots = 0
	if enchant:
		run.lesson_day = 25 if control == "extra-lesson" else LESSON_DAY[level]
		run.fern = "" if contribution.is_empty() else ("guest" if contribution == "gift" else "grandma")
	runs.append(run)
	var saves := InMemorySave.new(directory.path_join(strategy))
	saves.save_story = not story_choices.is_empty()
	saves.save_repairs = repairs
	saves.save_magic = enchant
	session = GameSession.new(saves)
	session.save_failed.connect(func(message: String): printerr(message))
	session.action_failed.connect(func(message: String): printerr(message))
	if not _check(not saves.has_files() and session.new_game(level) and session.read_letter(), "New game and letter"):
		return
	var inheritance: Dictionary = session.state.data.inheritance
	run.amounts = inheritance.amounts.duplicate()
	if not _check(inheritance.difficulty == level and session.state.data.money == {"eur_cent": 0, "fantasy_pfennig": 0}, "Selected difficulty and empty wallets"):
		return
	if not _check(_start_trading(), "Inherited chairs, replacement stock and first five days"):
		return
	if (level == "normal" or domestic_control) and not _check(_local_furniture(domestic_control), "Three local products"):
		return
	if (level == "hard" or control == "chests") and run.imports_allowed and not _check(_imports(historical), "Three offers per shop using cross-world trade"):
		return
	if level == "impossible" and control != "chests" and not _check(_shelves(), "Two bookshelves built on skill seven"):
		return
	var first: int = session.state.data.worlds.real.day
	if not _check(first == session.state.data.worlds.fantasy.day, "Both shops set up by day %d" % (first - 1)):
		return
	for day in range(first, 366):
		for world in GameState.WORLDS:
			if not _play_day(world, day, first, market):
				_check(false, "%s day %d at %s" % [world, day, session.location_id])
				return
		var money: Dictionary = session.state.data.money
		if run.first_funded_day == 0 and money.eur_cent >= run.amounts.real and money.fantasy_pfennig >= run.amounts.fantasy:
			run.first_funded_day = day
	if not _check(run.turns == 730 and session.state.data.worlds.real.day == 366 and session.state.data.worlds.fantasy.day == 366, "365 ordinary days in each world"):
		return
	if not _check(run.news == 52 and run.personal == (18 if guests else 0), "All event days and intended guest deliveries recorded"):
		return
	if not neighbors.is_empty():
		var count_ok: bool = run.requests_answered == 4 if neighbors in ["fair", "premium"] else (run.talks == 192 if neighbors == "talk" else run.requests_answered > 4)
		if not _check(count_ok and run.promotions > 0, "Played through " + neighbors + " and encountered discounts"):
			return
	if not story_choices.is_empty() and not _check(_story_results(), "Both stories completed with matching demand, wallets and journal"):
		return
	var imports_expected: bool = run.imports_allowed and (level == "hard" or story_choices.values().count("withdraw") < 2)
	if not _check((run.import_days > 0) == imports_expected, "Foreign production costs only when trading across worlds"):
		return
	if festivals and not _check(run.prizes == 8 and run.choices.size() == ChanceRules.CHOICES.size() \
			and exhibits.is_empty(), "Eight local winners and all five encounter types"):
		return
	if custom and not _check(run.custom_count == 4 and run.custom_revenue == 45000 \
			and session.state.data.worlds.fantasy.custom.size() == 4 and CustomOrders.next_due(session.state) == 0,
			"Four separate private commissions paid exactly once"):
		return
	if repairs:
		run.repairs = session.state.data.restoration.jobs.size()
		if not _check(run.repairs == 4 and session.state.data.skills.repair == 1 \
				and RestorationRules.completed(session.state) == 4 + int(flea_market), "Four personal restorations at the workbench"):
			return
	if not contribution.is_empty():
		if not _check(run.highlights == 8 and run.donations == (8 if contribution == "gift" else 0) \
				and run.lots == (2 if _combine_gifts() else 0) \
				and GameState.WORLDS.all(func(world): return session.state.data.year[world].size() == 4 \
				and session.state.data.worlds[world].rivals.relations == [2, 2]), "Eight completed projects with both local partners"):
			return
	if enchant and not _check(_magic_results(), "Four enchanted pieces, four reunions and the intended journal entries"):
		return
	var visits := 96 if market else (8 if festivals else 2 * int(flea_market))
	var rents := 96 if market else int(flea_market)
	var commissions := 94 if market else 0
	run.unsold = returned.size()
	if not _check(run.market_days == visits and run.rents == rents and run.orders == commissions \
			and run.delivered == commissions and run.stall_sales + run.unsold == commissions * run.stall_slots + int(flea_market) \
			and (run.unsold > 0) == (percent == 110) \
			and run.exotic_purchases == (140 if market else 0) and next_stall.is_empty() and fittings.is_empty(),
			"Market visits, rents, exotic supplies, stall sales and completed orders"):
		return
	run.before_payment = session.state.data.money.duplicate()
	var ledger := LedgerRules.summarize(session.state.data.ledger.entries)
	if not _check(ledger.entries.size() == run.turns and ledger.eur_cent.profit == run.before_payment.eur_cent \
			and ledger.fantasy_pfennig.profit == run.before_payment.fantasy_pfennig, "Ledger reconciles with both wallets"):
		return
	if domestic_control or control == "extra-lesson":
		if not _check(run.first_funded_day == 0 and run.before_payment.eur_cent >= run.amounts.real \
				and run.before_payment.fantasy_pfennig < run.amounts.fantasy, "Only euro debt funded in this control"):
			return
		_settle(true)
		return
	if not control.is_empty():
		if not _check(run.first_funded_day == 0 and run.before_payment.eur_cent < run.amounts.real \
				and run.before_payment.fantasy_pfennig < run.amounts.fantasy, "Both claims missed in the impossible control"):
			return
		_settle(true)
		return
	# Only the comparison runs may lose. The new reference plan must pay both.
	var funded: bool = run.first_funded_day > 0 and run.before_payment.eur_cent >= run.amounts.real \
			and run.before_payment.fantasy_pfennig >= run.amounts.fantasy
	if not _check((historical or funded) and session.state.data.inheritance.results == {"real": "open", "fantasy": "open"}, "Debts open and reference funding verified"):
		return
	_settle(level != "easy")


func _festival_day(world: String, day: int) -> bool:
	# Make a different exhibit for every season. Buy all the wood and nails
	# locally before spring, then use the plans won in the two towns.
	var nails := "stainless_nails" if world == REAL else "rune_nails"
	var wood := "beech" if world == REAL else "moonwood"
	var timber := "oak" if world == REAL else "ironwood"
	var cloth := "velvet" if world == REAL else "fairy_silk"
	if day == 25:
		return _buy(world, "sawmill", {wood: 4, timber: 1})
	if day == 26:
		return _buy(world, "smith", {nails: 4})
	if day == 299:
		return _buy(world, "tailor", {cloth: 2})
	if day in FestivalRules.DAYS:
		if not _enter(world, "weekly") or not session.festival_entry(exhibits[world]):
			return false
		var record: Dictionary = session.state.data.worlds[world].festival.entries[str(day)]
		if record.rank == 1 and exhibits[world] in session.state.data.inventory.prototype_ids:
			run.prizes += 1
		exhibits.erase(world)
		return _finish()
	var index := FestivalRules.DAYS.find(day + 1)
	var recipe: String = [CHAIR, "desk", SHELF, "canopy_bed"][index]
	var materials := [timber if index == 1 else wood, nails]
	if index == 3:
		materials.append(cloth)
	if not _enter(world, "shop") or not _craft(recipe, materials):
		return false
	exhibits[world] = session.state.data.inventory.prototype_ids.back()
	return _finish()


func _custom_day(day: int) -> bool:
	# All four visitors agree to different delivery windows. Hand over the
	# individual items on the last day promised to Lumi, then reload.
	if not _enter(FANTASY, "shop"):
		return false
	var plan := {30: ["fenja", 9600, 14], 33: ["borin", 12800, 14], 37: ["aelira", 12600, 7], 40: ["lumi", 10000, 3]}
	if plan.has(day):
		var offer: Array = plan[day]
		if not session.answer_spirit("share") or not session.offer_custom(offer[0], offer[1], offer[2]):
			return false
	else:
		var commissions := {
			"fenja": [PADDED, ["beech", "stainless_nails", "velvet"]],
			"borin": [CHEST, ["beech", "stainless_nails"]],
			"aelira": [SHELF, ["oak", "stainless_nails"]],
			"lumi": [TABLE, ["beech", "rune_nails"]]
		}
		if CustomOrders.next_due(session.state) != day:
			return false
		for id in commissions:
			var item: Array = commissions[id]
			if not session.craft(item[0], item[1]) or not session.deliver_custom(id, session.state.data.inventory.prototype_ids.back()):
				return false
			if SpiritGuests.bond(session.state, id) != 2:
				return false
		if CustomOrders.risk(session.state, FANTASY) != 3:
			return false
	return _finish() and _reload(GameSession.Phase.WORLD_SELECTION)


func _restore_day(world: String, day: int) -> bool:
	var id: String = RESTORATIONS[world].keys()[day - 28]
	var material: String = RESTORATIONS[world][id]
	if not _enter(world, "shop") or GameCatalog.material(material).world != world:
		return false
	var before: int = session.state.data.inventory.materials.get(material, 0)
	var money: Dictionary = session.state.data.money.duplicate()
	if before < 1 or not session.inspect_piece(id) or not session.restore_piece(id, 0):
		return false
	if money != session.state.data.money or session.state.data.inventory.materials.get(material, 0) != before - 1:
		return false
	if not _finish() or not _reload(GameSession.Phase.WORLD_SELECTION):
		return false
	var job: Dictionary = session.state.data.restoration.jobs.get(id, {})
	return job.get("day") == day and job.get("route") == 0


func _find_day(day: int) -> bool:
	if not _enter(REAL, "shop" if day == 36 else "weekly"):
		return false
	var wallet: int = session.state.data.money.eur_cent
	if day == 35:
		var offer := RestorationRules.offer(session.state, REAL)
		if offer.is_empty() or offer.price <= 0 or not session.buy_find(offer.id):
			return false
		run.find_id = offer.id
		run.find_kind = offer.kind
		run.find_price = offer.price
		if session.state.data.money.eur_cent != wallet - offer.price:
			return false
	elif day == 36:
		var stock: int = session.state.data.inventory.materials.get("pine", 0)
		if stock < 1 or not session.inspect_piece(run.find_id) or not session.restore_piece(run.find_id, 0):
			return false
		if session.state.data.money.eur_cent != wallet or session.state.data.inventory.materials.get("pine", 0) != stock - 1:
			return false
	else:
		if not session.rent_stall() or not session.answer_order("decline"):
			return false
		run.find_rent = WeeklyMarket.REAL_RENT
		run.find_revenue = WeeklyMarket.limit(session.state, REAL, run.find_id)
		if run.find_revenue <= 0 or run.find_revenue > WeeklyMarket.REAL_LIMIT or not session.stall_exhibit(run.find_id, 0, run.find_revenue):
			return false
	if not _finish() or not _reload(GameSession.Phase.WORLD_SELECTION):
		return false
	if day == 42:
		var expected: int = wallet + run.find_revenue - run.find_rent
		var sale: Dictionary = session.state.data.restoration.finds[run.find_id]
		return session.state.data.money.eur_cent == expected and sale.sold == REAL and sale.sale_day == day \
			and run.find_id not in RestorationRules.for_sale(session.state)
	return true


func _magic_visit(world: String, day: int) -> bool:
	if not _enter(world, "shop") or session.state.data.skills.enchant != 1:
		return false
	var index := MAGIC_DAYS.find(day)
	var money: Dictionary = session.state.data.money.duplicate()
	var inventory: Dictionary = session.state.data.inventory.duplicate(true)
	var demand := MarketRules.demand(session.state, world)
	var prototypes: Dictionary = session.state.data.prototypes.duplicate(true)
	if day == FERN_DAY:
		if not session.fern_step(-1 if world == REAL else int(run.fern == "guest")):
			return false
	elif index >= 0:
		var choice := (index + int(world == FANTASY) + int(contribution == "gift")) % 2
		if not session.enchant_piece(MAGIC_JOBS[world][index], choice):
			return false
	# All materials are provided by the patrons. Enchantments never alter
	# the economic characteristics of items in the permanent display.
	if session.state.data.money != money or session.state.data.inventory != inventory \
			or session.state.data.prototypes != prototypes or MarketRules.demand(session.state, world) != demand:
		return false
	if not _finish() or not _reload(GameSession.Phase.WORLD_SELECTION):
		return false
	var pages: Dictionary = session.state.data.journal.pages
	if day == FERN_DAY:
		return pages.has("fern_touch") and pages.has("fern_answer") == (world == FANTASY)
	if index < 0:
		index = MAGIC_DAYS.find(day - 1)
	var id: String = MAGIC_JOBS[world][index]
	var job: Dictionary = session.state.data.magic.jobs.get(id, {})
	return job.get("day") == MAGIC_DAYS[index] and job.get("followup") == (day if day > MAGIC_DAYS[index] else 0)


func _magic_results() -> bool:
	var jobs: Dictionary = session.state.data.magic.jobs
	var pages: Dictionary = session.state.data.journal.pages
	var fern: Dictionary = session.state.data.magic.fern
	run.enchanted = jobs.size()
	run.reunions = 0
	for world in GameState.WORLDS:
		for i in MAGIC_DAYS.size():
			var id: String = MAGIC_JOBS[world][i]
			var job: Dictionary = jobs.get(id, {})
			var choice := (i + int(world == FANTASY) + int(contribution == "gift")) % 2
			if job.get("day") != MAGIC_DAYS[i] or job.get("choice") != choice \
					or job.get("followup") != MAGIC_DAYS[i] + 1 or not pages.has("enchanted_" + id):
				return false
			run.reunions += 1
	if session.state.data.skills.enchant != 1 or run.enchanted != 4 or pages.has("fern_door"):
		return false
	if run.fern.is_empty():
		return fern.is_empty() and not pages.has("fern_touch") and not pages.has("fern_answer")
	return fern.get("choice") == int(run.fern == "guest") and pages.has("fern_touch") \
		and pages.get("fern_answer") == pages.fern_touch + 1


func _combine_gifts() -> bool:
	return contribution == "gift" and run.level == "impossible" and control != "stock"


func _play_day(world: String, day: int, first: int, market: bool) -> bool:
	if enchant and world == FANTASY and day == run.lesson_day:
		return _library(FANTASY, [], "enchant")
	if contribution == "gift" and day in [22, 23, 24]:
		if not _combine_gifts():
			return _buy(world, ["sawmill", "smith", "tailor"][day - 22], {}, true)
		if day == 22 and world == FANTASY:
			return _buy(FANTASY, "tailor", {}, true)
	if repairs:
		# Keep all four keepsakes local, even on hard and impossible.
		if day == 22:
			if world == FANTASY:
				return _buy(FANTASY, "sawmill", {"ironwood": 1})
			if run.level != "impossible":
				return _buy(REAL, "sawmill", {"beech": 1, "pine": 1} if flea_market else {"beech": 1})
		if run.level != "impossible":
			if day == 23:
				if world == REAL:
					return _buy(REAL, "tailor", {"linen": 1})
				return _buy(FANTASY, "smith", {"fantasy_iron_nails": 1})
			if day == 24 and world == FANTASY:
				return _library(FANTASY, [], "repair")
		if day in [28, 29]:
			return _restore_day(world, day)
		if flea_market and world == REAL and day in [35, 36, 42]:
			return _find_day(day)
	if custom:
		if run.level != "impossible":
			if world == REAL:
				if day == 22:
					return _buy(REAL, "sawmill", {"beech": 3, "oak": 2})
				if day == 23:
					return _buy(REAL, "smith", {"stainless_nails": 3})
				if day == 24:
					return _buy(REAL, "tailor", {"velvet": 1})
			elif day in [22, 23] and run.level == "easy":
				return _library(FANTASY)
			elif day == 24:
				var books := [PADDED, CHEST, SHELF, TABLE].filter(func(recipe): return not recipe in session.state.data.recipes)
				return _library(FANTASY, books, "communication")
			elif day == 25:
				return _buy(FANTASY, "smith", {"rune_nails": 1})
		if world == FANTASY and day in [30, 33, 37, 40, 43]:
			return _custom_day(day)
	if festivals:
		if run.level == "easy" and day >= 21 and day < 25:
			return _library(world)
		if day in [25, 26, 299] or day in FestivalRules.DAYS or (day + 1) in FestivalRules.DAYS:
			return _festival_day(world, day)
	if control == "break" and day in [360, 361, 362]:
		return _library(world, [], "")
	if not story_choices.is_empty():
		if day == STORY_DAY - 3:
			if world == REAL:
				return _buy(REAL, "sawmill", {"pine": 1, "beech": 1})
			return _buy(FANTASY, "smith", {"magic_nails": 1})
		if day == STORY_DAY - 2 and world == REAL:
			return _buy(REAL, "smith", {"stainless_nails": 1})
		if day == STORY_DAY - 1 and world == REAL and not CHEST in session.state.data.recipes:
			return _library(REAL, [CHEST], "")
		if day in [STORY_DAY, STORY_DAY + 1]:
			return _story_visit(world, day)
	if market:
		# 47 chairs for the stall and 47 orders, 24 of them using ordinary wood.
		# The local control adds two padded chairs to each of the 47 sales days.
		var extra: int = 47 * (run.stall_slots - 1)
		var padding := 1 if run.guests and PADDED in session.state.data.recipes else 0
		if extra + padding > 0 and day == FIRST_MARKET - 3:
			var fabric := "linen" if world == REAL else "wool"
			return _buy(world, "tailor", {fabric: extra + padding})
		if run.guests:
			extra += 9
		if day == FIRST_MARKET - 2:
			var wood := {"pine": 47 + extra, "oak": 24} if world == REAL else {"spruce": 71 + extra}
			if neighbors in ["fair", "premium"]:
				var id: String = RivalRules.MATERIAL[world]
				wood[id] = wood.get(id, 0) + RivalRules.QUANTITY * 2
			return _buy(world, "sawmill", wood)
		if day == FIRST_MARKET - 1:
			return _buy(world, "smith", {_materials(world)[1]: 47 + extra})
		if day >= FIRST_MARKET:
			if WeeklyMarket.is_open(day):
				return _market(world, day) and _finish()
			first = FIRST_MARKET + 1
	var place := "shop" if (day - first) % 7 < run.opening_days_per_week else "library"
	if enchant and (day in MAGIC_DAYS or (day - 1) in MAGIC_DAYS or (day == FERN_DAY and not run.fern.is_empty())):
		return place == "shop" and _magic_visit(world, day)
	if not _enter(world, place):
		return false
	if run.price_percent > 0 and place == "library" and world == FANTASY and session.state.data.skills.analysis == 0:
		if not session.learn("analysis"):
			return false
	if fittings.has(world) and not _fill_order(world):
		return false
	if run.guests and day > FIRST_MARKET and place == "shop":
		var guest := RegularCustomers.visit(session.state, world, place)
		if guest.get("status") == "offer":
			var materials := _materials(world)
			if guest.recipe_id == PADDED:
				materials.append("linen" if world == REAL else "wool")
			if not session.answer_regular("accept") or not _craft(guest.recipe_id, materials) \
					or not session.deliver_regular(session.state.data.inventory.prototype_ids.back()):
				return false
	return _finish()


func _story_visit(world: String, day: int) -> bool:
	if not _enter(world, "shop"):
		return false
	var display: Array = session.state.data.worlds[world].display
	var choice: String = story_choices[world]
	if day == STORY_DAY:
		# Replace the corresponding product for one day. Easy has just one chair.
		var slot := 2 if (run.level == "hard" and world == REAL) or (run.level == "normal" and world == FANTASY) else 0
		var previous: Dictionary = display[slot]
		if not session.withdraw(slot):
			return false
		# The two story items are the only imports on easy and normal.
		var materials := ["pine", "magic_nails"] if world == REAL else ["beech", "stainless_nails"]
		if not session.craft(CHAIR if world == REAL else CHEST, materials):
			return false
		var id: String = session.state.data.inventory.prototype_ids.back()
		# Fixed prices are also available without the analysis skill.
		var price := 4000 if run.level == "easy" else 8000
		if world == FANTASY:
			price = 10500 if run.level == "easy" else 15000
		if not session.exhibit(id, slot, price):
			return false
		var question := JournalRules.encounter(session.state, world)
		if question.get("status") != "question" or question.slot != slot or question.id != ("oskar" if world == REAL else "yuna"):
			return false
		var money: Dictionary = session.state.data.money.duplicate()
		var demand := MarketRules.demand(session.state, world)
		var inventory: Dictionary = session.state.data.inventory.duplicate(true)
		var before := display.duplicate(true)
		if choice != "ignore" and not session.answer_story(choice):
			return false
		if choice == "withdraw":
			before[slot] = null
			inventory.prototype_ids.append(id)
		elif MarketRules.demand(session.state, world) != demand:
			return false
		if display != before or session.state.data.inventory != inventory or session.state.data.money != money:
			return false
		run.stories[world] = {"choice": choice, "slot": slot, "previous": previous, "id": id, "price": price, "sold": 0}
	else:
		var visit := JournalRules.encounter(session.state, world)
		if choice != "ignore" and (visit.get("status") != "followup" or visit.choice != choice or visit.trusted != (choice == "show")):
			return false
		var record: Dictionary = run.stories[world]
		record.trusted = visit.get("trusted", false)
		if choice != "withdraw" and not session.withdraw(record.slot):
			return false
		if session.state.data.inventory.prototype_ids.count(record.id) != 1:
			return false
		if not session.exhibit(record.previous.prototype_id, record.slot, record.previous.price_minor):
			return false
	if not _finish() or not _reload(GameSession.Phase.WORLD_SELECTION):
		return false
	var saved: Dictionary = session.state.data.journal.stories[world]
	if choice == "ignore":
		if not saved.is_empty():
			return false
	elif saved.get("choice") != choice or saved.day != STORY_DAY or saved.followup != (0 if day == STORY_DAY else day):
		return false
	var piece: Dictionary = run.stories[world]
	if day == STORY_DAY:
		for row in session.state.data.last_summary.sales:
			if row.prototype_id == piece.id:
				if choice == "withdraw" or row.prototype_sold or row.sold <= 0 or row.revenue != piece.price * row.sold:
					return false
				piece.sold = row.sold
		if (piece.sold == 0) != (choice == "withdraw"):
			return false
	return session.state.data.inventory.prototype_ids.count(piece.id) == int(day > STORY_DAY or choice == "withdraw")


func _story_results() -> bool:
	# All outcomes with the same withdrawn pieces must have identical sales
	# and balances. With both items kept, the control is the unanswered visit.
	var key: String = run.level
	var result := {"money": session.state.data.money.duplicate(), "funded": run.first_funded_day}
	for world in GameState.WORLDS:
		var record: Dictionary = run.stories[world]
		var saved: Dictionary = session.state.data.journal.stories[world]
		if record.choice == "ignore":
			if not saved.is_empty():
				return false
		elif saved.get("choice") != record.choice or saved.day != STORY_DAY or saved.followup != STORY_DAY + 1:
			return false
		record.followup = saved.get("followup", 0)
		if session.state.data.inventory.prototype_ids.count(record.id) != 1:
			return false
		if record.choice == "withdraw":
			key += "-" + world
		result[world] = record.sold
	if run.level != "hard" and run.import_days != 2 - story_choices.values().count("withdraw"):
		return false
	if not story_controls.has(key):
		story_controls[key] = result
	return result == story_controls[key]


func _market(world: String, day: int) -> bool:
	if not _enter(world, "weekly") or not session.rent_stall():
		return false
	if next_stall.has(world):
		for slot in run.stall_slots:
			var id: String = next_stall[world][slot]
			var price: int
			if run.price_percent > 0:
				var item: Dictionary = session.state.data.prototypes[id]
				if not item.analyzed:
					return false
				price = roundi(TradeRules.value(item, world) * run.price_percent / 100.0)
			else:
				price = WeeklyMarket.limit(session.state, world, id)
			if not session.stall_exhibit(id, slot, price):
				return false
		next_stall.erase(world)
	var offer := WeeklyMarket.offer(session.state, world, true)
	if day == LAST_MARKET:
		return offer.is_empty()
	if offer.is_empty() or not session.answer_order("negotiate"):
		return false
	if GameCatalog.is_exotic(offer.material_id) and not session.buy_weekly(offer.material_id, 1):
		return false
	for row in WeeklyMarket.offers(session.state, world):
		if GameCatalog.material(row.id).group == "nails" and row.stock > 0:
			fittings[world] = row.id
			return session.buy_weekly(row.id, 1)
	return false


func _fill_order(world: String) -> bool:
	# Deliver in the shop the following day. Build a separate, unique chair
	# from local wood and this week's fittings for the next stall.
	var order: Dictionary = session.state.data.worlds[world].order
	var local := _materials(world)
	if order.is_empty() or not _craft(order.recipe_id, [order.material_id, local[1]]):
		return false
	run.order_recipes[order.recipe_id] = 1 + run.order_recipes.get(order.recipe_id, 0)
	if not session.deliver_order(session.state.data.inventory.prototype_ids.back()):
		return false
	if not _craft(CHAIR, [local[0], fittings[world]]):
		return false
	var unique_id: String = session.state.data.inventory.prototype_ids.back()
	if run.price_percent > 0 and not session.analyze(unique_id):
		return false
	next_stall[world] = [unique_id]
	for slot in range(1, run.stall_slots):
		if not _craft(PADDED, local + ["linen" if world == REAL else "wool"]):
			return false
		next_stall[world].append(session.state.data.inventory.prototype_ids.back())
	fittings.erase(world)
	return TradeRules.is_unique(session.state.data.prototypes[unique_id])


func _enter(world: String, place: String) -> bool:
	return session.choose_world(world) and session.visit(place)


func _highlight(world: String) -> bool:
	var state := session.state
	var day: int = state.data.worlds[world].day
	# On the tightest budget the two spruce boards come from shop encounters.
	if _combine_gifts() and world == FANTASY and session.location_id == "shop" and run.lots < 2 \
			and ChanceRules.encounter(state, world).get("id") == "lot":
		var cash: int = state.data.money.fantasy_pfennig
		if not session.answer_chance("wood"):
			return false
		run.donation_cost.fantasy_pfennig += cash - state.data.money.fantasy_pfennig
		run.lots += 1
	var dates: Array = HIGHLIGHTS[world].keys()
	for index in dates.size():
		var start: int = dates[index]
		# Exercise the first and last possible completion days in both worlds.
		var finish: int = start + [1, 2, 4, 6][index]
		if day != start and day != finish:
			continue
		var project: Array = HIGHLIGHTS[world][start]
		var id: String = project[0]
		var gift: String = project[1]
		var path := (index + int(contribution == "gift")) % 2
		var money: Dictionary = state.data.money.duplicate()
		var stock: Dictionary = state.data.inventory.materials.duplicate()
		var bonds: Array = state.data.worlds[world].rivals.relations.duplicate()
		if day == start:
			if not session.start_highlight(id, path):
				return false
		else:
			if not session.finish_highlight(id, contribution):
				return false
			run.highlights += 1
			if contribution == "gift":
				run.donations += 1
				stock[gift] -= 1
				if stock[gift] == 0:
					stock.erase(gift)
		if stock != state.data.inventory.materials or money != state.data.money \
				or bonds != state.data.worlds[world].rivals.relations:
			return false
		# The relationship bonus only applies after closing the shop.
		if day == finish:
			bonds[path] = mini(2, bonds[path] + (2 if contribution == "gift" else 1))
		run.expected_bonds = bonds
		return state.data.year[world].get(id) == {"start": start, "path": path, "finish": day if day == finish else 0,
			"help": contribution if day == finish else ""}
	return true


func _finish() -> bool:
	var world := session.world_id
	if not contribution.is_empty() and not _highlight(world):
		return false
	if festivals and session.location_id in ["shop", "weekly"]:
		var event := ChanceRules.encounter(session.state, world)
		if not event.is_empty():
			var replies := {"copy": "share", "lot": "pass", "mage": "describe", "wedding": "letter", "storm": "secure"}
			if not session.answer_chance(replies[event.id]):
				return false
			run.choices[event.id] = run.choices.get(event.id, 0) + 1
	if not RivalRules.promotion(session.state, world).is_empty():
		run.promotions += 1
	if neighbors == "talk" and session.location_id == "weekly":
		if not (session.talk_rival(0) and session.talk_rival(1)):
			return false
		run.talks += 2
	if neighbors in ["fair", "premium", "decline"] and session.location_id in ["shop", "weekly"] and session.state.data.worlds[world].day >= FIRST_MARKET:
		var request := RivalRules.decision(session.state, world)
		if not request.is_empty() and (neighbors == "decline" or deliveries[world] < 2):
			if not session.answer_rival(neighbors):
				return false
			if neighbors != "decline":
				deliveries[world] += 1
			run.requests_answered += 1
	if not (session.end_round() and session.finish_event() and session.next_round()):
		return false
	if run.has("expected_bonds"):
		if not _reload(GameSession.Phase.WORLD_SELECTION) or session.state.data.worlds[world].rivals.relations != run.expected_bonds:
			return false
		run.erase("expected_bonds")
	var report: Dictionary = session.state.data.last_summary
	if session.phase != GameSession.Phase.WORLD_SELECTION or not report.dumping.offers.is_empty():
		return false
	run.turns += 1
	if report.has("town"):
		run.news += 1
		if report.town.slot > 0:
			if TownEvents.NEWS[report.town.id][1] > 0:
				run.extra_buyers += 1
			else:
				run.fewer_buyers += 1
	if report.location_id == "shop":
		run.shop_days[report.world_id] += 1
	elif report.location_id == "weekly":
		run.market_days += 1
		for result in report.weekly.results:
			if result.sold:
				continue
			var id: String = result.prototype_id
			if id in returned or session.state.data.inventory.prototype_ids.count(id) != 1:
				return false
			returned.append(id)
	var foreign := "fantasy_pfennig" if report.world_id == REAL else "eur_cent"
	if report.costs[foreign] > 0:
		run.import_days += 1
	# Check both wallets independently, including the split order payments.
	var expected: Dictionary = report.start_money.duplicate()
	for entry in report.transactions:
		match entry.get("kind", ""):
			"stall_rent": run.rents += 1
			"stall_sale": run.stall_sales += 1
			"order_advance": run.orders += 1
			"order_delivery": run.delivered += 1
			"regular_delivery": run.personal += 1
			"custom_delivery":
				run.custom_count += 1
				run.custom_revenue += entry.amount
			"weekly_purchase":
				if not flea_market:
					run.exotic_purchases += 1
		var credit: bool = entry.get("kind", "") in ["stall_sale", "order_advance", "order_delivery", "regular_delivery", "custom_delivery", "rival_supply"]
		expected[entry.currency] += entry.amount if credit else -entry.amount
	for currency in CURRENCIES:
		expected[currency] += report.income[currency] - report.costs[currency]
	return expected == report.end_money and expected == session.state.data.money


func _materials(world: String) -> Array:
	return ["pine", "real_iron_nails"] if world == REAL else ["spruce", "fantasy_iron_nails"]


func _craft(recipe: String, materials: Array) -> bool:
	# One-offs and commissions never incur production costs at settlement.
	# Check the actual ingredient origins at the workbench, too.
	if run.level not in ["hard", "impossible"] or not run.imports_allowed:
		for id in materials:
			if GameCatalog.material(id).world != session.world_id:
				return false
	return session.craft(recipe, materials)


func _put(recipe: String, materials: Array, slot: int, price: int = 0) -> bool:
	if not _craft(recipe, materials):
		return false
	var id: String = session.state.data.inventory.prototype_ids.back()
	if price == 0:
		if not session.analyze(id):
			return false
		price = TradeRules.value(session.state.data.prototypes[id], session.world_id)
	return session.exhibit(id, slot, price)


func _buy(world: String, merchant: String, items: Dictionary, donations: bool = false) -> bool:
	if not _enter(world, merchant):
		return false
	for id in items:
		if flea_market and id == "pine":
			run.find_material_cost = session.state.data.worlds[world].prices[id]
		if not session.buy_material(id, items[id]):
			return false
	if donations:
		var currency := GameCatalog.currency(world)
		var cash: int = session.state.data.money[currency]
		var supplies := _materials(world)
		var goods := {"sawmill": supplies[0], "smith": supplies[1], "tailor": "linen" if world == REAL else "wool"}
		if not session.buy_material(goods[merchant], 2 if merchant == "sawmill" else 1):
			return false
		run.donation_cost[currency] += cash - session.state.data.money[currency]
	return _finish()


func _library(world: String, books: Array = [], skill: String = "carpentry") -> bool:
	if not _enter(world, "library") or (skill != "" and not session.learn(skill)):
		return false
	for recipe in books:
		if not session.buy_recipe(recipe):
			return false
	return _finish()


func _start_trading() -> bool:
	for day in range(1, 6):
		for world in GameState.WORLDS:
			if not _enter(world, "shop"):
				return false
			var price := 2000 if world == REAL else 1500
			if day == 1 and not session.exhibit("p000001" if world == REAL else "p000002", 0, price):
				return false
			if day == 2 and not _put(CHAIR, _materials(world), 0, price):
				return false
			if not _finish():
				return false
	return session.state.data.money == {"eur_cent": 29600, "fantasy_pfennig": 12000}


func _local_furniture(domestic_control: bool) -> bool:
	var books := [TABLE, CHEST, PADDED] if domestic_control else [TABLE, CHEST]
	if not _library(REAL, books) or not _library(FANTASY, [], "analysis"):
		return false
	for index in 4:
		if not _library(REAL) or not _library(FANTASY):
			return false
	for world in GameState.WORLDS:
		var ids := _materials(world)
		if not _buy(world, "sawmill", {ids[0]: 3}) or not _buy(world, "smith", {ids[1]: 3}):
			return false
		var fabric := "linen" if world == REAL else "wool"
		if domestic_control and not _buy(world, "tailor", {fabric: 1}):
			return false
		if not _enter(world, "shop") or not session.withdraw(0):
			return false
		if domestic_control:
			# Target the premium customers, keeping two sales per slot.
			var prices := [15400, 8650, 10400] if world == REAL else [11900, 7000, 9000]
			if not _put(PADDED, ids + [fabric], 0, prices[0]) or not _put(TABLE, ids, 1, prices[1]) \
					or not _put(CHEST, ids, 2, prices[2]):
				return false
		elif not _put(CHAIR, ids, 0) or not _put(TABLE, ids, 1) or not _put(CHEST, ids, 2):
			return false
		if not _finish():
			return false
	return true


func _imports(historical: bool) -> bool:
	var wood := {"pine": 2, "oak": 2, "beech": 1} if historical else {"pine": 3, "oak": 1, "beech": 2}
	var nails := {"real_iron_nails": 2, "steel_nails": 1 if historical else 2, "stainless_nails": 1}
	if not _buy(REAL, "sawmill", wood):
		return false
	if not _buy(REAL, "smith", nails):
		return false
	if not _buy(REAL, "tailor", {"linen": 2}):
		return false
	for index in 3:
		if not _enter(REAL, "shop") or not _finish():
			return false
	# Build each prototype at its intended skill. Later training affects only new goods.
	if not _library(FANTASY, [CHEST], "") or not _enter(FANTASY, "shop") or not session.withdraw(0):
		return false
	if not _put(CHEST, ["beech", "stainless_nails"], 0, 13999 if historical else 13500) or not _finish():
		return false
	if not _buy(FANTASY, "smith", {"rune_nails": 2 if historical else 1}):
		return false
	# Buying no spruce frees one day to learn analysis before the first market.
	if not (_buy(FANTASY, "sawmill", {"spruce": 1}) if historical else _library(FANTASY, [], "analysis")):
		return false
	if not _library(FANTASY, [PADDED, TABLE]):
		return false
	for index in 4:
		if not _library(FANTASY):
			return false
	if not _enter(REAL, "shop") or not session.withdraw(0) or not _put(CHEST, ["pine", "rune_nails"], 0, 14666 if historical else 14300) or not _finish():
		return false
	if not _library(REAL) or not _library(REAL) or not _enter(REAL, "shop"):
		return false
	var table := ["oak", "rune_nails"] if historical else ["beech", "steel_nails"]
	if not _put(TABLE, table, 1, 20000 if historical else 16500) or not _finish() or not _library(REAL):
		return false
	if not _enter(FANTASY, "shop") or not _put(PADDED, ["pine", "real_iron_nails", "linen"], 1, 12000) or not _finish():
		return false
	var padded := ["spruce" if historical else "pine", "real_iron_nails", "linen"]
	if not _enter(REAL, "shop") or not _put(PADDED, padded, 2, 11829 if historical else 11800) or not _finish():
		return false
	return _library(FANTASY) and _enter(FANTASY, "shop") and _put(TABLE, ["oak", "steel_nails"], 2, 16000 if historical else 15800) and _finish()


func _shelves() -> bool:
	# Stage the expensive chest first to finance the shared recipes and skills.
	var extra := 1 if custom else 0
	var smith_stock := {"rune_nails": 1 + extra}
	var lesson := "communication" if custom else "analysis"
	if enchant and run.lesson_day == 9:
		lesson = "enchant"
	if repairs:
		# Combine three supplies with the usual visits. Only the sawmill
		# needs an extra business day. No analysis required for fixed prices.
		smith_stock["fantasy_iron_nails"] = 1
		lesson = "repair"
	var gifts := _combine_gifts()
	if not _buy(REAL, "sawmill", {"pine": 6 + int(flea_market), "oak": 1 + extra * 2, "beech": 2 + extra * 3 + int(repairs)}, gifts) \
			or not _buy(REAL, "smith", {"real_iron_nails": 2, "steel_nails": 2, "stainless_nails": 2 + extra * 3}, gifts) \
			or not _buy(REAL, "tailor", {"linen": 2, "velvet": 1} if custom else {"linen": 2 + int(repairs)}, gifts):
		return false
	for day in 3:
		if not _enter(REAL, "shop") or not _finish():
			return false
	if not _library(FANTASY, [CHEST], "") or not _enter(FANTASY, "shop") or not session.withdraw(0) \
			or not _put(CHEST, ["beech", "stainless_nails"], 0, 13500) or not _finish() \
			or not _buy(FANTASY, "smith", smith_stock, gifts) or not _library(FANTASY, [], lesson) \
			or not _library(FANTASY, [SHELF, PADDED, TABLE]):
		return false
	for day in 4:
		if not _library(FANTASY):
			return false
	if not _library(REAL) or session.state.data.skills.carpentry != 7:
		return false
	# Each model uses two pine lots but keeps one material choice per group.
	for world in GameState.WORLDS:
		var nails := "rune_nails" if world == REAL else "stainless_nails"
		if not _enter(world, "shop") or not session.withdraw(0) \
				or not _put(SHELF, ["pine", nails], 0, 18000 if world == REAL else 14900) or not _finish():
			return false
	if not _library(REAL) or not _enter(REAL, "shop") or not _put(TABLE, ["beech", "steel_nails"], 1, 16800) \
			or not _finish() or not _library(REAL):
		return false
	for world in GameState.WORLDS:
		if not _enter(world, "shop") or not _put(PADDED, ["pine", "real_iron_nails", "linen"], \
				2 if world == REAL else 1, 11800 if world == REAL else 12000) or not _finish():
			return false
	return _library(FANTASY) and _enter(FANTASY, "shop") and _put(TABLE, ["oak", "steel_nails"], 2, 16000) \
		and _finish() and _enter(REAL, "shop") and _finish()


func _reload(phase: int) -> bool:
	var before := session.state.data.duplicate(true)
	session = GameSession.new(session.saves)
	return session.continue_game().is_empty() and session.phase == phase and session.state.data == before


func _settle(reload: bool) -> void:
	if reload and not _check(_reload(GameSession.Phase.WORLD_SELECTION), "Continue before first payment"):
		return
	var expected: Dictionary = run.before_payment.duplicate()
	var pays_real: bool = expected.eur_cent >= run.amounts.real
	var pays_fantasy: bool = expected.fantasy_pfennig >= run.amounts.fantasy
	var results := {"real": "paid" if pays_real else "lost", "fantasy": "open"}
	if pays_real:
		expected.eur_cent -= run.amounts.real
	if not _check(session.choose_world(REAL) and session.phase == GameSession.Phase.SETTLEMENT, "First creditor visit"):
		return
	if not _check(session.state.data.money == expected and session.state.data.inheritance.results == results, "First payment debits only available euros"):
		return
	if reload and pays_real:
		if not _check(_reload(GameSession.Phase.WORLD_SELECTION) and session.choose_world(REAL) and session.phase == GameSession.Phase.SETTLEMENT and session.state.data.money == expected, "Review after reload without another payment"):
			return
	if not _check(session.resume_journey() and session.phase == GameSession.Phase.WORLD_SELECTION, "Continue to second creditor"):
		return
	var ending: String = ["debt", "partial", "good"][int(pays_real) + int(pays_fantasy)]
	results.fantasy = "paid" if pays_fantasy else "lost"
	if pays_fantasy:
		expected.fantasy_pfennig -= run.amounts.fantasy
	if not _check(session.choose_world(FANTASY) and session.phase == GameSession.Phase.GAME_OVER and session.state.ending() == ending, "Expected ending: " + ending):
		return
	if not _check(session.state.data.money == expected and session.state.data.inheritance.results == results, "Payments match results"):
		return
	run.after_payment = session.state.data.money.duplicate()
	run.ending = session.state.ending()
	if not _check(_reload(GameSession.Phase.GAME_OVER) and session.state.ending() == ending, "Ending persists"):
		return
	if enchant and not _check(_magic_results(), "Enchanted pieces and fern pages persist after both payments"):
		return
	if enchant and not run.fern.is_empty() and not _check(JournalRules.epilogue(session.state).contains(FernStory.farewell(session.state)), "Selected fern ending"):
		return
	if not contribution.is_empty():
		var clues := JournalRules.pages(session.state).filter(func(page): return page.id in ArchiveStory.PAGES)
		var farewell := ArchiveStory.farewell(session.state)
		if not _check(clues.map(func(page): return page.day) == [44, 136, 229, 336] \
				and clues.map(func(page): return page.id) == ArchiveStory.PAGES \
				and not farewell.is_empty() and JournalRules.epilogue(session.state).contains(farewell),
				"Four archive pages and the farewell persist after both settlements"):
			return
	if not story_choices.is_empty():
		var pages := JournalRules.pages(session.state).map(func(page): return page.id)
		var answered := int(story_choices[REAL] != "ignore")
		if not _check(pages.count("epilogue") == 1 and pages.count("local") == 1 \
				and ["oskar", "oskar_return", "yuna", "yuna_return", "swallow"].all(func(id): return pages.count(id) == answered),
				"Journal and ending agree with both visits after reloading"):
			return
	if run.price_percent > 0:
		_check(returned.all(func(id: String) -> bool:
			return session.state.data.prototypes.has(id) and session.state.data.inventory.prototype_ids.count(id) == 1
		), "Unsold pieces remain in inventory after reload")
	else:
		print(JSON.stringify(run))
