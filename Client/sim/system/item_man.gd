# @orig_class: CItemMan
# @c_ref: code_0483.c sub_89DB3A (extends CGameStage sub_6E1585; 1000-slot array at this+14, stride 5 ints; allocates 12028B sub_89D49F + 65540B sub_8C2EA5)
# TODO_VERIFY: Godot inherits RefCounted and uses Dictionary compatibility stub instead of CGameStage layout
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
