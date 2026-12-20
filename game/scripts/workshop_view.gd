class_name WorkshopView
extends Control
## The illustrated shop is a second way to select the three existing display slots.

signal slot_selected(index: int)

const ROOMS := ["res://assets/werkstatt.png", "res://assets/werkstatt-summer.png",
	"res://assets/werkstatt-autumn.png", "res://assets/werkstatt-winter.png"]
const INK := Color("472620")
const GOLD := Color("ffcd74")
const IVORY := Color("fff3cf")
const CENTERS := [0.19, 0.5, 0.81]

var state: GameState
var world_id: String
var _background: Texture2D
var _glow: GradientTexture2D
var _buttons: Array[Button] = []
var _art: Array[FurnitureArt] = []
var _names: Array[String] = []
var _prices: Array[String] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clip_contents = true
	var season := Seasons.index(state.data.worlds[world_id].day)
	_background = load(ROOMS[season])
	var radial := Gradient.new()
	radial.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	radial.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.36), Color(1, 1, 1, 0)])
	_glow = GradientTexture2D.new()
	_glow.gradient = radial
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.5)
	_glow.fill_to = Vector2(1, 0.5)
	var air := WorkshopAir.new(state, world_id, _glow)
	add_child(air)
	if air.memory:
		self_modulate = Color("c2c6fa")
	elif air.fair:
		self_modulate = Color("ffedce")
	elif air.weather == "rain":
		self_modulate = Color("d6dfff")
	for index in 2:
		var id: String = state.data.restoration.decor[world_id][index]
		if id == "":
			continue
		var decor := FurnitureArt.new()
		decor.name = "Decoration_%d" % index
		decor.prototype = WeeklyMarket.piece(state, id)
		add_child(decor)
		var x := 0.065 if index == 0 else 0.935
		decor.set_anchor(SIDE_LEFT, x - 0.058)
		decor.set_anchor(SIDE_RIGHT, x + 0.058)
		decor.set_anchor(SIDE_TOP, 0.315)
		decor.set_anchor(SIDE_BOTTOM, 0.555)
	var blank := StyleBoxEmpty.new()
	for index in 3:
		var slot: Variant = state.data.worlds[world_id].display[index]
		var art := FurnitureArt.new()
		art.name = "WorkshopItem_%d" % index
		_art.append(art)
		if slot != null:
			art.prototype = state.data.prototypes[slot.prototype_id]
		_names.append(GameCatalog.name_for(art.prototype.recipe_id) if slot != null else "Freier Platz")
		_prices.append(UiHelpers.money(slot.price_minor, world_id == "fantasy") if slot != null else "")
		var button := Button.new()
		button.name = "WorkshopSlot_%d" % index
		button.accessibility_name = ("Platz %d · %s %s" % [index + 1, _names[index], _prices[index]]).strip_edges()
		if TradeRules.is_unique(art.prototype):
			button.accessibility_name += " · Einzelstück"
		button.tooltip_text = button.accessibility_name + " · Bearbeiten"
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for style in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			button.add_theme_stylebox_override(style, blank)
		button.pressed.connect(func() -> void: slot_selected.emit(index))
		button.mouse_entered.connect(queue_redraw)
		button.mouse_exited.connect(queue_redraw)
		button.focus_entered.connect(queue_redraw)
		button.focus_exited.connect(queue_redraw)
		_buttons.append(button)
		add_child(button)
		button.add_child(art)
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	custom_minimum_size.y = clampf(roundf(size.x / 2.2), 322, 562)
	for index in _buttons.size():
		var button := _buttons[index]
		button.size = Vector2(size.x * 0.3, size.y * 0.75)
		button.position = Vector2(size.x * CENTERS[index] - button.size.x * 0.5, size.y * 0.25)
		var art := _art[index]
		var height := 0.495
		match art.prototype.get("recipe_id"):
			"wooden_chest": height = 0.405
			"side_table": height = 0.43
		art.size = Vector2(button.size.x, size.y * height)
		art.position = Vector2(0, size.y * 0.45 - art.size.y * 0.82)
	queue_redraw()


