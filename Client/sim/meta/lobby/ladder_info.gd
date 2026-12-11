# @orig_class: CLadderInfo
# @status: done
class_name LadderInfo
extends RefCounted

var player_name: String = ""
var rating: int = 1000
var wins: int = 0
var losses: int = 0
var draws: int = 0
var tier_id: int = 1


# @orig_method: 0x009B6006 CLadderInfo::CLadderInfo
func _init(p_name: String = "", p_rating: int = 1000) -> void:
	player_name = p_name
	rating = maxi(p_rating, 0)
	wins = 0
	losses = 0
	draws = 0
	tier_id = _compute_tier(rating)


# @orig_method: 0x015B0406 CLadderInfo::RecordMatch
func record_match(result: int, delta_rating: int = 25) -> void:
	if result == GameplayEnums.EGameResult.RESULT_WIN:
		wins += 1
		rating += maxi(delta_rating, 1)
	elif result == GameplayEnums.EGameResult.RESULT_LOSE:
		losses += 1
		rating = maxi(rating - maxi(delta_rating, 1), 0)
	else:
		draws += 1
	tier_id = _compute_tier(rating)


func get_win_rate() -> float:
	var total: int = wins + losses + draws
	return float(wins) / float(total) if total > 0 else 0.0


static func _compute_tier(r: int) -> int:
	if r >= 2200:
		return 5
	if r >= 1800:
		return 4
	if r >= 1400:
		return 3
	if r >= 1100:
		return 2
	return 1
