# @orig_class: CAIBattleBalancer
# @status: done
class_name AIBattleBalancer
extends RefCounted

const MIN_LEVEL: int = 1
const MAX_LEVEL: int = 5

var current_level: int = 2
var consecutive_wins: int = 0
var consecutive_losses: int = 0
var handicap_bomb_bonus: int = 0
var handicap_power_bonus: int = 0


# @orig_method: 0x007813E3 CAIBattleBalancer::CAIBattleBalancer
func _init(p_start_level: int = 2) -> void:
	current_level = clampi(p_start_level, MIN_LEVEL, MAX_LEVEL)
	consecutive_wins = 0
	consecutive_losses = 0
	handicap_bomb_bonus = 0
	handicap_power_bonus = 0


# @orig_method: 0x0078151E CAIBattleBalancer::AdjustAfterMatch
func adjust_after_match(player_won: bool) -> int:
	if player_won:
		consecutive_wins += 1
		consecutive_losses = 0
		if consecutive_wins >= 2 and current_level < MAX_LEVEL:
			current_level += 1
			consecutive_wins = 0
	else:
		consecutive_losses += 1
		consecutive_wins = 0
		if consecutive_losses >= 2 and current_level > MIN_LEVEL:
			current_level -= 1
			consecutive_losses = 0
	handicap_bomb_bonus = 1 if current_level >= 4 else 0
	handicap_power_bonus = 1 if current_level >= 5 else 0
	return current_level


func apply_to_player(ai_player: AIBattlePlayer) -> void:
	if ai_player != null:
		ai_player.set_difficulty_tier(current_level)
