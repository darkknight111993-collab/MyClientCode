# @orig_class: CAIGoalMoveAsideEvaluator
# @status: done
class_name AIGoalMoveAsideEvaluator
extends AIGoalEvaluator


# @orig_method: 0x0078CDF7 CAIGoalMoveAsideEvaluator::CAIGoalMoveAsideEvaluator
func _init(p_bias: float = 0.35) -> void:
	super._init(p_bias)


# @orig_method: 0x0078CE25 CAIGoalMoveAsideEvaluator::CalculateDesirability
func calculate_desirability(player: AIPlayer) -> float:
	if player == null:
		return 0.0
	var cur: Vector2i = player.get_cell()
	var open_safe: int = 0
	for d in range(4):
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		var nc: int = cur.x + delta.x
		var nr: int = cur.y + delta.y
		if player.collider.is_walkable(nc, nr, cur) and not player.is_cell_threatened(Vector2i(nc, nr)):
			open_safe += 1
	if open_safe == 0:
		return 0.0
	return clampf(0.18 * character_bias, 0.0, 0.45)


func set_goal(player: AIPlayer) -> void:
	if player != null and player.brain != null:
		player.brain.add_goal_if_not_present(AIGoalMoveAside.new(player))
