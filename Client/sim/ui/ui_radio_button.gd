# @orig_class: CUIRadioButton
# @status: done
class_name UIRadioButton
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_RADIOBUTTON
var group_id: int = 0
var selected: bool = false
var label_text: String = ""


func _init(p_group_id: int = 0, p_label: String = "") -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_RADIOBUTTON
	group_id = p_group_id
	label_text = p_label
	selected = false


func select_in_group(group_buttons: Array[UIRadioButton]) -> void:
	for btn: UIRadioButton in group_buttons:
		if btn != null and btn.group_id == group_id:
			btn.selected = (btn == self)
	selected = true
