# @orig_class: CUILabel
# @status: done
class_name UILabel
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_LABEL
var text: String = ""
var font_id: int = 0
var color_argb: int = 0xFFFFFFFF
var align_mode: int = 0


func _init(p_text: String = "") -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_LABEL
	text = p_text


func set_text(value: String) -> void:
	text = value
