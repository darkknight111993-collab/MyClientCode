# @orig_class: CUICheckBox
# @status: done
class_name UICheckBox
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_CHECKBOX
var checked: bool = false
var enabled: bool = true
var caption: String = ""


func _init(p_caption: String = "", p_checked: bool = false) -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_CHECKBOX
	caption = p_caption
	checked = p_checked
	enabled = true


func toggle() -> bool:
	if not enabled:
		return checked
	checked = not checked
	return checked


func set_checked(flag: bool) -> void:
	checked = flag
