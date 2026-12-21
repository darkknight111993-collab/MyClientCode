# @orig_class: CGOStageStartGlyph
# @status: done
class_name GOStageStartGlyph
extends GameObject

var stage_number: int = 1
var remaining_ticks: int = 0


# @orig_method: 0x00580588 CGOStageStartGlyph::CGOStageStartGlyph
func _init() -> void:
	stage_number = 1
	remaining_ticks = 0
	do_not_repeat_flag = 1
	set_draw_z_bias(1220)
	bind_template("Game/Start", -1, []) # @c_ref: fx/Game/Start


# @orig_method: 0x00587178 CGOStageStartGlyph::PlayStageStart
func play_stage_start(p_stage: int, duration_ticks: int = 50) -> void:
	stage_number = maxi(p_stage, 1)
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
