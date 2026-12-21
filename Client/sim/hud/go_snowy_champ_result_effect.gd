# @orig_class: CGOSnowyChampResultEffect
# @c_ref: game_screen_matrix.md (CGOSnowyChampResultEffect)
# @status: done
class_name GOSnowyChampResultEffect
extends GameObject

var is_victory: bool = false


func trigger(p_victory: bool) -> void:
	is_victory = p_victory
	set_valid(true)
