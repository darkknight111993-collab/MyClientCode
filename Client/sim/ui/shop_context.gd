# @orig_class: CShopContext
# @status: done
class_name ShopContext
extends RefCounted

var cash_balance: int = 0
var lucci_balance: int = 0
var active_category: int = 0
var active_sub_category: int = 0
var preview_equipped_items: Dictionary = {}
var refresh_timer_ms: int = -1


# @orig_method: 0x00800D81 CShopContext::CShopContext
func _init() -> void:
	cash_balance = 0
	lucci_balance = 0
	active_category = 0
	active_sub_category = 0
	preview_equipped_items = {}
	refresh_timer_ms = -1


func set_balances(p_cash: int, p_lucci: int) -> void:
	cash_balance = maxi(p_cash, 0)
	lucci_balance = maxi(p_lucci, 0)


func can_afford(price: int, is_cash: bool = false) -> bool:
	if price < 0:
		return false
	return cash_balance >= price if is_cash else lucci_balance >= price
