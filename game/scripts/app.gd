extends Control
## Owns navigation, the session, and application-level confirmations.
const MAIN_MENU: PackedScene = preload("res://scenes/main_menu.tscn")
const GAME_SCREEN: PackedScene = preload("res://scenes/game_screen.tscn")
var saves: SaveService
var session: GameSession
var _current_screen: Control
var _dialog: DecisionDialog
var _in_game := false
var _choosing_level := false
var _retry_save: Callable
var _web: JavaScriptObject
var _week_callback: JavaScriptObject
var _escape_callback: JavaScriptObject
var _motion_callback: JavaScriptObject
var _transfer: SaveTransfer

func _ready() -> void:
	if OS.has_feature("web"):
		_web = JavaScriptBridge.get_interface("ShopWeb")
		if _web != null:
			_web.setPersistent(OS.is_userfs_persistent())
			_week_callback = JavaScriptBridge.create_callback(_request_week)
			_escape_callback = JavaScriptBridge.create_callback(_web_escape)
			_motion_callback = JavaScriptBridge.create_callback(_set_web_motion)
			_web.onMotion(_motion_callback)
	else:
		get_window().min_size = Vector2i(960, 540)
	get_tree().auto_accept_quit = false
	get_window().close_requested.connect(_request_exit.bind(true))
	var directory := "user://"
	# Optional isolated directory for QA, including the standalone executable.
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--save-dir="):
			directory = argument.trim_prefix("--save-dir=")
	if saves == null:
		saves = SaveService.new(directory)
	if OS.has_feature("web"):
		saves.committed.connect(_web_save)
	_transfer = SaveTransfer.new()
	_transfer.saves = saves
	_transfer.received.connect(_request_import)
	_transfer.message.connect(_transfer_message)
	add_child(_transfer)
	session = GameSession.new(saves)
	session.changed.connect(_on_session_changed)
	session.save_failed.connect(_on_save_failed)
	session.action_failed.connect(_on_action_failed)
	_show_main_menu()

func _web_save() -> void:
	if _web != null:
		_web.saved()
	JavaScriptBridge.force_fs_sync()

func _update_web_menu() -> void:
	if _web != null:
		var active := not _in_game and not _choosing_level and not (is_instance_valid(_dialog) and _dialog.is_inside_tree())
		_web.setMenu(saves.slot if active else 0, _week_callback, _escape_callback)

func _web_escape(_args: Array) -> void:
	# The phone toolbar follows the same focus and modal rules as Escape.
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_ESCAPE
		event.pressed = pressed
		get_viewport().push_input(event, true)

func _set_web_motion(args: Array) -> void:
	if not args.is_empty():
		get_tree().root.set_meta("reduced_motion", bool(args[0]))


func _web_year(state: GameState) -> void:
	if _web != null:
		_web.yearStatus("" if state == null else JSON.stringify({"real": state.data.worlds.real.day, "fantasy": state.data.worlds.fantasy.day}))


func _web_week(state: GameState) -> void:
	_web_year(state)
	# Only the selected, committed save can enter the local weekly comparison.
	if state == null or state.data.inheritance.get("difficulty") != "normal" \
			or state.data.event_seed != _web.currentWeek() or state.data.ledger.migrated:
		_web.weekStatus("")
		return
	var data := state.data
	var result := {"seed": data.event_seed, "slot": saves.slot, "real": data.money.eur_cent,
		"fantasy": data.money.fantasy_pfennig, "days": [data.worlds.real.day - 1, data.worlds.fantasy.day - 1]}
	if result.days == [7, 7] and data.ledger.entries.size() == 14:
		result.repair = {"learned": data.skills.repair == 1, "count": RestorationRules.completed(state)}
		result.stats = []
		for world in GameState.WORLDS:
			var stats := {"market": false, "recipe": false, "purchase": false, "sales": 0,
				"chairs": 0, "imports": 0, "saleDays": 0, "models": {}}
			stats.enchanted = false
			for id in EnchantmentRules.IDS[world]:
				if data.magic.jobs.has(id):
					stats.enchanted = true
			for row in data.ledger.entries:
				if row[LedgerRules.WORLD] != world:
					continue
				var place: String = row[LedgerRules.PLACE]
				if place == "weekly" and row[LedgerRules.DAY] == 7:
					stats.market = true
				if row[LedgerRules.RECIPES] > 0:
					stats.recipe = true
				if place in ["sawmill", "smith"] and row[LedgerRules.PURCHASES] > 0:
					stats.purchase = true
				if not LedgerRules.has_offers(row):
					continue
				var previous: int = stats.sales
				for offer in row.back():
					var units := int(offer[LedgerRules.UNITS])
					if units <= 0:
						continue
					var piece := ChaosRules.prototype_from_key(offer[LedgerRules.VARIANT])
					stats.sales += units
					stats.models[piece.recipe_id] = true
					if piece.recipe_id == "kitchen_chair":
						stats.chairs += units
					for material in piece.material_ids:
						if GameCatalog.material(material).world != world:
							stats.imports += units
							break
				if stats.sales > previous:
					stats.saleDays += 1
			result.stats.append(stats)
	_web.weekStatus(JSON.stringify(result))

