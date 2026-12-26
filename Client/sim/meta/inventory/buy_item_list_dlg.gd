# @orig_class: CBuyItemListDlg
# @status: done
class_name BuyItemListDlg
extends UIDialog

var cart_items: Array[ShopItem] = []
var total_lucci: int = 0
var total_cash: int = 0


# @orig_method: 0x004173F0 CBuyItemListDlg::CBuyItemListDlg
# @c_ref: code_0008.c sub_415DD4 is ~CBuyItemListDlg (dtor)
func _init() -> void:
	super._init()
	cart_items = []
	total_lucci = 0
	total_cash = 0


func add_to_cart(item: ShopItem) -> void:
	if item == null:
		return
	cart_items.append(item)
	_recalc_totals()


func _recalc_totals() -> void:
	total_lucci = 0
	total_cash = 0
	for it: ShopItem in cart_items:
		if it.currency_type == ShopItem.CURRENCY_LUCCI:
			total_lucci += it.get_final_price()
		else:
			total_cash += it.get_final_price()


func checkout(inventory: ItemInventoryNew) -> Array[UserItem]:
	var bought: Array[UserItem] = []
	if inventory == null or inventory.lucci_balance < total_lucci or inventory.cash_balance < total_cash:
		return bought
	for it: ShopItem in cart_items:
		var u: UserItem = inventory.purchase_shop_item(it)
		if u != null:
			bought.append(u)
	cart_items.clear()
	_recalc_totals()
	close()
	return bought
