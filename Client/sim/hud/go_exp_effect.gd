# @orig_class: CGOExpEffect
# @c_ref: game_screen_matrix.md (CGOExpEffect)
# @status: done
class_name GOExpEffect
extends GameObject

var exp_amount: int = 0
var remaining_ticks: int = 30


func play(amount: int, x: int, y: int) -> void:
	exp_amount = amount
	remaining_ticks = 30
	set_pos(x, y)
	set_valid(true)
