class_name CityMap
extends Control

signal location_selected(id: String)

const MAPS := {
	"real": ["stadt-alltag-fruehling", "stadt-alltag", "stadt-alltag-herbst", "stadt-alltag-winter"],
	"fantasy": ["stadt-magie", "stadt-magie-sommer", "stadt-magie-herbst", "stadt-magie-winter"]
}
const LIGHTS := [Color("ffe2ee"), Color("fff6ad"), Color("ffbb50"), Color.WHITE]
# Doorsteps in the two paintings, in GameState.LOCATIONS order.
const TOWN := [Vector2(0.21, 0.35), Vector2(0.50, 0.35), Vector2(0.80, 0.35), Vector2(0.28, 0.87), Vector2(0.73, 0.87)]
const MAGIC := [Vector2(0.19, 0.35), Vector2(0.49, 0.35), Vector2(0.80, 0.35), Vector2(0.30, 0.88), Vector2(0.74, 0.88)]

var fantasy := false
var day := 1
var _background: Texture2D
var unrest := 0
var selected := ""
var _buttons: Array[Button] = []
var _signs: Array[PanelContainer] = []
var _elapsed := 0.0
var _painting := Rect2()


static func texture_for(world: String, date: int = 1) -> Texture2D:
	return load("res://assets/%s.png" % MAPS[world][Seasons.index(date)])


func _ready() -> void:
	_background = texture_for("fantasy" if fantasy else "real", day)
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	custom_minimum_size = Vector2(0, 280)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clip_contents = true
	resized.connect(_layout)
	for id in GameState.LOCATIONS:
		var button := UiHelpers.button(self, "", "Map_" + id, _select.bind(id))
		button.accessibility_name = UiHelpers.LOCATION_NAMES[id]
		button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		for key in ["normal", "pressed", "hover", "focus"]:
			button.add_theme_stylebox_override(key, StyleBoxEmpty.new())
		var sign := PanelContainer.new()
		sign.mouse_filter = MOUSE_FILTER_IGNORE
		button.add_child(sign)
		var label := UiHelpers.label(sign, UiHelpers.LOCATION_NAMES[id], 19)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.mouse_filter = MOUSE_FILTER_IGNORE
		_buttons.append(button)
		_signs.append(sign)
		button.focus_entered.connect(_style)
		button.focus_exited.connect(_style)
		button.mouse_entered.connect(_style)
		button.mouse_exited.connect(_style)
	_style()
	_layout.call_deferred()


func select_weekly() -> void:
	_select("weekly")


func _select(id: String) -> void:
	selected = id
	_style()
	location_selected.emit(id)


func _style() -> void:
	for i in _buttons.size():
		var active: bool = selected == GameState.LOCATIONS[i]
		var highlighted := _buttons[i].is_hovered() or _buttons[i].has_focus()
		var ink := Color("332950") if fantasy else Color("153e31")
		var paper := Color("fff3d7")
		var style := StyleBoxFlat.new()
		style.bg_color = ink if active else paper
		style.border_color = Color("f5b949") if highlighted or active else ink
		style.set_border_width_all(3 if highlighted else 2)
		style.set_corner_radius_all(10)
		style.shadow_color = Color(0.1, 0.05, 0.05, 0.55)
		style.shadow_size = 5
		style.shadow_offset = Vector2(0, 3)
		_signs[i].add_theme_stylebox_override("panel", style)
		var label := _signs[i].get_child(0) as Label
		label.text = ("✓  " if active else "") + UiHelpers.LOCATION_NAMES[GameState.LOCATIONS[i]]
		label.add_theme_color_override("font_color", paper if active else ink)


func _layout() -> void:
	var points := MAGIC if fantasy else TOWN
	# Keep both banks visible and avoid stretching the painting on wide or tall screens.
	var extent := Vector2(minf(size.x, size.y * 1.55), minf(size.y, size.x / 1.36))
	_painting = Rect2((size - extent) * 0.5, extent)
	for i in _buttons.size():
		var area := extent * Vector2(0.28 if i < 3 else 0.37, 0.31)
		_buttons[i].size = area
		_buttons[i].position = _painting.position + points[i] * extent - Vector2(area.x / 2, area.y - 22)
		var sign := _signs[i]
		sign.size = Vector2(clampf(extent.x * 0.215, 164, 205), 44)
		sign.position = Vector2((area.x - sign.size.x) / 2, area.y - sign.size.y)
	queue_redraw()


func _process(delta: float) -> void:
	var frame := int(_elapsed * 24)
	_elapsed += delta
	if int(_elapsed * 24) != frame:
		queue_redraw()


func _draw() -> void:
	draw_texture_rect(_background, _painting, false)
	var storm := unrest > ChaosRules.ATTENTION_MAX
	var season := Seasons.index(day)
	var drift := -0.022 if storm or season == Seasons.SUMMER else 0.045
	if storm:
		draw_rect(_painting, Color(0.15, 0.06, 0.23, 0.39 if unrest > 70 else 0.23))
	# Keep ambient movement independent of the simulation's random sequence.
	for i in (38 if storm else 24):
		var t := _elapsed * (1.0 + 0.1 * (i % 5))
		var pos := _painting.position + _painting.size * Vector2(fposmod(i * 0.38197 + t * (0.045 if storm else 0.008), 1.0),
			fposmod(i * 0.14217 + t * drift + 0.016 * sin(t + i), 1.0))
		var light: Color = Color("ff9751") if storm else LIGHTS[season]
		light.a = 0.52 + 0.38 * sin(t * 2 + i)
		if storm:
			draw_line(pos, pos + Vector2(6, -3), light, 2, true)
		elif season in [Seasons.SPRING, Seasons.AUTUMN]:
			draw_line(pos, pos + Vector2(4, 2 * sin(t + i)), light, 2.5, true)
		else:
			draw_circle(pos, 1.7, light, true, -1.0, true)
