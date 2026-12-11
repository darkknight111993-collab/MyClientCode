# @orig_class: CGOSnowBallBigSnowEffect
# @status: done
class_name GOSnowBallBigSnowEffect
extends GameObject

var remaining_ticks: int = 24
var power_scale: int = 2


# @orig_method: 0x005757E8 CGOSnowBallBigSnowEffect::CGOSnowBallBigSnowEffect
func _init() -> void:
	remaining_ticks = 24
	power_scale = 2
	do_not_repeat_flag = 1
	bind_template("SnowBall/BigSnow", -1, [])


# @orig_method: 0x005763D7 CGOSnowBallBigSnowEffect::PlayAt
func play_at(x: int, y: int, ttl_ticks: int = 24) -> void:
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
