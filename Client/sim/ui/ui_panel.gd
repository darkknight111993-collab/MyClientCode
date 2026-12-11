# @orig_class: CUIPanel
# @status: done
class_name UIPanel
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_PANEL
var background_key: String = ""
var clip_children: bool = false


func _init(p_bg_key: String = "") -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_PANEL
	background_key = p_bg_key
	clip_children = false
