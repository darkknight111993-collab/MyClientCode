# @orig_class: CShopStageNew, CShopSlotWnd, CSlotListMain, CSlotListNormal, CShopPlayWnd, CPortraitWnd, CPreviewAssist, CShopSearchDlg
# @port_phase: P4_SHOP_ECONOMY
class_name ShopStageView
extends CAStageBaseView

# Authentic 800x600 Crazy Arcade VN Shop Stage View mirroring CShopStageNew (Shop/StageMagicBox):
#   - Stage BG: Shop/StageMagicBox (sub_80150F, VN branch sub_40176C() == 0)
#   - Marquee strip: (30, 10, 452x12) (sub_806B85 -> sub_67BE81)
#   - 5 Main Tabs (5000..5004) driven by Client/data/shop_group_item.json at (36 + i*82, 42)
#   - Single-row dynamic Sub-Tabs + Currency filter toggles 4900 (Cash) & 4901 (Lucci) at y=88..112
#   - Search button 6103 (470, 46) opening Shop/S_DlgSearch popup
#   - Mode A: CSlotListMain (sub_tab 5050 / filter_mode == "featured"): Shop/S_Main at (2, 108),
#             6 small HOT slots (5700..5705) + 4 large NEW slots (5706..5709), pagination hidden
#   - Mode B: CSlotListNormal (all other sub-tabs or active search): 10 slots/page (5400..5409)
#             in 2x5 grid at (31, 128, 450x396), pagination bar 4000 / 4005..4009 / 4001 visible
#   - Right Pane (x=512..800):
#       * Character header Shop/S_CharaXX (512, 0) <-> S_DlgSelecChar + 6000+id icons, toggle 6100
#       * Preview: CPortraitWnd (529, 186, right-click rotates) + CShopPlayWnd (643, 199)
#       * ONLY 2 original buttons: Undo 6102 (528, 287) and Hide 6101 (528, 311)
#       * 3 VN currency digit rows (Shop/S_MoneyCount): Lucci (594, 365), Cash (596, 399), Point (596, 440)
#       * Action buttons: Charge Cash 6104 (542, 482), Coupon 4002 (662, 485), Lucky 6107/6108 (558, 526)
#   - Bottom CACtrlGlobalBar ("shop") at (0, 566, 800x34)

signal buy_item_requested(shop_item: ShopItem)
signal gift_item_requested(shop_item: ShopItem)
signal rent_item_requested(shop_item: ShopItem)
signal open_inventory_requested
signal open_special_shop_requested
signal open_pet_window_requested
signal back_to_lobby_requested
signal exit_game_requested
signal feature_dialog_requested(dialog_key: String)
signal search_dialog_requested
signal charge_cash_requested
signal coupon_toggled(enabled: bool)
signal lucky_box_requested

# Exact CShopStageNew / CShopSlotWnd Control IDs (ca_part1.c)
const ID_SCR_LEFT: int = 4000
const ID_SCR_RIGHT: int = 4001
const ID_COUPON: int = 4002
const ID_PAGE_BASE: int = 4005 # 4005..4009
const ID_FILTER_CASH: int = 4900
const ID_FILTER_LUCCI: int = 4901
const ID_MAIN_TAB_BASE: int = 5000 # 5000..5004
const ID_NORMAL_SLOT_BASE: int = 5400 # 5400..5409
const ID_NORMAL_BUY_BASE: int = 5450 # 5450..5459
const ID_NORMAL_RENT_BASE: int = 5650 # 5650..5659
const ID_MAIN_SLOT_BASE: int = 5700 # 5700..5709
const ID_MAIN_BUY_BASE: int = 5750 # 5750..5759
const ID_MAIN_RENT_BASE: int = 5800 # 5806..5809
const ID_CHAR_ICON_BASE: int = 6000 # 6000 + char_id
const ID_CHAR_TOGGLE: int = 6100
const ID_HIDE: int = 6101
const ID_UNDO: int = 6102
const ID_SEARCH: int = 6103
const ID_CHARGE_CASH: int = 6104
const ID_LUCKY: int = 6107
const ID_LUCKY_BASKET: int = 6108

const ITEMS_PER_PAGE: int = 10
const PAGE_BLOCK_SIZE: int = 5

# Verified Shop/S_SelCharaXX & Shop/S_CharaXX IDs in Client/Assets/fx/manifest.json
const SHOP_CHAR_IDS: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 10, 11, 13, 14, 15]
const PORTRAIT_FACINGS: Array[String] = ["Down", "Left", "Up", "Right"]

# Built-in fallback mirroring Client/data/shop_group_item.json (used if ctx == null in unit tests)
const FALLBACK_SHOP_GROUPS: Array = [
	{
		"main_tab_id": 5000, "main_tab_idx": 0, "key": "special", "sprite": "Shop/S_TabSpecial", "name_vng_2015": "ĐẶC BIỆT",
		"sub_tabs": [
			{"shop_group_id": "special_main", "sub_tab_id": 5050, "sub_tab_idx": 0, "name_vng_2015": "Nổi Bật", "filter_mode": "featured", "source_sub_tabs": ["special_event", "special_egg"], "slot_types": ["event_box", "gacha_box"]},
			{"shop_group_id": "special_newhot", "sub_tab_id": 5051, "sub_tab_idx": 1, "name_vng_2015": "New & Hot", "filter_mode": "newhot", "source_sub_tabs": [], "slot_types": []},
			{"shop_group_id": "special_event", "sub_tab_id": 5052, "sub_tab_idx": 2, "name_vng_2015": "Sự Kiện", "filter_mode": "event", "source_sub_tabs": ["special_event"], "slot_types": ["event_box"]},
			{"shop_group_id": "special_egg", "sub_tab_id": 5053, "sub_tab_idx": 3, "name_vng_2015": "Đ.Trứng", "filter_mode": "sub_tabs", "source_sub_tabs": ["special_egg"], "slot_types": ["gacha_box"]},
		],
	},
	{
		"main_tab_id": 5001, "main_tab_idx": 1, "key": "item", "sprite": "Shop/S_TabItem", "name_vng_2015": "VẬT PHẨM",
		"sub_tabs": [
			{"shop_group_id": "item_all", "sub_tab_id": 5100, "sub_tab_idx": 0, "name_vng_2015": "Tất Cả", "filter_mode": "tab_all", "source_sub_tabs": ["item_active", "item_card", "item_couple", "item_misc"], "slot_types": ["consumable", "privilege", "couple_ring", "misc"]},
			{"shop_group_id": "item_active", "sub_tab_id": 5102, "sub_tab_idx": 1, "name_vng_2015": "Đạo Cụ", "filter_mode": "sub_tabs", "source_sub_tabs": ["item_active"], "slot_types": ["consumable"]},
			{"shop_group_id": "item_card", "sub_tab_id": 5101, "sub_tab_idx": 2, "name_vng_2015": "Thẻ / VIP", "filter_mode": "sub_tabs", "source_sub_tabs": ["item_card"], "slot_types": ["privilege"]},
			{"shop_group_id": "item_couple", "sub_tab_id": 5105, "sub_tab_idx": 3, "name_vng_2015": "Cặp Đôi", "filter_mode": "sub_tabs", "source_sub_tabs": ["item_couple"], "slot_types": ["couple_ring"]},
			{"shop_group_id": "item_misc", "sub_tab_id": 5103, "sub_tab_idx": 4, "name_vng_2015": "Khác", "filter_mode": "sub_tabs", "source_sub_tabs": ["item_misc"], "slot_types": ["misc"]},
		],
	},
	{
		"main_tab_id": 5002, "main_tab_idx": 2, "key": "set", "sprite": "Shop/S_TabSet", "name_vng_2015": "GÓI",
		"sub_tabs": [
			{"shop_group_id": "set_all", "sub_tab_id": 5249, "sub_tab_idx": 0, "name_vng_2015": "Tất Cả", "filter_mode": "tab_all", "source_sub_tabs": ["set_cloth", "set_21"], "slot_types": ["set_bundle"]},
			{"shop_group_id": "set_cloth", "sub_tab_id": 5250, "sub_tab_idx": 1, "name_vng_2015": "Bộ Trang Phục", "filter_mode": "sub_tabs", "source_sub_tabs": ["set_cloth"], "slot_types": ["set_bundle"]},
			{"shop_group_id": "set_21", "sub_tab_id": 5251, "sub_tab_idx": 2, "name_vng_2015": "Gói 2-1", "filter_mode": "sub_tabs", "source_sub_tabs": ["set_21"], "slot_types": ["set_bundle"]},
		],
	},
	{
		"main_tab_id": 5003, "main_tab_idx": 3, "key": "char", "sprite": "Shop/S_TabChar", "name_vng_2015": "N.VẬT",
		"sub_tabs": [
			{"shop_group_id": "char_all", "sub_tab_id": 5149, "sub_tab_idx": 0, "name_vng_2015": "Tất Cả", "filter_mode": "tab_all", "source_sub_tabs": ["char_character", "char_bomb", "char_head", "char_outfit", "char_deco"], "slot_types": ["character", "bomb_deco", "hat", "hair", "face", "clothes", "wing", "motion_blur", "flag", "deco"]},
			{"shop_group_id": "char_character", "sub_tab_id": 5151, "sub_tab_idx": 1, "name_vng_2015": "Nhân Vật", "filter_mode": "sub_tabs", "source_sub_tabs": ["char_character"], "slot_types": ["character"]},
			{"shop_group_id": "char_bomb", "sub_tab_id": 5150, "sub_tab_idx": 2, "name_vng_2015": "Bóng Nước", "filter_mode": "sub_tabs", "source_sub_tabs": ["char_bomb"], "slot_types": ["bomb_deco"]},
			{"shop_group_id": "char_head", "sub_tab_id": 5152, "sub_tab_idx": 3, "name_vng_2015": "Mũ/Tóc/Mặt", "filter_mode": "sub_tabs", "source_sub_tabs": ["char_head"], "slot_types": ["hat", "hair", "face"]},
			{"shop_group_id": "char_outfit", "sub_tab_id": 5154, "sub_tab_idx": 4, "name_vng_2015": "Trang Phục", "filter_mode": "sub_tabs", "source_sub_tabs": ["char_outfit"], "slot_types": ["clothes"]},
			{"shop_group_id": "char_deco", "sub_tab_id": 5158, "sub_tab_idx": 5, "name_vng_2015": "Trang Trí", "filter_mode": "sub_tabs", "source_sub_tabs": ["char_deco"], "slot_types": ["wing", "motion_blur", "flag", "deco"]},
		],
	},
	{
		"main_tab_id": 5004, "main_tab_idx": 4, "key": "slot", "sprite": "Shop/S_TabSlot", "name_vng_2015": "Ô CHỨA",
		"sub_tabs": [
			{"shop_group_id": "slot_all", "sub_tab_id": 5199, "sub_tab_idx": 0, "name_vng_2015": "Tất Cả", "filter_mode": "tab_all", "source_sub_tabs": ["slot_bg"], "slot_types": ["id_deco", "slot_bg", "slot_frame"]},
			{"shop_group_id": "slot_bg", "sub_tab_id": 5200, "sub_tab_idx": 1, "name_vng_2015": "Khung IDDeco", "filter_mode": "code_prefix", "code_prefix": "IDDeco/IDDeco", "source_sub_tabs": ["slot_bg"], "slot_types": ["id_deco", "slot_bg", "slot_frame"]},
			{"shop_group_id": "slot_shop", "sub_tab_id": 5201, "sub_tab_idx": 2, "name_vng_2015": "Khung Shop", "filter_mode": "code_prefix", "code_prefix": "IDDeco/Shop_IDDeco", "source_sub_tabs": ["slot_bg"], "slot_types": ["id_deco"]},
		],
	},
]


