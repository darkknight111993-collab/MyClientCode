# @orig_class: CGOAIBattleStartStalker
# @status: done
class_name GOAIBattleStartStalker
extends GameObject

var intro_ticks_left: int = 0
var stalker_variant: int = 0


# @orig_method: 0x0057594D CGOAIBattleStartStalker::CGOAIBattleStartStalker
func _init(p_variant: int = 0) -> void:
	intro_ticks_left = 0
	stalker_variant = p_variant
	do_not_repeat_flag = 1
	bind_template("AIBattle/StartStalker", -1, [])


# @orig_method: 0x005766D4 CGOAIBattleStartStalker::PlayIntro
func play_intro(x: int, y: int, duration_ticks: int = 50) -> void:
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
