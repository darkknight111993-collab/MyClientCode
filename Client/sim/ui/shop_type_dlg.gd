# @orig_class: CShopTypeDlg
# @status: done
class_name ShopTypeDlg
extends UIDialog

var selected_shop_type: int = 0
var available_types: Array[int] = []


# @orig_method: 0x00636B7D CShopTypeDlg::CShopTypeDlg
func _init() -> void:
	super._init()
	selected_shop_type = 0
	available_types = []


# @orig_method: 0x00633F93 CShopTypeDlg::~CShopTypeDlg
func close() -> void:
	available_types.clear()
	super.close()


func select_type(shop_type: int) -> bool:
	if not available_types.is_empty() and not available_types.has(shop_type):
		return false
	selected_shop_type = shop_type
	return true
