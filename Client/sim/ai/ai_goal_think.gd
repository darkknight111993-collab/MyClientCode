# @orig_class: CAIGoalThink
# @status: done
class_name AIGoalThink
extends AIGoalComposite

var evaluators: Array[AIGoalEvaluator] = []
var arbitrate_cooldown: int = 0
var last_chosen_goal_type: int = GOAL_NONE


# @orig_method: 0x007901E4 CAIGoalThink::CAIGoalThink
func _init(p_owner: AIPlayer = null) -> void:
	super._init(p_owner, GOAL_THINK)
	evaluators = []
	arbitrate_cooldown = 0
	last_chosen_goal_type = GOAL_NONE
	_rebuild_evaluators()


func _rebuild_evaluators() -> void:
	evaluators.clear()
	var ab: AIBattleAbility = owner_player.ability if owner_player != null and owner_player.ability != null else AIBattleAbility.new(2)
	evaluators.append(AIGoalFightEvaluator.new(ab.fight_bias))
	evaluators.append(AIGoalGetItemEvaluator.new(ab.item_bias))
	evaluators.append(AIGoalBlockBreakEvaluator.new(ab.block_break_bias))
	evaluators.append(AIGoalPushBlockEvaluator.new(ab.push_block_bias))
	evaluators.append(AIGoalMoveAsideEvaluator.new(ab.move_aside_bias))


func activate() -> void:
	super.activate()
	arbitrate()


# @orig_method: 0x00791166 CAIGoalThink::Process
func process() -> int:
	activate_if_inactive()
	if owner_player == null:
		status = STATUS_FAILED
		return status

	var cur: Vector2i = owner_player.get_cell()
	# Highest-priority emergency overrides: escape blast, save trapped ally, avoid stalker.
	if owner_player.is_cell_threatened(cur):
		if not is_front_goal_type(GOAL_ESCAPE):
			remove_all_subgoals()
			add_subgoal(AIGoalEscape.new(owner_player))
			last_chosen_goal_type = GOAL_ESCAPE
		arbitrate_cooldown = 0
	elif owner_player.find_trapped_ally() != null and not is_front_goal_type(GOAL_SAVE):
		remove_all_subgoals()
		add_subgoal(AIGoalSave.new(owner_player))
		last_chosen_goal_type = GOAL_SAVE
		arbitrate_cooldown = 4
	elif _has_close_stalker(cur) and not is_front_goal_type(GOAL_AVOID_STALKER):
		remove_all_subgoals()
		add_subgoal(AIGoalAvoidStalker.new(owner_player))
		last_chosen_goal_type = GOAL_AVOID_STALKER
		arbitrate_cooldown = 4
	else:
		if arbitrate_cooldown > 0:
			arbitrate_cooldown -= 1
		if subgoals.is_empty() or arbitrate_cooldown <= 0:
			arbitrate()

	var sub_status: int = process_subgoals()
	if sub_status == STATUS_COMPLETED or sub_status == STATUS_FAILED:
		arbitrate_cooldown = 0
		status = STATUS_ACTIVE
	return status


func arbitrate() -> void:
	if owner_player == null:
		return
	var ab: AIBattleAbility = owner_player.ability
	arbitrate_cooldown = ab.think_interval_ticks if ab != null else 8

	# Occasional sub-optimal wander on low-difficulty bots.
	if ab != null and ab.stupid_chance_pct > 0 and owner_player.next_rand(100) < ab.stupid_chance_pct:
		if not is_front_goal_type(GOAL_STUPID):
			remove_all_subgoals()
			add_subgoal(AIGoalStupid.new(owner_player))
			last_chosen_goal_type = GOAL_STUPID
		return

	var best_score: float = 0.0
	var best_eval: AIGoalEvaluator = null
	for ev: AIGoalEvaluator in evaluators:
		if ev == null:
			continue
		var score: float = ev.calculate_desirability(owner_player)
		if score > best_score:
			best_score = score
			best_eval = ev

	if best_eval != null and best_score > 0.01:
		best_eval.set_goal(owner_player)
		var front: AIGoal = get_front_subgoal()
		last_chosen_goal_type = front.goal_type if front != null else GOAL_NONE
	else:
		if not is_front_goal_type(GOAL_WAIT):
			remove_all_subgoals()
			add_subgoal(AIGoalWait.new(owner_player, 8))
			last_chosen_goal_type = GOAL_WAIT


func add_goal_if_not_present(goal: AIGoal) -> void:
	if goal == null:
		return
	if is_front_goal_type(goal.goal_type):
		return
	remove_all_subgoals()
	add_subgoal(goal)
	last_chosen_goal_type = goal.goal_type


func _has_close_stalker(cell: Vector2i) -> bool:
	for sc: Vector2i in owner_player.stalker_cells:
		if AIBattleUtil.manhattan_dist(cell, sc) <= 2:
			return true
	return false
