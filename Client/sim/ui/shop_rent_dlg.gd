# @orig_class: CShopRentDlg
# @status: done
class_name ShopRentDlg
extends UIDialog

var rent_item_id: int = -1
var rent_days: int = 7
var rent_cost: int = 0
var confirmed: bool = false


# @orig_method: 0x00636ECC CShopRentDlg::CShopRentDlg
func _init() -> void:
	super._init()
	rent_item_id = -1
	rent_days = 7
	rent_cost = 0
	confirmed = false


# @orig_method: 0x0063521E CShopRentDlg::~CShopRentDlg
func close() -> void:
	confirmed = false
	super.close()


func confirm_rent(p_item_id: int, p_days: int, p_cost: int) -> bool:
	if p_item_id <= 0 or p_days <= 0 or p_cost < 0:
		return false
	rent_item_id = p_item_id
	rent_days = p_days
	rent_cost = p_cost
	confirmed = true
	return true
