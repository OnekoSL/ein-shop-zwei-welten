extends SceneTree
## Editor-binary integration check using viewport input events and rendered frames.
## Release templates ignore --script; check the packaged application separately.
## Usage: Godot --path game --script <absolute path>/tools/qa_ui.gd -- <output dir>

var app: Control
var output_dir: String
var checks: Array[String] = []
var failures: Array[String] = []
var session: GameSession
var saves: SaveService


func _initialize() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.is_empty():
		printerr("QA: An absolute output directory is required after --.")
		quit(1)
		return
	output_dir = arguments[0]
	DirAccess.make_dir_recursive_absolute(output_dir)
	_run.call_deferred()


func _check(condition: bool, description: String) -> bool:
	if condition:
		checks.append(description)
	else:
		failures.append(description)
		printerr("QA FAIL: " + description)
	return condition


func _button(button_name: String) -> Button:
	return app.find_child(button_name, true, false) as Button


func _settle() -> void:
	await process_frame
	await process_frame
	await process_frame


func _resize(window_size: Vector2i) -> String:
	root.mode = Window.MODE_MAXIMIZED if window_size == Vector2i.ZERO else Window.MODE_WINDOWED
	if window_size != Vector2i.ZERO:
		root.size = window_size
	await create_timer(0.2).timeout
	return "maximized" if window_size == Vector2i.ZERO else "%dx%d" % [window_size.x, window_size.y]


func _key(code: int, shift: bool = false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.shift_pressed = shift
	event.pressed = true
	root.push_input(event, true)
	await _settle()
	event = InputEventKey.new()
	event.keycode = code
	event.shift_pressed = shift
	event.pressed = false
	root.push_input(event, true)
	await _settle()


func _click(button: Button) -> void:
	var ancestor := button.get_parent()
	while ancestor != null:
		if ancestor is ScrollContainer:
			ancestor.ensure_control_visible(button)
		ancestor = ancestor.get_parent()
	await _settle()
	var position := button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = position
	motion.global_position = position
	root.push_input(motion, true)
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = position
		event.global_position = position
		event.pressed = pressed
		root.push_input(event, true)
	await _settle()


func _layout(label: String) -> void:
	var viewport_rect := root.get_visible_rect()
	for node in app.find_children("*", "Control", true, false):
		var control := node as Control
		if control.is_visible_in_tree() and (control is Button or control is Label or control is TextureRect or control is LineEdit):
			var scrolling := false
			var ancestor := control.get_parent()
			while ancestor != null:
				if ancestor is ScrollContainer:
					scrolling = true
				ancestor = ancestor.get_parent()
			var rect := control.get_global_rect()
			_check(rect.position.x >= -1 and rect.end.x <= viewport_rect.end.x + 1 if scrolling else viewport_rect.grow(1.0).encloses(rect), label + ": reachable " + control.name)


func _capture(label: String) -> void:
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png(output_dir.path_join(label + ".png"))
	_check(error == OK, "Screenshot " + label)


func _save_report() -> void:
	var file := FileAccess.open(output_dir.path_join("report.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed": checks, "failed": failures}, "\t"))
	print("QA RESULT: %d passed, %d failed" % [checks.size(), failures.size()])


func _press(name: String) -> void:
	var button := _button(name)
	if not _check(is_instance_valid(button), "Button exists: " + name):
		_save_report()
		quit(1)
		await process_frame
		return
	await _click(button)


