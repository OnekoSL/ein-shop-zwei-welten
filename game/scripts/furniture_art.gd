class_name FurnitureArt
extends Control
## An illustrated furniture miniature. All drawing uses the prototype's materials,
## so already built items and the crafting preview share the very same appearance.

const WOOD := {
	# Sunlit edge, heartwood, shaded side, ink.
	"pine": ["ffedaf", "eca54f", "a9552b", "54291d"],
	"oak": ["ffce82", "b76532", "71321e", "391c19"],
	"beech": ["ffdbc0", "e28969", "a84635", "552227"],
	"spruce": ["fffad1", "f7d999", "c48851", "68402b"],
	"ironwood": ["d8a57e", "815160", "492939", "2c1628"],
	"moonwood": ["e3ffff", "90b7de", "5965a6", "25264e"],
	"ebony": ["d8b8b2", "44374b", "241b2f", "160f1d"],
	"dragonwood": ["ffd467", "cf452a", "801a32", "3e1424"]
}
const FABRIC := {
	"linen": ["fffbdd", "f6d69d", "b16a4e"],
	"cotton": ["d6fff5", "5ab4aa", "225969"],
	"velvet": ["ffbb86", "c6394f", "651631"],
	"wool": ["fff4b1", "e99645", "923d31"],
	"spider_silk": ["fff0ff", "b095dc", "543989"],
	"fairy_silk": ["ffffea", "76e8ee", "3973c2"],
	"cashmere": ["fffbe3", "ef9bb0", "913b64"],
	"phoenix_silk": ["fffdb0", "ff8027", "bb1643"]
}
const METAL := {
	"real_iron_nails": "8b8180", "steel_nails": "7ca0bd", "stainless_nails": "e3f0f3",
	"fantasy_iron_nails": "d48347", "magic_nails": "44e8db", "rune_nails": "cb8bff",
	"titanium": "aab4cf", "mithril": "38db9b", "amber": "ff8b0d", "star_crystal": "2f9cff"
}
const GOLD := Color("efad46")
const GLINT := Color("fff7bd")
const BRONZE := Color("934424")
const ACROSS := Vector2(1.0, 0.19)
const BACK := Vector2(0.61, -0.34)

var prototype: Dictionary = {}:
	set(value):
		prototype = value
		queue_redraw()

var _light: Color
var _wood: Color
var _shade: Color
var _ink: Color
var _fabric: Color
var _fold: Color
var _silk: Color
var _metal: Color
var _enchanted: bool
var _faceted: bool
var _embroidered: bool
var _origin: Vector2
var _plane := Transform2D.IDENTITY


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var recipe: String = prototype.get("recipe_id", "")
	if RestorationRules.is_find(recipe):
		recipe = RestorationRules.GOODS[recipe.trim_prefix("restored_")][1]
	if (not recipe in GameCatalog.RECIPES and recipe not in ["door", "mirror", "cabinet"]) or size.x <= 0 or size.y <= 0:
		return
	var timber := "pine"
	var fabric := "linen"
	var nail := "real_iron_nails"
	for id in prototype.get("material_ids", []):
		if id in WOOD:
			timber = id
		elif id in FABRIC:
			fabric = id
		elif id in METAL:
			nail = id
	_light = Color(WOOD[timber][0])
	_wood = Color(WOOD[timber][1])
	_shade = Color(WOOD[timber][2])
	_ink = Color(WOOD[timber][3])
	_silk = Color(FABRIC[fabric][0])
	_fabric = Color(FABRIC[fabric][1])
	_fold = Color(FABRIC[fabric][2])
	_metal = Color(METAL[nail])
	_enchanted = nail in ["rune_nails", "magic_nails", "mithril", "star_crystal"]
	_faceted = GameCatalog.is_exotic(nail)
	_embroidered = GameCatalog.is_exotic(fabric)
	var bounds := Vector2(208, 244)
	_origin = Vector2(14, 213)
	if recipe in ["cabinet", "mirror", "door"]:
		bounds = Vector2(220, 268)
		_origin = Vector2(20, 224)
	elif recipe == "side_table":
		bounds = Vector2(224, 206)
		_origin = Vector2(16, 164)
	elif recipe == "wooden_chest":
		bounds = Vector2(238, 198)
		_origin = Vector2(14, 156)
	elif recipe == "bookshelf":
		bounds = Vector2(206, 276)
		_origin = Vector2(16, 236)
	elif recipe == "desk":
		bounds = Vector2(260, 231)
		_origin = Vector2(17, 185)
	elif recipe == "canopy_bed":
		bounds = Vector2(276, 294)
		_origin = Vector2(20, 254)
	elif recipe == "rocking_chair":
		bounds = Vector2(260, 264)
		_origin = Vector2(34, 215)
	var factor := minf(size.x / bounds.x, size.y / bounds.y)
	draw_set_transform((size - bounds * factor) * 0.5, 0, Vector2.ONE * factor)
	_plane = Transform2D.IDENTITY
	match recipe:
		"kitchen_chair", "padded_chair": _chair(recipe == "padded_chair")
		"side_table": _table()
		"wooden_chest": _chest()
		"bookshelf": _bookshelf()
		"desk": _desk()
		"canopy_bed": _canopy_bed()
		"rocking_chair": _chair(true, true)
		"cabinet", "mirror", "door": _antique(recipe)
	if prototype.get("damage", false):
		_plane = Transform2D.IDENTITY
		var at := bounds * Vector2(0.47, 0.53)
		var crack := PackedVector2Array([at + Vector2(-14, -30), at + Vector2(6, -8), at + Vector2(-6, -5), at + Vector2(12, 21), at + Vector2(8, 24), at + Vector2(22, 38)])
		_line(crack, _light, 6)
		_line(crack, _ink, 3.8)
		for p in [Vector2(12, -6), Vector2(-5, 6), Vector2(7, 18)]:
			_oval(at + p, 2.4, 2, _ink)
	elif TradeRules.is_unique(prototype) or RestorationRules.is_find(prototype.get("recipe_id")):
		_plane = Transform2D.IDENTITY
		_glint(Vector2(24, 55), 12)
		_glint(Vector2(38, 38), 5)
		_glint(Vector2(bounds.x - 19, 62), 8)


