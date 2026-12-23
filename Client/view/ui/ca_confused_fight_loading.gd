# @orig_class: CConfusedFightLoading
# @c_ref: sub_6BD7FE, sub_6BD828, sub_6BD90B, sub_6BD960, sub_A71F01, sub_A71607
# @port_phase: P2_UI_CORE
class_name CAConfusedFightLoading
extends CAWndView

# Direct port of CConfusedFightLoading (ca_part1.c:567083-567168).
# Full-screen ConfusedFight loading overlay inheriting CWnd:
#   - BG sprite:   "ConfusedFight/LoadingBG"   at (0, 0)
#   - Anim sprite: "ConfusedFight/LoadingAni"  at (207, 0), 4 frames cycling over 40 ticks:
#       [0..10) -> frame 0, [10..20) -> frame 1, [20..30) -> frame 2, [30..40) -> frame 3 (sub_6BD828)
#   - Fail sprite: "ConfusedFight/LoadingFail" at (99, 201), shown when fail_flag != 0 (sub_6BD7FE sets 100)
#   - Show (sub_6BD90B): sets itself as Active Window on CWindowMan and shows window.

signal fail_overlay_triggered()

const ASSET_BG: String = "ConfusedFight/LoadingBG"
const ASSET_ANI: String = "ConfusedFight/LoadingAni"
const ASSET_FAIL: String = "ConfusedFight/LoadingFail"

const POS_ANI: Vector2 = Vector2(207.0, 0.0) # ca_part1.c:567126
const POS_FAIL_OVERLAY: Vector2 = Vector2(99.0, 201.0) # ca_part1.c:567121

const ANIM_CYCLE_TICKS: int = 40 # ca_part1.c:567123-567127
const ANIM_FRAME_STEP_TICKS: int = 10
const ANIM_FRAME_COUNT: int = 4
const FAIL_TRIGGER_VALUE: int = 100 # sub_6BD7FE (ca_part1.c:567083-567090): this[51] = 100

var anim_tick: int = 0
var fail_flag: int = 0 # this[51]
var ani_sprite: CAImageResource = null
var fail_sprite: CAImageResource = null


# @c_ref: sub_6BD960 (ca_part1.c:567145-567168)
func _init(p_id: int = 0) -> void:
	super._init(p_id, Vector2.ZERO, Vector2(800.0, 600.0))
	anim_tick = 0
	fail_flag = 0


# @c_ref: sub_6BD960 (ca_part1.c:567145-567168)
func bind_assets(img_lib: CAImageLib) -> bool:
	if img_lib == null:
		return false
	var any_ok: bool = false
	var bg_res: CAImageResource = img_lib.load_sprite(ASSET_BG)
	if bg_res != null and bg_res.is_valid():
		set_bg_image(bg_res, true)
		any_ok = true
	var a_res: CAImageResource = img_lib.load_sprite(ASSET_ANI)
	if a_res != null and a_res.is_valid():
		ani_sprite = a_res
		any_ok = true
	var f_res: CAImageResource = img_lib.load_sprite(ASSET_FAIL)
	if f_res != null and f_res.is_valid():
		fail_sprite = f_res
		any_ok = true
	queue_redraw()
	return any_ok


# @c_ref: sub_6BD828 (ca_part1.c:567123-567127)
static func compute_anim_frame(tick: int) -> int:
	var wrapped: int = posmod(tick, ANIM_CYCLE_TICKS)
	return clampi(int(wrapped / ANIM_FRAME_STEP_TICKS), 0, ANIM_FRAME_COUNT - 1)


func step_tick(delta_ticks: int = 1) -> int:
	anim_tick = posmod(anim_tick + delta_ticks, ANIM_CYCLE_TICKS)
	queue_redraw()
	return compute_anim_frame(anim_tick)


# @c_ref: sub_6BD7FE (ca_part1.c:567083-567090)
func trigger_fail_overlay() -> void:
	fail_flag = FAIL_TRIGGER_VALUE
	queue_redraw()
	fail_overlay_triggered.emit()


func clear_fail_overlay() -> void:
	fail_flag = 0
	queue_redraw()


func is_fail_overlay_visible() -> bool:
	return fail_flag != 0


# @c_ref: sub_6BD90B (ca_part1.c:567131-567142)
# Claims Active Window on CWindowMan and displays the loading overlay.
func show_loading(win_man: CAWindowManagerView = null) -> void:
	anim_tick = 0
	show_wnd(true)
	if win_man != null:
		win_man.push_loading(self)
		win_man.set_active_window(self)


func hide_loading(win_man: CAWindowManagerView = null) -> void:
	show_wnd(false)
	if win_man != null:
		win_man.pop_loading(self)


func _draw() -> void:
	super._draw()
	if ani_sprite != null and ani_sprite.is_valid():
		var fcnt: int = ani_sprite.get_frame_count()
		if fcnt > 0:
			var fidx: int = clampi(compute_anim_frame(anim_tick), 0, fcnt - 1)
			var atex: Texture2D = ani_sprite.get_frame_texture(fidx)
			if atex != null:
				draw_texture(atex, POS_ANI + ani_sprite.get_frame_offset(fidx))
	if is_fail_overlay_visible() and fail_sprite != null and fail_sprite.is_valid():
		var ftex: Texture2D = fail_sprite.get_frame_texture(0)
		if ftex != null:
			draw_texture(ftex, POS_FAIL_OVERLAY + fail_sprite.get_frame_offset(0))
