# @orig_class: CMapAction
class_name TestMapAction
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_bind_non_null_grid()
	_test_bind_null_grid()
	return _failures


func _test_ctor_defaults() -> void:
	var act := MapAction.new()
	_expect_eq(act.action_id, -1, "ctor.action_id")
	_expect_eq(act.is_bound_state, 0, "ctor.is_bound_state")
	_expect_eq(act.tile_grid, null, "ctor.tile_grid")
	_expect_eq(act.map_cols, 15, "ctor.map_cols")
	_expect_eq(act.map_rows, 13, "ctor.map_rows")

	var act2 := MapAction.new(42)
	_expect_eq(act2.action_id, 42, "ctor.custom_action_id")


func _test_bind_non_null_grid() -> void:
	var act := MapAction.new()
	var grid := TileGrid.new(17, 15)
	_expect_eq(act.bind_map(grid), true, "bind.ret")
	_expect_eq(act.tile_grid, grid, "bind.tile_grid")
	_expect_eq(act.map_cols, 17, "bind.cols")
	_expect_eq(act.map_rows, 15, "bind.rows")


func _test_bind_null_grid() -> void:
	var act := MapAction.new()
	_expect_eq(act.bind_map(null), true, "bind_null.ret")
	_expect_eq(act.tile_grid, null, "bind_null.grid")
	_expect_eq(act.map_cols, 15, "bind_null.preserves_default_cols")
	_expect_eq(act.map_rows, 13, "bind_null.preserves_default_rows")

	var grid := TileGrid.new(19, 11)
	act.bind_map(grid)
	_expect_eq(act.bind_map(null), true, "rebind_null.ret")
	_expect_eq(act.tile_grid, null, "rebind_null.grid")
	_expect_eq(act.map_cols, 19, "rebind_null.preserves_prior_cols")
	_expect_eq(act.map_rows, 11, "rebind_null.preserves_prior_rows")
