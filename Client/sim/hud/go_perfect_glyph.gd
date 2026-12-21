# @orig_class: CGOPerfectGlyph
# @status: done
class_name GOPerfectGlyph
extends GameObject

var remaining_ticks: int = 0


# @orig_method: 0x0057E9A5 CGOPerfectGlyph::CGOPerfectGlyph
func _init() -> void:
	remaining_ticks = 0
	do_not_repeat_flag = 1
	set_draw_z_bias(1250)
	bind_template("Game/Perfect", -1, []) # @c_ref: fx/Game/Perfect


# @orig_method: 0x005854EE CGOPerfectGlyph::PlayPerfect
func play_perfect(duration_ticks: int = 75) -> void:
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