func _run() -> void:
	# A watchdog turns unexpected hangs into a failing test process.
	create_timer(360).timeout.connect(func() -> void: printerr("UI QA timeout"); quit(1))
	app = load("res://scenes/app.tscn").instantiate() as Control
	saves = SaveService.new(output_dir.path_join("saves-%d" % Time.get_ticks_usec()))
	app.set("saves", saves)
	root.add_child(app)
	session = app.get("session")
	await _settle()
	if "--magic-only" in OS.get_cmdline_user_args():
		await _magic_flow()
		_save_report()
		quit(0 if failures.is_empty() else 1)
		return
	if "--year-only" in OS.get_cmdline_user_args():
		await _year_flow()
		_save_report()
		quit(0 if failures.is_empty() else 1)
		return
	if "--repairs-only" in OS.get_cmdline_user_args():
		await _bench_flow()
		_save_report()
		quit(0 if failures.is_empty() else 1)
		return
	if "--spirits-only" in OS.get_cmdline_user_args():
		await _spirits_flow()
		await _journal_flow()
		_save_report()
		quit(0 if failures.is_empty() else 1)
		return
	if "--festival-only" in OS.get_cmdline_user_args():
		await _festival_flow()
		await _journal_flow()
		_save_report()
		quit(0 if failures.is_empty() else 1)
		return
	if "--book-only" in OS.get_cmdline_user_args():
		await _journal_flow()
		_save_report()
		quit(0 if failures.is_empty() else 1)
		return
	if "--seasons-only" in OS.get_cmdline_user_args():
		await _seasons_flow()
		_save_report()
		quit(0 if failures.is_empty() else 1)
		return
	if "--guests-only" in OS.get_cmdline_user_args():
		await _guest_flow()
		_save_report()
		quit(0 if failures.is_empty() else 1)
		return
	if "--weekly-only" in OS.get_cmdline_user_args():
		await _weekly_flow()
		_save_report()
		quit(0 if failures.is_empty() else 1)
		return
	_check(_button("ContinueButton").disabled, "Continue disabled without save")
	_check(root.gui_get_focus_owner() == _button("StartButton"), "New game gets initial focus")
	await _key(KEY_TAB)
	_check(root.gui_get_focus_owner() == _button("QuitButton"), "Tab skips disabled Continue")
	await _key(KEY_TAB, true)
	_check(root.gui_get_focus_owner() == _button("StartButton"), "Shift+Tab returns")
	await _capture("menu")
	await _key(KEY_ENTER)
	_check(root.gui_get_focus_owner() == _button("Choose_normal") and not saves.has_files(), "Normal selected without replacing a save")
	_check(_texts().contains("2.600 Goldmark") and _texts().contains("20.000 €"), "Difficulty exposes both currencies")
	_layout("difficulty")
	await _capture("difficulty")
	await _key(KEY_ENTER)
	_check(session.phase == GameSession.Phase.LETTER and session.state.data.inheritance.difficulty == "normal", "Enter creates normal game")
	_layout("letter")
	await _capture("letter")
	await _press("BackButton")
	await _press("ContinueButton")
	_check(session.phase == GameSession.Phase.LETTER and _texts().contains("Kiefernstuhl"), "Continue before letter")
	await _press("ReadLetterButton")
	_check(session.phase == GameSession.Phase.WORLD_SELECTION, "Letter opens free world choice")
	_check(saves.load_game().state != null, "New game saved")
	await _capture("inheritance-worlds")
	_check(root.gui_get_focus_owner() == _button("RealWorldButton"), "World choice focus")
	_check(_button("QuickShop_real") == null and _button("QuickShop_fantasy") == null, "Empty displays have no shortcut")
	await _press("LetterButton")
	_check(_texts().contains("Kiefernstuhl") and _button("CloseReading").has_focus(), "Reopen the original letter")
	await _key(KEY_ESCAPE)
	_check(session.phase == GameSession.Phase.WORLD_SELECTION and _button("CloseReading") == null, "Escape closes only the reading page")
	await _press("LedgerButton")
	_check(_texts().contains("Noch keine Buchungen"), "New ledger begins empty")
	await _press("CloseReading")
	await _press("RealWorldButton")
	_check(_button("EnterButton").disabled, "Cannot enter before selection")
	await _press("Map_smith")
	_check(session.phase == GameSession.Phase.CITY_MAP, "Map selection does not visit yet")
	await _press("EnterButton")
	_check(session.location_id == "smith", "Explicit visit confirmed")
	await _key(KEY_ESCAPE)
	_check(root.gui_get_focus_owner() == _button("DialogCancel"), "Discard dialog focuses Cancel")
	await _key(KEY_TAB)
	_check(root.gui_get_focus_owner() == _button("DialogAccept"), "Dialog Tab to accept")
	await _key(KEY_TAB)
	_check(root.gui_get_focus_owner() == _button("DialogCancel"), "Dialog focus remains modal")
	await _key(KEY_ESCAPE)
	_check(session.phase == GameSession.Phase.VISIT, "Escape cancels discard")
	await _press("BackButton")
	await _press("DialogAccept")
	_check(is_instance_valid(_button("ContinueButton")), "Discard returns to menu")
	await _press("ContinueButton")
	_check(session.phase == GameSession.Phase.WORLD_SELECTION and session.state.data.worlds.real.day == 1, "Continue discards unfinished day")
	# Complete every location in each world with actual viewport mouse events.
	for world in GameState.WORLDS:
		for location in GameState.LOCATIONS:
			await _press("RealWorldButton" if world == "real" else "FantasyWorldButton")
			if world == "fantasy" and location == "shop":
				await _capture("fantasy-map")
			await _press("Map_" + location)
			await _press("EnterButton")
			_check(session.world_id == world and session.location_id == location, "UI visit " + world + "/" + location)
			if world == "real" and location == "shop":
				await _press("WorkshopSlot_1")
				_check(root.gui_get_focus_owner() == _button("SlotChoice_1"), "Empty workshop place opens its selector")
				await _set_text("SlotPrice_1", "25,75")
				await _press("LetterButton")
				await _key(KEY_ESCAPE)
				var draft := app.find_child("SlotPrice_1", true, false) as LineEdit
				_check(draft.text == "25,75" and session.phase == GameSession.Phase.VISIT, "Reading preserves draft and visit")
			await _press("EndRoundButton")
			if location == "shop":
				_check(session.phase == GameSession.Phase.EVENT, "First visit still shows the creditor " + world)
				_check(_texts().contains("Tag 366") and _texts().contains("Kredithaie" if world == "real" else "Halsabschneider"), "Creditor in " + world)
				_layout("creditor-" + world)
				await _capture("creditor-" + world)
				if world == "real":
					var initial_size := root.size
					for window_size in [Vector2i(960, 540), Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i.ZERO]:
						var label := await _resize(window_size)
						_layout("event-" + label)
						await _capture("event-" + label)
					await _resize(initial_size)
				_check(root.gui_get_focus_owner() == _button("FinishEventButton"), "Creditor event keyboard focus")
				await _key(KEY_ENTER)
			else:
				_check(session.phase == GameSession.Phase.SUMMARY and _button("FinishEventButton") == null, "Quiet day goes straight to the report " + world + "/" + location)
				_check(not _texts().contains("Tag 366"), "No repeated creditor after first day " + world)
			_check(session.phase == GameSession.Phase.SUMMARY, "Summary shown after save")
			await _press("NextRoundButton")
	_check(session.state.data.worlds.real.day == 6 and session.state.data.worlds.fantasy.day == 6, "Ten visits advance correct worlds")
	await _press("LedgerButton")
	_layout("ledger-overview")
	await _press("LedgerBookings")
	_layout("ledger-bookings")
	_check((app.find_child("LedgerList", true, false) as ItemList).item_count == 10, "Ledger contains ten visits")
	await _press("LedgerFantasy")
	_check((app.find_child("LedgerList", true, false) as ItemList).item_count == 5, "Ledger filters by visited world")
	await _key(KEY_ESCAPE)
	_check(session.state.data.ledger.entries.size() == 10 and session.phase == GameSession.Phase.WORLD_SELECTION, "Reading never adds days")
	_check(_button("LedgerButton").has_focus(), "Escape returns to the reading button")
	_button("RealWorldButton").grab_focus()
	# Check the other phases at each required window size.
	for window_size in [Vector2i(960, 540), Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i.ZERO]:
		var label := await _resize(window_size)
		_layout("worlds-" + label)
		await _capture("worlds-" + label)
		await _key(KEY_ENTER)
		_layout("map-" + label)
		await _capture("map-" + label)
		await _press("Map_shop")
		await _press("EnterButton")
		_layout("shop-" + label)
		await _capture("shop-" + label)
		await _press("EndRoundButton")
		_check(session.phase == GameSession.Phase.SUMMARY and root.gui_get_focus_owner() == _button("NextRoundButton"), "Quiet report focuses next round " + label)
		_layout("summary-" + label)
		await _capture("summary-" + label)
		await _key(KEY_ESCAPE)
		_check(is_instance_valid(_button("ContinueButton")), "Saved boundary exits without dialog")
		_layout("menu-" + label)
		await _capture("menu-" + label)
		await _press("StartButton")
		_layout("difficulty-" + label)
		await _press("Choose_normal")
		_layout("dialog-" + label)
		await _capture("dialog-" + label)
		await _key(KEY_ESCAPE)
		await _key(KEY_ESCAPE)
		await _press("ContinueButton")
	# Failed completion keeps the event; retry commits exactly once.
	await _press("FantasyWorldButton")
	await _press("Map_library")
	await _press("EnterButton")
	var before: int = session.state.data.worlds.fantasy.day
	DirAccess.make_dir_absolute(saves.path + ".tmp")
	await _press("EndRoundButton")
	_check(session.phase == GameSession.Phase.EVENT and session.can_combine_event() and _button("FinishEventButton") != null, "Automatic save failure leaves the prepared event open")
	_check(session.state.data.worlds.fantasy.day == before and saves.load_game().state.data.worlds.fantasy.day == before, "Failed automatic save preserves the day")
	_check(root.gui_get_focus_owner() == _button("DialogCancel"), "Error dialog safe focus")
	await _capture("save-error")
	DirAccess.remove_absolute(saves.path + ".tmp")
	await _press("DialogAccept")
	_check(session.phase == GameSession.Phase.SUMMARY and session.state.data.worlds.fantasy.day == before + 1, "Retry advances one day")
	await _press("BackButton")
	await _press("StartButton")
	await _press("Choose_hard")
	await _press("DialogCancel")
	await _press("CancelLevelButton")
	_check(saves.load_game().state.data.worlds.fantasy.day == before + 1, "Cancel new game preserves save")
	await _capture("after-cancel-new")
	await _press("StartButton")
	await _press("Choose_easy")
	await _capture("before-confirm-new")
	await _press("DialogAccept")
	_check(session.state.data.worlds.real.day == 1 and session.state.data.worlds.fantasy.day == 1, "Confirmed new game resets both worlds")
	_check(session.state.data.inheritance.difficulty == "easy", "Easy starts from button")
	await _press("ReadLetterButton")
	await _press("RealWorldButton")
	root.close_requested.emit()
	await _settle()
	_check(root.gui_get_focus_owner() == _button("DialogCancel"), "Window-close request asks before discard")
	await _press("DialogCancel")
	_check(session.phase == GameSession.Phase.CITY_MAP, "Cancel window-close continues day")
	await _press("BackButton")
	await _press("DialogAccept")
	# Recovery is offered explicitly and only activates after confirmation.
	var file := FileAccess.open(saves.path, FileAccess.WRITE)
	file.store_string("{broken")
	file.close()
	app.call("_show_main_menu")
	await _settle()
	_check(_button("ContinueButton").disabled and _button("RestoreButton").visible, "Corruption offers explicit recovery")
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(960, 540)
	await create_timer(0.2).timeout
	_layout("recovery-menu")
	await _capture("recovery-menu")
	await _press("RestoreButton")
	await _press("DialogCancel")
	_check(saves.load_game().state == null, "Cancel recovery does not overwrite")
	await _press("RestoreButton")
	await _press("DialogAccept")
	_check(saves.load_game().state != null and not _button("ContinueButton").disabled, "Confirmed recovery re-enables Continue")
	await _material_sale_flow()
	await _trade_flow()
	# Prepared nonempty data checks warehouse and isolated displays in the actual UI.
	var rich := GameState.new()
	rich.data.inventory.materials = {"oak": 3}
	rich.data.skills.carpentry = 8
	rich.data.recipes.append_array(["padded_chair", "wooden_chest", "side_table"])
	rich.data.prototypes = {
		"a": {"recipe_id": "kitchen_chair", "material_ids": ["oak", "magic_nails"], "quality": 20, "created_order": 1, "analyzed": false},
		"p000002": {"recipe_id": "padded_chair", "material_ids": ["oak", "magic_nails", "cotton"], "quality": 20, "created_order": 2, "analyzed": false},
		"c": {"recipe_id": "wooden_chest", "material_ids": ["moonwood", "rune_nails"], "quality": 20, "created_order": 3, "analyzed": false},
		"d": {"recipe_id": "side_table", "material_ids": ["spruce", "fantasy_iron_nails"], "quality": 20, "created_order": 4, "analyzed": false}
	}
	rich.data.next_prototype_id = 5
	rich.data.worlds.real.display = [{"prototype_id": "a", "price_minor": 999999}, null, null]
	rich.data.worlds.fantasy.display = [{"prototype_id": "p000002", "price_minor": 8500}, {"prototype_id": "c", "price_minor": 12900}, {"prototype_id": "d", "price_minor": 6000}]
	_check(saves.save_game(rich).is_empty(), "Save furnished showroom")
	app.call("_show_main_menu")
	await _settle()
	await _press("ContinueButton")
	for world in GameState.WORLDS:
		await _press("QuickShop_" + world)
		_check(session.phase == GameSession.Phase.VISIT and session.world_id == world and session.location_id == "shop", "Quick visit opens only the chosen shop")
		_check(root.gui_get_focus_owner() == _button("Tab_Auslage"), "Stocked shop starts on display in " + world)
		await _press("Tab_Herstellen")
		_check(_texts().contains("Tischlern: Stufe 8"), "Shared skill in " + world)
		await _press("Tab_Lager")
		_check(_texts().contains("Eichenholz × 3"), "Shared materials in " + world)
		await _press("Tab_Auslage")
		_check(_texts().contains("a · Eichenholz") == (world == "real"), "Real display accessible only in real world")
		_check(_texts().contains("p000002 · Eichenholz") == (world == "fantasy"), "Fantasy display accessible only in fantasy world")
		await _capture("populated-shop-" + world)
		await _press("WorkshopSlot_0")
		_check(root.gui_get_focus_owner() == app.find_child("OfferPrice_0", true, false), "Occupied place opens its price editor")
		if world == "fantasy":
			await _resize(Vector2i(1280, 720))
			await _press("Tab_Auslage")
			_layout("furnished")
			await _capture("furnished")
			await _set_text("OfferPrice_0", "9999,99")
			await _press("Price_0")
		if world == "real":
			await _set_text("OfferPrice_0", "33,75")
			_check(_texts().contains("9999,99 € pro Stück"), "Current euro price remains visible while editing")
			await _press("Price_0")
			_check(session.state.data.worlds.real.display[0].price_minor == 3375 and not _price_hint().visible, "Setting euro price clears draft hint")
		await _show_daily_report(true)
		if world == "real":
			_check(_texts().contains("Stückpreis 33,75 €"), "Report shows the accepted euro price")
		else:
			_check(_texts().contains("Keine Nachfrage") and _texts().contains("Stückpreis 9999 S · 99 Pf"), "Unsold offer keeps its exact price in the report")
		await _press("NextRoundButton")
		_check(session.state.data.worlds[world].day == 2 and session.state.data.ledger.entries.size() == (1 if world == "real" else 2), "Each quick visit consumes one day")
	await _weekly_flow()
	await _guest_flow()
	await _seasons_flow()
	await _festival_flow()
	await _year_flow()
	await _magic_flow()
	await _bench_flow()
	await _spirits_flow()
	await _journal_flow()
	await _chaos_events()
	await _merchant_conversations()
	await _dumping_flow()
	await _game_over_flow()
	await _press("BackButton")
	await _inheritance_flow()
	root.size = Vector2i(320, 240)
	await create_timer(0.2).timeout
	_check(root.size.x >= 960 and root.size.y >= 540, "Minimum size enforced")
	_save_report()
	if not failures.is_empty():
		quit(1)
		return
	await _press("QuitButton")
	printerr("Quit button failed to exit")
	quit(1)


func _inheritance_flow() -> void:
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(960, 540)
	await create_timer(0.2).timeout
	await _press("StartButton")
	await _press("Choose_hard")
	await _press("DialogAccept")
	await _press("ReadLetterButton")
	_check(session.state.data.inheritance.difficulty == "hard", "Hard difficulty saved")
	await _enter("real", "shop")
	_check(root.gui_get_focus_owner() == _button("Tab_Auslage"), "Inherited prototypes open the display tab")
	var choices := app.find_child("SlotChoice_0", true, false) as OptionButton
	_check(choices.get_item_text(0).contains("Kiefernholz") and choices.get_item_text(1).contains("Fichtenholz"), "Inherited chairs distinguishable")
	await _set_text("SlotPrice_0", "20")
	await _press("Exhibit_0")
	await _finish_day()
	_check(session.state.data.money.eur_cent == 2000, "First sale from the empty wallet")
	await _press("BackButton")
	for result in ["stay", "later", "good", "partial", "debt"]:
		if result == "later":
			root.size = Vector2i(1280, 720)
			await create_timer(0.2).timeout
		elif result == "good":
			root.size = Vector2i(960, 540)
			await create_timer(0.2).timeout
		var fixture := InheritanceRules.start("normal")
		fixture.data.inheritance.letter_read = true
		fixture.data.worlds.real.day = 366
		fixture.data.worlds.fantasy.day = 365 if result == "later" else 366
		fixture.data.money.eur_cent = 7999999 if result in ["debt", "partial"] else 8000000
		fixture.data.money.fantasy_pfennig = 0 if result == "debt" else 6000000
		_check(saves.save_game(fixture).is_empty(), "Save due bills " + result)
		app.call("_show_main_menu")
		await _settle()
		await _press("ContinueButton")
		_check(_button("RealWorldButton").text == "Zur Abrechnung", "Deadline replaces normal visit")
		_layout("due-" + result)
		if result == "later":
			DirAccess.make_dir_absolute(saves.path + ".tmp")
		await _press("RealWorldButton")
		if result == "later":
			_check(session.phase == GameSession.Phase.WORLD_SELECTION and session.state.data.money.eur_cent == 8000000, "Failed payment save has no effect")
			DirAccess.remove_absolute(saves.path + ".tmp")
			await _press("DialogAccept")
		_layout("settlement-" + result)
		_check(session.phase == GameSession.Phase.SETTLEMENT and _button("EnterButton") == null, "Day 366 has no visit")
		if result in ["stay", "later"]:
			if result == "later":
				await _press("ResumeButton")
				_layout("settled-world-choice")
				await _capture("settled-world-choice")
				await _enter("fantasy", "library")
				await _finish_day()
				await _press("BackButton")
				await _press("ContinueButton")
				await _press("RealWorldButton")
				_check(session.state.data.money.eur_cent == 0 and session.state.data.inheritance.results.fantasy == "open", "Return after saving and playing another day")
			await _capture("settlement-" + result)
			await _press("StayButton")
			_check(root.gui_get_focus_owner() == _button("DialogCancel"), "Giving up the other shop requires confirmation")
			await _key(KEY_ESCAPE)
			_check(session.phase == GameSession.Phase.SETTLEMENT, "Decline keeps option open")
			await _press("StayButton")
			await _press("DialogAccept")
		else:
			if result != "good":
				_check(_button("StayButton") == null, "Cannot stay in lost world")
			await _press("ResumeButton")
			_check(_button("RealWorldButton").disabled == (result != "good"), "Only paid world can be revisited")
			await _press("FantasyWorldButton")
		var expected: String = "partial" if result in ["stay", "later"] else result
		_check(session.phase == GameSession.Phase.GAME_OVER and session.state.ending() == expected, "Result " + result)
		_check(_texts().contains({"good": "Beide Läden gerettet", "partial": "Teilerfolg", "debt": "Game Over"}[expected]), "Result visible " + result)
		_layout("ending-" + result)
		await _capture("ending-" + result)
		await _press("BackButton")
		_check(_button("ContinueButton").text == "Spielende ansehen", "Review result " + result)
		await _press("ContinueButton")
		_check(session.state.ending() == expected, "Permanent ending " + result)
		await _press("BackButton")


