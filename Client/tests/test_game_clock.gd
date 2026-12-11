# @orig_class: CGameClock
class_name TestGameClock
extends RefCounted

var _failures: Array[String] = []
var _mock_ms: int = 0


func _now() -> int:
	return _mock_ms


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_live_time_get_time()
	_test_wrap_around()
	_test_catch_up_clamp_and_spiral_guard()
	_test_single_step_and_frame_cap()
	_test_start_clock_rtt()
	_test_elapsed_freeze_unfreeze()
	_test_pause_resume_and_controls()
	_test_u32_wrap_match_clock()
	_test_start_clock_resets_freeze_and_pause()
	return _failures


func _test_live_time_get_time() -> void:
	var live := GameClock.new()
	var t1: int = live.time_get_time()
	var t2: int = live.time_get_time()
	if t1 < 0 or t1 > 0xFFFFFFFF:
		_failures.append("live.range_t1: %d" % t1)
	if t2 < t1:
		_failures.append("live.monotonic: t2=%d < t1=%d" % [t2, t1])


func _test_wrap_around() -> void:
	_mock_ms = 0xFFFFFFE0
	var clk := GameClock.new(_now)
	_mock_ms = 0x0000001C
	_expect_eq(clk.step_frame(), 2, "wrap.ticks")
	_expect_eq(clk.last_tick_ms, 0x0000001C, "wrap.last_tick_ms")

	_mock_ms = 0xFFFFFC18
	clk.set_server_time(100)
	_mock_ms = 0x000003E8
	_expect_eq(clk.get_sync_elapsed_sec(), 2, "wrap.sync_sec")


func _test_catch_up_clamp_and_spiral_guard() -> void:
	_mock_ms = 1000
	var clk := GameClock.new(_now)
	_mock_ms = 1600 # 600ms -> 20 raw ticks
	_expect_eq(clk.step_frame(), 15, "clamp.ticks")
	_expect_eq(clk.total_ticks, 15, "clamp.total_ticks")
	_expect_eq(clk.dropped_ticks, 14, "clamp.dropped_ticks")
	_expect_eq(clk.last_tick_ms, 1600, "clamp.last_tick_ms_uses_raw")


func _test_single_step_and_frame_cap() -> void:
	_mock_ms = 1000
	var clk := GameClock.new(_now)
	clk.single_step = true
	_mock_ms = 1090
	_expect_eq(clk.step_frame(), 1, "single_step.ticks")
	_expect_eq(clk.total_ticks, 1, "single_step.total")
	_expect_eq(clk.last_tick_ms, 1090, "single_step.last_tick_ms")

	_mock_ms = 2012
	_expect_eq(clk.get_remaining_frame_ms(2000), 18, "frame_cap.remaining")
	_mock_ms = 2035
	_expect_eq(clk.get_remaining_frame_ms(2000), 0, "frame_cap.over_budget")


func _test_start_clock_rtt() -> void:
	_mock_ms = 5000
	var clk := GameClock.new(_now)
	clk.start_clock(180000, 40)
	_expect_eq(clk.clock_active, true, "start_clock.active")
	_expect_eq(clk.clock_running, true, "start_clock.running")
	_expect_eq(clk.clock_start_ms, 4980, "start_clock.half_rtt")
	_expect_eq(clk.clock_duration_ms, 180000, "start_clock.duration")


