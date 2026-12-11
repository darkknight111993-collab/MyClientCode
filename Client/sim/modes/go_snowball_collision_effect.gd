# @orig_class: CGOSnowBallCollisionEffect
# @status: done
class_name GOSnowBallCollisionEffect
extends GameObject

var remaining_ticks: int = 12


# @orig_method: 0x007D204A CGOSnowBallCollisionEffect::CGOSnowBallCollisionEffect
func _init() -> void:
	remaining_ticks = 12
	do_not_repeat_flag = 1
	bind_template("SnowBall/Collision", -1, [])


func burst_at(x: int, y: int, ttl_ticks: int = 12) -> void:
	set_pos(x, y)
	sync_last_update_pos()
	remaining_ticks = maxi(ttl_ticks, 1)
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
