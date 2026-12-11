# @orig_class: CGOMonS2ReadyImage
# @status: done
class_name GOMonS2ReadyImage
extends GameObject

var wave_number: int = 1
var remaining_ticks: int = 0


# @orig_method: 0x007DC664 CGOMonS2ReadyImage::CGOMonS2ReadyImage
func _init() -> void:
	wave_number = 1
	remaining_ticks = 0
	do_not_repeat_flag = 1
	set_draw_z_bias(1260)
	bind_template("MonsterSeason2/ReadyImage", -1, [])


# @orig_method: 0x007DCA10 CGOMonS2ReadyImage::PlayReady
func play_ready(p_wave: int = 1, duration_ticks: int = 45) -> void:
	wave_number = maxi(p_wave, 1)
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
