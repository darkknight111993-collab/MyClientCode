# @orig_class: CAdminMsgViewORG
# @c_ref: sub_A81143, sub_A81160
# @port_phase: P2_UI_CORE
class_name CAAdminMsgViewORG
extends CAAdminMsgViewBase

# Direct port of CAdminMsgViewORG (ca_part2.c:482190-482440).
# Verified C behavior (sub_A81160): centers ChatBalloon on full screen (inset = 0)
# and renders using caller-supplied font_id.

const INPUT_BACKEND_KIND: String = "ORG"
const IME_RIGHT_INSET: int = 0

var font_id: int = 0


# @c_ref: sub_A81143 (ca_part2.c:482190-482195)
func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO, p_size: Vector2 = Vector2.ZERO, p_font_id: int = 0) -> void:
	super._init(p_id, p_pos, p_size)
	ime_right_inset = IME_RIGHT_INSET
	font_id = p_font_id
