# @orig_class: CShopPresentDlg
# @status: done
class_name ShopPresentDlg
extends UIDialog

var gift_item_id: int = -1
var recipient_id: String = ""
var gift_message: String = ""
var confirmed: bool = false


# @orig_method: 0x0063599B CShopPresentDlg::CShopPresentDlg
func _init() -> void:
	super._init()
	gift_item_id = -1
	recipient_id = ""
	gift_message = ""
	confirmed = false


# @orig_method: 0x00633A6D CShopPresentDlg::~CShopPresentDlg
func close() -> void:
	confirmed = false
	super.close()


func submit_present(p_item_id: int, p_recipient: String, p_message: String = "") -> bool:
	if p_item_id <= 0 or p_recipient.strip_edges().is_empty():
		return false
	gift_item_id = p_item_id
	recipient_id = p_recipient.strip_edges()
	gift_message = p_message
	confirmed = true
	return true
