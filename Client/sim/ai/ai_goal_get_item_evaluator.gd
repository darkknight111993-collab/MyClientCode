# @orig_class: CAIGoalGetItemEvaluator
# @status: done
class_name AIGoalGetItemEvaluator
extends AIGoalEvaluator


# @orig_method: 0x0078D1D8 CAIGoalGetItemEvaluator::CAIGoalGetItemEvaluator
func _init(p_bias: float = 0.95) -> void:
	super._init(p_bias)


# @orig_method: 0x0078D45B CAIGoalGetItemEvaluator::CalculateDesirability
func calculate_desirability(player: AIPlayer) -> float:
	if player == null:
		return 0.0
	var item_cell: Vector2i = player.find_nearest_safe_item()
	if item_cell.x < 0:
		return 0.0
	var path: Array[Vector2i] = player.find_path_bfs(item_cell, true, 48)
	if path.is_empty():
		return 0.0
	var dist: int = maxi(path.size() - 1, 0)
	var base: float = 0.92 / float(1 + dist)
	if dist <= 2:
		base = 0.9
	return clampf(base * character_bias, 0.0, 1.0)


func set_goal(player: AIPlayer) -> void:
	if player != null and player.brain != null:
		player.brain.add_goal_if_not_present(AIGoalGetItem.new(player))
