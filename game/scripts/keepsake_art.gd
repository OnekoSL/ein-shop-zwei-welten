class_name KeepsakeArt
extends Control
## Shop decoration, independent of all three trade slots.
const EDGE := Color("472132")
const BRASS := Color("da8436")
const LIGHT := Color("ffe6a1")
const ENAMEL := Color("007574")
var season := 0
var lantern := false
var lit := false
var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(lit)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _panel(points: PackedVector2Array, tint: Color, outline := true) -> void:
	draw_colored_polygon(points, tint)
	if outline:
		points.append(points[0])
		draw_polyline(points, EDGE, 2.4, true)


func _draw() -> void:
	var scale_by := minf(size.x, size.y) / 112.0
	if scale_by <= 0.0:
		return
	draw_set_transform(size * 0.5, 0.0, Vector2.ONE * scale_by)
	if lantern:
		_lamp()
	else:
		_cup()


func _cup() -> void:
	var accent: Color = FestivalView.COLORS[season]
	for side in [-1, 1]:
		var center := Vector2(26 * side, -14)
		draw_arc(center, 16, 0, TAU, 48, EDGE, 9.0, true)
		draw_arc(center, 16, 0, TAU, 48, BRASS, 5.0, true)
		draw_arc(center, 16, -PI, -0.5, 18, LIGHT, 2.5, true)
	_panel([Vector2(-7, 5), Vector2(7, 5), Vector2(5, 23), Vector2(20, 33), Vector2(-20, 33), Vector2(-5, 23)], BRASS)
	_panel([Vector2(-30, -34), Vector2(30, -34), Vector2(25, -7), Vector2(16, 9), Vector2(0, 15), Vector2(-16, 9), Vector2(-25, -7)], BRASS)
	_panel([Vector2(-24, -31), Vector2(8, -31), Vector2(4, 9), Vector2(-12, 4), Vector2(-20, -8)], Color("ffcd60"), false)
	_panel([Vector2(-34, -39), Vector2(34, -39), Vector2(31, -30), Vector2(-31, -30)], LIGHT)
	draw_circle(Vector2(0, -10), 15, EDGE, true, -1, true)
	draw_circle(Vector2(0, -10), 12, accent, true, -1, true)
	_star(Vector2(0, -10), 10)
	_panel([Vector2(-22, 30), Vector2(22, 30), Vector2(28, 44), Vector2(-28, 44)], Color("703822"))
	draw_rect(Rect2(-16, 34, 32, 6), LIGHT)
	draw_line(Vector2(-38, 48), Vector2(38, 48), EDGE, 7, true)
	draw_line(Vector2(-38, 46), Vector2(38, 46), BRASS, 3, true)


func _star(at: Vector2, width: float) -> void:
	var points := PackedVector2Array()
	for i in 8:
		points.append(at + Vector2.UP.rotated(i * PI / 4) * width * (1.0 if i % 2 == 0 else 0.33))
	_panel(points, LIGHT, false)


func _lamp() -> void:
	if lit:
		for i in range(16, 0, -1):
			draw_circle(Vector2(0, 9), i * (4.4 + 0.28 * sin(_time * 2.2)), Color(1.0, 0.67, 0.14, 0.045))
	draw_line(Vector2(0, -70), Vector2(0, -29), EDGE, 5, true)
	draw_line(Vector2(-1, -70), Vector2(-1, -29), BRASS, 2, true)
	draw_arc(Vector2(0, -28), 8, 0, TAU, 24, BRASS, 5, true)
	_panel([Vector2(-24, -9), Vector2(24, -9), Vector2(16, 32), Vector2(0, 39), Vector2(-16, 32)], LIGHT if lit else Color("968988"))
	_panel([Vector2(-22, -9), Vector2(-11, -9), Vector2(-8, 28), Vector2(-15, 31)], BRASS)
	_panel([Vector2(22, -9), Vector2(11, -9), Vector2(8, 28), Vector2(15, 31)], BRASS)
	_panel([Vector2(-21, 28), Vector2(21, 28), Vector2(0, 43)], ENAMEL)
	_panel([Vector2(-30, -8), Vector2(0, -28), Vector2(30, -8)], ENAMEL)
	draw_line(Vector2(-29, -7), Vector2(29, -7), BRASS, 5, true)
	draw_circle(Vector2(0, 43), 5, BRASS)
	# Forked tail, swept wings and beak of the brass swallow.
	_panel([Vector2(-9, -23), Vector2(-39, -43), Vector2(-27, -20), Vector2(-6, -10),
		Vector2(-16, 0), Vector2(-1, -5), Vector2(10, 0), Vector2(4, -11), Vector2(28, -18),
		Vector2(41, -41), Vector2(9, -24), Vector2(5, -29), Vector2(0, -23)], BRASS)
	draw_line(Vector2(-32, -34), Vector2(-8, -19), LIGHT, 3, true)
	draw_line(Vector2(12, -20), Vector2(33, -33), LIGHT, 3, true)
	draw_circle(Vector2(3, -21), 5.5, LIGHT)
	draw_circle(Vector2(5, -23), 1.6, EDGE)
	if lit:
		draw_circle(Vector2(0, 10), 7.0 + sin(_time * 2.2), Color.WHITE, true, -1, true)
		for i in 3:
			_star(Vector2(30 if i % 2 else -33, -8 + 18 * i + 3 * sin(_time + i)), 5 + sin(_time * 2.0 + i))
