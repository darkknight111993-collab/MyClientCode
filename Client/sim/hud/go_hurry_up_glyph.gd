# @orig_class: CGOHurryUpGlyph
# @status: done
class_name GOHurryUpGlyph
extends GameObject

var remaining_ticks: int = 0


# @orig_method: 0x00580181 CGOHurryUpGlyph::CGOHurryUpGlyph
func _init() -> void:
	remaining_ticks = 0
	do_not_repeat_flag = 1
	set_draw_z_bias(1200)
	bind_template("Game/HurryUp", -1, []) # @c_ref: fx/Game/HurryUp


# @orig_method: 0x00586C2C CGOHurryUpGlyph::PlayHurryUp
func play_hurry_up(duration_ticks: int = 60) -> void:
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
