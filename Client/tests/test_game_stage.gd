# @orig_class: CGameStage
class_name TestGameStage
extends RefCounted

var _failures: Array[String] = []
var _mock_ms: int = 0
var _sub_ticks: Array[int] = []


func _now() -> int:
	return _mock_ms


func _on_sub_tick(tick_id: int) -> void:
	_sub_ticks.append(tick_id)


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_sub_ticks.clear()
	_test_ctor_and_intro()
	_test_active_match_countdown_and_result()
	_test_pause_guard()
	_test_remaining_match_ms_with_freeze_and_pause()
	return _failures


func _test_ctor_and_intro() -> void:
	_mock_ms = 1000
	var gs := GameStage.new(_now)
	_expect_eq(gs.stage_id, 4, "ctor.stage_id")
	_expect_eq(gs.round_state, StageEnums.EGameRoundState.ROUND_INTRO, "ctor.round_state")
	_expect_eq(gs.match_tick_count, 0, "ctor.match_tick_count")
	_expect_eq(gs.match_paused, false, "ctor.match_paused")

	gs.on_enter(1000)
	_expect_eq(gs.intro_ready_sent, false, "enter.intro_ready_false")
	gs.on_update(1, 1, 1030)
	_expect_eq(gs.intro_ready_sent, true, "intro.ready_sent")
	_expect_eq(gs.match_tick_count, 0, "intro.no_match_tick")


func _test_active_match_countdown_and_result() -> void:
	_mock_ms = 1000
	var gs := GameStage.new(_now)
	gs.set_sub_tick_callback(_on_sub_tick)
	gs.on_enter(1000)
	gs.start_match(15000, 0)
	_expect_eq(gs.round_state, StageEnums.EGameRoundState.ROUND_PLAYING, "start.round_state")

	_mock_ms = 6000 # remaining = 10000ms (outside 1001..9999)
	gs.on_update(1, 1, 6000)
	_expect_eq(gs.get_remaining_match_ms(), 10000, "rem.10000")
	_expect_eq(gs.emitted_sounds.size(), 0, "sfx.not_at_10000")

	_mock_ms = 6001 # remaining = 9999ms (inside 1001..9999)
	gs.on_update(1, 2, 6001)
	_expect_eq(gs.get_remaining_match_ms(), 9999, "rem.9999")
	_expect_eq(gs.emitted_sounds, [165], "sfx.emits_165")

	_mock_ms = 16000 # remaining = 0
	gs.on_update(1, 3, 16000)
	_expect_eq(gs.get_remaining_match_ms(), 0, "rem.0")
	_expect_eq(gs.round_state, StageEnums.EGameRoundState.ROUND_RESULT, "end.round_result")


func _test_pause_guard() -> void:
	_sub_ticks.clear()
	_mock_ms = 1000
	var gs := GameStage.new(_now)
	gs.set_sub_tick_callback(_on_sub_tick)
	gs.on_enter(1000)
	gs.start_match(15000, 0)
	gs.match_paused = true

	_mock_ms = 2000
	gs.on_update(3, 10, 2000)
	_expect_eq(gs.match_tick_count, 1, "pause.match_tick_count")
	_expect_eq(_sub_ticks.size(), 0, "pause.skips_sub_ticks")


func _test_remaining_match_ms_with_freeze_and_pause() -> void:
	_mock_ms = 1000
	var gs := GameStage.new(_now)
	gs.on_enter(1000)
	gs.start_match(15000, 0)

	_mock_ms = 6000
	_expect_eq(gs.get_remaining_match_ms(), 10000, "rem_sync.base_5000_elapsed")

	# Freeze at elapsed=5000 for 1000ms -> remaining stays 10000 while frozen
	gs.match_clock.freeze(1000, 5000)
	_mock_ms = 6500
	_expect_eq(gs.get_remaining_match_ms(), 10000, "rem_sync.while_frozen")

	# Auto-unfreeze at 7001 -> clock_start_ms=2000, elapsed=5001 -> remaining=9999
	_mock_ms = 7001
	_expect_eq(gs.get_remaining_match_ms(), 9999, "rem_sync.after_auto_unfreeze")

	# Early unfreeze clamp (no jump backward/forward)
	_mock_ms = 8000 # elapsed=6000, remaining=9000
	gs.match_clock.freeze(1000, 6000)
	_mock_ms = 8500
	_expect_eq(gs.get_remaining_match_ms(), 9000, "rem_sync.second_freeze_held")
	gs.match_clock.unfreeze()
	_expect_eq(gs.get_remaining_match_ms(), 9000, "rem_sync.after_early_unfreeze")

	# Pause/resume adds match_clock.get_paused_ms() into total_paused_ms
	gs.match_clock.pause()
	_mock_ms = 9700
	gs.match_clock.resume()
	_expect_eq(gs.match_clock.get_paused_ms(), 1200, "rem_sync.paused_ms_1200")
	_expect_eq(gs.get_remaining_match_ms(), 9000, "rem_sync.after_pause_resume")
