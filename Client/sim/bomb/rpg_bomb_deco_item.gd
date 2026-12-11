# @orig_class: CRPGBombDecoItem
# @status: done
class_name RPGBombDecoItem
extends RefCounted

const CATEGORY_BOMB_DECO: int = 14

var item_id: int = 0
var item_name: String = ""
var resource_key: String = ""
var extra_str: String = ""
var attr_a: int = 0
var attr_b: int = 0
var attr_c: int = 0
var tag_str: String = ""
var deco_id: int = 0


static func _s32(v: int) -> int:
	var x: int = v & 0xFFFFFFFF
	return x - 0x100000000 if x >= 0x80000000 else x


# @orig_method: 0x008C8A78 CRPGBombDecoItem::CRPGBombDecoItem
func _init(p_item_id: int = 0, p_deco_id: int = 0) -> void:
	item_id = _s32(p_item_id)
	item_name = ""
	resource_key = ""
	extra_str = ""
	attr_a = 0
	attr_b = 0
	attr_c = 0
	tag_str = ""
	deco_id = _s32(p_deco_id)


# @orig_method: 0x008CBEB1 CreateRPGBombDecoItem
static func create_if_bomb_deco(category: int, p_item_id: int, p_deco_id: int) -> RPGBombDecoItem:
	if category == CATEGORY_BOMB_DECO:
		return RPGBombDecoItem.new(p_item_id, p_deco_id)
	return null


# @orig_method: 0x008C8F2B CRPGBombDecoItem::GetName
func get_name() -> String:
	return item_name


# @orig_method: 0x008C8F5D CRPGBombDecoItem::GetResourceKey
func get_resource_key() -> String:
	return resource_key