func _antique(recipe: String) -> void:
	var deep := 62 if recipe == "cabinet" else 14
	_shadow(134, deep)
	_board(1, 0, 15, 140, deep, 11)
	_face(138, 0, 202, BACK)
	_panel(Rect2(0, 0, deep, 189), 3, _shade, 2, _wood)
	if deep > 20:
		_panel(Rect2(6, 12, deep - 14, 158), 4, _wood, 2, _shade)
	_face(5, 0, 202)
	_panel(Rect2(0, 0, 133, 188), 4, _wood, 2, _shade)
	_grain(Rect2(4, 4, 125, 179), 16, true)
	if recipe == "mirror":
		_oval(Vector2(66, 94), 59, 85, GOLD, 2, BRONZE)
		_oval(Vector2(66, 94), 52, 78, Color("253362"), 2, Color("87eceb"))
		_oval(Vector2(67, 93), 46, 72, Color("66b0d7"), 1, Color("f5e6f4"))
		for i in 3:
			_glint(Vector2(39 + 22 * i, 75 + 18 * sin(i * 4.0)), 4 + 2 * i)
		_line([Vector2(34, 123), Vector2(85, 37)], Color("aaffffff"), 4)
		_line([Vector2(42, 131), Vector2(91, 48)], Color("99ffffff"), 2)
	elif recipe == "door":
		_panel(Rect2(8, 7, 117, 171), 9, _shade, 3, _wood)
		for i in 5:
			_panel(Rect2(12 + 22 * i, 12, 21, 161), 2, Color("236169"), 1.2, Color("153847"))
		_rosette(Vector2(66, 45), 20)
		for y in [34, 138]:
			_panel(Rect2(3, y, 34, 9), 3, GOLD, 1.7, BRONZE)
		_oval(Vector2(96, 95), 9, 9, GLINT, 2, BRONZE)
		_glint(Vector2(66, 45), 11)
	else:
		for i in 2:
			var x := 4 + i * 64
			_panel(Rect2(x, 6, 60, 176), 5, _light, 2, _wood)
			_panel(Rect2(x + 5, 12, 50, 164), 5, _wood, 1.6, _shade)
			_grain(Rect2(x + 8, 16, 44, 153), 15)
			_rosette(Vector2(x + 30, 50), 13)
			_oval(Vector2(57 + i * 18, 94), 4, 6, GLINT, 2, GOLD)
	_board(-1, -3, 214, 145, deep + 5, 12)


func _glint(center: Vector2, radius: float) -> void:
	_oval(center, radius, radius, Color(GOLD, 0.19))
	var points := PackedVector2Array()
	for i in 8:
		var ray := Vector2.from_angle(PI * i / 4.0) * Vector2(0.82, 1.28)
		points.append(center + ray * radius * (1.0 if i % 2 == 0 else 0.25))
	_shape(points, Color.WHITE, 0, GOLD)


func _at(x: float, z: float, height: float) -> Vector2:
	return _origin + ACROSS * x + BACK * z + Vector2.UP * height


# Sketch on front, side and upper faces in their own local coordinates.
func _face(x: float, z: float, height: float, axis := ACROSS) -> void:
	_plane = Transform2D(axis, Vector2.DOWN, _at(x, z, height))


func _top(x: float, z: float, height: float) -> void:
	_plane = Transform2D(ACROSS, BACK, _at(x, z, height))


func _line(points: PackedVector2Array, tint: Color, width := 1.2) -> void:
	draw_polyline(_plane * points, tint, width, true)


func _shape(points: PackedVector2Array, tint: Color, stroke := 1.8, end := Color.TRANSPARENT) -> void:
	if end.a == 0:
		draw_colored_polygon(_plane * points, tint)
	else:
		var colors := PackedColorArray()
		var low := INF
		var high := -INF
		for p in points:
			low = minf(low, p.y)
			high = maxf(high, p.y)
		for p in points:
			colors.append(tint.lerp(end, (p.y - low) / maxf(high - low, 0.1)))
		draw_polygon(_plane * points, colors)
	if stroke > 0:
		_line(points + PackedVector2Array([points[0]]), _ink, stroke)


func _oval(center: Vector2, rx: float, ry: float, tint: Color, stroke := 0.0, end := Color.TRANSPARENT) -> void:
	var points := PackedVector2Array()
	for i in 24:
		var angle := TAU * i / 24.0
		points.append(center + Vector2(rx * cos(angle), ry * sin(angle)))
	_shape(points, tint, stroke, end)


