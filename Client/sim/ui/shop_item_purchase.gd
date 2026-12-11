# @orig_class: CShopItemPurchase
# @status: done
class_name ShopItemPurchase
extends RefCounted

var shop_item_id: int = 0
var quantity: int = 1
var duration_days: int = 0
var unit_price: int = 0
var is_cash_item: bool = false
var recipient_name: String = ""


# @orig_method: 0x007EFD3E CShopItemPurchase::CShopItemPurchase
func _init(p_item_id: int = 0, p_price: int = 0, p_quantity: int = 1) -> void:
	shop_item_id = p_item_id
	unit_price = maxi(p_price, 0)
	quantity = maxi(p_quantity, 1)


# @orig_method: 0x007EFDAA CShopItemPurchase::~CShopItemPurchase
func dispose() -> void:
	quantity = 0
	recipient_name = ""


func get_total_price() -> int:
	return unit_price * maxi(quantity, 0)
