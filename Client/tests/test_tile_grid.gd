# @orig_class: CMap
class_name TestTileGrid
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_bounds_and_clamp()
	_test_pixel_grid_conversions()
	_test_decode_tile_info_hex()
	_test_blocked_and_destroy_box()
	_test_is_blocked_modes()
	return _failures


func _test_bounds_and_clamp() -> void:
	var g := TileGrid.new(15, 13)
	_expect_eq(g.get_cols(), 15, "cols")
	_expect_eq(g.get_rows(), 13, "rows")
	_expect_eq(g.is_in_bounds(0, 0), true, "bounds.origin")
	_expect_eq(g.is_in_bounds(14, 12), true, "bounds.max")
	_expect_eq(g.is_in_bounds(-1, 0), false, "bounds.neg_col")
	_expect_eq(g.is_in_bounds(15, 0), false, "bounds.over_col")
	_expect_eq(g.is_in_bounds(0, 13), false, "bounds.over_row")
	_expect_eq(g.clamp_grid(-3, 20), Vector2i(0, 12), "clamp")


func _test_pixel_grid_conversions() -> void:
	_expect_eq(TileGrid.grid_to_pixel_anchor(4, 5), Vector2i(160, 239), "grid_to_pixel")
	_expect_eq(TileGrid.pixel_to_grid(160, 239), Vector2i(4, 5), "pixel_to_grid")


func _test_decode_tile_info_hex() -> void:
	var box_hex: String = "020000000000000001000000" + "00".repeat(40)
	var box_info: Dictionary = TileGrid.decode_tile_info_hex(box_hex)
	_expect_eq(box_info.get("tile_type", -1), MapEnums.ETileType.TILE_BOX, "hex.box.type")
	_expect_eq(box_info.get("movable", false), true, "hex.box.movable")

	var static_hex: String = "010000000300000001000000" + "00".repeat(40)
	var static_info: Dictionary = TileGrid.decode_tile_info_hex(static_hex)
	_expect_eq(static_info.get("tile_type", -1), MapEnums.ETileType.TILE_STATIC, "hex.static.type")
	_expect_eq(static_info.get("u32_1", 0), 3, "hex.static.w")
	_expect_eq(static_info.get("u32_2", 0), 1, "hex.static.h")


func _test_blocked_and_destroy_box() -> void:
	var g := TileGrid.new(15, 13)
	g.set_cell(1, 1, MapEnums.ETileType.TILE_STATIC, 100, 1)
	g.set_cell(2, 2, MapEnums.ETileType.TILE_BOX, 200, 1, true)
	g.set_cell(3, 3, MapEnums.ETileType.TILE_PASSABLE, 300, 1)

	_expect_eq(g.is_static_blocked(1, 1), true, "static.blocked")
	_expect_eq(g.is_blocked(1, 1, false), true, "static.is_blocked")

	_expect_eq(g.is_box_blocked(2, 2), true, "box.blocked")
	_expect_eq(g.is_blocked(2, 2, true), true, "box.is_blocked_true")
	_expect_eq(g.is_blocked(2, 2, false), false, "box.is_blocked_false")
	_expect_eq(g.destroy_box(2, 2), true, "box.destroy")
	_expect_eq(g.is_box_blocked(2, 2), false, "box.after_destroy")
	_expect_eq(g.get_tile_type(2, 2), MapEnums.ETileType.TILE_GROUND, "box.becomes_ground")

	_expect_eq(g.is_passable_tile(3, 3), true, "passable.flag")
	_expect_eq(g.is_blocked(3, 3, true), false, "passable.walkable")


func _test_is_blocked_modes() -> void:
	var g := TileGrid.new(15, 13)
	g.set_cell(1, 1, MapEnums.ETileType.TILE_STATIC, 100, 1)
	g.set_cell(2, 2, MapEnums.ETileType.TILE_BOX, 200, 1, true)
	g.set_cell(3, 3, MapEnums.ETileType.TILE_GROUND, -1, 1)

	# Out-of-bounds and static are always blocked in every mode
	_expect_eq(g.is_blocked(-1, 0, false, false, false, false, false), true, "modes.oob")
	_expect_eq(g.is_blocked(1, 1, false, false, false, false, false), true, "modes.static_a4")
	_expect_eq(g.is_blocked(1, 1, false, false, true, false, false), true, "modes.static_a5")

	# Vector 5 (0x0072C18E): Box cell (2, 2)
	# a5=true forces box check even when check_boxes=false (a4=true)
	_expect_eq(g.is_blocked(2, 2, false, false, true, false, false), true, "modes.box_a5_true_a4_true")
	# a5=false, a4=true (check_boxes=false) bypasses box check unless aux blocker set
	_expect_eq(g.is_blocked(2, 2, false, false, false, false, false), false, "modes.box_a5_false_a4_true")
	_expect_eq(g.is_blocked(2, 2, false, false, false, true, false), true, "modes.box_a5_false_a4_true_aux")
	# a5=false, a4=false (check_boxes=true) checks box
	_expect_eq(g.is_blocked(2, 2, true, false, false, false, false), true, "modes.box_a5_false_a4_false")

	# Open ground cell (3, 3): a5 checks dynamic blocker only (ignores aux/bomb flags)
	_expect_eq(g.is_blocked(3, 3, false, true, true, false, false), true, "modes.open_a5_dynamic")
	_expect_eq(g.is_blocked(3, 3, false, false, true, true, true), false, "modes.open_a5_ignores_aux_and_bomb")

	# a4 mode (check_boxes=false, a5=false) checks aux blocker, ignores bomb blocker
	_expect_eq(g.is_blocked(3, 3, false, false, false, true, false), true, "modes.open_a4_aux")
	_expect_eq(g.is_blocked(3, 3, false, false, false, false, true), false, "modes.open_a4_ignores_bomb")

	# Default mode (check_boxes=true, a5=false) checks bomb blocker, ignores aux blocker
	_expect_eq(g.is_blocked(3, 3, true, false, false, false, true), true, "modes.open_default_bomb")
	_expect_eq(g.is_blocked(3, 3, true, false, false, true, false), false, "modes.open_default_ignores_aux")