# Lightweight bitmap-digit renderer mirroring Shop/S_MoneyCount & Shop/S_ScrNum
class ShopDigitStrip extends Control:
	var digit_res: CAImageResource = null
	var value_text: String = "0"
	var right_align: bool = true
	var digit_spacing: float = 0.0
	var fallback_color: Color = Color(1.0, 0.96, 0.64)
	var fallback_font_size: int = 12

	func _init(p_pos: Vector2 = Vector2.ZERO, p_size: Vector2 = Vector2(140.0, 18.0), p_right_align: bool = true) -> void:
		position = p_pos
		size = p_size
		custom_minimum_size = p_size
		right_align = p_right_align
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_sprite(res: CAImageResource) -> void:
		digit_res = res
		queue_redraw()

	func set_number(val: int) -> void:
		value_text = str(maxi(0, val))
		queue_redraw()

	func set_text_digits(s: String) -> void:
		value_text = s
		queue_redraw()

	func _draw() -> void:
		if digit_res != null and digit_res.is_valid() and digit_res.get_frame_count() >= 10:
			var glyphs: Array[Texture2D] = []
			var total_w: float = 0.0
			for idx in range(value_text.length()):
				var ch: String = value_text.substr(idx, 1)
				if ch >= "0" and ch <= "9":
					var d: int = int(ch)
					var tex: Texture2D = digit_res.get_frame_texture(d)
					if tex != null:
						glyphs.append(tex)
						total_w += tex.get_size().x + digit_spacing
			if not glyphs.is_empty():
				total_w = maxf(0.0, total_w - digit_spacing)
				var cur_x: float = (size.x - total_w) if right_align else maxf(0.0, (size.x - total_w) * 0.5)
				for tex: Texture2D in glyphs:
					var tsz: Vector2 = tex.get_size()
					var draw_y: float = maxf(0.0, (size.y - tsz.y) * 0.5)
					draw_texture(tex, Vector2(cur_x, draw_y), Color.WHITE)
					cur_x += tsz.x + digit_spacing
				return
		var font: Font = ThemeDB.fallback_font
		if font == null:
			return
		var align: int = HORIZONTAL_ALIGNMENT_RIGHT if right_align else HORIZONTAL_ALIGNMENT_CENTER
		var baseline_y: float = size.y * 0.78
		draw_string_outline(font, Vector2(0.0, baseline_y), value_text, align, size.x, fallback_font_size, 3, Color(0.03, 0.14, 0.36))
		draw_string(font, Vector2(0.0, baseline_y), value_text, align, size.x, fallback_font_size, fallback_color)


# State mirroring CShopStageNew & CShopSlotWnd
var shop_groups: Array[Dictionary] = []
var active_main_tab_id: int = 5000
var active_sub_tab_id: int = 5050
var currency_filter: int = -1 # -1 = All, 0 = Lucci, 1 = Cash
var coupon_mode_enabled: bool = false
var lucky_basket_enabled: bool = false
var search_keyword: String = ""
var current_page: int = 0
var filtered_items: Array[ShopItem] = []
var selected_item: ShopItem = null
var preview_char_id: int = 0
var preview_facing_idx: int = 0
var preview_loadout: Dictionary = {}
var preview_cosmetic_name: String = "Mặc định"
var char_selector_expanded: bool = false

var shop_stage_sim: ShopStageNew = null
var main_slot_list_sim: SlotListMain = null

# Top marquee & search
var _marquee_lbl: CACtrlLabel = null
var _btn_search: CACtrlButton = null
var _search_dlg_root: Control = null
var _search_dlg_bg: CACtrlImage = null
var _search_edit: CACtrlEdit = null
var _btn_search_ok: CACtrlButton = null
var _btn_search_clear: CACtrlButton = null
var _btn_search_close: CACtrlButton = null

# Main tabs (5000..5004) & Sub-tabs + Currency filters (4900, 4901)
var _main_tab_container: Control = null
var _main_tab_list: CATabList = CATabList.new() # CTabList (sub_9077FD)
var _main_tab_btns: Dictionary = {} # main_tab_id -> CACtrlButton
var _sub_tab_row: Control = null
var _sub_tab_list: CATabWithTextList = CATabWithTextList.new() # CTabWithTextList (sub_9078AF)
var _sub_tab_btns: Dictionary = {} # sub_tab_id -> Button
var _btn_filter_cash: CACtrlButton = null
var _btn_filter_lucci: CACtrlButton = null

# Dual catalog slot modes: Mode A (CSlotListMain) & Mode B (CSlotListNormal)
var _main_list_root: Control = null
var _main_bg_img: CACtrlImage = null
var _main_slot_entries: Array[Dictionary] = [] # 10 slots: 0..5 small HOT, 6..9 large NEW

var _normal_list_root: Control = null
var _normal_slot_entries: Array[Dictionary] = [] # 10 slots: 2 cols x 5 rows

# Authentic 5-button pagination bar (4000, 4005..4009, 4001)
var _pagination_root: Control = null
var _btn_scr_left: CACtrlButton = null
var _btn_scr_right: CACtrlButton = null
var _page_btns: Array[CACtrlButton] = []
var _page_digits: Array[ShopDigitStrip] = []

# Right pane: Character header/selector, Preview (CPortraitWnd + CShopPlayWnd), 2 buttons (Undo/Hide)
var _char_banner_img: CACtrlImage = null
var _char_select_panel: Control = null
var _char_select_bg: CACtrlImage = null
var _char_icon_tab_list: CATabList = CATabList.new() # CShopStageNew this+5899 (CTabList sub_9077FD)
var _char_icon_btns: Dictionary = {} # char_id -> CACtrlButton
var _btn_char_toggle: CACtrlButton = null

var _portrait_click_area: Control = null
var _preview_avatar: CAGameSlotView = null
var _play_wnd_box: Control = null
var _preview_bomber_view: GOBomberView = null
var _preview_bomb_drawer: Node2D = null
var _preview_sim_accum: float = 0.0
var _btn_undo: CACtrlButton = null
var _btn_hide: CACtrlButton = null

# Right pane: 3 VN balance digit rows + Charge Cash / Coupon / Lucky buttons
var _coupon_back_img: CACtrlImage = null
var _lucci_digits: ShopDigitStrip = null
var _cash_digits: ShopDigitStrip = null
var _point_digits: ShopDigitStrip = null
var _btn_charge_cash: CACtrlButton = null
var _btn_coupon: CACtrlButton = null
var _btn_lucky: CACtrlButton = null

# Bottom Global Navigation Bar
var _global_bar: CACtrlGlobalBar = null


func _init() -> void:
	super._init("ShopStage")
	shop_stage_sim = ShopStageNew.new()
	main_slot_list_sim = SlotListMain.new()
	_load_default_shop_groups()
	_build_ui()
	command_received.connect(_on_command)


func _load_default_shop_groups() -> void:
	shop_groups.clear()
	var group_path: String = "res://data/shop_group_item.json"
	if FileAccess.file_exists(group_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(group_path))
		if parsed is Dictionary:
			var raw_tabs: Variant = (parsed as Dictionary).get("main_tabs", [])
			if raw_tabs is Array:
				for raw_t in (raw_tabs as Array):
					if raw_t is Dictionary:
						shop_groups.append((raw_t as Dictionary).duplicate(true))
	if shop_groups.is_empty():
		for ft in FALLBACK_SHOP_GROUPS:
			shop_groups.append((ft as Dictionary).duplicate(true))


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib, p_win_man: CAWindowManagerView = null) -> void:
	bind_stage_services(p_ctx, p_img_lib, p_win_man)
	load_stage_background(CAUISkinRegistry.get_stage_backgrounds("shop"))
	if ctx != null:
		ctx.ensure_manifest_and_events_loaded()
		ctx.ensure_shop_catalog_loaded()
		ctx.hydrate_manifest_catalog()
		if not ctx.shop_groups.is_empty():
			shop_groups.clear()
			for t: Dictionary in ctx.shop_groups:
				shop_groups.append(t.duplicate(true))
		preview_char_id = ctx.selected_character_id
		preview_loadout = ctx.get_active_cosmetic_loadout().duplicate(true)
		if ctx.item_inventory != null and ctx.user_inventory_man != null:
			ctx.sync_inventory_managers()
		if shop_stage_sim != null:
			shop_stage_sim.inventory_man = ctx.user_inventory_man
	_rebuild_main_tab_buttons()
	_bind_stage_sprites()
	_rebuild_sub_tab_bar()
	_sync_char_selector_ui()
	_apply_preview_visuals()
	if _global_bar != null:
		_global_bar.set_no_fallback_draw(true)
		_global_bar.bind_assets(img_lib)
		if ctx != null:
			_global_bar.set_two_player_mode(ctx.is_two_player_mode())
			_global_bar.bind_event_config(ctx.event_config)
		_global_bar.configure_for_stage("shop")
	refresh_balances()
	rebuild_catalog_view()


func sync_preview_from_context(force_char_sync: bool = true) -> void:
	if ctx == null:
		return
	if force_char_sync:
		preview_char_id = ctx.selected_character_id
	selected_item = null
	preview_cosmetic_name = "Mặc định"
	preview_loadout = ctx.get_active_cosmetic_loadout(preview_char_id).duplicate(true)
	if ctx.item_inventory != null and ctx.user_inventory_man != null:
		ctx.sync_inventory_managers()
	if shop_stage_sim != null:
		shop_stage_sim.inventory_man = ctx.user_inventory_man
		if shop_stage_sim.play_wnd != null and shop_stage_sim.play_wnd.preview_bomber != null:
			shop_stage_sim.play_wnd.preview_bomber.reset_preview()
	if _preview_avatar != null:
		_preview_avatar.stop_fanfare()
		_preview_avatar.stop_emotion_actor()
	_sync_char_selector_ui()
	_apply_preview_visuals()


func _bind_stage_sprites() -> void:
	# Main tabs (5000..5004)
	for i in range(shop_groups.size()):
		var tab_d: Dictionary = shop_groups[i]
		var tid: int = int(tab_d.get("main_tab_id", ID_MAIN_TAB_BASE + i))
		var btn: CACtrlButton = _main_tab_btns.get(tid, null) as CACtrlButton
		if btn == null:
			continue
		var spr: String = str(tab_d.get("sprite", ""))
		var label_vn: String = str(tab_d.get("name_vng_2015", tab_d.get("name_vng_2013", "Tab")))
		var tab_pos := Vector2(36.0 + float(i) * 82.0, 42.0)
		var cands: Array = [spr] if not spr.is_empty() else []
		btn.bind_sprite(img_lib, cands, tab_pos, label_vn, Vector2(80.0, 34.0), "gold" if tid == active_main_tab_id else "blue", true)

	# Search button 6103 (470, 46)
	if _btn_search != null:
		_btn_search.bind_sprite(img_lib, CAUISkinRegistry.BUTTON_SKINS.get("shop_search", ["Shop/S_BtSearch"]), Vector2(470.0, 46.0), "Tìm", Vector2(36.0, 26.0), "blue", true)
	if _search_dlg_bg != null:
		_search_dlg_bg.bind_sprite(img_lib, ["Shop/S_DlgSearch"], Vector2.ZERO, true, Vector2(286.0, 128.0), false, false)

	# Currency filter buttons 4900 (408, 88) & 4901 (452, 88)
	if _btn_filter_cash != null:
		_btn_filter_cash.bind_sprite(img_lib, CAUISkinRegistry.BUTTON_SKINS.get("shop_cash_filter", ["Shop/S_BtCash"]), Vector2(408.0, 88.0), "Cash", Vector2(40.0, 22.0), "gold" if currency_filter == ShopItem.CURRENCY_CASH else "blue", true)
	if _btn_filter_lucci != null:
		_btn_filter_lucci.bind_sprite(img_lib, CAUISkinRegistry.BUTTON_SKINS.get("shop_lucci_filter", ["Shop/S_BtLucci"]), Vector2(452.0, 88.0), "Lucci", Vector2(42.0, 22.0), "gold" if currency_filter == ShopItem.CURRENCY_LUCCI else "blue", true)

	# CSlotListMain backdrop Shop/S_Main at (2, 108)
	if _main_bg_img != null:
		_main_bg_img.bind_sprite(img_lib, ["Shop/S_Main"], Vector2(2.0, 108.0), true, Vector2.ZERO, false, true)

	# Pagination bar 4000 / 4005..4009 / 4001
	var scr_num_res: CAImageResource = img_lib.load_sprite("Shop/S_ScrNum") if img_lib != null else null
	if _btn_scr_left != null:
		_btn_scr_left.bind_sprite(img_lib, CAUISkinRegistry.BUTTON_SKINS.get("shop_scr_left", ["Shop/S_BtScrLeft"]), Vector2(130.0, 528.0), "<", Vector2(32.0, 22.0), "blue", true)
	if _btn_scr_right != null:
		_btn_scr_right.bind_sprite(img_lib, CAUISkinRegistry.BUTTON_SKINS.get("shop_scr_right", ["Shop/S_BtScrRight"]), Vector2(354.0, 528.0), ">", Vector2(32.0, 22.0), "blue", true)
	for i in range(PAGE_BLOCK_SIZE):
		var pbtn: CACtrlButton = _page_btns[i]
		pbtn.bind_sprite(img_lib, ["Shop/S_ScrNumBack"], Vector2(172.0 + float(i) * 34.0, 530.0), "", Vector2(30.0, 20.0), "blue", true)
		_page_digits[i].set_sprite(scr_num_res)

	# Character selector panel & icons
	if _char_select_bg != null:
		_char_select_bg.bind_sprite(img_lib, ["Shop/S_DlgSelecChar"], Vector2.ZERO, true, Vector2.ZERO, false, true)
	for idx in range(SHOP_CHAR_IDS.size()):
		var cid: int = SHOP_CHAR_IDS[idx]
		var cbtn: CACtrlButton = _char_icon_btns.get(cid, null) as CACtrlButton
		if cbtn == null:
			continue
		var spr_sel: String = "Shop/S_SelChara%02d" % cid
		var col: int = idx % 7
		var row: int = int(idx / 7)
		var cpos := Vector2(16.0 + float(col) * 37.0, 28.0 + float(row) * 56.0)
		var cname: String = CharacterCatalog.get_char_name_vn(cid)
		cbtn.bind_sprite(img_lib, [spr_sel], cpos, cname.left(4), Vector2(34.0, 48.0), "gold" if cid == preview_char_id else "blue", true)

	# Preview Undo 6102 (528, 287) & Hide 6101 (528, 311)
	if _btn_undo != null:
		_btn_undo.bind_sprite(img_lib, CAUISkinRegistry.BUTTON_SKINS.get("shop_reset", ["Shop/S_BtUndo"]), Vector2(528.0, 287.0), "Hoàn", Vector2(44.0, 22.0), "blue", true)
	if _btn_hide != null:
		_btn_hide.bind_sprite(img_lib, CAUISkinRegistry.BUTTON_SKINS.get("shop_hide", ["Shop/S_BtHide"]), Vector2(528.0, 311.0), "Ẩn", Vector2(44.0, 22.0), "blue", true)

	# 3 VN Balance digit strips (Shop/S_MoneyCount)
	var money_res: CAImageResource = img_lib.load_sprite("Shop/S_MoneyCount") if img_lib != null else null
	if _coupon_back_img != null:
		_coupon_back_img.bind_sprite(img_lib, ["Shop/S_CouponBack"], Vector2(621.0, 362.0), true, Vector2.ZERO, false, true)
	for ds: ShopDigitStrip in [_lucci_digits, _cash_digits, _point_digits]:
		if ds != null:
			ds.set_sprite(money_res)

	# Right action buttons: 6104 Charge Cash (542, 482), 4002 Coupon (662, 485), 6107/6108 Lucky (558, 526)
	if _btn_charge_cash != null:
		_btn_charge_cash.bind_sprite(img_lib, CAUISkinRegistry.BUTTON_SKINS.get("shop_recharge", ["MagicBookMarket/MagicBookMarket_BtRechaCash", "Shop/S_BtRechaCash"]), Vector2(542.0, 482.0), "Nạp Xu", Vector2(114.0, 32.0), "gold", true)
	_sync_coupon_button_skin()
	_sync_lucky_button_skin()


