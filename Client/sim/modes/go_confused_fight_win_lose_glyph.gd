# @orig_class: CGOConfusedFightWinLoseGlyph
# @status: done
class_name GOConfusedFightWinLoseGlyph
extends GameObject

var result_code: int = -1
var remaining_ticks: int = 60


# @orig_method: 0x007DE53F CGOConfusedFightWinLoseGlyph::CGOConfusedFightWinLoseGlyph
func _init() -> void:
	result_code = -1
	remaining_ticks = 60
	do_not_repeat_flag = 1
	set_draw_z_bias(1250)
	bind_template("ConfusedFight/WinLoseGlyph", -1, [])


# @orig_method: 0x007DE4D7 CGOConfusedFightWinLoseGlyph::ShowResultGlyph
func show_result_glyph(p_result: int, ttl_ticks: int = 60) -> void:
	result_code = p_result
	remaining_ticks = maxi(ttl_ticks, 1)
	set_valid(true)
	set_state_and_reset(1 if p_result == GameplayEnums.EGameResult.RESULT_WIN else 2)


func step_glyph() -> bool:
	if not is_valid:
		return false
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