func _game_over_flow() -> void:
	for window_size in [Vector2i(960, 540), Vector2i(1280, 720)]:
		root.mode = Window.MODE_WINDOWED
		root.size = window_size
		await create_timer(0.2).timeout
		for world in GameState.WORLDS:
			var fixture := GameState.new()
			fixture.data.money = {"eur_cent": 1000000, "fantasy_pfennig": 1000000}
			fixture.data.worlds[world].chaos = 99
			for index in range(3):
				var id := "p%d" % (index + 1)
				fixture.data.prototypes[id] = {"recipe_id": "padded_chair", "material_ids": ["moonwood", "rune_nails", "fairy_silk"] if world == "real" else ["spruce", "stainless_nails", "velvet"], "quality": 30, "created_order": index + 1, "analyzed": false}
				fixture.data.worlds[world].display[index] = {"prototype_id": id, "price_minor": 1}
			fixture.data.next_prototype_id = 4
			if world == "fantasy":
				fixture.data.worlds.fantasy.dumping_materials["spruce"] = 1
			for seed in range(1000):
				fixture.data.event_seed = seed
				if ChaosRules.prepare_day(fixture, world).event_id == "quiet":
					break
			_check(saves.save_game(fixture).is_empty(), "Save game-over UI fixture")
			app.call("_show_main_menu")
			await _settle()
			_check(_button("ContinueButton").text == "Fortsetzen", "World chaos 99 still offers Continue")
			await _press("ContinueButton")
			await _enter(world, "shop")
			await _press("EndRoundButton")
			_check(session.phase == GameSession.Phase.EVENT and session.state.data.worlds[world].chaos == 99, "Final event precedes save and report")
			if world == "real" and window_size.x == 960:
				var before := FileAccess.get_file_as_bytes(saves.path)
				DirAccess.make_dir_absolute(saves.path + ".tmp")
				await _press("FinishEventButton")
				_check(session.phase == GameSession.Phase.EVENT and session.state.data.worlds.real.chaos == 99 and FileAccess.get_file_as_bytes(saves.path) == before, "Final save failure retains playable boundary")
				DirAccess.remove_absolute(saves.path + ".tmp")
				await _press("DialogAccept")
			else:
				await _press("FinishEventButton")
			_check(session.phase == GameSession.Phase.SUMMARY and saves.load_game().state.data.worlds[world].chaos == 100, "Saved final report shown before game over")
			_check(_texts().contains("Deine Partie ist beendet") and not _texts().contains("Nächster Tag") and not _texts().contains("Ab dem nächsten Tag"), "Final report announces ending without another day")
			_check(_button("NextRoundButton") == null and _button("GameOverButton").text == "Zum Spielende", "Final report replaces next-round action")
			var label: String = "game-over-" + world + "-" + str(window_size.x)
			_layout(label + "-report")
			await _capture(label + "-report")
			var ended := session.state.data.duplicate(true)
			_check(root.gui_get_focus_owner() == _button("GameOverButton"), "Final report focuses the ending")
			await _key(KEY_ENTER)
			_check(session.phase == GameSession.Phase.GAME_OVER and session.state.data == ended, "Report opens terminal screen without mutations")
			_check(_texts().contains("Game Over") and _texts().contains(UiHelpers.WORLD_NAMES[world]), "Ending names affected world")
			var reason := app.find_child("DefeatReasonLabel", true, false) as Label
			_check(not reason.text.contains("100") and not reason.text.contains("Chaos"), "Game over keeps internal chaos numbers hidden")
			_check(root.gui_get_focus_owner() == _button("BackButton"), "Game over focuses main menu safely")
			_check(_button("RealWorldButton") == null and _button("FantasyWorldButton") == null and _button("EndRoundButton") == null, "Terminal screen has no gameplay actions")
			_layout(label)
			await _capture(label)
			await _key(KEY_TAB)
			_check(root.gui_get_focus_owner() == _button("NewGameButton"), "Tab reaches new game")
			await _key(KEY_ENTER)
			await _press("Choose_normal")
			_check(root.gui_get_focus_owner() == _button("DialogCancel"), "New game keeps existing overwrite confirmation")
			await _press("DialogCancel")
			await _press("CancelLevelButton")
			_check(session.phase == GameSession.Phase.GAME_OVER and session.state.data == ended, "Cancel preserves ended game")
			await _key(KEY_ESCAPE)
			_check(is_instance_valid(_button("ContinueButton")) and _button("ContinueButton").text == "Spielende ansehen" and _button("DialogAccept") == null, "Escape leaves ending without discard warning")
			await _press("ContinueButton")
			_check(session.phase == GameSession.Phase.GAME_OVER and session.state.data == ended, "Menu reopens saved ending directly")
			await _press("NewGameButton")
			await _press("Choose_normal")
			await _press("DialogAccept")
			_layout("letter-" + label)
			await _press("ReadLetterButton")
			_check(session.phase == GameSession.Phase.WORLD_SELECTION and session.state.chaos_defeat_worlds().is_empty(), "Confirmed new game returns to playable world selection")
			await _press("BackButton")
			_check(_button("ContinueButton").text == "Fortsetzen", "Fresh game restores normal Continue label")
			await _press("ContinueButton")
	# Old completed saves need no report, and can name both affected worlds.
	var both := GameState.new()
	both.data.worlds.real.chaos = 100
	both.data.worlds.fantasy.chaos = 100
	_check(saves.save_game(both).is_empty(), "Save both-world ending")
	app.call("_show_main_menu")
	await _settle()
	await _press("ContinueButton")
	var worlds_label := app.find_child("DefeatWorldsLabel", true, false) as Label
	_check(worlds_label.text == "Unsere Welt und Fantasywelt", "Ending names both affected worlds")
	_layout("game-over-both-worlds")
	await _capture("game-over-both-worlds")


func _chaos_events() -> void:
	for window_size in [Vector2i(960, 540), Vector2i(1280, 720)]:
		root.mode = Window.MODE_WINDOWED
		root.size = window_size
		await create_timer(0.2).timeout
		for world in GameState.WORLDS:
			for event_id in ChaosRules.EVENTS:
				var fixture := GameState.new()
				fixture.data.worlds[world].chaos = 80
				if event_id == "curiosity":
					fixture.data.worlds[world].chaos = 0
					fixture.data.prototypes["p1"] = {"recipe_id": "padded_chair", "material_ids": ["moonwood", "rune_nails", "fairy_silk"] if world == "real" else ["oak", "stainless_nails", "velvet"], "quality": 30, "created_order": 1, "analyzed": false}
					fixture.data.next_prototype_id = 2
					fixture.data.worlds[world].display[0] = {"prototype_id": "p1", "price_minor": 4000}
				for seed in range(1000):
					fixture.data.event_seed = seed
					if ChaosRules.prepare_day(fixture, world).event_id == event_id:
						break
				_check(saves.save_game(fixture).is_empty(), "Save " + event_id + " UI fixture")
				app.call("_show_main_menu")
				await _settle()
				await _press("ContinueButton")
				await _enter(world, "library" if event_id == "concern" else "shop")
				await _press("EndRoundButton")
				_check(session.event_id == event_id and _texts().contains(ChaosRules.EVENTS[event_id].title), "Correct visible event " + world + event_id)
				_check(not _texts().to_lower().contains("chaos") and not _texts().contains("80"), "Risk and world chaos remain hidden")
				var label := "chaos-%s-%s-%d" % [world, event_id, window_size.x]
				_layout(label)
				await _capture(label)
				if event_id == "quiet":
					_check(session.phase == GameSession.Phase.SUMMARY and _button("FinishEventButton") == null, "Quiet event is part of the report")
				else:
					_check(session.phase == GameSession.Phase.EVENT and root.gui_get_focus_owner() == _button("FinishEventButton"), "Event keyboard focus")
					await _key(KEY_ENTER)
				_check(session.phase == GameSession.Phase.SUMMARY and _texts().contains(ChaosRules.EVENTS[event_id].title), "Event preserved in daily report")
				_check(root.gui_get_focus_owner() == _button("NextRoundButton"), "Report keyboard focus")
				_layout(label + "-summary")
				if world == "real" and event_id == "inspection" and window_size.x == 960:
					await _capture("chaos-report-minimum")
				await _press("NextRoundButton")


