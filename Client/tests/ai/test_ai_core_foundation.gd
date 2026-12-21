# @orig_class: IAIAbleObject
# @orig_class: CAIBattleAbility
# @orig_class: CAIGoal
# @orig_class: CAIGoalComposite
# @orig_class: CAIGoalWait
# @orig_class: CAIGoalProvocation
# @orig_class: CAIGoalMoveOneDir
# @orig_class: CAIGoalBomb
class_name TestAICoreFoundation
extends RefCounted


class _StubGoal extends AIGoal:
	var terminated: bool = false
	var processed_count: int = 0
	var next_status: int = STATUS_ACTIVE

	func _init(p_type: int = GOAL_NONE, p_status: int = STATUS_INACTIVE, p_next_status: int = STATUS_ACTIVE) -> void:
		super._init(null, p_type)
		status = p_status
		next_status = p_next_status

	func terminate() -> void:
		terminated = true

	func process() -> int:
		processed_count += 1
		status = next_status
		return status

	func process_c(_action_state: Dictionary, _cur_tick: int = 0) -> int:
		processed_count += 1
		status = next_status
		return status


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func _check_ability_map(ab: AIBattleAbility, level: int, expected: Dictionary, failures: Array[String]) -> void:
	_check(ab.ai_level == level, "AIBattleAbility lv%d sets ai_level=%d" % [level, level], failures)
	for id: int in range(13):
		if expected.has(id):
			var exp_v: Vector3i = expected[id] as Vector3i
			_check(ab.has_ability(id), "AIBattleAbility lv%d has ability %d" % [level, id], failures)
			_check(ab.get_ability(id) == exp_v, "AIBattleAbility lv%d ability %d expected %s got %s" % [level, id, str(exp_v), str(ab.get_ability(id))], failures)
		else:
			_check(not ab.has_ability(id), "AIBattleAbility lv%d should NOT have ability %d" % [level, id], failures)
			_check(ab.get_ability(id) == Vector3i(-1, -1, -1), "AIBattleAbility lv%d missing ability %d returns (-1,-1,-1)" % [level, id], failures)


