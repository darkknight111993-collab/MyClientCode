# @orig_class: CRPGMapClientMan
# @status: done
class_name RPGMapClientMan
extends RefCounted

var default_theme: int = MapEnums.EMapTheme.THEME_RPG
var maps: Dictionary = {}
var active_map_id: int = -1


# @orig_method: 0x009C2294 CRPGMapClientMan::CRPGMapClientMan
func _init() -> void:
	maps = {}
	active_map_id = -1


# @orig_method: 0x009C2448 CRPGMapClientMan::~CRPGMapClientMan
func dispose() -> void:
	maps.clear()
	active_map_id = -1


func register_map(map_id: int, meta: Dictionary) -> void:
	maps[map_id] = meta.duplicate(true)


func enter_map(map_id: int) -> bool:
	if not maps.has(map_id):
		return false
	active_map_id = map_id
	return true
