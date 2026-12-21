# @orig_class: CCashInventoryDlg
# @c_ref: shop_charte_matrix.md, myinfo_dialog_matrix.md (CCashInventoryDlg)
# @status: done
class_name CashInventoryDlg
extends UIDialog

var cash_items: Array[UserItem] = []
var selected_sn: int = -1


# @c_ref: CCashInventoryDlg::CCashInventoryDlg
func _init() -> void:
	super._init()
	cash_items = []
	selected_sn = -1


func load_cash_items(items: Array[UserItem]) -> void:
	cash_items = items.duplicate()


func claim_item(sn: int) -> UserItem:
	for i in range(cash_items.size()):
		if cash_items[i] != null and cash_items[i].item_sn == sn:
			var it: UserItem = cash_items[i]
			cash_items.remove_at(i)
			return it
	return null
