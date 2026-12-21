# @orig_class: CGridMan
class_name TestAIGridMan
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func run() -> Array[String]:
	var failures: Array[String] = []

	# 1. get_cell_danger_remain_ticks (7 Unicorn cases, 0x00793DC7)
	var remain_cases: Array = [
		{"name": "cur_lt_last26", "danger_tick": 100, "last_blast_tick": 100, "cur_tick": 125, "expected": 0},
		{"name": "cur_eq_last26", "danger_tick": 100, "last_blast_tick": 100, "cur_tick": 126, "expected": 44},
		{"name": "cur_normal", "danger_tick": 100, "last_blast_tick": 0, "cur_tick": 150, "expected": 20},
		{"name": "cur_eq_dng70", "danger_tick": 100, "last_blast_tick": 0, "cur_tick": 170, "expected": 0},
		{"name": "cur_gt_dng70", "danger_tick": 100, "last_blast_tick": 0, "cur_tick": 171, "expected": 0},
		{"name": "zero_danger", "danger_tick": 0, "last_blast_tick": 0, "cur_tick": 50, "expected": 20},
		{"name": "zero_danger_71", "danger_tick": 0, "last_blast_tick": 0, "cur_tick": 71, "expected": 0},
	]
	for c_v in remain_cases:
		var c: Dictionary = c_v as Dictionary
		var gm := GridMan.new(9, 9, 40)
		var pos := Vector2i(2, 2)
		gm.set_cell_danger_tick(pos, int(c["danger_tick"]))
		gm.set_cell_last_blast_tick(pos, int(c["last_blast_tick"]))
		var got: int = gm.get_cell_danger_remain_ticks(pos, int(c["cur_tick"]))
		_check(got == int(c["expected"]), "get_cell_danger_remain_ticks %s expected %d got %d" % [c["name"], int(c["expected"]), got], failures)

	# 2. is_cell_safe_in_window (8 Unicorn cases, 0x00793E62)
	var safe_cases: Array = [
		{"name": "flame_active", "danger_tick": 0, "last_blast_tick": 100, "sub_flag": 0, "enter_tick": 125, "leave_tick": 130, "expected_safe": 0, "expected_penalty": 5},
		{"name": "flame_end_eq", "danger_tick": 0, "last_blast_tick": 100, "sub_flag": 0, "enter_tick": 126, "leave_tick": 130, "expected_safe": 1, "expected_penalty": 0},
		{"name": "flame_zero_skip", "danger_tick": 0, "last_blast_tick": 0, "sub_flag": 0, "enter_tick": 10, "leave_tick": 20, "expected_safe": 1, "expected_penalty": 0},
		{"name": "bomb_unsafe", "danger_tick": 100, "last_blast_tick": 0, "sub_flag": 0, "enter_tick": 100, "leave_tick": 141, "expected_safe": 0, "expected_penalty": 1},
		{"name": "bomb_edge_eq", "danger_tick": 100, "last_blast_tick": 0, "sub_flag": 0, "enter_tick": 100, "leave_tick": 140, "expected_safe": 1, "expected_penalty": 0},
		{"name": "hazard_sub2", "danger_tick": 0, "last_blast_tick": 0, "sub_flag": 2, "enter_tick": 50, "leave_tick": 60, "expected_safe": 0, "expected_penalty": 1000},
		{"name": "hazard_and_bomb", "danger_tick": 100, "last_blast_tick": 0, "sub_flag": 2, "enter_tick": 100, "leave_tick": 145, "expected_safe": 0, "expected_penalty": 5},
		{"name": "safe_plain", "danger_tick": 0, "last_blast_tick": 0, "sub_flag": 0, "enter_tick": 50, "leave_tick": 60, "expected_safe": 1, "expected_penalty": 0},
	]
	for c_v in safe_cases:
		var c: Dictionary = c_v as Dictionary
		var gm := GridMan.new(9, 9, 40)
		var pos := Vector2i(3, 3)
		gm.set_cell_danger_tick(pos, int(c["danger_tick"]))
		gm.set_cell_last_blast_tick(pos, int(c["last_blast_tick"]))
		gm.set_cell_sub_flag(pos, int(c["sub_flag"]))
		var res: Dictionary = gm.is_cell_safe_in_window(pos, int(c["enter_tick"]), int(c["leave_tick"]))
		var got_safe: int = 1 if bool(res["safe"]) else 0
		var got_pen: int = int(res["penalty"])
		_check(got_safe == int(c["expected_safe"]) and got_pen == int(c["expected_penalty"]), "is_cell_safe_in_window %s expected (%d,%d) got (%d,%d)" % [c["name"], int(c["expected_safe"]), int(c["expected_penalty"]), got_safe, got_pen], failures)

	# 3. is_cell_in_active_flame (4 Unicorn cases, 0x00793F27)
	var flame_cases: Array = [
		{"name": "lb100_cur100", "last_blast_tick": 100, "cur_tick": 100, "expected": 1},
		{"name": "lb100_cur125", "last_blast_tick": 100, "cur_tick": 125, "expected": 1},
		{"name": "lb100_cur126", "last_blast_tick": 100, "cur_tick": 126, "expected": 0},
		{"name": "lb100_cur127", "last_blast_tick": 100, "cur_tick": 127, "expected": 0},
	]
	for c_v in flame_cases:
		var c: Dictionary = c_v as Dictionary
		var gm := GridMan.new(9, 9, 40)
		var pos := Vector2i(1, 1)
		gm.set_cell_last_blast_tick(pos, int(c["last_blast_tick"]))
		var got: int = 1 if gm.is_cell_in_active_flame(pos, int(c["cur_tick"])) else 0
		_check(got == int(c["expected"]), "is_cell_in_active_flame %s expected %d got %d" % [c["name"], int(c["expected"]), got], failures)

	# 4. is_cell_blocked (28 Unicorn cases, 0x00793D34)
	var blocked_cases: Array = [
		{"name": "bk0_hb0_bb0_bx0", "block_kind": 0, "has_bomb": 0, "block_on_bomb": 0, "block_on_box": 0, "expected": 0},
		{"name": "bk0_hb1_bb0_bx0", "block_kind": 0, "has_bomb": 1, "block_on_bomb": 0, "block_on_box": 0, "expected": 0},
		{"name": "bk0_hb0_bb0_bx1", "block_kind": 0, "has_bomb": 0, "block_on_bomb": 0, "block_on_box": 1, "expected": 0},
		{"name": "bk0_hb1_bb0_bx1", "block_kind": 0, "has_bomb": 1, "block_on_bomb": 0, "block_on_box": 1, "expected": 0},
		{"name": "bk0_hb0_bb1_bx0", "block_kind": 0, "has_bomb": 0, "block_on_bomb": 1, "block_on_box": 0, "expected": 0},
		{"name": "bk0_hb1_bb1_bx0", "block_kind": 0, "has_bomb": 1, "block_on_bomb": 1, "block_on_box": 0, "expected": 1},
		{"name": "bk0_hb0_bb1_bx1", "block_kind": 0, "has_bomb": 0, "block_on_bomb": 1, "block_on_box": 1, "expected": 0},
		{"name": "bk0_hb1_bb1_bx1", "block_kind": 0, "has_bomb": 1, "block_on_bomb": 1, "block_on_box": 1, "expected": 1},
		{"name": "bk1_hb0_bb0_bx0", "block_kind": 1, "has_bomb": 0, "block_on_bomb": 0, "block_on_box": 0, "expected": 1},
		{"name": "bk1_hb0_bb0_bx1", "block_kind": 1, "has_bomb": 0, "block_on_bomb": 0, "block_on_box": 1, "expected": 1},
		{"name": "bk2_hb0_bb0_bx0", "block_kind": 2, "has_bomb": 0, "block_on_bomb": 0, "block_on_box": 0, "expected": 0},
		{"name": "bk2_hb1_bb0_bx0", "block_kind": 2, "has_bomb": 1, "block_on_bomb": 0, "block_on_box": 0, "expected": 0},
		{"name": "bk2_hb0_bb0_bx1", "block_kind": 2, "has_bomb": 0, "block_on_bomb": 0, "block_on_box": 1, "expected": 1},
		{"name": "bk2_hb1_bb0_bx1", "block_kind": 2, "has_bomb": 1, "block_on_bomb": 0, "block_on_box": 1, "expected": 1},
		{"name": "bk2_hb0_bb1_bx0", "block_kind": 2, "has_bomb": 0, "block_on_bomb": 1, "block_on_box": 0, "expected": 0},
		{"name": "bk2_hb1_bb1_bx0", "block_kind": 2, "has_bomb": 1, "block_on_bomb": 1, "block_on_box": 0, "expected": 1},
		{"name": "bk2_hb0_bb1_bx1", "block_kind": 2, "has_bomb": 0, "block_on_bomb": 1, "block_on_box": 1, "expected": 1},
		{"name": "bk2_hb1_bb1_bx1", "block_kind": 2, "has_bomb": 1, "block_on_bomb": 1, "block_on_box": 1, "expected": 1},
		{"name": "bk3_hb0_bb0_bx0", "block_kind": 3, "has_bomb": 0, "block_on_bomb": 0, "block_on_box": 0, "expected": 0},
		{"name": "bk3_hb1_bb0_bx0", "block_kind": 3, "has_bomb": 1, "block_on_bomb": 0, "block_on_box": 0, "expected": 0},
		{"name": "bk3_hb0_bb0_bx1", "block_kind": 3, "has_bomb": 0, "block_on_bomb": 0, "block_on_box": 1, "expected": 1},
		{"name": "bk3_hb1_bb0_bx1", "block_kind": 3, "has_bomb": 1, "block_on_bomb": 0, "block_on_box": 1, "expected": 1},
		{"name": "bk3_hb0_bb1_bx0", "block_kind": 3, "has_bomb": 0, "block_on_bomb": 1, "block_on_box": 0, "expected": 0},
		{"name": "bk3_hb1_bb1_bx0", "block_kind": 3, "has_bomb": 1, "block_on_bomb": 1, "block_on_box": 0, "expected": 1},
		{"name": "bk3_hb0_bb1_bx1", "block_kind": 3, "has_bomb": 0, "block_on_bomb": 1, "block_on_box": 1, "expected": 1},
		{"name": "bk3_hb1_bb1_bx1", "block_kind": 3, "has_bomb": 1, "block_on_bomb": 1, "block_on_box": 1, "expected": 1},
		{"name": "bk4_hb0_bb0_bx0", "block_kind": 4, "has_bomb": 0, "block_on_bomb": 0, "block_on_box": 0, "expected": 1},
		{"name": "bk4_hb0_bb0_bx1", "block_kind": 4, "has_bomb": 0, "block_on_bomb": 0, "block_on_box": 1, "expected": 1},
	]
	for c_v in blocked_cases:
		var c: Dictionary = c_v as Dictionary
		var gm := GridMan.new(9, 9, 40)
		var pos := Vector2i(4, 4)
		gm.set_cell_block(pos, int(c["block_kind"]))
		gm.set_cell_bomb_at(pos, int(c["has_bomb"]))
		var got: int = 1 if gm.is_cell_blocked(pos.x, pos.y, int(c["block_on_bomb"]) != 0, int(c["block_on_box"]) != 0) else 0
		_check(got == int(c["expected"]), "is_cell_blocked %s expected %d got %d" % [c["name"], int(c["expected"]), got], failures)

	# 5. on_cell_blasted (7 Unicorn cases, 0x00793B89)
	var blasted_cases: Array = [
		{"name": "ground_sf1", "init_block_kind": 0, "init_sub_flag": 1, "init_box_hp": 0, "cur_tick": 200, "expected_last_blast_tick": 200, "expected_block_kind": 0, "expected_sub_flag": 0, "expected_box_hp": 0, "expected_danger_tick": 0},
		{"name": "ground_sf2", "init_block_kind": 0, "init_sub_flag": 2, "init_box_hp": 0, "cur_tick": 200, "expected_last_blast_tick": 200, "expected_block_kind": 0, "expected_sub_flag": 2, "expected_box_hp": 0, "expected_danger_tick": 0},
		{"name": "static_1", "init_block_kind": 1, "init_sub_flag": 0, "init_box_hp": 0, "cur_tick": 200, "expected_last_blast_tick": 200, "expected_block_kind": 1, "expected_sub_flag": 0, "expected_box_hp": 0, "expected_danger_tick": 0},
		{"name": "box_2", "init_block_kind": 2, "init_sub_flag": 0, "init_box_hp": 0, "cur_tick": 200, "expected_last_blast_tick": 200, "expected_block_kind": 0, "expected_sub_flag": 0, "expected_box_hp": 0, "expected_danger_tick": 0},
		{"name": "multibox_hp2", "init_block_kind": 3, "init_sub_flag": 0, "init_box_hp": 2, "cur_tick": 200, "expected_last_blast_tick": 200, "expected_block_kind": 3, "expected_sub_flag": 0, "expected_box_hp": 1, "expected_danger_tick": 0},
		{"name": "multibox_hp1", "init_block_kind": 3, "init_sub_flag": 0, "init_box_hp": 1, "cur_tick": 200, "expected_last_blast_tick": 200, "expected_block_kind": 0, "expected_sub_flag": 0, "expected_box_hp": 0, "expected_danger_tick": 0},
		{"name": "multibox_inv", "init_block_kind": 3, "init_sub_flag": 0, "init_box_hp": -1, "cur_tick": 200, "expected_last_blast_tick": 200, "expected_block_kind": 3, "expected_sub_flag": 0, "expected_box_hp": -1, "expected_danger_tick": 0},
	]
	for c_v in blasted_cases:
		var c: Dictionary = c_v as Dictionary
		var gm := GridMan.new(9, 9, 40)
		var pos := Vector2i(2, 3)
		var idx: int = gm.cell_index(pos.x, pos.y)
		gm.set_cell_block(pos, int(c["init_block_kind"]), int(c["init_box_hp"]))
		gm.set_cell_sub_flag(pos, int(c["init_sub_flag"]))
		gm.set_cell_danger_tick(pos, 150)
		gm.set_cell_bomb_at(pos, 1)
		gm.set_cell_item(pos, 99)
		gm.on_cell_blasted(pos, int(c["cur_tick"]))
		_check(
			gm.last_blast_tick[idx] == int(c["expected_last_blast_tick"])
			and gm.block_kind[idx] == int(c["expected_block_kind"])
			and gm.tile_sub_flag[idx] == int(c["expected_sub_flag"])
			and gm.box_hp[idx] == int(c["expected_box_hp"])
			and gm.danger_tick[idx] == int(c["expected_danger_tick"])
			and gm.bomb_at[idx] == 0,
			"on_cell_blasted %s mismatch" % c["name"],
			failures
		)

	# 6. Legacy GridMan API compatibility
	var leg := GridMan.new(15, 13, 40)
	_check(leg.in_bounds(Vector2i(0, 0)) and leg.in_bounds(Vector2i(14, 12)) and not leg.in_bounds(Vector2i(15, 13)), "GridMan legacy in_bounds", failures)
	_check(leg.pixel_to_tile(Vector2i(85, 45)) == Vector2i(2, 1), "GridMan legacy pixel_to_tile", failures)
	leg.set_occupant(Vector2i(3, 4), 42)
	_check(leg.get_occupant(Vector2i(3, 4)) == 42 and leg.get_occupant(Vector2i(0, 0)) == -1, "GridMan legacy occupant get/set", failures)
	_check(GridMan.opposite_dir(GridMan.DIR_LEFT) == GridMan.DIR_RIGHT and GridMan.opposite_dir(GridMan.DIR_UP) == GridMan.DIR_DOWN, "GridMan opposite_dir", failures)

	# 7. add_bomb + chain reaction (recompute_danger_map) + on_bomb_explode
	var sim := GridMan.new(9, 9, 40)
	sim.set_cell_block(Vector2i(4, 2), 2) # box to be destroyed by bomb at (2, 2) power 2
	var newly1: Array[Vector2i] = sim.add_bomb(1, 101, Vector2i(2, 2), 2, 100)
	var newly2: Array[Vector2i] = sim.add_bomb(2, 102, Vector2i(2, 4), 1, 250)
	_check(newly1.has(Vector2i(2, 2)) and newly1.has(Vector2i(2, 4)) and newly1.has(Vector2i(3, 2)), "add_bomb returns newly threatened cells", failures)
	_check(newly2.has(Vector2i(2, 5)), "second bomb adds newly threatened cell (2,5)", failures)
	# Chain reaction: bomb at (2,2) explode_tick=100 blasts (2,4), pulling (2,5) down to 100
	_check(sim.danger_tick[sim.cell_index(2, 4)] == 100 and sim.danger_tick[sim.cell_index(2, 5)] == 100, "recompute_danger_map propagates chain reaction tick 100", failures)
	sim.on_bomb_explode(1, Vector2i(2, 2), 100, {Vector2i(4, 2): 7})
	_check(sim.block_kind[sim.cell_index(4, 2)] == 0 and sim.item_id[sim.cell_index(4, 2)] == 7, "on_bomb_explode breaks box and spawns item", failures)
	_check(sim.danger_tick[sim.cell_index(2, 5)] == 250, "on_bomb_explode recomputes remaining bomb danger tick", failures)

	# 8. get_hitbox_danger_ticks (2/3 threshold: 320 px^2 vs 270 px^2 on 32x15)
	var hb := GridMan.new(9, 9, 40)
	hb.set_cell_danger_tick(Vector2i(3, 2), 100)
	# Rect x=[138..170), y=[80..95) -> overlaps col 3 [120..160) by 22*15 = 330 >= 320
	# cur_tick=150 > danger_tick(100)+40 -> unsafe; remain_ticks = 100 - 150 + 70 = 20
	var hb_in: Dictionary = hb.get_hitbox_danger_ticks(Rect2i(138, 80, 32, 15), 150)
	_check(bool(hb_in["in_danger"]) and int(hb_in["danger_area"]) == 330 and int(hb_in["remain_ticks"]) == 20, "get_hitbox_danger_ticks marks 330 px^2 >= 320 as danger", failures)
	# Rect x=[142..174), y=[80..95) -> overlaps col 3 by 18*15 = 270 < 320
	var hb_out: Dictionary = hb.get_hitbox_danger_ticks(Rect2i(142, 80, 32, 15), 150)
	_check(not bool(hb_out["in_danger"]) and int(hb_out["danger_area"]) == 270, "get_hitbox_danger_ticks marks 270 px^2 < 320 as safe", failures)

	# 9. is_in_bomb_blast_line (blocked by box vs open)
	var bl := GridMan.new(9, 9, 40)
	_check(bl.is_in_bomb_blast_line(Vector2i(2, 2), Vector2i(5, 2), 3), "is_in_bomb_blast_line open line returns true", failures)
	bl.set_cell_block(Vector2i(4, 2), 2)
	_check(not bl.is_in_bomb_blast_line(Vector2i(2, 2), Vector2i(5, 2), 3), "is_in_bomb_blast_line blocked by box returns false", failures)

	# 10. count_surrounding_danger (5x5 scan)
	var sur := GridMan.new(9, 9, 40)
	sur.set_cell_block(Vector2i(4, 4), 1)
	sur.set_cell_danger_tick(Vector2i(3, 3), 100)
	sur.set_cell_bomb_at(Vector2i(3, 3), 1)
	sur.set_cell_last_blast_tick(Vector2i(2, 2), 100)
	var sc: Dictionary = sur.count_surrounding_danger(Vector2i(3, 3), 126) # cur == lb + 26 counts as danger
	_check(int(sc["danger_count"]) == 2 and int(sc["bomb_count"]) == 1 and int(sc["safe_count"]) == 22, "count_surrounding_danger 5x5 counts safe/danger/bomb correctly", failures)

	# 11. can_safely_place_bomb_at (open vs trapped pocket; cur_tick=100 >= 0+26)
	var safe_gm := GridMan.new(9, 9, 40)
	_check(safe_gm.can_safely_place_bomb_at(Vector2i(4, 4), 100, 2), "can_safely_place_bomb_at open cell returns true", failures)
	safe_gm.set_cell_block(Vector2i(1, 0), 1)
	safe_gm.set_cell_block(Vector2i(0, 1), 1)
	safe_gm.set_cell_block(Vector2i(1, 2), 1)
	safe_gm.set_cell_block(Vector2i(2, 0), 1)
	safe_gm.set_cell_block(Vector2i(2, 2), 1)
	safe_gm.set_cell_block(Vector2i(3, 1), 1)
	_check(not safe_gm.can_safely_place_bomb_at(Vector2i(1, 1), 100, 2), "can_safely_place_bomb_at dead-end pocket returns false", failures)

	# 12. can_spring_jump_dir (jump over 1 wall to safe open cell)
	var sp := GridMan.new(9, 9, 40)
	sp.set_cell_block(Vector2i(3, 2), 1)
	_check(sp.can_spring_jump_dir(Vector2i(2, 2), 50, GridMan.DIR_RIGHT, 2), "can_spring_jump_dir jumps over 1 wall into open safe cell", failures)
	_check(not sp.can_spring_jump_dir(Vector2i(2, 2), 50, GridMan.DIR_LEFT, 2), "can_spring_jump_dir returns false when step1 is not blocked", failures)

	# 13. is_reachable_within_steps & is_enclosed_or_cornered
	var rc := GridMan.new(9, 9, 40)
	_check(rc.is_reachable_within_steps(Vector2i(1, 1), Vector2i(3, 1), 3), "is_reachable_within_steps reaches target in 2 < 3 steps", failures)
	_check(not rc.is_reachable_within_steps(Vector2i(1, 1), Vector2i(3, 1), 2), "is_reachable_within_steps strict < max_steps rejects 2 < 2", failures)
	rc.set_cell_block(Vector2i(0, 1), 1)
	rc.set_cell_block(Vector2i(1, 0), 1)
	rc.set_cell_block(Vector2i(1, 2), 1)
	_check(rc.is_enclosed_or_cornered(Vector2i(1, 1), [Vector2i(3, 1)]), "is_enclosed_or_cornered true with 1 open neighbor and reachable target <= 4", failures)
	rc.set_cell_block(Vector2i(2, 1), 1)
	_check(rc.is_enclosed_or_cornered(Vector2i(1, 1), []), "is_enclosed_or_cornered true with 0 open neighbors", failures)

	# 14. load_from_tile_grid keeps TILE_PASSABLE and TILE_DECORATOR walkable
	var tg := TileGrid.new(5, 5)
	tg.set_cell(1, 1, MapEnums.ETileType.TILE_STATIC)
	tg.set_cell(2, 1, MapEnums.ETileType.TILE_BOX)
	tg.set_cell(3, 1, MapEnums.ETileType.TILE_PASSABLE)
	tg.set_cell(4, 1, MapEnums.ETileType.TILE_DECORATOR)
	var lg := GridMan.new()
	lg.load_from_tile_grid(tg)
	_check(
		lg.block_kind[lg.cell_index(1, 1)] == 1
		and lg.block_kind[lg.cell_index(2, 1)] == 2
		and lg.block_kind[lg.cell_index(3, 1)] == 0
		and lg.block_kind[lg.cell_index(4, 1)] == 0,
		"load_from_tile_grid maps TILE_STATIC/BOX/PASSABLE/DECORATOR properly",
		failures
	)

	return failures
