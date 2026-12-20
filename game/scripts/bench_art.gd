class_name BenchArt
extends Control
## The workpiece and tools are drawn separately from the empty work surface.

var info: Dictionary
var finishing := false
var previous := false
var _art := FurnitureArt.new()
var _time := 0.0


func _ready() -> void:
	var background := TextureRect.new()
	background.texture = load("res://assets/werkbank.png")
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.show_behind_parent = true
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_art.show_behind_parent = true
	custom_minimum_size = Vector2(280, 320)
	clip_contents = true
	size_flags_horizontal = SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_art)
	_art.name = "Workpiece"
	resized.connect(_layout)
	_layout()
	_update_piece()
	if not finishing and info.route != -1:
		set_process(false)


func _layout() -> void:
	var h := minf(size.y * 0.60, size.x * 0.65)
	_art.size = Vector2(h * 1.1, h)
	_art.position = Vector2(size.x * 0.5 - h * 0.55, size.y * 0.75 - h)
	_art.pivot_offset = _art.size * Vector2(0.5, 0.9)


func _update_piece() -> void:
	var damaged: bool = previous or info.route < 0 or (finishing and _time < 0.86)
	var materials := ["oak", "velvet", "steel_nails"]
	if not damaged:
		materials.append(info.materials[info.route])
	_art.prototype = {"recipe_id": info.recipe, "material_ids": materials, "damage": damaged}
	_art.modulate = Color("ac9b89") if damaged else Color.WHITE
	_art.rotation = -0.07 if damaged else 0.0


func _process(delta: float) -> void:
	var was := _time
	_time += delta
	if finishing and was < 0.86 and _time >= 0.86:
		_update_piece()
	if finishing and _time >= 1.65:
		finishing = false
		set_process(false)
	queue_redraw()


func _draw() -> void:
	if not is_node_ready():
		return
	var center := _art.position + _art.size * Vector2(0.48, 0.53)
	if info.route == -1 and not info.get("broken", false):
		var phase := _time * 1.8
		for i in 6:
			var p := center + Vector2.from_angle(phase + TAU * i / 6) * (22 + 4 * sin(phase * 2))
			draw_circle(p, 5, Color("45ffe5", 0.45))
			draw_circle(p, 2, Color("fff5a2"))
	if not finishing:
		return
	var age := _time
	if age < 1:
		var theta := 0.76 - 1.46 * pow(sin(age * TAU), 4.0)
		draw_set_transform(center + Vector2(49, 39), theta, Vector2.ONE * 1.6)
		draw_line(Vector2.ZERO, Vector2(0, -37), Color("452820"), 9, true)
		draw_line(Vector2.ZERO, Vector2(0, -37), Color("f3bc75"), 5, true)
		draw_rect(Rect2(-16, -43, 32, 18), Color("532c1a"))
		draw_rect(Rect2(-14, -41, 28, 14), Color("ac5f30"))
		draw_rect(Rect2(-14, -41, 28, 4), Color("ffd87b"))
		draw_set_transform(Vector2.ZERO)
	for impact in [0.25, 0.75]:
		var t: float = (age - impact) / 0.54
		if t < 0 or t > 1:
			continue
		for i in 11:
			var p := center + Vector2(17 * i - 85, -133 - i * 5) * t + Vector2(0, 231 * t * t)
			draw_arc(p, 4, t * 9, t * 9 + 3.5, 8, Color("ffce7e", 1.0 - t), 2.8, true)
	if age > 0.84:
		var t := minf(1, (age - 0.84) / 0.80)
		for i in 14:
			var p := center + Vector2.from_angle(TAU * i / 14) * (20 + 85 * t)
			for axis in [Vector2.RIGHT, Vector2.DOWN]:
				var ray: Vector2 = axis * 8 * sin(PI * t)
				draw_line(p - ray, p + ray, Color("93fff2"), 2.5, true)
