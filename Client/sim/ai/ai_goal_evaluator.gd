# @orig_class: CAIGoalEvaluator
# @status: done
class_name AIGoalEvaluator
extends RefCounted

var character_bias: float = 1.0


# @orig_method: 0x0078CBD1 CAIGoalEvaluator::CAIGoalEvaluator
func _init(p_bias: float = 1.0) -> void:
	character_bias = maxf(p_bias, 0.0)


# @orig_method: 0x0078CC22 CAIGoalEvaluator::CalculateDesirability
func calculate_desirability(_player: AIPlayer) -> float:
	return 0.0


func set_goal(_player: AIPlayer) -> void:
	pass
