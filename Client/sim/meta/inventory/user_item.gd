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
const CATEGORY_CARD: int = 5 # Thẻ / Premium / Privilege -> BAG_MISC (SUBTAB_PRESENT = 9)

var item_sn: int = 0
var item_id: int = 0
var item_name: String = ""
var category: int = CATEGORY_CONSUME
var equip_slot: int = SLOT_NONE
var quantity: int = 1
var remaining_days: int = -1 # -1 = permanent
var equipped: bool = false
var locked: bool = false
var item_type: int = 0
var item_char_id: int = -1
var item_num: int = 0
var item_state: int = ItemInfo.STATE_NORMAL
var remain_duration_hours: int = 0
var expire_year: int = ItemInfo.PERMANENT_YEAR_THRESHOLD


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
	item_state = ItemInfo.STATE_NORMAL
	remain_duration_hours = 24 * p_days if p_days > 0 else 0
	expire_year = ItemInfo.PERMANENT_YEAR_THRESHOLD if p_days < 0 else 2026


func is_expired() -> bool:
	return remaining_days == 0 and expire_year < ItemInfo.PERMANENT_YEAR_THRESHOLD


func is_permanent() -> bool:
	return remaining_days < 0 or expire_year >= ItemInfo.PERMANENT_YEAR_THRESHOLD


func is_market_locked() -> bool:
	return locked or item_state == ItemInfo.STATE_LOCKED_MARKET


func is_immutable() -> bool:
	return item_state == ItemInfo.STATE_IMMUTABLE


# @c_ref: sub_8B3070
func extend_days(days: int) -> void:
	if item_state == ItemInfo.STATE_IMMUTABLE:
		return
	if days <= 0:
		remaining_days = -1
		expire_year = ItemInfo.PERMANENT_YEAR_THRESHOLD
		remain_duration_hours += 24 * ItemInfo.PERMANENT_SENTINEL_DAYS
	else:
		if remaining_days >= 0:
			remaining_days += days
		remain_duration_hours += 24 * days


func consume(amount: int = 1) -> bool:
	if is_market_locked() or amount <= 0 or quantity < amount:
		return false
	quantity -= amount
	return true


func to_item_info() -> ItemInfo:
	var info := ItemInfo.new(
		item_id,
		item_type,
		item_char_id,
		equip_slot if equip_slot >= 0 else 0,
		item_num
	)
	info.item_count = maxi(quantity, 0)
	info.item_state = ItemInfo.STATE_LOCKED_MARKET if locked else item_state
	info.remain_duration_hours = remain_duration_hours
	info.expire_year = expire_year
	info.slot_index = equip_slot if (equipped and equip_slot >= 0) else UserInventoryMan.SLOT_UNEQUIPPED
	return info

