# @orig_class: CGOAIBattleHurrahBoy
# @status: done
class_name GOAIBattleHurrahBoy
extends GameObject

var anim_ticks_left: int = 0
var team_color: int = GameplayEnums.ETeamColor.TEAM_BLUE


# @orig_method: 0x005758B4 CGOAIBattleHurrahBoy::CGOAIBattleHurrahBoy
func _init() -> void:
	anim_ticks_left = 0
	team_color = GameplayEnums.ETeamColor.TEAM_BLUE
	do_not_repeat_flag = 1
	bind_template("AIBattle/HurrahBoy", -1, [])


# @orig_method: 0x005765BA CGOAIBattleHurrahBoy::StartHurrah
func start_hurrah(x: int, y: int, duration_ticks: int = 60) -> void:
	set_pos(x, y)
	sync_last_update_pos()
	anim_ticks_left = maxi(duration_ticks, 1)
	set_valid(true)
	set_state_and_reset(1)


func step_hurrah() -> bool:
	if not is_valid:
		return false
	step_anim()
	anim_ticks_left -= 1
	if anim_ticks_left <= 0:
		set_valid(false)
	return is_valid
