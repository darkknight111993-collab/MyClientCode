# @orig_class: CUserPageWnd
# @c_ref: myinfo_dialog_matrix.md §2.2 (sub_9619D8, sub_961B37)
# @status: done
class_name UserPageWnd
extends UIDialog

const BTN_ID_CLOSE: int = 4500
const BTN_ID_GM_KICK: int = 6000
const BTN_ID_GM_RESTRICT: int = 6001
const SPRITE_STAGE: String = "MyInfo/UP_Stage"
const SPRITE_TABBAR_MYINFO: String = "MyInfo/MP_TabBarMyInfo"
const SPRITE_BT_EXIT: String = "MyInfo/MP_BtExit"
const SPRITE_BAR_MYINFO: String = "MyInfo/MP_BarMyInfo"
const SPRITE_BT_KICK_OFF: String = "MyInfo/Up_BtKickOff"
const SPRITE_BT_USER_RESTRICT: String = "MyInfo/UP_BtUserRestrict"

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
		game_slot.char_id = target_user.active_char_id
