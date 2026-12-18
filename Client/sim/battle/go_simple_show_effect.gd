# @orig_class: CGOSimpleShowEffect
# @status: done
class_name GOSimpleShowEffect
extends GameObject

var effect_name: String = ""
var remaining_ticks: int = 16
var initial_ticks: int = 16


# @orig_method: 0x0058318C CGOSimpleShowEffect::CGOSimpleShowEffect
func _init(p_name: String = "") -> void:
	effect_name = p_name
	remaining_ticks = 16
	initial_ticks = 16
	do_not_repeat_flag = 1
	set_draw_z_bias(80)
	if not p_name.is_empty():
		bind_template(p_name, -1, [])


# @orig_method: 0x005831F4 CGOSimpleShowEffect::PlayAt
func play_at(x: int, y: int, p_name: String = "", ttl_ticks: int = 16, p_state: int = 0) -> void:
	if not p_name.is_empty():
		effect_name = p_name
		bind_template(p_name, -1, [])
	remaining_ticks = maxi(ttl_ticks, 1)
	initial_ticks = remaining_ticks
	set_pos(x, y)
	set_valid(true)
	sync_last_update_pos()
	set_state_and_reset(p_state)


func step_effect() -> bool:
	if not is_valid:
		return false
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
