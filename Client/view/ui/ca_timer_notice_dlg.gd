# @orig_class: CTimerNoticeDlg
# @c_ref: sub_5FA119, sub_5FA15A, sub_5FA188, sub_5FA1B8, sub_5FA22A
# @port_phase: P2_UI_CORE
class_name CATimerNoticeDlg
extends CANoticeDlg

# Direct port of CTimerNoticeDlg (ca_part1.c:417793-417856).
# Verified C behavior:
#   - 1-button variant (sub_5FA119 / sub_5FA188): inherits CNoticeDlg (sub_5F9B52),
#     stores tick countdown in this[440] = a2; OnUpdate decrements by 1 per tick
#     and closes via vtable+168(this, 1) when countdown reaches 0 (result ID = 1).
#   - 2-button sibling (sub_5FA1B8 / sub_5FA22A, off_C3D18C): inherits CNoticeDlg (sub_5F9C57),
#     stores tick countdown in this[621] = a2; OnUpdate decrements by 1 per tick
#     and closes via vtable+168(this, 2) when countdown reaches 0 (result ID = 2).

signal timer_expired()

const TIMEOUT_RESULT_SINGLE_BTN: int = 1
const TIMEOUT_RESULT_TWO_BTN: int = 2

var remaining_ticks: int = 0
var raw_timeout_param: int = 0
var timeout_result_id: int = TIMEOUT_RESULT_SINGLE_BTN
var timeout_sec: float = 0.0
var elapsed_sec: float = 0.0
var timer_running: bool = false


# @c_ref: sub_5FA119, sub_5FA1B8 (ca_part1.c:417793-417856)
func _init(
	p_id: int = 0,
	p_timeout_ticks: int = 0,
	p_layout: int = ENoticeLayout.LAYOUT_SINGLE_CLOSE,
	p_bg_sprite: String = ""
) -> void:
	super._init(p_id, p_layout, p_bg_sprite)
	raw_timeout_param = maxi(0, p_timeout_ticks)
	remaining_ticks = raw_timeout_param
	timeout_result_id = TIMEOUT_RESULT_TWO_BTN if p_layout != ENoticeLayout.LAYOUT_SINGLE_CLOSE else TIMEOUT_RESULT_SINGLE_BTN
	timer_running = remaining_ticks > 0


# @c_ref: sub_5FA188, sub_5FA22A (ca_part1.c:417809-417856)
func tick_frame() -> bool:
	if not timer_running or is_closed:
		return false
	if remaining_ticks > 0:
		remaining_ticks -= 1
	if remaining_ticks <= 0:
		timer_running = false
		timer_expired.emit()
		close_with_result(timeout_result_id)
		return true
	return false


func start_timer(duration_sec: float) -> void:
	timeout_sec = maxf(0.0, duration_sec)
	elapsed_sec = 0.0
	remaining_ticks = 0
	timer_running = timeout_sec > 0.0


func tick_timer(delta: float) -> bool:
	if not timer_running or is_closed:
		return false
	if timeout_sec > 0.0:
		elapsed_sec += maxf(0.0, delta)
		if elapsed_sec >= timeout_sec:
			timer_running = false
			timer_expired.emit()
			close_with_result(timeout_result_id)
			return true
		return false
	return tick_frame()


func _process(delta: float) -> void:
	tick_timer(delta)
