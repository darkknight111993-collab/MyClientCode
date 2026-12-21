# @orig_class: CGOKillGlyphEffect
# @status: done
class_name GOKillGlyphEffect
extends GameObject

var killer_slot: int = -1
var remaining_ticks: int = 0


# @orig_method: 0x007A6AE6 CGOKillGlyphEffect::CGOKillGlyphEffect
func _init() -> void:
	killer_slot = -1
	remaining_ticks = 0
	do_not_repeat_flag = 1
	set_draw_z_bias(1180)
	bind_template("Game/Kill_Image0", -1, []) # @c_ref: fx/Game/Kill_Image*


func trigger_kill(p_killer_slot: int, duration_ticks: int = 45) -> void:
	killer_slot = p_killer_slot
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
