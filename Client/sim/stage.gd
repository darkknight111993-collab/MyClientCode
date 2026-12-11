# @orig_class: CStage
# @status: done
class_name Stage
extends RefCounted

const TIMEOUT_INF: int = 0x7FFFFFFF
const DEFAULT_FADE_DURATION_MS: int = 400

var stage_id: int = -1
var next_stage_id: int = -1
var auto_load_bgm: bool = true
var enter_time_ms: int = 0
var timeout_ms: int = TIMEOUT_INF
var fade_alpha: int = 0
var fade_duration_ms: int = DEFAULT_FADE_DURATION_MS
var total_ticks: int = 0
var pending_post_enter_hook: bool = false
var pending_transition: bool = false
var is_active: bool = false
var mouse_x: int = 0
var mouse_y: int = 0
var active_bgm: String = ""

var _post_enter_callback: Callable = Callable()
var _transition_callback: Callable = Callable()


# @orig_method: 0x006A92FB CStage::CStage
func _init(p_stage_id: int = -1) -> void:
	stage_id = p_stage_id


func set_post_enter_callback(cb: Callable) -> void:
	_post_enter_callback = cb


func set_transition_callback(cb: Callable) -> void:
	_transition_callback = cb


func get_bgm_name() -> String:
	return ""


# @orig_method: 0x006A3E34 CStage::OnEnter
func on_enter(now_ms: int = 0) -> void:
	is_active = true
	if now_ms > 0:
		enter_time_ms = now_ms & 0xFFFFFFFF
	pending_post_enter_hook = true
	active_bgm = get_bgm_name() if auto_load_bgm else ""


# @orig_method: 0x006A528C CStage::PreTick
func pre_tick() -> bool:
	return true


func request_transition(target_stage_id: int) -> void:
	next_stage_id = target_stage_id
	pending_transition = true


# @orig_method: 0x006927FE CStage::OnPostEnterReady
func on_post_enter_ready() -> void:
	if _post_enter_callback.is_valid():
		_post_enter_callback.call()


func on_transition_ready(target_stage_id: int) -> void:
	if _transition_callback.is_valid():
		_transition_callback.call(target_stage_id)


# @orig_method: 0x006A32F1 CStage::OnUpdate
func on_update(_ticks: int, p_total_ticks: int, _now_ms: int = 0) -> void:
	total_ticks = p_total_ticks & 0xFFFFFFFF
	if pending_post_enter_hook:
		pending_post_enter_hook = false
		on_post_enter_ready()
	if pending_transition:
		pending_transition = false
		on_transition_ready(next_stage_id)


# @orig_method: 0x0069B08E CStage::OnLeave
func on_leave() -> void:
	is_active = false
	active_bgm = ""


# @orig_method: 0x0069270E CStage::OnMouseMove
func on_mouse_move(x: int, y: int) -> int:
	mouse_x = x
	mouse_y = y
	return 0


# @orig_method: 0x0069282F CStage::StepFadeIn
func step_fade_in(now_ms: int) -> int:
	if fade_alpha <= 0:
		fade_alpha = 1
		enter_time_ms = now_ms & 0xFFFFFFFF
	else:
		if fade_duration_ms <= 0:
			fade_duration_ms = DEFAULT_FADE_DURATION_MS
		var elapsed_ms: int = (now_ms - enter_time_ms) & 0xFFFFFFFF
		fade_alpha = int(((elapsed_ms << 8) & 0xFFFFFFFF) / fade_duration_ms)
	return fade_alpha
