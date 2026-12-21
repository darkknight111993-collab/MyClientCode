# @orig_class: CGOComboGlyphEffect
# @status: done
class_name GOComboGlyphEffect
extends GameObject

var combo_count: int = 0
var remaining_ticks: int = 0


# @orig_method: 0x007A6B75 CGOComboGlyphEffect::CGOComboGlyphEffect
func _init() -> void:
	combo_count = 0
	remaining_ticks = 0
	do_not_repeat_flag = 1
	set_draw_z_bias(1180)
	bind_template("Game/Wriggle_ImageCombo2", -1, []) # @c_ref: fx/Game/Wriggle_ImageCombo2


func trigger_combo(p_combo: int, duration_ticks: int = 50) -> void:
	combo_count = maxi(p_combo, 1)
	remaining_ticks = maxi(duration_ticks, 1)
	set_valid(true)
	set_state_and_reset(1)


func step_effect() -> bool:
	if not is_valid:
		return false
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
