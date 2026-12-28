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

# Canonical fx/MyInfo assets (myinfo_dialog_matrix.md §2.1: sub_95B832, sub_959D15, sub_955218, sub_956202, sub_95A8EB, sub_95AF99)
const SPRITE_STAGE: String = "MyInfo/MP_Stage"
const SPRITE_BAR_SEL_CHA: String = "MyInfo/MP_BarSelCha"
const SPRITE_TABBAR_MYITEM: String = "MyInfo/MP_TabBarMyItem"
const SPRITE_TABBAR_MYINFO: String = "MyInfo/MP_TabBarMyInfo"
const SPRITE_CHA_MEMO: String = "MyInfo/Cha_memo"
const SPRITE_SEL_ZERO: String = "MyInfo/Selzero"
const SPRITE_MP_IMG: String = "MyInfo/MP_Img"
const SPRITE_BT_SEL_CHA_DOWN: String = "MyInfo/MP_BtSelChaDown"
const SPRITE_BT_SEL_CHA_UP: String = "MyInfo/MP_BtSelChaUp"
const SPRITE_TAB_MYINFO: String = "MyInfo/MP_Tab_MyInfo-00"
const SPRITE_TAB_MYITEM: String = "MyInfo/MP_Tab_MyItem"
const SPRITE_TAB_MYITEM_2: String = "MyInfo/MP_Tab_MyItem_2"
const SPRITE_TAB_MYGUILD: String = "MyInfo/MP_Tab_Myguild"
const SPRITE_BT_EXIT: String = "MyInfo/MP_BtExit"
const SPRITE_BT_BUY_BAG: String = "MyInfo/MP_BtBuyBag"
const SPRITE_BT_SEARCH_ITEM: String = "MyInfo/MP_BtSearchItem"
const SPRITE_BT_NEXON_ID: String = "MyInfo/MP_BtNexonID"
const SPRITE_BAR_MYINFO: String = "MyInfo/MP_BarMyInfo"
const SPRITE_BAR_MYITEM: String = "MyInfo/MP_BarMyItem"
const SPRITE_BAR_MYGUILD: String = "MyInfo/MP_BarMyguild"
const SPRITE_BT_GUILD_SEARCH: String = "MyInfo/MP_TabBar-Guildsearch"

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
var my_page_chara_wnd: MyPageCharaWnd = null
var char_deco_wnd: CharDecoWnd = null
var emotion_wnd: EmotionWnd = null
var slot_deco_wnd: SlotDecoWnd = null
var user_page_wnd: UserPageWnd = null

var active_main_tab: int = TAB_MY_INFO
var active_sub_tab: int = SUBTAB_PROFILE
var last_info_sub_tab: int = SUBTAB_PROFILE
var last_item_sub_tab: int = SUBTAB_CHARA
var last_guild_sub_tab: int = SUBTAB_GUILD_INFO
var has_guild: bool = false
# @c_ref: sub_80B72B -> sub_89938B (partition clicked equip slot items to front)
var prioritized_equip_slot: int = -1
var prioritized_deco_layer: int = -1
var char_selector_open: bool = false
var selected_character_id: int = 0
var selected_item_category: int = 0
var ladder_show_enabled: bool = true
var item_search_query: String = ""
var item_page_index: int = 0
const ITEMS_PER_PAGE: int = 8
var left_opt_1: bool = false
var left_opt_2: bool = false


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
	my_page_chara_wnd = MyPageCharaWnd.new(avatar_ctx)
	char_deco_wnd = CharDecoWnd.new(avatar_ctx)
	emotion_wnd = EmotionWnd.new()
	slot_deco_wnd = SlotDecoWnd.new()
	user_page_wnd = UserPageWnd.new()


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
	ladder_show_enabled = ctx.ladder_show_enabled
	if avatar_ctx != null and avatar_ctx.preview_data != null:
		avatar_ctx.preview_data.char_id = selected_character_id
	my_info_wnd.sync_from_context(ctx)
	couple_wnd.sync_from_manager(ctx.couple_mgr)
	ladder_wnd.refresh_from_manager(ctx.ladder_man, ctx.player_name)
	if has_guild:
		my_guild_wnd.info_wnd.update_info(0, ctx.active_guild_name, 0, 0, "")
	if ctx.user_dynamic_info != null:
		title_wnd.equipped_title_id = ctx.user_dynamic_info.equipped_title_id
	if ctx.item_inventory != null:
		inven_wnd.inventory = ctx.item_inventory
		item_wnd.sync_from_inventory(ctx.item_inventory)
		if ctx.user_inventory_man != null:
			ctx.item_inventory.sync_to_legacy_manager(ctx.user_inventory_man, ctx.user_dynamic_info, ctx.emote_slots)
			if char_deco_wnd != null:
				char_deco_wnd.refresh_from_inventory(ctx.user_inventory_man, selected_character_id)
		if emotion_wnd != null:
			emotion_wnd.refresh_items(ctx.item_inventory.items, selected_character_id)
	if emotion_wnd != null:
		for ei in range(emotion_wnd.get_hotkey_slot_count()):
			var ed: Dictionary = ctx.get_emote_slot(ei)
			emotion_wnd.bind_hotkey(ei, int(ed.get("item_id", -1)) if int(ed.get("item_id", 0)) > 0 else -1)
	if slot_deco_wnd != null:
		slot_deco_wnd.set_ladder_visible(ladder_show_enabled)
	if user_page_wnd != null:
		user_page_wnd.target_user.nickname = ctx.player_name
		user_page_wnd.target_user.active_char_id = selected_character_id
		user_page_wnd.bind_user(user_page_wnd.target_user)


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
	if active_sub_tab != tab_or_subtab_id:
		prioritized_equip_slot = -1
		prioritized_deco_layer = -1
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


