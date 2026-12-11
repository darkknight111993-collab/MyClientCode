# @orig_class: CConfusedFightManager
# @status: done
class_name ConfusedFightManager
extends RefCounted

var season_id: int = 1
var ranking_entries: Array[Dictionary] = []


# @orig_method: 0x00480DD2 CConfusedFightManager::CConfusedFightManager
func _init() -> void:
	season_id = 1
	ranking_entries = []


# @orig_method: 0x00480E38 CConfusedFightManager::RecordRanking
func record_ranking(slot: int, nickname: String, points: int) -> void:
	for entry: Dictionary in ranking_entries:
		if int(entry["slot"]) == slot:
			entry["points"] = points
			_sort_rankings()
			return
	ranking_entries.append({"slot": slot, "nickname": nickname, "points": points})
	_sort_rankings()


func get_leader_slot() -> int:
	return int(ranking_entries[0]["slot"]) if not ranking_entries.is_empty() else -1


func _sort_rankings() -> void:
	ranking_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["points"]) > int(b["points"]))
