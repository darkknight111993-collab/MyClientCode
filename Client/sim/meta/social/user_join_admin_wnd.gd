# @orig_class: CUserJoinAdminWnd
# @c_ref: myinfo_dialog_matrix.md §2.7, §3 (pkt 366: ID=2000 sub=0 approval vs ID=2001 sub=1 reject)
# @status: done
class_name UserJoinAdminWnd
extends UIDialog

const PACKET_OP_JOIN_DECISION: int = 366

# Resolved 1:1 pkt 366 button order & sprites (myinfo_dialog_matrix.md §2.7, §3)
const BTN_ID_APPROVAL: int = 2000
const BTN_ID_REJECT: int = 2001
const SUB_OP_APPROVAL: int = 0
const SUB_OP_REJECT: int = 1
const POS_BTN_APPROVAL: Vector2i = Vector2i(476, 415)
const POS_BTN_REJECT: Vector2i = Vector2i(518, 415)
const SPRITE_BTN_APPROVAL: String = "MyInfo/MP_BtGuildControl-approval" # 0x00C70468
const SPRITE_BTN_REJECT: String = "MyInfo/MP_BtGuildControl-reject"     # 0x00C70434
const SPRITE_BACK: String = "MyInfo/MP_Back_GuildControl-entry"
const SPRITE_BT_SCR_LEFT: String = "MyInfo/MP_BtScrLeft"
const SPRITE_BT_SCR_RIGHT: String = "MyInfo/MP_BtScrRight"
const SPRITE_BT_SCR_NUM_BACK: String = "MyInfo/MP_BtguildMBListScrNumBack"
const SPRITE_SCR_NUM: String = "MyInfo/MP_GuildScrNum"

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
	return {
		"opcode": PACKET_OP_JOIN_DECISION,
		"sub_op": SUB_OP_APPROVAL if approve else SUB_OP_REJECT,
		"button_id": BTN_ID_APPROVAL if approve else BTN_ID_REJECT,
		"sprite": SPRITE_BTN_APPROVAL if approve else SPRITE_BTN_REJECT,
		"user_id": user_id,
		"approve": approve,
	}
