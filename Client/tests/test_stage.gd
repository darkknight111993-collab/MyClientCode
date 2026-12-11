# @orig_class: CStage
class_name TestStage
extends RefCounted

var _failures: Array[String] = []
var _transitioned_to: Array[int] = []
var _post_enter_count: int = 0


func _on_transition(target_id: int) -> void:
	_transitioned_to.append(target_id)


func _on_post_enter() -> void:
	_post_enter_count += 1


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_transitioned_to.clear()
	_post_enter_count = 0
	_test_ctor_defaults()
	_test_lifecycle_and_transition()
	_test_step_fade_in()
	_test_post_enter_hook_and_preserves_total_ticks()
	return _failures


func _test_ctor_defaults() -> void:
	var st := Stage.new(StageEnums.EStageId.STAGE_GAME)
	_expect_eq(st.stage_id, 4, "ctor.stage_id")
	_expect_eq(st.next_stage_id, -1, "ctor.next_stage_id")
	_expect_eq(st.auto_load_bgm, true, "ctor.auto_load_bgm")
	_expect_eq(st.timeout_ms, 0x7FFFFFFF, "ctor.timeout_ms")
	_expect_eq(st.total_ticks, 0, "ctor.total_ticks")
	_expect_eq(st.pending_transition, false, "ctor.pending_transition")
	_expect_eq(st.is_active, false, "ctor.is_active")


func _test_lifecycle_and_transition() -> void:
	var st := Stage.new(StageEnums.EStageId.STAGE_GAME)
	st.set_transition_callback(_on_transition)

	st.on_enter(1234)
	_expect_eq(st.is_active, true, "enter.is_active")
	_expect_eq(st.enter_time_ms, 1234, "enter.enter_time_ms")
	_expect_eq(st.pre_tick(), true, "pre_tick")
	_expect_eq(st.on_mouse_move(320, 240), 0, "mouse_move.ret")
	_expect_eq(st.mouse_x, 320, "mouse_move.x")
	_expect_eq(st.mouse_y, 240, "mouse_move.y")

	st.request_transition(StageEnums.EStageId.STAGE_LOBBY)
	_expect_eq(st.pending_transition, true, "req.pending")
	_expect_eq(st.next_stage_id, 2, "req.next_id")

	st.on_update(1, 42, 1264)
	_expect_eq(st.total_ticks, 42, "update.total_ticks")
	_expect_eq(st.pending_transition, false, "update.clears_pending")
	_expect_eq(_transitioned_to, [2], "update.callback_fired_once")

	st.on_leave()
	_expect_eq(st.is_active, false, "leave.is_active")


func _test_step_fade_in() -> void:
	var st := Stage.new(StageEnums.EStageId.STAGE_GAME)
	_expect_eq(st.fade_alpha, 0, "fade.default_alpha")
	_expect_eq(st.fade_duration_ms, 400, "fade.default_duration")

	# First call when fade_alpha <= 0 sets fade_alpha=1 and enter_time_ms=now_ms
	_expect_eq(st.step_fade_in(1000), 1, "fade.init_step_ret")
	_expect_eq(st.fade_alpha, 1, "fade.init_step_alpha")
	_expect_eq(st.enter_time_ms, 1000, "fade.init_step_enter_ms")

	# 0..256 progression over fade_duration_ms = 400 (0x0069282F)
	_expect_eq(st.step_fade_in(1100), 64, "fade.quarter_100ms")
	_expect_eq(st.step_fade_in(1200), 128, "fade.half_200ms")
	_expect_eq(st.step_fade_in(1400), 256, "fade.complete_400ms")
	_expect_eq(st.step_fade_in(1500), 320, "fade.over_500ms")

	# Non-positive fade_duration_ms falls back to DEFAULT_FADE_DURATION_MS (400)
	st.fade_duration_ms = 0
	_expect_eq(st.step_fade_in(1200), 128, "fade.zero_duration_fallback_ret")
	_expect_eq(st.fade_duration_ms, 400, "fade.zero_duration_fallback_val")

	# u32 wrap-around for (now_ms - enter_time_ms)
	st.enter_time_ms = 0xFFFFFF9C # 0x100000000 - 100
	_expect_eq(st.step_fade_in(100), 128, "fade.u32_wrap_200ms")


func _test_post_enter_hook_and_preserves_total_ticks() -> void:
	_transitioned_to.clear()
	_post_enter_count = 0
	var st := Stage.new(StageEnums.EStageId.STAGE_GAME)
	st.set_post_enter_callback(_on_post_enter)
	st.set_transition_callback(_on_transition)

	# OnEnter (0x006A3E34) sets pending_post_enter_hook=true and preserves total_ticks
	st.total_ticks = 99
	st.on_enter(1000)
	_expect_eq(st.total_ticks, 99, "post_enter.preserves_total_ticks")
	_expect_eq(st.enter_time_ms, 1000, "post_enter.sets_enter_ms_when_gt_0")
	_expect_eq(st.pending_post_enter_hook, true, "post_enter.sets_pending_hook")
	_expect_eq(st.pending_transition, false, "post_enter.transition_stays_false")

	# on_enter(0) preserves existing enter_time_ms
	st.on_enter(0)
	_expect_eq(st.enter_time_ms, 1000, "post_enter.zero_preserves_enter_ms")

	# First on_update dispatches on_post_enter_ready() once without firing transition
	st.on_update(1, 100, 1030)
	_expect_eq(st.total_ticks, 100, "post_enter.updates_total_ticks")
	_expect_eq(st.pending_post_enter_hook, false, "post_enter.clears_pending_hook")
	_expect_eq(_post_enter_count, 1, "post_enter.fires_once")
	_expect_eq(_transitioned_to.size(), 0, "post_enter.no_spurious_transition")

	# Second on_update does not re-fire post_enter_hook
	st.on_update(1, 101, 1060)
	_expect_eq(_post_enter_count, 1, "post_enter.does_not_refire")

	# request_transition() remains independent
	st.request_transition(StageEnums.EStageId.STAGE_LOBBY)
	st.on_update(1, 102, 1090)
	_expect_eq(_transitioned_to, [StageEnums.EStageId.STAGE_LOBBY], "post_enter.transition_independent")
	_expect_eq(_post_enter_count, 1, "post_enter.count_unchanged_on_transition")
