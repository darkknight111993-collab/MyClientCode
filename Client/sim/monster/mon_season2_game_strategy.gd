# @orig_class: CMonSeason2GameStrategy
# @status: done
class_name MonSeason2GameStrategy
extends GameStrategy

var required_boss_kills: int = 1


# @orig_method: 0x007E79D2 CMonSeason2GameStrategy::CMonSeason2GameStrategy
func _init() -> void:
	super._init(GameplayEnums.EGameMode.MODE_MONSTER_SEASON2)
	time_limit_ms = 240000
	allow_team_rescue = true
	required_boss_kills = 1


# @orig_method: 0x007E7BA1 CMonSeason2GameStrategy::EvaluatePvEOutcome
func evaluate_pve_outcome(players_alive: int, monsters_alive: int, is_final_wave: bool, remaining_ms: int) -> int:
	if players_alive <= 0:
		return GameplayEnums.EGameResult.RESULT_LOSE
	if monsters_alive <= 0 and is_final_wave:
		return GameplayEnums.EGameResult.RESULT_WIN
	if remaining_ms <= 0:
		return GameplayEnums.EGameResult.RESULT_LOSE
	return -1
