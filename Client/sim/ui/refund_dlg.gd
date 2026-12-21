# @orig_class: CRefundDlg
# @c_ref: shop_charte_matrix.md, myinfo_dialog_matrix.md §2.9, §3 (5 resolved KR Refund .rdata paths, missing_on_disk in VN)
# @status: done
class_name RefundDlg
extends UIDialog

# Resolved KR Refund .rdata paths from myinfo_dialog_matrix.md §2.9 & §3 (all missing_on_disk in VN build)
const SPRITE_DLG_ITEM_MOVE: String = "MyInfo/MP_DigItemMove"                     # a2 != 0
const SPRITE_DLG_SUBSCRIPTION_CANCEL: String = "MyInfo/MP_DigSubscription-cancel" # a2 == 0
const SPRITE_DLG_OUTBOX: String = "MyInfo/MP_DigOutbox"
const SPRITE_BT_ITEM_MOVE: String = "MyInfo/MP_BtItemMove"                       # ID=100 aPickup (19, 173)
const SPRITE_BT_SUBSCRIPTION_CANCEL: String = "MyInfo/MP_BtSubscription-cancel"  # ID=101 aRefund (125, 173)

const BTN_ID_PICKUP: int = 100
const BTN_ID_REFUND: int = 101
const POS_BTN_PICKUP: Vector2i = Vector2i(19, 173)
const POS_BTN_REFUND: Vector2i = Vector2i(125, 173)
const KR_REFUND_ASSETS_MISSING_ON_VN_DISK: bool = true

var target_item_sn: int = -1
var refund_amount: int = 0
var is_item_move_mode: bool = false
var confirmed: bool = false


# @c_ref: CRefundDlg::CRefundDlg
func _init(p_item_sn: int = -1, p_refund_amount: int = 0, p_item_move_mode: bool = false) -> void:
	super._init()
	target_item_sn = p_item_sn
	refund_amount = maxi(0, p_refund_amount)
	is_item_move_mode = p_item_move_mode
	confirmed = false


func get_dialog_sprite_path() -> String:
	return SPRITE_DLG_ITEM_MOVE if is_item_move_mode else SPRITE_DLG_SUBSCRIPTION_CANCEL


func confirm_refund() -> bool:
	if target_item_sn < 0:
		return false
	confirmed = true
	close()
	return true
