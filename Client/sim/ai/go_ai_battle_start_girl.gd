# @orig_class: CGOAIBattleStartGirl
# @status: done
class_name GOAIBattleStartGirl
extends GameObject

var intro_ticks_left: int = 0


# @orig_method: 0x005758E7 CGOAIBattleStartGirl::CGOAIBattleStartGirl
func _init() -> void:
	intro_ticks_left = 0
	do_not_repeat_flag = 1
	bind_template("AIBattle/StartGirl", -1, [])


# @orig_method: 0x00576618 CGOAIBattleStartGirl::PlayIntro
func play_intro(x: int, y: int, duration_ticks: int = 45) -> void:
	set_pos(x, y)
	sync_last_update_pos()
	intro_ticks_left = maxi(duration_ticks, 1)
	set_valid(true)
	set_state_and_reset(1)


func step_intro() -> bool:
	if not is_valid:
		return false
	step_anim()
	intro_ticks_left -= 1
	if intro_ticks_left <= 0:
		set_valid(false)
	return is_valid
