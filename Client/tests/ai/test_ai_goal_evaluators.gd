# @orig_class: CAIGoalEvaluator, CAIGoalFightEvaluator, CAIGoalBlockBreakEvaluator, CAIGoalGetItemEvaluator, CAIGoalMoveAsideEvaluator, CAIGoalPushBlockEvaluator, CGridMan
class_name TestAIGoalEvaluators
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func _make_ability_with(id: int) -> AIBattleAbility:
	# Lv 0 has abilities 0, 1, 2, 3; Lv 2 has none of 0, 1, 2
	var ab := AIBattleAbility.new(2)
	ab.clear_abilities()
	ab.set_ability(id, -1, -1, -1)
	return ab


func _make_empty_ability() -> AIBattleAbility:
	var ab := AIBattleAbility.new(2)
	ab.clear_abilities()
	return ab


func run() -> Array[String]:
	var failures: Array[String] = []
	var sample_path: Array[Vector2i] = [Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1)]

	# 1. rand_range_c (40 Unicorn cases, 0x0078BB75)
	var rand_cases: Array = [
		{"name": "r_25_45_raw0", "min_val": 25, "max_val": 45, "raw_rand": 0, "expected": 25},
		{"name": "r_25_45_raw7", "min_val": 25, "max_val": 45, "raw_rand": 7, "expected": 32},
		{"name": "r_25_45_raw19", "min_val": 25, "max_val": 45, "raw_rand": 19, "expected": 44},
		{"name": "r_25_45_raw99", "min_val": 25, "max_val": 45, "raw_rand": 99, "expected": 44},
		{"name": "r_35_55_raw0", "min_val": 35, "max_val": 55, "raw_rand": 0, "expected": 35},
		{"name": "r_35_55_raw7", "min_val": 35, "max_val": 55, "raw_rand": 7, "expected": 42},
		{"name": "r_35_55_raw19", "min_val": 35, "max_val": 55, "raw_rand": 19, "expected": 54},
		{"name": "r_35_55_raw99", "min_val": 35, "max_val": 55, "raw_rand": 99, "expected": 54},
		{"name": "r_20_40_raw0", "min_val": 20, "max_val": 40, "raw_rand": 0, "expected": 20},
		{"name": "r_20_40_raw7", "min_val": 20, "max_val": 40, "raw_rand": 7, "expected": 27},
		{"name": "r_20_40_raw19", "min_val": 20, "max_val": 40, "raw_rand": 19, "expected": 39},
		{"name": "r_20_40_raw99", "min_val": 20, "max_val": 40, "raw_rand": 99, "expected": 39},
		{"name": "r_10_30_raw0", "min_val": 10, "max_val": 30, "raw_rand": 0, "expected": 10},
		{"name": "r_10_30_raw7", "min_val": 10, "max_val": 30, "raw_rand": 7, "expected": 17},
		{"name": "r_10_30_raw19", "min_val": 10, "max_val": 30, "raw_rand": 19, "expected": 29},
		{"name": "r_10_30_raw99", "min_val": 10, "max_val": 30, "raw_rand": 99, "expected": 29},
		{"name": "r_30_50_raw0", "min_val": 30, "max_val": 50, "raw_rand": 0, "expected": 30},
		{"name": "r_30_50_raw7", "min_val": 30, "max_val": 50, "raw_rand": 7, "expected": 37},
		{"name": "r_30_50_raw19", "min_val": 30, "max_val": 50, "raw_rand": 19, "expected": 49},
		{"name": "r_30_50_raw99", "min_val": 30, "max_val": 50, "raw_rand": 99, "expected": 49},
		{"name": "r_5_30_raw0", "min_val": 5, "max_val": 30, "raw_rand": 0, "expected": 5},
		{"name": "r_5_30_raw7", "min_val": 5, "max_val": 30, "raw_rand": 7, "expected": 12},
		{"name": "r_5_30_raw19", "min_val": 5, "max_val": 30, "raw_rand": 19, "expected": 24},
		{"name": "r_5_30_raw99", "min_val": 5, "max_val": 30, "raw_rand": 99, "expected": 29},
		{"name": "r_5_15_raw0", "min_val": 5, "max_val": 15, "raw_rand": 0, "expected": 5},
		{"name": "r_5_15_raw7", "min_val": 5, "max_val": 15, "raw_rand": 7, "expected": 12},
		{"name": "r_5_15_raw19", "min_val": 5, "max_val": 15, "raw_rand": 19, "expected": 14},
		{"name": "r_5_15_raw99", "min_val": 5, "max_val": 15, "raw_rand": 99, "expected": 14},
		{"name": "r_1_10_raw0", "min_val": 1, "max_val": 10, "raw_rand": 0, "expected": 1},
		{"name": "r_1_10_raw7", "min_val": 1, "max_val": 10, "raw_rand": 7, "expected": 8},
		{"name": "r_1_10_raw19", "min_val": 1, "max_val": 10, "raw_rand": 19, "expected": 2},
		{"name": "r_1_10_raw99", "min_val": 1, "max_val": 10, "raw_rand": 99, "expected": 1},
		{"name": "r_10_10_raw0", "min_val": 10, "max_val": 10, "raw_rand": 0, "expected": 10},
		{"name": "r_10_10_raw7", "min_val": 10, "max_val": 10, "raw_rand": 7, "expected": 10},
		{"name": "r_10_10_raw19", "min_val": 10, "max_val": 10, "raw_rand": 19, "expected": 10},
		{"name": "r_10_10_raw99", "min_val": 10, "max_val": 10, "raw_rand": 99, "expected": 10},
		{"name": "r_15_10_raw0", "min_val": 15, "max_val": 10, "raw_rand": 0, "expected": 15},
		{"name": "r_15_10_raw7", "min_val": 15, "max_val": 10, "raw_rand": 7, "expected": 15},
		{"name": "r_15_10_raw19", "min_val": 15, "max_val": 10, "raw_rand": 19, "expected": 15},
		{"name": "r_15_10_raw99", "min_val": 15, "max_val": 10, "raw_rand": 99, "expected": 15},
	]
	for c_v in rand_cases:
		var c: Dictionary = c_v as Dictionary
		var got: int = AIGoalEvaluator.rand_range_c(int(c["min_val"]), int(c["max_val"]), int(c["raw_rand"]))
		_check(got == int(c["expected"]), "rand_range_c %s expected %d got %d" % [c["name"], int(c["expected"]), got], failures)

	# 2. item_priority_cmp (6 Unicorn cases, 0x0078BBB2)
	var cmp_cases: Array = [
		{"name": "w_gt", "a_id": 2, "a_w": 5, "b_id": 5, "b_w": 3, "expected": 1},
		{"name": "w_lt", "a_id": 112, "a_w": 2, "b_id": 1, "b_w": 4, "expected": 0},
		{"name": "w_eq_idgt", "a_id": 112, "a_w": 5, "b_id": 2, "b_w": 5, "expected": 1},
		{"name": "w_eq_idlt", "a_id": 2, "a_w": 5, "b_id": 112, "b_w": 5, "expected": 0},
		{"name": "w_eq_eq", "a_id": 117, "a_w": 10, "b_id": 117, "b_w": 10, "expected": 0},
		{"name": "neg_w", "a_id": 5, "a_w": -1, "b_id": 1, "b_w": 0, "expected": 0},
	]
	for c_v in cmp_cases:
		var c: Dictionary = c_v as Dictionary
		var got: int = 1 if AIGoalGetItemEvaluator.item_priority_cmp(int(c["a_id"]), int(c["a_w"]), int(c["b_id"]), int(c["b_w"])) else 0
		_check(got == int(c["expected"]), "item_priority_cmp %s expected %d got %d" % [c["name"], int(c["expected"]), got], failures)

	# 3. remaining_bomb_slots (3 Unicorn cases, 0x0078883B)
	var slot_cases: Array = [
		{"name": "lim3_act1", "bomb_limit": 3, "active_bombs": 1, "expected": 2},
		{"name": "lim3_act3", "bomb_limit": 3, "active_bombs": 3, "expected": 0},
		{"name": "lim5_act0", "bomb_limit": 5, "active_bombs": 0, "expected": 5},
	]
	for c_v in slot_cases:
		var c: Dictionary = c_v as Dictionary
		var got: int = AIGoalEvaluator.remaining_bomb_slots(int(c["bomb_limit"]), int(c["active_bombs"]))
		_check(got == int(c["expected"]), "remaining_bomb_slots %s expected %d got %d" % [c["name"], int(c["expected"]), got], failures)

	# 4. fight_evaluator (4 Unicorn cases, 0x0078CD7D)
	var fight_cases: Array = [
		{"name": "bombs_full", "bomb_limit": 3, "active_bombs": 3, "has_path": 1, "has_ab0": 0, "raw_rand": 7, "expected": 0},
		{"name": "no_path", "bomb_limit": 3, "active_bombs": 1, "has_path": 0, "has_ab0": 0, "raw_rand": 7, "expected": 0},
		{"name": "ab0_on", "bomb_limit": 3, "active_bombs": 1, "has_path": 1, "has_ab0": 1, "raw_rand": 7, "expected": 32},
		{"name": "ab0_off", "bomb_limit": 3, "active_bombs": 1, "has_path": 1, "has_ab0": 0, "raw_rand": 7, "expected": 42},
	]
	var fight_ev := AIGoalFightEvaluator.new()
	for c_v in fight_cases:
		var c: Dictionary = c_v as Dictionary
		var has_p: bool = int(c["has_path"]) != 0
		var ab: AIBattleAbility = _make_ability_with(0) if int(c["has_ab0"]) != 0 else _make_empty_ability()
		var p: Array[Vector2i] = sample_path if has_p else ([] as Array[Vector2i])
		var got: int = fight_ev.calculate_desirability_c({
			"bomb_limit": int(c["bomb_limit"]),
			"active_bombs": int(c["active_bombs"]),
			"has_path": has_p,
			"path": p,
			"raw_rand": int(c["raw_rand"]),
			"ability": ab,
		})
		_check(got == int(c["expected"]), "fight_evaluator %s expected %d got %d" % [c["name"], int(c["expected"]), got], failures)
		if int(c["expected"]) > 0:
			_check(fight_ev.get_cached_path().size() == sample_path.size(), "fight_evaluator %s caches path" % c["name"], failures)
		else:
			_check(fight_ev.get_cached_path().is_empty(), "fight_evaluator %s clears cached path" % c["name"], failures)

	# 5. block_break_evaluator (4 Unicorn cases, 0x0078CCB9)
	var bb_cases: Array = [
		{"name": "bombs_full", "bomb_limit": 3, "active_bombs": 3, "has_path": 1, "path_size": 3, "raw_rand": 7, "expected": 0},
		{"name": "no_path", "bomb_limit": 3, "active_bombs": 1, "has_path": 0, "path_size": 0, "raw_rand": 7, "expected": 0},
		{"name": "len_5", "bomb_limit": 3, "active_bombs": 1, "has_path": 1, "path_size": 5, "raw_rand": 7, "expected": 27},
		{"name": "len_6", "bomb_limit": 3, "active_bombs": 1, "has_path": 1, "path_size": 6, "raw_rand": 7, "expected": 17},
	]
	var bb_ev := AIGoalBlockBreakEvaluator.new()
	for c_v in bb_cases:
		var c: Dictionary = c_v as Dictionary
		var has_p: bool = int(c["has_path"]) != 0
		var p: Array[Vector2i] = sample_path if has_p else ([] as Array[Vector2i])
		var got: int = bb_ev.calculate_desirability_c({
			"bomb_limit": int(c["bomb_limit"]),
			"active_bombs": int(c["active_bombs"]),
			"has_path": has_p,
			"path": p,
			"path_size": int(c["path_size"]),
			"raw_rand": int(c["raw_rand"]),
		})
		_check(got == int(c["expected"]), "block_break_evaluator %s expected %d got %d" % [c["name"], int(c["expected"]), got], failures)

	# 6. move_aside_evaluator (4 Unicorn cases, 0x0078CE49)
	var ma_cases: Array = [
		{"name": "no_path", "has_path": 0, "has_ab1": 0, "raw_rand": 7, "expected": 0},
		{"name": "ab1_on_r7", "has_path": 1, "has_ab1": 1, "raw_rand": 7, "expected": 12},
		{"name": "ab1_on_r17", "has_path": 1, "has_ab1": 1, "raw_rand": 17, "expected": 22},
		{"name": "ab1_off_r17", "has_path": 1, "has_ab1": 0, "raw_rand": 17, "expected": 12},
	]
	var ma_ev := AIGoalMoveAsideEvaluator.new()
	for c_v in ma_cases:
		var c: Dictionary = c_v as Dictionary
		var has_p: bool = int(c["has_path"]) != 0
		var ab: AIBattleAbility = _make_ability_with(1) if int(c["has_ab1"]) != 0 else _make_empty_ability()
		var p: Array[Vector2i] = sample_path if has_p else ([] as Array[Vector2i])
		var got: int = ma_ev.calculate_desirability_c({
			"has_path": has_p,
			"path": p,
			"raw_rand": int(c["raw_rand"]),
			"ability": ab,
		})
		_check(got == int(c["expected"]), "move_aside_evaluator %s expected %d got %d" % [c["name"], int(c["expected"]), got], failures)

	# 7. push_block_evaluator (3 Unicorn cases, 0x0078CED8)
	var pb_cases: Array = [
		{"name": "no_path", "has_path": 0, "raw_rand": 7, "expected": 0},
		{"name": "path_r7", "has_path": 1, "raw_rand": 7, "expected": 8},
		{"name": "path_r9", "has_path": 1, "raw_rand": 9, "expected": 1},
	]
	var pb_ev := AIGoalPushBlockEvaluator.new()
	for c_v in pb_cases:
		var c: Dictionary = c_v as Dictionary
		var has_p: bool = int(c["has_path"]) != 0
		var p: Array[Vector2i] = sample_path if has_p else ([] as Array[Vector2i])
		var got: int = pb_ev.calculate_desirability_c({
			"has_path": has_p,
			"path": p,
			"raw_rand": int(c["raw_rand"]),
		})
		_check(got == int(c["expected"]), "push_block_evaluator %s expected %d got %d" % [c["name"], int(c["expected"]), got], failures)

	# 8. build_item_priority_list (5 Unicorn cases, 0x0078D51A)
	var prio_cases: Array = [
		{"name": "all_zero", "cur_speed": 10, "max_speed": 10, "cur_power": 10, "max_power": 10, "bomb_limit": 5, "max_bombs": 5, "expected": [10, 123, 117, 112, 5]},
		{"name": "high_speed", "cur_speed": 2, "max_speed": 10, "cur_power": 10, "max_power": 10, "bomb_limit": 5, "max_bombs": 5, "expected": [10, 123, 117, 112, 2, 5]},
		{"name": "high_power", "cur_speed": 10, "max_speed": 10, "cur_power": 2, "max_power": 10, "bomb_limit": 5, "max_bombs": 5, "expected": [10, 123, 117, 5, 1, 112]},
		{"name": "high_bomb", "cur_speed": 6, "max_speed": 8, "cur_power": 6, "max_power": 8, "bomb_limit": 1, "max_bombs": 9, "expected": [10, 123, 117, 0, 112, 5, 2, 1]},
		{"name": "equal_5", "cur_speed": 5, "max_speed": 10, "cur_power": 5, "max_power": 10, "bomb_limit": 5, "max_bombs": 10, "expected": [10, 123, 117, 112, 5, 2, 1, 0]},
	]
	for c_v in prio_cases:
		var c: Dictionary = c_v as Dictionary
		var got: Array[int] = AIGoalGetItemEvaluator.build_item_priority_list(
			int(c["cur_speed"]),
			int(c["max_speed"]),
			int(c["cur_power"]),
			int(c["max_power"]),
			int(c["bomb_limit"]),
			int(c["max_bombs"])
		)
		var exp_arr: Array = c["expected"] as Array
		var same: bool = got.size() == exp_arr.size()
		if same:
			for i: int in range(got.size()):
				if got[i] != int(exp_arr[i]):
					same = false
					break
		_check(same, "build_item_priority_list %s expected %s got %s" % [c["name"], str(exp_arr), str(got)], failures)

	# 9. AIGoalGetItemEvaluator.calculate_desirability_c extended checks (0x0078D754)
	var gi_ev := AIGoalGetItemEvaluator.new()
	var item_path_a: Array[Vector2i] = [Vector2i(1, 1), Vector2i(2, 1)]
	var item_path_b: Array[Vector2i] = [Vector2i(1, 1), Vector2i(1, 2), Vector2i(1, 3)]
	# 9a. pickup_disabled -> 0
	var gi_dis: int = gi_ev.calculate_desirability_c({
		"pickup_disabled": true,
		"items": [{"item_id": 2, "path": item_path_a}],
		"raw_rand": 7,
	})
	_check(gi_dis == 0 and gi_ev.get_cached_path().is_empty(), "get_item pickup_disabled returns 0 and clears path", failures)
	# 9b. empty items -> 0
	var gi_empty: int = gi_ev.calculate_desirability_c({"items": [], "raw_rand": 7})
	_check(gi_empty == 0, "get_item empty items returns 0", failures)
	# 9c. priority match without ability 2 -> [30, 50)
	var gi_prio: int = gi_ev.calculate_desirability_c({
		"items": [
			{"item_id": 99, "path": item_path_b},
			{"item_id": 2, "path": item_path_a},
		],
		"ability": _make_empty_ability(),
		"cur_speed": 2,
		"max_speed": 10,
		"cur_power": 10,
		"max_power": 10,
		"bomb_limit": 5,
		"max_bombs": 5,
		"raw_rand": 7,
	})
	_check(gi_prio == 37 and gi_ev.get_cached_path() == item_path_a, "get_item stat priority returns 37 and caches priority item path", failures)
	# 9d. ability 2 disables priority -> fallback [20, 40)
	var gi_ab2: int = gi_ev.calculate_desirability_c({
		"items": [
			{"item_id": 7, "path": item_path_b},
			{"item_id": 2, "path": item_path_a},
		],
		"ability": _make_ability_with(2),
		"cur_speed": 2,
		"max_speed": 10,
		"cur_power": 10,
		"max_power": 10,
		"bomb_limit": 5,
		"max_bombs": 5,
		"raw_rand": 7,
	})
	_check(gi_ab2 == 27 and gi_ev.get_cached_path() == item_path_a, "get_item ability 2 uses fallback [20,40) and skips blacklist", failures)
	# 9e. blacklist {7, 8, 11} skipped in fallback -> 0
	var gi_blk: int = gi_ev.calculate_desirability_c({
		"items": [
			{"item_id": 7, "path": item_path_a},
			{"item_id": 8, "path": item_path_a},
			{"item_id": 11, "path": item_path_a},
		],
		"ability": _make_ability_with(2),
		"raw_rand": 7,
	})
	_check(gi_blk == 0 and gi_ev.get_cached_path().is_empty(), "get_item skips blacklist {7,8,11} and returns 0", failures)
	# 9f. allowed_item_ids filter
	var gi_flt: int = gi_ev.calculate_desirability_c({
		"items": [{"item_id": 2, "path": item_path_a}],
		"allowed_item_ids": [5],
		"raw_rand": 7,
	})
	_check(gi_flt == 0, "get_item respects allowed_item_ids filter", failures)

	# 10. GridMan.item_candidate_less & find_reachable_items (cur_tick=100 >= 0+26)
	_check(GridMan.item_candidate_less({"cost": 1, "steps": 2}, {"cost": 2, "steps": 1}), "item_candidate_less orders by cost ascending", failures)
	_check(GridMan.item_candidate_less({"cost": 2, "steps": 1}, {"cost": 2, "steps": 3}), "item_candidate_less tie-breaks by steps ascending", failures)
	_check(not GridMan.item_candidate_less({"cost": 2, "steps": 3}, {"cost": 2, "steps": 3}), "item_candidate_less strict less on equal", failures)

	var gm := GridMan.new(9, 9, 40)
	var start := Vector2i(1, 1)
	# Near safe item at (2, 1) cost=1 steps=1
	gm.set_cell_item(Vector2i(2, 1), 1)
	# Farther safe item at (4, 1) cost=3 steps=3
	gm.set_cell_item(Vector2i(4, 1), 2)
	# Unsafe item on danger_tick != 0 at (2, 2)
	gm.set_cell_item(Vector2i(2, 2), 5)
	gm.set_cell_danger_tick(Vector2i(2, 2), 150)
	# Cornered dead-end item at (1, 4): only open neighbor (1, 3), avoid_cells has (1, 1) at dist 3 < 4
	gm.set_cell_item(Vector2i(1, 4), 0)
	gm.set_cell_block(Vector2i(0, 4), 1)
	gm.set_cell_block(Vector2i(1, 5), 1)
	gm.set_cell_block(Vector2i(2, 4), 1)
	var avoid: Array[Vector2i] = [start]
	var found: Array[Dictionary] = gm.find_reachable_items(start, 100, 10, avoid, false)
	_check(found.size() == 2, "find_reachable_items returns 2 safe uncornered items (got %d)" % found.size(), failures)
	if found.size() == 2:
		var f0: Dictionary = found[0]
		var f1: Dictionary = found[1]
		_check(f0["cell"] == Vector2i(2, 1) and int(f0["item_id"]) == 1 and int(f0["steps"]) == 1 and int(f0["cost"]) == 1, "find_reachable_items first item is (2,1) id=1", failures)
		_check(f1["cell"] == Vector2i(4, 1) and int(f1["item_id"]) == 2 and int(f1["steps"]) == 3 and int(f1["cost"]) == 3, "find_reachable_items second item is (4,1) id=2", failures)
		var f0_path: Array = f0["path"] as Array
		_check(f0_path.size() == 2 and f0_path[0] == start and f0_path[1] == Vector2i(2, 1), "find_reachable_items reconstructs path from start to item", failures)

	# 11. Legacy compatibility quick check
	_check(fight_ev.goal_id == AIGoal.GOAL_FIGHT, "fight_ev goal_id is GOAL_FIGHT", failures)
	_check(bb_ev.goal_id == AIGoal.GOAL_BLOCK_BREAK, "bb_ev goal_id is GOAL_BLOCK_BREAK", failures)
	_check(gi_ev.goal_id == AIGoal.GOAL_GET_ITEM, "gi_ev goal_id is GOAL_GET_ITEM", failures)
	_check(ma_ev.goal_id == AIGoal.GOAL_MOVE_ASIDE, "ma_ev goal_id is GOAL_MOVE_ASIDE", failures)
	_check(pb_ev.goal_id == AIGoal.GOAL_PUSH_BLOCK, "pb_ev goal_id is GOAL_PUSH_BLOCK", failures)
	_check(is_equal_approx(fight_ev.character_bias, 1.0), "fight_ev legacy character_bias default 1.0", failures)
	var copy_p: Array[Vector2i] = pb_ev.copy_cached_path()
	_check(copy_p == sample_path, "copy_cached_path returns duplicate of cached_path", failures)
	copy_p.clear()
	_check(pb_ev.get_cached_path().size() == sample_path.size(), "copy_cached_path does not alias cached_path", failures)

	return failures
