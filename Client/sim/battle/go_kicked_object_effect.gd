# @orig_class: CGOKickedObjectEffect
# @status: done
class_name GOKickedObjectEffect
extends GameObject

var kick_dir: int = GOBomberBase.DIR_RIGHT
var remaining_ticks: int = 10


# @orig_method: 0x005811C3 CGOKickedObjectEffect::CGOKickedObjectEffect
func _init() -> void:
	kick_dir = GOBomberBase.DIR_RIGHT
	remaining_ticks = 10
	do_not_repeat_flag = 1
	set_draw_z_bias(45)
	bind_template("Effect/KickedObject", -1, [])


# @orig_method: 0x00581201 CGOKickedObjectEffect::TriggerKick
func trigger_kick(x: int, y: int, p_dir: int, ttl_ticks: int = 10) -> void:
	kick_dir = clampi(p_dir, 0, 3)
	remaining_ticks = maxi(ttl_ticks, 1)
	set_pos(x, y)
	sync_last_update_pos()
	set_valid(true)
	set_state_and_reset(kick_dir)


func step_effect() -> bool:
	if not is_valid:
		return false
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
