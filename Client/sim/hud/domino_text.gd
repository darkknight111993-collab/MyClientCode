# @orig_class: CDominoText
# @c_ref: game_screen_matrix.md (CDominoText)
# @status: done
class_name DominoText
extends GameObject

var text_value: String = ""
var reveal_index: int = 0


func set_text(p_text: String) -> void:
	text_value = p_text
	reveal_index = 0
	set_valid(not p_text.is_empty())
