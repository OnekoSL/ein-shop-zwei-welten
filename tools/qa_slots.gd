extends SceneTree
## Godot --path game --script <absolute path>/tools/qa_slots.gd -- <output directory>

var app: Control
var saves: SaveService
var output: String
var failures: Array[String] = []
var checks := 0


class RejectRestore extends SaveService:
	func _replace_file(source: String, destination: String) -> Error:
		return ERR_CANT_CREATE if destination == path else super._replace_file(source, destination)


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not args[0].is_absolute_path():
		printerr("Absoluten Ausgabeordner nach -- angeben.")
		quit(1)
		return
	output = args[0].path_join("run-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	DirAccess.make_dir_recursive_absolute(output)
	_run.call_deferred()


func check(condition: bool, text: String) -> void:
	checks += 1
	if not condition:
		failures.append(text)
		printerr("QA FAIL: ", text)


func _wait() -> void:
	for i in 4:
		await process_frame


func _button(id: String) -> Button:
	return app.find_child(id, true, false) as Button


func _press(id: String) -> void:
	var button := _button(id)
	if button == null or button.disabled or not button.is_visible_in_tree():
		check(false, "Missing or disabled: " + id)
		return
	button.pressed.emit()
	await _wait()


func _capture(id: String) -> void:
	await _wait()
	var bounds := root.get_visible_rect().grow(1)
	var layout_ok := true
	for node in app.find_children("*", "Control", true, false):
		if node.is_visible_in_tree() and (node is Button or node is Label or node is TextureRect):
			if not bounds.encloses(node.get_global_rect()):
				printerr("Outside viewport: ", node.name, " ", node.get_global_rect())
				layout_ok = false
	check(layout_ok, "Layout " + id)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(output.path_join(id + ".png"))


func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _run() -> void:
	var folder := output.path_join("profile")
	DirAccess.make_dir_recursive_absolute(folder)
	var original := folder.path_join("savegame.json")
	var legacy := InheritanceRules.start("easy").data
	legacy.format_version = 10
	legacy.erase("journal")
	for world in legacy.worlds.values():
		world.erase("festival")
		world.erase("chance")
	var old_text := JSON.stringify(legacy)
	_write(original, old_text)
	_write(original + ".bak", old_text)
	_write(folder.path_join("last-slot.txt"), "42")
	saves = SaveService.new(folder)
	check(saves.slot == 1 and saves.path == original, "Legacy location")
	check(not saves.select_slot(0) and not saves.select_slot(4) and saves.path == original, "Reject unknown slots")
	var old := saves.load_game()
	check(old.state != null and old.state.data.format_version == GameState.FORMAT_VERSION, "Migrate legacy save")
	check(saves.load_backup().state != null and FileAccess.get_file_as_string(original) == old_text, "No rewrite on open")
	app = load("res://scenes/app.tscn").instantiate()
	app.set("saves", saves)
	root.add_child(app)
	root.size = Vector2i(960, 540)
	await _capture("legacy")
	check(root.gui_get_focus_owner() == _button("ContinueButton"), "Continue focus on legacy save")
	await _press("SaveSlot_2")
	check(saves.slot == 2 and not saves.has_files() and _button("ContinueButton").disabled and _button("ExportSave").disabled, "Empty second slot")
	check(root.gui_get_focus_owner() == _button("SaveSlot_2"), "Keyboard selection")
	await _press("StartButton")
	await _capture("difficulty")
	check(root.gui_get_focus_owner() == _button("Choose_normal"), "Default difficulty")
	var level := "impossible"
	await _press("Choose_" + level)
	check(saves.load_game().state != null and saves.load_game().state.data.inheritance.difficulty == level, "New game on slot 2")
	check(SaveService.new(folder).slot == 2, "Last successful save reselected")
	var second := saves.path
	var second_text := FileAccess.get_file_as_string(second)
	app.call("_request_exit", false)
	await _wait()
	await _press("SaveSlot_3")
	check(not saves.has_files() and not _button("RestoreButton").visible, "Independent empty slot")
	var transfer := app.get("_transfer") as SaveTransfer
	check(transfer.export_name() == "EinShopZweiWelten-Platz3.json", "Separate download names")
	transfer.preview(old_text)
	await _wait()
	app.call("_select_slot", 1)
	check(saves.slot == 3, "Import confirmation bound to selected slot")
	await _press("DialogCancel")
	check(not saves.has_files() and SaveService.new(folder).slot == 2, "Cancellation writes nothing")
	transfer.preview(old_text)
	await _wait()
	await _press("DialogAccept")
	check(saves.load_game().state.data == old.state.data and saves.load_backup().missing, "Import into empty slot")
	var third := saves.path
	transfer._write_copy(original, second_text.to_utf8_buffer())
	check(FileAccess.get_file_as_string(original) == old_text, "Cannot export over another save")
	transfer.read_copy(second)
	await _wait()
	await _press("DialogAccept")
	check(saves.load_game().state.data.inheritance.difficulty == level and saves.load_backup().state.data == old.state.data, "Import keeps slot-local backup")
	await _capture("three")
	await _press("RestoreButton")
	await _press("DialogCancel")
	check(saves.load_game().state.data.inheritance.difficulty == level, "Restore cancellation")
	var blocked := RejectRestore.new(folder)
	var before := FileAccess.get_file_as_bytes(third)
	var backup := FileAccess.get_file_as_bytes(third + ".bak")
	check(blocked.slot == 3 and not blocked.restore_backup().is_empty(), "File replacement failure reported")
	check(FileAccess.get_file_as_bytes(third) == before and FileAccess.get_file_as_bytes(third + ".bak") == backup, "Failed swap preserves both files")
	await _press("RestoreButton")
	await _press("DialogAccept")
	check(saves.load_game().state.data == old.state.data and saves.load_backup().state.data.inheritance.difficulty == level, "Swap valid versions")
	_write(third, "{")
	await _press("SaveSlot_1")
	await _press("SaveSlot_3")
	await _capture("damaged")
	check(_button("ContinueButton").disabled and _button("RestoreButton").visible, "Recover only this slot")
	await _press("RestoreButton")
	await _press("DialogAccept")
	check(saves.load_game().state.data == saves.load_backup().state.data, "Recover without copying corruption")
	check(FileAccess.get_file_as_string(original) == old_text and FileAccess.get_file_as_string(original + ".bak") == old_text, "Original files unchanged")
	check(FileAccess.get_file_as_string(second) == second_text and not FileAccess.file_exists(second + ".bak"), "Second slot unchanged")
	await _press("SaveSlot_1")
	await _press("ContinueButton")
	var session := app.get("session") as GameSession
	check(session.state.data.inheritance.difficulty == "easy", "Resume the selected campaign")
	app.call("_select_slot", 2)
	check(saves.slot == 1, "No switching during a game")
	print("QA slots: ", checks, " checks, ", failures.size(), " failed. ", output)
	quit(0 if failures.is_empty() else 1)
