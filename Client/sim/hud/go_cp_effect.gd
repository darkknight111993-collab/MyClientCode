# @orig_class: CGOCpEffect
# @c_ref: game_screen_matrix.md (CGOCpEffect)
# @status: done
class_name GOCpEffect
extends GameObject

var cp_amount: int = 0
var remaining_ticks: int = 30


func play(amount: int, x: int, y: int) -> void:
	cp_amount = amount
	remaining_ticks = 30
	set_pos(x, y)
	set_valid(true)
