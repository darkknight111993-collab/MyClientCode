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
	if ctx.profile_mgr != null:
		level = ctx.profile_mgr.level
		cur_exp = ctx.profile_mgr.exp
		req_exp = maxi(1, ctx.profile_mgr.get_required_exp_for_next_level())
		wins = ctx.profile_mgr.wins
		losses = ctx.profile_mgr.losses
		draws = ctx.profile_mgr.draws
		intro_text = ctx.profile_mgr.status_message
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
	if ctx != null and ctx.profile_mgr != null:
		ctx.profile_mgr.status_message = intro_text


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
