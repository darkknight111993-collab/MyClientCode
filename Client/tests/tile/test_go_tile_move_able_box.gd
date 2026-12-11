# @orig_class: CGOTileMoveAbleBox
class_name TestGOTileMoveAbleBox
extends RefCounted

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_test_init_and_turn_box()
	_test_slide_movement_and_snap()
	_test_passable_occlusion()
	_test_hit_break_and_peek()
	return _failures


func _make_states(count: int, delay: int = 1) -> Array:
	var arr: Array = []
	for _i in range(count):
		arr.append({"frames": [{"delay": delay}]})
	return arr


func _test_init_and_turn_box() -> void:
	var m := GOTileMoveAbleBox.new()
	_expect_eq(m is GOTileBoxMovable, true, "ctor.inherits_box_movable")
	_expect_eq(m.template_flag_68, 0, "ctor.template_flag_68")
	m.init_move_able_box(null, "Tile/TurnBox01", 2, 3, 0, 0, 7, _make_states(3, 1), {"template_flag_68": 0x105})
	_expect_eq(m.box_id, 7, "init.box_id")
	_expect_eq(m.target_row, 2, "init.target_row")
	_expect_eq(m.target_col, 3, "init.target_col")
	_expect_eq(m.is_turn_box, true, "init.is_turn_box")
	_expect_eq(m.template_flag_68, 5, "init.template_flag_68_u8")
	_expect_eq(m.state, 1, "init.state_1")
	_expect_eq(m.break_timer, -1, "init.break_timer_neg1")
	_expect_eq(m.pos_x, 120, "init.pos_x")
	_expect_eq(m.pos_y, 119, "init.pos_y")


func _test_slide_movement_and_snap() -> void:
	var m := GOTileMoveAbleBox.new()
	m.init_move_able_box(null, "Tile00_Box/SlideBox", 2, 3, 0, 0, 1, _make_states(3, 1))
	_expect_eq(m.is_turn_box, false, "slide.not_turn_box")

	# Push right from col 3 (120) -> col 4 (160)
	m.target_col = 4
	m.step_anim() # tick 1: 120 -> 124 (dist > 4 => just_snapped == 1 per 0x005C0B78->0x005C0B87)
	_expect_eq(m.pos_x, 124, "slide.tick1_px_124")
	_expect_eq(m.just_snapped, 1, "slide.tick1_just_snapped_1")
	_expect_eq(m.prev_snapped, 0, "slide.tick1_prev_snapped")

	for _i in range(8):
		m.step_anim() # ticks 2..9 -> pos_x == 156 (dist == 4)
		_expect_eq(m.just_snapped, 1, "slide.sliding_just_snapped_1")
		_expect_eq(m.prev_snapped, 1, "slide.sliding_prev_snapped_1")
	_expect_eq(m.pos_x, 156, "slide.tick9_px_156")

	m.step_anim() # tick 10: dist == 4 <= 4 -> snap_on_arrive(160, 119)
	_expect_eq(m.pos_x, 160, "slide.tick10_snap_160")
	_expect_eq(m.pos_y, 119, "slide.tick10_snap_y_119")
	_expect_eq(m.just_snapped, 1, "slide.tick10_just_snapped")
	_expect_eq(m.prev_snapped, 1, "slide.tick10_prev_snapped_1")

	m.step_anim() # tick 11: dist == 0 -> just_snapped = 0, prev_snapped = 1
	_expect_eq(m.just_snapped, 0, "slide.tick11_just_snapped_0")
	_expect_eq(m.prev_snapped, 1, "slide.tick11_prev_snapped_1")

	# Push down along Y: row 2 (119) -> row 3 (159)
	m.target_row = 3
	m.step_anim()
	_expect_eq(m.pos_y, 123, "slide_y.tick1_py_123")


func _test_passable_occlusion() -> void:
	var pass_tile := GOTilePassable.new()
	pass_tile.init_passable(null, "Tile01_Pass/Herb01", 2, 3)
	pass_tile.set_valid(true)

	var m := GOTileMoveAbleBox.new()
	m.init_move_able_box(null, "Tile00_Box/NormalBox", 2, 3, 0, 0, 2, _make_states(3, 1))
	_expect_eq(m.is_occluded_by_passable(pass_tile), true, "occ.valid_passable_true")
	_expect_eq(m.check_occlusion_and_update(pass_tile), false, "occ.update_false")

	pass_tile.set_valid(false)
	_expect_eq(m.is_occluded_by_passable(pass_tile), false, "occ.invalid_passable_false")
	_expect_eq(m.check_occlusion_and_update(pass_tile), true, "occ.update_true")

	# TurnBox ignores passable occlusion (0x005C0C2E)
	pass_tile.set_valid(true)
	var tb := GOTileMoveAbleBox.new()
	tb.init_move_able_box(null, "Tile/TurnBox01", 2, 3, 0, 0, 3, _make_states(3, 1))
	_expect_eq(tb.is_occluded_by_passable(pass_tile), false, "occ.turnbox_never_occluded")
	_expect_eq(tb.check_occlusion_and_update(pass_tile), true, "occ.turnbox_update_true")


func _test_hit_break_and_peek() -> void:
	var grid := TileGrid.new(15, 13)
	grid.set_cell(3, 2, MapEnums.ETileType.TILE_BOX, 200, 1, true)
	var m := GOTileMoveAbleBox.new()
	m.init_move_able_box(null, "Tile00_Box/Move", 2, 3, 0, 0, 9, _make_states(4, 1), {"hp": 2}, grid)
	m.set_hidden_item(7, AssetEnums.EItemCode.ITEM_FIRE, 55)
	m.set_item_peek(true)
	_expect_eq(m.peek_visible, true, "peek.visible_true")
	_expect_eq(m.peek_phase, 1, "peek.phase_1")
	_expect_eq(m.step_anim(), 4, "peek.phase1_step_ret_4")
	m.set_item_peek(false)
	_expect_eq(m.peek_visible, false, "peek.visible_false")
	_expect_eq(m.peek_phase, 2, "peek.phase_2")
	_expect_eq(m.step_anim(), 4, "peek.phase2_step_ret_4")

	m.clear_item()
	_expect_eq(m.cleared_item_slots, [7], "clear_item.records_slot")
	_expect_eq(m.item_drop_slot_id, -1, "clear_item.resets_slot")
	_expect_eq(m.item_type_id, -1, "clear_item.resets_type")
	m.set_hidden_item(7, AssetEnums.EItemCode.ITEM_FIRE, 55)

	_expect_eq(m.hit(false), 0, "hit1.ret_0")
	_expect_eq(m.break_timer, 14, "hit1.timer_14")
	_expect_eq(m.hit(true), 1, "hit2_immediate.ret_1")
	_expect_eq(m.broken, true, "hit2.broken")
	_expect_eq(grid.is_box_blocked(3, 2), false, "hit2.clears_grid")
	_expect_eq(m.spawned_items.size(), 1, "hit2.spawns_item")
	_expect_eq(m.break_events.back().get("box_id", -1), 9, "hit2.emits_box_id")

	_expect_eq(m.step_anim(), 2, "break_end.ret_2")
	_expect_eq(m.is_valid, false, "break_end.invalidates")