func set_ladder_show(ctx: AppContext, enabled: bool) -> void:
	ladder_show_enabled = enabled
	if ctx != null:
		ctx.ladder_show_enabled = enabled


# @c_ref: sub_95681B:L228586-L228612
func get_visible_items_for_active_subtab(ctx: AppContext) -> Array[UserItem]:
	var out: Array[UserItem] = []
	if ctx == null or ctx.item_inventory == null:
		return out
	selected_character_id = ctx.selected_character_id
	inven_wnd.inventory = ctx.item_inventory
	item_wnd.sync_from_inventory(ctx.item_inventory)
	item_wnd.active_tab = active_sub_tab
	var seen_sn: Dictionary = {}
	match active_sub_tab:
		SUBTAB_PRESENT:
			for it: UserItem in ctx.item_inventory.get_items_in_bag(ItemBagMapper.BAG_MISC):
				if it != null and not it.equipped and not seen_sn.has(it.item_sn):
					seen_sn[it.item_sn] = true
					out.append(it)
		SUBTAB_ITEM:
			# IDA sub_95681B (0x956af6): case 10 -> sub_89949F(inv, 2, -1) — ONLY in-match consumable items (BAG_CONSUME)
			# Stack identical consumable types (same resolved item_code) summing quantity for display.
			inven_wnd.select_bag(ItemBagMapper.BAG_CONSUME)
			var belt_codes: Dictionary = {}
			for b_ent: Dictionary in ctx.active_starter_belt:
				var bc: int = int(b_ent.get("item_code", 0))
				if bc > 0:
					belt_codes[bc] = true
			var stack_idx_by_key: Dictionary = {}
			for iv: InvenItemView in inven_wnd.item_views:
				var it: UserItem = iv.bound_item
				if it == null or seen_sn.has(it.item_sn):
					continue
				if it.category == UserItem.CATEGORY_CONSUME:
					seen_sn[it.item_sn] = true
					var ec: int = ctx.resolve_inventory_consumable_code(it)
					var skey: int = ec if ec > 0 else -it.item_id
					if stack_idx_by_key.has(skey):
						var existing: UserItem = out[int(stack_idx_by_key[skey])]
						existing.quantity += it.quantity
					else:
						var stacked := UserItem.new(it.item_sn, it.item_id, it.item_name, it.category, it.quantity, it.equip_slot, it.remaining_days)
						stacked.item_type = it.item_type
						stacked.item_state = it.item_state
						stacked.locked = it.locked
						stacked.equipped = (ec > 0 and belt_codes.has(ec))
						stack_idx_by_key[skey] = out.size()
						out.append(stacked)
		SUBTAB_CHARA:
			# Wearable cosmetics compatible with selected_character_id (CMyPageCharaWnd)
			for it: UserItem in ctx.item_inventory.items:
				if it == null or seen_sn.has(it.item_sn):
					continue
				if not CosmeticRegistry.is_chara_subtab_slot(it.equip_slot):
					continue
				var compat: Dictionary = CosmeticRegistry.can_char_equip_item(it.item_id, selected_character_id)
				if not bool(compat.get("ok", true)):
					continue
				seen_sn[it.item_sn] = true
				out.append(it)
		SUBTAB_EMOTE:
			# Owned Emote items (SLOT_EMOTE)
			for it: UserItem in ctx.item_inventory.items:
				if it == null or seen_sn.has(it.item_sn):
					continue
				if it.equip_slot == CosmeticRegistry.SLOT_EMOTE or it.item_id in CosmeticRegistry.EMOTE_DEFAULT_IDS:
					seen_sn[it.item_sn] = true
					out.append(it)
		SUBTAB_SLOT:
			# Slot decorators / frame / flag / ID deco (CSlotDecoWnd)
			for it: UserItem in ctx.item_inventory.items:
				if it == null or seen_sn.has(it.item_sn):
					continue
				if CosmeticRegistry.is_slot_deco_subtab_slot(it.equip_slot):
					seen_sn[it.item_sn] = true
					out.append(it)
		_:
			for bag_id: int in inven_strategy.allowed_bags:
				inven_wnd.select_bag(bag_id)
				for iv: InvenItemView in inven_wnd.item_views:
					if iv.bound_item != null and not seen_sn.has(iv.bound_item.item_sn):
						seen_sn[iv.bound_item.item_sn] = true
						out.append(iv.bound_item)

	var q: String = item_search_query.strip_edges().to_lower()
	if not q.is_empty():
		var filtered: Array[UserItem] = []
		for it_f: UserItem in out:
			var disp: String = ctx.resolve_item_display_name(it_f).to_lower()
			if q in disp or q in it_f.item_name.to_lower() or q in str(it_f.item_id):
				filtered.append(it_f)
		return filtered
	return out


