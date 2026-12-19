class_name MerchantPortrait
extends Control
## Square portrait from the shared sheet. Rows are worlds, columns are trades.

const ATLAS_PATH := "res://assets/haendler.png"
const COLUMNS := ["smith", "sawmill", "tailor"]
const ROWS := ["real", "fantasy"]

var world_id: String
var merchant_id: String
var state: GameState
var _portrait: AtlasTexture
var _mood: MerchantDialogue.Mood


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(142, 142)
	_mood = MerchantDialogue.mood_for(state, world_id, merchant_id)
	if not ResourceLoader.exists(ATLAS_PATH):
		hide()
		return
	var atlas := load(ATLAS_PATH) as Texture2D
	if atlas == null:
		hide()
		return
	var cell := atlas.get_size() / Vector2(COLUMNS.size(), ROWS.size())
	var origin := cell * Vector2(COLUMNS.find(merchant_id), ROWS.find(world_id))
	# Center a square in each cell and keep the adjacent portrait out of the filter.
	var side := floorf(minf(cell.x, cell.y)) - 2.0
	var extent := Vector2(side, side)
	_portrait = AtlasTexture.new()
	_portrait.atlas = atlas
	_portrait.region = Rect2((origin + (cell - extent) * 0.5).round(), extent)
	_portrait.filter_clip = true


func _draw() -> void:
	if _portrait == null:
		return
	var side := minf(size.x, size.y)
	var area := Rect2(((size - Vector2.ONE * side) * 0.5).round(), Vector2.ONE * side)
	var accent := Color("32735c") if world_id == "real" else Color("705694")
	var tint := Color.WHITE
	match _mood:
		MerchantDialogue.Mood.GUARDED:
			accent = Color("996124")
			tint = Color("faf5ea")
		MerchantDialogue.Mood.COLD:
			accent = Color("a13d39")
			tint = Color("e2e8fa")
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("fff7e2")
	frame.set_corner_radius_all(8)
	frame.set_border_width_all(2)
	frame.border_color = accent
	draw_style_box(frame, area)
	draw_texture_rect(_portrait, area.grow(-4), false, tint)
	_draw_expression(area.end - Vector2(16, 16), accent)


func _draw_expression(center: Vector2, accent: Color) -> void:
	# Give the mood a distinct shape as well as color, without exposing points.
	draw_circle(center, 15, Color("fff7e2"), true, -1, true)
	draw_circle(center, 13, accent, true, -1, true)
	var ink := Color("fff7e2")
	for x in [-4, 4]:
		draw_circle(center + Vector2(x, -3), 1.65, ink, true, -1, true)
	match _mood:
		MerchantDialogue.Mood.FRIENDLY:
			draw_arc(center, 6, 0.35, PI - 0.35, 18, ink, 2, true)
		MerchantDialogue.Mood.GUARDED:
			draw_line(center + Vector2(-5, 4), center + Vector2(5, 4), ink, 2, true)
		MerchantDialogue.Mood.COLD:
			draw_arc(center + Vector2(0, 9), 6, PI + 0.55, TAU - 0.55, 18, ink, 2, true)