func _panel(rect: Rect2, radius: float, tint: Color, stroke := 1.8, end := Color.TRANSPARENT) -> void:
	var corners := [rect.position + Vector2(radius, radius), Vector2(rect.end.x - radius, rect.position.y + radius),
		rect.end - Vector2(radius, radius), Vector2(rect.position.x + radius, rect.end.y - radius)]
	var points := PackedVector2Array()
	for i in 4:
		for step in 5:
			var angle := PI + (i + step * 0.25) * PI * 0.5
			points.append(corners[i] + Vector2(cos(angle), sin(angle)) * radius)
	_shape(points, tint, stroke, end)


func _grain(rect: Rect2, count: int, knot := false) -> void:
	# Broken twin strokes follow the grain. Vary them with location, never frame time.
	for i in count:
		var pts := PackedVector2Array()
		var seed_value := 7.3 * i + _plane.origin.x
		var start := 0.06 + 0.16 * sin(seed_value) ** 2
		var length := 0.38 + 0.34 * cos(seed_value * 3.2) ** 2
		for j in 17:
			var u := start + length * j / 16.0
			var wave := sin(13 * u + seed_value) * 0.20 + cos(22 * u - seed_value) * 0.09
			pts.append(rect.position + rect.size * Vector2(u, (i + 0.5 + wave) / count))
		_line(pts, Color(_ink, 0.26), 0.95)
		if i % 2 == 0:
			for j in pts.size():
				pts[j].y -= 1.4
			_line(pts, Color(_light, 0.55), 0.85)
	if knot:
		var center := rect.position + rect.size * Vector2(0.27, 0.55)
		_oval(center, 10, 3.5, Color(_light, 0.4))
		_oval(center, 8, 2.8, Color(_ink, 0.24))
		_oval(center, 5, 1.8, Color(_wood, 0.8))
		_oval(center + Vector2(1, 0), 2.5, 1.1, Color(_ink, 0.65))


func _shadow(width: float, depth: float) -> void:
	var center := _at(width * 0.5, depth * 0.5, 0)
	for i in 7:
		_oval(center + Vector2(2, 1), width * 0.65 - i * 5, 23 - i * 2.2, Color(0.19, 0.08, 0.10, 0.065))


func _pin(p: Vector2, radius := 3.0) -> void:
	if _faceted:
		var v := Vector2.UP * radius * 1.6
		var h := Vector2.RIGHT * radius * 1.35
		_shape([p + v, p + h, p - v, p - h], GOLD, 1.2)
		v *= 0.77
		h *= 0.77
		_shape([p + v, p + h, p - v, p - h], _metal.lightened(0.4), 0, _metal.darkened(0.54))
		_shape([p + v, p - h, p], Color.WHITE, 0, _metal)
		if _enchanted:
			_oval(p, radius * 2.4, radius * 2.4, Color(_metal, 0.24))
		return
	_oval(p + Vector2(0, 1.2), radius + 0.6, radius + 0.4, _ink)
	_oval(p, radius, radius, _metal.lightened(0.55), 0.9, _metal.darkened(0.4))
	_oval(p - Vector2(0.3, 0.35) * radius, radius * 0.4, radius * 0.3, Color.WHITE)
	if _enchanted:
		_oval(p, radius * 1.9, radius * 1.9, Color(_metal, 0.25))


func _rosette(p: Vector2, radius: float) -> void:
	for i in 8:
		var axis := Vector2.from_angle(PI * i * 0.25)
		var side := axis.orthogonal() * radius * 0.23
		var mid := p + axis * radius * 0.58
		_shape([p, mid + side, p + axis * radius, mid - side], GLINT, 0.8, GOLD)
	_pin(p, radius * 0.31)


func _leg(x: float, z: float, height: float, width: float, flare: float) -> void:
	_plane = Transform2D.IDENTITY
	var foot := _at(x, z, 0) + Vector2(flare, 0)
	_oval(foot + Vector2(2, 0), width + 4, 3.2, Color(_ink, 0.32))
	# Mirrored turned profiles, with a bright, thin edge on the lit side.
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var shine := PackedVector2Array()
	var shadow := PackedVector2Array()
	for pair in [[0, 0.67], [0.05, 0.82], [0.12, 0.87], [0.18, 0.58], [0.24, 0.66],
			[0.62, 0.83], [0.67, 1.0], [0.75, 0.98], [0.80, 0.75], [0.86, 1.0], [1, 1.0]]:
		var p := foot.lerp(_at(x, z, height), pair[0])
		var radius: float = pair[1] * width * 0.5
		left.append(p - Vector2(radius, 0))
		right.append(p + Vector2(radius, 0))
		shine.append(p - Vector2(radius * 0.59, 0))
		shadow.append(p + Vector2(radius * 0.23, 0))
	left.reverse()
	_shape(right + left, _shade, 2.1, _wood)
	_line(shine, Color(_light, 0.82), 1.8)
	shadow.reverse()
	_shape(right + shadow, Color(_ink, 0.38), 0)
	for i in [3, 5, 8]:
		_line([left[-1 - i], right[i]], _ink, 1.4)
		_line([left[-1 - i] + Vector2.DOWN * 1.5, right[i] + Vector2.DOWN * 1.5], _light, 1.0)


