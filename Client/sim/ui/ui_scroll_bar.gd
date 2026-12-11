# @orig_class: CUIScrollBar
# @status: done
class_name UIScrollBar
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_SCROLLBAR
var min_pos: int = 0
var max_pos: int = 100
var current_pos: int = 0
var page_size: int = 10


func _init(p_min: int = 0, p_max: int = 100, p_page: int = 10) -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_SCROLLBAR
	min_pos = p_min
	max_pos = maxi(p_max, p_min)
	page_size = maxi(p_page, 1)
	current_pos = min_pos


func scroll_by(delta: int) -> int:
	current_pos = clampi(current_pos + delta, min_pos, max_pos)
	return current_pos


func set_scroll_pos(pos: int) -> void:
	current_pos = clampi(pos, min_pos, max_pos)
