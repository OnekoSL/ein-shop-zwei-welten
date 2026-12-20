class_name SaveService
extends RefCounted
## All filesystem work is isolated here; tests inject a separate directory.

signal committed
const SLOT_COUNT := 3
var slot := 1
var path: String
var _directory: String


func _init(directory: String = "user://") -> void:
	_directory = ProjectSettings.globalize_path(directory)
	select_slot(1)
	var hint := _directory.path_join("last-slot.txt")
	if FileAccess.file_exists(hint):
		var number := FileAccess.get_file_as_string(hint).strip_edges()
		if number in ["2", "3"]:
			select_slot(int(number))
			if not has_files():
				select_slot(1)


func _slot_path(number: int) -> String:
	# Pre-slot saves and their recovery copies stay exactly where they are.
	return _directory.path_join("savegame.json" if number == 1 else "savegame-%d.json" % number)


func select_slot(number: int) -> bool:
	if number < 1 or number > SLOT_COUNT:
		return false
	slot = number
	path = _slot_path(slot)
	return true


func slot_summaries(current: Dictionary) -> Array[String]:
	var summaries: Array[String] = []
	for number in range(1, SLOT_COUNT + 1):
		var source := path if number == slot else _slot_path(number)
		var result := current if number == slot else read_file(source)
		if result.state == null:
			var status := "Beschädigt"
			if result.missing:
				status = "Sicherung" if FileAccess.file_exists(source + ".bak") else "Frei"
			summaries.append(status)
			continue
		var state: GameState = result.state
		var contract: Dictionary = state.data.inheritance
		var mode: String = "Freies Spiel" if contract.is_empty() else InheritanceRules.NAMES[contract.difficulty]
		if not state.ending().is_empty():
			mode += " · Ende"
		summaries.append("%s\nTag %d / %d" % [mode, state.data.worlds.real.day, state.data.worlds.fantasy.day])
	return summaries


func has_files() -> bool:
	return FileAccess.file_exists(path) or FileAccess.file_exists(path + ".bak")


func read_file(file_path: String) -> Dictionary:
	if not FileAccess.file_exists(file_path):
		return {"state": null, "error": "Noch kein Spielstand vorhanden.", "missing": true}
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return {"state": null, "error": "Der Spielstand kann nicht gelesen werden.", "missing": false}
	var text := file.get_as_text()
	file.close()
	return decode_text(text)


static func decode_text(text: String) -> Dictionary:
	var parser := JSON.new()
	if parser.parse(text) != OK:
		return {"state": null, "error": "Die Spielstanddatei ist beschädigt (ungültiges JSON).", "missing": false}
	var decoded := GameState.decode(parser.data)
	decoded["missing"] = false
	return decoded


func load_game() -> Dictionary:
	return read_file(path)


func load_backup() -> Dictionary:
	return read_file(path + ".bak")


func _replace_file(source: String, destination: String) -> Error:
	return DirAccess.rename_absolute(source, destination)


func save_game(state: GameState, preserve_backup: bool = false) -> String:
	var validation := GameState.validate(state.data)
	if not validation.is_empty():
		return "Speichern nicht möglich: " + validation
	if DirAccess.make_dir_recursive_absolute(path.get_base_dir()) != OK:
		return "Der Speicherordner kann nicht angelegt werden."
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return "Der Spielstand kann nicht geschrieben werden. Bitte Speicherplatz und Schreibrechte prüfen."
	file.store_string(JSON.stringify(state.data, "\t"))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK or read_file(temporary).state == null:
		return "Der neue Spielstand konnte nicht vollständig geschrieben werden."
	# Only a valid current save may replace the recovery copy.
	if not preserve_backup and load_game().state != null:
		var backup_temp := path + ".bak.tmp"
		if DirAccess.copy_absolute(path, backup_temp) != OK or _replace_file(backup_temp, path + ".bak") != OK:
			return "Die Sicherung konnte nicht aktualisiert werden. Der bisherige Spielstand bleibt erhalten."
	if _replace_file(temporary, path) != OK:
		return "Die Spielstanddatei konnte nicht ersetzt werden. Der bisherige Spielstand bleibt erhalten."
	# Selection is just a hint. A missing hint cannot invalidate a committed turn.
	var hint := FileAccess.open(_directory.path_join("last-slot.txt"), FileAccess.WRITE)
	if hint != null:
		hint.store_string(str(slot))
		hint.close()
	committed.emit()
	return ""


func restore_backup() -> String:
	var result := load_backup()
	if result.state == null:
		return result.error
	if load_game().state == null:
		return save_game(result.state, true)
	# Swapping valid files must preserve the backup even when the last rename
	# in save_game() fails after it already replaced the backup.
	var original := path + ".bak"
	var recovery := path + ".bak.restore"
	if DirAccess.copy_absolute(original, recovery) != OK:
		return "Die Sicherung konnte nicht zum Wiederherstellen vorbereitet werden."
	var error := save_game(result.state)
	if error.is_empty():
		DirAccess.remove_absolute(recovery)
	elif DirAccess.rename_absolute(recovery, original) != OK:
		return error + " Eine Kopie der Sicherung liegt unter " + recovery.get_file() + "."
	return error