func _sync_coupon_button_skin() -> void:
	if _btn_coupon == null:
		return
	var skin_key: String = "shop_coupon_on" if coupon_mode_enabled else "shop_coupon_off"
	var fallback_cands: Array = ["Shop/S_BtOnCp"] if coupon_mode_enabled else ["Shop/S_BtOffCp"]
	_btn_coupon.bind_sprite(
		img_lib,
		CAUISkinRegistry.BUTTON_SKINS.get(skin_key, fallback_cands),
		Vector2(662.0, 485.0),
		"Coupon ON" if coupon_mode_enabled else "Coupon",
		Vector2(106.0, 28.0),
		"green" if coupon_mode_enabled else "blue",
		true
	)


func _sync_lucky_button_skin() -> void:
	if _btn_lucky == null:
		return
	_btn_lucky.control_id = ID_LUCKY_BASKET if lucky_basket_enabled else ID_LUCKY
	var skin_key: String = "shop_lucky_basket" if lucky_basket_enabled else "shop_lucky"
	var fallback_cands: Array = ["Shop/S_BtLuckyBasket", "Shop/S_BtLucky"] if lucky_basket_enabled else ["Shop/S_BtLucky"]
	_btn_lucky.bind_sprite(
		img_lib,
		CAUISkinRegistry.BUTTON_SKINS.get(skin_key, fallback_cands),
		Vector2(558.0, 526.0),
		"Hộp May Mắn",
		Vector2(208.0, 32.0),
		"gold",
		true
	)


func _sync_char_selector_ui() -> void:
	if _char_banner_img != null:
		var banner_cands: Array = ["Shop/S_Chara%02d" % preview_char_id, "Shop/S_Chara00"]
		_char_banner_img.bind_sprite(img_lib, banner_cands, Vector2(512.0, 0.0), true, Vector2.ZERO, false, true)
		_char_banner_img.visible = not char_selector_expanded
	if _char_select_panel != null:
		_char_select_panel.visible = char_selector_expanded
	if _btn_char_toggle != null:
		if char_selector_expanded:
			_btn_char_toggle.bind_sprite(
				img_lib,
				CAUISkinRegistry.BUTTON_SKINS.get("shop_char_up", ["Shop/S_BtSelecCharUp"]),
				Vector2(557.0, 149.0),
				"▲ Chọn nhân vật",
				Vector2(190.0, 23.0),
				"blue",
				true
			)
		else:
			_btn_char_toggle.bind_sprite(
				img_lib,
				CAUISkinRegistry.BUTTON_SKINS.get("shop_char_down", ["Shop/S_BtSelecCharDown"]),
				Vector2(557.0, 5.0),
				"▼ %s" % CharacterCatalog.get_char_name_vn(preview_char_id),
				Vector2(190.0, 23.0),
				"blue",
				true
			)


func _apply_preview_visuals() -> void:
	var facing_str: String = PORTRAIT_FACINGS[preview_facing_idx % PORTRAIT_FACINGS.size()]
	if _preview_avatar != null:
		_preview_avatar.facing_state = facing_str
		var p_lv: int = ctx.user_dynamic_info.level if (ctx != null and ctx.user_dynamic_info != null) else 1
		# Explicitly assign cosmetic_loadout via bind_slot so empty {} (Hide 6101) clears previous layers
		_preview_avatar.bind_slot(img_lib, null, preview_char_id, preview_loadout, "", "shop", -1, p_lv)
	_bind_shop_preview_bomber(preview_char_id, preview_loadout)


func _bind_shop_preview_bomber(char_id: int, loadout: Dictionary) -> void:
	if shop_stage_sim == null or shop_stage_sim.play_wnd == null:
		return
	var pw: ShopPlayWnd = shop_stage_sim.play_wnd
	pw.start_preview()
	var pb: GOShopBomber = pw.preview_bomber
	if pb == null:
		return
	pb.set_char_id_and_avatar(char_id)
	pb.set_valid(true)
	pb.set_pos(0, 0)
	pb.apply_cosmetic_loadout(loadout)
	var db: CatalogDB = img_lib.catalog if img_lib != null else null
	if db != null:
		db.bind_game_object(pb, CharacterCatalog.get_template_name(char_id))
	var facing_str: String = PORTRAIT_FACINGS[preview_facing_idx % PORTRAIT_FACINGS.size()]
	var dir_val: int = GOBomberBase.DIR_DOWN
	match facing_str:
		"Left":
			dir_val = GOBomberBase.DIR_LEFT
		"Up":
			dir_val = GOBomberBase.DIR_UP
		"Right":
			dir_val = GOBomberBase.DIR_RIGHT
		_:
			dir_val = GOBomberBase.DIR_DOWN
	pb.set_preview_dir(dir_val)
	if _preview_bomber_view != null:
		_preview_bomber_view.bind_bomber(pb, db)
		_preview_bomber_view.sync_from_sim(0)


func _process(delta: float) -> void:
	if not visible or shop_stage_sim == null or shop_stage_sim.play_wnd == null:
		return
	_preview_sim_accum += delta * 1000.0
	var stepped: bool = false
	while _preview_sim_accum >= 30.0:
		_preview_sim_accum -= 30.0
		shop_stage_sim.play_wnd.update(30)
		stepped = true
	if stepped and _preview_bomber_view != null:
		_preview_bomber_view.sync_from_sim(int(_preview_sim_accum))
		if _preview_bomb_drawer != null:
			_preview_bomb_drawer.queue_redraw()


func _draw_shop_preview_bombs() -> void:
	if _preview_bomb_drawer == null or shop_stage_sim == null or shop_stage_sim.play_wnd == null:
		return
	var pb: GOShopBomber = shop_stage_sim.play_wnd.preview_bomber
	if pb == null or pb.placed_bombs.is_empty():
		return
	var db: CatalogDB = img_lib.catalog if img_lib != null else null
	if db == null:
		return
	var default_bomb_tpl: String = pb.get_bomb_deco_template()
	if pb.bomb_deco_id > 0:
		default_bomb_tpl = BombDecoMan.format_bomb_deco_path(pb.bomb_deco_id)
	for bi: Dictionary in pb.placed_bombs:
		var tpos: Vector2i = bi.get("tile", Vector2i.ZERO) as Vector2i
		var draw_p := Vector2(float(tpos.x) * 32.0, float(tpos.y) * 16.0)
		var bomb_tpl: String = str(bi.get("template", default_bomb_tpl))
		if bomb_tpl.is_empty():
			bomb_tpl = default_bomb_tpl
		var fc: int = db.get_sprite_frame_count(bomb_tpl)
		var vis: Dictionary = {}
		if fc > 0:
			var f_idx: int = int(pb.anim_tick / 6) % fc
			vis = db.get_sprite_frame_direct(bomb_tpl, f_idx)
		else:
			vis = db.get_frame_visual(bomb_tpl, 0, int(pb.anim_tick / 6) % 4)
			if vis.is_empty() or vis.get("texture", null) == null:
				vis = db.get_default_visual(bomb_tpl, "Default")
		var tex: Texture2D = vis.get("texture", null) as Texture2D
		if tex != null:
			_preview_bomb_drawer.draw_texture(tex, draw_p - tex.get_size() * 0.5, Color.WHITE)


func refresh_balances() -> void:
	var lucci: int = 5000
	var cash: int = 0
	var point: int = 0
	if ctx != null and ctx.item_inventory != null:
		lucci = ctx.item_inventory.lucci_balance
		cash = ctx.item_inventory.cash_balance
		point = ctx.item_inventory.point_balance
	if _lucci_digits != null:
		_lucci_digits.set_number(lucci)
	if _cash_digits != null:
		_cash_digits.set_number(cash)
	if _point_digits != null:
		_point_digits.set_number(point)


func get_active_main_tab() -> Dictionary:
	for t: Dictionary in shop_groups:
		if int(t.get("main_tab_id", 0)) == active_main_tab_id:
			return t
	return shop_groups[0] if not shop_groups.is_empty() else {}


func get_active_sub_tab() -> Dictionary:
	var mt: Dictionary = get_active_main_tab()
	var subs: Variant = mt.get("sub_tabs", [])
	if subs is Array:
		for raw_s in (subs as Array):
			if raw_s is Dictionary and int((raw_s as Dictionary).get("sub_tab_id", 0)) == active_sub_tab_id:
				return raw_s as Dictionary
		if not (subs as Array).is_empty() and (subs as Array)[0] is Dictionary:
			return (subs as Array)[0] as Dictionary
	return {}


func is_main_featured_mode() -> bool:
	if not search_keyword.strip_edges().is_empty() or currency_filter >= 0:
		return false
	var st: Dictionary = get_active_sub_tab()
	return str(st.get("filter_mode", "")) == "featured"


func select_main_tab(main_tab_id: int) -> void:
	active_main_tab_id = main_tab_id
	var mt: Dictionary = get_active_main_tab()
	var subs: Variant = mt.get("sub_tabs", [])
	if subs is Array and not (subs as Array).is_empty() and (subs as Array)[0] is Dictionary:
		active_sub_tab_id = int(((subs as Array)[0] as Dictionary).get("sub_tab_id", 5050))
	search_keyword = ""
	if _search_edit != null:
		_search_edit.text = ""
	current_page = 0
	_update_main_tab_visual_states()
	_rebuild_sub_tab_bar()
	rebuild_catalog_view()


func select_sub_tab(sub_tab_id: int) -> void:
	active_sub_tab_id = sub_tab_id
	search_keyword = ""
	if _search_edit != null:
		_search_edit.text = ""
	current_page = 0
	_update_sub_tab_visual_states()
	rebuild_catalog_view()


func set_currency_filter(cur_type: int) -> void:
	if currency_filter == cur_type:
		currency_filter = -1
	else:
		currency_filter = cur_type
	current_page = 0
	_sync_currency_filter_visuals()
	rebuild_catalog_view()