func _dumping_flow() -> void:
	for window_size in [Vector2i(960, 540), Vector2i(1280, 720)]:
		root.mode = Window.MODE_WINDOWED
		root.size = window_size
		await create_timer(0.2).timeout
		for world in GameState.WORLDS:
			var wood := "oak" if world == "real" else "spruce"
			var nails := "real_iron_nails" if world == "real" else "fantasy_iron_nails"
			var fixture := GameState.new()
			fixture.data.prototypes["p1"] = {"recipe_id": "kitchen_chair", "material_ids": [wood, nails], "quality": 15 if world == "real" else 10, "created_order": 1, "analyzed": false}
			fixture.data.next_prototype_id = 2
			fixture.data.worlds[world].display[0] = {"prototype_id": "p1", "price_minor": 2400 if world == "real" else 1200}
			fixture.data.worlds[world].reputation = 99
			fixture.data.worlds[world].dumping_materials[wood] = 1
			fixture.data.worlds[world].dumping_materials[nails] = 1
			var save_error := saves.save_game(fixture)
			_check(save_error.is_empty(), "Save dumping UI fixture " + world + ": " + save_error)
			if not save_error.is_empty():
				return
			app.call("_show_main_menu")
			await _settle()
			await _press("ContinueButton")
			await _enter(world, "shop")
			await _press("EndRoundButton")
			_check(session.phase == GameSession.Phase.EVENT and not session.can_combine_event(), "Dumping retains the separate event")
			await _press("FinishEventButton")
			_check(_texts().contains("Andere Händler kritisieren") and _texts().contains("höhere Preise für: " + GameCatalog.name_for(wood)), "Report names affected raw materials")
			_layout("dumping-summary-" + world + str(window_size.x))
			await _capture("dumping-summary-" + world + str(window_size.x))
			await _press("NextRoundButton")
			await _enter(world, "sawmill")
			_check(_texts().contains("nur noch mit Aufschlag"), "Supplier explains response")
			_check(not _texts().contains("Reputation"), "Internal reputation remains hidden")
			var price: int = session.state.data.worlds[world].prices[wood]
			_check(price == (1100 if world == "real" else 440), "Visible supplier uses ten percent surcharge")
			_check(_texts().contains(UiHelpers.money(price, world == "fantasy") + " je Posten"), "Displayed material price matches actual charge")
			_layout("dumping-merchant-" + world + str(window_size.x))
			await _capture("dumping-merchant-" + world + str(window_size.x))
			var currency := GameCatalog.currency(world)
			var before: int = session.state.data.money[currency]
			await _press("Buy_" + wood)
			_check(session.state.data.money[currency] == before - price, "Purchase button pays exact surcharged amount")
			await _finish_day()


func _merchant_conversations() -> void:
	for window_size in [Vector2i(960, 540), Vector2i(1280, 720)]:
		root.size = window_size
		await create_timer(0.2).timeout
		for world in GameState.WORLDS:
			for merchant in ["smith", "sawmill", "tailor"]:
				var fixture := GameState.new()
				fixture.data.worlds[world].chaos = 80
				fixture.data.worlds[world].recovery_days = 1
				_check(saves.save_game(fixture).is_empty(), "Save conversation fixture")
				app.call("_show_main_menu")
				await _settle()
				await _press("ContinueButton")
				await _enter(world, merchant)
				var before := session.state.data.duplicate(true)
				var dialogue := app.find_child("MerchantDialogueText", true, false) as Label
				_check(not dialogue.is_visible_in_tree(), "Conversation starts closed")
				_check(app.find_child("MerchantPortrait", true, false) is MerchantPortrait and _texts().contains(MerchantDialogue.name_for(world, merchant)), "Merchant name and portrait")
				await _press("TopicButton")
				_check(_texts().contains(MerchantDialogue.reply(session.state, world, merchant)), "Personal answer from " + world + merchant)
				_button("TalkButton").grab_focus()
				await _key(KEY_ENTER)
				_check(dialogue.is_visible_in_tree() and dialogue.text.contains("trauen sich kaum") and dialogue.text.contains("legt sich die Unruhe"), "Keyboard opens truthful conversation " + world + merchant)
				_check(not dialogue.text.contains("80") and not dialogue.text.contains("Chaos"), "Dialogue keeps internal values hidden")
				_check(session.state.data == before and session.phase == GameSession.Phase.VISIT, "Talking uses no extra day or resources")
				_layout("dialogue-" + world + merchant + str(window_size.x))
				if merchant == "smith":
					await _capture("dialogue-" + world + str(window_size.x))
				await _finish_day()


func _texts() -> String:
	var text := ""
	for node in app.find_children("*", "Label", true, false):
		if node.is_visible_in_tree():
			text += node.text + "\n"
	return text


func _enter(world: String, place: String) -> void:
	await _press("RealWorldButton" if world == "real" else "FantasyWorldButton")
	await _press("Map_" + place)
	await _press("EnterButton")


func _show_daily_report(show_details: bool = false) -> void:
	await _press("EndRoundButton")
	var combined := session.phase == GameSession.Phase.SUMMARY
	if not combined:
		_check(session.phase == GameSession.Phase.EVENT and not session.can_combine_event(), "Only special events need confirmation")
		await _press("FinishEventButton")
	_check(session.phase == GameSession.Phase.SUMMARY and root.gui_get_focus_owner() == _button("NextRoundButton"), "Saved report focuses next round")
	if show_details and combined:
		await _press("ToggleDetailsButton")


func _finish_day() -> void:
	await _show_daily_report()
	await _press("NextRoundButton")


func _set_text(node_name: String, text: String) -> void:
	var edit := app.find_child(node_name, true, false) as LineEdit
	edit.grab_focus()
	await _settle()
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_A
		event.ctrl_pressed = true
		event.pressed = pressed
		root.push_input(event, true)
	for character in text:
		for pressed in [true, false]:
			var event := InputEventKey.new()
			event.keycode = character.unicode_at(0)
			event.unicode = character.unicode_at(0)
			event.pressed = pressed
			root.push_input(event, true)
	await _settle()


func _free_game() -> void:
	# Reproduce the original 100 €/100 S example with an empty warehouse.
	_check(saves.save_game(GameState.new()).is_empty(), "Save free play fixture")
	app.call("_show_main_menu")
	await _settle()
	await _press("ContinueButton")
	_check(_texts().contains("Freies Spiel"), "Free play status")


func _material_sale_flow() -> void:
	for world in GameState.WORLDS:
		var fantasy: bool = world == "fantasy"
		var wood := "spruce" if fantasy else "pine"
		var currency := GameCatalog.currency(world)
		var unit := 200 if fantasy else 250
		root.size = Vector2i(1280, 720) if fantasy else Vector2i(960, 540)
		await create_timer(0.2).timeout
		await _free_game()
		await _enter(world, "sawmill")
		_check(_button("Sell_" + wood) == null, "No sale option for empty stock " + world)
		(app.find_child("Quantity_" + wood, true, false) as SpinBox).value = 3
		await _press("Buy_" + wood)
		var quantity := app.find_child("Quantity_" + wood, true, false) as SpinBox
		quantity.value = 4
		_check(_button("Sell_" + wood).disabled and not _button("Buy_" + wood).disabled, "Insufficient stock only disables selling " + world)
		await _press("Sell_" + wood)
		_check(session.state.data.inventory.materials[wood] == 3 and _texts().contains("höchstens 3 Posten"), "Cannot sell too many " + world)
		quantity = app.find_child("Quantity_" + wood, true, false) as SpinBox
		quantity.value = 2
		await _settle()
		var preview := app.find_child("ResaleTotal_" + wood, true, false) as Label
		_check(not _button("Sell_" + wood).disabled and preview.text.contains(UiHelpers.money(unit * 2, fantasy)) and _texts().contains("50 % des Basispreises"), "Quantity previews correct resale credit " + world)
		_layout("resale-" + world)
		await _capture("resale-" + world)
		await _press("Sell_" + wood)
		_check(session.state.data.inventory.materials[wood] == 1 and session.state.data.money[currency] == 10000 - unit * 4, "Partial sale credits the source currency " + world)
		(app.find_child("Quantity_" + wood, true, false) as SpinBox).value = 1
		_button("Sell_" + wood).grab_focus()
		await _key(KEY_ENTER)
		_check(not session.state.data.inventory.materials.has(wood) and _button("Sell_" + wood) == null, "Keyboard sale removes final post and sale option " + world)
		await _show_daily_report(true)
		_check(_texts().contains("Rohstoffverkauf · 2 × " + GameCatalog.name_for(wood) + " · +" + UiHelpers.money(2 * unit, fantasy)), "Sale shown as credit " + world)
		_check(_texts().contains("Einkauf · 3 × " + GameCatalog.name_for(wood) + " · −" + UiHelpers.money(6 * unit, fantasy)), "Purchase shown as expense " + world)
		_check(_texts().contains("−" + UiHelpers.money(3 * unit, fantasy)) and saves.load_game().state.data.money[currency] == 10000 - 3 * unit, "Net daily change includes sales and purchases " + world)
		_layout("resale-report-" + world)
		await _capture("resale-report-" + world)
		await _press("BackButton")
	root.size = Vector2i(960, 540)
	await create_timer(0.2).timeout


func _price_hint() -> Label:
	return app.find_child("OfferPriceHint_0", true, false) as Label


