# @orig_class: CProfileMgr
# @status: done
class_name ProfileMgr
extends RefCounted

var level: int = 1
var exp: int = 0
var wins: int = 0
var losses: int = 0
var draws: int = 0
var equipped_title_id: int = -1


# @orig_method: 0x009BDC36 CProfileMgr::CProfileMgr
func _init() -> void:
	level = 1
	exp = 0
	wins = 0
	losses = 0
	draws = 0
	equipped_title_id = -1


# @orig_method: 0x015B8036 CProfileMgr::AddExp
func add_exp(amount: int) -> int:
	exp += maxi(amount, 0)
	var levels_gained: int = 0
	while exp >= get_required_exp_for_next_level():
		exp -= get_required_exp_for_next_level()
		level += 1
		levels_gained += 1
	return levels_gained


func get_required_exp_for_next_level() -> int:
	return level * 200


func record_match_result(result: int) -> void:
	if result == GameplayEnums.EGameResult.RESULT_WIN:
		wins += 1
	elif result == GameplayEnums.EGameResult.RESULT_LOSE:
		losses += 1
	else:
		draws += 1