func toggle_coupon_mode() -> void:
	coupon_mode_enabled = not coupon_mode_enabled
	_sync_coupon_button_skin()
	if shop_stage_sim != null and shop_stage_sim.slot_wnd != null:
		shop_stage_sim.slot_wnd.coupon_mode_enabled = coupon_mode_enabled
	coupon_toggled.emit(coupon_mode_enabled)
	if _marquee_lbl != null:
		_marquee_lbl.text = "Chế độ Phiếu Giảm Giá (Coupon): %s" % ("BẬT" if coupon_mode_enabled else "TẮT")
	_render_active_slot_list()


func set_search_keyword(kw: String) -> void:
	search_keyword = kw.strip_edges()
	if _search_edit != null and _search_edit.text != search_keyword:
		_search_edit.text = search_keyword
	current_page = 0
	rebuild_catalog_view()


func _matches_sub_tab(si: ShopItem, main_tab: Dictionary, sub_tab: Dictionary) -> bool:
	var fmode: String = str(sub_tab.get("filter_mode", "sub_tabs"))
	var main_key: String = str(main_tab.get("key", ""))
	var src_subs: Array = sub_tab.get("source_sub_tabs", []) as Array
	var slot_types: Array = sub_tab.get("slot_types", []) as Array
	var b: String = si.badge.to_lower()
	match fmode:
		"featured":
			if si.is_hot or si.is_new or b == "hot" or b == "new" or b == "free" or b == "event":
				return true
			if not si.sub_tab_key.is_empty() and src_subs.has(si.sub_tab_key):
				return true
			if not si.slot_type.is_empty() and slot_types.has(si.slot_type):
				return true
			return false
		"newhot":
			return si.is_new or si.is_hot or b == "new" or b == "hot"
		"event":
			if b == "event":
				return true
			if not si.sub_tab_key.is_empty() and src_subs.has(si.sub_tab_key):
				return true
			if not si.slot_type.is_empty() and slot_types.has(si.slot_type):
				return true
			return false
		"tab_all":
			if not si.tab_key.is_empty():
				return si.tab_key == main_key
			if not si.sub_tab_key.is_empty() and src_subs.has(si.sub_tab_key):
				return true
			if not si.slot_type.is_empty() and slot_types.has(si.slot_type):
				return true
			return _fallback_matches_main_key(si, main_key)
		"code_prefix":
			var pref: String = str(sub_tab.get("code_prefix", ""))
			if not pref.is_empty():
				return si.item_code.begins_with(pref)
			return false
		_:
			# "sub_tabs"
			if not si.sub_tab_key.is_empty():
				return src_subs.has(si.sub_tab_key)
			if not si.slot_type.is_empty():
				return slot_types.has(si.slot_type)
			return false


func _fallback_matches_main_key(si: ShopItem, main_key: String) -> bool:
	match main_key:
		"item":
			return si.category == UserItem.CATEGORY_CONSUME
		"char":
			return si.category == UserItem.CATEGORY_AVATAR or si.category == UserItem.CATEGORY_EQUIP or si.category == UserItem.CATEGORY_DECO
		"special":
			return si.is_hot or si.is_new
		_:
			return false


func rebuild_catalog_view() -> void:
	filtered_items.clear()
	var mt: Dictionary = get_active_main_tab()
	var st: Dictionary = get_active_sub_tab()
	var kw: String = search_keyword.strip_edges().to_lower()
	var main_mode: bool = is_main_featured_mode()

	if ctx != null:
		for si: ShopItem in ctx.shop_catalog:
			if si == null:
				continue
			if currency_filter >= 0 and si.currency_type != currency_filter:
				continue
			if not si.is_compatible_with_char(preview_char_id, false):
				continue
			if not kw.is_empty():
				var nm: String = si.item_name.to_lower()
				var code: String = si.item_code.to_lower()
				var mid: String = si.master_id.to_lower()
				if not nm.contains(kw) and not code.contains(kw) and not mid.contains(kw):
					continue
			else:
				if not _matches_sub_tab(si, mt, st):
					continue
			filtered_items.append(si)

	var total_pages: int = maxi(1, int(ceil(float(filtered_items.size()) / float(ITEMS_PER_PAGE))))
	current_page = clampi(current_page, 0, total_pages - 1)

	if shop_stage_sim != null and shop_stage_sim.slot_wnd != null:
		shop_stage_sim.slot_wnd.active_main_tab_id = active_main_tab_id
		shop_stage_sim.slot_wnd.active_sub_tab_id = active_sub_tab_id
		shop_stage_sim.slot_wnd.currency_filter = currency_filter
		shop_stage_sim.slot_wnd.coupon_mode_enabled = coupon_mode_enabled
		shop_stage_sim.slot_wnd.is_main_page = main_mode
		shop_stage_sim.slot_wnd.current_page = current_page

	_render_active_slot_list()


func _render_active_slot_list() -> void:
	var main_mode: bool = is_main_featured_mode()
	if _main_list_root != null:
		_main_list_root.visible = main_mode
	if _normal_list_root != null:
		_normal_list_root.visible = not main_mode
	if _pagination_root != null:
		_pagination_root.visible = not main_mode

	if main_mode:
		_render_main_featured_slots()
	else:
		_render_normal_slots_page()
		_refresh_pagination_bar()


func _pick_featured_slot_items() -> Array[ShopItem]:
	# 6 HOT slots (0..5) + 4 NEW slots (6..9) matching CSlotListMain (sub_7F4192)
	var hot_list: Array[ShopItem] = []
	var new_list: Array[ShopItem] = []
	var other_list: Array[ShopItem] = []
	for si: ShopItem in filtered_items:
		if si.is_hot or si.badge == "hot":
			hot_list.append(si)
		elif si.is_new or si.badge == "new":
			new_list.append(si)
		else:
			other_list.append(si)

	var used_ids: Dictionary = {}
	var out: Array[ShopItem] = []
	out.resize(10)

	var idx: int = 0
	for pool in [hot_list, other_list, new_list]:
		for si: ShopItem in pool:
			if idx >= 6:
				break
			if used_ids.has(si.shop_id):
				continue
			out[idx] = si
			used_ids[si.shop_id] = true
			idx += 1

	idx = 6
	for pool in [new_list, other_list, hot_list]:
		for si: ShopItem in pool:
			if idx >= 10:
				break
			if used_ids.has(si.shop_id):
				continue
			out[idx] = si
			used_ids[si.shop_id] = true
			idx += 1

	return out


func _render_main_featured_slots() -> void:
	var picked: Array[ShopItem] = _pick_featured_slot_items()
	var main_slots: Array[ShopItemPurchase] = []
	var sel_idx: int = -1
	if main_slot_list_sim != null:
		main_slot_list_sim.set_page(current_page)
	for mi in range(picked.size()):
		var psi: ShopItem = picked[mi]
		var sip := ShopItemPurchase.new(
			psi.item_id if psi != null else 0,
			psi.get_final_price() if psi != null else 0,
			maxi(1, psi.stack_count) if psi != null else 1
		)
		if psi != null:
			sip.is_cash_item = (psi.currency_type == ShopItem.CURRENCY_CASH)
			sip.duration_days = psi.duration_days
			if selected_item != null and selected_item.shop_id == psi.shop_id:
				sel_idx = mi
		main_slots.append(sip)
		if main_slot_list_sim != null:
			var gs: GameSlot = main_slot_list_sim.get_slot(mi)
			if gs != null:
				gs.char_id = preview_char_id if psi != null else -1
				gs.display_name = psi.item_name if psi != null else ""
	if main_slot_list_sim != null:
		main_slot_list_sim.select_slot(sel_idx)
	if shop_stage_sim != null and shop_stage_sim.slot_wnd != null:
		shop_stage_sim.slot_wnd.set_slot_items(main_slots)
		shop_stage_sim.slot_wnd.current_page = current_page
		shop_stage_sim.slot_wnd.selected_slot_index = sel_idx
	for i in range(mini(10, _main_slot_entries.size())):
		var entry: Dictionary = _main_slot_entries[i]
		var si: ShopItem = picked[i]
		entry["item"] = si
		var is_large: bool = (i >= 6)
		var slot_root: Control = entry["root"] as Control
		var bg_img: CACtrlImage = entry["bg"] as CACtrlImage
		var icon_slot: CACtrlSlotLayout = entry["icon"] as CACtrlSlotLayout
		var name_lbl: CACtrlLabel = entry.get("name", null) as CACtrlLabel
		var price_lbl: CACtrlLabel = entry["price"] as CACtrlLabel
		var buy_btn: CACtrlButton = entry["buy"] as CACtrlButton
		var rent_btn: CACtrlButton = entry.get("rent", null) as CACtrlButton

		var is_sel: bool = (si != null and selected_item != null and selected_item.shop_id == si.shop_id)
		var slot_sz: Vector2 = Vector2(108.0, 140.0) if is_large else Vector2(72.0, 96.0)

		if si == null:
			slot_root.visible = false
			continue
		slot_root.visible = true

		if bg_img != null:
			var spr_cands: Array = ["Shop/S_BtItemSlot02", "Shop/S_BtItemSlot04"] if is_large else ["Shop/S_BtItemSlot01", "Shop/S_BtItemSlot03"]
			bg_img.fallback_fill = Color(1.0, 0.96, 0.80, 0.92) if is_sel else Color(0.92, 0.97, 1.0, 0.88)
			bg_img.fallback_border = Color(1.0, 0.72, 0.10) if is_sel else Color(0.36, 0.66, 0.96)
			bg_img.bind_sprite(img_lib, spr_cands, Vector2.ZERO, false, slot_sz, false, false)

		if icon_slot != null:
			icon_slot.icon_renderer = icon_renderer
			icon_slot.set_slot_item(si.item_id, maxi(1, si.stack_count), si.icon_png_path)
			icon_slot.selected = is_sel

		if name_lbl != null:
			name_lbl.text = si.item_name
		if price_lbl != null:
			var unit: String = "C" if si.currency_type == ShopItem.CURRENCY_CASH else "L"
			price_lbl.text = "%d %s" % [si.get_final_price(), unit]

		if buy_btn != null:
			var buy_cands: Array = CAUISkinRegistry.BUTTON_SKINS.get("shop_get" if si.get_final_price() == 0 else "shop_buy", ["Shop/S_BtBuy"])
			var buy_pos: Vector2 = Vector2(39.0, 112.0) if is_large else Vector2(14.0, 71.0)
			if img_lib == null and is_large:
				buy_pos = Vector2(56.0, 112.0)
			buy_btn.bind_sprite(img_lib, buy_cands, buy_pos, "Mua", Vector2(44.0, 20.0), "gold", true)

		if rent_btn != null:
			var rent_cands: Array = CAUISkinRegistry.BUTTON_SKINS.get("shop_rent", ["Shop/S_BtRent"])
			var rent_pos: Vector2 = Vector2(17.0, 112.0) if img_lib != null else Vector2(8.0, 112.0)
			rent_btn.bind_sprite(img_lib, rent_cands, rent_pos, "Thuê", Vector2(42.0, 20.0), "green", true)


