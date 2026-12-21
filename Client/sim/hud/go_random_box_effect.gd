# @orig_class: CGORandomBoxEffect
# @c_ref: game_screen_matrix.md (CGORandomBoxEffect)
# @status: done
class_name GORandomBoxEffect
extends GameObject

var rolled_item_id: int = -1
var remaining_ticks: int = 40


func trigger(item_id: int, x: int, y: int) -> void:
	rolled_item_id = item_id
	remaining_ticks = 40
	set_pos(x, y)
	set_valid(true)
