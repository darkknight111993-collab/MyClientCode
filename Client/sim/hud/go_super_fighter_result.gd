# @orig_class: CGOSuperFighterResult
# @c_ref: game_screen_matrix.md (CGOSuperFighterResult)
# @status: done
class_name GOSuperFighterResult
extends GameObject

var winner_slot: int = -1


func show_winner(p_slot: int) -> void:
	winner_slot = p_slot
	set_valid(true)
