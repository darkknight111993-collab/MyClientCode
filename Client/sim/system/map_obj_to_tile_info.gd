# @orig_class: CMapObjToTileInfo
# @status: done
class_name MapObjToTileInfo
extends RefCounted

var mappings: Dictionary = {}


# @orig_method: 0x0097829D CMapObjToTileInfo::CMapObjToTileInfo
func _init() -> void:
	mappings = {}


# @orig_method: 0x00977D94 CMapObjToTileInfo::~CMapObjToTileInfo
func dispose() -> void:
	mappings.clear()


func set_mapping(obj_id: int, tile_type: int = MapEnums.ETileType.TILE_GROUND, flags: int = 0) -> void:
	mappings[obj_id] = {"tile_type": tile_type, "flags": flags}


func get_mapping(obj_id: int) -> Dictionary:
	return mappings.get(obj_id, {})