func _test_elapsed_freeze_unfreeze() -> void:
	_mock_ms = 1000
	var clk := GameClock.new(_now)
	_expect_eq(clk.is_clock_active(), false, "elapsed.inactive_flag")
	_expect_eq(clk.get_elapsed_ms(), 0, "elapsed.inactive_zero")

	clk.start_clock(180000, 0)
	_expect_eq(clk.is_clock_active(), true, "elapsed.active_flag")
	_expect_eq(clk.clock_start_ms, 1000, "elapsed.start_ms")
	_expect_eq(clk.get_elapsed_ms(), 0, "elapsed.at_start")

	_mock_ms = 6000
	_expect_eq(clk.get_elapsed_ms(), 5000, "elapsed.at_6000")

	# Spec vector 5: freeze(1000, 5000) at t=6000
	clk.freeze(1000, 5000)
	_expect_eq(clk.clock_frozen, true, "freeze.flag")
	_expect_eq(clk.clock_start_ms, 2000, "freeze.adjusted_start_ms")
	_expect_eq(clk.freeze_start_ms, 6000, "freeze.freeze_start_ms")
	_expect_eq(clk.freeze_duration_ms, 1000, "freeze.duration_ms")
	_expect_eq(clk.frozen_elapsed_ms, 5000, "freeze.frozen_elapsed_ms")

	_mock_ms = 6500
	_expect_eq(clk.get_elapsed_ms(), 5000, "freeze.held_at_6500")
	_expect_eq(clk.clock_frozen, true, "freeze.still_frozen_6500")

	# Boundary <= is inclusive at 0x006E1A14
	_mock_ms = 7000
	_expect_eq(clk.get_elapsed_ms(), 5000, "freeze.boundary_7000")
	_expect_eq(clk.clock_frozen, true, "freeze.still_frozen_7000")

	# Auto-unfreeze when elapsed > freeze_duration_ms
	_mock_ms = 7001
	_expect_eq(clk.get_elapsed_ms(), 5001, "freeze.auto_unfreeze_7001")
	_expect_eq(clk.clock_frozen, false, "freeze.cleared_7001")

	# Early unfreeze clamp (no backward jump): raw = 6500 - 2000 = 4500 < 5000
	_mock_ms = 6000
	clk.set_start_ms(1000)
	clk.freeze(1000, 5000)
	_mock_ms = 6500
	clk.unfreeze()
	_expect_eq(clk.clock_frozen, false, "unfreeze.early_clears")
	_expect_eq(clk.clock_start_ms, 1500, "unfreeze.early_clamps_start")
	_expect_eq(clk.get_elapsed_ms(), 5000, "unfreeze.early_no_backward_jump")

	# Unfreeze when not frozen is a safe no-op
	clk.unfreeze()
	_expect_eq(clk.clock_start_ms, 1500, "unfreeze.noop_when_unfrozen")


func _test_pause_resume_and_controls() -> void:
	_mock_ms = 1000
	var clk := GameClock.new(_now)
	clk.start_clock(180000, 0)
	_expect_eq(clk.get_duration_ms(), 180000, "controls.duration")

	# Spec vector 6: Pause at t=4000, Resume at t=5200
	_mock_ms = 4000
	clk.pause()
	_expect_eq(clk.pause_start_ms, 4000, "pause.start_ms")
	_expect_eq(clk.paused_elapsed_ms, 3000, "pause.elapsed_ms")
	_expect_eq(clk.get_paused_ms(), 0, "pause.paused_ms_before_resume")

	_mock_ms = 5200
	clk.resume()
	_expect_eq(clk.get_paused_ms(), 1200, "resume.paused_ms")
	_expect_eq(clk.pause_start_ms, 0, "resume.clears_pause_start")

	# Resume when not paused does not change paused_ms
	_mock_ms = 5500
	clk.resume()
	_expect_eq(clk.get_paused_ms(), 1200, "resume.noop_when_not_paused")

	# Calling pause() while already paused calls resume() first (0x006E1B3D)
	_mock_ms = 6000
	clk.pause()
	_mock_ms = 6500
	clk.pause()
	_expect_eq(clk.get_paused_ms(), 1700, "pause.re_pause_accumulates")
	_expect_eq(clk.pause_start_ms, 6500, "pause.re_pause_updates_start")
	_expect_eq(clk.paused_elapsed_ms, 5500, "pause.re_pause_updates_elapsed")

	# AdvanceStartMs & SetStartMs & Stop
	clk.advance_start_ms(800)
	_expect_eq(clk.clock_start_ms, 200, "controls.advance_start_ms")
	_expect_eq(clk.get_elapsed_ms(), 6300, "controls.elapsed_after_advance")

	clk.set_start_ms(500)
	_expect_eq(clk.clock_start_ms, 500, "controls.set_start_ms")
	_expect_eq(clk.get_elapsed_ms(), 6000, "controls.elapsed_after_set_start")

	clk.stop_clock()
	_expect_eq(clk.is_clock_active(), false, "controls.stop_inactive")
	_expect_eq(clk.get_elapsed_ms(), 0, "controls.stop_elapsed_zero")


