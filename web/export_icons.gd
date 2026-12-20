extends SceneTree
## Create standalone web assets from the imported game copy.

func _initialize() -> void:
	var folder := OS.get_cmdline_user_args()[0]
	var source := FileAccess.get_file_as_string("res://assets/shop_icon.svg")
	for size in [192, 512]:
		var image := Image.new()
		if image.load_svg_from_string(source, float(size) / 128.0) != OK \
				or image.get_size() != Vector2i(size, size) \
				or image.save_png(folder.path_join("index.%d.png" % size)) != OK:
			printerr("Fehler beim Erstellen des App-Symbols.")
			quit(1)
			return
	if not _export_calendar(folder):
		printerr("Fehler beim Erstellen des Jahreskalenders.")
		quit(1)
		return
	quit(0)


func _export_calendar(folder: String) -> bool:
	var year := []
	for index in Seasons.NAMES.size():
		var pair := []
		for world in ["real", "fantasy"]:
			var source := YearEvents.image_path(world, index)
			var image := Image.new()
			if image.load_png_from_buffer(FileAccess.get_file_as_bytes(source)) != OK:
				return false
			image.resize(640, roundi(640.0 * image.get_height() / image.get_width()), Image.INTERPOLATE_LANCZOS)
			var suffix := ".%s.jpg" % source.get_file().get_basename()
			if image.save_jpg(folder.path_join("index" + suffix), 0.81) != OK:
				return false
			var event_id: String = YearEvents.IDS[world][index]
			var first: int = YearEvents.DAYS[world][index]
			pair.append({
				"world": world, "title": YearEvents.EVENTS[event_id].title, "image": suffix,
				"material": GameCatalog.name_for(YearEvents.EVENTS[event_id].material),
				"first": first, "last": first + YearEvents.SPAN - 1
			})
		year.append({"season": Seasons.NAMES[index], "events": pair})
	var file := FileAccess.open(folder.path_join("index.year.json"), FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(year))
	file.close()
	return true
