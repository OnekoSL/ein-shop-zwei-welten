class_name LedgerChart
extends Control
## Cumulative operating result in one currency, anchored at zero.
var entries: Array
var history: Array
var accent: Color
var fantasy: bool
var _plot: Rect2
var _selected := -1


func _ready() -> void:
	mouse_exited.connect(func() -> void:
		_selected = -1
		queue_redraw())


func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseMotion or _plot.size.x <= 0.0:
		return
	var index := -1
	if _plot.has_point(event.position):
		var fraction: float = (event.position.x - _plot.position.x) / _plot.size.x
		index = clampi(roundi(history.size() * fraction) - 1, 0, history.size() - 1)
	if _selected != index:
		_selected = index
		queue_redraw()


func _draw() -> void:
	if history.is_empty():
		return
	var font := get_theme_default_font()
	var muted := Color("536357")
	var high := maxi(0, history.max())
	var low := mini(0, history.min())
	var top := UiHelpers.money(high, fantasy)
	var bottom := UiHelpers.money_change(low, fantasy)
	var gutter := maxf(font.get_string_size(top, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x,
		font.get_string_size(bottom, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x) + 10
	_plot = Rect2(gutter, 14, size.x - gutter - 7, size.y - 49)
	if _plot.size.x < 1 or _plot.size.y < 1:
		return
	var unit := _plot.size.y / float(maxi(high - low, 1))
	var zero := _plot.position.y + high * unit if high > low else _plot.get_center().y
	var points := PackedVector2Array([Vector2(gutter, zero)])
	for i in history.size():
		points.append(Vector2(gutter + (i + 1) * _plot.size.x / history.size(), zero - history[i] * unit))
	for y in [_plot.position.y, _plot.get_center().y, _plot.end.y]:
		draw_line(Vector2(gutter, y), Vector2(_plot.end.x, y), Color(accent, 0.11), 1.0)
	draw_line(Vector2(gutter, zero), Vector2(_plot.end.x, zero), Color(accent, 0.38), 1.5)
	draw_polyline(points, accent, 3.0, true)
	draw_circle(points[-1], 4.5, accent, true, -1, true)
	if high > low:
		draw_string(font, Vector2(0, _plot.position.y + 5), top, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, muted)
		draw_string(font, Vector2(0, _plot.end.y + 5), bottom, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, muted)
	else:
		draw_string(font, Vector2(0, zero + 5), top, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, muted)
	var caption := "Gewinnverlauf über %d Besuche" % history.size() if history.size() > 1 else "Gewinn nach dem ersten Besuch"
	if _selected >= 0:
		var point := points[_selected + 1]
		draw_line(Vector2(point.x, _plot.position.y), Vector2(point.x, _plot.end.y), Color(accent, 0.5), 1.5)
		draw_circle(point, 6, accent, true, -1, true)
		draw_circle(point, 3, Color.WHITE, true, -1, true)
		var row: Array = entries[_selected]
		caption = "%s · Tag %d · %s" % [UiHelpers.WORLD_NAMES[row[LedgerRules.WORLD]], row[LedgerRules.DAY],
			UiHelpers.money_change(history[_selected], fantasy)]
	draw_string(font, Vector2(0, size.y - 6), caption, HORIZONTAL_ALIGNMENT_CENTER, size.x, 16, muted)
