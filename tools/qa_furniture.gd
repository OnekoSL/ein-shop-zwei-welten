extends SceneTree
## Render the actual controls in an isolated viewport. Run with a graphics driver.

var output: String
var surface: SubViewport
var passed: Array[String] = []
var failed: Array[String] = []


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		printerr("Furniture QA requires the renderer and an isolated output directory after --")
		quit(1)
		return
	output = args[0].path_join("run-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(1)
		return
	_run.call_deferred()


func check(ok: bool, label: String) -> void:
	(passed if ok else failed).append(label)
	if not ok:
		printerr("FAIL: " + label)


func _run() -> void:
	create_timer(60).timeout.connect(func() -> void: printerr("Furniture QA timed out"); quit(1))
	surface = SubViewport.new()
	surface.transparent_bg = true
	surface.disable_3d = true
	surface.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(surface)
	await _materials()
	for world in GameState.WORLDS:
		for width in [620, 850, 1450]:
			await _workshop(world, width)
	var file := FileAccess.open(output.path_join("report.json"), FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	file.close()
	print("FURNITURE QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), output])
	quit(0 if failed.is_empty() else 1)


func _frame() -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	return surface.get_texture().get_image()


func _materials() -> void:
	var grid := Control.new()
	var checks := GameCatalog.RECIPES.keys() + ["nails"]
	surface.size = Vector2i(1080, 180 * checks.size())
	surface.add_child(grid)
	for row in checks.size():
		var recipe: String = "wooden_chest" if checks[row] == "nails" else checks[row]
		var fabric: bool = "fabric" in GameCatalog.RECIPES[recipe].groups
		var group := "nails" if checks[row] == "nails" else ("fabric" if fabric else "wood")
		var materials := GameCatalog.MATERIAL_ROWS.filter(func(item: Array) -> bool: return item[4] == group)
		check(materials.size() == 6, "Six choices / " + checks[row])
		for column in materials.size():
			var ids := ["oak", "real_iron_nails", "linen"] if fabric else ["oak", "real_iron_nails"]
			ids[GameCatalog.RECIPES[recipe].groups.find(group)] = materials[column][0]
			var art := FurnitureArt.new()
			art.position = Vector2(column * 180, row * 180)
			art.size = Vector2(180, 180)
			art.prototype = {"recipe_id": recipe, "material_ids": ids}
			grid.add_child(art)
	var image := await _frame()
	check(image.save_png(output.path_join("materials.png")) == OK, "Save material atlas")
	var silhouettes: Array[PackedByteArray] = []
	for row in checks.size():
		var variants: Array[PackedByteArray] = []
		for column in 6:
			var item := image.get_region(Rect2i(column * 180, row * 180, 180, 180))
			var rect := item.get_used_rect()
			check(rect.size.x > 90 and rect.size.y > 90 and Rect2i(1, 1, 178, 178).encloses(rect), "Visible and unclipped / %s %d" % [checks[row], column])
			var pixels := item.get_data()
			check(not variants.has(pixels), "Distinct material / %s %d" % [checks[row], column])
			variants.append(pixels)
			if column == 0 and checks[row] != "nails":
				check(not silhouettes.has(pixels), "Distinct recipe / " + checks[row])
				silhouettes.append(pixels)
	grid.free()
	surface.size = Vector2i(80, 80)
	var preview := FurnitureArt.new()
	preview.size = Vector2(80, 80)
	surface.add_child(preview)
	check(not (await _frame()).get_used_rect().has_area(), "Empty preview is clear")
	preview.prototype = {"recipe_id": "kitchen_chair", "material_ids": ["pine", "magic_nails"]}
	check((await _frame()).get_used_rect().size.y > 60, "Small preview responds to selection")
	preview.prototype = {}
	check(not (await _frame()).get_used_rect().has_area(), "Clearing selection removes old artwork")
	preview.free()


func _click(point: Vector2) -> void:
	var move := InputEventMouseMotion.new()
	move.position = point
	move.global_position = point
	surface.push_input(move, true)
	for pressed in [true, false]:
		var click := InputEventMouseButton.new()
		click.position = point
		click.global_position = point
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		surface.push_input(click, true)
	await process_frame


func _workshop(world: String, width: int) -> void:
	var label := "%s-%d" % [world, width]
	var state := GameState.new()
	for index in 3:
		if index == 1 and world == "fantasy":
			continue
		var id := "p%d" % index
		var recipe: String = ["kitchen_chair" if world == "real" else "side_table", "padded_chair", "wooden_chest"][index]
		var materials: Array = [["pine", "real_iron_nails"], ["oak", "rune_nails", "velvet"], ["ironwood", "magic_nails"]][index]
		state.data.prototypes[id] = {"recipe_id": recipe, "material_ids": materials, "created_order": index + 1,
			"quality": TradeRules.quality(materials, 1), "analyzed": false}
		var price: int = [2000, 12599, GameState.MAX_VALUE if width == 620 else 15750][index]
		state.data.worlds[world].display[index] = {"prototype_id": id, "price_minor": price}
	state.data.next_prototype_id = 4
	var before := state.data.duplicate(true)
	var clicks: Array[int] = []
	var view := WorkshopView.new()
	view.theme = load("res://ui/shop_theme.tres")
	view.state = state
	view.world_id = world
	view.size.x = width
	view.slot_selected.connect(func(index: int) -> void: clicks.append(index))
	surface.add_child(view)
	await process_frame
	surface.size = Vector2i(view.size)
	var image := await _frame()
	check(image.get_size() == Vector2i(view.size) and image.save_png(output.path_join(label + ".png")) == OK, "Save full workshop / " + label)
	check(WorkshopView.ROOMS.size() == Seasons.NAMES.size() and WorkshopView.ROOMS.all(func(path: String) -> bool: return ResourceLoader.exists(path)) \
			and view.size.y >= 300 and view.size.y < 600, "Background and responsive height / " + label)
	var previous := Rect2()
	for index in 3:
		var slot: Variant = state.data.worlds[world].display[index]
		var button := view.find_child("WorkshopSlot_%d" % index, true, false) as Button
		check(is_instance_valid(button), "Display button / %s %d" % [label, index])
		if button == null:
			continue
		var rect := button.get_global_rect()
		check(view.get_rect().grow(1).encloses(rect) and not previous.intersects(rect), "Separate visible target / %s %d" % [label, index])
		previous = rect
		var text := button.accessibility_name
		check(text.contains("Freier Platz") if slot == null else text.contains(UiHelpers.money(slot.price_minor, world == "fantasy")), "Local price or empty slot / %s %d" % [label, index])
		await _click(rect.get_center())
	check(clicks == [0, 1, 2], "Mouse selects each slot exactly once / " + label)
	for pressed in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.pressed = pressed
		surface.push_input(key, true)
	await process_frame
	check(clicks == [0, 1, 2, 2], "Enter selects focused slot / " + label)
	check(state.data == before, "No state mutation / " + label)
	view.free()
