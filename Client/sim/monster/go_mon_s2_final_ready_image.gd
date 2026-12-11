# @orig_class: CGOMonS2FinalReadyImage
# @status: done
class_name GOMonS2FinalReadyImage
extends GameObject

var remaining_ticks: int = 0


# @orig_method: 0x007DC7BB CGOMonS2FinalReadyImage::CGOMonS2FinalReadyImage
func _init() -> void:
	remaining_ticks = 0
	do_not_repeat_flag = 1
	set_draw_z_bias(1270)
	bind_template("MonsterSeason2/FinalReadyImage", -1, [])


# @orig_method: 0x007DC72E CGOMonS2FinalReadyImage::PlayFinalReady
func play_final_ready(duration_ticks: int = 50) -> void:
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
