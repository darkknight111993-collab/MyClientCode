# @orig_class: CAIGoalFightEvaluator
# @status: done
class_name AIGoalFightEvaluator
extends AIGoalEvaluator


# @orig_method: 0x0078CD2B CAIGoalFightEvaluator::CAIGoalFightEvaluator
func _init(p_bias: float = 1.0) -> void:
	super._init(p_bias)


# @orig_method: 0x0078CD59 CAIGoalFightEvaluator::CalculateDesirability
func calculate_desirability(player: AIPlayer) -> float:
	if player == null:
		return 0.0
	var enemy: GOBomber = player.find_nearest_enemy()
	if enemy == null or enemy.is_dead:
		return 0.0
	var cur: Vector2i = player.get_cell()
	var ecell: Vector2i = enemy.get_grid_cell()
	var dist: int = AIBattleUtil.manhattan_dist(cur, ecell)
	if enemy.is_trapped and dist <= 6:
		return clampf(0.95 * character_bias, 0.0, 1.0)
	if dist <= 3 and player.can_place_bomb:
		return clampf(0.85 * character_bias, 0.0, 1.0)
	var path: Array[Vector2i] = player.find_path_bfs(ecell, true, 160)
	if path.is_empty():
		return 0.0
	var base: float = clampf(0.75 / float(1 + maxi(dist - 1, 0)), 0.1, 0.8)
	return clampf(base * character_bias, 0.0, 1.0)


func set_goal(player: AIPlayer) -> void:
	if player != null and player.brain != null:
		player.brain.add_goal_if_not_present(AIGoalFight.new(player))
