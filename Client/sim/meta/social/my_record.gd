# @orig_class: CMyRecord
# @c_ref: myinfo_dialog_matrix.md (CMyRecord — win/loss/draw stats)
# @status: done
class_name MyRecord
extends RefCounted

var wins: int = 0
var losses: int = 0
var draws: int = 0
var disconnect_count: int = 0
var ladder_point: int = 0


# @c_ref: CMyRecord::CMyRecord
func _init(p_wins: int = 0, p_losses: int = 0, p_draws: int = 0) -> void:
	wins = maxi(0, p_wins)
	losses = maxi(0, p_losses)
	draws = maxi(0, p_draws)
	disconnect_count = 0
	ladder_point = 0


func get_total_games() -> int:
	return wins + losses + draws


func get_win_rate_percent() -> float:
	var total: int = get_total_games()
	if total <= 0:
		return 0.0
	return (float(wins) * 100.0) / float(total)
