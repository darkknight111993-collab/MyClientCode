# @orig_class: CUserJoinAdminWnd
# @c_ref: myinfo_dialog_matrix.md (CUserJoinAdminWnd, pkt 366 approval/reject button order Unknown)
# @status: done
class_name UserJoinAdminWnd
extends UIDialog

const PACKET_OP_JOIN_DECISION: int = 366
const UNKNOWN_PKT_366_BUTTON_ORDER: String = "UNKNOWN_APPROVAL_REJECT_ORDER_PKT_366"

var pending_applicants: Array[Dictionary] = []


# @c_ref: CUserJoinAdminWnd::CUserJoinAdminWnd
func _init() -> void:
	super._init()
	pending_applicants = []


func decide_applicant(user_id: int, approve: bool) -> Dictionary:
	for i in range(pending_applicants.size()):
		if int(pending_applicants[i].get("user_id", -1)) == user_id:
			pending_applicants.remove_at(i)
			break
	return {"opcode": PACKET_OP_JOIN_DECISION, "user_id": user_id, "approve": approve}
