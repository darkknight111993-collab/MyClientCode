# @orig_class: CRPGItem
# @c_ref: ca_part1.c:538613
# @status: done
class_name RPGItem
extends RefCounted

var item_id: int = 0
var char_id: int = 0
var equip_slot: int = -1 # 0..7 in AccountState.rpg.characters[].equipped_items[8]
var item_count: int = 1
var upgrade_level: int = 0
var unknown_byte: int = 0 # account_schema.json unknown_byte
var unknown_u32_flag: int = 0 # account_schema.json unknown_u32_flag


func _init(p_item_id: int = 0, p_char_id: int = 0, p_slot: int = -1, p_count: int = 1) -> void:
	item_id = p_item_id
	char_id = p_char_id
	equip_slot = p_slot
	item_count = maxi(0, p_count)


func consume(amount: int = 1) -> bool:
	if amount <= 0 or item_count < amount:
		return false
	item_count -= amount
	return true
