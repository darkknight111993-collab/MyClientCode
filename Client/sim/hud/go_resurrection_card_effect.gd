# @orig_class: CGOResurrectionCardEffect
# @c_ref: game_screen_matrix.md (CGOResurrectionCardEffect, game_unknown_17 aItemDarkherore)
# @status: done
class_name GOResurrectionCardEffect
extends GameObject

const UNKNOWN_DARKHERO_KEY: String = "game_unknown_17_aItemDarkherore"

var target_slot: int = -1
var remaining_ticks: int = 45


func trigger(p_slot: int, x: int, y: int) -> void:
	target_slot = p_slot
	remaining_ticks = 45
	set_pos(x, y)
	set_valid(true)