func _request_week(args: Array) -> void:
	if _in_game or _choosing_level or args.size() != 2 or args[1] != saves.slot:
		return
	if not GameState.is_integer(args[0], 1) or args[0] != _web.currentWeek():
		return
	var candidate := InheritanceRules.start("normal")
	candidate.data.event_seed = int(args[0])
	var message := "Wochenaufgabe mit Startwert %d auf Platz %d beginnen?" % [args[0], saves.slot]
	if saves.has_files():
		message += "\nDiese Partie ersetzt den Spielstand auf diesem Platz. Der letzte gültige Stand bleibt als Sicherung erhalten."
	_confirm(message, "Woche beginnen", _start_week.bind(candidate))

func _start_week(candidate: GameState) -> void:
	var error := saves.save_game(candidate)
	if error.is_empty():
		_continue_game()
	else:
		_confirm(error, "Erneut versuchen", _start_week.bind(candidate), "Zurück")

func _transfer_message(text: String) -> void:
	if not _in_game and not _choosing_level:
		_current_screen.show_status(text)

func _request_import(candidate: GameState) -> void:
	if _in_game or _choosing_level:
		return
	var description: String = "Freies Spiel" if candidate.data.inheritance.is_empty() else "Omas Erbe · " + InheritanceRules.NAMES[candidate.data.inheritance.difficulty]
	description += "\nUnsere Welt · Tag %d     Fantasywelt · Tag %d" % [candidate.data.worlds.real.day, candidate.data.worlds.fantasy.day]
	if saves.load_game().state != null:
		description += "\nDie bisherige Partie wird als Sicherung aufbewahrt und ersetzt die ältere Sicherung."
	_confirm(description + "\nDiesen Spielstand auf Platz %d übernehmen?" % saves.slot, "Importieren", _import_game.bind(candidate))

func _import_game(candidate: GameState) -> void:
	var error := saves.save_game(candidate)
	if error.is_empty():
		_show_main_menu()
		_transfer_message("Spielstand auf Platz %d importiert." % saves.slot)
	else:
		_transfer_message(error)

func _replace_screen(screen: Control) -> void:
	if is_instance_valid(_current_screen):
		remove_child(_current_screen)
		_current_screen.queue_free()
	_current_screen = screen
	add_child(screen)
	_update_web_menu()

func _select_slot(number: int) -> void:
	if _in_game or _choosing_level or (is_instance_valid(_dialog) and _dialog.is_inside_tree()):
		return
	if saves.slot != number and saves.select_slot(number):
		_show_main_menu(true)

func _show_main_menu(focus_slot: bool = false) -> void:
	_in_game = false
	if _web != null:
		_web.setUnfinished(false)
	_choosing_level = false
	var menu := MAIN_MENU.instantiate()
	var current := saves.load_game()
	var backup := saves.load_backup()
	if _web != null:
		_web_week(current.state)
	menu.slot = saves.slot
	menu.slot_summaries = saves.slot_summaries(current)
	menu.focus_slot = focus_slot
	menu.slot_requested.connect(_select_slot)
	menu.can_continue = current.state != null
	menu.ended_game = current.state != null and not current.state.ending().is_empty()
	menu.can_restore = backup.state != null
	menu.save_status = "" if current.state != null or current.missing else current.error
	if current.missing and backup.state != null:
		menu.save_status = "Eine Sicherung deiner letzten Partie ist vorhanden."
	elif current.missing and not backup.missing:
		menu.save_status = "Die Sicherung auf diesem Platz kann nicht gelesen werden."
	menu.new_requested.connect(_request_new_game)
	menu.continue_requested.connect(_continue_game)
	menu.restore_requested.connect(_request_restore)
	menu.import_requested.connect(_transfer.choose_import)
	menu.export_requested.connect(_transfer.export_game)
	menu.quit_requested.connect(_request_exit.bind(true))
	_replace_screen(menu)

