extends SceneTree
## Render the project's vector icon at the installer's native resolutions.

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
	quit(0)
