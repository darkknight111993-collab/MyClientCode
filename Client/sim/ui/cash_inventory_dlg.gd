# @orig_class: CCashInventoryDlg
# @c_ref: shop_charte_matrix.md, myinfo_dialog_matrix.md §2.9, §3 (MP_DigOutbox + RefundDlg KR assets)
# @status: done
class_name CashInventoryDlg
extends UIDialog

const SPRITE_DLG_OUTBOX: String = RefundDlg.SPRITE_DLG_OUTBOX # "MyInfo/MP_DigOutbox" (missing_on_disk in VN)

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


func open_refund_dialog(item_sn: int, refund_amount: int, is_item_move: bool = false) -> RefundDlg:
	return RefundDlg.new(item_sn, refund_amount, is_item_move)
