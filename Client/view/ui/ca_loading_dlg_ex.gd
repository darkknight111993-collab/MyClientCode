# @orig_class: CLoadingDlgEx
# @c_ref: sub_520B90, sub_520BAA, sub_520C5B, sub_520D62, sub_A704A1, sub_A70510, sub_A705CC, sub_A70B28
# @port_phase: P2_UI_CORE
class_name CALoadingDlgEx
extends CAWndView

# Direct port of CLoadingDlgEx (ca_part1.c:237808-237947).
# Modal loading dialog inheriting CDialogWnd (unlike CLoadingDlg which inherits CWnd):
#   - Modal dim backdrop: "Etc/Dlg_Opacity" with default opacity 51/255 (sub_A70510 / sub_A705CC)
#   - Default BG sprite: "HiddenCatch/HC_loading" (sub_520D62, ca_part1.c:237904)
#   - Emblem sprite: "Ladder/Ladder_loading" at (110, 48) (sub_520BAA, ca_part1.c:237849, 237933)
#   - Bar pip sprite: "Ladder/Ladder_loadingBar", 0..8 pips at (129 + 14*i, 90) (ca_part1.c:237840-237847, 237935)
#   - Timer step_ms defaults to 625ms (this[62] = 625, ca_part1.c:237865, 237906);
#     segments = (now_ms - start_ms) / step_ms; wraps to 0 and resets start_ms when > 8.

signal bar_segment_changed(segments: int)

const DEFAULT_BG_ASSET: String = "HiddenCatch/HC_loading"
const ASSET_LADDER_LOADING: String = "Ladder/Ladder_loading"
const ASSET_LADDER_BAR: String = "Ladder/Ladder_loadingBar"
const ASSET_DIM_BACKDROP: String = "Etc/Dlg_Opacity"

const DEFAULT_DIM_OPACITY_BYTE: int = 51
const DEFAULT_STEP_MS: int = 625
const MAX_BAR_SEGMENTS: int = 8
const OFFSET_LOADING_EMBLEM: Vector2 = Vector2(110.0, 48.0)
const OFFSET_BAR_ORIGIN: Vector2 = Vector2(129.0, 90.0)
const BAR_STEP_X: int = 14

var bg_sprite_path: String = DEFAULT_BG_ASSET
var draw_origin: Vector2 = Vector2.ZERO
var start_ms: int = 0
var step_ms: int = DEFAULT_STEP_MS
var current_segments: int = 0
var dim_opacity_byte: int = DEFAULT_DIM_OPACITY_BYTE

var emblem_sprite: CAImageResource = null
var bar_pip_sprite: CAImageResource = null
var dim_sprite: CAImageResource = null


# @c_ref: sub_520C5B, sub_520D62 (ca_part1.c:237860-237947)
func _init(p_id: int = 0, p_bg_asset: String = "") -> void:
	super._init(p_id, Vector2.ZERO, Vector2.ZERO)
	bg_sprite_path = p_bg_asset if not p_bg_asset.is_empty() else DEFAULT_BG_ASSET
	reset_timer()


# @c_ref: sub_520C5B (ca_part1.c:237860-237872)
func reset_timer() -> void:
	start_ms = 0
	step_ms = DEFAULT_STEP_MS
	current_segments = 0


func set_draw_origin(x: float, y: float) -> void:
	draw_origin = Vector2(x, y)
	set_orig_pos(x, y)


# @c_ref: sub_520D62, sub_A70510 (ca_part1.c:237896-237947)
func bind_assets(img_lib: CAImageLib, bg_override: String = "") -> bool:
	if not bg_override.is_empty():
		bg_sprite_path = bg_override
	if img_lib == null:
		return false
	var any_ok: bool = false
	if not bg_sprite_path.is_empty():
		var bg_res: CAImageResource = img_lib.load_sprite(bg_sprite_path)
		if bg_res != null and bg_res.is_valid():
			set_bg_image(bg_res, true)
			any_ok = true
	var em: CAImageResource = img_lib.load_sprite(ASSET_LADDER_LOADING)
	if em != null and em.is_valid():
		emblem_sprite = em
		any_ok = true
	var pip: CAImageResource = img_lib.load_sprite(ASSET_LADDER_BAR)
	if pip != null and pip.is_valid():
		bar_pip_sprite = pip
		any_ok = true
	var dim_res: CAImageResource = img_lib.load_sprite(ASSET_DIM_BACKDROP)
	if dim_res != null and dim_res.is_valid():
		dim_sprite = dim_res
	queue_redraw()
	return any_ok


# @c_ref: sub_520BAA (ca_part1.c:237820-237855)
func compute_bar_segments(now_ms: int) -> int:
	if step_ms <= 0:
		current_segments = 0
		return 0
	var elapsed: int = maxi(0, now_ms - start_ms)
	var seg: int = int(elapsed / step_ms)
	if seg > MAX_BAR_SEGMENTS:
		start_ms = now_ms
		seg = 0
	if seg != current_segments:
		current_segments = seg
		bar_segment_changed.emit(current_segments)
		queue_redraw()
	return seg


# @c_ref: sub_520BAA (ca_part1.c:237840-237847)
func get_bar_pip_pos(pip_index: int) -> Vector2:
	return draw_origin + Vector2(OFFSET_BAR_ORIGIN.x + float(pip_index * BAR_STEP_X), OFFSET_BAR_ORIGIN.y)


# @c_ref: sub_520BAA (ca_part1.c:237849)
func get_emblem_pos() -> Vector2:
	return draw_origin + OFFSET_LOADING_EMBLEM


func open_loading(win_man: CAWindowManagerView = null, now_ms: int = 0) -> void:
	reset_timer()
	start_ms = now_ms
	show_wnd(true)
	if win_man != null:
		win_man.push_loading(self)


func close_loading(win_man: CAWindowManagerView = null) -> void:
	show_wnd(false)
	if win_man != null:
		win_man.pop_loading(self)


func _draw() -> void:
	super._draw()
	if emblem_sprite != null and emblem_sprite.is_valid():
		var etex: Texture2D = emblem_sprite.get_frame_texture(0)
		if etex != null:
			draw_texture(etex, OFFSET_LOADING_EMBLEM + emblem_sprite.get_frame_offset(0))
	if bar_pip_sprite != null and bar_pip_sprite.is_valid():
		var ptex: Texture2D = bar_pip_sprite.get_frame_texture(0)
		if ptex != null:
			var poff: Vector2 = bar_pip_sprite.get_frame_offset(0)
			for i: int in range(clampi(current_segments, 0, MAX_BAR_SEGMENTS)):
				var ppos := Vector2(OFFSET_BAR_ORIGIN.x + float(i * BAR_STEP_X), OFFSET_BAR_ORIGIN.y)
				draw_texture(ptex, ppos + poff)
