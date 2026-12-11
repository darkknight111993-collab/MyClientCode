# @orig_class: CLadderSeasonInfo
# @status: done
class_name LadderSeasonInfo
extends RefCounted

var season_id: int = 1
var season_title: String = "Season 1"
var active: bool = true
var min_matches_for_reward: int = 10


# @orig_method: 0x0098872F CLadderSeasonInfo::CLadderSeasonInfo
func _init(p_id: int = 1, p_title: String = "Season 1", p_active: bool = true) -> void:
	season_id = p_id
	season_title = p_title
	active = p_active
	min_matches_for_reward = 10


# @orig_method: 0x01582B2F CLadderSeasonInfo::IsEligibleForReward
func is_eligible_for_reward(info: LadderInfo) -> bool:
	if info == null:
		return false
	return (info.wins + info.losses + info.draws) >= min_matches_for_reward
