# @orig_class: CEtcAdminWnd
# @c_ref: myinfo_dialog_matrix.md (CEtcAdminWnd — guild miscellaneous admin settings)
# @status: done
class_name EtcAdminWnd
extends UIDialog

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
