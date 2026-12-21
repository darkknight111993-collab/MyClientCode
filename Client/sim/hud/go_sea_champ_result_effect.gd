# @orig_class: CGOSeaChampResultEffect
# @c_ref: game_screen_matrix.md (CGOSeaChampResultEffect)
# @status: done
class_name GOSeaChampResultEffect
extends GameObject

var is_victory: bool = false


func trigger(p_victory: bool) -> void:
	is_victory = p_victory
	set_valid(true)