func _board(x: float, z: float, height: float, w: float, d: float, thickness: float, planks := 1) -> void:
	_face(x + w, z, height, BACK)
	_panel(Rect2(0, 0, d, thickness), 1.2, _wood, 2.1, _shade)
	_face(x, z, height)
	_panel(Rect2(0, 0, w, thickness), 1.4, _light, 2.1, _shade)
	_line([Vector2(3, 3), Vector2(w - 3, 3)], _light, 1.7)
	_top(x, z, height)
	_panel(Rect2(0, 0, w, d), 4, _light, 2.0, _wood)
	for i in planks:
		var step := d / planks
		_grain(Rect2(2, i * step + 3, w - 4, step - 6), 4 if planks > 1 else 12, i == 0)
		if i > 0:
			_line([Vector2(1, i * step), Vector2(w - 1, i * step)], _shade, 1.5)
			_line([Vector2(3, i * step - 2), Vector2(w - 3, i * step - 2)], _light)
	_line([Vector2(3, d - 5), Vector2(3, 4), Vector2(w - 6, 4)], _light, 2.2)


func _chair(padded: bool, rocking := false) -> void:
	_shadow(120, 94)
	if rocking:
		_runner(10)
		_runner(110)
	for z in [80, 12]:
		_leg(108, z, 82, 17, 4)
		_leg(12, z, 82, 17, -4)
	if rocking:
		_armrest(6)
	_face(12, 12, 36)
	_panel(Rect2(0, 0, 96, 7), 2, _wood, 1.6, _shade)
	_face(108, 12, 38, BACK)
	_panel(Rect2(0, 0, 68, 7), 2, _shade, 1.5)
	_face(8, 8, 78)
	_panel(Rect2(0, 0, 104, 13), 2, _shade, 2, _wood)
	_grain(Rect2(0, 0, 104, 13), 2)
	_face(112, 8, 78, BACK)
	_panel(Rect2(0, 0, 74, 13), 2, _shade, 2)
	_board(0, 0, 88, 120, 94, 11, 4)
	for x in [9, 111]:
		_face(x, 81, 170)
		_panel(Rect2(-7, 0, 14, 82), 3, _wood, 2.1, _shade)
		_line([Vector2(-4, 3), Vector2(-4, 79)], _light, 1.6)
		_oval(Vector2.ZERO, 9.5, 8.5, _light, 2, _shade)
		_oval(Vector2(-3, -3), 3.7, 2.5, _light)
	_face(9, 81, 166)
	if padded:
		_panel(Rect2(4, 6, 94, 71), 10, _shade, 2.2)
		_panel(Rect2(8, 9, 86, 65), 10, _silk, 2.0, _fold)
		_panel(Rect2(11, 13, 80, 58), 8, _fabric.lightened(0.16), 1, _fabric)
		for row in 2:
			for column in 3:
				var button := Vector2(24 + row * 8 + column * 23, 30 + row * 21)
				for direction in [Vector2(1, 1), Vector2(-1, 1)]:
					_line([button - direction * 9, button, button + direction * 9], Color(_fold, 0.5))
				_oval(button, 4.5, 4.5, _fold, 0, _silk)
				_oval(button, 2.7, 2.7, _silk, 1, _fabric)
	else:
		for x in [18, 84]:
			_panel(Rect2(x - 5, 13, 10, 58), 2, _wood, 1.8, _shade)
			_line([Vector2(x - 3, 17), Vector2(x - 3, 67)], _light)
		_shape([Vector2(33, 17), Vector2(69, 17), Vector2(62, 37), Vector2(60, 53), Vector2(68, 72),
			Vector2(34, 72), Vector2(42, 53), Vector2(40, 37)], _light, 2, _shade)
		_rosette(Vector2(51, 43), 9)
		_panel(Rect2(4, 62, 94, 11), 2, _wood, 1.7, _shade)
		_line([Vector2(5, 64), Vector2(97, 64)], _light)
	# Carved crest rising above the backrest.
	_shape([Vector2(3, 0), Vector2(21, -1), Vector2(37, -8), Vector2(51, -10),
		Vector2(65, -8), Vector2(81, -1), Vector2(99, 0), Vector2(99, 19), Vector2(76, 17),
		Vector2(51, 14), Vector2(26, 17), Vector2(3, 19)], _light, 2.4, _wood)
	_line([Vector2(7, 3), Vector2(22, 2), Vector2(39, -5), Vector2(51, -6), Vector2(66, -4), Vector2(78, 2), Vector2(94, 3)], _light, 2)
	for x in [10, 92]:
		_pin(Vector2(x, 10), 3.2)
	_rosette(Vector2(51, 3), 9)
	if padded:
		_face(120, 0, 103, BACK)
		_panel(Rect2(-1, 0, 82, 15), 5, _fabric, 2.1, _fold)
		_face(0, 0, 103)
		_panel(Rect2(0, 0, 120, 15), 5, _fabric, 2.3, _fold)
		_line([Vector2(4, 9), Vector2(59, 11), Vector2(116, 9)], _silk, 1.5)
		_top(0, 0, 103)
		_panel(Rect2(0, 0, 120, 81), 9, _silk, 2.2, _fold)
		_panel(Rect2(3, 4, 114, 73), 10, _fabric.lightened(0.3), 1.2, _fabric)
		if _embroidered:
			for y in [16, 62]:
				for x in range(20, 109, 16):
					var p := Vector2(x, y)
					_line([p + Vector2(-7, 0), p + Vector2(0, 7), p + Vector2(7, 0),
						p + Vector2(0, -7), p + Vector2(-7, 0)], GLINT, 1.7)
					_oval(p, 2, 2, _fold)
		for x in [25, 60, 95]:
			_oval(Vector2(x, 39), 7, 7, _fold, 0, _silk)
			_oval(Vector2(x, 39), 4, 4, _silk, 1, _fabric)
		if rocking:
			_armrest(114)
	else:
		_top(0, 0, 88)
		for x in [11, 109]:
			_pin(Vector2(x, 12), 3.8)


