# @orig_class: CGOTileStatic
class_name TestGOTileStatic
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_ctor_defaults()
	_test_init_static_tile()
	return _failures


func _test_ctor_defaults() -> void:
	var s := GOTileStatic.new()
	_expect_eq(s.tile_info.is_empty(), true, "ctor.tile_info_empty")
	_expect_eq(s.grid_row, -1, "ctor.grid_row")
	_expect_eq(s.grid_col, -1, "ctor.grid_col")


func _test_init_static_tile() -> void:
	var s := GOTileStatic.new()
	s.set_state(3)
	s.init_static_tile(
		null,
		"Tile00_Static/Tree",
		2,
		5,
		0,
		0,
		[],
		{"tile_type": 1, "width_tiles": 1, "height_tiles": 1}
	)
	_expect_eq(s.grid_row, 2, "init.grid_row")
	_expect_eq(s.grid_col, 5, "init.grid_col")
	_expect_eq(s.pos_x, 200, "init.pos_x")
	_expect_eq(s.pos_y, 119, "init.pos_y")
	_expect_eq(s.state, 0, "init.resets_state_0")
	_expect_eq(s.tile_info.get("tile_type", -1), 1, "init.tile_info_type")
	_expect_eq(s.is_valid, true, "init.is_valid")
	_expect_eq(s.get_template_tile_type(), MapEnums.ETileType.TILE_STATIC, "init.template_tile_type")
