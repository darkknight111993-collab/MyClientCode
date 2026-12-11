# @orig_class: CMapSelectAIBattleStrategy
# @status: done
class_name MapSelectAIBattleStrategy
extends RefCounted

const ALLOWED_AI_MAPS: Array[String] = [
	"Village10",
	"Village01",
	"Village02",
	"Patrit01",
	"Pirate01",
	"Forest01",
]

var selected_map: String = "Village10"


# @orig_method: 0x0064D60B CMapSelectAIBattleStrategy::CMapSelectAIBattleStrategy
func _init() -> void:
	selected_map = ALLOWED_AI_MAPS[0]


# @orig_method: 0x0064D756 CMapSelectAIBattleStrategy::SelectMap
func select_map(candidate_map: String, tier: int = 1) -> String:
	if not candidate_map.is_empty() and ALLOWED_AI_MAPS.has(candidate_map):
		selected_map = candidate_map
		return selected_map
	var idx: int = clampi(tier - 1, 0, ALLOWED_AI_MAPS.size() - 1)
	selected_map = ALLOWED_AI_MAPS[idx]
	return selected_map


func is_map_allowed(map_name: String) -> bool:
	return ALLOWED_AI_MAPS.has(map_name)
