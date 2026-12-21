# @orig_class: CGOBeginnerGuide
# @c_ref: game_screen_matrix.md (CGOBeginnerGuide)
# @status: done
class_name GOBeginnerGuide
extends GameObject

var tip_index: int = 0
var visible: bool = false


func show_tip(p_tip_index: int) -> void:
	tip_index = p_tip_index
	visible = true
	set_valid(true)
