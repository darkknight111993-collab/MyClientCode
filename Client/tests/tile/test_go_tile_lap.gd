# @orig_class: CGOTileLap
class_name TestGOTileLap
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_trigger_and_repeat_pass()
	_test_reset_slot_and_step_return()
	return _failures


func _test_ctor_defaults() -> void:
	var lap := GOTileLap.new()
	_expect_eq(lap.lap_mask, 0, "ctor.lap_mask")
	_expect_eq(lap.lap_mode, -2, "ctor.lap_mode")
	_expect_eq(lap.slot_count_0, 0, "ctor.slot_count_0")
	_expect_eq(lap.slot_count_1, 0, "ctor.slot_count_1")


func _test_trigger_and_repeat_pass() -> void:
	var lap := GOTileLap.new()
	lap.init_lap(null, "Tile00_Ground/Lap", 2, 2, 0, 0, [], {"lap_mode": 0})
	_expect_eq(lap.lap_mode, 0, "init.lap_mode_0")

	lap.trigger_slot(0)
	_expect_eq(lap.lap_mask, 1, "trig0.mask")
	_expect_eq(lap.slot_count_0, 1, "trig0.count")
	_expect_eq(lap.state, 1, "trig0.state")

	# Repeat pass when lap_mode == 0 uses lap_mask + 5
	lap.trigger_slot(0)
	_expect_eq(lap.slot_count_0, 2, "trig0_repeat.count")
	_expect_eq(lap.state, 6, "trig0_repeat.state_6")

	lap.trigger_slot(1)
	_expect_eq(lap.lap_mask, 3, "trig1.mask")
	_expect_eq(lap.slot_count_1, 1, "trig1.count")
	_expect_eq(lap.state, 3, "trig1.state")

	# Out-of-range slot (> 1) is ignored
	lap.trigger_slot(2)
	_expect_eq(lap.lap_mask, 3, "trig2_oob.mask_unchanged")

	# When lap_mode != 0, repeat pass stays at lap_mask
	lap.init_lap(null, "Tile00_Ground/Lap", 2, 2, 0, 0, [], {"extra_s16": 1})
	_expect_eq(lap.lap_mode, 1, "init.lap_mode_from_extra_s16")
	lap.trigger_slot(0)
	lap.trigger_slot(0)
	_expect_eq(lap.state, 1, "trig0_nonzero_mode.stays_1")


func _test_reset_slot_and_step_return() -> void:
	var lap := GOTileLap.new()
	var states: Array = []
	for _i in range(10):
		states.append({"frames": [{"delay": 1}]})
	lap.init_lap(null, "Tile00_Ground/Lap", 1, 1, 0, 0, states, {"lap_mode": 0})

	lap.trigger_slot(0)
	lap.trigger_slot(0)
	_expect_eq(lap.state, 6, "reset.pre_state_6")
	_expect_eq(lap.lap_mask, 1, "reset.pre_mask_1")

	lap.reset_slot(0)
	_expect_eq(lap.lap_mask, 0, "reset.clears_mask")
	_expect_eq(lap.state, 9, "reset.from_6_to_9")
	_expect_eq(lap.emitted_sounds.has(125), true, "reset.sfx_125")

	# StepAnim loops (ret == 2) from state 9 -> returns to lap_mask (0)
	var ret: int = lap.step_anim()
	_expect_eq(ret, 2, "step.loop_ret_2")
	_expect_eq(lap.state, 0, "step.returns_to_lap_mask")

	# Reset from state < 6 transitions to state 4, then loops back to lap_mask
	lap.trigger_slot(1)
	_expect_eq(lap.lap_mask, 2, "reset4.mask_2")
	lap.reset_slot(0)
	_expect_eq(lap.state, 4, "reset4.state_4")
	_expect_eq(lap.step_anim(), 2, "reset4.step_ret_2")
	_expect_eq(lap.state, 2, "reset4.returns_to_mask_2")
