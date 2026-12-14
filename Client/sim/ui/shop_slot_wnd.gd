# @orig_class: CShopSlotWnd
# @status: done
class_name ShopSlotWnd
extends UIDialog

var slot_items: Array[ShopItemPurchase] = []
var selected_slot_index: int = -1
var current_page: int = 0
var slots_per_page: int = 10
var active_main_tab_id: int = 5000
var active_sub_tab_id: int = 5050
var currency_filter: int = -1 # -1 = All, 0 = Lucci, 1 = Cash
var coupon_mode_enabled: bool = false
var is_main_page: bool = true


# @orig_method: 0x007F6FBA CShopSlotWnd::CShopSlotWnd
func _init(p_slots_per_page: int = 10) -> void:
	super._init()
	slots_per_page = maxi(p_slots_per_page, 1)
	slot_items = []
	selected_slot_index = -1
	current_page = 0
	active_main_tab_id = 5000
	active_sub_tab_id = 5050
	currency_filter = -1
	coupon_mode_enabled = false
	is_main_page = true


# @orig_method: 0x007F6C9D CShopSlotWnd::~CShopSlotWnd
func close() -> void:
	slot_items.clear()
	selected_slot_index = -1
	super.close()


func set_slot_items(items: Array[ShopItemPurchase]) -> void:
	slot_items = items.duplicate()
	selected_slot_index = -1
	current_page = 0
