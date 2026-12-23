# @orig_class: CLoadingDlg
# @c_ref: sub_4C81CA, sub_4C8207, sub_4C82DB, sub_4C82F4, sub_4C83A2, sub_4C8348, sub_4C841D
# @port_phase: P2_UI_CORE
class_name CALoadingDlg
extends CAWndView

# Direct port of CLoadingDlg (ca_part1.c:164358-164492).
# Shared loading dialog inheriting CWnd.
# Verified C behavior (sub_4C81CA, sub_4C8207, sub_4C82DB, sub_4C83A2):
#   - Caller supplies backdrop sprite path (this+39) and total cycle duration_ms (a9):
#       HiddenCatch (p1:97103, 100426): "HiddenCatch/HC_loading", duration_ms = 5000 (step_ms = 625)
#       Lobby/Prepare (p1:559999, 580010): "Ladder/Ladder_loadingStage", duration_ms = 10400 (step_ms = 1300)
#   - OnCreate (sub_4C81CA) loads:
#       this[36] = "Ladder/Ladder_loading"     (drawn at origin + (110, 48))
#       this[37] = "Ladder/Ladder_loadingBar"  (drawn 0..8 pips at origin + (129 + 14*i, 90))
#   - step_ms = duration_ms >> 3; segments = (now_ms - start_ms) / step_ms; wraps to 0 when > 8.

signal progress_changed(current_step: int, total_steps: int)
signal loading_finished()

const MAX_BAR_SEGMENTS: int = 8
const OFFSET_BAR_ORIGIN: Vector2 = Vector2(129.0, 90.0)
const BAR_STEP_X: int = 14
const OFFSET_LOADING_EMBLEM: Vector2 = Vector2(110.0, 48.0)

const DURATION_HIDDENCATCH_MS: int = 5000
const DURATION_LADDER_MS: int = 10400

const ASSET_LADDER_STAGE: String = "Ladder/Ladder_loadingStage"
const ASSET_LADDER_LOADING: String = "Ladder/Ladder_loading"
const ASSET_LADDER_BAR: String = "Ladder/Ladder_loadingBar"
const ASSET_HIDDENCATCH_LOADING: String = "HiddenCatch/HC_loading"
const ASSET_LOBBY_SQUARE_BG: String = "LobbySquare/LoadingDlg_Img_BG"
const ASSET_LOBBY_SQUARE_PROGRESS: String = "LobbySquare/LoadingDlg_Object_Progress"
const ASSET_LOBBY_SQUARE_CANCEL: String = "LobbySquare/LoadingDlg_Bt_Cancel"
const ASSET_LOBBY_SQUARE_RETRY: String = "LobbySquare/LoadingDlg_Bt_Retry"
const ASSET_WEB_LOADING: String = "Etc/WebLoading"
const ASSET_CONFUSED_BG: String = "ConfusedFight/LoadingBG"
const ASSET_CONFUSED_ANI: String = "ConfusedFight/LoadingAni"

var bg_sprite_path: String = ASSET_LADDER_STAGE
var draw_origin: Vector2 = Vector2.ZERO
var step_ms: int = DURATION_LADDER_MS >> 3
var total_steps: int = MAX_BAR_SEGMENTS
var current_step: int = 0
var start_ms: int = 0
var emblem_sprite: CAImageResource = null
var bar_pip_sprite: CAImageResource = null


# @c_ref: sub_4C83A2 (ca_part1.c:164469-164485)
func _init(p_id: int = 0, p_sprite_path: String = "", p_duration_ms: int = DURATION_LADDER_MS) -> void:
	super._init(p_id, Vector2.ZERO, Vector2.ZERO)
	bg_sprite_path = p_sprite_path if not p_sprite_path.is_empty() else ASSET_LADDER_STAGE
	step_ms = maxi(0, p_duration_ms >> 3)
	total_steps = step_ms
	current_step = 0
	start_ms = 0


# @c_ref: sub_4C82DB (ca_part1.c:164418-164426)
func set_draw_origin(x: float, y: float) -> void:
	draw_origin = Vector2(x, y)
	set_orig_pos(x, y)


# @c_ref: sub_4C81CA, sub_4C841D (ca_part1.c:164358-164368, 164488-164492)
func bind_loading_bg(img_lib: CAImageLib, p_sprite_path: String = "") -> bool:
	if not p_sprite_path.is_empty():
		bg_sprite_path = p_sprite_path
	if img_lib == null:
		return false
	var any_ok: bool = false
	if not bg_sprite_path.is_empty():
		var res: CAImageResource = img_lib.load_sprite(bg_sprite_path)
		if res != null and res.is_valid():
			set_bg_image(res, true)
			any_ok = true
	var em: CAImageResource = img_lib.load_sprite(ASSET_LADDER_LOADING)
	if em != null and em.is_valid():
		emblem_sprite = em
		any_ok = true
	var pip: CAImageResource = img_lib.load_sprite(ASSET_LADDER_BAR)
	if pip != null and pip.is_valid():
		bar_pip_sprite = pip
		any_ok = true
	return any_ok


# @c_ref: sub_4C8207 (ca_part1.c:164371-164409)
func compute_bar_segments(now_ms: int) -> int:
	if step_ms <= 0:
		return 0
	var seg: int = int(maxi(0, now_ms - start_ms) / step_ms)
	if seg > MAX_BAR_SEGMENTS:
		start_ms = now_ms
		seg = 0
	return seg


# @c_ref: sub_4C8207 (ca_part1.c:164399-164400)
func get_bar_pip_pos(pip_index: int) -> Vector2:
	return draw_origin + Vector2(OFFSET_BAR_ORIGIN.x + float(pip_index * BAR_STEP_X), OFFSET_BAR_ORIGIN.y)


func set_raw_total(raw_duration_ms: int) -> void:
	step_ms = maxi(0, raw_duration_ms >> 3)
	total_steps = step_ms
	current_step = clampi(current_step, 0, total_steps)
	progress_changed.emit(current_step, total_steps)


func set_step(step_val: int) -> void:
	var target: int = clampi(step_val, 0, total_steps) if total_steps > 0 else maxi(0, step_val)
	if target != current_step:
		current_step = target
		progress_changed.emit(current_step, total_steps)
		if total_steps > 0 and current_step >= total_steps:
			loading_finished.emit()


func advance_step(delta_steps: int = 1) -> void:
	set_step(current_step + delta_steps)


func get_progress_ratio() -> float:
	if total_steps <= 0:
		return 0.0
	return clampf(float(current_step) / float(total_steps), 0.0, 1.0)
