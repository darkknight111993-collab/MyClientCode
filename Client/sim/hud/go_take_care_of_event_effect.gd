# @orig_class: CGOTakeCareOfEventEffect
# @c_ref: game_screen_matrix.md (CGOTakeCareOfEventEffect)
# @status: done
class_name GOTakeCareOfEventEffect
extends GameObject

var event_result: int = 0


func trigger(p_result: int) -> void:
	event_result = p_result
	set_valid(true)
