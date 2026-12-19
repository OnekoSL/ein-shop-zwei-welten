class_name ShopEffect
extends Control
## A short, purely visual confirmation. No timer delays the player's next action.

var piece: Dictionary = {}
var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(102, 62)
	if not piece.is_empty():
		var art := FurnitureArt.new()
		art.prototype = piece
		art.position = Vector2(6, 2)
		art.size = Vector2(58, 60)
		add_child(art)
		# Paint the moving mallet over the edge of the newly built piece.
		art.show_behind_parent = true


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if _time >= 1.05:
		set_process(false)


func _draw() -> void:
	if not piece.is_empty():
		_mallet()
		return
	for i in 5:
		var t := clampf((_time - 0.11 * i) / 0.52, 0, 1)
		if t <= 0:
			continue
		var point := Vector2(14 + 54 * t, 49 - i * 5 * t - 126 * t * (1 - t))
		draw_set_transform(point, 0, Vector2(1, lerpf(1, 0.38, t)))
		draw_circle(Vector2.ZERO, 12, Color("7a4222"), true, -1, true)
		draw_circle(Vector2.ZERO, 10, Color("eba137"), true, -1, true)
		draw_arc(Vector2.ZERO, 8, PI, TAU, 15, Color("fff3a4"), 3, true)
	draw_set_transform(Vector2.ZERO)
	_glint(Vector2(82, 18), _time - 0.72)


func _mallet() -> void:
	var turn := minf(_time / 0.39, 2.0)
	var tilt := 0.55 - 1.32 * pow(sin(turn * PI), 4.0)
	draw_set_transform(Vector2(78, 51), tilt)
	draw_line(Vector2.ZERO, Vector2(0, -31), Color("71381b"), 7, true)
	draw_line(Vector2.ZERO, Vector2(0, -31), Color("de9548"), 4, true)
	draw_rect(Rect2(-14, -38, 28, 16), Color("5b2b1d"))
	draw_rect(Rect2(-12, -36, 24, 12), Color("c27836"))
	draw_rect(Rect2(-12, -36, 24, 4), Color("ffd87b"))
	draw_set_transform(Vector2.ZERO)
	for impact in [0.19, 0.58]:
		var t: float = (_time - impact) / 0.35
		if t > 0 and t < 1:
			for i in 4:
				var p := Vector2(48, 34) + Vector2(-30 + 18 * i, -83 - i * 2) * t + Vector2(0, 105 * t * t)
				draw_line(p, p + Vector2(4, -2), Color("cf8735"), 3, true)
	_glint(Vector2(44, 16), _time - 0.67)


func _glint(center: Vector2, age: float) -> void:
	if age <= 0 or age >= 0.32:
		return
	var radius := 10 * sin(age / 0.32 * PI)
	for axis in [Vector2.RIGHT, Vector2.DOWN]:
		draw_line(center - axis * radius, center + axis * radius, Color("efa839"), 3, true)
