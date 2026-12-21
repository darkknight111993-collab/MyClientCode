# @orig_class: CGOStartGlyph
# @status: done
class_name GOStartGlyph
extends GameObject

var remaining_ticks: int = 0


# @orig_method: 0x0058BF17 CGOStartGlyph::CGOStartGlyph
func _init() -> void:
	remaining_ticks = 0
	do_not_repeat_flag = 1
	set_draw_z_bias(1200)
	bind_template("Game/Start", -1, []) # @c_ref: fx/Game/Start (7 letter glyphs frames 0..6)


# @orig_method: 0x0058D084 CGOStartGlyph::PlayStart
func play_start(duration_ticks: int = 45) -> void:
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
