# @orig_class: CShopModifyDlg
# @status: done
class_name ShopModifyDlg
extends UIDialog

var target_item_id: int = -1
var custom_title: String = ""
var custom_price: int = 0
var confirmed: bool = false


# @orig_method: 0x0063D82D CShopModifyDlg::CShopModifyDlg
func _init() -> void:
	super._init()
	target_item_id = -1
	custom_title = ""
	custom_price = 0
	confirmed = false


# @orig_method: 0x0063D15D CShopModifyDlg::~CShopModifyDlg
func close() -> void:
	confirmed = false
	super.close()


func apply_modification(p_title: String, p_price: int) -> bool:
	if p_price < 0:
		return false
	custom_title = p_title.strip_edges()
	custom_price = p_price
	confirmed = true
	return true
