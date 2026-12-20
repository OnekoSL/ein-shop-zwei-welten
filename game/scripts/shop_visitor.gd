class_name ShopVisitor
extends Button
## The illustrations on the transparent sheet are closely spaced. Each path
## follows the gap between two silhouettes, from top to bottom in atlas pixels.

const SHEET := preload("res://assets/stammgaeste.png")
const RIM := preload("res://scripts/visitor_rim.gdshader")
const MID := [156, 450, 739, 1031, 1341, 1628]
const EDGES := [
	[Vector2(0, 0), Vector2(0, 887)],
	[Vector2(316, 0), Vector2(316, 387), Vector2(276, 552), Vector2(276, 887)],
	[Vector2(587, 0), Vector2(587, 887)],
	[Vector2(879, 0), Vector2(879, 466), Vector2(855, 754), Vector2(877, 887)],
	[Vector2(1202, 0), Vector2(1202, 267), Vector2(1164, 362), Vector2(1166, 480), Vector2(1196, 551), Vector2(1196, 887)],
	[Vector2(1475, 0), Vector2(1475, 326), Vector2(1526, 413), Vector2(1526, 483), Vector2(1482, 571), Vector2(1482, 887)],
	[Vector2(1774, 0), Vector2(1774, 887)]
]

var figure := Polygon2D.new()
var spirit_id := ""
var other_guest := false
var _time := 0.0
var _tick := 0.0
var _item := -1
var _origin := Vector2.ZERO


static func invite_spirit(view: TradeView, studio: WorkshopView) -> void:
	var guest := SpiritGuests.visit(view.state, view.world_id)
	if guest.is_empty():
		return
	var visitor := ShopVisitor.new(view.world_id, guest)
	visitor.other_guest = studio.has_node("ShopVisitor")
	studio.add_child(visitor)
	visitor.pressed.connect(view._change_tab.bind("Gäste"))
	var link := UiHelpers.small_button(studio, guest.name + "   ›", "GreetSpirit", view._change_tab.bind("Gäste"))
	link.tooltip_text = guest.role
	link.add_theme_font_size_override("font_size", 19)
	if visitor.other_guest:
		link.anchor_left = 0.62
		link.anchor_right = 0.62
		link.position.y = 12
	else:
		link.position = Vector2(12, 12)


func _init(world: String, guest: Dictionary) -> void:
	name = "ShopVisitor"
	tooltip_text = "Mit %s sprechen" % guest.name
	accessibility_name = tooltip_text
	focus_mode = Control.FOCUS_NONE # Same action as the keyboard-accessible name badge.
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(func() -> void: figure.modulate = Color(1.12, 1.12, 1.08))
	mouse_exited.connect(func() -> void: figure.modulate = Color.WHITE)
	for key in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		add_theme_stylebox_override(key, StyleBoxEmpty.new())
	if guest.id in SpiritGuests.IDS:
		spirit_id = guest.id
		name = "SpiritVisitor"
		figure.texture = load("res://assets/guest-%s.png" % spirit_id)
		var extent := figure.texture.get_size()
		figure.uv = PackedVector2Array([Vector2.ZERO, Vector2(extent.x, 0), extent, Vector2(0, extent.y)])
		figure.polygon = figure.uv
		figure.offset = -extent * Vector2(0.5, 1)
		figure.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		# A narrow rim light separates darker clothing from the wooden back wall.
		var shader := ShaderMaterial.new()
		shader.shader = RIM
		figure.material = shader
		add_child(figure)
		return
	var i: int = guest.index + (3 if world == "fantasy" else 0)
	var left := PackedVector2Array(EDGES[i])
	var right := PackedVector2Array(EDGES[i + 1])
	right.reverse()
	figure.texture = SHEET
	figure.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	figure.uv = left + right
	figure.polygon = figure.uv
	figure.offset = Vector2(-MID[i], -862)
	add_child(figure)


