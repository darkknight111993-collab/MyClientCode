# @orig_class: ShopItem
# @status: done
class_name ShopItem
extends RefCounted

const CURRENCY_LUCCI: int = 0
const CURRENCY_CASH: int = 1

var shop_id: int = 0
var item_id: int = 0
var item_name: String = ""
var category: int = UserItem.CATEGORY_CONSUME
var equip_slot: int = UserItem.SLOT_NONE
var price: int = 0
var currency_type: int = CURRENCY_LUCCI
var duration_days: int = -1
var stack_count: int = 1
var is_new: bool = false
var is_hot: bool = false
var sale_percent: int = 0


# @orig_method: 0x00415081 ShopItem::ShopItem
func _init(
	p_shop_id: int = 0,
	p_item_id: int = 0,
	p_name: String = "",
	p_price: int = 100,
	p_category: int = UserItem.CATEGORY_CONSUME,
	p_currency: int = CURRENCY_LUCCI,
	p_slot: int = UserItem.SLOT_NONE,
	p_days: int = -1,
	p_stack: int = 1
) -> void:
	shop_id = p_shop_id
	item_id = p_item_id
	item_name = p_name
	price = maxi(p_price, 0)
	category = p_category
	currency_type = p_currency
	equip_slot = p_slot
	duration_days = p_days
	stack_count = maxi(p_stack, 1)
	is_new = false
	is_hot = false
	sale_percent = 0


func get_final_price() -> int:
	if sale_percent <= 0:
		return price
	var pct: int = clampi(sale_percent, 0, 90)
	return maxi(int(price * (100 - pct) / 100), 1)
