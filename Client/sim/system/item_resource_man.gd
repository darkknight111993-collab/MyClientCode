# @orig_class: CItemResourceMan
# @status: done
class_name ItemResourceMan
extends RefCounted

var resources_by_item: Dictionary = {}


# @orig_method: 0x0089F2D0 CItemResourceMan::CItemResourceMan
func _init() -> void:
	resources_by_item = {}


# @orig_method: 0x0089F0E0 CItemResourceMan::~CItemResourceMan
func dispose() -> void:
	resources_by_item.clear()


func bind_resource(item_id: int, sprite_key: String, icon_key: String = "") -> void:
	resources_by_item[item_id] = {"sprite": sprite_key, "icon": icon_key}


func get_resource(item_id: int) -> Dictionary:
	return resources_by_item.get(item_id, {})
