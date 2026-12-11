# @orig_class: CMapGroup
# @status: done
class_name MapGroup
extends RefCounted

var group_id: int = 0
var group_name: String = ""
var map_theme: int = MapEnums.EMapTheme.THEME_RANDOM
var map_ids: Array[int] = []


func _init(p_id: int = 0, p_name: String = "") -> void:
	group_id = p_id
	group_name = p_name
	map_ids = []


func add_map(map_id: int) -> void:
	if not map_ids.has(map_id):
		map_ids.append(map_id)


func contains_map(map_id: int) -> bool:
	return map_ids.has(map_id)
