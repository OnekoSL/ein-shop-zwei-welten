class_name SpellArt
extends Control
## Artwork stays still. Curves, reflected light and particles follow the grain
## of each workpiece in a common 600 × 400 illustration coordinate system.

const GOLD := Color("ffce54")
const MINT := Color("66ffee")
const CORAL := Color("ff7931")
const IVORY := Color("fff7c0")
const LENGTH := 3.7
var piece := ""
var variant := -1
var _picture: Texture2D
var _halo: GradientTexture2D
var _player: AudioStreamPlayer
var _time := 0.0
var _still := false


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_halo = GradientTexture2D.new()
	_halo.width = 160
	_halo.height = 160
	_halo.fill = GradientTexture2D.FILL_RADIAL
	_halo.fill_from = Vector2(0.5, 0.5)
	_halo.fill_to = Vector2(1.0, 0.5)
	_halo.gradient = Gradient.new()
	_halo.gradient.offsets = PackedFloat32Array([0.0, 0.28, 0.63, 1.0])
	_halo.gradient.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0.65), Color(1,1,1,0.16), Color(1,1,1,0)])
	_player = AudioStreamPlayer.new()
	add_child(_player)


func show_piece(id: String, option: int) -> void:
	_player.stop()
	piece = id
	variant = option
	_picture = load("res://assets/farnblatt.png" if id == "fern" else "res://assets/zauber-%s.png" % id)
	_time = 0.0
	_still = get_tree().root.get_meta("reduced_motion", false)
	set_process(variant >= 0)
	queue_redraw()


func _process(delta: float) -> void:
	var reduced: bool = get_tree().root.get_meta("reduced_motion", false)
	if reduced and _still:
		return
	_still = reduced
	_time = fmod(_time + delta, LENGTH)
	queue_redraw()


func _draw() -> void:
	if not _picture or size.x < 1 or size.y < 1:
		return
	var zoom := minf(size.x / 600.0, size.y / 400.0)
	draw_set_transform((size - Vector2(600, 400) * zoom) * 0.5, 0, Vector2.ONE * zoom)
	draw_texture_rect(_picture, Rect2(0, 0, 600, 400), false)
	if variant < 0:
		return
	var t := 1.7 if _still else _time
	match piece:
		"shelf": _reading(t)
		"watch": _warmth(t)
		"fern": _leaves(t)
		_: _echo(t)


func _light(p: Vector2, radius: Vector2, tint: Color, strength: float) -> void:
	draw_texture_rect(_halo, Rect2(p - radius, radius * 2.0), false, Color(tint, strength))


func _spark(p: Vector2, r: float, tint: Color) -> void:
	_light(p, Vector2.ONE * (r * 3.0), tint, 0.76)
	var points := PackedVector2Array()
	for i in 8:
		points.append(p + Vector2.UP.rotated(PI * i / 4.0) * r * (0.25 if i % 2 else 1.0))
	draw_colored_polygon(points, IVORY)


func _trace(points: PackedVector2Array, tint: Color, t: float) -> void:
	for w in [12.0, 6.0, 2.8]:
		draw_polyline(points, Color(tint, 1.2 / w), w, true)
	draw_polyline(points, Color(IVORY, 0.93), 1.5, true)
	var pos := fposmod(t, 1.0) * (points.size() - 1)
	var j := int(pos)
	_spark(points[j].lerp(points[j + 1], pos - j), 7.5, tint)


func _motes(at: Vector2, spread: Vector2, tint: Color, t: float) -> void:
	for i in (9 if _still else 22):
		var life := fposmod(t / LENGTH + i * 0.173, 1.0)
		var drift := Vector2(sin(13.71 * i + life * 0.68), -life) * spread
		var r := 1.0 + 4.5 * sin(life * PI) * (0.67 + 0.33 * cos(i * 5.0))
		_spark(at + drift, r, tint)


func _reading(t: float) -> void:
	var pulse := 0.58 + 0.11 * sin(t * TAU / LENGTH)
	_light(Vector2(300, 267), Vector2(153, 85), GOLD, pulse)
	_trace(PackedVector2Array([Vector2(198, 300), Vector2(235, 294), Vector2(270, 293), Vector2(303, 301), Vector2(330, 292), Vector2(361, 292), Vector2(404, 296)]), GOLD, t / LENGTH)
	if variant == 0:
		_motes(Vector2(300, 295), Vector2(88, 91), GOLD, t)
		return
	_light(Vector2(297, 155), Vector2(287, 207), GOLD, pulse * 0.68)
	_light(Vector2(298, 77), Vector2(80, 80), GOLD, pulse)
	for side in [-1, 1]:
		var x: float = 300.0 + 109.0 * side
		_trace(PackedVector2Array([Vector2(301, 234), Vector2(x, 232), Vector2(x, 165), Vector2(x, 92), Vector2(300, 35)]), GOLD, t / LENGTH)
	_trace(PackedVector2Array([Vector2(209, 166), Vector2(302, 162), Vector2(403, 162)]), GOLD, t / LENGTH)
	_motes(Vector2(300, 300), Vector2(204, 270), GOLD, t)


