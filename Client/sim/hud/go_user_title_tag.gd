# @orig_class: CGOUserTitleTag
# @status: done
class_name GOUserTitleTag
extends GameObject

var title_id: int = 0
var title_text: String = ""


# @orig_method: 0x004AFCEC CGOUserTitleTag::CGOUserTitleTag
func _init(p_title_id: int = 0, p_text: String = "") -> void:
	title_id = p_title_id
	title_text = p_text
	set_draw_z_bias(920)
	set_valid(not p_text.is_empty())


# @orig_method: 0x004AFD71 CGOUserTitleTag::FollowPos
func follow_pos(x: int, y: int) -> void:
	set_pos(x, y - 76)
	set_valid(not title_text.is_empty())
