# @c_ref: AI-005..AI-008 (CAIGoalThink helpers, handicap tuples, goal IDs, evaluators)
extends SceneTree

var _failures: Array[String] = []


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func _init() -> void:
	_test_ai_005_handicap_tuples()
	_test_ai_006_goal_ids_and_front()
	_test_ai_007_rand_range()
	_test_ai_008_evaluators()
	_test_ai_009_rank_table()
	_test_ai_001_and_004_think()
	if _failures.is_empty():
		print("[PASS] AI-BRAIN (AI-001, AI-004, AI-005..AI-009)")
		quit(0)
	else:
		for msg: String in _failures:
			push_error("[FAIL] " + msg)
			print("[FAIL] " + msg)
		quit(1)


func _test_ai_005_handicap_tuples() -> void:
	var ab := AIBattleAbility.new(4)
	ab.apply_all_humans_dead_handicap()
	_expect_eq(ab.abilities.size(), 7, "handicap_count")
	_expect_eq(ab.get_ability(5), Vector3i(4, 1, 200), "handicap_ab5")
	_expect_eq(ab.get_ability(2), Vector3i(-1, -1, -1), "handicap_ab2")
	_expect_eq(ab.get_ability(3), Vector3i(-1, -1, -1), "handicap_ab3")
	_expect_eq(ab.get_ability(6), Vector3i(7, 7, 1), "handicap_ab6")
	_expect_eq(ab.get_ability(7), Vector3i(5, 7, 2000), "handicap_ab7")
	_expect_eq(ab.get_ability(8), Vector3i(90, 10, 2000), "handicap_ab8")
	_expect_eq(ab.get_ability(11), Vector3i(0, -1, -1), "handicap_ab11")


func _test_ai_006_goal_ids_and_front() -> void:
	var expected_ids: Dictionary = {
		"FIGHT": [AIGoal.GOAL_FIGHT, 2],
		"GET_ITEM": [AIGoal.GOAL_GET_ITEM, 3],
		"BLOCK_BREAK": [AIGoal.GOAL_BLOCK_BREAK, 4],
		"ESCAPE": [AIGoal.GOAL_ESCAPE, 5],
		"SAVE": [AIGoal.GOAL_SAVE, 6],
		"MOVE_ASIDE": [AIGoal.GOAL_MOVE_ASIDE, 7],
		"PUSH_BLOCK": [AIGoal.GOAL_PUSH_BLOCK, 8],
		"STUPID": [AIGoal.GOAL_STUPID, 9],
		"AVOID_STALKER": [AIGoal.GOAL_AVOID_STALKER, 10],
		"WAIT": [AIGoal.GOAL_WAIT, 13],
		"PROVOCATION": [AIGoal.GOAL_PROVOCATION, 16],
	}
	for k: String in expected_ids.keys():
		var pair: Array = expected_ids[k]
		_expect_eq(pair[0], pair[1], "goal_id_" + k)

	var comp := AIGoalComposite.new(null, AIGoal.GOAL_THINK)
	_expect_eq(comp.get_front_subgoal(), null, "empty_front_null")
	var g := AIGoal.new(null, AIGoal.GOAL_ESCAPE)
	comp.add_subgoal(g)
	_expect_eq(comp.get_front_subgoal(), g, "front_escape")
	_expect_eq(comp.get_front_subgoal().get_goal_type(), 5, "front_escape_type")


func _test_ai_007_rand_range() -> void:
	_expect_eq(AIGoalEvaluator.rand_range_c(25, 25, 123), 25, "rand_eq_bound")
	_expect_eq(AIGoalEvaluator.rand_range_c(30, 20, 123), 30, "rand_inv_bound")
	_expect_eq(AIGoalEvaluator.rand_range_c(25, 45, 0), 25, "rand_lo")
	_expect_eq(AIGoalEvaluator.rand_range_c(25, 45, 19), 44, "rand_hi")


func _test_ai_008_evaluators() -> void:
	var ab0 := AIBattleAbility.new(0)
	var ab4 := AIBattleAbility.new(4)

	var fight := AIGoalFightEvaluator.new()
	_expect_eq(fight.calculate_desirability_c({"bomb_limit": 2, "active_bombs": 2, "has_path": true, "raw_rand": 0, "ability": ab4}), 0, "fight_full_bombs")
	_expect_eq(fight.calculate_desirability_c({"bomb_limit": 2, "active_bombs": 0, "has_path": true, "raw_rand": 0, "ability": ab0}), 25, "fight_ab0_lo")
	_expect_eq(fight.calculate_desirability_c({"bomb_limit": 2, "active_bombs": 0, "has_path": true, "raw_rand": 0, "ability": ab4}), 35, "fight_no_ab0_lo")

	var bb := AIGoalBlockBreakEvaluator.new()
	_expect_eq(bb.calculate_desirability_c({"bomb_limit": 2, "active_bombs": 0, "has_path": true, "path_size": 5, "raw_rand": 0}), 20, "bb_le5")
	_expect_eq(bb.calculate_desirability_c({"bomb_limit": 2, "active_bombs": 0, "has_path": true, "path_size": 6, "raw_rand": 0}), 10, "bb_gt5")

	var aside := AIGoalMoveAsideEvaluator.new()
	_expect_eq(aside.calculate_desirability_c({"has_path": true, "raw_rand": 24, "ability": ab0}), 29, "aside_ab1_hi")
	_expect_eq(aside.calculate_desirability_c({"has_path": true, "raw_rand": 9, "ability": ab4}), 14, "aside_no_ab1_hi")

	var push := AIGoalPushBlockEvaluator.new()
	_expect_eq(push.calculate_desirability_c({"has_path": true, "raw_rand": 0}), 1, "push_lo")
	_expect_eq(push.calculate_desirability_c({"has_path": true, "raw_rand": 8}), 9, "push_hi")

	var item := AIGoalGetItemEvaluator.new()
	var items := [{"item_id": 10, "path": [Vector2i(0, 0), Vector2i(1, 0)]}]
	_expect_eq(item.calculate_desirability_c({"items": items, "raw_rand": 0, "ability": ab4}), 30, "item_prio_lo")
	_expect_eq(item.calculate_desirability_c({"items": items, "raw_rand": 0, "ability": ab0}), 20, "item_ab2_fallback_lo")


