class_name MarketFlags
extends Control
## Lightweight wind over the market panorama. Keep the centre clear for the stalls.

var magic := false
var _wind := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true


func _process(delta: float) -> void:
	_wind += delta
	queue_redraw()


func _draw() -> void:
	var colors := [Color("eeba52"), Color("a65f94" if magic else "257762"), Color("ffe6ac")]
	var n := maxi(7, roundi(size.x / 47.0))
	var width := size.x / n
	var last := Vector2.ZERO
	for index in range(1, n + 1):
		var x := float(index) / n
		var end := Vector2(width * index, 18 * sin(x * TAU) ** 2)
		var a := last.lerp(end, 0.24)
		var b := last.lerp(end, 0.76)
		var phase := _wind * 2.8 - x * 12
		var tip := a.lerp(b, 0.5) + Vector2(4 + 5 * sin(phase), 23 + 2 * cos(phase))
		draw_line(last, end, Color("573626"), 2, true)
		draw_colored_polygon(PackedVector2Array([a, b, tip]), colors[index % 3])
		draw_colored_polygon(PackedVector2Array([a, a.lerp(b, 0.48), tip]), Color("60231538"))
		last = end
	if magic:
		for i in 12:
			var age := fposmod(_wind * 0.23 + i * 0.618, 1.0)
			var p := Vector2((i + 0.5) * size.x / 12 + sin(age * TAU + i) * 13, (1 - age) * size.y)
			draw_circle(p, 5, Color(1, 0.76, 0.35, 0.32 * sin(age * PI)), true, -1, true)
			draw_circle(p, 2, Color(1, 0.95, 0.69, sin(age * PI)), true, -1, true)