func run() -> Array[String]:
	var failures: Array[String] = []

	# 1. goal_is_failed (4 Unicorn cases, 0x007889D2)
	var failed_cases: Array = [
		{"name": "status_0", "status": 0, "expected": 0},
		{"name": "status_1", "status": 1, "expected": 0},
		{"name": "status_2", "status": 2, "expected": 1},
		{"name": "status_3", "status": 3, "expected": 0},
	]
	for c_v in failed_cases:
		var c: Dictionary = c_v as Dictionary
		var g := AIGoal.new(null, AIGoal.GOAL_NONE)
		g.status = int(c["status"])
		var actual: int = 1 if g.is_failed() else 0
		_check(actual == int(c["expected"]), "goal_is_failed %s expected %d got %d" % [c["name"], int(c["expected"]), actual], failures)

	# 2. goal_is_completed (4 Unicorn cases, 0x007889DC)
	var completed_cases: Array = [
		{"name": "status_0", "status": 0, "expected": 0},
		{"name": "status_1", "status": 1, "expected": 0},
		{"name": "status_2", "status": 2, "expected": 0},
		{"name": "status_3", "status": 3, "expected": 1},
	]
	for c_v in completed_cases:
		var c: Dictionary = c_v as Dictionary
		var g := AIGoal.new(null, AIGoal.GOAL_NONE)
		g.status = int(c["status"])
		var actual: int = 1 if g.is_completed() else 0
		_check(actual == int(c["expected"]), "goal_is_completed %s expected %d got %d" % [c["name"], int(c["expected"]), actual], failures)

	# Verify exact GOAL_* enum constants (15 IDs, 15 absent)
	_check(AIGoal.STATUS_INACTIVE == 0 and AIGoal.STATUS_ACTIVE == 1 and AIGoal.STATUS_FAILED == 2 and AIGoal.STATUS_COMPLETED == 3, "AIGoal STATUS_* constants match binary", failures)
	_check(AIGoal.GOAL_NONE == 0 and AIGoal.GOAL_THINK == 1 and AIGoal.GOAL_FIGHT == 2 and AIGoal.GOAL_GET_ITEM == 3, "AIGoal GOAL_0..3 match binary", failures)
	_check(AIGoal.GOAL_BLOCK_BREAK == 4 and AIGoal.GOAL_ESCAPE == 5 and AIGoal.GOAL_SAVE == 6 and AIGoal.GOAL_MOVE_ASIDE == 7, "AIGoal GOAL_4..7 match binary", failures)
	_check(AIGoal.GOAL_PUSH_BLOCK == 8 and AIGoal.GOAL_STUPID == 9 and AIGoal.GOAL_AVOID_STALKER == 10 and AIGoal.GOAL_MOVE_ONE_DIR == 11, "AIGoal GOAL_8..11 match binary", failures)
	_check(AIGoal.GOAL_MOVE == 12 and AIGoal.GOAL_WAIT == 13 and AIGoal.GOAL_BOMB == 14 and AIGoal.GOAL_PROVOCATION == 16, "AIGoal GOAL_12..14,16 match binary", failures)

	# 3. get_ticks_per_tile (8 Unicorn cases, 0x00594E2C / 0x007578CE)
	var ticks_cases: Array = [
		{"speed": 2, "expected": 666},
		{"speed": 5, "expected": 266},
		{"speed": 10, "expected": 133},
		{"speed": 50, "expected": 26},
		{"speed": 100, "expected": 13},
		{"speed": 150, "expected": 8},
		{"speed": 200, "expected": 6},
		{"speed": 300, "expected": 4},
	]
	for c_v in ticks_cases:
		var c: Dictionary = c_v as Dictionary
		var spd: int = int(c["speed"])
		var exp_t: int = int(c["expected"])
		var actual_t: int = IAIAbleObject.calc_ticks_per_tile(spd)
		_check(actual_t == exp_t, "get_ticks_per_tile speed=%d expected %d got %d" % [spd, exp_t, actual_t], failures)
	_check(IAIAbleObject.calc_ticks_per_tile(0) == 0 and IAIAbleObject.calc_ticks_per_tile(-10) == 0, "get_ticks_per_tile defensive <= 0 returns 0", failures)

	# IAIAbleObject vtable addresses & virtual stubs
	_check(IAIAbleObject.VTABLE_PURE_ADDR == 0x00C33AEC, "IAIAbleObject pure vtable addr", failures)
	_check(IAIAbleObject.VTABLE_BOMBER_ADDR == 0x00C34834, "CGOBomber IAIAbleObject vtable addr", failures)
	_check(IAIAbleObject.VTABLE_AI_BATTLE_BOMBER_ADDR == 0x00C60254, "CGOAIBattleBomber IAIAbleObject vtable addr", failures)
	_check(IAIAbleObject.VTABLE_TUTORIAL_BOMBER_ADDR == 0x00C613AC, "CGOTutorialBomber IAIAbleObject vtable addr", failures)
	_check(IAIAbleObject.VTABLE_AI_NPC_BASIC_MON_ADDR == 0x00C5B0B4, "CGOAINpcBasicMon IAIAbleObject vtable addr", failures)
	_check(IAIAbleObject.VTABLE_ZZOLMAN_AI_MONSTER_ADDR == 0x00C65EA4, "CGOZzolmanAIMonster IAIAbleObject vtable addr", failures)
	var iface := IAIAbleObject.new()
	_check(iface.can_pick_item(1) == true, "IAIAbleObject.can_pick_item defaults to true", failures)

	# 4. goal_wait_process (4 Unicorn cases, 0x0079176A)
	var wait_cases: Array = [
		{"name": "wait_cur_100", "start_tick": 100, "duration_ticks": 20, "cur_tick": 100, "expected_ret": 1, "expected_status": 1},
		{"name": "wait_cur_119", "start_tick": 100, "duration_ticks": 20, "cur_tick": 119, "expected_ret": 1, "expected_status": 1},
		{"name": "wait_cur_120", "start_tick": 100, "duration_ticks": 20, "cur_tick": 120, "expected_ret": 1, "expected_status": 1},
		{"name": "wait_cur_121", "start_tick": 100, "duration_ticks": 20, "cur_tick": 121, "expected_ret": 3, "expected_status": 3},
	]
	for c_v in wait_cases:
		var c: Dictionary = c_v as Dictionary
		var w := AIGoalWait.new(null, int(c["duration_ticks"]))
		w.activate_at(int(c["start_tick"]))
		var action_state: Dictionary = {"mask": 0}
		var ret: int = w.process_c(action_state, int(c["cur_tick"]))
		_check(ret == int(c["expected_ret"]) and w.status == int(c["expected_status"]), "goal_wait_process %s expected (%d,%d) got (%d,%d)" % [c["name"], int(c["expected_ret"]), int(c["expected_status"]), ret, w.status], failures)

	# 5. goal_provocation_process (3 Unicorn cases, 0x0078EBF3)
	var prov_cases: Array = [
		{"name": "prov_cur_100", "start_tick": 100, "duration_ticks": 26, "cur_tick": 100, "expected_ret": 1, "expected_status": 1, "expected_action_mask": 4096},
		{"name": "prov_cur_126", "start_tick": 100, "duration_ticks": 26, "cur_tick": 126, "expected_ret": 1, "expected_status": 1, "expected_action_mask": 4096},
		{"name": "prov_cur_127", "start_tick": 100, "duration_ticks": 26, "cur_tick": 127, "expected_ret": 3, "expected_status": 3, "expected_action_mask": 0},
	]
	for c_v in prov_cases:
		var c: Dictionary = c_v as Dictionary
		var p := AIGoalProvocation.new(null, 0, int(c["duration_ticks"]))
		p.activate_at(int(c["start_tick"]))
		var action_state: Dictionary = {"mask": 0}
		var ret: int = p.process_c(action_state, int(c["cur_tick"]))
		var mask_out: int = int(action_state["mask"])
		_check(ret == int(c["expected_ret"]) and p.status == int(c["expected_status"]) and mask_out == int(c["expected_action_mask"]), "goal_provocation_process %s expected (%d,%d,%d) got (%d,%d,%d)" % [c["name"], int(c["expected_ret"]), int(c["expected_status"]), int(c["expected_action_mask"]), ret, p.status, mask_out], failures)

	# Verify provocation assigns 0x1000 instead of ORing
	var p_assign := AIGoalProvocation.new(null, 0, 26)
	p_assign.activate_at(100)
	var st_assign: Dictionary = {"mask": 0x0010}
	p_assign.process_c(st_assign, 100)
	_check(int(st_assign["mask"]) == 0x1000, "AIGoalProvocation.process_c assigns 0x1000 (not OR)", failures)

	# 6. goal_move_one_dir_process (8 Unicorn cases, 0x0078EAA9)
	var mod_cases: Array = [
		{"name": "mod_d0_m0", "dir": 0, "initial_mask": 0, "expected_ret": 1, "expected_action_mask": 8193},
		{"name": "mod_d0_m10", "dir": 0, "initial_mask": 16, "expected_ret": 1, "expected_action_mask": 8209},
		{"name": "mod_d1_m0", "dir": 1, "initial_mask": 0, "expected_ret": 1, "expected_action_mask": 8194},
		{"name": "mod_d1_m10", "dir": 1, "initial_mask": 16, "expected_ret": 1, "expected_action_mask": 8210},
		{"name": "mod_d2_m0", "dir": 2, "initial_mask": 0, "expected_ret": 1, "expected_action_mask": 8195},
		{"name": "mod_d2_m10", "dir": 2, "initial_mask": 16, "expected_ret": 1, "expected_action_mask": 8211},
		{"name": "mod_d3_m0", "dir": 3, "initial_mask": 0, "expected_ret": 1, "expected_action_mask": 8196},
		{"name": "mod_d3_m10", "dir": 3, "initial_mask": 16, "expected_ret": 1, "expected_action_mask": 8212},
	]
	for c_v in mod_cases:
		var c: Dictionary = c_v as Dictionary
		var m := AIGoalMoveOneDir.new(null, int(c["dir"]))
		var action_state: Dictionary = {"mask": int(c["initial_mask"])}
		var ret: int = m.process_c(action_state)
		var mask_out: int = int(action_state["mask"])
		_check(ret == int(c["expected_ret"]) and mask_out == int(c["expected_action_mask"]), "goal_move_one_dir_process %s expected (%d,%d) got (%d,%d)" % [c["name"], int(c["expected_ret"]), int(c["expected_action_mask"]), ret, mask_out], failures)

	# 7. is_many_bombs (24 Unicorn cases, 0x00789105)
	var mb_cases: Array = [
		{"name": "mb_4_1_200_el0_c3", "p0": 4, "p1": 1, "p2": 200, "elapsed_ticks": 0, "bomb_count": 3, "expected_threshold": 4, "expected_ret": 0},
		{"name": "mb_4_1_200_el0_c4", "p0": 4, "p1": 1, "p2": 200, "elapsed_ticks": 0, "bomb_count": 4, "expected_threshold": 4, "expected_ret": 1},
		{"name": "mb_4_1_200_el0_c5", "p0": 4, "p1": 1, "p2": 200, "elapsed_ticks": 0, "bomb_count": 5, "expected_threshold": 4, "expected_ret": 1},
		{"name": "mb_4_1_200_el3333_c1", "p0": 4, "p1": 1, "p2": 200, "elapsed_ticks": 3333, "bomb_count": 1, "expected_threshold": 2, "expected_ret": 0},
		{"name": "mb_4_1_200_el3333_c2", "p0": 4, "p1": 1, "p2": 200, "elapsed_ticks": 3333, "bomb_count": 2, "expected_threshold": 2, "expected_ret": 1},
		{"name": "mb_4_1_200_el3333_c3", "p0": 4, "p1": 1, "p2": 200, "elapsed_ticks": 3333, "bomb_count": 3, "expected_threshold": 2, "expected_ret": 1},
		{"name": "mb_4_1_200_el6667_c0", "p0": 4, "p1": 1, "p2": 200, "elapsed_ticks": 6667, "bomb_count": 0, "expected_threshold": 1, "expected_ret": 0},
		{"name": "mb_4_1_200_el6667_c1", "p0": 4, "p1": 1, "p2": 200, "elapsed_ticks": 6667, "bomb_count": 1, "expected_threshold": 1, "expected_ret": 1},
		{"name": "mb_4_1_200_el6667_c2", "p0": 4, "p1": 1, "p2": 200, "elapsed_ticks": 6667, "bomb_count": 2, "expected_threshold": 1, "expected_ret": 1},
		{"name": "mb_10_3_60_el0_c9", "p0": 10, "p1": 3, "p2": 60, "elapsed_ticks": 0, "bomb_count": 9, "expected_threshold": 10, "expected_ret": 0},
		{"name": "mb_10_3_60_el0_c10", "p0": 10, "p1": 3, "p2": 60, "elapsed_ticks": 0, "bomb_count": 10, "expected_threshold": 10, "expected_ret": 1},
		{"name": "mb_10_3_60_el0_c11", "p0": 10, "p1": 3, "p2": 60, "elapsed_ticks": 0, "bomb_count": 11, "expected_threshold": 10, "expected_ret": 1},
		{"name": "mb_10_3_60_el1000_c5", "p0": 10, "p1": 3, "p2": 60, "elapsed_ticks": 1000, "bomb_count": 5, "expected_threshold": 6, "expected_ret": 0},
		{"name": "mb_10_3_60_el1000_c6", "p0": 10, "p1": 3, "p2": 60, "elapsed_ticks": 1000, "bomb_count": 6, "expected_threshold": 6, "expected_ret": 1},
		{"name": "mb_10_3_60_el1000_c7", "p0": 10, "p1": 3, "p2": 60, "elapsed_ticks": 1000, "bomb_count": 7, "expected_threshold": 6, "expected_ret": 1},
		{"name": "mb_10_3_60_el2000_c2", "p0": 10, "p1": 3, "p2": 60, "elapsed_ticks": 2000, "bomb_count": 2, "expected_threshold": 3, "expected_ret": 0},
		{"name": "mb_10_3_60_el2000_c3", "p0": 10, "p1": 3, "p2": 60, "elapsed_ticks": 2000, "bomb_count": 3, "expected_threshold": 3, "expected_ret": 1},
		{"name": "mb_10_3_60_el2000_c4", "p0": 10, "p1": 3, "p2": 60, "elapsed_ticks": 2000, "bomb_count": 4, "expected_threshold": 3, "expected_ret": 1},
		{"name": "mb_12_8_60_el1000_c9", "p0": 12, "p1": 8, "p2": 60, "elapsed_ticks": 1000, "bomb_count": 9, "expected_threshold": 10, "expected_ret": 0},
		{"name": "mb_12_8_60_el1000_c10", "p0": 12, "p1": 8, "p2": 60, "elapsed_ticks": 1000, "bomb_count": 10, "expected_threshold": 10, "expected_ret": 1},
		{"name": "mb_12_8_60_el1000_c11", "p0": 12, "p1": 8, "p2": 60, "elapsed_ticks": 1000, "bomb_count": 11, "expected_threshold": 10, "expected_ret": 1},
		{"name": "mb_11_5_60_el1000_c7", "p0": 11, "p1": 5, "p2": 60, "elapsed_ticks": 1000, "bomb_count": 7, "expected_threshold": 8, "expected_ret": 0},
		{"name": "mb_11_5_60_el1000_c8", "p0": 11, "p1": 5, "p2": 60, "elapsed_ticks": 1000, "bomb_count": 8, "expected_threshold": 8, "expected_ret": 1},
		{"name": "mb_11_5_60_el1000_c9", "p0": 11, "p1": 5, "p2": 60, "elapsed_ticks": 1000, "bomb_count": 9, "expected_threshold": 8, "expected_ret": 1},
	]
	for c_v in mb_cases:
		var c: Dictionary = c_v as Dictionary
		var p0: int = int(c["p0"])
		var p1: int = int(c["p1"])
		var p2: int = int(c["p2"])
		var el: int = int(c["elapsed_ticks"])
		var cnt: int = int(c["bomb_count"])
		var th: int = AIBattleAbility.calc_many_bombs_threshold(p0, p1, p2, el)
		var ab_mb := AIBattleAbility.new(99)
		ab_mb.set_ability(5, p0, p1, p2)
		var ret: int = 1 if ab_mb.is_many_bombs(el, cnt) else 0
		_check(th == int(c["expected_threshold"]) and ret == int(c["expected_ret"]), "is_many_bombs %s expected (th=%d,ret=%d) got (th=%d,ret=%d)" % [c["name"], int(c["expected_threshold"]), int(c["expected_ret"]), th, ret], failures)

	# 8. Extended AIBattleAbility table checks for levels 0..6 + ability 12
	var lv_tables: Dictionary = {
		0: {0: Vector3i(-1, -1, -1), 1: Vector3i(-1, -1, -1), 2: Vector3i(-1, -1, -1), 3: Vector3i(-1, -1, -1), 5: Vector3i(4, 1, 200), 6: Vector3i(5, 7, 30), 7: Vector3i(5, 7, 2000), 8: Vector3i(30, 10, 2000)},
		1: {0: Vector3i(-1, -1, -1), 1: Vector3i(-1, -1, -1), 2: Vector3i(-1, -1, -1), 3: Vector3i(-1, -1, -1), 4: Vector3i(-1, -1, -1), 5: Vector3i(10, 3, 60), 6: Vector3i(5, 3, 30), 7: Vector3i(5, 4, 1000), 8: Vector3i(30, 10, 1000)},
		2: {4: Vector3i(-1, -1, -1), 5: Vector3i(12, 8, 60), 6: Vector3i(3, 0, 30), 7: Vector3i(3, 2, 500), 10: Vector3i(50, -1, -1), 11: Vector3i(0, 1, -1)},
		3: {4: Vector3i(-1, -1, -1), 7: Vector3i(2, 1, 100), 9: Vector3i(50, -1, -1), 10: Vector3i(85, -1, -1), 11: Vector3i(1, -1, -1)},
		4: {4: Vector3i(-1, -1, -1), 9: Vector3i(100, -1, -1), 10: Vector3i(100, -1, -1), 11: Vector3i(1, -1, -1)},
		5: {4: Vector3i(-1, -1, -1), 9: Vector3i(100, -1, -1), 10: Vector3i(100, -1, -1), 11: Vector3i(1, -1, -1)},
		6: {3: Vector3i(-1, -1, -1), 4: Vector3i(-1, -1, -1), 5: Vector3i(11, 5, 60), 6: Vector3i(5, 2, 30), 7: Vector3i(4, 3, 800), 8: Vector3i(30, 10, 1000), 10: Vector3i(20, -1, -1), 11: Vector3i(0, 1, -1)},
	}
	for lv: int in range(7):
		var ab_lv := AIBattleAbility.new(lv)
		_check_ability_map(ab_lv, lv, lv_tables[lv] as Dictionary, failures)

	var ab_evt := AIBattleAbility.new(3)
	_check(not ab_evt.is_many_bombs(1000, 99), "AIBattleAbility lv3 without ability 5 returns false for is_many_bombs", failures)
	ab_evt.add_event_npc_provocation()
	_check(ab_evt.has_ability(12) and ab_evt.get_ability(12) == Vector3i(1, -1, 800), "add_event_npc_provocation sets ability 12=(1,-1,800)", failures)

	# 9. Inheritance hierarchy checks
	var mod_obj := AIGoalMoveOneDir.new(null, 0)
	_check(mod_obj is AIGoalComposite, "AIGoalMoveOneDir extends AIGoalComposite", failures)
	var bomb_obj := AIGoalBomb.new()
	_check(bomb_obj is AIGoal, "AIGoalBomb extends AIGoal", failures)
	_check(bomb_obj.get_goal_type() == AIGoal.GOAL_BOMB and bomb_obj.goal_type == 14, "AIGoalBomb goal_type == 14", failures)

	# 10. AIGoalComposite.process_subgoals continue_on_fail = false vs true
	var comp_abort := AIGoalComposite.new(null, AIGoal.GOAL_THINK)
	comp_abort.continue_on_fail = false
	var fail_g1 := _StubGoal.new(AIGoal.GOAL_WAIT, AIGoal.STATUS_FAILED, AIGoal.STATUS_FAILED)
	var next_g1 := _StubGoal.new(AIGoal.GOAL_MOVE, AIGoal.STATUS_ACTIVE, AIGoal.STATUS_COMPLETED)
	comp_abort.append_subgoal(fail_g1)
	comp_abort.append_subgoal(next_g1)
	var abort_res: int = comp_abort.process_subgoals()
	_check(abort_res == AIGoal.STATUS_FAILED and comp_abort.subgoals.is_empty() and fail_g1.terminated and next_g1.terminated and next_g1.processed_count == 0, "AIGoalComposite continue_on_fail=false removes all subgoals and returns STATUS_FAILED", failures)

	var comp_cont := AIGoalComposite.new(null, AIGoal.GOAL_THINK)
	comp_cont.continue_on_fail = true
	var fail_g2 := _StubGoal.new(AIGoal.GOAL_WAIT, AIGoal.STATUS_FAILED, AIGoal.STATUS_FAILED)
	var next_g2 := _StubGoal.new(AIGoal.GOAL_MOVE, AIGoal.STATUS_ACTIVE, AIGoal.STATUS_COMPLETED)
	comp_cont.append_subgoal(fail_g2)
	comp_cont.append_subgoal(next_g2)
	var cont_res: int = comp_cont.process_subgoals()
	_check(cont_res == AIGoal.STATUS_COMPLETED and fail_g2.terminated and next_g2.processed_count == 1, "AIGoalComposite continue_on_fail=true skips failed subgoal and runs next", failures)

	# Also verify process_subgoals_c matches sub_789CE3
	var comp_abort_c := AIGoalComposite.new(null, AIGoal.GOAL_THINK)
	comp_abort_c.continue_on_fail = false
	var fail_gc := _StubGoal.new(AIGoal.GOAL_WAIT, AIGoal.STATUS_FAILED, AIGoal.STATUS_FAILED)
	var next_gc := _StubGoal.new(AIGoal.GOAL_MOVE, AIGoal.STATUS_ACTIVE, AIGoal.STATUS_COMPLETED)
	comp_abort_c.append_subgoal(fail_gc)
	comp_abort_c.append_subgoal(next_gc)
	var abort_c_res: int = comp_abort_c.process_subgoals_c({"mask": 0}, 10)
	_check(abort_c_res == AIGoal.STATUS_FAILED and comp_abort_c.subgoals.is_empty() and fail_gc.terminated and next_gc.terminated, "AIGoalComposite.process_subgoals_c continue_on_fail=false aborts and clears", failures)

	# 11. AIGoalComposite.remove_subgoal_by_type()
	var comp_rm := AIGoalComposite.new(null, AIGoal.GOAL_THINK)
	var g_a := _StubGoal.new(AIGoal.GOAL_FIGHT)
	var g_b1 := _StubGoal.new(AIGoal.GOAL_WAIT)
	var g_b2 := _StubGoal.new(AIGoal.GOAL_WAIT)
	comp_rm.append_subgoal(g_a)
	comp_rm.append_subgoal(g_b1)
	comp_rm.append_subgoal(g_b2)
	_check(not comp_rm.remove_subgoal_by_type(AIGoal.GOAL_ESCAPE), "remove_subgoal_by_type returns false when absent", failures)
	_check(comp_rm.remove_subgoal_by_type(AIGoal.GOAL_WAIT), "remove_subgoal_by_type returns true when present", failures)
	_check(g_b1.terminated and not g_b2.terminated and comp_rm.subgoals.size() == 2 and comp_rm.subgoals[1] == g_b2, "remove_subgoal_by_type terminates and removes only first match", failures)

	return failures
