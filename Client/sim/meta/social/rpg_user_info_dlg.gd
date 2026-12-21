# @orig_class: CRPGUserInfoDlg
# @c_ref: game_slot_matrix.md, myinfo_dialog_matrix.md (CRPGUserInfoDlg)
# @status: done
class_name RPGUserInfoDlg
extends RPGMyInfoDlg

var target_user_id: int = -1
var target_nickname: String = ""


# @c_ref: CRPGUserInfoDlg::CRPGUserInfoDlg
func _init(p_user_id: int = -1, p_nickname: String = "") -> void:
	super._init()
	target_user_id = p_user_id
	target_nickname = p_nickname
	if game_slot != null:
		game_slot.display_name = p_nickname