func _request_new_game() -> void:
	_choosing_level = true
	var menu := MAIN_MENU.instantiate()
	menu.slot = saves.slot
	menu.choosing_level = true
	menu.difficulty_requested.connect(_choose_level)
	menu.cancel_requested.connect(_cancel_level)
	_replace_screen(menu)

func _cancel_level() -> void:
	if _in_game:
		_show_game()
	else:
		_show_main_menu()

func _choose_level(level: String) -> void:
	if saves.has_files():
		_confirm("Eine neue Partie auf „%s“ ersetzt den Spielstand auf Platz %d. Der letzte gültige Stand bleibt als Sicherung erhalten. Neues Spiel beginnen?" % [InheritanceRules.NAMES[level], saves.slot], "Neues Spiel", _new_game.bind(level))
	else:
		_new_game(level)

func _new_game(level: String) -> void:
	_retry_save = _new_game.bind(level)
	# While already in game, the changed signal replaces the screen once.
	# Building it again would leave deferred focus calls on detached controls.
	if session.new_game(level) and not _in_game:
		_in_game = true
		_show_game()

func _continue_game() -> void:
	var error := session.continue_game()
	if not error.is_empty():
		_show_main_menu()
		_confirm(error, "Erneut laden", _continue_game, "Zurück")
		return
	_in_game = true
	_show_game()

func _request_restore() -> void:
	var text := "Sicherung auf Platz %d wiederherstellen?" % saves.slot
	if saves.load_game().state != null:
		text += "\nDer aktuelle Spielstand und die Sicherung auf diesem Platz tauschen die Plätze."
	_confirm(text, "Wiederherstellen", _restore_backup)

func _restore_backup() -> void:
	var error := saves.restore_backup()
	if not error.is_empty():
		_confirm(error, "Erneut versuchen", _restore_backup, "Zurück")
		return
	_show_main_menu()

func _on_session_changed() -> void:
	if _web != null:
		_web.setUnfinished(session.has_unfinished_day())
	if _in_game:
		if session.can_combine_event():
			# A failed automatic save must leave the prepared event reachable
			# for a retry, just like a manually confirmed event.
			_finish_event()
		else:
			_show_game()

func _show_game() -> void:
	_web_year(session.state)
	_choosing_level = false
	var screen := GAME_SCREEN.instantiate()
	if is_instance_valid(_current_screen) and _current_screen.get_script() == screen.get_script() \
		and _current_screen.phase == session.phase and _current_screen.world_id == session.world_id and _current_screen.location_id == session.location_id:
		_current_screen.remember_view()
		screen.view_memory = _current_screen.view_memory
	screen.state = session.state.copy()
	screen.phase = session.phase
	screen.world_id = session.world_id
	screen.location_id = session.location_id
	screen.learned_today = session.learned_today
	screen.notice = session.notice
	screen.event_id = session.event_id
	screen.new_pages = session.new_pages.duplicate()
	screen.world_requested.connect(_choose_world)
	screen.quick_shop_requested.connect(_quick_shop)
	screen.letter_read.connect(_read_letter)
	screen.resume_requested.connect(session.resume_journey)
	screen.stay_requested.connect(_request_stay)
	screen.visit_requested.connect(session.visit)
	screen.end_requested.connect(session.end_round)
	screen.finish_requested.connect(_finish_event)
	screen.next_requested.connect(session.next_round)
	screen.back_requested.connect(_request_exit.bind(false))
	screen.new_requested.connect(_request_new_game)
	screen.trade_requested.connect(_trade_action)
	screen.refresh_requested.connect(_show_game)
	_replace_screen(screen)
	screen.restore_view.call_deferred()


func _read_letter() -> void:
	_retry_save = _read_letter
	session.read_letter()