func _render_normal_slots_page() -> void:
	var start_idx: int = current_page * ITEMS_PER_PAGE
	var normal_slots: Array[ShopItemPurchase] = []
	var sel_idx: int = -1
	for i in range(mini(ITEMS_PER_PAGE, _normal_slot_entries.size())):
		var entry: Dictionary = _normal_slot_entries[i]
		var si: ShopItem = filtered_items[start_idx + i] if (start_idx + i) < filtered_items.size() else null
		entry["item"] = si
		if si != null:
			var sip := ShopItemPurchase.new(si.item_id, si.get_final_price(), maxi(1, si.stack_count))
			sip.is_cash_item = (si.currency_type == ShopItem.CURRENCY_CASH)
			sip.duration_days = si.duration_days
			normal_slots.append(sip)
			if selected_item != null and selected_item.shop_id == si.shop_id:
				sel_idx = i
		else:
			normal_slots.append(ShopItemPurchase.new())

		var bg_img: CACtrlImage = entry["bg"] as CACtrlImage
		var item_back_img: CACtrlImage = entry["item_back"] as CACtrlImage
		var icon_slot: CACtrlSlotLayout = entry["icon"] as CACtrlSlotLayout
		var badge_img: CACtrlImage = entry["badge"] as CACtrlImage
		var name_lbl: CACtrlLabel = entry["name"] as CACtrlLabel
		var price_lbl: CACtrlLabel = entry["price"] as CACtrlLabel
		var buy_btn: CACtrlButton = entry["buy"] as CACtrlButton
		var rent_btn: CACtrlButton = entry["rent"] as CACtrlButton

		var slot_sz := Vector2(222.0, 76.0)
		if si == null:
			if bg_img != null:
				bg_img.fallback_fill = Color(0.86, 0.93, 0.99, 0.40)
				bg_img.fallback_border = Color(0.54, 0.74, 0.94, 0.45)
				bg_img.bind_sprite(img_lib, ["Shop/S_EmptyItem"], Vector2.ZERO, false, slot_sz, false, false)
			if item_back_img != null:
				item_back_img.visible = false
			if icon_slot != null:
				icon_slot.visible = false
				icon_slot.clear_slot()
			if badge_img != null:
				badge_img.visible = false
			if name_lbl != null:
				name_lbl.visible = false
			if price_lbl != null:
				price_lbl.visible = false
			if buy_btn != null:
				buy_btn.visible = false
			if rent_btn != null:
				rent_btn.visible = false
			continue

		var is_sel: bool = (selected_item != null and selected_item.shop_id == si.shop_id)
		if bg_img != null:
			var slot_cands: Array = ["Shop/S_ItemSlot_CP", "Shop/S_BtItemSlot01"] if coupon_mode_enabled else ["Shop/S_BtItemSlot01"]
			bg_img.fallback_fill = Color(1.0, 0.96, 0.80, 0.94) if is_sel else Color(0.92, 0.97, 1.0, 0.90)
			bg_img.fallback_border = Color(1.0, 0.72, 0.10) if is_sel else Color(0.36, 0.66, 0.96)
			bg_img.bind_sprite(img_lib, slot_cands, Vector2.ZERO, false, slot_sz, false, false)

		if item_back_img != null:
			item_back_img.visible = true
			item_back_img.bind_sprite(img_lib, ["Shop/S_ItemBack"], Vector2(8.0, 12.0), true, Vector2(52.0, 52.0), false, false)

		if icon_slot != null:
			icon_slot.visible = true
			icon_slot.icon_renderer = icon_renderer
			icon_slot.set_slot_item(si.item_id, maxi(1, si.stack_count), si.icon_png_path)
			icon_slot.selected = is_sel

		if badge_img != null:
			var b_spr: String = _get_badge_sprite(si)
			if not b_spr.is_empty() and img_lib != null:
				badge_img.visible = true
				badge_img.keep_aspect = true
				badge_img.bind_sprite(img_lib, [b_spr], Vector2(4.0, 4.0), true, Vector2(26.0, 14.0), false, false)
			else:
				badge_img.visible = false

		if name_lbl != null:
			name_lbl.visible = true
			name_lbl.text = si.item_name
		if price_lbl != null:
			price_lbl.visible = true
			var dur: String = "" if si.duration_days < 0 else (" (%dd)" % si.duration_days)
			price_lbl.text = "%d %s%s" % [si.get_final_price(), si.get_currency_label(), dur]
			price_lbl.apply_body_style(10, Color(0.10, 0.48, 0.18) if si.currency_type == ShopItem.CURRENCY_LUCCI else Color(0.68, 0.22, 0.74))

		if rent_btn != null:
			rent_btn.visible = true
			rent_btn.bind_sprite(img_lib, CAUISkinRegistry.BUTTON_SKINS.get("shop_rent", ["Shop/S_BtRent"]), Vector2(82.0, 52.0), "Thuê", Vector2(44.0, 20.0), "green", true)
		if buy_btn != null:
			buy_btn.visible = true
			var bkey: String = "shop_get" if si.get_final_price() == 0 else "shop_buy"
			buy_btn.bind_sprite(img_lib, CAUISkinRegistry.BUTTON_SKINS.get(bkey, ["Shop/S_BtBuy"]), Vector2(172.0, 52.0), "Mua", Vector2(44.0, 20.0), "gold", true)
	if shop_stage_sim != null and shop_stage_sim.slot_wnd != null:
		shop_stage_sim.slot_wnd.set_slot_items(normal_slots)
		shop_stage_sim.slot_wnd.current_page = current_page
		shop_stage_sim.slot_wnd.selected_slot_index = sel_idx


func _get_badge_sprite(si: ShopItem) -> String:
	if si == null:
		return ""
	if si.get_final_price() == 0 or si.badge == "free":
		return "Shop/S_IcoFree"
	if si.is_hot or si.badge == "hot":
		return "Shop/S_IcoHot"
	if si.is_new or si.badge == "new":
		return "Shop/S_IcoNew"
	if si.badge == "event":
		return "Shop/S_Icon_Event"
	return ""


func _refresh_pagination_bar() -> void:
	var total_pages: int = maxi(1, int(ceil(float(filtered_items.size()) / float(ITEMS_PER_PAGE))))
	var block_start: int = int(current_page / PAGE_BLOCK_SIZE) * PAGE_BLOCK_SIZE

	if _btn_scr_left != null:
		_btn_scr_left.enable_btn(current_page > 0)
	if _btn_scr_right != null:
		_btn_scr_right.enable_btn(current_page < total_pages - 1)

	for i in range(PAGE_BLOCK_SIZE):
		var page_idx: int = block_start + i
		var pbtn: CACtrlButton = _page_btns[i]
		var pdig: ShopDigitStrip = _page_digits[i]
		var in_range: bool = page_idx < total_pages
		pbtn.visible = in_range
		pdig.visible = in_range
		if in_range:
			pdig.set_number(page_idx + 1)
			pdig.fallback_color = Color(1.0, 0.94, 0.25) if page_idx == current_page else Color(0.90, 0.96, 1.0)
			if not pbtn.has_orig_sprite:
				CAOrigUI.style_button(pbtn, "gold" if page_idx == current_page else "blue")


func _resolve_shop_item_tuple(si: ShopItem) -> Dictionary:
	if si == null:
		return {"item_type": 0, "item_char_id": -1, "slot": 0, "item_num": 0, "emote_num": 1}
	var item_type: int = 0
	if si.equip_slot == CosmeticRegistry.SLOT_FLAG:
		item_type = 18
	elif si.slot_type in ["id_deco", "slot_bg", "slot_frame"] or (si.equip_slot == CosmeticRegistry.SLOT_ID_DECO and si.item_code.begins_with("IDDeco")):
		item_type = 4
	elif si.category == UserItem.CATEGORY_AVATAR or si.category == UserItem.CATEGORY_EQUIP or si.category == UserItem.CATEGORY_DECO:
		item_type = 19

	var item_char_id: int = -1
	var req_c: String = si.required_char_code.strip_edges()
	if req_c.begins_with("C") and req_c.length() >= 3 and req_c.substr(1).is_valid_int():
		var parsed_cid: int = int(req_c.substr(1))
		if parsed_cid >= 10 or si.compat_rule.begins_with("character_unlock_target") or si.is_char_restricted:
			item_char_id = parsed_cid

	var spec: Dictionary = CosmeticRegistry.get_spec(si.item_id)
	var emote_num: int = maxi(1, int(spec.get("emotion_num", si.item_id)))
	return {
		"item_type": item_type,
		"item_char_id": item_char_id,
		"slot": si.equip_slot,
		"item_num": si.item_id,
		"emote_num": emote_num,
	}


func _select_shop_item(si: ShopItem) -> void:
	if si == null:
		return
	selected_item = si
	preview_cosmetic_name = si.item_name
	var entries_list: Array[Dictionary] = _main_slot_entries if is_main_featured_mode() else _normal_slot_entries
	var sel_slot_idx: int = -1
	for ei: int in range(entries_list.size()):
		var esi: ShopItem = entries_list[ei].get("item", null) as ShopItem
		if esi != null and esi.shop_id == si.shop_id:
			sel_slot_idx = ei
			break
	if is_main_featured_mode() and main_slot_list_sim != null:
		main_slot_list_sim.select_slot(sel_slot_idx)
	if shop_stage_sim != null and shop_stage_sim.slot_wnd != null:
		shop_stage_sim.slot_wnd.selected_slot_index = sel_slot_idx
	if _marquee_lbl != null:
		_marquee_lbl.text = "%s — %d %s (%s)" % [si.item_name, si.get_final_price(), si.get_currency_label(), si.get_compat_label()]

	var tup: Dictionary = _resolve_shop_item_tuple(si)
	if shop_stage_sim != null:
		shop_stage_sim.preview_shop_item(
			preview_char_id,
			int(tup["item_type"]),
			int(tup["item_char_id"]),
			int(tup["slot"]),
			int(tup["item_num"])
		)

	# Cumulative try-on preview (so Undo restores equipped & Hide strips to naked base)
	preview_loadout = CosmeticRegistry.apply_preview_item_to_loadout(
		preview_loadout,
		si.item_id,
		preview_char_id
	)
	_apply_preview_visuals()

	if _preview_avatar != null:
		if si.equip_slot == CosmeticRegistry.SLOT_FLAG:
			_preview_avatar.stop_emotion_actor()
			_preview_avatar.play_fanfare(_resolve_fanfare_id(si.item_id), 60, false)
		elif si.equip_slot == CosmeticRegistry.SLOT_EMOTE:
			_preview_avatar.stop_fanfare()
			_preview_avatar.trigger_emotion_actor(7, int(tup["emote_num"]), false)
		else:
			_preview_avatar.stop_fanfare()
			_preview_avatar.stop_emotion_actor()


	# Automatic CShopPlayWnd action preview on item click (sub_80537D)
	if shop_stage_sim != null and shop_stage_sim.play_wnd != null and shop_stage_sim.play_wnd.preview_bomber != null:
		var pb: GOShopBomber = shop_stage_sim.play_wnd.preview_bomber
		var code_low: String = si.item_code.to_lower()
		if si.equip_slot == CosmeticRegistry.SLOT_BOMB:
			pb.enqueue_action(ShopActionSetBomb.new(pb, Vector2i(-1, 0), 2))
		elif si.equip_slot == CosmeticRegistry.SLOT_MOTION_BLUR:
			pb.preview_state = GameplayEnums.EBomberState.BOMBER_WALK
		elif "shield" in code_low:
			pb.enqueue_action(ShopActionBomberUseShield.new(pb))
		elif "needle" in code_low:
			pb.enqueue_action(ShopActionBomberLocked.new(pb))
			pb.enqueue_action(ShopActionBomberRelease.new(pb))
		elif "spring" in code_low:
			pb.enqueue_action(ShopActionBomberUseSpring.new(pb, Vector2i(1, 0), GameplayEnums.EDirection.DIR_DOWN))
		elif "scanner" in code_low:
			pb.enqueue_action(ShopActionBomberUseScanner.new(pb))
	if ctx != null and si.equip_slot == CosmeticRegistry.SLOT_FLAG:
		ctx.emit_flag_fanfare(CosmeticRegistry.get_spec(si.item_id), preview_char_id, true)

	_render_active_slot_list()


static func _resolve_fanfare_id(item_id: int) -> int:
	var spec: Dictionary = CosmeticRegistry.get_spec(item_id)
	var fs: String = str(spec.get("fanfare_sound", "")).strip_edges()
	var low: String = fs.to_lower()
	var pos: int = low.rfind("fanfare")
	if pos != -1:
		var tail: String = low.substr(pos + 7)
		var digits: String = ""
		for ch_idx in range(tail.length()):
			var ch: String = tail.substr(ch_idx, 1)
			if ch >= "0" and ch <= "9":
				digits += ch
			else:
				break
		if not digits.is_empty():
			return maxi(0, int(digits))
	return 0


func _undo_preview() -> void:
	# 6102 S_BtUndo (sub_8030D9): restores player's equipped loadout
	selected_item = null
	preview_cosmetic_name = "Mặc định"
	preview_loadout = ctx.get_active_cosmetic_loadout(preview_char_id).duplicate(true) if ctx != null else {}
	if shop_stage_sim != null and shop_stage_sim.play_wnd != null and shop_stage_sim.play_wnd.preview_bomber != null:
		shop_stage_sim.play_wnd.preview_bomber.reset_preview()
	if _preview_avatar != null:
		_preview_avatar.stop_fanfare()
		_preview_avatar.stop_emotion_actor()
	_apply_preview_visuals()
	if _marquee_lbl != null:
		_marquee_lbl.text = "Đã khôi phục trang phục đang mặc."
	_render_active_slot_list()


func _hide_preview() -> void:
	# 6101 S_BtHide (sub_803168): strips all preview cosmetics to base character
	selected_item = null
	preview_cosmetic_name = "Cơ bản"
	preview_loadout = {}
	if shop_stage_sim != null and shop_stage_sim.play_wnd != null and shop_stage_sim.play_wnd.preview_bomber != null:
		shop_stage_sim.play_wnd.preview_bomber.reset_preview()
	if _preview_avatar != null:
		_preview_avatar.stop_fanfare()
		_preview_avatar.stop_emotion_actor()
	_apply_preview_visuals()
	if _marquee_lbl != null:
		_marquee_lbl.text = "Đã ẩn toàn bộ đồ mặc thử."
	_render_active_slot_list()


