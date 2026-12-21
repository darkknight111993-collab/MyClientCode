# @orig_class: CStartReadyBnbOlympicImage
# @c_ref: game_screen_matrix.md (CStartReadyBnbOlympicImage)
# @status: done
class_name StartReadyBnbOlympicImage
extends GameObject

var phase: int = 0 # 0=Ready, 1=Go


func trigger_phase(p_phase: int) -> void:
	phase = p_phase
	set_valid(true)
