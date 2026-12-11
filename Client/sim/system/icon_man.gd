# @orig_class: CIconMan
# @status: done
class_name IconMan
extends RefCounted

var icon_paths: Dictionary = {}


# @orig_method: 0x00889EEA CIconMan::CIconMan
func _init() -> void:
	icon_paths = {}


# @orig_method: 0x00889F16 CIconMan::~CIconMan
func dispose() -> void:
	icon_paths.clear()


func register_icon(icon_id: int, asset_path: String) -> void:
	icon_paths[icon_id] = asset_path


func get_icon_path(icon_id: int) -> String:
	return String(icon_paths.get(icon_id, ""))
