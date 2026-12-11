# @orig_class: CGODust
# @status: done
class_name GODust
extends GameObject

var remaining_ticks: int = 12


# @orig_method: 0x005AB7BC CGODust::CGODust
func _init() -> void:
	remaining_ticks = 12
	do_not_repeat_flag = 1
	bind_template("Effect/Dust", -1, [])


# @orig_method: 0x005AB6E8 CGODust::SpawnDust
func spawn_dust(x: int, y: int, ttl_ticks: int = 12) -> void:
	remaining_ticks = maxi(ttl_ticks, 1)
	set_pos(x, y)
	sync_last_update_pos()
	set_valid(true)
	set_state_and_reset(1)


func step_dust() -> bool:
	if not is_valid:
		return false
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