func _on_portrait_gui_input(event: InputEvent) -> void:
	# sub_80555C -> sub_801E23: right-click portrait rotates character facing; middle/shift+right cycles team color
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if not mb.pressed:
			return
		if mb.button_index == MOUSE_BUTTON_MIDDLE or (mb.button_index == MOUSE_BUTTON_RIGHT and mb.shift_pressed):
			if shop_stage_sim != null and shop_stage_sim.portrait_wnd != null:
				var col_idx: int = shop_stage_sim.portrait_wnd.cycle_color(1)
				if _preview_avatar != null:
					_preview_avatar.set_team_color(col_idx)
			return
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			preview_facing_idx = (preview_facing_idx + 1) % PORTRAIT_FACINGS.size()
			_apply_preview_visuals()


func _build_ui() -> void:
	# 1. Marquee / Announcement strip (sub_806B85 -> sub_67BE81: (30, 10, 452x12))
	_marquee_lbl = CACtrlLabel.new(0, "Siêu Thị Boom Online — Chọn vật phẩm để xem thử hoặc mua.")
	_marquee_lbl.position = Vector2(30.0, 8.0)
	_marquee_lbl.size = Vector2(452.0, 16.0)
	_marquee_lbl.clip_text = true
	_marquee_lbl.apply_outline_style(11, Color(1.0, 0.96, 0.72), Color(0.03, 0.14, 0.36), 2)
	add_child(_marquee_lbl)

	# 2. 5 Main Tabs (5000..5004) built dynamically from shop_groups
	_main_tab_container = Control.new()
	_main_tab_container.position = Vector2.ZERO
	_main_tab_container.size = Vector2(510.0, 90.0)
	_main_tab_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_main_tab_container)
	_rebuild_main_tab_buttons()

	# 3. Search button 6103 at (470, 46) (sub_804C7E)
	_btn_search = CACtrlButton.new(ID_SEARCH, Vector2(470.0, 46.0))
	_btn_search.click_sound_wave = "Bt_c_Pop"
	_btn_search.bind_sprite(null, [], Vector2(470.0, 46.0), "Tìm", Vector2(36.0, 26.0), "blue", true)
	_btn_search.command_triggered.connect(_on_command)
	add_child(_btn_search)

	# 4. Single-row Sub-Tab bar + Currency filters 4900 (408, 88) & 4901 (452, 88)
	_sub_tab_row = Control.new()
	_sub_tab_row.position = Vector2(30.0, 86.0)
	_sub_tab_row.size = Vector2(374.0, 26.0)
	add_child(_sub_tab_row)
	_rebuild_sub_tab_bar()

	_btn_filter_cash = CACtrlButton.new(ID_FILTER_CASH, Vector2(408.0, 88.0))
	_btn_filter_cash.click_sound_wave = "Bt_c_Pop"
	_btn_filter_cash.bind_sprite(null, [], Vector2(408.0, 88.0), "Cash", Vector2(40.0, 22.0), "blue", true)
	_btn_filter_cash.command_triggered.connect(_on_command)
	add_child(_btn_filter_cash)

	_btn_filter_lucci = CACtrlButton.new(ID_FILTER_LUCCI, Vector2(452.0, 88.0))
	_btn_filter_lucci.click_sound_wave = "Bt_c_Pop"
	_btn_filter_lucci.bind_sprite(null, [], Vector2(452.0, 88.0), "Lucci", Vector2(42.0, 22.0), "blue", true)
	_btn_filter_lucci.command_triggered.connect(_on_command)
	add_child(_btn_filter_lucci)

	# 5. Mode A: CSlotListMain (5700..5709) — Shop/S_Main at (2, 108)
	_build_main_slot_list()

	# 6. Mode B: CSlotListNormal (5400..5409) — 2x5 grid at (31, 128, 450x396)
	_build_normal_slot_list()

	# 7. Authentic 5-button Pagination Bar (4000, 4005..4009, 4001)
	_build_pagination_bar()

	# 8. Right Pane (x=512..800)
	_build_right_pane()

	# 9. Lightweight Search Modal Overlay (Shop/S_DlgSearch, opened by 6103)
	_build_search_dialog_overlay()

	# 10. Bottom Global Navigation Bar (reusable CACtrlGlobalBar at (0, 566, 800x34))
	_global_bar = CACtrlGlobalBar.new("shop")
	_global_bar.set_no_fallback_draw(true)
	_global_bar.action_triggered.connect(_on_global_bar_action)
	add_child(_global_bar)

	_sync_char_selector_ui()
	_render_active_slot_list()


func _rebuild_main_tab_buttons() -> void:
	_main_tab_list.clear(true)
	_main_tab_btns.clear()
	var host: Node = _main_tab_container if _main_tab_container != null else self
	_main_tab_list.init_list(host)

	for i in range(shop_groups.size()):
		var tab_d: Dictionary = shop_groups[i]
		var tid: int = int(tab_d.get("main_tab_id", ID_MAIN_TAB_BASE + i))
		var label_vn: String = str(tab_d.get("name_vng_2015", tab_d.get("name_vng_2013", "Tab")))
		var pos := Vector2(36.0 + float(i) * 82.0, 42.0)
		var btn := CACtrlButton.new(tid, pos)
		btn.click_sound_wave = "Bt_c_Pop"
		btn.bind_sprite(null, [], pos, label_vn, Vector2(80.0, 34.0), "gold" if tid == active_main_tab_id else "blue", true)
		btn.command_triggered.connect(_on_command)
		_main_tab_list.register_button(tid, btn)
		_main_tab_btns[tid] = btn
	_main_tab_list.select_tab(active_main_tab_id, true, false)


func _update_main_tab_visual_states() -> void:
	_main_tab_list.select_tab(active_main_tab_id, true, false)
	for i in range(shop_groups.size()):
		var tab_d: Dictionary = shop_groups[i]
		var tid: int = int(tab_d.get("main_tab_id", ID_MAIN_TAB_BASE + i))
		var btn: CACtrlButton = _main_tab_list.get_button(tid)
		if btn == null:
			continue
		var is_active: bool = (tid == active_main_tab_id)
		if btn.has_orig_sprite:
			btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if is_active else Color(0.86, 0.90, 0.96, 0.92)
		else:
			CAOrigUI.style_button(btn, "gold" if is_active else "blue")


func _rebuild_sub_tab_bar() -> void:
	if _sub_tab_row == null:
		return
	_sub_tab_list.clear(true)
	for ch: Node in _sub_tab_row.get_children():
		ch.queue_free()
	_sub_tab_btns.clear()
	_sub_tab_list.init_list(_sub_tab_row)

	var mt: Dictionary = get_active_main_tab()
	var subs: Variant = mt.get("sub_tabs", [])
	if not (subs is Array):
		return

	var cur_x: float = 4.0
	var sub_arr: Array = subs as Array
	for idx in range(sub_arr.size()):
		if not (sub_arr[idx] is Dictionary):
			continue
		var sd: Dictionary = sub_arr[idx] as Dictionary
		var sid: int = int(sd.get("sub_tab_id", 0))
		var sname: String = str(sd.get("name_vng_2015", sd.get("name_vng_2013", "Sub")))
		var is_active: bool = (sid == active_sub_tab_id)

		if idx > 0:
			var sep := CACtrlImage.new(0, Vector2(cur_x, 6.0), Vector2(2.0, 12.0))
			sep.fallback_fill = Color(0.18, 0.45, 0.72, 0.55)
			sep.bind_sprite(img_lib, ["Shop/S_Bar"], Vector2(cur_x, 6.0), true, Vector2(2.0, 12.0), false, false)
			_sub_tab_row.add_child(sep)
			cur_x += 6.0

		var btn := CACtrlButton.new(sid, Vector2(cur_x, 1.0))
		btn.flat = true
		btn.text = sname
		var est_w: float = clampf(float(sname.length()) * 6.4 + 10.0, 42.0, 92.0)
		btn.size = Vector2(est_w, 22.0)
		btn.custom_minimum_size = btn.size
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_font_size_override("font_size", 11)
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		_style_sub_tab_button(btn, is_active)
		btn.pressed.connect(func() -> void: select_sub_tab(sid))
		_sub_tab_list.register_button(sid, btn, sname)
		_sub_tab_btns[sid] = btn
		cur_x += est_w + 2.0
	_sub_tab_list.select_tab(active_sub_tab_id, false)


func _style_sub_tab_button(btn: Button, is_active: bool) -> void:
	# Authentic sub-tab text color Color8(0, 100, 157) normal, gold/navy highlight active
	var col: Color = Color(0.86, 0.28, 0.06) if is_active else Color8(0, 100, 157)
	btn.add_theme_color_override("font_color", col)
	btn.add_theme_color_override("font_hover_color", Color(0.95, 0.36, 0.08))
	btn.add_theme_color_override("font_pressed_color", Color(0.86, 0.28, 0.06))


func _update_sub_tab_visual_states() -> void:
	_sub_tab_list.select_tab(active_sub_tab_id, false)
	for sid_v in _sub_tab_btns.keys():
		var sid: int = int(sid_v)
		var btn: Button = _sub_tab_btns[sid] as Button
		if btn != null:
			_style_sub_tab_button(btn, sid == active_sub_tab_id)


func _sync_currency_filter_visuals() -> void:
	if _btn_filter_cash != null:
		var cash_on: bool = (currency_filter == ShopItem.CURRENCY_CASH)
		if _btn_filter_cash.has_orig_sprite:
			_btn_filter_cash.modulate = Color(1.0, 1.0, 0.72, 1.0) if cash_on else Color.WHITE
		else:
			CAOrigUI.style_button(_btn_filter_cash, "gold" if cash_on else "blue")
	if _btn_filter_lucci != null:
		var lucci_on: bool = (currency_filter == ShopItem.CURRENCY_LUCCI)
		if _btn_filter_lucci.has_orig_sprite:
			_btn_filter_lucci.modulate = Color(1.0, 1.0, 0.72, 1.0) if lucci_on else Color.WHITE
		else:
			CAOrigUI.style_button(_btn_filter_lucci, "gold" if lucci_on else "blue")


func _build_main_slot_list() -> void:
	_main_list_root = Control.new()
	_main_list_root.position = Vector2.ZERO
	_main_list_root.size = Vector2(510.0, 560.0)
	_main_list_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_main_list_root)

	_main_bg_img = CACtrlImage.new(0, Vector2(2.0, 108.0))
	_main_list_root.add_child(_main_bg_img)

	_main_slot_entries.clear()
	for i in range(10):
		var is_large: bool = (i >= 6)
		var slot_pos: Vector2 = Vector2(31.0 + float(i - 6) * 114.0, 368.0) if is_large else Vector2(31.0 + float(i) * 75.0, 232.0)
		var slot_sz: Vector2 = Vector2(108.0, 140.0) if is_large else Vector2(72.0, 96.0)

		var slot_root := Control.new()
		slot_root.position = slot_pos
		slot_root.size = slot_sz
		slot_root.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var slot_idx: int = i
		slot_root.gui_input.connect(func(ev: InputEvent) -> void: _on_main_slot_gui_input(slot_idx, ev))
		_main_list_root.add_child(slot_root)

		var bg_img := CACtrlImage.new(ID_MAIN_SLOT_BASE + i, Vector2.ZERO, slot_sz)
		slot_root.add_child(bg_img)

		var icon_sz: Vector2 = Vector2(48.0, 48.0) if is_large else Vector2(44.0, 44.0)
		var icon_pos: Vector2 = Vector2(30.0, 12.0) if is_large else Vector2(14.0, 8.0)
		var icon_slot := CACtrlSlotLayout.new(ID_MAIN_SLOT_BASE + i, icon_sz)
		icon_slot.position = icon_pos
		icon_slot.slot_clicked.connect(func(_s: int, _iid: int) -> void: _on_main_slot_selected(slot_idx))
		slot_root.add_child(icon_slot)

		var name_lbl: CACtrlLabel = null
		if is_large:
			name_lbl = CACtrlLabel.new(0, "")
			name_lbl.position = Vector2(6.0, 64.0)
			name_lbl.size = Vector2(96.0, 24.0)
			name_lbl.clip_text = true
			name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_lbl.apply_body_style(10, CAOrigUI.COL_TEXT_NAVY)
			slot_root.add_child(name_lbl)

		var price_lbl := CACtrlLabel.new(0, "")
		price_lbl.position = Vector2(6.0, 90.0) if is_large else Vector2(4.0, 53.0)
		price_lbl.size = Vector2(96.0, 16.0) if is_large else Vector2(64.0, 15.0)
		price_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		price_lbl.apply_body_style(10, Color(0.10, 0.46, 0.18))
		slot_root.add_child(price_lbl)

		var buy_pos: Vector2 = Vector2(39.0, 112.0) if is_large else Vector2(14.0, 71.0)
		var buy_btn := CACtrlButton.new(ID_MAIN_BUY_BASE + i, buy_pos)
		buy_btn.click_sound_wave = "Bt_c_Buy"
		buy_btn.bind_sprite(null, [], buy_pos, "Mua", Vector2(44.0, 20.0), "gold", true)
		buy_btn.command_triggered.connect(_on_command)
		slot_root.add_child(buy_btn)

		var rent_btn: CACtrlButton = null
		if is_large:
			rent_btn = CACtrlButton.new(ID_MAIN_RENT_BASE + i, Vector2(17.0, 112.0))
			rent_btn.click_sound_wave = "Bt_c_Buy"
			rent_btn.bind_sprite(null, [], Vector2(17.0, 112.0), "Thuê", Vector2(42.0, 20.0), "green", true)
			rent_btn.command_triggered.connect(_on_command)
			slot_root.add_child(rent_btn)

		_main_slot_entries.append({
			"root": slot_root,
			"bg": bg_img,
			"icon": icon_slot,
			"name": name_lbl,
			"price": price_lbl,
			"buy": buy_btn,
			"rent": rent_btn,
			"item": null,
		})


