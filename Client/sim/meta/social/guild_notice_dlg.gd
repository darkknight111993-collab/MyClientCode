# @orig_class: CGuildNoticeDlg
# @c_ref: myinfo_dialog_matrix.md §2.7, §3 (pkt 365: ID=4001 update, ID=4002 reload, ID=4003 del)
# @status: done
class_name GuildNoticeDlg
extends UIDialog

const PACKET_OP_GUILD_NOTICE: int = 365

# Resolved 1:1 pkt 365 button IDs & sprites (myinfo_dialog_matrix.md §2.7, §3)
const BTN_ID_REGISTER: int = 4001 # aButtonRegister
const BTN_ID_MODIFY: int = 4002   # aButtonModify (mode 2)
const BTN_ID_DELETE: int = 4003
const SPRITE_BTN_REGISTER: String = "MyInfo/MP_BtGuildnotice_update" # 0x00C70A04
const SPRITE_BTN_MODIFY: String = "MyInfo/MP_BtGuildnotice_reload"   # 0x00C709D4
const SPRITE_BTN_DELETE: String = "MyInfo/MP_BtGuildnotice_del"

var draft_notice: String = ""
var saved: bool = false


# @orig_method: 0x00837C2F CGuildNoticeDlg::CGuildNoticeDlg
func _init() -> void:
	super._init()
	draft_notice = ""
	saved = false


static func get_button_sprite(button_id: int) -> String:
	match button_id:
		BTN_ID_REGISTER:
			return SPRITE_BTN_REGISTER
		BTN_ID_MODIFY:
			return SPRITE_BTN_MODIFY
		BTN_ID_DELETE:
			return SPRITE_BTN_DELETE
		_:
			return ""


func save_notice(text: String, msg_mgr: GuildMessageManager) -> void:
	draft_notice = text.strip_edges()
	saved = true
	if msg_mgr != null:
		msg_mgr.set_notice(draft_notice)
	close()