func _runner(x: float) -> void:
	# Both chair legs sit on a single bowed rail, with a bright edge above it.
	_face(x, 0, 0, BACK)
	var rail := PackedVector2Array()
	for z in range(-48, 153, 5):
		var rise := 0.0034 * (z - 49) ** 2
		rail.append(Vector2(z, -rise + 3))
	var bevel := rail.duplicate()
	for i in bevel.size():
		bevel[i].y += 8
	bevel.reverse()
	_shape(rail + bevel, _light, 2.4, _shade)
	_line(rail, _ink, 3.5)
	for i in rail.size():
		rail[i].y += 2
	_line(rail, _light, 1.8)
	for end in [rail[0], rail[-1]]:
		_oval(end, 6, 5, _light, 1.8, _wood)


func _armrest(x: float) -> void:
	_face(x, 9, 127)
	_panel(Rect2(-5, 0, 10, 42), 4, _light, 2.1, _shade)
	for h in [9, 32]:
		_oval(Vector2(0, h), 7, 3, _wood, 1.4, _shade)
	_face(x, 0, 131, BACK)
	_shape([Vector2(-12, 0), Vector2(8, -2), Vector2(46, 3), Vector2(82, 0), Vector2(82, 8),
		Vector2(45, 11), Vector2(9, 8), Vector2(-13, 11)], _light, 2.3, _shade)
	_line([Vector2(-11, 3), Vector2(7, 1), Vector2(44, 6), Vector2(78, 3)], _light, 2)
	_face(x, -12, 128)
	_oval(Vector2.ZERO, 9, 8, _light, 2, _wood)
	_pin(Vector2.ZERO, 4)


func _table() -> void:
	_shadow(134, 88)
	for z in [78, 10]:
		_leg(123, z, 103, 19, 3)
		_leg(11, z, 103, 19, -3)
		if z == 78:
			_board(8, 7, 29, 118, 74, 8, 3)
	_face(133, 0, 115, BACK)
	_panel(Rect2(0, 0, 87, 30), 2, _wood, 2.2, _shade)
	_grain(Rect2(0, 0, 87, 30), 4)
	_face(0, 0, 115)
	_panel(Rect2(0, 0, 134, 35), 2, _shade, 2.4, _wood)
	_panel(Rect2(13, 4, 108, 27), 2.5, _wood, 1.9, _light)
	_panel(Rect2(17, 7, 100, 19), 2, _light, 1.1, _wood)
	_grain(Rect2(18, 8, 98, 17), 3)
	for x in [7, 127]:
		_pin(Vector2(x, 17), 3)
	_oval(Vector2(67, 16), 13, 7, GLINT, 1.4, BRONZE)
	_oval(Vector2(67, 19), 7, 7, _ink, 1.2)
	_pin(Vector2(67, 17), 6.5)
	_board(-6, -6, 125, 146, 100, 13, 3)
	_top(-6, -6, 125)
	_line([Vector2(10, 10), Vector2(136, 10), Vector2(136, 90), Vector2(10, 90), Vector2(10, 10)], _shade, 1.5)
	for x in [10, 136]:
		for y in [10, 90]:
			_pin(Vector2(x, y), 4)
	_rosette(Vector2(73, 50), 22)


