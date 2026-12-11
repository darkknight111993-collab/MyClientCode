# @orig_class: CUITab
# @status: done
class_name UITab
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_TAB
var tab_titles: Array[String] = []
var active_tab_index: int = 0


func _init() -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_TAB
	tab_titles = []
	active_tab_index = 0


func add_tab(title: String) -> int:
	tab_titles.append(title)
	return tab_titles.size() - 1


func select_tab(index: int) -> bool:
	if index < 0 or index >= tab_titles.size():
		return false
	active_tab_index = index
	return true
