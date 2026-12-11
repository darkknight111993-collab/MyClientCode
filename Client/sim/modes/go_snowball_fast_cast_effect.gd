# @orig_class: CGOSnowBallFastCastEffect
# @status: done
class_name GOSnowBallFastCastEffect
extends GameObject

var remaining_ticks: int = 15


# @orig_method: 0x0057476C CGOSnowBallFastCastEffect::CGOSnowBallFastCastEffect
func _init() -> void:
	remaining_ticks = 15
	do_not_repeat_flag = 1
	bind_template("SnowBall/FastCast", -1, [])


# @orig_method: 0x005747AC CGOSnowBallFastCastEffect::TriggerCast
func trigger_cast(x: int, y: int, ttl_ticks: int = 15) -> void:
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
