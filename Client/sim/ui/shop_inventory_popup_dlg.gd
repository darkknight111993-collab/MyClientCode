# @orig_class: CShopInventoryPopupDlg
# @status: done
class_name ShopInventoryPopupDlg
extends UIDialog

var target_item_id: int = -1
var available_actions: Array[String] = []
var selected_action: String = ""


# @orig_method: 0x00636534 CShopInventoryPopupDlg::CShopInventoryPopupDlg
func _init() -> void:
	super._init()
	target_item_id = -1
	available_actions = []
	selected_action = ""


# @orig_method: 0x00634F05 CShopInventoryPopupDlg::~CShopInventoryPopupDlg
func close() -> void:
	available_actions.clear()
	selected_action = ""
	super.close()


func open_for_item(item_id: int, actions: Array[String]) -> void:
	target_item_id = item_id
	available_actions = actions.duplicate()
	selected_action = ""
	is_open = true
	visible = true


func choose_action(action_name: String) -> bool:
	if not available_actions.has(action_name):
		return false
	selected_action = action_name
	return true
