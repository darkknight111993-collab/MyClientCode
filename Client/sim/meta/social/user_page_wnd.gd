# @orig_class: CUserPageWnd
# @c_ref: myinfo_dialog_matrix.md (CUserPageWnd — viewing another player's profile)
# @status: done
class_name UserPageWnd
extends UIDialog

var target_user: User = null
var game_slot: GameSlot = null
var active_tab: int = 0


# @c_ref: CUserPageWnd::CUserPageWnd
func _init(p_user: User = null) -> void:
	super._init()
	target_user = p_user if p_user != null else User.new()
	game_slot = GameSlot.new(0)
	active_tab = 0


func bind_user(p_user: User) -> void:
	target_user = p_user
	if target_user != null:
		game_slot.display_name = target_user.nickname
		game_slot.char_id = target_user.selected_char_id