func _draw() -> void:
	if not is_node_ready() or size.x < 1:
		return
	if _background:
		draw_texture_rect(_background, Rect2(Vector2.ZERO, size), false)
	else:
		draw_rect(Rect2(Vector2.ZERO, size), Color("b47443"))
	var magic := world_id == "fantasy"
	if magic:
		_portal()
	for index in _buttons.size():
		var center := Vector2(size.x * CENTERS[index], size.y * 0.70)
		var active := _buttons[index].has_focus() or _buttons[index].is_hovered()
		var empty := _prices[index].is_empty()
		_rug(center, magic, active)
		if empty:
			_add_mark(center, active)
		elif TradeRules.is_unique(_art[index].prototype):
			_unique_banner(Vector2(center.x, size.y * 0.23))
		_tag(index, active, empty)


func _unique_banner(center: Vector2) -> void:
	var h := clampf(size.y * 0.074, 25, 34)
	var w := h * 5.2
	var ribbon := StyleBoxFlat.new()
	ribbon.bg_color = Color("61304a")
	ribbon.set_corner_radius_all(roundi(h * 0.5))
	ribbon.set_border_width_all(2)
	ribbon.border_color = GOLD
	ribbon.shadow_size = 4
	ribbon.shadow_color = Color(0.21, 0.05, 0.03, 0.7)
	draw_style_box(ribbon, Rect2(center - Vector2(w, h) * 0.5, Vector2(w, h)))
	for side in [-1, 1]:
		_star(center + Vector2(side * (w - h) * 0.5, 0), Vector2(0.17, 0.28) * h, GOLD)
	_text("Einzelstück", center, w - h * 1.6, int(h * 0.60), IVORY)


func _portal() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.23, 0.14, 0.60, 0.19))
	var center := size * Vector2(0.521, 0.32)
	_bloom(center, size * Vector2(0.29, 0.76), Color(0.27, 0.69, 1.0, 0.45))
	_bloom(center, size * Vector2(0.05, 0.57), Color(0.60, 1.0, 1.0, 0.66))
	_bloom(size * Vector2(0.521, 0.54), size * Vector2(0.26, 0.17), Color(0.22, 0.93, 1.0, 0.55))
	for i in 34:
		var angle := i * 2.39996
		var p := center + size * Vector2(0.111 * sin(angle), 0.283 * cos(angle)) * (0.50 + 0.45 * sin(i * 5.2))
		var radius := size.y * (0.004 + 0.0025 * cos(i * 14.3))
		_bloom(p, Vector2.ONE * radius * 9, Color(0.45, 0.93, 1, 0.70))
		_star(p, Vector2(radius, radius * 1.45), Color("dbffff"))


func _bloom(center: Vector2, dimensions: Vector2, tint: Color) -> void:
	draw_texture_rect(_glow, Rect2(center - dimensions * 0.5, dimensions), false, tint)


func _star(center: Vector2, radius: Vector2, tint: Color) -> void:
	var points := PackedVector2Array()
	for i in 8:
		points.append(center + Vector2.from_angle(PI * i / 4.0) * radius * (1.0 if i % 2 == 0 else 0.31))
	draw_colored_polygon(points, tint)


