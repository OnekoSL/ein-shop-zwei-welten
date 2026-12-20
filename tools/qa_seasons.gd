extends SceneTree
## Use an isolated output directory. Exercise both clocks and an old town report.

var directory: String
var passed: Array[String] = []
var failed: Array[String] = []


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or args[0].is_empty():
		quit(1)
		return
	directory = args[0].path_join("run-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		quit(1)
		return
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	(passed if ok else failed).append(label)
	if not ok:
		printerr("FAIL: ", label)


func _run() -> void:
	for year in [0, 1, 13]:
		for i in 4:
			var first: int = year * 365 + [1, 92, 183, 274][i]
			var last: int = year * 365 + [91, 182, 273, 365][i]
			_check(Seasons.index(first) == i and Seasons.index(last) == i and Seasons.dates(first, i) == "%d–%d" % [first, last], "Season %d year %d" % [i, year])
	for world in GameState.WORLDS:
		var all := {}
		var consistent := true
		for seed_value in range(32):
			for day in range(1, 731):
				var news := TownEvents.draw(seed_value, world, day)
				if news.is_empty():
					continue
				consistent = consistent and news in TownEvents.BY_SEASON[Seasons.index(day)]
				if day <= Seasons.YEAR and not all.has(news):
					all[news] = [seed_value, day]
		_check(consistent and all.size() == TownEvents.NEWS.size(), world + " all event pools")
		for news in TownEvents.SURCHARGE:
			_visit(world, news, all[news][0], all[news][1])
		_migrate(world)
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	file.close()
	print("SEASONS QA: %d passed, %d failed (%s)" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _visit(world: String, news: String, event_seed: int, day: int) -> void:
	var other := InheritanceRules.other(world)
	var key := world + "-" + news
	var fixture := InheritanceRules.start("normal")
	fixture.data.inheritance.letter_read = true
	fixture.data.money = {"eur_cent": 100000, "fantasy_pfennig": 100000}
	fixture.data.event_seed = event_seed
	fixture.data.worlds[world].day = day
	fixture.data.worlds[other].day = 91
	var s := GameSession.new(SaveService.new(directory.path_join(key)))
	_check(s.saves.save_game(fixture).is_empty() and s.continue_game().is_empty(), key + " restore")
	_check(s.choose_world(world) and s.visit("sawmill") and TownEvents.today(s.state, world) == news, key + " visit")
	var local: Dictionary = s.state.data.worlds[world]
	var base := ReputationRules.prices(fixture, world, local.price_week)
	for id in base:
		var scale := 1.05 if news == "snow" else (1.1 if GameCatalog.material(id).group == "wood" else 1.0)
		_check(local.prices[id] == roundi(base[id] * scale), key + " price " + id)
	var chair := "p000001" if world == "real" else "p000002"
	var piece: Dictionary = fixture.data.prototypes[chair]
	var wood: String = piece.material_ids[0]
	var currency := GameCatalog.currency(world)
	var costs := TradeRules.costs(piece, s.state)
	_check(costs[currency] == local.prices[wood] + local.prices[piece.material_ids[1]], key + " production")
	_check(s.buy_material(wood, 1) and s.state.data.money[currency] == 100000 - local.prices[wood], key + " purchase")
	_check(s.sell_material(wood, 1) and s.state.data.money[currency] == 100000 - local.prices[wood] + GameCatalog.resale_price(wood), key + " unchanged resale")
	_check(s.end_round() and s.finish_event() and s.next_round() and s.continue_game().is_empty(), key + " save after surcharge")
	_check(s.state.data.worlds[world].prices == base and s.state.data.worlds[other].day == 91, key + " reset on close")
	_check(s.choose_world(other) and TradeRules.costs(piece, s.state)[currency] == base[wood] + base[piece.material_ids[1]], key + " no imported surcharge")
	_check(s.visit("library") and s.end_round() and s.finish_event() and s.next_round(), key + " spring boundary")
	_check(Seasons.index(s.state.data.worlds[other].day) == Seasons.SUMMER and s.state.data.worlds[world].day == day + 1, key + " independent days")


func _migrate(world: String) -> void:
	var fixture := GameState.new()
	fixture.data.event_seed = 10
	var old_id := ""
	for day in range(274, 366):
		old_id = TownEvents.draw(10, world, day, false)
		if not old_id.is_empty() and old_id != TownEvents.draw(10, world, day):
			fixture.data.worlds[world].day = day
			break
	var s := GameSession.new(SaveService.new(directory.path_join("migration-" + world)))
	_check(s.saves.save_game(fixture).is_empty() and s.continue_game().is_empty() and s.choose_world(world) and s.visit("library") and s.end_round() and s.finish_event(), world + " archive report")
	var old := s.state.data.duplicate(true)
	old.format_version = 9
	old.last_summary.town = {"id": old_id, "slot": 0}
	for place in old.worlds.values():
		place.erase("rivals")
	var decoded := GameState.decode(JSON.parse_string(JSON.stringify(old)))
	_check(decoded.state != null and decoded.state.data.format_version == GameState.FORMAT_VERSION and decoded.state.data.last_summary.town.id == old_id and decoded.state.data.worlds[world].rivals == RivalRules.initial(), world + " preserve old headline")
	old.last_summary.town.seasonal = "true"
	_check(GameState.decode(old).state == null, world + " reject invalid draw type")
