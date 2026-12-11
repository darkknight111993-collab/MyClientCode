# @orig_class: CConfusedFightGameStrategy
# @status: done
class_name ConfusedFightGameStrategy
extends GameStrategy

var target_points: int = 50


# @orig_method: 0x007E6752 CConfusedFightGameStrategy::CConfusedFightGameStrategy
func _init(p_target_points: int = 50) -> void:
	super._init(GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT)
	target_points = maxi(p_target_points, 10)
	allow_team_rescue = false


# @orig_method: 0x007E6807 CConfusedFightGameStrategy::EvaluateScoreOutcome
func evaluate_score_outcome(local_points: int, best_enemy_points: int, remaining_ms: int) -> int:
	if local_points >= target_points:
		return GameplayEnums.EGameResult.RESULT_WIN
	if best_enemy_points >= target_points:
		return GameplayEnums.EGameResult.RESULT_LOSE
	if remaining_ms <= 0:
		if local_points > best_enemy_points:
			return GameplayEnums.EGameResult.RESULT_WIN
		if local_points < best_enemy_points:
			return GameplayEnums.EGameResult.RESULT_LOSE
		return GameplayEnums.EGameResult.RESULT_DRAW
	return -1
