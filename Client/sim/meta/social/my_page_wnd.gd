# @orig_class: CMyPageWnd
# @status: done
class_name MyPageWnd
extends UIDialog

# C++ control IDs (ca_part2.c: sub_95AF99, sub_95A8EB, sub_959F13, sub_95863D, sub_95C229 area)
const ID_BTN_CLOSE: int = 4500
const ID_CHK_LEFT_1: int = 4501
const ID_CHK_LEFT_2: int = 4502
const ID_BTN_BUY_INVEN: int = 4503
const ID_BTN_SELECT_CHAR: int = 4504
const ID_BTN_NEXON_ID: int = 4505
const ID_EDIT_LEFT_1: int = 4507
const ID_EDIT_LEFT_2: int = 4508
const ID_BTN_GUILD_ACTION: int = 4509
const ID_BTN_SEARCH_INVEN: int = 4511
const ID_CHAR_SLOT_BASE: int = 4600
const ID_TAB_MAIN_BASE: int = 4700
const ID_SUBTAB_BASE: int = 4703
const ID_CHK_LADDER_SHOW: int = 4800
const ID_BTN_ITEM_CAT_BASE: int = 5100

const TAB_MY_INFO: int = 0
const TAB_MY_ITEM: int = 1
const TAB_MY_GUILD: int = 2

const SUBTAB_PROFILE: int = 3
const SUBTAB_COUPLE: int = 4
const SUBTAB_GUILD_SUMMARY: int = 5
const SUBTAB_LADDER: int = 6
const SUBTAB_WINNING: int = 7
const SUBTAB_TITLE: int = 8
const SUBTAB_PRESENT: int = 9
const SUBTAB_ITEM: int = 10
const SUBTAB_CHARA: int = 11
const SUBTAB_EMOTE: int = 12
const SUBTAB_SLOT: int = 13
const SUBTAB_GUILD_INFO: int = 14
const SUBTAB_GUILD_USERS: int = 15
const SUBTAB_GUILD_BBS: int = 16
const SUBTAB_GUILD_ADMIN: int = 17

# Sub-windows reused directly from existing Client/sim/ ports
var my_info_wnd: MyInfoWnd = null
var couple_wnd: CoupleWnd = null
var my_guild_wnd: MyGuildWnd = null
var ladder_wnd: SeasonLadderWnd = null
var title_wnd: TitleWnd = null
var item_wnd: ItemWnd = null
var inven_wnd: InventoryWndNew = null
var inven_strategy: InventoryWndStrategyMyInfo = null
var avatar_ctx: AvatarContextMyInfo = null

var active_main_tab: int = TAB_MY_INFO
var active_sub_tab: int = SUBTAB_PROFILE
var last_info_sub_tab: int = SUBTAB_PROFILE
var last_item_sub_tab: int = SUBTAB_ITEM
var last_guild_sub_tab: int = SUBTAB_GUILD_INFO
var has_guild: bool = false
var char_selector_open: bool = false
var selected_character_id: int = 0


# @orig_method: 0x0095B832 CMyPageWnd::CMyPageWnd
# @c_ref: 0x0095B832 [mode:base]
func _init() -> void:
	super._init()
	my_info_wnd = MyInfoWnd.new(true)
	couple_wnd = CoupleWnd.new()
	my_guild_wnd = MyGuildWnd.new()
	ladder_wnd = SeasonLadderWnd.new()
	title_wnd = TitleWnd.new()
	item_wnd = ItemWnd.new()
	inven_strategy = InventoryWndStrategyMyInfo.new()
	inven_wnd = InventoryWndNew.new(null, inven_strategy)
	avatar_ctx = AvatarContextMyInfo.new(0)


# @orig_method: 0x0095A8EB CMyPageWnd::GetMainTabStartX
# @c_ref: 0x0095A8EB [mode:base]
func get_main_tab_count() -> int:
	return 3 if has_guild else 2


func get_main_tab_start_x() -> float:
	return 562.0 - 84.0 * float(get_main_tab_count())