func _chest() -> void:
	_shadow(150, 88)
	for x in [12, 138]:
		for z in [75, 12]:
			_leg(x, z, 21, 21, 0)
	_board(-3, -3, 24, 156, 94, 11)
	for side in [true, false]:
		var width := 88 if side else 150
		_face(150 if side else 0, 0, 89, BACK if side else ACROSS)
		for i in 3:
			_panel(Rect2(0, i * 22, width, 22), 1, _wood if side else _light, 1.6, _shade if side else _wood)
			_grain(Rect2(0, i * 22, width, 22), 4, i == 2)
		for x in [0, width - 10]:
			_panel(Rect2(x, 0, 10, 66), 1, _wood, 1.6, _shade)
		if side:
			_panel(Rect2(22, 22, 44, 13), 4, _metal, 1.8, _shade)
			_line([Vector2(28, 29), Vector2(28, 43), Vector2(32, 47), Vector2(56, 47), Vector2(60, 43), Vector2(60, 29)], _ink, 7)
			_line([Vector2(28, 29), Vector2(28, 43), Vector2(32, 47), Vector2(56, 47), Vector2(60, 43), Vector2(60, 29)], GOLD, 3.5)
			_pin(Vector2(28, 29))
			_pin(Vector2(60, 29))
		else:
			for x in [21, 129]:
				_panel(Rect2(x - 7, 0, 14, 66), 1, BRONZE, 1.8, _ink)
				_line([Vector2(x - 4, 2), Vector2(x - 4, 65)], GOLD)
				for y in [12, 51]:
					_pin(Vector2(x, y), 4)
	# Sloping boards form the barrel lid. Arched metal bands follow the same cross section.
	_face(153, -3, 89, BACK)
	var arc := PackedVector2Array()
	for i in 9:
		var a := PI * i / 8.0
		arc.append(Vector2(47 - 47 * cos(a), -10 - 26 * sin(a)))
	_shape(arc + PackedVector2Array([Vector2(94, 0), Vector2(0, 0)]), _wood, 2.3, _shade)
	_grain(Rect2(16, -24, 62, 22), 4)
	_face(-3, -3, 100)
	_panel(Rect2(0, 0, 156, 12), 1, _wood, 2.1, _shade)
	_plane = Transform2D.IDENTITY
	# The rear two strips turn away from the viewer behind the crown.
	for i in range(5, -1, -1):
		var a := _at(-3, arc[i].x - 3, 89 - arc[i].y)
		var b := _at(-3, arc[i + 1].x - 3, 89 - arc[i + 1].y)
		var wide := 156 * ACROSS
		var color := _light.lerp(_wood, absf(i - 4.0) / 4.0)
		_shape([a, b, b + wide, a + wide], color, 1.35, color.lerp(_shade, 0.27))
		_line([a + ACROSS * 2, a + ACROSS * 154], _shade, 1.2)
		if i < 5:
			_line([a + ACROSS * 3 + Vector2.UP, a + ACROSS * 153 + Vector2.UP], _light, 1.1)
			var start := a.lerp(b, 0.56) + ACROSS * (34 + i * 6)
			_line([start, start + ACROSS * 15 + Vector2.DOWN, start + ACROSS * 36, start + ACROSS * 52], Color(_ink, 0.28))
		for x in [24, 132]:
			var shift: Vector2 = ACROSS * (x - 7)
			_shape([a + shift, b + shift, b + shift + ACROSS * 14, a + shift + ACROSS * 14], BRONZE.lerp(GOLD, i / 8.0), 1.3)
			_line([a + shift + ACROSS * 3, b + shift + ACROSS * 3], GLINT, 1.5)
			if i == 2:
				_oval(a.lerp(b, 0.5) + shift + ACROSS * 7, 3.3, 2.6, _metal.lightened(0.65), 1.2, _metal)
	_face(0, 0, 100)
	for x in [21, 129]:
		_panel(Rect2(x - 7, -1, 14, 13), 1, BRONZE, 1.6)
		_pin(Vector2(x, 5), 3.6)
	_shape([Vector2(55, 1), Vector2(95, 1), Vector2(95, 16), Vector2(90, 20), Vector2(90, 33),
		Vector2(75, 40), Vector2(60, 33), Vector2(60, 20), Vector2(55, 16)], GLINT, 2.2, BRONZE)
	_panel(Rect2(59, 4, 32, 8), 2, GOLD, 1, BRONZE)
	for x in [63, 87]:
		_pin(Vector2(x, 8), 2.7)
	_oval(Vector2(75, 24), 11, 11, GLINT, 1.6, GOLD)
	_oval(Vector2(75, 22), 4, 4, _ink)
	_shape([Vector2(74, 21), Vector2(76, 21), Vector2(79, 31), Vector2(71, 31)], _ink, 0)


func _drawer(x: float, z: float, h: float, w: float, d: float) -> void:
	_face(x, z, h)
	_panel(Rect2(0, 0, w, d), 2, _wood, 2, _shade)
	_panel(Rect2(3, 3, w - 6, d - 6), 2, _light, 1.2, _wood)
	_grain(Rect2(4, 3, w - 8, d - 6), 3)
	var center := Vector2(w / 2, d / 2)
	_oval(center, 8, 4, GLINT, 1.4, BRONZE)
	_oval(center + Vector2.DOWN * 2, 4.5, 4, BRONZE, 1.3, _ink)
	_pin(center, 3.2)


func _volumes(x: float, y: float, count: int, tilt: float) -> void:
	# Foil, leather and cloth spines inside the shadow of the shelf above.
	var covers := [Color("914058"), Color("285567"), Color("ce8942"), Color("526d53"), Color("a0452d")]
	for i in count:
		var height := 24 + posmod(i * 7 + int(x), 12)
		var base := Vector2(x, y)
		var top := base + Vector2(tilt, -height)
		var right := Vector2(9, 0)
		var cover: Color = covers[(i + int(y)) % covers.size()]
		_shape([base, top, top + right, base + right], cover.lightened(0.2), 1.4, cover.darkened(0.44))
		_line([base + Vector2.RIGHT * 2, top + Vector2.RIGHT * 2], Color(GLINT, 0.4), 1)
		for offset in [0.12, 0.73, 0.86]:
			var band := base.lerp(top, offset)
			_line([band + Vector2.RIGHT, band + right - Vector2.RIGHT], GOLD, 1.5)
		x += 10