func _build_normal_slot_list() -> void:
	_normal_list_root = Control.new()
	_normal_list_root.position = Vector2(31.0, 128.0)
	_normal_list_root.size = Vector2(450.0, 396.0)
	_normal_list_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_normal_list_root)

	_normal_slot_entries.clear()
	for i in range(ITEMS_PER_PAGE):
		var col: int = i % 2
		var row: int = int(i / 2)
		var slot_pos := Vector2(float(col) * 228.0, float(row) * 80.0)
		var slot_sz := Vector2(222.0, 76.0)

		var slot_root := Control.new()
		slot_root.position = slot_pos
		slot_root.size = slot_sz
		slot_root.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var slot_idx: int = i
		slot_root.gui_input.connect(func(ev: InputEvent) -> void: _on_normal_slot_gui_input(slot_idx, ev))
		_normal_list_root.add_child(slot_root)

		var bg_img := CACtrlImage.new(ID_NORMAL_SLOT_BASE + i, Vector2.ZERO, slot_sz)
		slot_root.add_child(bg_img)

		var item_back_img := CACtrlImage.new(0, Vector2(8.0, 12.0), Vector2(52.0, 52.0))
		slot_root.add_child(item_back_img)

		var icon_slot := CACtrlSlotLayout.new(ID_NORMAL_SLOT_BASE + i, Vector2(48.0, 48.0))
		icon_slot.position = Vector2(10.0, 14.0)
		icon_slot.slot_clicked.connect(func(_s: int, _iid: int) -> void: _on_normal_slot_selected(slot_idx))
		slot_root.add_child(icon_slot)

		var badge_img := CACtrlImage.new(0, Vector2(4.0, 4.0), Vector2(26.0, 14.0))
		slot_root.add_child(badge_img)

		var name_lbl := CACtrlLabel.new(0, "")
		name_lbl.position = Vector2(68.0, 8.0)
		name_lbl.size = Vector2(148.0, 18.0)
		name_lbl.clip_text = true
		name_lbl.apply_body_style(11, CAOrigUI.COL_TEXT_NAVY)
		slot_root.add_child(name_lbl)

		var price_lbl := CACtrlLabel.new(0, "")
		price_lbl.position = Vector2(68.0, 28.0)
		price_lbl.size = Vector2(148.0, 16.0)
		price_lbl.apply_body_style(10, Color(0.10, 0.48, 0.18))
		slot_root.add_child(price_lbl)

		var rent_btn := CACtrlButton.new(ID_NORMAL_RENT_BASE + i, Vector2(82.0, 52.0))
		rent_btn.click_sound_wave = "Bt_c_Buy"
		rent_btn.bind_sprite(null, [], Vector2(82.0, 52.0), "Thuê", Vector2(44.0, 20.0), "green", true)
		rent_btn.command_triggered.connect(_on_command)
		slot_root.add_child(rent_btn)

		var buy_btn := CACtrlButton.new(ID_NORMAL_BUY_BASE + i, Vector2(172.0, 52.0))
		buy_btn.click_sound_wave = "Bt_c_Buy"
		buy_btn.bind_sprite(null, [], Vector2(172.0, 52.0), "Mua", Vector2(44.0, 20.0), "gold", true)
		buy_btn.command_triggered.connect(_on_command)
		slot_root.add_child(buy_btn)

		_normal_slot_entries.append({
			"root": slot_root,
			"bg": bg_img,
			"item_back": item_back_img,
			"icon": icon_slot,
			"badge": badge_img,
			"name": name_lbl,
			"price": price_lbl,
			"rent": rent_btn,
			"buy": buy_btn,
			"item": null,
		})


func _build_pagination_bar() -> void:
	_pagination_root = Control.new()
	_pagination_root.position = Vector2.ZERO
	_pagination_root.size = Vector2(510.0, 566.0)
	_pagination_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_pagination_root)

	_btn_scr_left = CACtrlButton.new(ID_SCR_LEFT, Vector2(130.0, 528.0))
	_btn_scr_left.click_sound_wave = "Bt_c_Pop"
	_btn_scr_left.bind_sprite(null, [], Vector2(130.0, 528.0), "<", Vector2(32.0, 22.0), "blue", true)
	_btn_scr_left.command_triggered.connect(_on_command)
	_pagination_root.add_child(_btn_scr_left)

	_page_btns.clear()
	_page_digits.clear()
	for i in range(PAGE_BLOCK_SIZE):
		var ppos := Vector2(172.0 + float(i) * 34.0, 530.0)
		var pbtn := CACtrlButton.new(ID_PAGE_BASE + i, ppos)
		pbtn.click_sound_wave = "Bt_c_Pop"
		pbtn.bind_sprite(null, [], ppos, "", Vector2(30.0, 20.0), "blue", true)
		pbtn.command_triggered.connect(_on_command)
		_pagination_root.add_child(pbtn)
		_page_btns.append(pbtn)

		var pdig := ShopDigitStrip.new(Vector2(182.0 + float(i) * 34.0, 533.0), Vector2(16.0, 14.0), false)
		pdig.fallback_font_size = 11
		pdig.set_number(i + 1)
		_pagination_root.add_child(pdig)
		_page_digits.append(pdig)

	_btn_scr_right = CACtrlButton.new(ID_SCR_RIGHT, Vector2(354.0, 528.0))
	_btn_scr_right.click_sound_wave = "Bt_c_Pop"
	_btn_scr_right.bind_sprite(null, [], Vector2(354.0, 528.0), ">", Vector2(32.0, 22.0), "blue", true)
	_btn_scr_right.command_triggered.connect(_on_command)
	_pagination_root.add_child(_btn_scr_right)


func _build_right_pane() -> void:
	# Character header banner (collapsed: Shop/S_CharaXX at (512, 0))
	_char_banner_img = CACtrlImage.new(0, Vector2(512.0, 0.0), Vector2(288.0, 174.0))
	add_child(_char_banner_img)

	# Expanded character selector panel (Shop/S_DlgSelecChar at (512, 0))
	_char_select_panel = Control.new()
	_char_select_panel.position = Vector2(512.0, 0.0)
	_char_select_panel.size = Vector2(288.0, 174.0)
	_char_select_panel.visible = false
	add_child(_char_select_panel)

	_char_select_bg = CACtrlImage.new(0, Vector2.ZERO, Vector2(288.0, 174.0))
	_char_select_bg.fallback_fill = Color(0.88, 0.95, 1.0, 0.95)
	_char_select_bg.fallback_border = Color(0.24, 0.56, 0.90, 0.90)
	_char_select_panel.add_child(_char_select_bg)

	_char_icon_tab_list.clear(true)
	_char_icon_btns.clear()
	_char_icon_tab_list.init_list(_char_select_panel)
	for idx in range(SHOP_CHAR_IDS.size()):
		var cid: int = SHOP_CHAR_IDS[idx]
		var col: int = idx % 7
		var row: int = int(idx / 7)
		var cpos := Vector2(16.0 + float(col) * 37.0, 28.0 + float(row) * 56.0)
		var cbtn := CACtrlButton.new(ID_CHAR_ICON_BASE + cid, cpos)
		cbtn.click_sound_wave = "Bt_c_Pop"
		cbtn.bind_sprite(null, [], cpos, CharacterCatalog.get_char_name_vn(cid).left(4), Vector2(34.0, 48.0), "blue", true)
		cbtn.command_triggered.connect(_on_command)
		_char_icon_tab_list.register_button(ID_CHAR_ICON_BASE + cid, cbtn)
		_char_icon_btns[cid] = cbtn
	_char_icon_tab_list.select_tab(ID_CHAR_ICON_BASE + preview_char_id, true, false)

	# Character toggle button 6100: (557, 5) collapsed <-> (557, 149) expanded
	_btn_char_toggle = CACtrlButton.new(ID_CHAR_TOGGLE, Vector2(557.0, 5.0))
	_btn_char_toggle.click_sound_wave = "Bt_c_Pop"
	_btn_char_toggle.bind_sprite(null, [], Vector2(557.0, 5.0), "▼ Chọn nhân vật", Vector2(190.0, 23.0), "blue", true)
	_btn_char_toggle.command_triggered.connect(_on_command)
	add_child(_btn_char_toggle)

	# CPortraitWnd at (529, 186, 108x148) — right-click rotates facing (sub_80555C -> sub_801E23)
	_portrait_click_area = Control.new()
	_portrait_click_area.position = Vector2(529.0, 186.0)
	_portrait_click_area.size = Vector2(108.0, 148.0)
	_portrait_click_area.tooltip_text = "Chuột phải để xoay nhân vật"
	_portrait_click_area.gui_input.connect(_on_portrait_gui_input)
	add_child(_portrait_click_area)

	_preview_avatar = CAGameSlotView.new("shop", false)
	_preview_avatar.position = Vector2(5.0, 0.0)
	_portrait_click_area.add_child(_preview_avatar)

	# CShopPlayWnd at (643, 199, 128x135) — auto-plays item preview actions (sub_80537D)
	_play_wnd_box = Control.new()
	_play_wnd_box.position = Vector2(643.0, 199.0)
	_play_wnd_box.size = Vector2(128.0, 135.0)
	_play_wnd_box.clip_contents = true
	add_child(_play_wnd_box)

	_preview_bomb_drawer = Node2D.new()
	_preview_bomb_drawer.position = Vector2(64.0, 92.0)
	_preview_bomb_drawer.draw.connect(_draw_shop_preview_bombs)
	_play_wnd_box.add_child(_preview_bomb_drawer)

	_preview_bomber_view = GOBomberView.new()
	_preview_bomber_view.position = Vector2(44.0, 108.0)
	_play_wnd_box.add_child(_preview_bomber_view)

	# ONLY 2 original preview buttons: 6102 Undo (528, 287) & 6101 Hide (528, 311)
	_btn_undo = CACtrlButton.new(ID_UNDO, Vector2(528.0, 287.0))
	_btn_undo.click_sound_wave = "Bt_c_Cancle"
	_btn_undo.bind_sprite(null, [], Vector2(528.0, 287.0), "Hoàn", Vector2(44.0, 22.0), "blue", true)
	_btn_undo.command_triggered.connect(_on_command)
	add_child(_btn_undo)

	_btn_hide = CACtrlButton.new(ID_HIDE, Vector2(528.0, 311.0))
	_btn_hide.click_sound_wave = "Bt_c_Cancle"
	_btn_hide.bind_sprite(null, [], Vector2(528.0, 311.0), "Ẩn", Vector2(44.0, 22.0), "blue", true)
	_btn_hide.command_triggered.connect(_on_command)
	add_child(_btn_hide)

	# 3 VN Balance Digit Rows (Shop/S_MoneyCount, sub_8011C5 / sub_806B85)
	_coupon_back_img = CACtrlImage.new(0, Vector2(621.0, 362.0))
	add_child(_coupon_back_img)

	_lucci_digits = ShopDigitStrip.new(Vector2(594.0, 365.0), Vector2(160.0, 18.0), true)
	_lucci_digits.fallback_color = Color(1.0, 0.92, 0.36)
	add_child(_lucci_digits)

	_cash_digits = ShopDigitStrip.new(Vector2(596.0, 399.0), Vector2(160.0, 18.0), true)
	_cash_digits.fallback_color = Color(0.74, 0.96, 1.0)
	add_child(_cash_digits)

	_point_digits = ShopDigitStrip.new(Vector2(596.0, 440.0), Vector2(160.0, 18.0), true)
	_point_digits.fallback_color = Color(0.84, 1.0, 0.72)
	add_child(_point_digits)

	# Action Buttons: 6104 Charge Cash (542, 482), 4002 Coupon (662, 485), 6107 Lucky (558, 526)
	_btn_charge_cash = CACtrlButton.new(ID_CHARGE_CASH, Vector2(542.0, 482.0))
	_btn_charge_cash.click_sound_wave = "Bt_c_Pop"
	_btn_charge_cash.bind_sprite(null, [], Vector2(542.0, 482.0), "Nạp Xu", Vector2(114.0, 32.0), "gold", true)
	_btn_charge_cash.command_triggered.connect(_on_command)
	add_child(_btn_charge_cash)

	_btn_coupon = CACtrlButton.new(ID_COUPON, Vector2(662.0, 485.0))
	_btn_coupon.click_sound_wave = "Bt_c_Pop"
	_btn_coupon.bind_sprite(null, [], Vector2(662.0, 485.0), "Coupon", Vector2(106.0, 28.0), "blue", true)
	_btn_coupon.command_triggered.connect(_on_command)
	add_child(_btn_coupon)

	_btn_lucky = CACtrlButton.new(ID_LUCKY, Vector2(558.0, 526.0))
	_btn_lucky.click_sound_wave = "Bt_c_Pop"
	_btn_lucky.bind_sprite(null, [], Vector2(558.0, 526.0), "Hộp May Mắn", Vector2(208.0, 32.0), "gold", true)
	_btn_lucky.command_triggered.connect(_on_command)
	add_child(_btn_lucky)


