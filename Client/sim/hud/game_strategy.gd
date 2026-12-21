# @orig_class: CGameStrategy
# @status: done
class_name GameStrategy
extends RefCounted

var game_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
var time_limit_ms: int = 180000
var sudden_death_ms: int = 30000
var allow_team_rescue: bool = true
var strategy_name: String = "Base"


# @orig_method: 0x007E6CE1 CGameStrategy::CGameStrategy
func _init(p_mode: int = GameplayEnums.EGameMode.MODE_NORMAL) -> void:
	game_mode = p_mode
	time_limit_ms = 180000
	sudden_death_ms = 30000
	allow_team_rescue = p_mode != GameplayEnums.EGameMode.MODE_SURVIVAL


# @orig_method: 0x007E6CEA CGameStrategy::EvaluateOutcome
func evaluate_outcome(local_alive: bool, enemies_alive: int, remaining_ms: int) -> int:
	if not local_alive and enemies_alive <= 0:
		return GameplayEnums.EGameResult.RESULT_DRAW
	if not local_alive:
		return GameplayEnums.EGameResult.RESULT_LOSE
	if enemies_alive <= 0:
		return GameplayEnums.EGameResult.RESULT_WIN
	if remaining_ms <= 0:
		return GameplayEnums.EGameResult.RESULT_DRAW
	return -1
