# @orig_class: CUITextBox
# @status: done
class_name UITextBox
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_TEXTBOX
var lines: Array[String] = []
var max_lines: int = 100
var scroll_line: int = 0


func _init(p_max_lines: int = 100) -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_TEXTBOX
	max_lines = maxi(p_max_lines, 1)
	lines = []
	scroll_line = 0


func append_line(line: String) -> void:
	lines.append(line)
	if lines.size() > max_lines:
		lines.pop_front()
	scroll_line = maxi(lines.size() - 1, 0)


func clear_lines() -> void:
	lines.clear()
	scroll_line = 0
