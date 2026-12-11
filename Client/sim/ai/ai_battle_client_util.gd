# @orig_class: CAIBattleClientUtil
# @status: done
class_name AIBattleClientUtil
extends RefCounted


# @orig_method: 0x0067AE85 CAIBattleClientUtil::IsAIBattleMode
static func is_ai_battle_mode(game_mode: int) -> bool:
	return game_mode == GameplayEnums.EGameMode.MODE_AI_BATTLE


static func get_tier_label(tier: int) -> String:
	match clampi(tier, 1, 5):
		1:
			return "Rookie"
		2:
			return "Normal"
		3:
			return "Hard"
		4:
			return "Expert"
		_:
			return "Master"


static func calc_season2_reward_lucci(tier: int, won: bool, kill_count: int = 0) -> int:
	var base: int = 60 * clampi(tier, 1, 5)
	if not won:
		return int(base / 3)
	return base + maxi(kill_count, 0) * 25