# @c_ref: shop_myinfo_character_emote_matrix.md (SUBTAB_CHARA dims incompatible Luxury items to alpha=107; SUBTAB_EMOTE uses sub_970B60)
func get_visible_item_entries_with_alpha(ctx: AppContext) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	if ctx == null or ctx.item_inventory == null:
		return entries
	selected_character_id = ctx.selected_character_id
	var av_strategy: SlotViewerStrategyAvatar = SlotViewerStrategyAvatar.new()
	var em_strategy: SlotViewerStrategyEmotion = SlotViewerStrategyEmotion.new()
	var q: String = item_search_query.strip_edges().to_lower()
	var seen_sn: Dictionary = {}
	for it: UserItem in ctx.item_inventory.items:
		if it == null or seen_sn.has(it.item_sn):
			continue
		if not q.is_empty():
			var disp: String = ctx.resolve_item_display_name(it).to_lower()
			if not (q in disp or q in it.item_name.to_lower() or q in str(it.item_id)):
				continue
		if active_sub_tab == SUBTAB_CHARA and CosmeticRegistry.is_chara_subtab_slot(it.equip_slot):
			seen_sn[it.item_sn] = true
			var ev: Dictionary = av_strategy.evaluate_item(it, selected_character_id)
			var compat_reg: Dictionary = CosmeticRegistry.can_char_equip_item(it.item_id, selected_character_id)
			var master_ok: bool = true
			var master_ent: Dictionary = ctx.get_master_item_for_user_item(it)
			if not master_ent.is_empty():
				var cc: Variant = master_ent.get("character_compatible", null)
				if cc is Dictionary and bool((cc as Dictionary).get("is_restricted", false)):
					var req_cid: int = int((cc as Dictionary).get("required_char_id", -1))
					if req_cid >= 0:
						master_ok = GOAvatar.is_avatar_group_compatible(req_cid, selected_character_id)
			var is_compat: bool = bool(ev.get("compatible", true)) and bool(compat_reg.get("ok", true)) and master_ok
			var alpha_val: int = SlotViewerStrategyAvatar.ALPHA_COMPATIBLE if is_compat else SlotViewerStrategyAvatar.ALPHA_INCOMPATIBLE
			entries.append({"item": it, "alpha": alpha_val, "compatible": is_compat, "locked": bool(ev.get("locked", false))})
		elif active_sub_tab == SUBTAB_EMOTE and (it.equip_slot == CosmeticRegistry.SLOT_EMOTE or it.item_id in CosmeticRegistry.EMOTE_DEFAULT_IDS):
			seen_sn[it.item_sn] = true
			var ev2: Dictionary = em_strategy.evaluate_item(it, selected_character_id)
			var master_ok2: bool = true
			var master_ent2: Dictionary = ctx.get_master_item_for_user_item(it)
			if not master_ent2.is_empty():
				var cc2: Variant = master_ent2.get("character_compatible", null)
				if cc2 is Dictionary and bool((cc2 as Dictionary).get("is_restricted", false)):
					var req_cid2: int = int((cc2 as Dictionary).get("required_char_id", -1))
					if req_cid2 >= 0:
						master_ok2 = EmotionMan.remap_char_id_for_ui(req_cid2) == EmotionMan.remap_char_id_for_ui(selected_character_id)
			var is_compat2: bool = bool(ev2.get("compatible", true)) and master_ok2
			var alpha_val2: int = SlotViewerStrategyEmotion.ALPHA_COMPATIBLE if is_compat2 else SlotViewerStrategyEmotion.ALPHA_INCOMPATIBLE
			entries.append({"item": it, "alpha": alpha_val2, "compatible": is_compat2, "locked": bool(ev2.get("locked", false))})
	return entries


