# @orig_class: CGOTileEntrance
class_name TestGOTileEntrance
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_and_step_anim()
	return _failures


func _test_ctor_and_step_anim() -> void:
	var e := GOTileEntrance.new()
	_expect_eq(e is GOTileGround, true, "ctor.inherits_ground")
	_expect_eq(e.grid_row, -1, "ctor.grid_row")
	_expect_eq(e.grid_col, -1, "ctor.grid_col")

	var states: Array = [{"frames": [{"delay": 1}, {"delay": 1}]}]
	e.init_ground(null, "TileRPG_Ground/Entrance01", 2, 4, 0, 0, states)
	_expect_eq(e.step_anim(), 4, "step.advance_frame")
	_expect_eq(e.step_anim(), 2, "step.loop_ret_2")