func _trade_flow() -> void:
	await _free_game()
	await _enter("real", "sawmill")
	var scroll := app.find_child("TradeScroll", true, false) as ScrollContainer
	scroll.grab_focus()
	await _key(KEY_DOWN)
	_check(scroll.scroll_vertical > 0, "Keyboard can scroll merchant information")
	scroll.scroll_vertical = 0
	await _capture("merchant-minimum")
	await _press("Buy_oak")
	_check(session.state.data.money.eur_cent == 9000 and session.state.data.inventory.materials.oak == 1, "UI material purchase")
	_check(root.gui_get_focus_owner() == _button("Buy_oak"), "Purchase retains useful focus")
	var quantity := app.find_child("Quantity_oak", true, false) as SpinBox
	quantity.value = 100
	await _press("Buy_oak")
	_check(_texts().contains("fehlen") and session.state.data.money.eur_cent == 9000, "UI purchase error is clear and atomic")
	_check((app.find_child("Quantity_oak", true, false) as SpinBox).value == 100, "Quantity survives failed purchase")
	await _finish_day()
	await _enter("fantasy", "smith")
	await _press("Buy_magic_nails")
	await _finish_day()
	await _enter("fantasy", "shop")
	_check(root.gui_get_focus_owner() == _button("Tab_Herstellen"), "Shop without prototypes starts on crafting")
	_check(not _button("CraftButton").disabled, "Materials enable crafting")
	await _capture("craft-ready-minimum")
	_check((app.find_child("CraftPreview", true, false) as FurnitureArt).prototype.material_ids == ["oak", "magic_nails"], "Craft preview uses selected materials")
	await _press("CraftButton")
	_check(app.find_child("CraftEffect", true, false) is ShopEffect, "Crafting confirmation is animated")
	_check(session.state.data.inventory.prototype_ids.size() == 1 and session.state.data.inventory.materials.is_empty(), "UI craft consumes materials")
	await _press("Tab_Lager")
	_check(_texts().contains("p000001") and not _texts().contains("Wert:"), "Warehouse shows unique exemplar without hidden value")
	await _press("Tab_Auslage")
	await _set_text("SlotPrice_0", "1,234")
	await _press("Exhibit_0")
	_check(session.state.data.worlds.fantasy.display[0] == null, "Invalid price rejected")
	_check((app.find_child("SlotPrice_0", true, false) as LineEdit).text == "1,234", "Invalid price input preserved")
	await _set_text("SlotPrice_0", "40")
	await _press("Exhibit_0")
	_check(session.state.data.worlds.fantasy.display[0].price_minor == 4000, "UI exhibit at 40 S")
	_check(_button("WorkshopSlot_0").has_focus(), "Exhibiting returns to the chosen place")
	_check(not _texts().contains("Nachfrage: 6") and not _texts().contains("Qualität"), "No numerical quality or demand preview")
	await _capture("display-minimum")
	await _press("WorkshopSlot_1")
	_check(_button("BuildForSlot_1").has_focus(), "Empty warehouse offers crafting at a free place")
	await _press("BuildForSlot_1")
	_check(_button("Tab_Herstellen").has_focus(), "Workshop links to crafting")
	await _press("Tab_Auslage")
	await _set_text("OfferPrice_0", "40.0")
	_check(not _price_hint().visible, "Equivalent price spelling is not an edit")
	await _set_text("OfferPrice_0", "1,234")
	_check(_price_hint().visible and _price_hint().text.contains("Ungültige Eingabe") and _price_hint().text.contains("40 S · 00 Pf"), "Invalid draft keeps actual price visible")
	await _set_text("OfferPrice_0", "1,50")
	_check(_price_hint().visible and _price_hint().text.contains("40 S · 00 Pf pro Stück"), "Valid draft shows current price")
	_layout("price-hint")
	await _capture("price-hint")
	await _press("Tab_Markt")
	_check(_texts().contains("Alltagsmöbel") and _texts().contains("Feine Möbel"), "Competition visible")
	await _capture("market-minimum")
	await _press("Tab_Auslage")
	_check(_price_hint().visible and (app.find_child("OfferPrice_0", true, false) as LineEdit).text == "1,50", "Tab change retains unconfirmed draft and current price")
	await _show_daily_report(true)
	_check(app.find_child("SaleEffect", true, false) is ShopEffect and _texts().contains("5 Stück verkauft"), "Sale overview confirms the actual quantity")
	_check(session.state.data.money == {"eur_cent": 4000, "fantasy_pfennig": 24000}, "UI full example exact balances")
	_check(_texts().contains("Stückpreis 40 S · 00 Pf") and session.state.data.last_summary.dumping.offers.is_empty(), "Unconfirmed price changes neither report nor dumping assessment")
	_check(_texts().contains("−50,00 €") and _texts().contains("+150 S · 00 Pf"), "Daily balance shows each currency separately")
	_check(_texts().contains("Nachfrage: 6") and _texts().contains("5 zusätzliche"), "Report separates demand and actual sales")
	await create_timer(1.05).timeout
	await _capture("trade-report-minimum")
	await _press("LedgerButton")
	_check(_texts().contains("−60,00 €") and _texts().contains("+140 S · 00 Pf"), "Ledger includes purchases and cross-world production")
	await _capture("trade-ledger")
	await _press("CloseReading")
	await _press("NextRoundButton")
	await _enter("fantasy", "library")
	await _press("LearnAnalysis")
	_check(_button("LearnCarpentry").disabled and session.learned_today, "UI analysis consumes learning")
	await _press("Recipe_padded_chair")
	_check("padded_chair" in session.state.data.recipes and _button("Recipe_padded_chair").disabled, "UI recipe purchase after learning")
	await _capture("library-minimum")
	await _finish_day()
	await _enter("fantasy", "shop")
	_check(root.gui_get_focus_owner() == _button("Tab_Auslage"), "Returning to a stocked shop focuses the display")
	await _press("Analyze_p000001")
	_check(_texts().contains("50,00 €") and _texts().contains("0,4000 Goldmark"), "UI analysis reveals both values")
	_check(not _texts().contains("Qualität"), "Analysis never reveals quality number")
	await _capture("analysis-minimum")
	await _press("Withdraw_0")
	_check(session.state.data.worlds.fantasy.display[0] == null and session.state.data.inventory.prototype_ids.size() == 1, "UI withdrawal through warehouse")
	# Discard must restore both the location and analysis state of the saved exemplar.
	await _key(KEY_ESCAPE)
	await _press("DialogCancel")
	_check(session.state.data.worlds.fantasy.display[0] == null, "Cancel discard keeps withdrawal")
	await _press("BackButton")
	await _press("DialogAccept")
	await _press("ContinueButton")
	_check(session.state.data.worlds.fantasy.display[0] != null and not session.state.data.prototypes.p000001.analyzed, "Discard restores display and unperformed analysis")
	# Each new functional view at start size, minimum and maximized, with keyboard scrolling.
	for window_size in [Vector2i(960, 540), Vector2i(1280, 720), Vector2i.ZERO]:
		var label := await _resize(window_size)
		await _enter("fantasy", "shop")
		for tab in ["Herstellen", "Lager", "Auslage", "Markt"]:
			await _press("Tab_" + tab)
			_layout(tab + label)
			await _capture(tab + label)
			await _key(KEY_TAB)
			_check(root.gui_get_focus_owner() != null, "Keyboard focus in " + tab + label)
		await _press("BackButton")
		await _press("DialogAccept")
		await _press("ContinueButton")
		for place in ["sawmill", "smith", "tailor", "library"]:
			await _enter("real", place)
			_layout(place + label)
			await _capture(place + label)
			await _press("BackButton")
			await _press("DialogAccept")
			await _press("ContinueButton")
	await _press("BackButton")

func _magic_flow() -> void:
	await _resize(Vector2i(1280, 720))
	var fixture := InheritanceRules.start("normal")
	fixture.data.inheritance.letter_read = true
	fixture.data.event_seed = 106
	_check(saves.save_game(fixture).is_empty(), "Save before the first lesson")
	app.call("_show_main_menu")
	await _settle()
	await _press("ContinueButton")
	await _enter("real", "shop")
	await _press("Tab_Werkbank")
	await _press("BenchMagic")
	_check(_texts().contains("Fantasybibliothek") and _button("MagicPreview_0") == null, "Unknown skill points to the library")
	await _press("CloseReading")
	await _finish_day()
	await _enter("fantasy", "library")
	_layout("Enchantment lesson")
	await _press("LearnEnchant")
	_check(_button("LearnCarpentry").disabled and _button("LearnRepair").disabled and session.state.data.skills.enchant == 1, "Learning consumes one lesson")
	await _finish_day()
	for world in GameState.WORLDS:
		for i in 2:
			var id: String = EnchantmentRules.IDS[world][i]
			await _enter(world, "shop")
			if i:
				await _press("OpenReunion")
				_check(app.find_child("MagicReunion", true, false) != null, "Meet again in the shop " + world)
				_layout("Magic reunion " + world)
				await _capture("reunion-" + world)
				await _press("CloseReading")
			await _press("Tab_Werkbank")
			_layout("Workbench tabs " + id)
			await _press("BenchMagic")
			await _press("Magic_" + id)
			var before := session.state.data.duplicate(true)
			await _press("MagicPreview_0")
			var art := app.find_child("SpellArt", true, false) as SpellArt
			_check(art != null and art.variant == 0 and art.piece == id, "Correct preview " + id)
			await _press("MagicBefore")
			_check(art.variant == -1 and _button("MagicSound").disabled, "Before view " + id)
			await _press("MagicAfter")
			await _press("MagicSound")
			_check(art.variant == 0 and art._player.stream is AudioStreamWAV and art._player.stream.get_length() > 1.0, "Synthesized preview " + id)
			await _press("MagicCancel")
			_check(session.state.data == before and not _button("MagicConfirm"), "Cancel does not affect save " + id)
			await _press("MagicPreview_1")
			await create_timer(0.35).timeout
			_layout("Spell preview " + id)
			await _capture("preview-" + id)
			root.set_meta("reduced_motion", true)
			await _settle()
			var paused := art._time
			await _settle()
			_check(art._still and art._time == paused, "Motion preference applies live " + id)
			await _resize(Vector2i(960, 540))
			_layout("Compact preview " + id)
			await _capture("compact-" + id)
			await _press("MagicConfirm")
			_check(session.state.data.magic.jobs.has(id) and session.state.data.inventory == before.inventory and session.state.data.money == before.money, "Uses donated material once " + id)
			_check(app.find_child("MagicResult", true, false) != null and _button("MagicConfirm") == null, "Showing completed piece " + id)
			_layout("Completed " + id)
			await _press("Magic_" + EnchantmentRules.IDS[world][1 - i])
			_check(_button("MagicPreview_1") == null, "One cast at a time " + id)
			await _key(KEY_ESCAPE)
			await _resize(Vector2i(1280, 720))
			root.remove_meta("reduced_motion")
			await _show_daily_report()
			_check(session.state.data.journal.pages.has("enchanted_" + id), "Magic page " + id)
			if i:
				_check(app.find_child("MagicFollowup", true, false) != null, "Report includes the reunion " + id)
			await _press("NextRoundButton")
	var args := OS.get_cmdline_user_args()
	var pos := args.find("--ferns")
	if pos >= 0:
		for i in 2:
			var loaded := saves.read_file(args[pos + 1 + i])
			_check(loaded.state != null and saves.save_game(loaded.state).is_empty(), "Fern demo ready")
			app.call("_show_main_menu")
			await _settle()
			await _press("ContinueButton")
			await _enter("real" if i == 0 else "fantasy", "shop")
			await _press("OpenFern")
			_layout("Fern at workbench")
			await _capture("fern-" + str(i))
			await _press("TouchFern" if i == 0 else "FernWelcome")
			_check(_button("TouchFern") == null and _button("FernWelcome") == null and _button("FernCall") == null, "Unique choice")
			await _capture("fern-done-" + str(i))
			await _press("CloseReading")
			await _show_daily_report()
			await _press("ReadNewPages")
			await _press("Page_fern_touch" if i == 0 else "Page_fern_answer")
			_layout("Fern in the book")
			await _capture("fern-page-" + str(i))
			await _press("CloseReading")
			await _press("NextRoundButton")