# @c_ref: 0x0095B832 [mode:base]
func sync_from_context(ctx: AppContext) -> void:
	if ctx == null:
		return
	has_guild = not ctx.active_guild_name.is_empty()
	selected_character_id = ctx.selected_character_id
	if avatar_ctx != null and avatar_ctx.preview_data != null:
		avatar_ctx.preview_data.char_id = selected_character_id
	my_info_wnd.sync_from_context(ctx)
	couple_wnd.sync_from_manager(ctx.couple_mgr)
	ladder_wnd.refresh_from_manager(ctx.ladder_man, ctx.player_name)
	if has_guild:
		my_guild_wnd.info_wnd.update_info(0, ctx.active_guild_name, 0, 0, "")
	if ctx.profile_mgr != null:
		title_wnd.equipped_title_id = ctx.profile_mgr.equipped_title_id
	if ctx.item_inventory != null:
		inven_wnd.inventory = ctx.item_inventory
		item_wnd.sync_from_inventory(ctx.item_inventory)


# @orig_method: 0x00957635 CMyPageWnd::ChangeTab
# @c_ref: 0x00957635 [mode:base]
func change_tab(tab_or_subtab_id: int) -> void:
	if tab_or_subtab_id < 0 or tab_or_subtab_id >= 18:
		return
	if tab_or_subtab_id == TAB_MY_INFO:
		active_main_tab = TAB_MY_INFO
		if last_info_sub_tab == SUBTAB_GUILD_SUMMARY and not has_guild:
			last_info_sub_tab = SUBTAB_PROFILE
		active_sub_tab = last_info_sub_tab
		return
	if tab_or_subtab_id == TAB_MY_ITEM:
		active_main_tab = TAB_MY_ITEM
		active_sub_tab = last_item_sub_tab
		return
	if tab_or_subtab_id == TAB_MY_GUILD:
		if not has_guild:
			change_tab(TAB_MY_INFO)
			return
		if last_guild_sub_tab == SUBTAB_GUILD_ADMIN and not my_guild_wnd.can_access_admin():
			last_guild_sub_tab = SUBTAB_GUILD_INFO
		active_main_tab = TAB_MY_GUILD
		active_sub_tab = last_guild_sub_tab
		my_guild_wnd.select_tab(clampi(active_sub_tab - SUBTAB_GUILD_INFO, 0, 3))
		return

	# Direct sub-tab id (3..17)
	active_sub_tab = tab_or_subtab_id
	if tab_or_subtab_id >= SUBTAB_PROFILE and tab_or_subtab_id <= SUBTAB_TITLE:
		active_main_tab = TAB_MY_INFO
		last_info_sub_tab = tab_or_subtab_id
	elif tab_or_subtab_id >= SUBTAB_PRESENT and tab_or_subtab_id <= SUBTAB_SLOT:
		active_main_tab = TAB_MY_ITEM
		last_item_sub_tab = tab_or_subtab_id
		item_wnd.active_tab = tab_or_subtab_id
	elif tab_or_subtab_id >= SUBTAB_GUILD_INFO and tab_or_subtab_id <= SUBTAB_GUILD_ADMIN:
		active_main_tab = TAB_MY_GUILD
		last_guild_sub_tab = tab_or_subtab_id
		my_guild_wnd.select_tab(clampi(tab_or_subtab_id - SUBTAB_GUILD_INFO, 0, 3))


# @orig_method: 0x00956202 CMyPageWnd::ToggleCharSelector
# @c_ref: 0x00956202 [mode:base]
func toggle_char_selector() -> bool:
	char_selector_open = not char_selector_open
	return char_selector_open


func get_visible_items_for_active_subtab(ctx: AppContext) -> Array[UserItem]:
	var out: Array[UserItem] = []
	if ctx == null or ctx.item_inventory == null:
		return out
	inven_wnd.inventory = ctx.item_inventory
	item_wnd.sync_from_inventory(ctx.item_inventory)
	item_wnd.active_tab = active_sub_tab
	if active_sub_tab == SUBTAB_CHARA:
		inven_wnd.select_bag(ItemBagMapper.BAG_AVATAR)
		for iv: InvenItemView in inven_wnd.item_views:
			if iv.bound_item != null:
				out.append(iv.bound_item)
	elif active_sub_tab == SUBTAB_EMOTE:
		inven_wnd.select_bag(ItemBagMapper.BAG_AVATAR)
		for iv: InvenItemView in inven_wnd.item_views:
			if iv.bound_item != null and iv.bound_item.equip_slot == CosmeticRegistry.SLOT_EMOTE:
				out.append(iv.bound_item)
	else:
		for bag_id: int in inven_strategy.allowed_bags:
			inven_wnd.select_bag(bag_id)
			for iv: InvenItemView in inven_wnd.item_views:
				if iv.bound_item != null:
					out.append(iv.bound_item)
	return out
