# @orig_class: CGOGameResultGoldFlag
# @c_ref: game_screen_matrix.md (CGOGameResultGoldFlag)
# @status: done
class_name GOGameResultGoldFlag
extends GameObject

var gold_flag_count: int = 0


func show_flags(count: int) -> void:
	gold_flag_count = maxi(0, count)
	set_valid(gold_flag_count > 0)
