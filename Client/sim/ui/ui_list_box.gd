# @orig_class: CUIListBox
# @status: done
class_name UIListBox
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_LISTBOX
var rows: Array[Variant] = []
var selected_index: int = -1
var scroll_offset: int = 0


func _init() -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_LISTBOX
	rows = []
	selected_index = -1
	scroll_offset = 0


func add_row(entry: Variant) -> int:
	rows.append(entry)
	return rows.size() - 1


func remove_row(index: int) -> void:
	if index < 0 or index >= rows.size():
		return
	rows.remove_at(index)
	if selected_index >= rows.size():
		selected_index = rows.size() - 1


func select_row(index: int) -> bool:
	if index < 0 or index >= rows.size():
		return false
	selected_index = index
	return true
