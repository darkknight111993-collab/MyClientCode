# @orig_class: CGOFollowCoinEffect
# @c_ref: game_screen_matrix.md (CGOFollowCoinEffect)
# @status: done
class_name GOFollowCoinEffect
extends GOCoinEffect

var target_slot: int = -1


func follow_slot(p_slot: int, p_origin: Vector2i, p_target: Vector2i) -> void:
	target_slot = p_slot
	start_parabola(p_origin, p_target, 1)
