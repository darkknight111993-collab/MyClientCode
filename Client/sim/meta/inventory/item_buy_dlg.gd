# @orig_class: CItemBuyDlg
# @c_ref: sub_5E5CB0 multiple inheritance: CObject (sub_A67870, +0) + CShopItemPurchase (sub_7EFDAA, +8); Godot keeps UIDialog
# @status: done
class_name ItemBuyDlg
extends UIDialog

var target_shop_item: ShopItem = null
var quantity_multiplier: int = 1
var confirmed: bool = false
var last_error: String = ""


# @orig_method: 0x005E5CB0 CItemBuyDlg::CItemBuyDlg
func _init() -> void:
	super._init()
	target_shop_item = null
	quantity_multiplier = 1
	confirmed = false
	last_error = ""


func open_for_item(item: ShopItem, qty_mult: int = 1) -> void:
	target_shop_item = item
	quantity_multiplier = maxi(qty_mult, 1)
	confirmed = false
	last_error = ""
	create({"modal": true}, true)


func confirm_purchase(inventory: ItemInventoryNew) -> UserItem:
	if target_shop_item == null or inventory == null:
		last_error = "INVALID_ITEM"
		return null
	var bought: UserItem = null
	for _i in range(quantity_multiplier):
		bought = inventory.purchase_shop_item(target_shop_item)
		if bought == null:
			last_error = "INSUFFICIENT_FUNDS"
			return null
	confirmed = true
	close()
	return bought
