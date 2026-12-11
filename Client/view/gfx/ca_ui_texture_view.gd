# @orig_class: CUITexture, CMon2SimpleTextureComponentUI, CMon2BonusTextureComponentUI, CMon2RankTextureComponentUI
# @port_phase: P1_GFX
class_name CAUITextureView
extends Control

# View-layer renderer for CUITexture (bridging Client/sim/ui/ui_texture.gd) and
# Monster Season 2 texture components:
#   - CMon2SimpleTextureComponentUI : single sprite/bitmap frame with alpha/scale
#   - CMon2BonusTextureComponentUI  : numeric digit-strip bonus counter renderer
#   - CMon2RankTextureComponentUI   : rank grade badge texture (S/A/B/C/D/F)

enum EComponentMode {
	MODE_SIMPLE = 0,
	MODE_BONUS_DIGITS = 1,
	MODE_RANK_BADGE = 2,
}

const RANK_LABELS: Array[String] = ["S", "A", "B", "C", "D", "F"]
const RANK_COLORS: Array[Color] = [
	Color(1.0, 0.86, 0.16),
	Color(1.0, 0.42, 0.24),
	Color(0.28, 0.78, 1.0),
	Color(0.36, 0.88, 0.42),
	Color(0.76, 0.64, 0.96),
	Color(0.68, 0.72, 0.78),
]

var sim_texture: UITexture = null
var resource: CAImageResource = null
var mode: int = EComponentMode.MODE_SIMPLE
var frame_index: int = 0
var use_frame_offset: bool = true
var stretch_to_size: bool = false
var tint_color: Color = Color(1.0, 1.0, 1.0, 1.0)

# Bonus digit-strip state (CMon2BonusTextureComponentUI)
var bonus_value: int = 0
var digit_spacing: float = 18.0

# Rank badge state (CMon2RankTextureComponentUI)
var rank_index: int = 0


func _init(p_mode: int = EComponentMode.MODE_SIMPLE) -> void:
	mode = p_mode
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind_sim_texture(p_sim: UITexture, img_lib: CAImageLib) -> bool:
	sim_texture = p_sim
	if sim_texture == null or img_lib == null or sim_texture.asset_key.is_empty():
		resource = null
		queue_redraw()
		return false
	resource = img_lib.load_sprite(sim_texture.asset_key)
	if resource == null or not resource.is_valid():
		resource = img_lib.load_static_bitmap(sim_texture.asset_key)
	if resource != null and resource.is_valid():
		var sz: Vector2 = resource.get_frame_size(frame_index)
		if sim_texture.width > 0 and sim_texture.height > 0:
			size = Vector2(float(sim_texture.width), float(sim_texture.height))
		else:
			size = sz
		custom_minimum_size = size
		queue_redraw()
		return true
	queue_redraw()
	return false


func bind_resource(p_res: CAImageResource, p_frame: int = 0, p_stretch: bool = false) -> bool:
	resource = p_res
	frame_index = p_frame
	stretch_to_size = p_stretch
	if resource != null and resource.is_valid():
		var sz: Vector2 = resource.get_frame_size(frame_index)
		if not stretch_to_size or size == Vector2.ZERO:
			size = sz
			custom_minimum_size = sz
		queue_redraw()
		return true
	queue_redraw()
	return false


func set_bonus_value(val: int, p_digit_spacing: float = 18.0) -> void:
	mode = EComponentMode.MODE_BONUS_DIGITS
	bonus_value = maxi(0, val)
	digit_spacing = maxf(6.0, p_digit_spacing)
	queue_redraw()


func set_rank_grade(p_rank_idx: int) -> void:
	mode = EComponentMode.MODE_RANK_BADGE
	rank_index = clampi(p_rank_idx, 0, RANK_LABELS.size() - 1)
	frame_index = rank_index
	queue_redraw()


func _draw() -> void:
	if mode == EComponentMode.MODE_BONUS_DIGITS:
		_draw_bonus_digits()
		return
	if mode == EComponentMode.MODE_RANK_BADGE:
		_draw_rank_badge()
		return
	_draw_simple_texture()


func _draw_simple_texture() -> void:
	if resource == null or not resource.is_valid():
		return
	var tex: Texture2D = resource.get_frame_texture(frame_index)
	if tex == null:
		return
	var off: Vector2 = resource.get_frame_offset(frame_index) if use_frame_offset and not stretch_to_size else Vector2.ZERO
	var dst_sz: Vector2 = size if (stretch_to_size and size.x > 0.0 and size.y > 0.0) else tex.get_size()
	draw_texture_rect(tex, Rect2(off, dst_sz), false, tint_color)


func _draw_bonus_digits() -> void:
	var digits: String = str(bonus_value)
	var x: float = 0.0
	if resource != null and resource.is_valid() and resource.get_frame_count() >= 10:
		for i in range(digits.length()):
			var d: int = clampi(int(digits.substr(i, 1)), 0, 9)
			var tex: Texture2D = resource.get_frame_texture(d)
			if tex != null:
				draw_texture_rect(tex, Rect2(Vector2(x, 0.0), tex.get_size()), false, tint_color)
				x += maxf(digit_spacing, tex.get_size().x)
		return
	# Fallback crisp gold numeric rendering when digit sprite sheet is absent
	var font: Font = ThemeDB.fallback_font
	if font != null:
		draw_string_outline(font, Vector2(2.0, 22.0), "+" + digits, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 4, Color(0.08, 0.14, 0.30))
		draw_string(font, Vector2(2.0, 22.0), "+" + digits, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1.0, 0.90, 0.24) * tint_color)


func _draw_rank_badge() -> void:
	if resource != null and resource.is_valid():
		var tex: Texture2D = resource.get_frame_texture(rank_index)
		if tex != null:
			var dst_sz: Vector2 = size if (stretch_to_size and size.x > 0.0 and size.y > 0.0) else tex.get_size()
			draw_texture_rect(tex, Rect2(Vector2.ZERO, dst_sz), false, tint_color)
			return
	var r: Rect2 = Rect2(Vector2.ZERO, size if size.x > 0.0 else Vector2(44.0, 44.0))
	var col: Color = RANK_COLORS[clampi(rank_index, 0, RANK_COLORS.size() - 1)]
	draw_rect(r, Color(0.08, 0.16, 0.34, 0.92), true)
	draw_rect(r, col, false, 3.0)
	var font: Font = ThemeDB.fallback_font
	if font != null:
		var lbl: String = RANK_LABELS[clampi(rank_index, 0, RANK_LABELS.size() - 1)]
		draw_string_outline(font, Vector2(r.size.x * 0.28, r.size.y * 0.72), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 4, Color(0.05, 0.08, 0.18))
		draw_string(font, Vector2(r.size.x * 0.28, r.size.y * 0.72), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, col)
