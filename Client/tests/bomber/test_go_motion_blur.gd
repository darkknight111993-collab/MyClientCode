# @orig_class: CGOMotionBlur
class_name TestGOMotionBlur
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func _expect_approx(actual: float, expected: float, tol: float, label: String) -> void:
	if absf(actual - expected) > tol:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_patterns_and_trigger()
	_test_fade_completion_and_non_loop_end()
	return _failures


func _make_states(count: int = 2, delay: int = 1) -> Array:
	var arr: Array = []
	for _i in range(count):
		arr.append({"frames": [{"delay": delay}]})
	return arr


func _test_ctor_patterns_and_trigger() -> void:
	var mb := GOMotionBlur.new()
	_expect_eq(mb is GameObject, true, "ctor.extends_game_object")
	_expect_eq(mb.fade_finished, true, "ctor.fade_finished")
	_expect_eq(mb.alpha, 255, "ctor.alpha")
	_expect_eq(mb.fade_speed, 15, "ctor.fade_speed")
	_expect_eq(mb.loop_anim, false, "ctor.loop_anim")
	_expect_approx(mb.get_alpha_normalized(), 1.0, 0.0001, "alpha.norm_1")

	_expect_eq(GOMotionBlur.get_motion_blur_pattern(4), "MotionBlur/ShinyBlur%02d", "pattern.4")
	_expect_eq(GOMotionBlur.get_motion_blur_pattern(22), "MotionBlur/GalagaBlur%02d", "pattern.22")
	_expect_eq(GOMotionBlur.get_motion_blur_pattern(99), "", "pattern.unknown_empty")
	_expect_eq(GOMotionBlur.format_floor_effect_name(2, 3), "MotionBlur/FloorEffect2_3", "format_floor_name")

	# Trigger advances cyclic state index
	mb.trigger(80, 120, "MotionBlur/FloorEffect0_0", _make_states(2, 1), true)
	_expect_eq(mb.is_valid, true, "trigger.valid")
	_expect_eq(mb.fade_finished, false, "trigger.fade_not_finished")
	_expect_eq(mb.alpha, 255, "trigger.alpha_255")
	_expect_eq(mb.state, 0, "trigger.first_state_0")
	mb.trigger(120, 120)
	_expect_eq(mb.state, 1, "trigger.second_state_1")
	mb.reset_blur()
	_expect_eq(mb.is_valid, false, "reset.invalid")
	_expect_eq(mb.fade_finished, true, "reset.fade_finished")
	_expect_eq(mb.alpha, 255, "reset.alpha_255")


func _test_fade_completion_and_non_loop_end() -> void:
	var mb := GOMotionBlur.new()
	mb.trigger(40, 80, "MotionBlur/FloorEffect1_0", _make_states(1, 1), true)
	for _i in range(16):
		_expect_eq(mb.step_anim(), 1, "fade.tick_ret_1")
	_expect_eq(mb.alpha, 15, "fade.tick16_alpha_15")
	_expect_eq(mb.is_valid, true, "fade.tick16_valid")
	_expect_eq(mb.fade_finished, false, "fade.tick16_not_finished")

	# Tick 17: alpha == 0 <= 0 -> fade_finished = true, valid = false, returns 0
	_expect_eq(mb.step_anim(), 0, "fade.tick17_ret_0")
	_expect_eq(mb.alpha, 0, "fade.tick17_alpha_0")
	_expect_eq(mb.is_alpha_depleted(), true, "fade.depleted")
	_expect_eq(mb.fade_finished, true, "fade.tick17_finished")
	_expect_eq(mb.is_valid, false, "fade.tick17_invalid")

	# Non-looping ends immediately on ANIM_END (2)
	var mb_once := GOMotionBlur.new()
	mb_once.trigger(40, 80, "MotionBlur/FloorEffect1_0", _make_states(1, 1), false)
	_expect_eq(mb_once.step_anim(), 0, "nonloop.anim_end_ret_0")
	_expect_eq(mb_once.fade_finished, true, "nonloop.fade_finished")
	_expect_eq(mb_once.is_valid, false, "nonloop.invalid")
