class_name SaveTransfer
extends Node
## Both platforms exchange the very same JSON. Only confirmed days can be exported.
signal received(candidate: GameState)
signal message(text: String)

const MAX_BYTES := 8 * 1024 * 1024
const FILE_NAME := "EinShopZweiWelten.json"
var saves: SaveService
var _callback: JavaScriptObject
var _import_slot := 0


func export_name() -> String:
	return FILE_NAME if saves.slot == 1 else "EinShopZweiWelten-Platz%d.json" % saves.slot


func choose_import() -> void:
	if _import_slot != 0:
		return
	if OS.has_feature("web"):
		var shell := JavaScriptBridge.get_interface("ShopWeb")
		if shell == null:
			message.emit("Der Dateidialog ist nicht verfügbar.")
			return
		_import_slot = saves.slot
		_callback = JavaScriptBridge.create_callback(_web_received)
		shell.pickSave(_callback)
	else:
		_choose_file(false)


func _web_received(args: Array) -> void:
	var target := _import_slot
	_import_slot = 0
	if target != saves.slot:
		message.emit("Der Speicherplatz wurde gewechselt. Bitte wähle die Datei erneut.")
	elif args.size() != 2 or not args[0] is String or not args[1] is String:
		message.emit("Die Datei konnte nicht gelesen werden.")
	elif not args[1].is_empty():
		message.emit(args[1])
	elif not args[0].is_empty():
		preview(args[0])


func preview(text: String) -> void:
	if text.to_utf8_buffer().size() > MAX_BYTES:
		message.emit("Die Spielstanddatei ist größer als 8 MiB.")
		return
	var result := SaveService.decode_text(text)
	if result.state == null:
		message.emit("Import abgelehnt. " + result.error.left(180))
		return
	received.emit(result.state)


func export_game() -> void:
	var result := saves.load_game()
	if result.state == null:
		message.emit("Es gibt keinen gültigen Spielstand zum Exportieren.")
		return
	var data := JSON.stringify(result.state.data, "\t").to_utf8_buffer()
	if data.size() > MAX_BYTES:
		message.emit("Dieser Spielstand ist für die Übertragung zu groß.")
	elif OS.has_feature("web"):
		JavaScriptBridge.download_buffer(data, export_name(), "application/json")
	else:
		_choose_file(true, data)


func _choose_file(writing: bool, data := PackedByteArray()) -> void:
	var picker := FileDialog.new()
	picker.access = FileDialog.ACCESS_FILESYSTEM
	picker.file_mode = FileDialog.FILE_MODE_SAVE_FILE if writing else FileDialog.FILE_MODE_OPEN_FILE
	picker.use_native_dialog = true
	var target := saves.slot
	picker.title = ("Spielstand exportieren" if writing else "Spielstand importieren") + " · Platz %d" % target
	picker.filters = PackedStringArray(["*.json ; Spielstand"])
	add_child(picker)
	picker.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	if writing:
		picker.current_file = export_name()
	picker.canceled.connect(picker.queue_free)
	picker.file_selected.connect(func(path: String) -> void:
		picker.queue_free()
		if writing:
			_write_copy(path, data)
		elif target != saves.slot:
			message.emit("Der Speicherplatz wurde gewechselt. Bitte wähle die Datei erneut.")
		else:
			read_copy(path))
	picker.popup_centered_ratio(0.75)


func read_copy(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		message.emit("Die Datei konnte nicht geöffnet werden.")
	elif file.get_length() > MAX_BYTES:
		message.emit("Die Spielstanddatei ist größer als 8 MiB.")
	else:
		preview(file.get_as_text())


func _write_copy(path: String, data: PackedByteArray) -> void:
	var folder := ProjectSettings.globalize_path(saves.path).get_base_dir().simplify_path()
	if path.simplify_path().get_base_dir().nocasecmp_to(folder) == 0:
		message.emit("Wähle zum Exportieren einen anderen Ordner als den Spielordner.")
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		message.emit("Die Kopie konnte nicht angelegt werden.")
		return
	file.store_buffer(data)
	file.flush()
	var ok := file.get_error() == OK
	file.close()
	message.emit("Spielstand exportiert." if ok else "Fehler beim Schreiben der Kopie.")
