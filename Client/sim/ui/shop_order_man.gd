# @orig_class: CShopOrderMan
# @status: done
class_name ShopOrderMan
extends RefCounted

var pending_orders: Array[ShopItemPurchase] = []
var completed_order_count: int = 0


# @orig_method: 0x007F13C8 CShopOrderMan::CShopOrderMan
func _init() -> void:
	pending_orders = []
	completed_order_count = 0


# @orig_method: 0x007F1423 CShopOrderMan::~CShopOrderMan
func dispose() -> void:
	pending_orders.clear()


func enqueue_order(order: ShopItemPurchase) -> void:
	if order != null:
		pending_orders.append(order)


func pop_next_order() -> ShopItemPurchase:
	if pending_orders.is_empty():
		return null
	completed_order_count += 1
	return pending_orders.pop_front()
