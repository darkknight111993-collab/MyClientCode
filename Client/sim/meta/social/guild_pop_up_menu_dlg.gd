# @orig_class: CGuildPopUpMenuDlg
# @c_ref: myinfo_dialog_matrix.md (CGuildPopUpMenuDlg)
# @status: done
class_name GuildPopUpMenuDlg
extends UIDialog

const SPRITE_POPUP: String = "MyInfo/MP_GuildControl-Popup"

var target_member_id: int = -1
var menu_actions: Array[String] = []


# @c_ref: CGuildPopUpMenuDlg::CGuildPopUpMenuDlg
func _init() -> void:
	super._init()
	target_member_id = -1
	menu_actions = []


func open_for_member(member_id: int, viewer_rank: int) -> Array[String]:
	target_member_id = member_id
	menu_actions = ["view_info", "whisper"]
	if viewer_rank == 3: # Guild master / admin rank == 3
		menu_actions.append("promote")
		menu_actions.append("kick")
	open()
	return menu_actions
