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
	_test_ground_blocked_object_and_solid_checks()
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
	# Box: hp=3, movable=1, template_flag_68=1, drop_trigger_flag=2, box_extra_14=-5 (0xFFFB)
	var box_hex: String = "0200000003000000010000000102fbff" + "00".repeat(36)
	var box_info: Dictionary = TileGrid.decode_tile_info_hex(box_hex)
	_expect_eq(box_info.get("tile_type", -1), MapEnums.ETileType.TILE_BOX, "hex.box.type")
	_expect_eq(box_info.get("damage_count", 0), 3, "hex.box.hp")
	_expect_eq(box_info.get("movable", false), true, "hex.box.movable")
	_expect_eq(box_info.get("template_flag_68", 0), 1, "hex.box.flag68")
	_expect_eq(box_info.get("drop_trigger_flag", 0), 2, "hex.box.flag69")
	_expect_eq(box_info.get("box_extra_14", 0), -5, "hex.box.extra14")

	# Static: w=3, h=1, static_flag_12=0, static_attr_16=10105 (0x2779), pin_dir_mask=[0,1,0,0], lucci=1
	var static_hex: String = "010000000300000001000000000000007927000000010000010000000a000000140000001e000000" + "00".repeat(12)
	var static_info: Dictionary = TileGrid.decode_tile_info_hex(static_hex)
	_expect_eq(static_info.get("tile_type", -1), MapEnums.ETileType.TILE_STATIC, "hex.static.type")
	_expect_eq(static_info.get("u32_1", 0), 3, "hex.static.w")
	_expect_eq(static_info.get("u32_2", 0), 1, "hex.static.h")
	_expect_eq(static_info.get("static_attr_16", 0), 10105, "hex.static.attr16")
	_expect_eq(static_info.get("has_pin_dir_mask", false), true, "hex.static.has_pin")
	_expect_eq(static_info.get("has_lucci_drop", false), true, "hex.static.lucci")
	_expect_eq(static_info.get("bronze_cnt", 0), 10, "hex.static.bronze")
	_expect_eq(static_info.get("silver_cnt", 0), 20, "hex.static.silver")
	_expect_eq(static_info.get("gold_cnt", 0), 30, "hex.static.gold")

	# Ground: w=1, h=1, flag0=2 (conveyor speed), flag1=4 (pull right), flag2=2 (push right),
	# ground_blocked=1, sub_flags=[1 (hole), 1 (ice), 0 (water), 1 (lap)], extra_s16=10000 (0x2710)
	var ground_hex: String = "0000000001000000010000000200000004000000020000000100000001000000010000000000000001cc1027" + "00".repeat(8)
	var ground_info: Dictionary = TileGrid.decode_tile_info_hex(ground_hex)
	_expect_eq(ground_info.get("tile_type", -1), MapEnums.ETileType.TILE_GROUND, "hex.ground.type")
	_expect_eq(ground_info.get("flag0", 0), 2, "hex.ground.flag0")
	_expect_eq(ground_info.get("flag1", 0), 4, "hex.ground.flag1")
	_expect_eq(ground_info.get("flag2", -1), 2, "hex.ground.flag2")
	_expect_eq(ground_info.get("ground_blocked", false), true, "hex.ground.blocked")
	_expect_eq(ground_info.get("is_hole_ground", false), true, "hex.ground.hole")
	_expect_eq(ground_info.get("is_rail_or_race_ground", false), true, "hex.ground.rail_or_race")
	_expect_eq(ground_info.get("is_ice_ground", false), false, "hex.ground.ice_false_for_s32_8")
	_expect_eq(ground_info.get("is_water_ground", false), false, "hex.ground.water")
	_expect_eq(ground_info.get("is_lap_ground", false), true, "hex.ground.lap")
	_expect_eq(ground_info.get("extra_s16", 0), 10000, "hex.ground.extra_s16")

	# Passable: Pass_Right (draw_under_entities=1, tile_attr_19=1, dw6=1)
	var pass_hex: String = "0300000001010101010101010101010101010101010000000100000000000000000000000000000000000000ca92380118b55908"
	var pass_info: Dictionary = TileGrid.decode_tile_info_hex(pass_hex)
	_expect_eq(pass_info.get("tile_type", -1), MapEnums.ETileType.TILE_PASSABLE, "hex.pass.type")
	_expect_eq(pass_info.get("tile_attr_19", -1), 1, "hex.pass.attr19")
	_expect_eq(pass_info.get("draw_under_entities", false), true, "hex.pass.draw_under")
	_expect_eq(pass_info.get("dw6", 0), 1, "hex.pass.dw6")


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


func _test_ground_blocked_object_and_solid_checks() -> void:
	var g := TileGrid.new(7, 5)
	var grid_rows: Array = []
	for _r in range(5):
		var row: Array = []
		for _c in range(7):
			row.append({"ground": 1, "object": -1})
		grid_rows.append(row)
	grid_rows[2][3]["object"] = 50
	grid_rows[2][2]["object"] = 20
	grid_rows[2][2]["movable"] = true
	grid_rows[1][1]["object"] = 10
	var tile_info_by_id: Dictionary = {
		1: {"tile_type": MapEnums.ETileType.TILE_GROUND, "ground_blocked": false},
		10: {"tile_type": MapEnums.ETileType.TILE_STATIC},
		20: {"tile_type": MapEnums.ETileType.TILE_BOX, "movable": true, "damage_count": 1},
		50: {"tile_type": MapEnums.ETileType.TILE_GROUND, "ground_blocked": true},
	}
	g.load_from_map_dict({"cols": 7, "rows": 5, "grid": grid_rows}, tile_info_by_id)

	_expect_eq(g.get_tile_type(3, 2), MapEnums.ETileType.TILE_GROUND, "obj_blocked.type_is_ground")
	_expect_eq(g.is_ground_blocked(3, 2), true, "obj_blocked.is_ground_blocked")
	_expect_eq(g.is_static_blocked(3, 2), false, "obj_blocked.not_static")
	_expect_eq(g.is_solid_blocked(3, 2), true, "obj_blocked.is_solid_blocked")
	_expect_eq(g.is_solid_blocked(1, 1), true, "static.is_solid_blocked")
	_expect_eq(g.is_solid_blocked(0, 0), false, "open.not_solid_blocked")
	_expect_eq(g.is_blocked(3, 2, false, false, false, false, false), true, "obj_blocked.is_blocked_all_modes")
	_expect_eq(g.move_box(2, 2, 3, 2), false, "obj_blocked.rejects_move_box")

