# @orig_class: CUserInfoDlg
# @c_ref: myinfo_dialog_matrix.md, game_slot_matrix.md (CUserInfoDlg)
# @status: done
class_name UserInfoDlg
extends UIDialog

var user: User = null
var game_slot: GameSlot = null


# @c_ref: CUserInfoDlg::CUserInfoDlg
func _init(p_user: User = null) -> void:
	super._init()
	user = p_user if p_user != null else User.new()
	game_slot = GameSlot.new(0)
	if user != null:
		game_slot.display_name = user.nickname
		game_slot.char_id = user.selected_char_id