func _ellipse(center: Vector2, radius: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 97:
		points.append(center + Vector2.from_angle(i * TAU / 96.0) * radius)
	return points


func _rug(center: Vector2, magic: bool, active: bool) -> void:
	var radius := size * Vector2(0.134, 0.094)
	var weave := Color("63568d") if magic else Color("24716a")
	var trim := IVORY if active else GOLD
	_bloom(center + Vector2(0, 6), radius * Vector2(2.64, 2.66), Color(0.12, 0.03, 0, 0.9))
	var rim := _ellipse(center, radius)
	var colors := PackedColorArray()
	for p in rim:
		var t := (p.y - center.y) / radius.y
		colors.append(weave.lerp(weave.darkened(0.48), 0.5 - 0.5 * t))
	draw_polyline(_ellipse(center + Vector2(0, 2), radius), INK, 5, true)
	draw_polygon(rim, colors)
	draw_polyline(rim, trim, 3.0 if active else 1.8, true)
	draw_polyline(_ellipse(center, radius * 0.92), Color(trim, 0.88), 1.1, true)
	draw_polyline(_ellipse(center, radius * 0.76), Color(trim, 0.62), 1.2, true)
	for i in 36:
		var angle := i * TAU / 36.0
		var p := center + Vector2.from_angle(angle) * radius * 0.84
		if i % 3 == 0:
			_star(p, Vector2(5, 2.5), trim)
		else:
			draw_circle(p, 1.1, Color(trim, 0.85), true, -1, true)


func _add_mark(center: Vector2, active: bool) -> void:
	var r := clampf(size.y * 0.056, 15, 30)
	var p := center - Vector2(0, r * 0.22)
	_bloom(p, Vector2.ONE * r * 3.9, Color(1.0, 0.92, 0.63, 0.62 if active else 0.23))
	draw_circle(p + Vector2(0, 2.5), r + 1.6, INK, true, -1, true)
	draw_circle(p, r, IVORY if active else GOLD, true, -1, true)
	draw_circle(p, r - 3.5, INK, false, 1.2, true)
	for direction in [Vector2.RIGHT, Vector2.UP]:
		draw_line(p - direction * r * 0.5, p + direction * r * 0.5, INK, r * 0.17, true)


func _tag(index: int, active: bool, empty: bool) -> void:
	var w := minf(270, size.x * 0.282)
	var h := clampf(size.y * 0.165, 52, 74)
	var pos := Vector2(size.x * CENTERS[index] - w * 0.5, size.y * 0.896 - h * 0.5).round()
	var plate := StyleBoxFlat.new()
	plate.set_corner_radius_all(10)
	plate.set_border_width_all(3 if active else 2)
	plate.border_color = Color("fffcd4") if active else Color("71391e")
	plate.bg_color = Color("fff9dd") if active else Color("ffebbf")
	plate.shadow_size = 6
	plate.shadow_offset = Vector2(0, 3)
	plate.shadow_color = Color(0.23, 0.07, 0.02, 0.5)
	draw_style_box(plate, Rect2(pos, Vector2(w, h)))
	if active:
		var ring := StyleBoxFlat.new()
		ring.set_corner_radius_all(13)
		ring.draw_center = false
		ring.set_border_width_all(3)
		ring.border_color = Color("256969") if world_id == "real" else Color("543877")
		draw_style_box(ring, Rect2(pos, Vector2(w, h)).grow(3))
	var r := h * 0.273
	var badge := pos + Vector2(r + 10, h * 0.5)
	var accent := Color("4c3861") if world_id == "fantasy" else Color("184843")
	draw_circle(badge, r + 1.7, Color("b58034"), true, -1, true)
	draw_circle(badge, r, accent, true, -1, true)
	_text(str(index + 1), badge, r * 1.6, int(r * 1.15), IVORY)
	var left := 2 * r + 13
	var width := w - left - 8
	var center := pos + Vector2(left + width * 0.5, h * 0.5)
	var offset := 0.0 if empty else h * 0.185
	_text(_names[index], center - Vector2(0, offset), width, int(h * 0.30), INK)
	if not empty:
		_text(_prices[index], center + Vector2(0, offset), width, int(h * 0.29), accent)


func _text(value: String, center: Vector2, width: float, font_size: int, color: Color) -> void:
	var font := get_theme_default_font()
	while font_size > 9 and font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width:
		font_size -= 1
	var baseline := 0.5 * (font.get_ascent(font_size) - font.get_descent(font_size))
	draw_string(font, (center + Vector2(-width * 0.5, baseline)).round(), value, HORIZONTAL_ALIGNMENT_CENTER, width, font_size, color)
