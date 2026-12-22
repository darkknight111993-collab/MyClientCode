# @orig_class: CMyInfoWnd
# @status: done
class_name MyInfoWnd
extends UIDialog

# C++ control IDs (ca_part1.c:863139-863440)
const ID_BTN_CHANGE_PWD: int = 8000
const ID_CHK_SHOW_PROFILE: int = 8001
const ID_BTN_TAB_LADDER: int = 8008
const ID_BTN_TAB_WINNING: int = 8009
const ID_BTN_MON_RANK: int = 8010
const ID_BTN_BATTLE_RANK: int = 8011
const ID_EDIT_PROFILE_INTRO: int = 8012
const ID_EDIT_PROFILE_TITLE: int = 8013
const MAX_INTRO_CHARS: int = 90

# Canonical fx/MyInfo assets (myinfo_dialog_matrix.md §2.4: sub_817366, sub_8152AB)
const SPRITE_BACK_PROFILE_MY: String = "MyInfo/MP_BackProfile"
const SPRITE_BACK_PROFILE_USER: String = "MyInfo/UP_Back_InfoProfile"
const SPRITE_BACK_INFO_RECORD_MY: String = "MyInfo/MP_BackInfoRecord"
const SPRITE_BACK_INFO_RECORD_USER: String = "MyInfo/UP_Back_InfoRecord"
const SPRITE_BACK_LADDER_RECORD: String = "MyInfo/MP_BackLadderRecord"
const SPRITE_BACK_WINNING_RECORD: String = "MyInfo/MP_BackWinningRecord"
const SPRITE_BAR_SUB_TAP: String = "MyInfo/MP_BarSubTap"
const SPRITE_BT_CHANGE_PW: String = "MyInfo/MP_BtChangePW"
const SPRITE_BT_RANK: String = "MyInfo/MP_BtRank"
const SPRITE_UP_BT_DUAL_PLAY: String = "MyInfo/UP_BtDualPlay"
const SPRITE_UP_BT_REFRESH: String = "MyInfo/UP_BtRefresh"
const SPRITE_UP_BT_WHISPER: String = "MyInfo/UP_BtWhisper"
const SPRITE_UP_BT_ADD_FRIENDS: String = "MyInfo/UP_BtAddFriends"
const SPRITE_UP_BT_EXCHANGE: String = "MyInfo/UP_BtExchange"

var is_my_page: bool = true
var record_mode: int = ID_BTN_TAB_LADDER
var show_profile: bool = true
var intro_text: String = ""
var title_text: String = ""
var wins: int = 0
var draws: int = 0
var losses: int = 0
var level: int = 1
var cur_exp: int = 0
var req_exp: int = 200
var guild_name: String = ""
var couple_name: String = ""
var lucci_balance: int = 0
var cash_balance: int = 0
var ladder_rating: int = 0
var ladder_wins: int = 0
var ladder_losses: int = 0
var ladder_draws: int = 0
var mon_rank_text: String = "-"
var battle_rank_text: String = "-"


# @orig_method: 0x00817366 CMyInfoWnd::Create
# @c_ref: 0x00817366 [mode:base]
func _init(p_is_my_page: bool = true) -> void:
	super._init()
	is_my_page = p_is_my_page
	record_mode = ID_BTN_TAB_LADDER
	show_profile = true


# @c_ref: 0x00813E36 [mode:base]
func sync_from_context(ctx: AppContext) -> void:
	if ctx == null:
		return
	title_text = ctx.player_name
	guild_name = ctx.active_guild_name
	if ctx.user_dynamic_info != null:
		level = ctx.user_dynamic_info.level
		cur_exp = ctx.user_dynamic_info.exp
		req_exp = maxi(1, ctx.user_dynamic_info.get_required_exp_for_next_level())
		wins = ctx.user_dynamic_info.wins
		losses = ctx.user_dynamic_info.losses
		draws = ctx.user_dynamic_info.draws
		intro_text = ctx.user_dynamic_info.status_message
	if ctx.couple_mgr != null and ctx.couple_mgr.is_coupled():
		couple_name = ctx.couple_mgr.partner_name
	else:
		couple_name = ""
	if ctx.item_inventory != null:
		lucci_balance = ctx.item_inventory.lucci_balance
		cash_balance = ctx.item_inventory.cash_balance
	mon_rank_text = "-"
	battle_rank_text = "-"
	if ctx.ladder_man != null and ctx.ladder_man.my_ladder_info != null:
		var li: LadderInfo = ctx.ladder_man.my_ladder_info
		ladder_rating = li.rating
		ladder_wins = li.wins
		ladder_losses = li.losses
		ladder_draws = li.draws
		battle_rank_text = "%d" % li.rating if li.rating > 0 else "-"


func save_intro(text: String, ctx: AppContext = null) -> void:
	var trimmed: String = text.strip_edges()
	if trimmed.length() > MAX_INTRO_CHARS:
		trimmed = trimmed.substr(0, MAX_INTRO_CHARS)
	intro_text = trimmed
	if ctx != null and ctx.user_dynamic_info != null:
		ctx.user_dynamic_info.status_message = intro_text


# @orig_method: 0x0081746D CMyInfoWnd::OnCommand
# @c_ref: 0x0081746D [mode:base]
func on_ctrl_event(ctrl_id: int, event_code: int = SystemEnums.EWindowMessage.WM_COMMAND, payload: Variant = null) -> bool:
	active_control_id = ctrl_id
	last_event_id = event_code
	var _ignored: Variant = payload
	match ctrl_id:
		ID_BTN_TAB_LADDER:
			record_mode = ID_BTN_TAB_LADDER
			return true
		ID_BTN_TAB_WINNING:
			record_mode = ID_BTN_TAB_WINNING
			return true
		ID_CHK_SHOW_PROFILE:
			show_profile = not show_profile
			return true
		_:
			return false
