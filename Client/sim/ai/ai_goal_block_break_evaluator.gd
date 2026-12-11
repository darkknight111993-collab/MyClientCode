# @orig_class: CAIGoalBlockBreakEvaluator
# @status: done
class_name AIGoalBlockBreakEvaluator
extends AIGoalEvaluator


# @orig_method: 0x0078CC67 CAIGoalBlockBreakEvaluator::CAIGoalBlockBreakEvaluator
func _init(p_bias: float = 0.8) -> void:
	super._init(p_bias)


# @orig_method: 0x0078CC95 CAIGoalBlockBreakEvaluator::CalculateDesirability
func calculate_desirability(player: AIPlayer) -> float:
	if player == null or not player.can_place_bomb:
		return 0.0
	var spot: Vector2i = player.find_nearest_box_spot(48)
	if spot.x < 0:
		return 0.0
	var dist: int = AIBattleUtil.manhattan_dist(player.get_cell(), spot)
	var base: float = 0.65 / float(1 + dist)
	if dist == 0:
		base = 0.72
	return clampf(base * character_bias, 0.0, 1.0)


func set_goal(player: AIPlayer) -> void:
	if player != null and player.brain != null:
		player.brain.add_goal_if_not_present(AIGoalBlockBreak.new(player))
