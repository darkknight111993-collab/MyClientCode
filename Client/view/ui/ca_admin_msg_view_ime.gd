# @orig_class: CAdminMsgViewIME
# @c_ref: sub_A81090, sub_A8109B
# @port_phase: P2_UI_CORE
class_name CAAdminMsgViewIME
extends CAAdminMsgViewBase

# Direct port of CAdminMsgViewIME (ca_part2.c:482152-482189).
# Verified C behavior (sub_A8109B): centers ChatBalloon within (screen_w - 150)
# and renders with fixed font_id = 0.

const INPUT_BACKEND_KIND: String = "IME"
const IME_RIGHT_INSET: int = 150
const FIXED_FONT_ID: int = 0


# @c_ref: sub_A81090 (ca_part2.c:482152-482156)
func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO, p_size: Vector2 = Vector2.ZERO) -> void:
	super._init(p_id, p_pos, p_size)
	ime_right_inset = IME_RIGHT_INSET
