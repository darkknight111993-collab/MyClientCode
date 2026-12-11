# @orig_class: CLadderManager
# @status: done
class_name LadderManager
extends RefCounted

var current_season: LadderSeasonInfo = null
var entries_by_name: Dictionary = {} # player_name -> LadderInfo
var my_ladder_info: LadderInfo = null


# @orig_method: 0x009431C2 CLadderManager::CLadderManager
func _init() -> void:
	current_season = LadderSeasonInfo.new(1, "Season 1", true)
	entries_by_name = {}
	my_ladder_info = LadderInfo.new("Player1", 1000)
	entries_by_name[my_ladder_info.player_name] = my_ladder_info


# @orig_method: 0x0153D5C2 CLadderManager::RecordPlayerResult
func record_player_result(player_name: String, result: int, delta_rating: int = 25) -> LadderInfo:
	var info: LadderInfo = entries_by_name.get(player_name, null) as LadderInfo
	if info == null:
		info = LadderInfo.new(player_name, 1000)
		entries_by_name[player_name] = info
	info.record_match(result, delta_rating)
	if my_ladder_info != null and my_ladder_info.player_name == player_name:
		my_ladder_info = info
	return info


func get_leaderboard() -> Array[LadderInfo]:
	var arr: Array[LadderInfo] = []
	for v in entries_by_name.values():
		var info: LadderInfo = v as LadderInfo
		if info != null:
			arr.append(info)
	arr.sort_custom(func(a: LadderInfo, b: LadderInfo) -> bool: return a.rating > b.rating)
	return arr