func _test_u32_wrap_match_clock() -> void:
	_mock_ms = 0xFFFFFF00
	var clk := GameClock.new(_now)
	clk.start_clock(180000, 0)

	_mock_ms = 0x00000100
	_expect_eq(clk.get_elapsed_ms(), 512, "wrap_clock.elapsed_across_u32")

	# Freeze across u32 wrap-around
	_mock_ms = 0xFFFFFFF0
	clk.freeze(1000, 752)
	_mock_ms = 0x000003D8 # 0xFFFFFFF0 + 1000 = 0x1000003D8 -> u32 0x000003D8
	_expect_eq(clk.get_elapsed_ms(), 752, "wrap_clock.freeze_boundary")
	_expect_eq(clk.clock_frozen, true, "wrap_clock.still_frozen")

	_mock_ms = 0x000003D9 # 1001ms elapsed -> auto-unfreezes (1241 - 1000 = 241)
	_expect_eq(clk.get_elapsed_ms(), 241, "wrap_clock.auto_unfreeze_u32")
	_expect_eq(clk.clock_frozen, false, "wrap_clock.unfrozen")

	# Pause/Resume across u32 wrap-around
	_mock_ms = 0xFFFFFFE0
	clk.pause()
	_mock_ms = 0x00000020
	clk.resume()
	_expect_eq(clk.get_paused_ms(), 64, "wrap_clock.pause_resume_u32")


func _test_start_clock_resets_freeze_and_pause() -> void:
	_mock_ms = 1000
	var clk := GameClock.new(_now)
	clk.start_clock(180000, 0)

	# Accumulate paused_ms, leave an active pause, and leave clock frozen
	_mock_ms = 2000
	clk.pause()
	_mock_ms = 2500
	clk.resume()
	_expect_eq(clk.get_paused_ms(), 500, "reset_start.setup_paused_ms")

	_mock_ms = 3000
	clk.pause()
	clk.freeze(1000, 5000)
	_expect_eq(clk.clock_frozen, true, "reset_start.setup_frozen")
	_expect_eq(clk.pause_start_ms, 3000, "reset_start.setup_pause_start")

	# Vector 7 (0x006E1AF7): start_clock() clears freeze and pause state
	_mock_ms = 4000
	clk.start_clock(60000, 0)
	_expect_eq(clk.is_clock_active(), true, "reset_start.active")
	_expect_eq(clk.clock_running, true, "reset_start.running")
	_expect_eq(clk.get_duration_ms(), 60000, "reset_start.duration")
	_expect_eq(clk.clock_start_ms, 4000, "reset_start.start_ms")
	_expect_eq(clk.clock_frozen, false, "reset_start.clears_frozen")
	_expect_eq(clk.frozen_elapsed_ms, 0, "reset_start.clears_frozen_elapsed")
	_expect_eq(clk.freeze_duration_ms, 0, "reset_start.clears_freeze_dur")
	_expect_eq(clk.freeze_start_ms, 0, "reset_start.clears_freeze_start")
	_expect_eq(clk.pause_start_ms, 0, "reset_start.clears_pause_start")
	_expect_eq(clk.paused_elapsed_ms, 0, "reset_start.clears_paused_elapsed")
	_expect_eq(clk.get_paused_ms(), 0, "reset_start.clears_paused_ms")
	_expect_eq(clk.get_elapsed_ms(), 0, "reset_start.elapsed_zero")