func _ready() -> void:
	var studio := get_parent() as WorkshopView
	var slots: Array = studio.state.data.worlds[studio.world_id].display
	# Face the nearest stocked place without moving the visitor's hit area.
	for index in ([2, 1, 0] if other_guest else [1, 0, 2]):
		if slots[index] != null:
			_item = index
			break
	set_process(_item >= 0 or spirit_id == "lumi")
	studio.resized.connect(_layout)
	_layout()


func _layout() -> void:
	var scene: Vector2 = get_parent().size
	size = scene * Vector2(0.083, 0.49)
	position = scene * Vector2(0.346, 0.605) - size * Vector2(0.5, 1.0)
	figure.position = size * Vector2(0.5, 1.0)
	figure.scale = Vector2.ONE * (size.y / 862.0)
	if not spirit_id.is_empty():
		var height: float = {"borin": 0.38, "lumi": 0.215}.get(spirit_id, 0.50)
		size = Vector2(scene.x * 0.108, scene.y * height)
		position = scene * Vector2(0.657 if other_guest else 0.346, 0.43 if spirit_id == "lumi" else 0.605) - size * Vector2(0.5, 1.0)
		figure.position = size * Vector2(0.5, 1.0)
		figure.scale = Vector2.ONE * (size.y / figure.texture.get_height())
	_origin = figure.position
	if _item >= 0 and WorkshopView.CENTERS[_item] * scene.x < position.x:
		figure.scale.x *= -1


func _process(delta: float) -> void:
	_tick += delta
	if _tick < 1.0 / 30.0:
		return
	_time += _tick
	_tick = 0.0
	if not is_visible_in_tree():
		return
	if spirit_id == "lumi":
		figure.position = _origin + Vector2(cos(_time * 1.7) * 3, sin(_time * 2.4) * 6)
	else:
		var lean := smoothstep(0.3, 1.4, _phase()) * (1.0 - smoothstep(2.4, 3.2, _phase()))
		figure.rotation = signf(figure.scale.x) * lean * 0.043
	queue_redraw()


func _phase() -> float:
	return fposmod(_time + (2.1 if other_guest else 0.0), 6.7)


func _inspect() -> void:
	var t := _phase()
	if _item < 0 or t > 3.3:
		return
	var opacity := smoothstep(0.35, 0.82, t) * (1.0 - smoothstep(2.44, 3.25, t))
	if opacity <= 0.0:
		return
	var room: Vector2 = get_parent().size
	var side := signf(figure.scale.x)
	var focus := Vector2(WorkshopView.CENTERS[_item] * room.x, room.y * 0.49) - position
	var glass := focus + room.y * Vector2(side * (-0.08 + 0.052 * sin(t * 3)), -0.035 + 0.05 * cos(t * 3))
	var r := room.y * 0.039
	var end := glass + r * Vector2(-1.28 * side, 1.48)
	var edge := Color(Color("502922"), opacity)
	var brass := Color(Color("ffcf72"), opacity)
	draw_line(glass, end, edge, r * 0.49, true)
	draw_line(glass, end, brass, r * 0.25, true)
	draw_circle(glass, r + 2.5, edge, true, -1, true)
	draw_circle(glass, r + 0.8, brass, true, -1, true)
	draw_circle(glass, r - 1.45, Color(0.19, 0.58, 0.68, opacity), true, -1, true)
	draw_arc(glass, r * 0.67, -2.95, -1.65, 16, Color(1, 1, 0.9, opacity), 2.5, true)
	draw_circle(glass + Vector2(-0.15, -0.27) * r, r * 0.10, Color(1, 1, 1, opacity))


func _draw() -> void:
	_inspect()
	if spirit_id == "lumi":
		var center := figure.position - Vector2(0, size.y * 0.38)
		for i in 12:
			draw_circle(center, size.y * (0.36 + i * 0.04), Color(0.39, 1, 0.91, 0.045))
		return
	draw_set_transform(size * Vector2(0.50, 0.98), 0.0, Vector2(1, 0.24))
	for i in 5:
		draw_circle(Vector2.ZERO, size.x * (0.53 - i * 0.06), Color("38172a29"), true, -1, true)
	draw_set_transform(Vector2.ZERO)