func _year_flow() -> void:
	await _resize(Vector2i(1280, 720))
	for world in GameState.WORLDS:
		var fixture := InheritanceRules.start("normal")
		fixture.data.inheritance.letter_read = true
		fixture.data.event_seed = 106
		fixture.data.worlds[world].day = YearEvents.DAYS[world][0]
		fixture.data.inventory.materials = {"pine": 1}
		_check(saves.save_game(fixture).is_empty(), "Prepare annual story " + world)
		app.call("_show_main_menu")
		await _settle()
		await _press("ContinueButton")
		_layout("Year at world selection " + world)
		_check(app.find_child("YearNotice_" + world, true, false) != null, "Project shown in the right world")
		await _press("CalendarButton")
		_check(app.find_child("YearDate_" + world, true, false) != null, "Dates in calendar")
		await _press("OpenYear")
		var id: String = YearEvents.IDS[world][0]
		_check(_texts().contains(YearEvents.EVENTS[id].title) and _button("YearStart_0") == null, "Preview only at world selection")
		for i in 4:
			await _press("YearDate_%d" % i)
			var key: String = YearEvents.IDS[world][i]
			var picture := app.find_child("YearPicture", true, false) as TextureRect
			_check(picture != null and picture.texture.resource_path == YearEvents.image_path(world, i) and _texts().contains(YearEvents.EVENTS[key].title), "Date opens correct story " + key)
			_layout("Year preview " + key)
			await _capture("year-" + key)
		await _key(KEY_ESCAPE)
		await _enter(world, "shop")
		_layout("Year inside shop")
		await _press("YearButton")
		await _press("YearTab_" + InheritanceRules.other(world))
		_check(_button("YearStart_0") == null, "Cannot act in the other world")
		await _press("YearTab_" + world)
		_layout("Year actions " + world)
		await _capture("year-" + id + "-choice")
		var path := 0 if world == "real" else 1
		await _press("YearStart_%d" % path)
		_check(_texts().contains("Zugesagt!") and _button("YearWork") == null, "Cannot finish on the same day")
		await _press("CloseReading")
		await _show_daily_report()
		await _press("YearOutcome")
		_check(_button("YearWork") == null, "Daily report only shows a preview")
		await _press("CloseReading")
		await _press("NextRoundButton")
		await _enter(world, "sawmill")
		await _press("YearButton")
		_layout("Year help " + world)
		await _capture("year-" + id + "-help")
		_check(_button("YearGift").disabled == (world == "fantasy"), "Material needed for donation only")
		await _press("YearGift" if world == "real" else "YearWork")
		var record: Dictionary = session.state.data.year[world][id]
		_check(_texts().contains(YearEvents.outcome(id, record)) and record.finish > 0, "Outcome of completed story visible")
		await _press("CloseReading")
		await _show_daily_report()
		_check(session.state.data.last_summary.highlight.stage == "finish", "Report contains project result")
		if world == "real":
			await _press("ReadNewPages")
			_layout("Clue from town hall")
			await _capture("year-clue")
			await _press("CloseReading")
		await _press("NextRoundButton")
	var old := GameState.new()
	old.data.worlds.real.day = 50
	_check(saves.save_game(old).is_empty(), "Save after end of event")
	app.call("_show_main_menu")
	await _settle()
	await _press("ContinueButton")
	await _enter("real", "shop")
	await _press("ReadArchive")
	_check(_button("ReadArchive") == null, "Archive can only be collected once")
	await _finish_day()
	_check(session.state.data.journal.pages.has("archive_0") and session.state.data.year.real.is_empty(), "Missed story recovered without bonus")


func _bench_flow() -> void:
	await _resize(Vector2i(1280, 720))
	var fixture := InheritanceRules.start("normal")
	fixture.data.inheritance.letter_read = true
	fixture.data.event_seed = 106
	fixture.data.worlds.real.day = 7
	fixture.data.money.eur_cent = 17000
	fixture.data.inventory.materials = {"pine": 1, "moonwood": 1, "beech": 1, "fairy_silk": 1}
	_check(saves.save_game(fixture).is_empty(), "Prepare restoration visit")
	app.call("_show_main_menu")
	await _settle()
	await _press("ContinueButton")
	await _enter("fantasy", "library")
	await _press("LearnRepair")
	_check(_button("LearnCommunication").disabled and session.state.data.skills.repair == 1, "Repair consumes today's lesson")
	await _finish_day()
	await _enter("real", "weekly")
	await _press("VisitDealer")
	_layout("dealer")
	await _capture("dealer")
	await _press("BuyFind")
	_check(_button("BuyFind") == null and session.state.data.restoration.finds.size() == 1, "One dealer purchase")
	await _finish_day()
	await _enter("real", "shop")
	await _press("Tab_Werkbank")
	_layout("bench before")
	await _capture("bench-before")
	await _press("TouchPiece")
	_layout("bench clues")
	await _capture("bench-clues")
	await _press("Repair_0")
	await create_timer(0.31).timeout
	await _capture("bench-restoring")
	_check(session.state.data.restoration.jobs.oskar.route == 0, "Original finish")
	await _press("CompareRepair")
	await _press("CompareRepair")
	await _press("NextPiece")
	await _press("InspectPiece")
	_check(_button("Repair_1").disabled, "One repair per visit")
	await _finish_day()
	await _press("BackButton")
	await _press("ContinueButton")
	await _enter("real", "shop")
	await _press("Tab_Werkbank")
	await _press("Bench_Fundstücke")
	await _press("InspectPiece")
	await _resize(Vector2i(960, 540))
	_layout("repair find")
	await _press("Repair_1")
	await create_timer(1.7).timeout
	await _capture("bench-after")
	await _press("DecorateFind")
	await _press("Place_0")
	await _press("SeeDecoration")
	_check(app.find_child("Decoration_0", true, false) != null, "Visible decoration")
	_layout("with decoration")
	await _capture("decoration")
	await _press("Tab_Werkbank")
	await _press("Bench_Dekoration")
	await _press("Store_0")
	await _finish_day()
	await _press("BackButton")
	await _resize(Vector2i(1280, 720))
	var path := OS.get_cmdline_user_args()
	if not "--door" in path:
		return
	var demo: GameState = saves.read_file(path[path.find("--door") + 1]).state
	demo.data.restoration.jobs.erase("door")
	_check(saves.save_game(demo).is_empty(), "Lumi fixture")
	app.call("_show_main_menu")
	await _settle()
	await _press("ContinueButton")
	await _enter("fantasy", "shop")
	await _press("Tab_Werkbank")
	await _capture("knock")
	for knock in 3:
		await _press("TouchPiece")
	_layout("door options")
	await _capture("door")
	await _press("Repair_1")
	await _finish_day()
	await _press("JournalButton")
	await _press("Page_restored_door")
	_layout("first meeting")
	await _capture("memory")
	await _press("CloseReading")
	await _press("BackButton")


func _spirits_flow() -> void:
	await _resize(Vector2i(1280, 720))
	var fixture := InheritanceRules.start("normal")
	fixture.data.inheritance.letter_read = true
	fixture.data.event_seed = 106
	fixture.data.recipes.append("padded_chair")
	fixture.data.inventory.materials = {"moonwood": 1, "rune_nails": 1, "velvet": 1}
	_check(saves.save_game(fixture).is_empty(), "Prepare language lesson")
	app.call("_show_main_menu")
	await _settle()
	await _press("ContinueButton")
	await _enter("fantasy", "library")
	_layout("language")
	await _capture("communication")
	await _press("LearnCommunication")
	_check(_button("LearnCarpentry").disabled and _button("LearnAnalysis").disabled and session.state.data.skills.communication == 1, "Communication consumes one lesson")
	await _finish_day()
	await _press("CalendarButton")
	_check(_texts().contains("Fenja") and _texts().contains("Lumi"), "Calendar lists language guests")
	await _press("CloseReading")
	await _enter("fantasy", "shop")
	await _press("SpiritVisitor")
	_check(_button("Tab_Guests").has_focus(), "Figure opens keyboard-accessible guest tab")
	_layout("fenja")
	await _capture("fenja")
	await _press("SpiritChoice_share")
	await _set_text("CustomPrice_fenja", "117,50")
	_layout("offer")
	await _capture("offer")
	await _press("CustomOffer_fenja")
	_check(CustomOrders.next_due(session.state) == 5, "Three days from today's visit")
	await _press("CustomCraft_fenja")
	_check((_button("CraftRecipe") as OptionButton).get_selected_metadata() == "padded_chair" and (_button("Material_fabric") as OptionButton).get_selected_metadata() == "velvet", "Commission opens requested recipe and fabric")
	await _press("CraftButton")
	await _press("Tab_Guests")
	await _resize(Vector2i(960, 540))
	_layout("small custom delivery")
	await _capture("delivery")
	await _press("CustomDeliver_fenja")
	_check(session.state.data.money.fantasy_pfennig == 11750 and CustomOrders.next_due(session.state) == 0, "Paid as agreed")
	await _show_daily_report(true)
	_check(app.find_child("SpiritOutcome", true, false) != null and app.find_child("CustomOutcome", true, false) != null, "Guest and delivery both recorded")
	await _capture("custom-report")
	await _press("NextRoundButton")
	await _press("BackButton")
	await _press("ContinueButton")
	_check(session.state.data.money.fantasy_pfennig == 11750 and not session.state.data.worlds.fantasy.custom.fenja.delivery.is_empty(), "Custom delivery persists")
	await _press("BackButton")
	await _resize(Vector2i(1280, 720))
	for id in SpiritGuests.IDS:
		var day: int = {"fenja": 2, "borin": 103, "aelira": 261, "lumi": 306}[id]
		var scene := fixture.copy()
		var local: Dictionary = scene.data.worlds.fantasy
		local.day = day
		scene.data.skills.communication = 0 if id == "fenja" else 1
		scene.data.inventory.prototype_ids.erase("p000002")
		local.display[0] = {"prototype_id": "p000002", "price_minor": 1500}
		_check(saves.save_game(scene).is_empty(), "Prepare " + id)
		app.call("_show_main_menu")
		await _settle()
		await _press("ContinueButton")
		await _press("QuickShop_fantasy")
		var air := app.find_child("WorkshopAir", true, false) as WorkshopAir
		_check(air != null and air.weather == {"aelira": "rain", "lumi": "snow"}.get(id, ""), "Local weather " + id)
		_check((_button("SpiritVisitor") as ShopVisitor).spirit_id == id, "Season visitor " + id)
		await create_timer(0.9).timeout
		_layout("visit " + id)
		await _capture("shop-" + id)
		await _press("GreetSpirit")
		if id == "fenja":
			_check(not _button("SpiritChoice_ask") and _texts().contains("Fantasybibliothek"), "Language fragments before lesson")
		else:
			_check(_button("SpiritChoice_ask") != null, "Conversation available for " + id)
		_layout("story " + id)
		await _capture("talk-" + id)
		await _finish_day()
		await _press("BackButton")


