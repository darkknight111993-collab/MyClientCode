# @orig_class: CGODisplay
# @status: done
class_name GODisplay
extends GameObject

var label_text: String = ""
var numeric_value: int = 0
var display_ttl: int = 0
var persistent: bool = true


# @orig_method: 0x0073E8C2 CGODisplay::CGODisplay
func _init(p_label: String = "", p_persistent: bool = true) -> void:
	label_text = p_label
	numeric_value = 0
	display_ttl = 0
	persistent = p_persistent
	set_draw_z_bias(1000)
	set_valid(true)


# @orig_method: 0x0073E944 CGODisplay::SetValue
func set_value(p_value: int, p_label: String = "") -> void:
	numeric_value = p_value
	if not p_label.is_empty():
		label_text = p_label
	set_valid(true)


func step_display() -> bool:
	if not is_valid:
		return false
	step_anim()
	if not persistent and display_ttl > 0:
		display_ttl -= 1
		if display_ttl == 0:
			set_valid(false)
	return is_valid
