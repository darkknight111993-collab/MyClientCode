# @orig_class: CUserAdminWnd
# @c_ref: myinfo_dialog_matrix.md (CUserAdminWnd, pkt 365 reload/update button order Unknown)
# @status: done
class_name UserAdminWnd
extends UIDialog

const PACKET_OP_MEMBER_ADMIN: int = 365
const UNKNOWN_PKT_365_BUTTON_ORDER: String = "UNKNOWN_RELOAD_UPDATE_ORDER_PKT_365"

var guild_members: Array[Dictionary] = []
var selected_member_id: int = -1


# @c_ref: CUserAdminWnd::CUserAdminWnd
func _init() -> void:
	super._init()
	guild_members = []
	selected_member_id = -1


func build_admin_packet(action_code: int, target_user_id: int) -> Dictionary:
	return {"opcode": PACKET_OP_MEMBER_ADMIN, "action": action_code, "target_user_id": target_user_id}
