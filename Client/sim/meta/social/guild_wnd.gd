# @orig_class: CGuildWnd
# @c_ref: myinfo_dialog_matrix.md §2.7 (sub_83C00D)
# @status: done
class_name GuildWnd
extends UIDialog

const SPRITE_BACK_GUILD: String = "MyInfo/MP_Back_Guild"

var info_wnd: GuildInfoWnd = null
var user_list_wnd: GuildUserListWnd = null
var bbs_wnd: GuildBBSWnd = null
var admin_wnd: GuildAdminWnd = null
var active_tab: int = 0


# @orig_method: 0x0083C493 CGuildWnd::CGuildWnd
func _init() -> void:
	super._init()
	info_wnd = GuildInfoWnd.new()
	user_list_wnd = GuildUserListWnd.new()
	bbs_wnd = GuildBBSWnd.new()
	admin_wnd = GuildAdminWnd.new()
	active_tab = 0


func select_tab(tab_idx: int) -> void:
	active_tab = clampi(tab_idx, 0, 3)
