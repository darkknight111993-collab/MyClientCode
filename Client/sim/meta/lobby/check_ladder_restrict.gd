# @orig_class: CCheckLadderRestrict
# @status: done
class_name CheckLadderRestrict
extends RefCounted

var min_level_required: int = 5
var penalty_cooldown_sec: int = 0


# @orig_method: 0x00848E29 CCheckLadderRestrict::CCheckLadderRestrict
func _init(p_min_level: int = 5) -> void:
	min_level_required = maxi(p_min_level, 1)
	penalty_cooldown_sec = 0


func can_queue(player_level: int, season: LadderSeasonInfo) -> bool:
	if season != null and not season.active:
		return false
	if penalty_cooldown_sec > 0:
		return false
	return player_level >= min_level_required
