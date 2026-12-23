# @orig_class: CMoveAreaLoadingDlg
# @c_ref: sub_4C1183, sub_4C12F0, sub_4C135C, sub_4C1393, sub_4C139E, sub_4C146F, sub_4C1484, sub_4C1507, sub_4C155A, sub_4C15D8
# @port_phase: P2_UI_CORE
class_name CAMoveAreaLoadingDlg
extends CAWndView

# Direct port of CMoveAreaLoadingDlg (ca_part1.c:157977-158311).
# Modal area-transfer loading dialog inheriting CDialogWnd:
#   - BG: "LobbySquare/LoadingDlg_Img_BG" (sub_4C155A)
#   - Progress object: "LobbySquare/LoadingDlg_Object_Progress" at (94, 91) (sub_4C15D8, L158278)
#   - Retry button (ID 1): "LobbySquare/LoadingDlg_Bt_Retry" at (34, 204), initially disabled (L158283-158294)
#   - Cancel button (ID 2): "LobbySquare/LoadingDlg_Bt_Cancel" at (129, 204), initially enabled (L158299-158308)
#   - 5-state machine (sub_4C1484, L158132-158188):
#       0 (INIT) -> idle
#       1 (SEND_MOVE) -> emits packet 407 (sub_4C12F0), disables Retry, records start_tick -> state 2
#       2 (WAITING) -> computes 30 * (now_tick - start_tick); when >= timeout_units * ms_per_unit -> state 3
#       3 (ALLOW_RETRY) -> enables Retry -> state 4
#       4 (RETRY_IDLE) -> waits for Retry (ID 1 -> state 1) or Cancel (ID 2 -> packet 408 + close(1))

signal move_request_sent(area_a: int, area_b: int, area_c: int, packet_id: int)
signal move_cancel_sent(packet_id: int)
signal dialog_closed(result_id: int)
signal state_changed(new_state: int)

enum EMoveState {
	STATE_INIT = 0,
	STATE_SEND_MOVE = 1,
	STATE_WAITING = 2,
	STATE_ALLOW_RETRY = 3,
	STATE_RETRY_IDLE = 4,
}

const ASSET_BG: String = "LobbySquare/LoadingDlg_Img_BG"
const ASSET_PROGRESS: String = "LobbySquare/LoadingDlg_Object_Progress"
const ASSET_BTN_RETRY: String = "LobbySquare/LoadingDlg_Bt_Retry"
const ASSET_BTN_CANCEL: String = "LobbySquare/LoadingDlg_Bt_Cancel"
const ASSET_DIM_BACKDROP: String = "Etc/Dlg_Opacity"

const CTRL_ID_RETRY: int = 1
const CTRL_ID_CANCEL: int = 2

const POS_PROGRESS: Vector2 = Vector2(94.0, 91.0)
const POS_BTN_RETRY: Vector2 = Vector2(34.0, 204.0)
const POS_BTN_CANCEL: Vector2 = Vector2(129.0, 204.0)

const DEFAULT_TIMEOUT_UNITS: int = 30 # this[54] (sub_4C1183)
const DEFAULT_MS_PER_UNIT: int = 1000 # this[55] (sub_4C1183)
const TICK_MULTIPLIER: int = 30 # ca_part1.c:158177: 30 * (now_tick - start_tick)
const PACKET_MOVE_REQUEST: int = 407 # sub_4C12F0
const PACKET_MOVE_CANCEL: int = 408 # sub_4C135C
const CLOSE_RESULT_OK: int = 1 # sub_4C146F

var state: int = EMoveState.STATE_INIT
var target_area_a: int = -1
var target_area_b: int = -1
var target_area_c: int = -1

var timeout_units: int = DEFAULT_TIMEOUT_UNITS
var ms_per_unit: int = DEFAULT_MS_PER_UNIT
var wait_start_tick: int = 0
var is_closed: bool = false
var last_result_id: int = 0

var btn_retry: CACtrlButton = null
var btn_cancel: CACtrlButton = null
var progress_sprite: CAImageResource = null
var progress_frame: int = 0
var _bound_win_man: CAWindowManagerView = null


# @c_ref: sub_4C1183, sub_4C15D8 (ca_part1.c:157977-158020, 158265-158311)
func _init(p_id: int = 0) -> void:
	super._init(p_id, Vector2.ZERO, Vector2(246.0, 250.0))
	state = EMoveState.STATE_INIT
	target_area_a = -1
	target_area_b = -1
	target_area_c = -1
	timeout_units = DEFAULT_TIMEOUT_UNITS
	ms_per_unit = DEFAULT_MS_PER_UNIT
	wait_start_tick = 0
	is_closed = false
	last_result_id = 0

	btn_retry = CACtrlButton.new(CTRL_ID_RETRY, POS_BTN_RETRY)
	btn_retry.enable_btn(false) # ca_part1.c:158294: initially disabled
	register_ctrl(CTRL_ID_RETRY, btn_retry)

	btn_cancel = CACtrlButton.new(CTRL_ID_CANCEL, POS_BTN_CANCEL)
	btn_cancel.enable_btn(true) # ca_part1.c:158308: initially enabled
	register_ctrl(CTRL_ID_CANCEL, btn_cancel)

	command_received.connect(on_command)


