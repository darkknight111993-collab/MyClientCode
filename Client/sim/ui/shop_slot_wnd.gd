# @orig_class: CShopSlotWnd
# @status: done
class_name ShopSlotWnd
extends UIDialog

var slot_items: Array[ShopItemPurchase] = []
var selected_slot_index: int = -1
var current_page: int = 0
var slots_per_page: int = 8


# @orig_method: 0x007F6FBA CShopSlotWnd::CShopSlotWnd
func _init(p_slots_per_page: int = 8) -> void:
	super._init()
	slots_per_page = maxi(p_slots_per_page, 1)
	slot_items = []
	selected_slot_index = -1
	current_page = 0


# @orig_method: 0x007F6C9D CShopSlotWnd::~CShopSlotWnd
func close() -> void:
	slot_items.clear()
	selected_slot_index = -1
	super.close()


func set_slot_items(items: Array[ShopItemPurchase]) -> void:
	slot_items = items.duplicate()
	selected_slot_index = -1
	current_page = 0