func _bookshelf() -> void:
	_shadow(140, 48)
	for x in [10, 130]:
		for z in [8, 40]:
			_leg(x, z, 22, 16, 0)
	_face(140, 0, 196, BACK)
	_panel(Rect2(0, 0, 48, 177), 2, _wood, 2.4, _shade)
	_panel(Rect2(7, 10, 34, 157), 3, _shade, 1.7, _wood)
	_line([Vector2(11, 161), Vector2(11, 15), Vector2(38, 15)], _light, 2)
	_face(0, 0, 194)
	_panel(Rect2(0, 0, 140, 174), 2, _ink, 2.4, _shade)
	for y in [6, 51, 96]:
		_panel(Rect2(12, y, 116, 41), 2, _ink, 1.2, _shade)
		_shape([Vector2(11, y + 41), Vector2(25, y + 34), Vector2(129, y + 34), Vector2(129, y + 41)], _wood, 0)
		_panel(Rect2(7, y + 41, 126, 6), 1, _light, 1.5, _shade)
	_volumes(15, 46, 7, 0)
	_volumes(96, 46, 3, -9)
	_volumes(54, 91, 4, 6)
	_volumes(97, 91, 3, 0)
	_volumes(16, 136, 4, 0)
	_volumes(65, 136, 3, -8)
	# A pile of slim journals and a brass-bound keepsake.
	for i in 3:
		var x := 17 + 3 * (i % 2)
		_panel(Rect2(x, 83 - i * 8, 32, 8), 1, Color("4a736d") if i == 1 else Color("97384a"), 1.1)
		_panel(Rect2(x + 2, 85 - i * 8, 28, 4), 1, GLINT, 0)
	_panel(Rect2(98, 116, 27, 20), 4, _light, 1.6, _shade)
	_line([Vector2(98, 124), Vector2(125, 124)], _ink, 2)
	_pin(Vector2(111, 124), 3.8)
	for x in [0, 128]:
		_panel(Rect2(x, 1, 12, 172), 3, _light, 2.1, _wood)
		_line([Vector2(x + 4, 8), Vector2(x + 4, 164)], _light, 2)
		for y in [13, 144]:
			_pin(Vector2(x + 6, y))
	_drawer(12, 0, 50, 57, 27)
	_drawer(71, 0, 50, 57, 27)
	_face(-4, -2, 24)
	_panel(Rect2(0, 0, 148, 10), 2, _light, 2.3, _shade)
	_face(144, -2, 24, BACK)
	_panel(Rect2(0, 0, 52, 10), 2, _wood, 1.8, _shade)
	_board(-6, -4, 204, 152, 55, 14)
	_face(0, -4, 195)
	_shape([Vector2(8, 1), Vector2(33, -5), Vector2(70, -18), Vector2(107, -5), Vector2(132, 1),
		Vector2(110, 5), Vector2(70, 4), Vector2(30, 5)], _light, 1.8, _wood)
	_rosette(Vector2(70, -7), 12)


func _desk() -> void:
	_shadow(172, 82)
	for z in [72, 10]:
		_leg(12, z, 92, 16, -2)
		for x in [120, 160]:
			_leg(x, z, 21, 14, 0)
	_face(12, 70, 90)
	_panel(Rect2(0, 0, 105, 35), 2, _wood, 1.6, _shade)
	_grain(Rect2(0, 0, 105, 35), 5)
	_face(168, 4, 91, BACK)
	_panel(Rect2(0, 0, 74, 77), 2, _wood, 2.1, _shade)
	_panel(Rect2(6, 7, 62, 63), 3, _shade, 1.6, _wood)
	_grain(Rect2(9, 10, 55, 57), 8)
	_face(109, 4, 92)
	_panel(Rect2(0, 0, 59, 78), 2, _shade, 2.1)
	for i in 3:
		_drawer(112, 3, 89 - i * 24, 53, 23)
	_drawer(6, 4, 90, 101, 22)
	_board(-5, -4, 102, 182, 91, 13, 3)
	# Writing pad, letter and ink stand.
	_top(0, 0, 103)
	_panel(Rect2(18, 5, 103, 53), 4, Color("244b51"), 2, Color("4f7868"))
	_panel(Rect2(23, 9, 93, 45), 3, Color("304f4d"), 1)
	_shape([Vector2(36, 11), Vector2(102, 15), Vector2(95, 55), Vector2(31, 51)], GLINT, 1.1, Color("fff7dc"))
	for i in 5:
		var start := Vector2(42 - i, 19 + i * 6)
		_line([start, start + Vector2(44 if i > 0 else 21, 3)], Color("846556"), 1.1)
	_oval(Vector2(91, 21), 6, 6, Color("9f3140"), 1.1)
	# Slotted organizer on the back of the writing surface.
	_face(0, 59, 132)
	_panel(Rect2(0, 0, 172, 30), 2, _shade, 2, _ink)
	for x in [7, 133]:
		_drawer(x, 58, 130, 32, 26)
	_face(0, 59, 132)
	for x in [42, 71, 100, 129]:
		_panel(Rect2(x, 1, 3, 29), 1, _wood, 1)
	for x in [46, 75, 104]:
		_shape([Vector2(x, 28), Vector2(x + 1, 15), Vector2(x + 23, 12), Vector2(x + 23, 28)], GLINT, 1.1, _light)
		_line([Vector2(x + 1, 16), Vector2(x + 13, 23), Vector2(x + 23, 13)], _shade, 1.3)
	_face(172, 59, 132, BACK)
	_panel(Rect2(0, 0, 24, 30), 1, _shade, 2.1)
	_board(-2, 58, 137, 176, 27, 7)
	_face(144, 21, 105)
	_oval(Vector2(0, 0), 16, 4, _ink)
	_panel(Rect2(-11, -16, 22, 17), 5, Color("5e86a2"), 1.9, Color("141935"))
	_panel(Rect2(-8, -20, 16, 6), 2, GLINT, 1.4, BRONZE)
	_pin(Vector2(0, -8))
	_plane = Transform2D.IDENTITY
	var tip := _at(144, 21, 125)
	_shape([tip + Vector2(4, -7), tip + Vector2(3, -28), tip + Vector2(7, -39), tip + Vector2(24, -57),
		tip + Vector2(23, -38), tip + Vector2(18, -28), tip + Vector2(13, -25), tip + Vector2(17, -25),
		tip + Vector2(10, -13)], Color("fff8e6"), 1.7, Color("92abbf"))
	_line([tip, tip + Vector2(12, -30), tip + Vector2(21, -48)], _shade, 1.6)


