# @orig_class: CUISlider
# @status: done
class_name UISlider
extends UIDialog

var control_type: int = StageEnums.EUIControlType.UI_SLIDER
var min_value: float = 0.0
var max_value: float = 1.0
var step_size: float = 0.05
var value: float = 0.0


func _init(p_min: float = 0.0, p_max: float = 1.0, p_step: float = 0.05) -> void:
	super._init()
	control_type = StageEnums.EUIControlType.UI_SLIDER
	min_value = p_min
	max_value = maxf(p_max, p_min)
	step_size = maxf(p_step, 0.001)
	value = min_value


func set_slider_value(new_val: float) -> void:
	var clamped: float = clampf(new_val, min_value, max_value)
	var steps: float = round((clamped - min_value) / step_size)
	value = clampf(min_value + steps * step_size, min_value, max_value)
