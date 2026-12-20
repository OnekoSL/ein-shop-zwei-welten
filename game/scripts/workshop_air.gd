class_name WorkshopAir
extends Control
## Canvas coordinates follow the shared 1860 × 846 background layout.
## All motion is cosmetic. No draws from the simulation's random stream.

const WINDOW := Rect2(85, 67, 225, 203)
const WARM := Color("ffce65")
const MOON := Color("5bede7")
const FAIR := ["feast", "blossom", "summer_market", "harvest", "gifts"]
var weather := ""
var fair := false
var memory := false
var winter := false
var world := ""
var _time := 0.0
var _tick := 0.0
var _light: GradientTexture2D


func _init(state: GameState, town: String, glow: GradientTexture2D) -> void:
	name = "WorkshopAir"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world = town
	_light = glow
	var day: int = state.data.worlds[town].day
	var news := TownEvents.today(state, town)
	var season := Seasons.index(day)
	winter = season == Seasons.WINTER
	fair = FestivalRules.scheduled(day) >= 0 or news in FAIR
	var spirit := SpiritGuests.visit(state, world)
	memory = spirit.get("status") == "memory" or spirit.get("choice") in SpiritGuests.SECRET
	var storm: bool = ChanceRules.encounter(state, town).get("id") == "storm"
	if not fair:
		if winter:
			weather = "snow"
		elif storm or news in ["rain", "mud"] or (season == Seasons.AUTUMN and day % 3 == 0):
			weather = "rain"


func _process(delta: float) -> void:
	_tick += delta
	if _tick >= 1.0 / 24.0:
		_time += _tick
		_tick = 0.0
		if is_visible_in_tree():
			queue_redraw()


func _draw() -> void:
	if size.x <= 0 or size.y <= 0:
		return
	draw_set_transform(Vector2.ZERO, 0, size / Vector2(1860, 846))
	if not weather.is_empty():
		_window()
	if memory or fair:
		var color := MOON if memory else WARM
		_glow(Vector2(968, 164), 465, color, 0.39 + 0.09 * sin(_time * 2.3))
		for i in 22:
			var progress := fposmod(_time * (0.18 + (i % 5) * 0.02) + i * 0.319, 1.0)
			var pos := Vector2(974 + sin(i * 42.0 + _time) * (112 if memory else 360), 426 - progress * 416)
			var level := sin(progress * PI)
			_glow(pos, 18, color, level * 0.58)
			draw_circle(pos, 3.2 * level, Color(color.lightened(0.7), level), true, -1, true)
	if winter:
		for x in [712, 1245]:
			_glow(Vector2(x, 146), 130, WARM, 0.27 + 0.047 * sin(_time * 3.8 + x))
	_glow(Vector2(1784, 201), 96, WARM, 0.19 + 0.048 * sin(_time * 5.2))
	draw_set_transform(Vector2.ZERO)


func _glow(center: Vector2, radius: float, color: Color, strength: float) -> void:
	var extent := Vector2.ONE * radius
	draw_texture_rect(_light, Rect2(center - extent, extent * 2.0), false, Color(color, strength))


func _window() -> void:
	var rain := weather == "rain"
	var haze := Color("2139606b") if rain else Color("5984ae33")
	for pane in [Rect2(85, 68, 105, 190), Rect2(215, 83, 95, 188)]:
		draw_rect(pane, haze)
	for i in (84 if rain else 75):
		var speed := (0.77 + (i % 11) * 0.054) * (376.0 if rain else 33.0)
		var y := fposmod(i * 63.51 + _time * speed, WINDOW.size.y)
		var wind := -y * 0.24 if rain else 13.0 * sin(i + _time * 1.37) - y * 0.27
		var point := WINDOW.position + Vector2(fposmod(i * 107.75 + wind, WINDOW.size.x), y)
		# The wooden bars and the casement remain in front of the passing weather.
		if point.x > 187 and point.x < 218 or point.x > 129 and point.x < 145:
			continue
		if point.y < 65 + 0.13 * (point.x - 85) or point.y > 169 and point.y < 193:
			continue
		var stroke := Color(0.91, 0.97, 1, 0.50 + (i % 5) * 0.095)
		if rain:
			draw_line(point, point + Vector2(-4, 15 + i % 8), stroke, 1.8, true)
		else:
			draw_circle(point, 1.3 + i % 3, stroke, true, -1, true)
