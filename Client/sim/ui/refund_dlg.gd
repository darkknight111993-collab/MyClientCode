# @orig_class: CRefundDlg
# @c_ref: shop_charte_matrix.md, myinfo_dialog_matrix.md (CRefundDlg)
# @status: done
class_name RefundDlg
extends UIDialog

var target_item_sn: int = -1
var refund_amount: int = 0
var confirmed: bool = false


# @c_ref: CRefundDlg::CRefundDlg
func _init(p_item_sn: int = -1, p_refund_amount: int = 0) -> void:
	super._init()
	target_item_sn = p_item_sn
	refund_amount = maxi(0, p_refund_amount)
	confirmed = false


func confirm_refund() -> bool:
	if target_item_sn < 0:
		return false
	confirmed = true
	close()
	return true
