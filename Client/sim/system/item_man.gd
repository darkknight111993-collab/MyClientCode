# @orig_class: CItemMan
# @status: done
class_name ItemMan
extends RefCounted

var object_category: int = AssetEnums.EObjectCategory.OBJ_ITEM
var items_by_id: Dictionary = {}
var categories: Dictionary = {}


# @orig_method: 0x0089DB3A CItemMan::CItemMan
func _init() -> void:
	items_by_id = {}
	categories = {}


# @orig_method: 0x0089D95B CItemMan::~CItemMan
func dispose() -> void:
	items_by_id.clear()
	categories.clear()


func register_item(item_id: int, data: Dictionary) -> void:
	items_by_id[item_id] = data.duplicate(true)
	var cat: int = int(data.get("category", 0))
	if not categories.has(cat):
		categories[cat] = []
	var bucket: Array = categories[cat]
	if not bucket.has(item_id):
		bucket.append(item_id)


func get_item(item_id: int) -> Dictionary:
	return items_by_id.get(item_id, {})


func has_item(item_id: int) -> bool:
	return items_by_id.has(item_id)


func get_item_count() -> int:
	return items_by_id.size()
