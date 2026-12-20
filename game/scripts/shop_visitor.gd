class_name ShopVisitor
extends Button
## The illustrations on the transparent sheet are closely spaced. Each path
## follows the gap between two silhouettes, from top to bottom in atlas pixels.

const SHEET := preload("res://assets/stammgaeste.png")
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


func _init(world: String, guest: Dictionary) -> void:
	name = "ShopVisitor"
	tooltip_text = "Mit %s sprechen" % guest.name
	accessibility_name = tooltip_text
	focus_mode = Control.FOCUS_NONE # Same action as the keyboard-accessible name badge.
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for key in ["normal", "hover", "pressed", "focus"]:
		add_theme_stylebox_override(key, StyleBoxEmpty.new())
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
	mouse_entered.connect(func() -> void: figure.modulate = Color(1.12, 1.12, 1.08))
	mouse_exited.connect(func() -> void: figure.modulate = Color.WHITE)


func _ready() -> void:
	get_parent().resized.connect(_layout)
	_layout()


func _layout() -> void:
	var scene: Vector2 = get_parent().size
	size = scene * Vector2(0.083, 0.49)
	position = scene * Vector2(0.346, 0.605) - size * Vector2(0.5, 1.0)
	figure.position = size * Vector2(0.5, 1.0)
	figure.scale = Vector2.ONE * (size.y / 862.0)


func _draw() -> void:
	draw_set_transform(size * Vector2(0.50, 0.98), 0.0, Vector2(1, 0.24))
	for i in 5:
		draw_circle(Vector2.ZERO, size.x * (0.53 - i * 0.06), Color("38172a29"), true, -1, true)
	draw_set_transform(Vector2.ZERO)
