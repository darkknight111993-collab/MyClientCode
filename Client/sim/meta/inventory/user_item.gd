# @orig_class: UserItem
# @status: done
class_name UserItem
extends RefCounted

const SLOT_NONE: int = -1
const CATEGORY_CONSUME: int = 0
const CATEGORY_AVATAR: int = 1
const CATEGORY_PET: int = 2
const CATEGORY_EQUIP: int = 3
const CATEGORY_DECO: int = 4

var item_sn: int = 0
var item_id: int = 0
var item_name: String = ""
var category: int = CATEGORY_CONSUME
var equip_slot: int = SLOT_NONE
var quantity: int = 1
var remaining_days: int = -1 # -1 = permanent
var equipped: bool = false
var locked: bool = false


# @orig_method: 0x0069B94C UserItem::UserItem
func _init(
	p_sn: int = 0,
	p_item_id: int = 0,
	p_name: String = "",
	p_category: int = CATEGORY_CONSUME,
	p_qty: int = 1,
	p_slot: int = SLOT_NONE,
	p_days: int = -1
) -> void:
	item_sn = p_sn
	item_id = p_item_id
	item_name = p_name
	category = p_category
	quantity = maxi(p_qty, 0)
	equip_slot = p_slot
	remaining_days = p_days
	equipped = false
	locked = false


func is_expired() -> bool:
	return remaining_days == 0


func is_permanent() -> bool:
	return remaining_days < 0


func consume(amount: int = 1) -> bool:
	if locked or amount <= 0 or quantity < amount:
		return false
	quantity -= amount
	return true