func _warmth(t: float) -> void:
	var seats := [Vector2(262, 262)] if variant == 0 else [Vector2(163, 246), Vector2(366, 271)]
	for seat in seats:
		var p: Vector2 = seat
		_light(p, Vector2(140, 55), CORAL, 0.87)
		_light(p, Vector2(87, 22), GOLD, 0.72)
		for index in 3:
			var curve := PackedVector2Array()
			for i in 24:
				var rise := i / 23.0
				var sway := sin(rise * 7.0 - t * TAU / LENGTH + index) * 11.0
				curve.append(p + Vector2((index - 1) * 39 + sway, -rise * (77.0 + 30.0 * (index % 2))))
			draw_polyline(curve, Color(CORAL, 0.44), 7, true)
			draw_polyline(curve, Color(IVORY, 0.92), 2, true)
		_motes(p, Vector2(64, 124), CORAL, t)


func _leaves(t: float) -> void:
	_trace(PackedVector2Array([Vector2(158, 292), Vector2(239, 222), Vector2(335, 185), Vector2(426, 170)]), IVORY, t / LENGTH)
	_trace(PackedVector2Array([Vector2(211, 315), Vector2(310, 267), Vector2(380, 222), Vector2(435, 181)]), MINT, t / LENGTH)
	_motes(Vector2(293, 295), Vector2(135, 178), MINT, t)
	for i in 3:
		var p := Vector2(438 + 8 * i, 162 + 7 * i)
		_light(p, Vector2.ONE * 29, MINT, 0.8)
		draw_line(p, p + Vector2(21, -11), IVORY, 2.5, true)


func _echo(t: float) -> void:
	var marks := [Vector2(290, 212), Vector2(304, 208), Vector2(317, 212)]
	if piece == "lotta":
		marks = [Vector2(217, 246), Vector2(241, 252), Vector2(258, 247), Vector2(279, 251), Vector2(306, 259), Vector2(333, 260), Vector2(361, 262)]
	elif variant == 1:
		marks.append(Vector2(306, 272))
	var tint := MINT if variant == 0 else GOLD
	for i in marks.size():
		var p: Vector2 = marks[i]
		var age := fposmod(t - i * 0.30, LENGTH)
		var progress := 0.45 if _still else clampf(age / 1.25, 0, 1)
		_spark(p, 5 + 6 * (1.0 - progress), tint)
		if progress < 1.0:
			var radius := 10 + 57 * progress
			draw_arc(p, radius, 0, TAU, 48, Color(tint, 0.89 * (1.0 - progress)), 3.0, true)
			draw_arc(p, radius + 5.0, 0, TAU, 48, Color(IVORY, 0.56 * (1.0 - progress)), 1.5, true)
	_motes(marks[marks.size() / 2], Vector2(66, 94), tint, t)


## A short wooden tap or chime, synthesized only on explicit request.
func listen() -> void:
	if variant < 0:
		return
	var pitches := [523.25, 659.25, 783.99] if variant == 0 else [523.25, 659.25, 783.99, 1046.5]
	if piece == "chest" or piece == "fern":
		pitches = [264.0, 264.0, 264.0] if variant == 0 else [264.0, 264.0, 264.0, 176.0]
	elif piece == "watch":
		pitches = [196.0, 246.94, 293.66] if variant == 0 else [196.0, 293.66, 246.94, 392.0]
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var samples := PackedByteArray()
	samples.resize(2 * stream.mix_rate * 2)
	for i in pitches.size():
		var offset := roundi(i * 0.30 * stream.mix_rate)
		var freq: float = pitches[i]
		for frame in stream.mix_rate:
			var t := float(frame) / stream.mix_rate
			var x := t * TAU * freq
			var tone := sin(x) + 0.36 * sin(x * 2.04) + 0.14 * sin(x * 3.95)
			var envelope := minf(1.0, t * 170.0) * exp(-t * (18.0 if piece in ["fern", "chest"] else 7.0))
			var index := (offset + frame) * 2
			samples.encode_s16(index, samples.decode_s16(index) + roundi(4800.0 * tone * envelope))
	stream.data = samples
	_player.stream = stream
	_player.play()
	_time = 0.0
