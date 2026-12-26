# @orig_class: CItemSelectDlg
# @status: done
class_name ItemSelectDlg
extends UIDialog

var candidate_items: Array[UserItem] = []
var chosen_index: int = -1


# @orig_method: 0x004C7EE3 CItemSelectDlg::CItemSelectDlg
# @c_ref: code_0077.c sub_4C7DF3 is ~CItemSelectDlg (dtor); dialog "Quest/Dlg_ItemSelect" ("Quest Dialog")
func _init() -> void:
	super._init()
	candidate_items = []
	chosen_index = -1


func open_choices(choices: Array[UserItem]) -> void:
	candidate_items = choices.duplicate()
	chosen_index = -1
	create({"modal": true}, true)


func select_choice(index: int) -> UserItem:
	if index < 0 or index >= candidate_items.size():
		return null
	chosen_index = index
	close()
	return candidate_items[index]
