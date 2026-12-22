# @orig_class: CEtcAdminWnd
# @c_ref: myinfo_dialog_matrix.md (CEtcAdminWnd — guild miscellaneous admin settings)
# @status: done
class_name EtcAdminWnd
extends UIDialog

# Resolved UNK_03 (sub_40176C() == 0 in VN binary -> always uses MP_Back_GuildControl-etc)
const BTN_ID_OK: int = 4004
const BTN_ID_CHANGE: int = 4007
const BG_SPRITE_VN: String = "MyInfo/MP_Back_GuildControl-etc"
const BG_SPRITE_ALT_DEAD: String = "MyInfo/MP_Back_GuildControl-etc2"
const SPRITE_MP_IMG: String = "MyInfo/MP_Img"
const SPRITE_BT_OK: String = "MyInfo/MP_BtGuildControl-OK"
const SPRITE_BT_CHANGE: String = "MyInfo/MP_BtGChange"

var guild_intro: String = ""
var auto_accept_enabled: bool = false


# @c_ref: CEtcAdminWnd::CEtcAdminWnd
func _init() -> void:
	super._init()
	guild_intro = ""
	auto_accept_enabled = false


func apply_settings(p_intro: String, p_auto_accept: bool) -> void:
	guild_intro = p_intro
	auto_accept_enabled = p_auto_accept
