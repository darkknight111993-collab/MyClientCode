# @orig_class: CUserAdminWnd
# @c_ref: myinfo_dialog_matrix.md §2.7, §3 (pkt 365 guild notice/admin buttons resolved 1:1)
# @status: done
class_name UserAdminWnd
extends UIDialog

const PACKET_OP_MEMBER_ADMIN: int = 365

# Resolved pkt 365 button IDs & sprites (myinfo_dialog_matrix.md §2.7, §3)
const BTN_ID_REGISTER: int = GuildNoticeDlg.BTN_ID_REGISTER # 4001 -> MP_BtGuildnotice_update
const BTN_ID_MODIFY: int = GuildNoticeDlg.BTN_ID_MODIFY     # 4002 -> MP_BtGuildnotice_reload (mode 2)
const BTN_ID_DELETE: int = GuildNoticeDlg.BTN_ID_DELETE     # 4003 -> MP_BtGuildnotice_del
const SPRITE_BACK: String = "MyInfo/MP_Back_GuildControl-Member"
const SPRITE_BAR_MEMBER: String = "MyInfo/MP_BarGuildMB"
const SPRITE_BT_SCR_LEFT: String = "MyInfo/MP_BtScrLeft"
const SPRITE_BT_SCR_RIGHT: String = "MyInfo/MP_BtScrRight"
const SPRITE_BT_SCR_NUM_BACK: String = "MyInfo/MP_BtguildMBListScrNumBack"
const SPRITE_SCR_NUM: String = "MyInfo/MP_GuildScrNum"

var guild_members: Array[Dictionary] = []
var selected_member_id: int = -1


# @c_ref: CUserAdminWnd::CUserAdminWnd
func _init() -> void:
	super._init()
	guild_members = []
	selected_member_id = -1


func build_admin_packet(action_code: int, target_user_id: int) -> Dictionary:
	return {"opcode": PACKET_OP_MEMBER_ADMIN, "action": action_code, "target_user_id": target_user_id}
