# @orig_class: CGOStageChangeGlyph
# @status: done
class_name GOStageChangeGlyph
extends GameObject

var from_stage: int = 1
var to_stage: int = 2
var remaining_ticks: int = 0


# @orig_method: 0x00580482 CGOStageChangeGlyph::CGOStageChangeGlyph
func _init() -> void:
	from_stage = 1
	to_stage = 2
	remaining_ticks = 0
	do_not_repeat_flag = 1
	set_draw_z_bias(1220)
	bind_template("Game/StageChange", -1, []) # @c_ref: fx/Game/StageChange


# @orig_method: 0x005804D2 CGOStageChangeGlyph::PlayTransition
func play_transition(p_from: int, p_to: int, duration_ticks: int = 45) -> void:
	from_stage = maxi(p_from, 1)
	to_stage = maxi(p_to, 1)
	remaining_ticks = maxi(duration_ticks, 1)
	set_valid(true)
	set_state_and_reset(1)


func step_glyph() -> bool:
	if not is_valid:
		return false
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
