# @orig_class: CGOTileStaticFishing
class_name TestGOTileStaticFishing
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_and_inheritance()
	_test_init_static_compat()
	return _failures


func _test_ctor_and_inheritance() -> void:
	var f := GOTileStaticFishing.new()
	_expect_eq(f is GOTileStatic, true, "ctor.inherits_static")
	_expect_eq(f.tile_info.is_empty(), true, "ctor.tile_info_empty")
	_expect_eq(f.grid_row, -1, "ctor.grid_row")
	_expect_eq(f.grid_col, -1, "ctor.grid_col")


func _test_init_static_compat() -> void:
	var f := GOTileStaticFishing.new()
	var states: Array = [{"frames": [{"delay": 2}]}]
	f.init_static_tile(null, "TileFishing/Spot01", 3, 4, 0, 0, states, {"tile_type": 1})
	_expect_eq(f.grid_row, 3, "init.grid_row")
	_expect_eq(f.grid_col, 4, "init.grid_col")
	_expect_eq(f.pos_x, 160, "init.pos_x")
	_expect_eq(f.pos_y, 159, "init.pos_y")
	_expect_eq(f.state, 0, "init.state_0")
	_expect_eq(f.is_valid, true, "init.is_valid")
	_expect_eq(f.step_fixed_anim(), 5, "step.delegates_to_fixed")