func _choose_world(id: String) -> void:
	_retry_save = _choose_world.bind(id)
	session.choose_world(id)

func _quick_shop(id: String) -> void:
	session.choose_world(id, true)

func _request_stay() -> void:
	var message := "Du bleibst für immer %s und gibst den anderen Laden auf. Damit endet die Partie als Teilerfolg." % ("in unserer Welt" if session.world_id == "real" else "in der Fantasywelt")
	_confirm(message, "Hierbleiben", _stay)

func _stay() -> void:
	_retry_save = _stay
	session.stay_here()


func _trade_action(action: String, arguments: Array) -> void:
	if action in ["buy_material", "sell_material", "buy_recipe", "learn", "craft", "exhibit", "withdraw", "set_price", "analyze",
			"buy_weekly", "rent_stall", "stall_exhibit", "stall_withdraw", "stall_price", "answer_order", "deliver_order",
			"answer_regular", "deliver_regular", "answer_rival", "talk_rival", "answer_story",
			"answer_chance", "festival_entry", "festival_trophy", "lantern_step",
			"offer_custom", "deliver_custom", "answer_spirit",
			"buy_find", "inspect_piece", "restore_piece", "decorate",
			"start_highlight", "finish_highlight", "read_archive", "enchant_piece", "fern_step"]:
		if action == "answer_story" and arguments[0] == "withdraw":
			var story := JournalRules.encounter(session.state, session.world_id)
			if story.get("status") == "question":
				_current_screen.view_memory.erase("OfferPrice_%d" % story.slot)
		if action in ["exhibit", "withdraw"]:
			var index: int = arguments[1] if action == "exhibit" else arguments[0]
			_current_screen.view_memory.erase("OfferPrice_%d" % index)
			_current_screen.view_memory.after_slot = index
		if action == "answer_story" or action == "exhibit":
			_current_screen.view_memory.story_focus = true
		elif action == "craft":
			_current_screen.view_memory.just_crafted = true
		elif action in ["stall_exhibit", "stall_withdraw"]:
			var slot: int = arguments[1] if action == "stall_exhibit" else arguments[0]
			_current_screen.view_memory.erase("StallPrice_%d" % slot)
		session.callv(action, arguments)


func _on_action_failed(message: String) -> void:
	_current_screen.view_memory.erase("after_slot")
	_current_screen.view_memory.erase("just_crafted")
	session.notice = message
	_show_game()

func _finish_event() -> void:
	_retry_save = _finish_event
	session.finish_event()

func _on_save_failed(message: String) -> void:
	if _in_game and not _choosing_level and session.phase == GameSession.Phase.EVENT and _current_screen.phase != GameSession.Phase.EVENT:
		_show_game()
	_confirm(message + "\nDein bisheriger Speicherstand bleibt erhalten.", "Erneut versuchen", _retry_save, "Zurück")

func _confirm(message: String, accept_text: String, action: Callable, cancel_text: String = "Abbrechen") -> void:
	if is_instance_valid(_dialog) and _dialog.is_inside_tree():
		return
	_dialog = DecisionDialog.new()
	_dialog.name = "DecisionDialog"
	add_child(_dialog)
	_dialog.setup(message, accept_text, action, cancel_text)
	if _web != null:
		_update_web_menu()
		_dialog.tree_exited.connect(_update_web_menu, CONNECT_ONE_SHOT)

func _request_exit(quit_app: bool) -> void:
	if is_instance_valid(_dialog) and _dialog.is_inside_tree():
		return
	if _in_game and session.has_unfinished_day():
		_confirm("Der begonnene Tag ist noch nicht gespeichert. Tag verwerfen und " + ("das Spiel beenden?" if quit_app else "zum Hauptmenü zurückkehren?"), "Tag verwerfen", _leave.bind(quit_app))
	else:
		_leave(quit_app)

func _leave(quit_app: bool) -> void:
	if quit_app and _web != null:
		_web.back()
	elif quit_app:
		get_tree().quit()
	else:
		_show_main_menu()

func _unhandled_key_input(event: InputEvent) -> void:
	if (_in_game or _choosing_level) and event.is_action_pressed(&"ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		if _choosing_level:
			_cancel_level()
		elif not _current_screen.close_reading():
			_request_exit(false)