func _bedpost(x: float, z: float, direction: int) -> void:
	_face(x, z, 172)
	_panel(Rect2(-5, 0, 10, 170), 3, _light, 2.2, _shade)
	_line([Vector2(-2, 1), Vector2(-2, 162)], _light, 1.9)
	for y in [12, 144, 164]:
		_oval(Vector2(0, y), 7, 4, _wood, 1.4, _shade)
	_oval(Vector2(0, -6), 7, 8, GLINT, 1.7, BRONZE)
	_pin(Vector2(0, -7), 4.5)
	# A gathered curtain, with alternating folds below a brass tie.
	_face(x, z, 166)
	_plane.x *= direction
	_shape([Vector2(-5, 0), Vector2(31, 0), Vector2(27, 24), Vector2(21, 44),
		Vector2(9, 69), Vector2(8, 77), Vector2(24, 132), Vector2(19, 137), Vector2(12, 135),
		Vector2(5, 141), Vector2(-3, 137), Vector2(-9, 139), Vector2(-4, 79)], _silk, 2.2, _fold)
	_shape([Vector2(12, 0), Vector2(27, 0), Vector2(16, 43), Vector2(5, 70)],
		_fabric.lightened(0.25), 0, _fold)
	_shape([Vector2(5, 80), Vector2(18, 135), Vector2(12, 133), Vector2(6, 138)], _fabric, 0, _fold)
	_line([Vector2(4, 7), Vector2(2, 43), Vector2(0, 68), Vector2(-3, 131)], _silk, 2.5)
	_line([Vector2(19, 9), Vector2(4, 74), Vector2(13, 125)], _fold, 1.2)
	_panel(Rect2(-7, 70, 18, 8), 3, GLINT, 1.6, BRONZE)
	_line([Vector2(9, 74), Vector2(14, 81), Vector2(15, 97)], GOLD, 2)
	_oval(Vector2(15, 96), 3.2, 6, GLINT, 1, GOLD)
	_pin(Vector2(5, 73), 4)


func _valance(width: float, count: int) -> void:
	var step := width / count
	for i in count:
		var start := Vector2(i * step, 0)
		var pts := PackedVector2Array()
		var trim := PackedVector2Array()
		for j in 17:
			var t := j / 16.0
			var p := start + Vector2(step * t, 9 + sin(t * PI) * 18)
			pts.append(p)
			trim.append(p + Vector2.UP * 4)
		_shape(pts + PackedVector2Array([start + Vector2(step, 0), start]), _silk, 1.9, _fold)
		_line(trim, GLINT, 1.7)
		_pin(start + Vector2(step * 0.5, 13), 3.4)


func _canopy_bed() -> void:
	_shadow(114, 180)
	_face(0, 178, 101)
	_panel(Rect2(0, 0, 114, 80), 12, _light, 2, _shade)
	_panel(Rect2(8, 7, 98, 68), 10, _silk, 1.6, _fold)
	for x in [30, 57, 84]:
		_pin(Vector2(x, 20))
	for x in [0, 114]:
		_bedpost(x, 180, 1 if x == 0 else -1)
	_board(0, 0, 39, 114, 180, 16, 4)
	_face(114, 0, 58, BACK)
	_panel(Rect2(0, 0, 180, 20), 5, _silk, 1.7, _fold)
	_panel(Rect2(3, 0, 122, 34), 4, _fabric, 2, _fold)
	_line([Vector2(6, 28), Vector2(120, 28)], GLINT, 2)
	_top(0, 0, 58)
	_panel(Rect2(0, 0, 114, 180), 8, _silk, 2.2, _fabric)
	for x in [7, 58]:
		_panel(Rect2(x, 130, 48, 41), 8, _fold, 1.6)
		_panel(Rect2(x + 1, 134, 46, 37), 9, Color.WHITE, 1.8, _silk)
		_panel(Rect2(x + 6, 139, 36, 27), 8, _silk, 1.1, Color.WHITE)
	_panel(Rect2(-2, 1, 118, 127), 5, _fabric.lightened(0.2), 1.7, _fold)
	for z in [12, 101]:
		_line([Vector2(0, z), Vector2(115, z)], GLINT, 2)
	for x in [8, 34, 60, 86]:
		for z in [17, 44, 71]:
			var center := Vector2(x + 10, z + 10)
			_line([center + Vector2.LEFT * 11, center + Vector2.UP * 12, center + Vector2.RIGHT * 11,
				center + Vector2.DOWN * 12, center + Vector2.LEFT * 11], GLINT if _embroidered else Color(_silk, 0.66), 1.6)
			_oval(center, 2.5, 3, GLINT if _embroidered else _silk)
	_panel(Rect2(-3, 109, 120, 18), 4, _silk, 2.0, _fabric)
	_face(0, 0, 61)
	_panel(Rect2(-1, 0, 116, 35), 4, _light, 2.3, _wood)
	_panel(Rect2(6, 5, 102, 24), 4, _wood, 1.5, _shade)
	_grain(Rect2(8, 6, 98, 24), 4)
	_rosette(Vector2(57, 17), 12)
	for x in [0, 114]:
		_bedpost(x, 0, 1 if x == 0 else -1)
	_top(-4, -4, 172)
	_panel(Rect2(0, 0, 122, 188), 4, _silk, 2.2, _fabric)
	_panel(Rect2(8, 9, 106, 170), 5, _fabric, 1.3, _fold)
	_rosette(Vector2(61, 93), 28)
	_face(118, -4, 172, BACK)
	_valance(188, 3)
	_face(-4, -4, 172)
	_valance(122, 2)
