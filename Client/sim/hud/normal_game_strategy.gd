# @orig_class: CNormalGameStrategy
# @c_ref: game_screen_matrix.md (CNormalGameStrategy)
# @status: done
class_name NormalGameStrategy
extends GameStrategy


var super_fighter_variant: int = 0


# @orig_method: 0x007E6DBD CNormalGameStrategy::CNormalGameStrategy
func _init(p_variant: int = 0) -> void:
	super._init()
	super_fighter_variant = p_variant
	strategy_name = "SuperFighter" if p_variant == 1 else "Normal"


func evaluate_round_end(alive_teams: Array[int], remaining_ms: int) -> int:
	if alive_teams.size() <= 1:
		return 1 if alive_teams.size() == 1 else 2 # 1=win, 2=draw
	if remaining_ms <= 0:
		return 2
	return -1