func prioritize_slot(equip_slot: int, deco_layer: int = -1) -> void:
	prioritized_equip_slot = equip_slot
	prioritized_deco_layer = deco_layer
	item_page_index = 0


func get_paged_visible_entries(ctx: AppContext) -> Dictionary:
	var all_entries: Array[Dictionary] = []
	if active_sub_tab == SUBTAB_CHARA or active_sub_tab == SUBTAB_EMOTE:
		all_entries = get_visible_item_entries_with_alpha(ctx)
	else:
		var has_motion_blur_equipped: bool = false
		if active_sub_tab == SUBTAB_PRESENT and ctx != null and ctx.item_inventory != null:
			var blur_sn: int = int(ctx.item_inventory.equipped_sn_by_slot.get(CosmeticRegistry.SLOT_MOTION_BLUR, -1))
			var blur_it: UserItem = ctx.item_inventory.find_by_sn(blur_sn) if blur_sn >= 0 else null
			has_motion_blur_equipped = (blur_it != null and not blur_it.is_expired())
		for ui: UserItem in get_visible_items_for_active_subtab(ctx):
			var is_compat: bool = true
			var alpha_val: int = 255
			if active_sub_tab == SUBTAB_PRESENT and ui.equip_slot == CosmeticRegistry.SLOT_ADV_MOTION_BLUR and not has_motion_blur_equipped:
				is_compat = false
				alpha_val = SlotViewerStrategyAvatar.ALPHA_INCOMPATIBLE
			all_entries.append({"item": ui, "alpha": alpha_val, "compatible": is_compat, "locked": ui.locked})
	if prioritized_equip_slot >= 0:
		var front: Array[Dictionary] = []
		var rest: Array[Dictionary] = []
		for e_ord: Dictionary in all_entries:
			var ui_ord: UserItem = e_ord.get("item", null) as UserItem
			var match_slot: bool = ui_ord != null and ui_ord.equip_slot == prioritized_equip_slot
			if match_slot and prioritized_deco_layer >= 0 and prioritized_equip_slot == CosmeticRegistry.SLOT_SLOT_BG:
				match_slot = CosmeticRegistry.get_slot_deco_layer_index(ui_ord.item_id, ui_ord.item_name) == prioritized_deco_layer
			if match_slot:
				front.append(e_ord)
			else:
				rest.append(e_ord)
		front.append_array(rest)
		all_entries = front
	var total_count: int = all_entries.size()
	var total_pages: int = maxi(1, int((total_count + ITEMS_PER_PAGE - 1) / ITEMS_PER_PAGE))
	item_page_index = clampi(item_page_index, 0, total_pages - 1)
	var start_idx: int = item_page_index * ITEMS_PER_PAGE
	var end_idx: int = mini(start_idx + ITEMS_PER_PAGE, total_count)
	var page_entries: Array[Dictionary] = []
	var page_items: Array[UserItem] = []
	var all_items: Array[UserItem] = []
	for e_all: Dictionary in all_entries:
		var ui_all: UserItem = e_all.get("item", null) as UserItem
		if ui_all != null:
			all_items.append(ui_all)
	for i: int in range(start_idx, end_idx):
		var ent: Dictionary = all_entries[i]
		page_entries.append(ent)
		var ui_p: UserItem = ent.get("item", null) as UserItem
		if ui_p != null:
			page_items.append(ui_p)
	return {
		"all_entries": all_entries,
		"page_entries": page_entries,
		"all_items": all_items,
		"page_items": page_items,
		"page_index": item_page_index,
		"total_pages": total_pages,
		"total_count": total_count,
	}


