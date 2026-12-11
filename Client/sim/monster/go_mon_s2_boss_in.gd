# @orig_class: CGOMonS2BossIn
# @status: done
class_name GOMonS2BossIn
extends GameObject

var remaining_ticks: int = 0


# @orig_method: 0x007DC5B6 CGOMonS2BossIn::CGOMonS2BossIn
func _init() -> void:
	remaining_ticks = 0
	do_not_repeat_flag = 1
	set_draw_z_bias(1280)
	bind_template("MonsterSeason2/BossIn", -1, [])


# @orig_method: 0x007DC571 CGOMonS2BossIn::PlayBossIn
func play_boss_in(duration_ticks: int = 60) -> void:
	remaining_ticks = maxi(duration_ticks, 1)
	set_valid(true)
	set_state_and_reset(1)


func step_banner() -> bool:
	if not is_valid:
		return false
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