# @c_ref: sub_4C155A, sub_4C15D8 (ca_part1.c:158230-158311)
func bind_assets(img_lib: CAImageLib) -> bool:
	if img_lib == null:
		return false
	var any_ok: bool = false
	var bg_res: CAImageResource = img_lib.load_sprite(ASSET_BG)
	if bg_res != null and bg_res.is_valid():
		set_bg_image(bg_res, true)
		any_ok = true
	var prog_res: CAImageResource = img_lib.load_sprite(ASSET_PROGRESS)
	if prog_res != null and prog_res.is_valid():
		progress_sprite = prog_res
		any_ok = true
	if btn_retry != null:
		if btn_retry.bind_sprite(img_lib, [ASSET_BTN_RETRY], POS_BTN_RETRY, "RETRY", Vector2(82.0, 28.0), "blue"):
			any_ok = true
	if btn_cancel != null:
		if btn_cancel.bind_sprite(img_lib, [ASSET_BTN_CANCEL], POS_BTN_CANCEL, "CANCEL", Vector2(82.0, 28.0), "blue"):
			any_ok = true
	queue_redraw()
	return any_ok


# @c_ref: sub_4C139E (ca_part1.c:158086-158105)
func set_target_area(area_a: int, area_b: int, area_c: int, start_immediately: bool = true) -> void:
	target_area_a = area_a
	target_area_b = area_b
	target_area_c = area_c
	is_closed = false
	if start_immediately:
		_set_state(EMoveState.STATE_SEND_MOVE)


# @c_ref: sub_4C1393 (ca_part1.c:158079-158084)
func enable_retry_state() -> void:
	_set_state(EMoveState.STATE_ALLOW_RETRY)


func open_loading(win_man: CAWindowManagerView = null) -> void:
	_bound_win_man = win_man
	is_closed = false
	show_wnd(true)
	if win_man != null:
		win_man.push_loading(self)


# @c_ref: sub_4C146F (ca_part1.c:158118-158130)
func close_loading(win_man: CAWindowManagerView = null) -> void:
	target_area_a = -1
	target_area_b = -1
	target_area_c = -1
	_set_state(EMoveState.STATE_INIT)
	is_closed = true
	last_result_id = CLOSE_RESULT_OK
	show_wnd(false)
	var wm: CAWindowManagerView = win_man if win_man != null else _bound_win_man
	if wm != null:
		wm.pop_loading(self)
	dialog_closed.emit(last_result_id)


# @c_ref: sub_4C1484, sub_4C12F0 (ca_part1.c:158040-158062, 158132-158188)
func step_state(now_tick: int) -> int:
	if is_closed:
		return state
	match state:
		EMoveState.STATE_SEND_MOVE:
			# Sends packet 407, disables Retry, records start tick, enters STATE_WAITING
			if btn_retry != null:
				btn_retry.enable_btn(false)
			wait_start_tick = now_tick
			move_request_sent.emit(target_area_a, target_area_b, target_area_c, PACKET_MOVE_REQUEST)
			_set_state(EMoveState.STATE_WAITING)
		EMoveState.STATE_WAITING:
			var elapsed_ms: int = TICK_MULTIPLIER * maxi(0, now_tick - wait_start_tick)
			var timeout_ms: int = timeout_units * ms_per_unit
			if progress_sprite != null and progress_sprite.is_valid():
				var fcnt: int = progress_sprite.get_frame_count()
				if fcnt > 0:
					progress_frame = (now_tick) % fcnt
					queue_redraw()
			if elapsed_ms >= timeout_ms:
				_set_state(EMoveState.STATE_ALLOW_RETRY)
		EMoveState.STATE_ALLOW_RETRY:
			if btn_retry != null:
				btn_retry.enable_btn(true)
			_set_state(EMoveState.STATE_RETRY_IDLE)
		EMoveState.STATE_RETRY_IDLE:
			pass
		_:
			pass
	return state


# @c_ref: sub_4C1507, sub_4C135C (ca_part1.c:158064-158077, 158190-158215)
func on_command(ctrl_id: int) -> void:
	if ctrl_id == CTRL_ID_RETRY:
		if btn_retry != null and btn_retry.disabled:
			return
		_set_state(EMoveState.STATE_SEND_MOVE)
	elif ctrl_id == CTRL_ID_CANCEL:
		move_cancel_sent.emit(PACKET_MOVE_CANCEL)
		close_loading()


func get_remaining_wait_ms(now_tick: int) -> int:
	var timeout_ms: int = timeout_units * ms_per_unit
	if state != EMoveState.STATE_WAITING:
		return 0
	var elapsed_ms: int = TICK_MULTIPLIER * maxi(0, now_tick - wait_start_tick)
	return maxi(0, timeout_ms - elapsed_ms)


func _set_state(new_state: int) -> void:
	if state != new_state:
		state = new_state
		state_changed.emit(state)


func _draw() -> void:
	super._draw()
	if progress_sprite != null and progress_sprite.is_valid():
		var fcnt: int = progress_sprite.get_frame_count()
		if fcnt > 0:
			var fidx: int = clampi(progress_frame, 0, fcnt - 1)
			var tex: Texture2D = progress_sprite.get_frame_texture(fidx)
			if tex != null:
				draw_texture(tex, POS_PROGRESS + progress_sprite.get_frame_offset(fidx))