func _festival_flow() -> void:
	await _resize(Vector2i(1280, 720))
	var fixture := InheritanceRules.start("impossible")
	fixture.data.inheritance.letter_read = true
	fixture.data.event_seed = 106
	fixture.data.worlds.real.day = 27
	fixture.data.worlds.fantasy.day = 14
	fixture.data.inventory.materials = {"beech": 2, "mithril": 2}
	fixture.data.skills.carpentry = 10
	_check(saves.save_game(fixture).is_empty(), "Prepare the spring festival")
	app.call("_show_main_menu")
	await _settle()
	await _press("ContinueButton")
	await _press("CalendarButton")
	_check(_texts().contains("Frühlingsmesse") and _texts().contains("Kirschblütenfest"), "Calendar announces fairs 14 days ahead")
	_layout("fair calendar")
	await _capture("festival-calendar")
	await _press("CloseReading")
	await _enter("real", "shop")
	await _press("Tab_Herstellen")
	await _press("CraftButton")
	_check(session.state.data.prototypes.has("p000003"), "Build exhibit")
	await _finish_day()
	await _enter("real", "weekly")
	await _press("Tab_Stadtfest")
	_layout("festival selection")
	await _capture("festival")
	await _press("FestivalSubmit")
	_check(app.find_child("FestivalResult", true, false) != null and session.state.data.recipes.has("desk"), "Winner gets first plan")
	_layout("jury")
	await _capture("jury")
	await _show_daily_report()
	_check(app.find_child("FestivalOutcome", true, false) != null, "Prize on market report")
	await _press("NextRoundButton")
	await _press("BackButton")
	await _press("ContinueButton")
	await _enter("real", "shop")
	await _press("Tab_Auslage")
	_check(app.find_child("PrizeCup", true, false) != null, "Trophy is displayed after load")
	await _capture("prize")
	await _press("Tab_Andenken")
	await _press("Trophy_28")
	await _press("Tab_Auslage")
	_check(app.find_child("PrizeCup", true, false) == null, "Trophy put away")
	await _press("Tab_Andenken")
	await _press("Trophy_28")
	await _finish_day()
	await _press("BackButton")
	for id in ["real", "fantasy"]:
		for index in 4:
			var sample := InheritanceRules.start("normal")
			sample.data.inheritance.letter_read = true
			sample.data.worlds[id].day = FestivalRules.DAYS[index]
			sample.data.money = {"eur_cent": 100000, "fantasy_pfennig": 100000}
			_check(saves.save_game(sample).is_empty(), "Festival sample " + id + str(index))
			app.call("_show_main_menu")
			await _settle()
			await _press("ContinueButton")
			await _enter(id, "weekly")
			await _press("OpenFestival")
			var frame := app.find_child("FestivalArt", true, false) as TextureRect
			_check(frame.texture.resource_path == FestivalRules.banner(id, index), "Correct artwork " + id + str(index))
			_layout("festival " + id + str(index))
			await _capture("fest-" + id + str(index))
			if index == 3:
				_check(session.rent_stall(), "Rent during the festival")
				await _settle()
				await _press("Tab_Stadtfest")
				_layout("festival plus pending order " + id)
			await _press("BackButton")
			await _press("DialogAccept")


func _lantern_flow() -> void:
	for id in ["amber", "stainless_nails", "star_crystal", "fairy_silk"]:
		session.state.data.inventory.materials[id] = 1
	for step in ["starlight", "clockwork", "lantern"]:
		var world := "real" if step == "clockwork" else "fantasy"
		await _enter(world, "shop")
		await _press("Tab_Andenken")
		_layout("lantern-" + step)
		if step == "clockwork":
			await _capture("lantern-task")
		await _press("Lantern_" + step)
		await _press("Tab_Auslage")
		if step == "lantern":
			_check(app.find_child("SwallowLight", true, false) != null, "Lantern hangs in shop")
			await _capture("lantern")
		_check(not session.lantern_step(step), "No double action " + step)
		await _finish_day()
		await _press("BackButton")
		await _press("ContinueButton")
		_check(session.state.data.journal.pages.has(step), "Saved " + step)
	await _press("JournalButton")
	_check(_texts().contains("Ein Licht für den Heimweg"), "New memory at end of quest")
	await _capture("lantern-page")
	await _press("CloseReading")
	await _enter("fantasy", "library")
	await _press("LearnCommunication")
	await _finish_day()
	while SpiritGuests.visitor(session.state.data.worlds.fantasy.day) != "lumi":
		await _enter("fantasy", "library")
		await _finish_day()
	await _enter("fantasy", "shop")
	await _press("Tab_Auslage")
	_check(app.find_child("WorkshopAir", true, false).memory, "Lumi's return lights the shop")
	await _capture("first-light")
	await _press("GreetSpirit")
	_layout("Lumi memory")
	await _capture("first-visitor")
	await _press("SpiritChoice_remember")
	await _finish_day()
	await _press("JournalButton")
	_check(_texts().contains("Der erste Besucher"), "Childhood memory in journal")
	await _capture("childhood")
	await _press("CloseReading")


func _journal_flow() -> void:
	await _resize(Vector2i(1280, 720))
	var fixture := InheritanceRules.start("normal")
	fixture.data.inheritance.letter_read = true
	fixture.data.event_seed = 106
	fixture.data.money = {"eur_cent": 37000, "fantasy_pfennig": 41800}
	fixture.data.skills.analysis = 1
	fixture.data.recipes.append("wooden_chest")
	for id in ["real", "fantasy"]:
		var magic: bool = id == "fantasy"
		var key := "p000002" if magic else "p000001"
		var piece: Dictionary = fixture.data.prototypes[key]
		piece.material_ids = ["spruce", "stainless_nails"] if magic else ["oak", "magic_nails"]
		piece.recipe_id = "wooden_chest" if magic else "kitchen_chair"
		piece.analyzed = true
		piece.quality = TradeRules.quality(piece.material_ids, 1)
		fixture.data.inventory.prototype_ids.erase(key)
		fixture.data.worlds[id].display[0] = {"prototype_id": key, "price_minor": 99000 if magic else 5600}
		fixture.data.worlds[id].day = 18
	_check(saves.save_game(fixture).is_empty(), "Prepare both story scenes")
	app.call("_show_main_menu")
	await _settle()
	await _press("ContinueButton")
	await _press("JournalButton")
	_check(_texts().contains("Leere Seiten"), "No invented early history")
	await _press("Journal_Warenanalyse")
	_check(_texts().contains("Noch kein Angebot"), "No invented price history")
	await _press("CloseReading")
	for id in ["real", "fantasy"]:
		var key := "p000002" if id == "fantasy" else "p000001"
		await _press("QuickShop_" + id)
		_layout("journal-encounter-" + id)
		await _capture("story-" + id)
		await _press("StoryChoice_show" if id == "real" else "StoryChoice_evade")
		_check(_button("StoryChoice_show") == null and app.find_child("StoryText", true, false) != null, "Choice consumed " + id)
		await _show_daily_report()
		await _press("ReadNewPages")
		_layout("journal-answer-" + id)
		await _capture("answer-" + id)
		await _press("CloseReading")
		await _press("NextRoundButton")
		await _press("BackButton")
		await _press("ContinueButton")
		await _press("QuickShop_" + id)
		_check(app.find_child("StoryText", true, false) != null and not _button("StoryChoice_show"), "Return after reload " + id)
		await _press("JournalItem_" + key)
		_check(app.find_child("JournalOffer_" + id + "_0", true, false) != null, "Selected analysis " + id)
		if id == "fantasy":
			_check(_texts().contains("0 verkauft"), "Analysis includes unsuccessful offers")
		_layout("book-values-" + id)
		await _capture("book-values-" + id)
		await _key(KEY_ESCAPE)
		await _show_daily_report()
		await _press("ReadNewPages")
		_layout("journal-followup-" + id)
		if id == "fantasy":
			_check(_texts().contains("Messingschwalbe"), "Joined both stories")
			await _capture("swallow")
			await _press("Page_sale")
			await _capture("first-coin")
			await _press("Page_oskar_return")
			await _capture("clock")
		await _press("CloseReading")
		await _press("NextRoundButton")
	await _lantern_flow()
	var end := session.state.copy()
	# Test actual transfers below using the campaign's in-progress state.
	await _press("BackButton")
	var initial := FileAccess.get_file_as_bytes(saves.path)
	var exchange := app.get("_transfer") as SaveTransfer
	exchange.preview("not json")
	await _settle()
	_check(not _button("DialogAccept") and FileAccess.get_file_as_bytes(saves.path) == initial, "Bad import preserves save")
	exchange.preview(JSON.stringify(fixture.data))
	await _settle()
	await _press("DialogCancel")
	_check(FileAccess.get_file_as_bytes(saves.path) == initial, "Cancelled import preserves save")
	var transfer_path := output_dir.path_join("export.json")
	exchange._write_copy(saves.path, JSON.stringify(fixture.data).to_utf8_buffer())
	_check(FileAccess.get_file_as_bytes(saves.path) == initial, "Export cannot overwrite active save")
	exchange._write_copy(transfer_path, JSON.stringify(fixture.data).to_utf8_buffer())
	_check(saves.read_file(transfer_path).state.data == fixture.data, "Exported JSON can be read on desktop")
	exchange.read_copy(transfer_path)
	await _settle()
	await _press("DialogAccept")
	_check(saves.load_game().state.data == fixture.data and FileAccess.get_file_as_bytes(saves.path + ".bak") == initial, "Import and backup")
	await _resize(Vector2i(960, 540))
	await _press("ContinueButton")
	await _press("QuickShop_real")
	await _press("StoryChoice_withdraw")
	_check(session.state.data.worlds.real.display[0] == null and "p000001" in session.state.data.inventory.prototype_ids, "Return to warehouse in UI")
	_layout("story-minimum")
	await _finish_day()
	await _press("BackButton")
	# Bring the two real story paths to the deadline and read the personal ending.
	end.data.worlds.real.day = 365
	end.data.money = {"eur_cent": 8000000, "fantasy_pfennig": 6000000}
	_check(saves.save_game(end).is_empty(), "Prepare journal epilogue")
	app.call("_show_main_menu")
	await _settle()
	await _press("ContinueButton")
	await _enter("real", "library")
	await _finish_day()
	session.state.data.worlds.fantasy.day = 365
	await _enter("fantasy", "library")
	await _finish_day()
	await _press("RealWorldButton")
	await _press("ReadSettlement")
	_check(_texts().contains("Nach der ersten Abrechnung"), "Partial epilogue")
	await _press("CloseReading")
	await _press("ResumeButton")
	await _press("FantasyWorldButton")
	await _press("ReadEpilogue")
	_check(_texts().contains("Die letzte Seite") and _texts().contains("Oskar") and _texts().contains("Yuna"), "Two personal endings")
	_layout("journal-epilogue")
	await _capture("book-epilogue")
	await _press("CloseReading")
	await _press("BackButton")