func get_paged_visible_items(ctx: AppContext) -> Dictionary:
	var all_items: Array[UserItem] = get_visible_items_for_active_subtab(ctx)
	var total_count: int = all_items.size()
	var total_pages: int = maxi(1, int((total_count + ITEMS_PER_PAGE - 1) / ITEMS_PER_PAGE))
	item_page_index = clampi(item_page_index, 0, total_pages - 1)
	var start_idx: int = item_page_index * ITEMS_PER_PAGE
	var end_idx: int = mini(start_idx + ITEMS_PER_PAGE, total_count)
	var page_items: Array[UserItem] = []
	for i: int in range(start_idx, end_idx):
		page_items.append(all_items[i])
	return {
		"all_items": all_items,
		"page_items": page_items,
		"page_index": item_page_index,
		"total_pages": total_pages,
		"total_count": total_count,
	}


func get_popup_emote_items(ctx: AppContext) -> Array[UserItem]:
	var out: Array[UserItem] = []
	var seen_id: Dictionary = {}
	if ctx != null and ctx.item_inventory != null:
		for it: UserItem in ctx.item_inventory.items:
			if it == null or it.is_expired():
				continue
			if it.equip_slot == CosmeticRegistry.SLOT_EMOTE or it.item_id in CosmeticRegistry.EMOTE_DEFAULT_IDS:
				if not seen_id.has(it.item_id):
					seen_id[it.item_id] = true
					out.append(it)
	if out.is_empty():
		var base_ids: Array[int] = CosmeticRegistry.get_default_emote_ids()
		var base_limit: int = mini(6, base_ids.size())
		for i: int in range(base_limit):
			var eid: int = base_ids[i]
			var ename: String = ctx.resolve_item_name_by_id(eid, "", UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_EMOTE) if ctx != null else ("Biểu cảm #%d" % (i + 1))
			out.append(UserItem.new(-100 - i, eid, ename, UserItem.CATEGORY_DECO, 1, CosmeticRegistry.SLOT_EMOTE, -1))
	return out


func get_chara_slot_entries(ctx: AppContext) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var inv: ItemInventoryNew = ctx.item_inventory if ctx != null else null
	for def: Dictionary in CosmeticRegistry.CHARA_SLOT_DEFS:
		var eq_slot: int = int(def["equip_slot"])
		var bound: UserItem = null
		if inv != null and inv.equipped_sn_by_slot.has(eq_slot):
			bound = inv.find_by_sn(int(inv.equipped_sn_by_slot[eq_slot]))
			if bound != null and bound.is_expired():
				bound = null
		var sidx: int = int(def["slot_idx"])
		if my_page_chara_wnd != null:
			my_page_chara_wnd.bind_slot(sidx, bound)
		entries.append({
			"slot_idx": sidx,
			"equip_slot": eq_slot,
			"label": str(def["label"]),
			"bound_item": bound,
			"slot_map": MyPageCharaWnd.get_slot_binding(sidx),
		})
	return entries


func get_deco_slot_entries(ctx: AppContext) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var inv: ItemInventoryNew = ctx.item_inventory if ctx != null else null
	for def: Dictionary in CosmeticRegistry.DECO_SLOT_DEFS:
		var eq_slot: int = int(def["equip_slot"])
		var layer_idx: int = int(def.get("layer_idx", -1))
		var bound: UserItem = null
		if inv != null:
			if eq_slot == CosmeticRegistry.SLOT_SLOT_BG and layer_idx >= 0:
				bound = inv.get_equipped_item_for_slot_deco_layer(layer_idx)
			elif inv.equipped_sn_by_slot.has(eq_slot):
				bound = inv.find_by_sn(int(inv.equipped_sn_by_slot[eq_slot]))
			if bound != null and bound.is_expired():
				bound = null
		entries.append({
			"slot_idx": int(def["slot_idx"]),
			"equip_slot": eq_slot,
			"layer_idx": layer_idx,
			"label": str(def["label"]),
			"bound_item": bound,
		})
	return entries
