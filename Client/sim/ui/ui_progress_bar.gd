# @orig_class: CUIProgressBar
# @status: done
class_name UIProgressBar
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_PROGRESSBAR
var min_value: float = 0.0
var max_value: float = 100.0
var current_value: float = 0.0


func _init(p_min: float = 0.0, p_max: float = 100.0) -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_PROGRESSBAR
	min_value = p_min
	max_value = maxf(p_max, p_min)
	current_value = min_value


func set_value(value: float) -> void:
	current_value = clampf(value, min_value, max_value)


func get_ratio() -> float:
	var span: float = max_value - min_value
	if span <= 0.0:
		return 0.0
	return (current_value - min_value) / span