func _seasons_flow() -> void:
	await _resize(Vector2i(1280, 720))
	for world in GameState.WORLDS:
		var magic: bool = world == "fantasy"
		for i in 4:
			var fixture := InheritanceRules.start("normal")
			fixture.data.inheritance.letter_read = true
			var day: int = [7, 126, 223, 321][i]
			var tag: String = world + "-" + str(i)
			var local: Dictionary = fixture.data.worlds[world]
			local.day = day
			fixture.data.worlds[InheritanceRules.other(world)].day = 365 - day
			fixture.data.money = {"eur_cent": 34000, "fantasy_pfennig": 28500}
			fixture.data.inventory.materials[RivalRules.MATERIAL[world]] = 5
			if i == 0:
				if not magic:
					fixture.data.inventory.prototype_ids.erase("p000001")
					local.display[0] = {"prototype_id": "p000001", "price_minor": 2000}
				for initial in 10000:
					fixture.data.event_seed = initial
					if not RivalRules.decision(fixture, world).is_empty() and TownEvents.today(fixture, world) == "feast":
						break
			else:
				fixture.data.event_seed = 10
			if i == 2:
				var piece: Dictionary = fixture.data.prototypes.p000001
				piece.material_ids = ["pine", "rune_nails"]
				piece.quality = TradeRules.quality(piece.material_ids, 1)
				piece.analyzed = true
				fixture.data.skills.analysis = 1
				fixture.data.worlds.real.familiarity[ChaosRules.variant_key(piece)] = {"streak": 0, "reduction": ChaosRules.base_risk(piece, "real")}
			_check(saves.save_game(fixture).is_empty(), "Save " + tag)
			app.call("_show_main_menu")
			await _settle()
			await _press("ContinueButton")
			_check(_texts().contains(Seasons.name_for(day)), tag + " before entering")
			_layout("worlds-" + tag)
			if i == 3:
				await _capture("seasons-" + tag)
				await _press("CalendarButton")
				_layout("calendar-" + tag)
				_check(_texts().contains("274–365") and _texts().contains("1–91"), tag + " season strip")
				await _capture("calendar-" + tag)
				await _press("CloseReading")
			await _press("FantasyWorldButton" if magic else "RealWorldButton")
			var map := app.find_child("CityMap", true, false) as CityMap
			_check(map.day == day and map._background == CityMap.texture_for(world, day), "Painting " + tag)
			_layout("city-" + tag)
			await _capture("city-" + tag)
			if i == 0 and magic:
				await _press("Map_weekly")
			else:
				await _press("Map_shop")
			await _press("EnterButton")
			if i == 0:
				await _press("Tab_Markt")
				_check(app.find_child("RivalStory", true, false) != null, "Decision " + tag)
				_layout("request-" + world)
				await _capture("request-" + world)
				await _press("RivalChoice_fair")
				_check(app.find_child("RivalReply", true, false) != null and not _button("RivalChoice_fair"), "Answer once " + tag)
				_layout("reply-" + world)
				if magic:
					await _press("RivalTalk_0")
					_check(_button("RivalTalk_0").disabled and not session.state.data.weekly.rented, "Free conversation " + tag)
					await _capture("talk-" + world)
				await _show_daily_report()
				_check(app.find_child("RivalOutcome", true, false) != null and session.state.data.last_summary.rival.choice == "fair", "Rival report " + tag)
				await _press("NextRoundButton")
				if not magic:
					_check(app.find_child("RivalNotice_real", true, false) != null, "Day 8 promotion announced")
					await _press("QuickShop_real")
					await _press("Tab_Markt")
					_check(app.find_child("RivalPromotion", true, false) != null, "Reduced local offer")
					_layout("sale-" + tag)
					await _capture("rival-sale")
					await _finish_day()
			else:
				if i == 2:
					await _press("Tab_Lager")
					_check(app.find_child("ValueTrend", true, false) != null and _texts().contains("58,00 €") and _texts().contains("60,00 €"), "Value comparison " + tag)
					_layout("analysis-" + tag)
					await _capture("analysis-" + world)
				await _finish_day()
			await _press("BackButton")


func _guest_flow() -> void:
	for world in GameState.WORLDS:
		var magic: bool = world == "fantasy"
		await _resize(Vector2i(1280, 720) if magic else Vector2i(960, 540))
		var fixture := InheritanceRules.start("normal")
		fixture.data.inheritance.letter_read = true
		fixture.data.worlds[world].day = 7
		for value in 1000:
			if TownEvents.draw(value, world, 7) == "feast":
				fixture.data.event_seed = value
				break
		fixture.data.money = {"eur_cent": 34000, "fantasy_pfennig": 28500}
		_check(saves.save_game(fixture).is_empty(), "Save guest fixture")
		app.call("_show_main_menu")
		await _settle()
		await _press("ContinueButton")
		_check(app.find_child("News_" + world, true, false) != null, "News before entering")
		_layout("guest-worlds-" + world)
		await _press("FantasyWorldButton" if magic else "RealWorldButton")
		await _press("Map_weekly")
		_layout("guest-city-" + world)
		await _capture("guest-city-" + world)
		await _press("EnterButton")
		await _press("Tab_Mein Stand")
		await _press("RentStall")
		await _press("Order_accept")
		await _press("Tab_Mein Stand")
		await _capture("guest-stall-" + world)
		await _press("GreetRegular")
		await create_timer(0.35).timeout
		_layout("guest-stall-dialogue-" + world)
		await _capture("guest-offer-" + world)
		await _press("Regular_accept")
		await _press("CalendarButton")
		_layout("two-deadlines-" + world)
		await _capture("guest-deadlines-" + world)
		await _press("CloseReading")
		await _finish_day()
		await _enter(world, "shop")
		await create_timer(0.35).timeout
		_layout("guest-shop-" + world)
		await _capture("guest-shop-" + world)
		await _press("ShopVisitor")
		_layout("guest-delivery-" + world)
		await _press("DeliverRegular")
		await _capture("guest-thanks-" + world)
		_check(session.state.data.worlds[world].regulars.chapters[1] == 1, "First guest chapter delivered")
		await _press("Tab_Auslage")
		await _set_text("SlotPrice_0", "999")
		await _press("Exhibit_0")
		await _show_daily_report()
		_check(app.find_child("CustomerReaction", true, false) != null, "Customer reacts to overpriced chair")
		_layout("guest-report-" + world)
		await _capture("guest-report-" + world)
		await _press("NextRoundButton")
		await _press("BackButton")
		# Check all six figures with three occupied slots and both shop themes.
		await _resize(Vector2i(1280, 720))
		for date in [3, 7, 10]:
			var shop := InheritanceRules.start("normal")
			shop.data.inheritance.letter_read = true
			shop.data.worlds[world].day = date
			shop.data.money = {"eur_cent": 34000, "fantasy_pfennig": 28500}
			shop.data.recipes.append_array(["padded_chair", "wooden_chest", "side_table"])
			shop.data.prototypes = {
				"a": {"recipe_id": "padded_chair", "material_ids": ["oak", "magic_nails", "cotton"], "quality": 20, "created_order": 1, "analyzed": false},
				"b": {"recipe_id": "wooden_chest", "material_ids": ["moonwood", "rune_nails"], "quality": 20, "created_order": 2, "analyzed": false},
				"c": {"recipe_id": "side_table", "material_ids": ["spruce", "fantasy_iron_nails"], "quality": 10, "created_order": 3, "analyzed": false}}
			shop.data.next_prototype_id = 4
			shop.data.inventory.prototype_ids = []
			shop.data.worlds[world].display = [{"prototype_id": "a", "price_minor": 8500}, {"prototype_id": "b", "price_minor": 12900}, {"prototype_id": "c", "price_minor": 3000}]
			_check(saves.save_game(shop).is_empty(), "Save furnished guest visit")
			app.call("_show_main_menu")
			await _settle()
			await _press("ContinueButton")
			await _press("QuickShop_" + world)
			await create_timer(0.35).timeout
			var visitor := RegularCustomers.visit(shop, world, "shop")
			_layout(visitor.id)
			await _capture("visit-" + visitor.id)
			await _press("ShopVisitor")
			await _press("Regular_decline")
			_check(_texts().contains(RegularCustomers.visit(session.state, world, "shop").story), "Declined " + visitor.name)
			await _finish_day()
			await _press("BackButton")


func _weekly_flow() -> void:
	for world in GameState.WORLDS:
		var fantasy: bool = world == "fantasy"
		var wood := "dragonwood" if fantasy else "ebony"
		await _resize(Vector2i(1280, 720) if fantasy else Vector2i(960, 540))
		var fixture := InheritanceRules.start("normal")
		fixture.data.inheritance.letter_read = true
		fixture.data.event_seed = 42
		fixture.data.recipes.append_array(["wooden_chest", "side_table"])
		fixture.data.worlds[world].day = 14
		fixture.data.inventory.materials = {"fantasy_iron_nails" if fantasy else "real_iron_nails": 1}
		fixture.data.money = {"eur_cent": 34000, "fantasy_pfennig": 28500}
		_check(saves.save_game(fixture).is_empty(), "Market fixture " + world)
		app.call("_show_main_menu")
		await _settle()
		await _press("ContinueButton")
		_check(_texts().contains("Heute Wochenmarkt"), "World choice announces the local market")
		await _capture("weekly-worlds-" + world)
		await _press("RealWorldButton" if not fantasy else "FantasyWorldButton")
		await _press("Map_weekly")
		_layout("weekly-map-" + world)
		await _capture("weekly-map-" + world)
		await _press("EnterButton")
		_check(session.location_id == "weekly" and _button("Tab_Marktgasse").has_focus(), "Market entered with initial focus")
		_check(app.find_children("MarketPortrait_*", "TextureRect", true, false).size() == 3, "Three market merchants")
		_layout("market-" + world)
		await _capture("weekly-" + world)
		await _press("WeeklyBuy_" + wood)
		_check(session.state.data.inventory.materials.get(wood) == 1, "Exotic wood reaches warehouse")
		await _press("Tab_Mein Stand")
		await _press("RentStall")
		_layout("weekly-commission-" + world)
		await _capture("commission-" + world)
		_check(_button("EndRoundButton") == null and _button("Order_accept") != null, "Stall requires a decision")
		await _press("Order_negotiate" if fantasy else "Order_accept")
		var order: Dictionary = session.state.data.worlds[world].order
		_check(order.due == (17 if fantasy else 21) and order.material_id == wood, "Commission matches terms")
		await _press("CalendarButton")
		_layout("calendar-" + world)
		_check(_texts().contains("Auftrag bis Tag %d" % order.due), "Calendar shows the deadline")
		await _capture("calendar-" + world)
		await _key(KEY_ESCAPE)
		await _press("Tab_Mein Stand")
		for index in 2:
			await _set_text("StallPrice_%d" % index, "10" if index == 0 else "9999")
			await _press("StallOffer_%d" % index)
		_layout("stall-" + world)
		await _capture("stall-" + world)
		await _press("EndRoundButton")
		_check(session.phase == GameSession.Phase.EVENT and _texts().contains("Stände schließen"), "Market event")
		await _press("FinishEventButton")
		_check(_texts().contains("1 von 2") and _texts().contains("Standmiete") and _texts().contains("Vorschuss"), "Market settlement with sale and return")
		await _capture("weekly-report-" + world)
		await _press("BackButton")
		await _press("ContinueButton")
		_check(session.state.data.worlds[world].order == order and session.state.data.inventory.prototype_ids.size() == 1, "Order and unsold item survive reload")
		await _enter(world, "shop")
		await _press("Tab_Auftrag")
		await _press("CraftForOrder")
		_layout("order-workshop-" + world)
		_check((app.find_child("CraftRecipe", true, false) as OptionButton).get_selected_metadata() == order.recipe_id, "Recipe for order selected")
		_check(_texts().contains("Einzelstück"), "Exotic preview explains the sales rule")
		await _press("CraftButton")
		await _press("Tab_Auftrag")
		_layout("order-delivery-" + world)
		await _capture("delivery-" + world)
		await _press("DeliverOrder")
		_check(session.state.data.worlds[world].order.is_empty(), "Order delivered in the shop")
		await _show_daily_report()
		_check(_texts().contains("Auftrag erfüllt") and _texts().contains("Restzahlung"), "Delivery and payment in report")
		await _press("LedgerButton")
		_layout("weekly-ledger-" + world)
		_check(_texts().contains("Standverkäufe") and _texts().contains("Aufträge"), "Ledger shows stall and commission")
		await _capture("weekly-ledger-" + world)
		await _press("CloseReading")
		await _press("NextRoundButton")
		_check(session.state.data.worlds[world].day == 16 and session.state.data.worlds[InheritanceRules.other(world)].day == 1, "Only visited world advances")
