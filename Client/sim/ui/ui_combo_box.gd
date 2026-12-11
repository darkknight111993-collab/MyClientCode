# @orig_class: CUIComboBox
# @status: done
class_name UIComboBox
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_COMBOBOX
var items: Array[String] = []
var selected_index: int = -1
var dropdown_open: bool = false


func _init() -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_COMBOBOX
	items = []
	selected_index = -1
	dropdown_open = false


func add_item(text: String) -> int:
	items.append(text)
	if selected_index == -1:
		selected_index = 0
	return items.size() - 1


func select_index(index: int) -> bool:
	if index < 0 or index >= items.size():
		return false
	selected_index = index
	dropdown_open = false
	return true


func get_selected_text() -> String:
	if selected_index < 0 or selected_index >= items.size():
		return ""
	return items[selected_index]