func _build_search_dialog_overlay() -> void:
	_search_dlg_root = Control.new()
	_search_dlg_root.position = Vector2(118.0, 178.0)
	_search_dlg_root.size = Vector2(286.0, 128.0)
	_search_dlg_root.visible = false
	add_child(_search_dlg_root)

	_search_dlg_bg = CACtrlImage.new(0, Vector2.ZERO, Vector2(286.0, 128.0))
	_search_dlg_bg.fallback_fill = Color(0.92, 0.97, 1.0, 0.96)
	_search_dlg_bg.fallback_border = Color(0.18, 0.50, 0.88, 0.95)
	_search_dlg_root.add_child(_search_dlg_bg)

	var title := CACtrlLabel.new(0, "TÌM KIẾM VẬT PHẨM")
	title.position = Vector2(16.0, 12.0)
	title.size = Vector2(254.0, 20.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.apply_outline_style(12, Color(1.0, 0.94, 0.50), Color(0.03, 0.14, 0.36), 2, HORIZONTAL_ALIGNMENT_CENTER)
	_search_dlg_root.add_child(title)

	_search_edit = CACtrlEdit.new(6190, 32, false)
	_search_edit.position = Vector2(20.0, 44.0)
	_search_edit.size = Vector2(246.0, 28.0)
	_search_edit.placeholder_text = "Nhập tên hoặc mã vật phẩm..."
	_search_edit.apply_orig_style(false, 11)
	_search_edit.text_submitted.connect(func(t: String) -> void:
		set_search_keyword(t)
		_search_dlg_root.visible = false
	)
	_search_dlg_root.add_child(_search_edit)

	_btn_search_ok = CACtrlButton.new(0, Vector2(24.0, 86.0))
	_btn_search_ok.bind_sprite(null, [], Vector2(24.0, 86.0), "Tìm kiếm", Vector2(82.0, 26.0), "gold", true)
	_btn_search_ok.pressed.connect(func() -> void:
		set_search_keyword(_search_edit.text)
		_search_dlg_root.visible = false
	)
	_search_dlg_root.add_child(_btn_search_ok)

	_btn_search_clear = CACtrlButton.new(0, Vector2(114.0, 86.0))
	_btn_search_clear.bind_sprite(null, [], Vector2(114.0, 86.0), "Xóa lọc", Vector2(72.0, 26.0), "blue", true)
	_btn_search_clear.pressed.connect(func() -> void:
		set_search_keyword("")
		_search_dlg_root.visible = false
	)
	_search_dlg_root.add_child(_btn_search_clear)

	_btn_search_close = CACtrlButton.new(0, Vector2(194.0, 86.0))
	_btn_search_close.bind_sprite(null, [], Vector2(194.0, 86.0), "Đóng", Vector2(68.0, 26.0), "red", true)
	_btn_search_close.pressed.connect(func() -> void: _search_dlg_root.visible = false)
	_search_dlg_root.add_child(_btn_search_close)


func _on_main_slot_selected(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= _main_slot_entries.size():
		return
	var si: ShopItem = _main_slot_entries[slot_idx].get("item", null) as ShopItem
	if si != null:
		_select_shop_item(si)


func _on_main_slot_gui_input(slot_idx: int, ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.pressed:
			var si: ShopItem = _main_slot_entries[slot_idx].get("item", null) as ShopItem
			if si == null:
				return
			if mb.button_index == MOUSE_BUTTON_LEFT:
				_select_shop_item(si)
			elif mb.button_index == MOUSE_BUTTON_RIGHT:
				_select_shop_item(si)
				gift_item_requested.emit(si)


func _on_normal_slot_selected(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= _normal_slot_entries.size():
		return
	var si: ShopItem = _normal_slot_entries[slot_idx].get("item", null) as ShopItem
	if si != null:
		_select_shop_item(si)


func _on_normal_slot_gui_input(slot_idx: int, ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev as InputEventMouseButton
		if mb.pressed:
			var si: ShopItem = _normal_slot_entries[slot_idx].get("item", null) as ShopItem
			if si == null:
				return
			if mb.button_index == MOUSE_BUTTON_LEFT:
				_select_shop_item(si)
			elif mb.button_index == MOUSE_BUTTON_RIGHT:
				_select_shop_item(si)
				gift_item_requested.emit(si)


func _on_global_bar_action(action_key: String) -> void:
	match action_key:
		"option":
			feature_dialog_requested.emit("option")
		"back":
			back_to_lobby_requested.emit()
		"exit":
			exit_game_requested.emit()
		"market", "magic_market":
			feature_dialog_requested.emit("user_market")
		"coupon_shop", "gachapon", "promo_basket", "promo_mmarble", "promo_marble_coin", "promo_big_luck_box", "promo_tl_shop":
			feature_dialog_requested.emit("special_market")
		"magic_box":
			feature_dialog_requested.emit("magic_box")
		"tournament":
			feature_dialog_requested.emit("ranking")
		"quest":
			feature_dialog_requested.emit("quest")
		"profile":
			feature_dialog_requested.emit("profile")
		"guild":
			feature_dialog_requested.emit("guild")
		"myitem":
			open_inventory_requested.emit()
		"guide":
			feature_dialog_requested.emit("guide")
		"messenger":
			feature_dialog_requested.emit("social")
		"plant_tree", "confused_fight", "confused_fight_alt_6021", "snowy_champ", "iam_boss", "sea_champion", "special_login", "attend_king", "big_event", "bnb_olympic", "quest_marble", "ca_hero", "level_bar", "capoint_bar", "follow_me", "level_jumping", "redeem_novice", "hi_lobby_square", "ca_quiz", "funfun_binggo":
			feature_dialog_requested.emit("event")


func _on_command(cid: int) -> void:
	# 1. Main tabs 5000..5004
	if _main_tab_btns.has(cid):
		select_main_tab(cid)
		return

	# 2. Pagination 4000 / 4001 / 4005..4009
	if cid == ID_SCR_LEFT:
		if current_page > 0:
			current_page -= 1
			_render_active_slot_list()
		return
	if cid == ID_SCR_RIGHT:
		var total_pages: int = maxi(1, int(ceil(float(filtered_items.size()) / float(ITEMS_PER_PAGE))))
		if current_page < total_pages - 1:
			current_page += 1
			_render_active_slot_list()
		return
	if cid >= ID_PAGE_BASE and cid < ID_PAGE_BASE + PAGE_BLOCK_SIZE:
		var block_start: int = int(current_page / PAGE_BLOCK_SIZE) * PAGE_BLOCK_SIZE
		var target_page: int = block_start + (cid - ID_PAGE_BASE)
		var total_pages: int = maxi(1, int(ceil(float(filtered_items.size()) / float(ITEMS_PER_PAGE))))
		if target_page < total_pages:
			current_page = target_page
			_render_active_slot_list()
		return

	# 3. CSlotListNormal Buy 5450..5459 & Rent 5650..5659
	if cid >= ID_NORMAL_BUY_BASE and cid < ID_NORMAL_BUY_BASE + ITEMS_PER_PAGE:
		var si_b: ShopItem = _normal_slot_entries[cid - ID_NORMAL_BUY_BASE].get("item", null) as ShopItem
		if si_b != null:
			_select_shop_item(si_b)
			if _can_purchase_with_upgrade_gate(si_b):
				buy_item_requested.emit(si_b)
		return
	if cid >= ID_NORMAL_RENT_BASE and cid < ID_NORMAL_RENT_BASE + ITEMS_PER_PAGE:
		var si_r: ShopItem = _normal_slot_entries[cid - ID_NORMAL_RENT_BASE].get("item", null) as ShopItem
		if si_r != null:
			_select_shop_item(si_r)
			if _can_purchase_with_upgrade_gate(si_r):
				rent_item_requested.emit(si_r)
		return

	# 4. CSlotListMain Buy 5750..5759 & Rent 5806..5809
	if cid >= ID_MAIN_BUY_BASE and cid < ID_MAIN_BUY_BASE + 10:
		var si_mb: ShopItem = _main_slot_entries[cid - ID_MAIN_BUY_BASE].get("item", null) as ShopItem
		if si_mb != null:
			_select_shop_item(si_mb)
			if _can_purchase_with_upgrade_gate(si_mb):
				buy_item_requested.emit(si_mb)
		return
	if cid >= ID_MAIN_RENT_BASE + 6 and cid < ID_MAIN_RENT_BASE + 10:
		var si_mr: ShopItem = _main_slot_entries[cid - ID_MAIN_RENT_BASE].get("item", null) as ShopItem
		if si_mr != null:
			_select_shop_item(si_mr)
			if _can_purchase_with_upgrade_gate(si_mr):
				rent_item_requested.emit(si_mr)
		return

	# 5. Character icon buttons 6000 + char_id (sub_8028A2)
	if cid >= ID_CHAR_ICON_BASE and cid < ID_CHAR_TOGGLE:
		var target_char: int = cid - ID_CHAR_ICON_BASE
		preview_char_id = target_char
		if ctx != null:
			preview_loadout = ctx.get_active_cosmetic_loadout(preview_char_id).duplicate(true)
		char_selector_expanded = false
		_sync_char_selector_ui()
		_apply_preview_visuals()
		current_page = 0
		rebuild_catalog_view()
		return

	# 6. Direct Stage Controls
	match cid:
		ID_FILTER_CASH:
			set_currency_filter(ShopItem.CURRENCY_CASH)
		ID_FILTER_LUCCI:
			set_currency_filter(ShopItem.CURRENCY_LUCCI)
		ID_COUPON:
			toggle_coupon_mode()
		ID_CHAR_TOGGLE:
			char_selector_expanded = not char_selector_expanded
			_sync_char_selector_ui()
		ID_HIDE:
			_hide_preview()
		ID_UNDO:
			_undo_preview()
		ID_SEARCH:
			search_dialog_requested.emit()
			if _search_dlg_root != null:
				_search_dlg_root.visible = not _search_dlg_root.visible
				if _search_dlg_root.visible and _search_edit != null:
					_search_edit.grab_focus()
		ID_CHARGE_CASH:
			charge_cash_requested.emit()
		ID_LUCKY, ID_LUCKY_BASKET:
			lucky_box_requested.emit()


func _can_purchase_with_upgrade_gate(si: ShopItem) -> bool:
	if si == null or shop_stage_sim == null:
		return true
	if ctx != null and ctx.item_inventory != null and ctx.user_inventory_man != null:
		ctx.sync_inventory_managers()
		shop_stage_sim.inventory_man = ctx.user_inventory_man
	var tup: Dictionary = _resolve_shop_item_tuple(si)
	var gate: Dictionary = shop_stage_sim.can_purchase_item(
		int(tup["item_type"]),
		int(tup["item_char_id"]),
		preview_char_id
	)
	if not bool(gate.get("ok", true)):
		var skin: String = str(gate.get("notice_skin", ""))
		if _marquee_lbl != null:
			_marquee_lbl.text = "Cần nâng cấp nhân vật trước khi mua (%s)." % skin
		if ctx != null:
			ctx.emit_ui_sound("Bt_c_Cancle")
		return false
	return true

