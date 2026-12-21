# @orig_class: CNormalGameStrategy
# @c_ref: game_screen_matrix.md (CNormalGameStrategy)
# @status: done
class_name NormalGameStrategy
extends GameStrategy


# @c_ref: CNormalGameStrategy::CNormalGameStrategy
func _init() -> void:
	super._init()
	strategy_name = "Normal"


func evaluate_round_end(alive_teams: Array[int], remaining_ms: int) -> int:
	if alive_teams.size() <= 1:
		return 1 if alive_teams.size() == 1 else 2 # 1=win, 2=draw
	if remaining_ms <= 0:
		return 2
	return -1