func _test_ai_009_rank_table() -> void:
	# dword_E54644 = [3, 10, 52, 109, 163, 226, 43]; rank <= 10 -> 6 else 3
	_expect_eq(AIGoalThink.calc_move_aside_wait_limit(-1), 6, "rank_neg1")
	_expect_eq(AIGoalThink.calc_move_aside_wait_limit(0), 6, "rank_0")
	_expect_eq(AIGoalThink.calc_move_aside_wait_limit(1), 6, "rank_1")
	_expect_eq(AIGoalThink.calc_move_aside_wait_limit(2), 3, "rank_2")
	_expect_eq(AIGoalThink.calc_move_aside_wait_limit(3), 3, "rank_3")
	_expect_eq(AIGoalThink.calc_move_aside_wait_limit(4), 3, "rank_4")
	_expect_eq(AIGoalThink.calc_move_aside_wait_limit(5), 3, "rank_5")
	_expect_eq(AIGoalThink.calc_move_aside_wait_limit(6), 3, "rank_6")
	_expect_eq(AIGoalThink.calc_move_aside_wait_limit(7), 6, "rank_7")


func _test_ai_001_and_004_think() -> void:
	var think := AIGoalThink.new(null, false)
	var ids: Array[int] = []
	for ev: AIGoalEvaluator in think.evaluators:
		ids.append(ev.get_goal_id())
	_expect_eq(ids, [AIGoal.GOAL_MOVE_ASIDE, AIGoal.GOAL_FIGHT, AIGoal.GOAL_BLOCK_BREAK, AIGoal.GOAL_GET_ITEM, AIGoal.GOAL_PUSH_BLOCK], "eval_order_cpp")

	var player := AIPlayer.new()
	var brain := AIGoalThink.new(player, false)
	_expect_eq(brain.handle_message_c(AIGoalThink.CPP_EVENT_DANGER), true, "cpp_ev_1")
	_expect_eq(brain.get_front_subgoal().get_goal_type(), AIGoal.GOAL_ESCAPE, "cpp_ev_1_goal")
	_expect_eq(brain.handle_message_c(AIGoalThink.CPP_EVENT_BOMBER_DEAD_END), true, "cpp_ev_3")
	_expect_eq(brain.get_front_subgoal().get_goal_type(), AIGoal.GOAL_MOVE_ASIDE, "cpp_ev_3_goal")
	_expect_eq(brain.handle_message_c(AIGoalThink.CPP_EVENT_AVOID_STALKER), true, "cpp_ev_7")
	_expect_eq(brain.get_front_subgoal().get_goal_type(), AIGoal.GOAL_AVOID_STALKER, "cpp_ev_7_goal")
	_expect_eq(brain.handle_message_c(AIGoalThink.CPP_EVENT_MOVE_ASIDE), true, "cpp_ev_8")
	_expect_eq(brain.get_front_subgoal().get_goal_type(), AIGoal.GOAL_MOVE_ASIDE, "cpp_ev_8_goal")
	_expect_eq(brain.handle_message_c(9), false, "cpp_ev_9_oob")

	# Prepare tier (1..5) -> C++ level (0..4) -> move_aside_wait_limit (6, 6, 3, 3, 3)
	var bp := AIBattlePlayer.new()
	var expected_limits: Array[int] = [6, 6, 3, 3, 3]
	for t: int in range(1, 6):
		bp.set_difficulty_tier(t)
		_expect_eq(bp.brain.move_aside_wait_limit, expected_limits[t - 1], "tier_%d_wait_limit" % t)

	# AI-002 process_c: 0x2003 -> push_dir = 2 (matches Unicorn sub_790E77)
	var st_push: Dictionary = {"flags": 0x2003}
	var p2 := AIPlayer.new()
	var b2 := AIGoalThink.new(p2, false)
	b2.add_subgoal(AIGoalWait.new(p2, 10))
	b2.process_c(st_push, 0)
	_expect_eq(int(st_push.get("push_dir", -99)), 2, "process_c_0x2003_push_dir")

	# AI-002 process_c: GOAL_PUSH_BLOCK (8) sets push_block_hook
	var st_pb: Dictionary = {"flags": 0}
	b2.remove_all_subgoals()
	b2.add_subgoal(AIGoalPushBlock.new(p2))
	b2.process_c(st_pb, 0)
	_expect_eq(bool(st_pb.get("push_block_hook", false)), true, "process_c_push_block_hook")

	# AI-002 process_c: sub_790A19 Escape (5) FAILED (2) + ab 3 -> 6 AIGoalStupid
	var p3 := AIPlayer.new()
	p3.ability = AIBattleAbility.new(0) # has ability 3
	var b3 := AIGoalThink.new(p3, false)
	var esc := AIGoalEscape.new(p3)
	esc.status = AIGoal.STATUS_FAILED
	b3.add_subgoal(esc)
	var st_esc: Dictionary = {"flags": 0}
	b3.process_c(st_esc, 0)
	_expect_eq(b3.subgoals.size(), 6, "process_c_esc_fail_6_stupid")
	_expect_eq(b3.last_chosen_goal_type, AIGoal.GOAL_STUPID, "process_c_esc_fail_goal_stupid")
