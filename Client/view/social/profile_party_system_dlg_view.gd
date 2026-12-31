# @orig_class: CMyPageDialog, CMyPageWnd, CPetWnd
# @port_phase: P5_SOCIAL_MODES
class_name ProfilePartySystemDlgView
extends CAUIPanel

# Authentic C++ port of CMyPageDialog (ca_part1.c: sub_812697..sub_812A31),
# CMyPageWnd (ca_part2.c: sub_955218..sub_95BED0), and CPetWnd (ca_part2.c: sub_95D94F..sub_95E772).
# Zero StyleBoxFlat/draw_rect fallbacks: missing Assets keep labels, hitboxes, and coordinates intact.

signal emotion_triggered(emote_code: String)
signal auto_match_requested(mode_label: String)
signal item_equipped_changed(item_sn: int, equipped: bool)
signal dialog_closed

# CMyPageWnd control IDs (ca_part2.c: sub_95AF99, sub_95A8EB, sub_959F13, sub_95863D)
const ID_BTN_CLOSE: int = 4500            # MyInfo/MP_BtExit @ (54, 490)
const ID_CHK_LEFT_1: int = 4501           # Etc/BtCheckBox @ (112, 390)
const ID_CHK_LEFT_2: int = 4502           # Etc/BtCheckBox @ (157, 390)
const ID_CHK_LEFT_3: int = 4512           # Etc/BtCheckBox @ (184, 390)
const ID_BTN_BUY_INVEN: int = 4503        # MyInfo/MP_BtBuyBag @ (504, 486)
const ID_BTN_SELECT_CHAR: int = 4504      # MyInfo/MP_BtSelChaDown @ (21, 73) / open (21, 445)
const ID_EDIT_LEFT_1: int = 4507          # (119, 340, 90, 12)
const ID_EDIT_LEFT_2: int = 4508          # (119, 366, 90, 14)
const ID_BTN_GUILD_ACTION: int = 4509     # MyInfo/MP_TabBar-Guildsearch @ (460, 81)
const ID_BTN_SEARCH_INVEN: int = 4511     # MyInfo/MP_BtSearchItem @ (242, 43)
const ID_CHAR_SLOT_BASE: int = 4600       # 4600..4609 (2x5 grid)
const ID_TAB_MAIN_BASE: int = 4700        # 4700=THÔNG TIN, 4701=VẬT PHẨM, 4702=HỘI NHÓM
const ID_SUBTAB_BASE: int = 4703          # 4703..4708 (Info), 4709..4713 (Item), 4714..4717 (Guild)
const ID_CHK_LADDER_SHOW: int = 4800      # (499, 326)
const ID_BTN_ITEM_CAT_BASE: int = 5100    # 5100..5103 (sub_8116E1)

# CInventoryWndNew pager IDs (ca_part2.c: sub_88E9F7, a8 == 0)
const ID_INV_PAGE_BASE: int = 6000        # 6000..6004 (01..05)
const ID_INV_PAGE_PREV: int = 6010        # Etc/BtItemBagLeft @ (258, 488)
const ID_INV_PAGE_NEXT: int = 6011        # Etc/BtItemBagRight @ (474, 488)

# Sub-tab 3 (CMyInfoWnd / sub_817366, sub_8152AB, ca_part1.c:863140-863487)
const ID_BTN_CHANGE_PWD: int = 8000       # (314, 487)
const ID_CHK_SHOW_PROFILE: int = 8001     # (412, 232)
const ID_BTN_TAB_LADDER: int = 8008       # (247, 349)
const ID_BTN_TAB_WINNING: int = 8009      # (297, 349)
const ID_BTN_MON_RANK: int = 8010         # (324, 452)
const ID_BTN_BATTLE_RANK: int = 8011      # (477, 452)
const ID_EDIT_PROFILE_INTRO: int = 8012   # (348, 179, 200, 40), max 90 chars
const ID_EDIT_PROFILE_TITLE: int = 8013   # (269, 130, 274, 29)

# CPetWnd control IDs (ca_part2.c: sub_95E257, sub_95E503, sub_95E772)
const ID_PET_UPGRADE: int = 90000         # (108, 14)
const ID_PET_FEED: int = 90001            # (19, 201)
const ID_PET_UNSEAL: int = 90002          # (19, 201)
const ID_PET_LIMITLESS: int = 90003       # (87, 201)
const ID_PET_NAME_EDIT: int = 90004       # (19, 57, 138, 17)
const ID_PET_LIMITLESS_LBL: int = 90005   # (24, 206, 124, 30)
const ID_PET_PAGE_BASE: int = 90010       # 90010..90011 (01..02)
const ID_PET_PAGE_PREV: int = 90020       # Etc/BtItemBagLeft @ (18, 377)
const ID_PET_PAGE_NEXT: int = 90021       # Etc/BtItemBagRight @ (131, 377)

# Dialog sizes matching MP_Stage (~598x530) and MP_Stage_Pet (~174x415, accommodates 2x2 bag + pager)
const FALLBACK_MYPAGE_SIZE: Vector2 = Vector2(598.0, 530.0)
const FALLBACK_PET_SIZE: Vector2 = Vector2(174.0, 415.0)

# C++ palette (ca_part2.c:228367-228370, ca_part1.c:862083-862084)
const COL_LEFT_LABEL: Color = Color(119.0 / 255.0, 236.0 / 255.0, 1.0, 1.0)
const COL_LEFT_LABEL_OUT: Color = Color(0.0, 86.0 / 255.0, 161.0 / 255.0, 1.0)
const COL_LEFT_VAL: Color = Color(198.0 / 255.0, 247.0 / 255.0, 1.0, 1.0)
const COL_LEFT_VAL_OUT: Color = Color(0.0, 94.0 / 255.0, 193.0 / 255.0, 1.0)
const COL_VALUE_WHITE: Color = Color(1.0, 1.0, 1.0, 1.0)
const COL_VALUE_OUT: Color = Color(0.0, 105.0 / 255.0, 189.0 / 255.0, 1.0)
const COL_PET_LIMIT: Color = Color(13.0 / 255.0, 223.0 / 255.0, 1.0, 1.0)
const COL_PET_LIMIT_OUT: Color = Color(0.0, 61.0 / 255.0, 161.0 / 255.0, 1.0)
const COL_GOLD_GREEN: Color = Color(108.0 / 255.0, 248.0 / 255.0, 92.0 / 255.0, 1.0)
const COL_GOLD_OUT: Color = Color(10.0 / 255.0, 68.0 / 255.0, 18.0 / 255.0, 1.0)
const COL_TAB_ORANGE: Color = Color(1.0, 166.0 / 255.0, 48.0 / 255.0, 1.0)
const COL_TAB_ORANGE_OUT: Color = Color(132.0 / 255.0, 46.0 / 255.0, 0.0, 1.0)
const COL_SUBTAB_YELLOW: Color = Color(1.0, 234.0 / 255.0, 118.0 / 255.0, 1.0)

# C++ 2x5 character slot positions (ca_part2.c:232322-232342)
const CHAR_SLOT_POS: Array[Vector2] = [
	Vector2(25.0, 79.0), Vector2(120.0, 79.0),
	Vector2(25.0, 145.0), Vector2(120.0, 145.0),
	Vector2(25.0, 211.0), Vector2(120.0, 211.0),
	Vector2(25.0, 277.0), Vector2(120.0, 277.0),
	Vector2(25.0, 343.0), Vector2(120.0, 343.0),
]

const MYINFO_SUBTAB_DEFS: Array[Dictionary] = [
	{"id": 3, "label": "Hồ sơ"},
	{"id": 4, "label": "Cặp đôi"},
	{"id": 5, "label": "Bang hội"},
	{"id": 6, "label": "Đấu hạng"},
	{"id": 7, "label": "Thắng"},
	{"id": 8, "label": "Danh hiệu"},
]

const MYITEM_SUBTAB_DEFS: Array[Dictionary] = [
	{"id": 9, "label": "Thẻ"},
	{"id": 10, "label": "Vật dụng"},
	{"id": 11, "label": "Trang bị"},
	{"id": 12, "label": "Biểu cảm"},
	{"id": 13, "label": "Ô chứa"},
]

const MYGUILD_SUBTAB_DEFS: Array[Dictionary] = [
	{"id": 14, "label": "Thông tin"},
	{"id": 15, "label": "Thành viên"},
	{"id": 16, "label": "Bảng tin"},
	{"id": 17, "label": "Quản lý"},
]

# CMyPageWnd inventory bag grid from sub_88E9F7 (ca_part2.c:227910: 4x2, cell 61x54, dx=72, dy=59)
const INV_GRID_ORIGIN: Vector2 = Vector2(260.0, 368.0)
const INV_GRID_COLS: int = 4
const INV_GRID_ROWS: int = 2
const INV_CELL_SIZE: Vector2 = Vector2(64.0, 54.0)
const INV_STEP: Vector2 = Vector2(72.0, 58.0)
const INV_PAGE_COUNT: int = 5

# CPetWnd embedded bag grid from sub_95E772 -> sub_88E9F7 (ca_part2.c:234570: 2x2, 2 pages)
const PET_GRID_ORIGIN: Vector2 = Vector2(15.0, 256.0)
const PET_GRID_COLS: int = 2
const PET_GRID_ROWS: int = 2
const PET_STEP: Vector2 = Vector2(72.0, 59.0)
const PET_PAGE_COUNT: int = 2

const FACING_KEYS: Array[String] = ["Left", "Up", "Right", "Down"] # GOAvatar.DIR_LEFT=0, DIR_UP=1, DIR_RIGHT=2, DIR_DOWN=3
# CEmotionPopupDlg control IDs (ca_part1.c:859446-859473, 859838-859939)
const ID_EMOTE_POPUP_EDIT: int = 8000
const CMD_EMOTE_POPUP_OK: int = 8001
const ID_EMOTE_POPUP_CANCEL: int = 2
const CMD_EMOTE_POPUP_NONE: int = 8002
const CMD_EMOTE_POPUP_PREV: int = 8003
const CMD_EMOTE_POPUP_NEXT: int = 8004
const ID_EMOTE_POPUP_TIP: int = 8005

var ctx: AppContext = null
var img_lib: CAImageLib = null
var icon_renderer: CAIconRenderer = null
var sim_dialog: MyPageDialog = null

var active_main_tab: int = 0   # 0=THÔNG TIN, 1=VẬT PHẨM, 2=HỘI NHÓM
var active_sub_tab: int = 3
var profile_record_mode: int = ID_BTN_TAB_LADDER
var char_selector_open: bool = false
var selected_item: UserItem = null
var visible_items: Array[UserItem] = []
var _visible_item_entries: Array[Dictionary] = []

var _mypage_panel: CAUIPanel = null
var _pet_panel: CAUIPanel = null
var _mypage_size: Vector2 = FALLBACK_MYPAGE_SIZE
var _pet_size: Vector2 = FALLBACK_PET_SIZE

# Verified sprites from assets_compact.txt
var _spr_tabbar_info: CAImageResource = null
var _spr_tabbar_item: CAImageResource = null
var _spr_tabbar_guild: CAImageResource = null
var _spr_bar_myinfo: CAImageResource = null
var _spr_bar_myitem: CAImageResource = null
var _spr_bar_sub_tap: CAImageResource = null
var _spr_exp_bar: CAImageResource = null
var _spr_char_sel_bg: CAImageResource = null
var _spr_char_memo_bg: CAImageResource = null
var _spr_char_sel_zero: CAImageResource = null
var _spr_sub_back_profile: CAImageResource = null
var _spr_sub_back_record: CAImageResource = null
var _spr_sub_back_record_win: CAImageResource = null
var _spr_sub_back_couple: CAImageResource = null
var _spr_sub_back_guild: CAImageResource = null
var _spr_sub_back_ladder: CAImageResource = null
var _spr_sub_back_win: CAImageResource = null
var _spr_sub_back_title: CAImageResource = null
var _spr_sub_back_item: CAImageResource = null
var _spr_sub_back_chara: CAImageResource = null
var _spr_sub_back_emote: CAImageResource = null
var _spr_sub_back_present: CAImageResource = null
var _spr_sub_back_slot: CAImageResource = null
var _spr_item_back: CAImageResource = null
var _spr_mp_img: CAImageResource = null
var _spr_mp_ico_new: CAImageResource = null
var _spr_s_icon_time: CAImageResource = null
var _spr_s_icon_rent: CAImageResource = null
var _spr_scr_num_back: CAImageResource = null
var _spr_s_scr_num: CAImageResource = null
var _spr_money_count: CAImageResource = null
var _spr_money_lucci: CAImageResource = null
var _spr_pet_lock: CAImageResource = null
var _spr_pet_heart: CAImageResource = null

# Left column avatar preview & controls
var _has_mypage_bg: bool = false
var _has_pet_bg: bool = false
var _avatar_view: CAGameSlotView = null
var _avatar_hitbox: AvatarPreviewHitbox = null
var _avatar_header_lbl: CACtrlLabel = null
var _mypage_bg_draw: Control = null
var _id_deco_anim_tick: int = -1
var _title_lbl: CACtrlLabel = null
var _lucci_title_lbl: CACtrlLabel = null
var _lucci_val_lbl: CACtrlLabel = null
var _main_tab_list: CATabList = CATabList.new() # CTabList (sub_9077FD)
var _main_tab_btns: Array[CACtrlButton] = []
var _subtab_list: CATabWithTextList = CATabWithTextList.new() # CTabWithTextList (sub_9078AF)
var _subtab_btns: Array[CACtrlButton] = []
var _left_chk_1: CACtrlToggle = null
var _left_chk_2: CACtrlToggle = null
var _left_chk_3: CACtrlToggle = null
var _left_edit_1: CACtrlEdit = null
var _left_edit_2: CACtrlEdit = null
var _left_birthday_lbl: CACtrlLabel = null
var _left_lvl_lbl: CACtrlLabel = null
var _btn_close: CACtrlButton = null
var _btn_sel_char: CACtrlButton = null
var _btn_buy_inven: CACtrlButton = null
var _btn_search_inven: CACtrlButton = null
var _btn_guild_act: CACtrlButton = null
var _search_edit: CACtrlEdit = null
var _search_bar_visible: bool = false
var _inv_pager_fg: Control = null

# Character selector overlay (sub_95863D / sub_957855)
var _char_sel_layer: Control = null
var _char_sel_tab_list: CATabList = CATabList.new() # CMyPageWnd this+28177 (CTabList sub_9077FD)
var _char_slot_btns: Array[CACtrlButton] = []

# Left column labels
var _left_lbls: Array[CACtrlLabel] = []
var _left_id_val: CACtrlLabel = null

# Sub-tab 3 (CMyInfoWnd) controls
var _pane_profile: Control = null
var _profile_title_lbl: CACtrlLabel = null
var _profile_edit_intro: CACtrlMultiEdit = null
var _profile_chk_show: CACtrlToggle = null
var _profile_lbl_show: CACtrlLabel = null
var _profile_btn_ladder: CACtrlButton = null
var _profile_btn_winning: CACtrlButton = null
var _profile_btn_mon_rank: CACtrlButton = null
var _profile_btn_bat_rank: CACtrlButton = null
var _profile_btn_chg_pwd: CACtrlButton = null
var _profile_field_lbls: Array[CACtrlLabel] = []
var _profile_value_lbls: Array[CACtrlLabel] = []
var _profile_mon_rank_val: CACtrlLabel = null
var _profile_bat_rank_val: CACtrlLabel = null

# Tab 1 (MyItem) controls
var _pane_item: Control = null
var _item_cat_btns: Array[CACtrlButton] = []
var _chk_ladder_show: CACtrlToggle = null
var _inv_slot_nodes: Array[CACtrlSlotLayout] = []
var _inv_page_prev_btn: CACtrlButton = null
var _inv_page_next_btn: CACtrlButton = null
var _inv_page_btns: Array[CACtrlButton] = []

# CMyPageCharaWnd (subtab 11 - 4x3 = 12 slots)
var _chara_slots_root: Control = null
var _chara_slot_nodes: Array[CACtrlSlotLayout] = []
var _chara_slot_lbls: Array[CACtrlLabel] = []
# SUBTAB_PRESENT (subtab 9 - The): simulated server packet for CShopItemMan::OnPacketPremiumItemList (sub_8B141B, 0x8B141B)
# Exact 12-slot rects from dword_E464C0 (0x8285FC); sprites Item/Premiun_item_000..011 (sub_82AF39 / sub_82B064)
const CARD_SLOT_ORIGIN: Vector2 = Vector2(263.0, 134.0)
const CARD_SLOT_STEP: Vector2 = Vector2(72.0, 75.0)
const CARD_SLOT_SIZE: Vector2 = Vector2(65.0, 58.0)
const CARD_SLOT_COUNT: int = 12
const DEFAULT_PREMIUM_CARD_PACKET: Array[Dictionary] = [
	{"slot_idx": 0, "sprite": "Item/Premiun_item_000", "item_code": "Item/Premium"},
	{"slot_idx": 1, "sprite": "Item/Premiun_item_001", "item_code": "Item/SuperChief"},
	{"slot_idx": 2, "sprite": "Item/Premiun_item_002", "item_code": "Item/BanReflex"},
	{"slot_idx": 3, "sprite": "Item/Premiun_item_003", "item_code": "Item/DoubleLucci"},
	{"slot_idx": 4, "sprite": "Item/Premiun_item_004", "item_code": "Item/DoubleExp"},
	{"slot_idx": 5, "sprite": "Item/Premiun_item_005", "item_code": "Item/Couple"},
	{"slot_idx": 6, "sprite": "Item/Premiun_item_006", "item_code": "Item/NiddlePlus"},
	{"slot_idx": 7, "sprite": "Item/Premiun_item_007", "item_code": "Item/AdvMotionBlur"},
	{"slot_idx": 8, "sprite": "Item/Premiun_item_008", "item_code": "Item/RoomTicket"},
	{"slot_idx": 9, "sprite": "Item/Premiun_item_009", "item_code": "Item/ResurrectionTicket"},
	{"slot_idx": 10, "sprite": "Item/Premiun_item_010", "item_code": "Item/UserTitle"},
	{"slot_idx": 11, "sprite": "Item/Premiun_item_011", "item_code": "Item/RescueCoinPlus"},
]
var _card_slots_root: Control = null
var _card_slot_bg_draw: Control = null
var _card_slot_sprites: Array[CAImageResource] = []
var _card_slot_nodes: Array[CACtrlSlotLayout] = []
var _card_slot_items: Array[UserItem] = []
var _card_slot_owned: Array[UserItem] = []
var _card_selected_slot_idx: int = -1
# SUBTAB_ITEM (subtab 10) equipped starter belt slots (1..6 cross boxes) + center avatar (CItemWnd CGOAvatar)
var _item_belt_slots_root: Control = null
var _item_belt_slot_nodes: Array[CACtrlSlotLayout] = []
var _item_center_avatar_view: CAAvatarRenderer = null
var _btn_unlock_item_block: Button = null

# CEmotionWnd & CEmotionPopupDlg (subtab 12)
var _emote_slots_root: Control = null
var _emote_slot_nodes: Array[CACtrlSlotLayout] = []
var _emote_slot_lbls: Array[CACtrlLabel] = []
var _selected_emote_slot: int = 0
var _emote_popup_panel: CAUIPanel = null
var _emote_popup_bg_draw: Control = null
var _emote_popup_tip_lbl: CACtrlLabel = null
var _emote_popup_hdr_0: CACtrlLabel = null
var _emote_popup_slot_lbl: CACtrlLabel = null
var _emote_popup_hdr_1: CACtrlLabel = null
var _emote_popup_slots: Array[CACtrlSlotLayout] = []
var _emote_popup_page_lbl: CACtrlLabel = null
var _emote_popup_macro_edit: CACtrlEdit = null
var _emote_popup_btn_ok: CACtrlButton = null
var _emote_popup_btn_cancel: CACtrlButton = null
var _emote_popup_btn_none: CACtrlButton = null
var _emote_popup_btn_prev: CACtrlButton = null
var _emote_popup_btn_next: CACtrlButton = null
var _spr_emote_popup_pagenum: CAImageResource = null
var _emote_popup_items: Array[UserItem] = []
var _emote_popup_page: int = 0
var _emote_popup_chosen_id: int = 0
var _emote_popup_editing_slot: int = 0

# CSlotDecoWnd (subtab 13 - 5x2 = 10 slots)
var _deco_slots_root: Control = null
var _deco_slot_nodes: Array[CACtrlSlotLayout] = []
var _deco_slot_lbls: Array[CACtrlLabel] = []

# CPetWnd controls & docked 2x2 pet inventory
var _pet_bg_draw: Control = null
var _pet_btn_upgrade: CACtrlButton = null
var _pet_btn_feed: CACtrlButton = null
var _pet_btn_unseal: CACtrlButton = null
var _pet_btn_limitless: CACtrlButton = null
var _pet_name_edit: CACtrlLabel = null
var _pet_limitless_lbl: CACtrlLabel = null
var _pet_affection_lbl: CACtrlLabel = null
var _pet_slot_nodes: Array[CACtrlSlotLayout] = []
var _pet_page_prev_btn: CACtrlButton = null
var _pet_page_next_btn: CACtrlButton = null
var _pet_page_btns: Array[CACtrlButton] = []
var _pet_pager_fg: Control = null
var _pet_page_index: int = 0


class AvatarPreviewHitbox extends Control:
	signal right_clicked
	signal item_dropped(payload: Dictionary)
	var accept_drop: bool = false

	func _init(p_rect: Rect2, p_accept_drop: bool = false) -> void:
		position = p_rect.position
		size = p_rect.size
		custom_minimum_size = p_rect.size
		accept_drop = p_accept_drop
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT:
				right_clicked.emit()
				accept_event()

	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		if not accept_drop or not (data is Dictionary):
			return false
		return str((data as Dictionary).get("tag", "")) == "mypage_inv"

	func _drop_data(_at_position: Vector2, data: Variant) -> void:
		if _can_drop_data(Vector2.ZERO, data):
			item_dropped.emit((data as Dictionary).duplicate(true))


func _init() -> void:
	super._init(9950, Vector2.ZERO, Vector2(800.0, 600.0))
	visible = false
	draw_fallback_frame = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_ensure_sim_windows()
	_build_ui()
	command_received.connect(_on_command)


func _ensure_sim_windows() -> void:
	if sim_dialog == null:
		sim_dialog = MyPageDialog.new()


func _build_ui() -> void:
	# Left window: CPetWnd (ca_part2.c: sub_95D94F / sub_95E772)
	_pet_panel = CAUIPanel.new(90000, Vector2.ZERO, _pet_size)
	_pet_panel.draw_fallback_frame = false
	add_child(_pet_panel)

	_pet_bg_draw = Control.new()
	_pet_bg_draw.position = Vector2.ZERO
	_pet_bg_draw.size = _pet_size
	_pet_bg_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pet_bg_draw.draw.connect(_draw_pet_overlays)
	_pet_panel.add_child(_pet_bg_draw)

	_pet_btn_upgrade = _make_orig_btn(ID_PET_UPGRADE, Vector2(108.0, 14.0), Vector2(54.0, 22.0), "Nâng cấp")
	_pet_panel.add_child(_pet_btn_upgrade)

	_pet_name_edit = CACtrlLabel.new(ID_PET_NAME_EDIT, "")
	_pet_name_edit.set_orig_rect(19.0, 57.0, 138.0, 17.0)
	_pet_name_edit.apply_outline_style(11, COL_VALUE_WHITE, Color(0.0, 49.0 / 255.0, 135.0 / 255.0, 1.0), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	_pet_panel.add_child(_pet_name_edit)

	_pet_affection_lbl = CACtrlLabel.new(90006, "YÊU THƯƠNG")
	_pet_affection_lbl.set_orig_rect(18.0, 164.0, 138.0, 14.0)
	_pet_affection_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pet_affection_lbl.apply_outline_style(9, COL_LEFT_LABEL, COL_LEFT_LABEL_OUT)
	_pet_panel.add_child(_pet_affection_lbl)

	_pet_btn_feed = _make_orig_btn(ID_PET_FEED, Vector2(19.0, 201.0), Vector2(62.0, 22.0), "CHO ĂN")
	_pet_panel.add_child(_pet_btn_feed)

	_pet_btn_unseal = _make_orig_btn(ID_PET_UNSEAL, Vector2(19.0, 201.0), Vector2(62.0, 22.0), "MỞ ẤN")
	_pet_btn_unseal.visible = false
	_pet_panel.add_child(_pet_btn_unseal)

	_pet_btn_limitless = _make_orig_btn(ID_PET_LIMITLESS, Vector2(87.0, 201.0), Vector2(68.0, 22.0), "VĨNH VIỄN")
	_pet_panel.add_child(_pet_btn_limitless)

	_pet_limitless_lbl = CACtrlLabel.new(ID_PET_LIMITLESS_LBL, "")
	_pet_limitless_lbl.set_orig_rect(20.0, 204.0, 134.0, 32.0)
	_pet_limitless_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pet_limitless_lbl.apply_outline_style(10, COL_PET_LIMIT, COL_PET_LIMIT_OUT, 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	_pet_limitless_lbl.visible = false
	_pet_panel.add_child(_pet_limitless_lbl)

	# Embedded 2x2 Pet bag slots (sub_95E772: (15, 256), dx=72, dy=59, cell 61x54)
	_pet_slot_nodes.clear()
	for r: int in range(PET_GRID_ROWS):
		for c: int in range(PET_GRID_COLS):
			var pidx: int = r * PET_GRID_COLS + c
			var pslot := CACtrlSlotLayout.new(pidx, INV_CELL_SIZE)
			pslot.no_fallback_draw = true
			pslot.slot_mode = 5
			pslot.position = PET_GRID_ORIGIN + Vector2(float(c) * PET_STEP.x, float(r) * PET_STEP.y)
			pslot.slot_clicked.connect(func(s_idx: int, _iid: int) -> void:
				_on_pet_bag_slot_clicked(s_idx, false)
			)
			pslot.slot_double_clicked.connect(func(s_idx: int, _iid: int) -> void:
				_on_pet_bag_slot_clicked(s_idx, true)
			)
			_pet_panel.add_child(pslot)
			_pet_slot_nodes.append(pslot)

	_pet_page_prev_btn = _make_orig_btn(ID_PET_PAGE_PREV, Vector2(18.0, 377.0), Vector2(22.0, 20.0), "<")
	_pet_panel.add_child(_pet_page_prev_btn)
	_pet_page_btns.clear()
	for p: int in range(PET_PAGE_COUNT):
		var pb := _make_orig_btn(ID_PET_PAGE_BASE + p, Vector2(54.0 + float(p) * 34.0, 378.0), Vector2(28.0, 20.0), "")
		pb.tooltip_text = "%02d" % (p + 1)
		pb.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		_pet_panel.add_child(pb)
		_pet_page_btns.append(pb)
	_pet_page_next_btn = _make_orig_btn(ID_PET_PAGE_NEXT, Vector2(131.0, 377.0), Vector2(22.0, 20.0), ">")
	_pet_panel.add_child(_pet_page_next_btn)

	_pet_pager_fg = Control.new()
	_pet_pager_fg.position = Vector2.ZERO
	_pet_pager_fg.size = _pet_size
	_pet_pager_fg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pet_pager_fg.draw.connect(_draw_pet_pager_fg)
	_pet_panel.add_child(_pet_pager_fg)

	# Right window: CMyPageWnd (ca_part2.c: sub_95B832)
	_mypage_panel = CAUIPanel.new(9950, Vector2.ZERO, _mypage_size)
	_mypage_panel.draw_fallback_frame = false
	add_child(_mypage_panel)

	_mypage_bg_draw = Control.new()
	_mypage_bg_draw.position = Vector2.ZERO
	_mypage_bg_draw.size = _mypage_size
	_mypage_bg_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mypage_bg_draw.draw.connect(_draw_mypage_overlays)
	_mypage_panel.add_child(_mypage_bg_draw)

	# Window title 'CÁ NHÂN' (visible when MP_Stage sprite absent)
	_title_lbl = CACtrlLabel.new(4499, "CÁ NHÂN")
	_title_lbl.set_orig_rect(22.0, 26.0, 160.0, 24.0)
	_title_lbl.apply_outline_style(15, COL_VALUE_WHITE, COL_VALUE_OUT)
	_mypage_panel.add_child(_title_lbl)

	# Top-right main tabs: THÔNG TIN | VẬT PHẨM | HỘI NHÓM (CTabList)
	_main_tab_list.clear(true)
	_main_tab_btns.clear()
	_main_tab_list.init_list(_mypage_panel)
	var main_titles: Array[String] = ["THÔNG TIN", "VẬT PHẨM", "HỘI NHÓM"]
	for i: int in range(3):
		var tb := _make_orig_btn(ID_TAB_MAIN_BASE + i, Vector2(310.0 + float(i) * 84.0, 27.0), Vector2(84.0, 49.0), main_titles[i])
		tb.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		_main_tab_list.register_button(ID_TAB_MAIN_BASE + i, tb)
		_main_tab_btns.append(tb)
	_main_tab_list.select_tab(ID_TAB_MAIN_BASE + active_main_tab, true, false)

	# Magnifier search button (4511 @ (242, 43)) left of tabs
	_btn_search_inven = _make_orig_btn(ID_BTN_SEARCH_INVEN, Vector2(242.0, 43.0), Vector2(56.0, 24.0), "Tìm")
	_mypage_panel.add_child(_btn_search_inven)

	# Search edit (toggled by 4511, positioned cleanly above search button & left of tabs)
	_search_edit = CACtrlEdit.new(4513, 32, false)
	_search_edit.no_fallback_draw = true
	_search_edit.set_orig_rect(184.0, 19.0, 120.0, 20.0)
	_search_edit.apply_orig_style(true, 10)
	_search_edit.placeholder_text = "Tìm vật phẩm..."
	_search_edit.visible = false
	_search_edit.text_changed.connect(func(new_txt: String) -> void:
		_ensure_sim_windows()
		sim_dialog.my_page_wnd.item_search_query = new_txt
		sim_dialog.my_page_wnd.item_page_index = 0
		_refresh_item_pane()
	)
	_mypage_panel.add_child(_search_edit)

	# Left column: CHỌN NHÂN VẬT dropdown (4504 @ (21, 73))
	_btn_sel_char = _make_orig_btn(ID_BTN_SELECT_CHAR, Vector2(21.0, 73.0), Vector2(204.0, 38.0), "CHỌN NHÂN VẬT")
	_mypage_panel.add_child(_btn_sel_char)

	# Avatar preview (ca_part2.c sub_95899F: 98x98 @ (73, 155), no extra banner or ID bar)
	_avatar_view = CAGameSlotView.new("myinfo", false, "bottom")
	_avatar_view.position = Vector2(73.0, 155.0)
	_avatar_view.size = Vector2(98.0, 98.0)
	_mypage_panel.add_child(_avatar_view)

	_avatar_header_lbl = CACtrlLabel.new(4519, "")
	_avatar_header_lbl.set_orig_rect(80.0, 121.0, 102.0, 22.0)
	_avatar_header_lbl.clip_text = true
	_avatar_header_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_avatar_header_lbl.apply_outline_style(10, COL_VALUE_WHITE, COL_VALUE_OUT, 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	_mypage_panel.add_child(_avatar_header_lbl)

	_avatar_hitbox = AvatarPreviewHitbox.new(Rect2(_avatar_view.position, _avatar_view.size), false)
	_avatar_hitbox.tooltip_text = "Chuột phải để xoay hướng nhân vật"
	_avatar_hitbox.right_clicked.connect(_rotate_avatar_preview)
	_mypage_panel.add_child(_avatar_hitbox)

	# VÀNG (Lucci) bar (dark recessed gold cell sits around y=300..324, caption baked in MP_Stage)
	_lucci_title_lbl = CACtrlLabel.new(4515, "VÀNG")
	_lucci_title_lbl.set_orig_rect(26.0, 302.0, 56.0, 18.0)
	_lucci_title_lbl.apply_outline_style(11, COL_LEFT_LABEL, COL_LEFT_LABEL_OUT)
	_mypage_panel.add_child(_lucci_title_lbl)

	_lucci_val_lbl = CACtrlLabel.new(4516, "0")
	_lucci_val_lbl.set_orig_rect(49.0, 303.0, 156.0, 18.0)
	_lucci_val_lbl.apply_outline_style(12, Color(0.32, 1.0, 0.28, 1.0), Color(0.02, 0.22, 0.04, 1.0), 2, HORIZONTAL_ALIGNMENT_RIGHT, VERTICAL_ALIGNMENT_CENTER)
	_mypage_panel.add_child(_lucci_val_lbl)

	# Left rows aligned to IDA sub_9563CE (0x956451..0x95654c: centered at x=69, RGB(119,236,255) outline RGB(0,86,161))
	var left_ys: Array[float] = [334.0, 360.0, 386.0, 412.0, 438.0]
	var left_txts: Array[String] = ["Tên", "Sinh nhật", "Giới tính", "Cấp", "Tên TK"]
	_left_lbls.clear()
	for i: int in range(left_ys.size()):
		var ll := CACtrlLabel.new(4520 + i, left_txts[i])
		ll.set_orig_rect(25.0, left_ys[i], 88.0, 18.0)
		ll.apply_outline_style(10, Color(119.0 / 255.0, 236.0 / 255.0, 1.0, 1.0), Color(0.0, 86.0 / 255.0, 161.0 / 255.0, 1.0), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
		_mypage_panel.add_child(ll)
		_left_lbls.append(ll)

	_left_edit_1 = CACtrlEdit.new(ID_EDIT_LEFT_1, 16, false)
	_left_edit_1.no_fallback_draw = true
	_left_edit_1.set_orig_rect(119.0, 334.0, 90.0, 18.0)
	_left_edit_1.apply_orig_style(true, 10)
	_left_edit_1.add_theme_color_override("font_color", Color(0.08, 0.16, 0.34, 1.0))
	_left_edit_1.add_theme_color_override("font_uneditable_color", Color(0.08, 0.16, 0.34, 1.0))
	_left_edit_1.editable = false
	_mypage_panel.add_child(_left_edit_1)

	_left_birthday_lbl = CACtrlLabel.new(4528, "01/01")
	_left_birthday_lbl.set_orig_rect(119.0, 360.0, 90.0, 18.0)
	_left_birthday_lbl.apply_outline_style(10, Color(0.08, 0.16, 0.34, 1.0), Color.WHITE, 0, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	_mypage_panel.add_child(_left_birthday_lbl)

	# Gender checkboxes: exact 2 toggles from IDA sub_95AF99 (4501@(112,390), 4502@(157,390)); icons drawn in _draw_mypage_overlays
	_left_chk_1 = CACtrlToggle.new(ID_CHK_LEFT_1, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "", false)
	_left_chk_1.no_fallback_draw = true
	_left_chk_1.set_orig_pos(112.0, 390.0)
	_left_chk_1.toggled_state.connect(func(chk: bool) -> void:
		_ensure_sim_windows()
		sim_dialog.my_page_wnd.left_opt_1 = chk
		if ctx != null:
			ctx.emit_ui_sound("Bt_c_CheckBox")
	)
	_mypage_panel.add_child(_left_chk_1)

	_left_chk_2 = CACtrlToggle.new(ID_CHK_LEFT_2, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "", false)
	_left_chk_2.no_fallback_draw = true
	_left_chk_2.set_orig_pos(157.0, 390.0)
	_left_chk_2.toggled_state.connect(func(chk: bool) -> void:
		_ensure_sim_windows()
		sim_dialog.my_page_wnd.left_opt_2 = chk
		if ctx != null:
			ctx.emit_ui_sound("Bt_c_CheckBox")
	)
	_mypage_panel.add_child(_left_chk_2)

	_left_chk_3 = null

	_left_edit_2 = CACtrlEdit.new(ID_EDIT_LEFT_2, 10, false)
	_left_edit_2.no_fallback_draw = true
	_left_edit_2.set_orig_rect(114.0, 408.0, 24.0, 18.0)
	_left_edit_2.apply_orig_style(true, 10)
	_left_edit_2.add_theme_color_override("font_color", Color(198.0 / 255.0, 247.0 / 255.0, 1.0, 1.0))
	_left_edit_2.add_theme_color_override("font_uneditable_color", Color(198.0 / 255.0, 247.0 / 255.0, 1.0, 1.0))
	_left_edit_2.editable = false
	_mypage_panel.add_child(_left_edit_2)

	_left_lvl_lbl = CACtrlLabel.new(4529, "")
	_left_lvl_lbl.set_orig_rect(138.0, 412.0, 72.0, 18.0)
	_left_lvl_lbl.apply_outline_style(9, Color(0.08, 0.16, 0.34, 1.0), Color.WHITE, 0, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	_mypage_panel.add_child(_left_lvl_lbl)

	_left_id_val = CACtrlLabel.new(4530, "")
	_left_id_val.set_orig_rect(119.0, 438.0, 90.0, 18.0)
	_left_id_val.apply_outline_style(10, Color(198.0 / 255.0, 247.0 / 255.0, 1.0, 1.0), Color(0.0, 94.0 / 255.0, 193.0 / 255.0, 1.0), 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	_mypage_panel.add_child(_left_id_val)

	_btn_close = _make_orig_btn(ID_BTN_CLOSE, Vector2(54.0, 490.0), Vector2(118.0, 28.0), "ĐÓNG LẠI")
	_mypage_panel.add_child(_btn_close)

	_btn_buy_inven = _make_orig_btn(ID_BTN_BUY_INVEN, Vector2(504.0, 486.0), Vector2(78.0, 26.0), "Mở túi")
	_mypage_panel.add_child(_btn_buy_inven)

	_btn_guild_act = _make_orig_btn(ID_BTN_GUILD_ACTION, Vector2(460.0, 81.0), Vector2(102.0, 24.0), "Hội nhóm")
	_mypage_panel.add_child(_btn_guild_act)

	_build_profile_pane()
	_build_item_pane()
	_build_char_selector_layer()
	_sync_dialog_positions()


func _build_profile_pane() -> void:
	_pane_profile = Control.new()
	_pane_profile.position = Vector2.ZERO
	_pane_profile.size = _mypage_size
	_pane_profile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mypage_panel.add_child(_pane_profile)

	_profile_title_lbl = CACtrlLabel.new(ID_EDIT_PROFILE_TITLE, "")
	_profile_title_lbl.set_orig_rect(269.0, 130.0, 274.0, 29.0)
	_profile_title_lbl.apply_outline_style(12, COL_VALUE_WHITE, COL_VALUE_OUT)
	_profile_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pane_profile.add_child(_profile_title_lbl)

	_profile_edit_intro = CACtrlMultiEdit.new(ID_EDIT_PROFILE_INTRO, 90)
	_profile_edit_intro.set_orig_rect(348.0, 179.0, 200.0, 40.0)
	_profile_edit_intro.apply_orig_style(true, 11)
	_profile_edit_intro.submit_requested.connect(func(_t: String) -> void: _save_intro())
	_profile_edit_intro.focus_exited.connect(_save_intro)
	_pane_profile.add_child(_profile_edit_intro)

	_profile_chk_show = CACtrlToggle.new(ID_CHK_SHOW_PROFILE, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "", true)
	_profile_chk_show.no_fallback_draw = true
	_profile_chk_show.set_orig_pos(412.0, 232.0)
	_profile_chk_show.toggled_state.connect(func(chk: bool) -> void:
		_ensure_sim_windows()
		sim_dialog.my_page_wnd.my_info_wnd.show_profile = chk
		if ctx != null:
			ctx.emit_ui_sound("Bt_c_CheckBox")
	)
	_pane_profile.add_child(_profile_chk_show)

	_profile_lbl_show = CACtrlLabel.new(0, "Hiển thị hồ sơ")
	_profile_lbl_show.set_orig_rect(434.0, 233.0, 120.0, 16.0)
	_profile_lbl_show.apply_outline_style(10, COL_LEFT_LABEL, COL_LEFT_LABEL_OUT)
	_pane_profile.add_child(_profile_lbl_show)

	_profile_btn_ladder = _make_orig_btn(ID_BTN_TAB_LADDER, Vector2(247.0, 349.0), Vector2(54.0, 14.0), "Đấu hạng")
	_profile_btn_ladder.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
	_pane_profile.add_child(_profile_btn_ladder)

	_profile_btn_winning = _make_orig_btn(ID_BTN_TAB_WINNING, Vector2(305.0, 349.0), Vector2(48.0, 14.0), "Tỷ lệ")
	_profile_btn_winning.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
	_pane_profile.add_child(_profile_btn_winning)

	_profile_btn_mon_rank = _make_orig_btn(ID_BTN_MON_RANK, Vector2(324.0, 452.0), Vector2(68.0, 22.0), "Hạng quái")
	_pane_profile.add_child(_profile_btn_mon_rank)

	_profile_btn_bat_rank = _make_orig_btn(ID_BTN_BATTLE_RANK, Vector2(477.0, 452.0), Vector2(68.0, 22.0), "Hạng đấu")
	_pane_profile.add_child(_profile_btn_bat_rank)

	_profile_btn_chg_pwd = _make_orig_btn(ID_BTN_CHANGE_PWD, Vector2(314.0, 487.0), Vector2(96.0, 24.0), "Đổi mật khẩu")
	_pane_profile.add_child(_profile_btn_chg_pwd)

	var fdefs: Array[Dictionary] = [
		{"x": 249.0, "y": 177.0, "w": 81.0, "t": "Giới thiệu"},
		{"x": 249.0, "y": 280.0, "w": 81.0, "t": "Thành tích"},
		{"x": 249.0, "y": 304.0, "w": 81.0, "t": "Cấp bậc"},
		{"x": 249.0, "y": 328.0, "w": 81.0, "t": "Kinh nghiệm"},
		{"x": 249.0, "y": 367.0, "w": 81.0, "t": "Điểm"},
		{"x": 249.0, "y": 391.0, "w": 81.0, "t": "Hội nhóm"},
		{"x": 249.0, "y": 415.0, "w": 81.0, "t": "Cặp đôi"},
		{"x": 404.0, "y": 367.0, "w": 76.0, "t": "Vàng"},
		{"x": 404.0, "y": 391.0, "w": 76.0, "t": "Xu"},
	]
	_profile_field_lbls.clear()
	for i: int in range(fdefs.size()):
		var d: Dictionary = fdefs[i]
		var fl := CACtrlLabel.new(8100 + i, str(d["t"]))
		fl.set_orig_rect(float(d["x"]), float(d["y"]), float(d["w"]), 16.0)
		fl.apply_outline_style(10, COL_VALUE_WHITE, COL_VALUE_OUT, 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_TOP)
		_pane_profile.add_child(fl)
		_profile_field_lbls.append(fl)

	# Exact C sub_A26DB0 / sub_A26E70 coordinates (ca.exe.c:862224-862297, top-aligned)
	var vpos: Array[Vector2] = [
		Vector2(351.0, 280.0), # C: (351, 283) Win/Draw/Lose
		Vector2(351.0, 305.0), # C: (351, 308) Grade/Level
		Vector2(351.0, 330.0), # C: (351, 333) Exp
		Vector2(352.0, 367.0), # C: (352, 370) Ladder point
		Vector2(352.0, 391.0), # C: (352, 394) Guild
		Vector2(352.0, 415.0), # C: (352, 418) Couple
		Vector2(505.0, 367.0), # C: (505, 370) Gold/Rank
		Vector2(500.0, 391.0), # C: (500, 394) Points/Rate
	]
	_profile_value_lbls.clear()
	for i: int in range(vpos.size()):
		var vl := CACtrlLabel.new(8200 + i, "")
		var vw: float = 54.0 if (i == 3 or i == 4) else (58.0 if (i == 6 or i == 7) else 140.0)
		vl.set_orig_rect(vpos[i].x, vpos[i].y, vw, 16.0)
		vl.clip_text = true
		vl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		vl.apply_outline_style(10, COL_VALUE_WHITE, COL_VALUE_OUT, 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
		_pane_profile.add_child(vl)
		_profile_value_lbls.append(vl)

	_profile_mon_rank_val = CACtrlLabel.new(8210, "-")
	_profile_mon_rank_val.set_orig_rect(256.0, 455.0, 60.0, 16.0) # C: sub_A26E70(2, 286, 457)
	_profile_mon_rank_val.apply_outline_style(10, COL_VALUE_WHITE, COL_VALUE_OUT, 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_TOP)
	_pane_profile.add_child(_profile_mon_rank_val)

	_profile_bat_rank_val = CACtrlLabel.new(8211, "-")
	_profile_bat_rank_val.set_orig_rect(409.0, 455.0, 60.0, 16.0) # C: sub_A26E70(2, 439, 457)
	_profile_bat_rank_val.apply_outline_style(10, COL_VALUE_WHITE, COL_VALUE_OUT, 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_TOP)
	_pane_profile.add_child(_profile_bat_rank_val)


func _build_item_pane() -> void:
	_pane_item = Control.new()
	_pane_item.position = Vector2.ZERO
	_pane_item.size = _mypage_size
	_pane_item.visible = false
	_pane_item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mypage_panel.add_child(_pane_item)

	# 4 item-bag group buttons (CItemWnd::sub_8116E1, dword_E454F0): 2x2 grid IDs 5100..5103, MP_BtItemBack00..03
	var item_cat_pos: Array[Vector2] = [
		Vector2(258.0, 121.0),
		Vector2(449.0, 121.0),
		Vector2(258.0, 268.0),
		Vector2(449.0, 268.0),
	]
	_item_cat_btns.clear()
	for i: int in range(4):
		var cb := _make_orig_btn(ID_BTN_ITEM_CAT_BASE + i, item_cat_pos[i], Vector2(96.0, 82.0), "")
		cb.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		_pane_item.add_child(cb)
		_item_cat_btns.append(cb)

	_build_chara_slots_ui()
	_build_item_belt_slots_ui()
	_build_card_slots_ui()
	_build_emote_slots_ui()
	_build_deco_slots_ui()

	# 4800: Ladder show checkbox @ (499, 326) (ca_part1.c:876568) — icon-only with tooltip, visible on SUBTAB_SLOT (13)
	_chk_ladder_show = CACtrlToggle.new(ID_CHK_LADDER_SHOW, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "", true)
	_chk_ladder_show.tooltip_text = "Hiện hạng"
	_chk_ladder_show.no_fallback_draw = true
	_chk_ladder_show.set_orig_pos(499.0, 326.0)
	_chk_ladder_show.toggled_state.connect(func(chk: bool) -> void:
		_ensure_sim_windows()
		sim_dialog.my_page_wnd.set_ladder_show(ctx, chk)
		if sim_dialog.my_page_wnd.slot_deco_wnd != null:
			sim_dialog.my_page_wnd.slot_deco_wnd.set_ladder_visible(chk)
		if ctx != null:
			ctx.emit_ui_sound("Bt_c_CheckBox")
		_refresh_left_column()
		item_equipped_changed.emit(-1, chk)
	)
	_pane_item.add_child(_chk_ladder_show)

	# Shared inventory bag grid: 4 cols x 2 rows = 8 slots per page (ca_part2.c:227910)
	_inv_slot_nodes.clear()
	for r: int in range(INV_GRID_ROWS):
		for c: int in range(INV_GRID_COLS):
			var idx: int = r * INV_GRID_COLS + c
			var slot := CACtrlSlotLayout.new(idx, INV_CELL_SIZE)
			slot.no_fallback_draw = true
			slot.slot_mode = 0
			slot.position = INV_GRID_ORIGIN + Vector2(float(c) * INV_STEP.x, float(r) * INV_STEP.y)
			slot.accept_drop_tags = ["mypage_equipped", "mypage_belt"]
			slot.slot_clicked.connect(func(s_idx: int, _iid: int) -> void:
				_on_inv_slot_clicked(s_idx)
			)
			slot.slot_double_clicked.connect(func(s_idx: int, _iid: int) -> void:
				_on_inv_slot_clicked(s_idx)
				_activate_selected_item_by_subtab()
			)
			slot.slot_right_clicked.connect(func(s_idx: int, _iid: int) -> void:
				_on_inv_slot_right_clicked(s_idx)
			)
			slot.slot_item_dropped.connect(func(_s_idx: int, payload: Dictionary) -> void:
				_on_inv_slot_unequip_dropped(payload)
			)
			_pane_item.add_child(slot)
			_inv_slot_nodes.append(slot)

	# Pager: < [01] [02] [03] [04] [05] > (sub_88E9F7 a8 == 0)
	_inv_page_prev_btn = _make_orig_btn(ID_INV_PAGE_PREV, Vector2(258.0, 488.0), Vector2(26.0, 22.0), "<")
	_pane_item.add_child(_inv_page_prev_btn)

	_inv_page_btns.clear()
	for p: int in range(INV_PAGE_COUNT):
		var pb := _make_orig_btn(ID_INV_PAGE_BASE + p, Vector2(293.0 + float(p) * 34.0, 489.0), Vector2(30.0, 22.0), "")
		pb.tooltip_text = "%02d" % (p + 1)
		pb.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		_pane_item.add_child(pb)
		_inv_page_btns.append(pb)

	_inv_page_next_btn = _make_orig_btn(ID_INV_PAGE_NEXT, Vector2(474.0, 488.0), Vector2(26.0, 22.0), ">")
	_pane_item.add_child(_inv_page_next_btn)

	_inv_pager_fg = Control.new()
	_inv_pager_fg.position = Vector2.ZERO
	_inv_pager_fg.size = _mypage_size
	_inv_pager_fg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inv_pager_fg.draw.connect(_draw_inv_pager_fg)
	_pane_item.add_child(_inv_pager_fg)

	_build_emote_popup_modal()


func _build_chara_slots_ui() -> void:
	# CMyPageCharaWnd (ca_part1.c:855843-855857): 4x3 = 12 slots, label centered @ (288 + 75*(i%4), 179 + 78*(i/4))
	_chara_slots_root = Control.new()
	_chara_slots_root.position = Vector2.ZERO
	_chara_slots_root.size = _mypage_size
	_chara_slots_root.visible = false
	_chara_slots_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pane_item.add_child(_chara_slots_root)

	_chara_slot_nodes.clear()
	_chara_slot_lbls.clear()
	for i: int in range(CosmeticRegistry.CHARA_SLOT_DEFS.size()):
		var col: int = i % 4
		var row: int = int(i / 4)
		var lbl_cx: float = 288.0 + float(col) * 75.0
		var lbl_y: float = 179.0 + float(row) * 78.0
		var pos := Vector2(253.0 + float(col) * 75.0, 118.0 + float(row) * 78.0) # IDA 0xE46040/0xE46340 + sub_828BD7 MP_Img 6/7 (73x57)
		var cslot := CACtrlSlotLayout.new(i, Vector2(73.0, 57.0))
		cslot.no_fallback_draw = true
		cslot.compact_frame_mode = true
		cslot.filled_bg_frame = 6
		cslot.compact_highlight_frame = 7
		cslot.position = pos
		cslot.accept_drop_tags = ["mypage_inv"]
		cslot.slot_clicked.connect(func(s_idx: int, _iid: int) -> void:
			_on_chara_slot_clicked(s_idx)
		)
		cslot.slot_double_clicked.connect(func(s_idx: int, _iid: int) -> void:
			_unequip_chara_slot_idx(s_idx)
		)
		cslot.slot_right_clicked.connect(func(s_idx: int, _iid: int) -> void:
			_unequip_chara_slot_idx(s_idx)
		)
		cslot.slot_item_dropped.connect(func(_s_idx: int, payload: Dictionary) -> void:
			_on_equip_payload_dropped(payload)
		)
		_chara_slots_root.add_child(cslot)
		_chara_slot_nodes.append(cslot)

		var lbl := CACtrlLabel.new(4900 + i, str(CosmeticRegistry.CHARA_SLOT_DEFS[i]["label"]))
		lbl.set_orig_rect(lbl_cx - 34.0, lbl_y - 6.0, 68.0, 16.0)
		lbl.apply_outline_style(9, COL_VALUE_WHITE, Color(0.02, 0.16, 0.42, 1.0), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
		_chara_slots_root.add_child(lbl)
		_chara_slot_lbls.append(lbl)


func _build_card_slots_ui() -> void:
	_card_slots_root = Control.new()
	_card_slots_root.position = Vector2.ZERO
	_card_slots_root.size = _mypage_size
	_card_slots_root.visible = false
	_card_slots_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pane_item.add_child(_card_slots_root)
	_card_slot_bg_draw = Control.new()
	_card_slot_bg_draw.position = Vector2.ZERO
	_card_slot_bg_draw.size = _mypage_size
	_card_slot_bg_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_slot_bg_draw.draw.connect(_draw_card_slot_bgs)
	_card_slots_root.add_child(_card_slot_bg_draw)
	_card_slot_nodes.clear()
	for i: int in range(CARD_SLOT_COUNT):
		var cslot := CACtrlSlotLayout.new(i, CARD_SLOT_SIZE)
		cslot.inner_padding = Vector2(2.0, 2.0)
		cslot.no_fallback_draw = true
		cslot.compact_frame_mode = true
		cslot.compact_highlight_frame = 10
		cslot.position = CARD_SLOT_ORIGIN + Vector2(CARD_SLOT_STEP.x * float(i % 4), CARD_SLOT_STEP.y * float(i / 4))
		cslot.slot_index = i
		cslot.accept_drop_tags = ["mypage_inv"]
		cslot.slot_clicked.connect(func(s_idx: int, _iid: int) -> void:
			_card_selected_slot_idx = s_idx
			if s_idx >= 0 and s_idx < _card_slot_items.size() and _card_slot_items[s_idx] != null:
				selected_item = _card_slot_items[s_idx]
			elif s_idx >= 0 and s_idx < _card_slot_owned.size() and _card_slot_owned[s_idx] != null:
				selected_item = _card_slot_owned[s_idx]
			_refresh_item_pane()
		)
		cslot.slot_double_clicked.connect(func(s_idx: int, _iid: int) -> void:
			_unequip_card_slot_idx(s_idx)
		)
		cslot.slot_right_clicked.connect(func(s_idx: int, _iid: int) -> void:
			_unequip_card_slot_idx(s_idx)
		)
		cslot.slot_item_dropped.connect(func(_s_idx: int, payload: Dictionary) -> void:
			_on_equip_payload_dropped(payload)
		)
		_card_slots_root.add_child(cslot)
		_card_slot_nodes.append(cslot)


func _ensure_card_slot_sprites() -> void:
	if not _card_slot_sprites.is_empty() or img_lib == null:
		return
	for entry: Dictionary in DEFAULT_PREMIUM_CARD_PACKET:
		var spr: CAImageResource = img_lib.load_sprite_candidates([str(entry["sprite"])])
		_card_slot_sprites.append(spr)


func _match_premium_slot_index(it: UserItem) -> int:
	if it == null or ctx == null:
		return -1
	var master: Dictionary = ctx.get_master_item_for_user_item(it)
	var code: String = str(master.get("item_code", "")).to_lower()
	var nm: String = it.item_name.to_lower()
	if code.is_empty():
		var si: ShopItem = ctx.get_shop_item_for_inventory_id(it.item_id)
		if si != null:
			code = si.item_code.to_lower()
	for entry: Dictionary in DEFAULT_PREMIUM_CARD_PACKET:
		var target_code: String = str(entry["item_code"]).to_lower()
		if not code.is_empty() and code.begins_with(target_code):
			return int(entry["slot_idx"])
	if "bóng mờ cao cấp" in nm or "advmotionblur" in nm:
		return 7
	return -1


func _draw_card_slot_bgs() -> void:
	if _card_slot_bg_draw == null:
		return
	_ensure_card_slot_sprites()
	for i: int in range(mini(CARD_SLOT_COUNT, _card_slot_sprites.size())):
		var pos: Vector2 = CARD_SLOT_ORIGIN + Vector2(CARD_SLOT_STEP.x * float(i % 4), CARD_SLOT_STEP.y * float(i / 4))
		var spr: CAImageResource = _card_slot_sprites[i]
		var is_active: bool = (i < _card_slot_items.size() and _card_slot_items[i] != null)
		if spr != null and spr.is_valid():
			# CSlotViewerStrategyPremium::Draw (0x82B064): frame 1 = dim bg (0x82B0E9), frame 0 = active (0x82B161)
			var f_idx: int = 0 if is_active else (1 if spr.get_frame_count() > 1 else 0)
			var tex: Texture2D = spr.get_frame_texture(f_idx)
			if tex != null:
				_card_slot_bg_draw.draw_texture(tex, pos + spr.get_frame_offset(f_idx))
		# Selected highlight: MyInfo/MP_Img frame 10 (0x82B18E: push 0Ah)
		if i == _card_selected_slot_idx and _spr_mp_img != null and _spr_mp_img.is_valid() and _spr_mp_img.get_frame_count() > 10:
			var htex: Texture2D = _spr_mp_img.get_frame_texture(10)
			if htex != null:
				_card_slot_bg_draw.draw_texture(htex, pos + _spr_mp_img.get_frame_offset(10))


func _refresh_card_slots_ui() -> void:
	_ensure_card_slot_sprites()
	_card_slot_items.resize(CARD_SLOT_COUNT)
	_card_slot_owned.resize(CARD_SLOT_COUNT)
	for i: int in range(CARD_SLOT_COUNT):
		_card_slot_items[i] = null
		_card_slot_owned[i] = null
	if ctx != null and ctx.item_inventory != null:
		for it: UserItem in ctx.item_inventory.items:
			if it == null or it.category != UserItem.CATEGORY_CARD or it.is_expired():
				continue
			var s_idx: int = _match_premium_slot_index(it)
			if s_idx < 0 or s_idx >= CARD_SLOT_COUNT:
				continue
			_card_slot_owned[s_idx] = it
			if it.equipped:
				_card_slot_items[s_idx] = it
	for i: int in range(_card_slot_nodes.size()):
		var slot: CACtrlSlotLayout = _card_slot_nodes[i]
		slot.icon_renderer = icon_renderer
		var active_it: UserItem = _card_slot_items[i]
		var owned_it: UserItem = _card_slot_owned[i]
		if active_it != null:
			var disp_n: String = ctx.resolve_item_display_name(active_it)
			slot.clear_slot()
			slot.selected = (i == _card_selected_slot_idx)
			slot.is_timed = (not active_it.is_permanent())
			slot.drag_enabled = active_it.equipped
			slot.drag_tag = "mypage_equipped"
			slot.drag_payload = {"tag": "mypage_equipped", "item_sn": active_it.item_sn, "item_id": active_it.item_id}
			slot.tooltip_text = "%s (Đang kích hoạt)%s" % [disp_n, "\n(Nhấp đúp hoặc chuột phải để tháo)" if active_it.equipped else ""]
		elif owned_it != null:
			var disp_o: String = ctx.resolve_item_display_name(owned_it)
			slot.clear_slot()
			slot.selected = (i == _card_selected_slot_idx)
			slot.drag_enabled = false
			slot.drag_payload = {}
			slot.tooltip_text = "%s (Chưa kích hoạt — nhấp đúp thẻ bên dưới để gắn)" % disp_o
		else:
			slot.clear_slot()
			slot.selected = (i == _card_selected_slot_idx)
			slot.drag_enabled = false
			slot.drag_payload = {}
			slot.tooltip_text = "Ô thẻ #%d (Chưa sở hữu)" % (i + 1)
	if _card_slot_bg_draw != null:
		_card_slot_bg_draw.queue_redraw()


func _unequip_card_slot_idx(slot_idx: int) -> void:
	if ctx == null or ctx.item_inventory == null or slot_idx < 0 or slot_idx >= _card_slot_items.size():
		return
	var bound: UserItem = _card_slot_items[slot_idx]
	if bound == null or not bound.equipped:
		return
	if ctx.item_inventory.unequip_by_sn(bound.item_sn):
		ctx.sync_privileges_from_inventory()
		ctx.sync_active_account_snapshot()
		ctx.emit_ui_sound("Bt_c_Cancle")
		item_equipped_changed.emit(bound.item_sn, false)
		_refresh_all()


func _build_emote_slots_ui() -> void:
	# CEmotionWnd (ca_part1.c:858796): 8 slots (4x2), label centered @ (289 + 75*(i%4), 246 + 87*(i/4))
	_emote_slots_root = Control.new()
	_emote_slots_root.position = Vector2.ZERO
	_emote_slots_root.size = _mypage_size
	_emote_slots_root.visible = false
	_emote_slots_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pane_item.add_child(_emote_slots_root)

	_emote_slot_nodes.clear()
	_emote_slot_lbls.clear()
	# CEmotionWnd MPEmotionTip (ID 9000): anchor inside fixed 298x44 box so Label never expands right.
	var tip_box := Control.new()
	tip_box.position = Vector2(253.0, 127.0)
	tip_box.size = Vector2(298.0, 44.0)
	tip_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_emote_slots_root.add_child(tip_box)
	var emote_tip_lbl := CACtrlLabel.new(EmotionWnd.TIP_ID, EmotionWnd.TIP_TEXT_VI)
	emote_tip_lbl.apply_outline_style(10, Color8(198, 247, 255), Color8(5, 68, 137), 1, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	emote_tip_lbl.clip_text = true
	emote_tip_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	tip_box.add_child(emote_tip_lbl)

	for i: int in range(8):
		var col: int = i % 4
		var row: int = int(i / 4)
		var lbl_cx: float = 289.0 + float(col) * 75.0
		var lbl_y: float = 246.0 + float(row) * 87.0
		var pos := Vector2(253.0 + float(col) * 75.0, 180.0 + float(row) * 87.0) # IDA 0xE46640 + sub_828D5E MP_Img 4/5 (73x62)
		var eslot := CACtrlSlotLayout.new(i, Vector2(73.0, 62.0))
		eslot.no_fallback_draw = true
		eslot.compact_frame_mode = true
		eslot.filled_bg_frame = 4
		eslot.compact_highlight_frame = 5
		eslot.position = pos
		eslot.accept_drop_tags = ["mypage_inv"]
		eslot.slot_clicked.connect(func(s_idx: int, _iid: int) -> void:
			_on_emote_slot_clicked(s_idx, true)
		)
		eslot.slot_right_clicked.connect(func(s_idx: int, _iid: int) -> void:
			_preview_emote_slot(s_idx)
		)
		eslot.slot_item_dropped.connect(func(s_idx: int, payload: Dictionary) -> void:
			_on_emote_payload_dropped(s_idx, payload)
		)
		_emote_slots_root.add_child(eslot)
		_emote_slot_nodes.append(eslot)

		var lbl_txt: String = EmotionWnd.SLOT_LABELS_VI[i]
		var lbl := CACtrlLabel.new(4920 + i, lbl_txt)
		lbl.set_orig_rect(pos.x, lbl_y - 8.0, 73.0, 16.0)
		lbl.apply_outline_style(9, Color8(198, 247, 255), Color8(0, 94, 193), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
		_emote_slots_root.add_child(lbl)
		_emote_slot_lbls.append(lbl)


func _build_deco_slots_ui() -> void:
	# CSlotDecoWnd (ca_part1.c:876136): 5x2 grid, label centered @ (279 + 62*(i%5) + (6 if i==9 else 0), 212 + 115*(i/5))
	_deco_slots_root = Control.new()
	_deco_slots_root.position = Vector2.ZERO
	_deco_slots_root.size = _mypage_size
	_deco_slots_root.visible = false
	_deco_slots_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pane_item.add_child(_deco_slots_root)

	_deco_slot_nodes.clear()
	_deco_slot_lbls.clear()
	for i: int in range(CosmeticRegistry.DECO_SLOT_DEFS.size()):
		var col: int = i % 5
		var row: int = int(i / 5)
		var extra_x: float = 6.0 if i == 9 else 0.0
		var lbl_cx: float = 279.0 + float(col) * 62.0 + extra_x
		var lbl_y: float = 212.0 + float(row) * 115.0
		var pos := Vector2(246.0 + float(col) * 62.0, 126.0 + float(row) * 115.0) # IDA 0xE45EC0: 62x76
		var dslot := CACtrlSlotLayout.new(i, Vector2(62.0, 76.0))
		dslot.inner_padding = Vector2(7.0, 6.0) # IDA sub_828801 (0x828907..0x828918)
		dslot.no_fallback_draw = true
		dslot.compact_frame_mode = true
		dslot.position = pos
		dslot.accept_drop_tags = ["mypage_inv"]
		dslot.slot_clicked.connect(func(s_idx: int, _iid: int) -> void:
			_on_deco_slot_clicked(s_idx)
		)
		dslot.slot_double_clicked.connect(func(s_idx: int, _iid: int) -> void:
			_unequip_deco_slot_idx(s_idx)
		)
		dslot.slot_right_clicked.connect(func(s_idx: int, _iid: int) -> void:
			_unequip_deco_slot_idx(s_idx)
		)
		dslot.slot_item_dropped.connect(func(_s_idx: int, payload: Dictionary) -> void:
			_on_equip_payload_dropped(payload)
		)
		_deco_slots_root.add_child(dslot)
		_deco_slot_nodes.append(dslot)

		var lbl := CACtrlLabel.new(4940 + i, str(CosmeticRegistry.DECO_SLOT_DEFS[i]["label"]))
		lbl.set_orig_rect(lbl_cx - 30.0, lbl_y - 8.0, 60.0, 16.0)
		lbl.apply_outline_style(9, COL_VALUE_WHITE, Color(0.02, 0.16, 0.42, 1.0), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
		_deco_slots_root.add_child(lbl)
		_deco_slot_lbls.append(lbl)


func _build_emote_popup_modal() -> void:
	_emote_popup_panel = CAUIPanel.new(8000, Vector2(104.0, 34.0), Vector2(390.0, 466.0))
	_emote_popup_panel.draw_fallback_frame = false
	_emote_popup_panel.visible = false
	_emote_popup_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_mypage_panel.add_child(_emote_popup_panel)

	_emote_popup_bg_draw = Control.new()
	_emote_popup_bg_draw.position = Vector2.ZERO
	_emote_popup_bg_draw.size = Vector2(390.0, 466.0)
	_emote_popup_bg_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_emote_popup_bg_draw.draw.connect(_draw_emote_popup_overlays)
	_emote_popup_panel.add_child(_emote_popup_bg_draw)

	_emote_popup_tip_lbl = CACtrlLabel.new(ID_EMOTE_POPUP_TIP, "")
	_emote_popup_tip_lbl.set_orig_rect(33.0, 76.0, 330.0, 43.0)
	_emote_popup_tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_emote_popup_tip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_emote_popup_tip_lbl.apply_outline_style(10, COL_VALUE_WHITE, COL_VALUE_OUT)
	_emote_popup_panel.add_child(_emote_popup_tip_lbl)

	_emote_popup_hdr_0 = CACtrlLabel.new(0, "Biểu cảm")
	_emote_popup_hdr_0.set_orig_rect(166.0, 141.0, 170.0, 20.0)
	_emote_popup_hdr_0.apply_outline_style(10, Color8(119, 236, 255), Color8(0, 86, 161), 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	_emote_popup_panel.add_child(_emote_popup_hdr_0)

	_emote_popup_slot_lbl = CACtrlLabel.new(0, "")
	_emote_popup_slot_lbl.set_orig_rect(166.0, 167.0, 170.0, 20.0)
	_emote_popup_slot_lbl.apply_outline_style(10, COL_VALUE_WHITE, Color.BLACK, 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	_emote_popup_panel.add_child(_emote_popup_slot_lbl)

	_emote_popup_hdr_1 = CACtrlLabel.new(0, "Câu nhanh")
	_emote_popup_hdr_1.set_orig_rect(166.0, 193.0, 170.0, 20.0)
	_emote_popup_hdr_1.apply_outline_style(10, Color8(119, 236, 255), Color8(0, 86, 161), 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_CENTER)
	_emote_popup_panel.add_child(_emote_popup_hdr_1)

	_emote_popup_macro_edit = CACtrlEdit.new(ID_EMOTE_POPUP_EDIT, 28, false)
	_emote_popup_macro_edit.no_fallback_draw = true
	_emote_popup_macro_edit.set_orig_rect(164.0, 218.0, 174.0, 22.0)
	_emote_popup_macro_edit.apply_orig_style(true, 11)
	_emote_popup_panel.add_child(_emote_popup_macro_edit)

	_emote_popup_btn_none = _make_orig_btn(CMD_EMOTE_POPUP_NONE, Vector2(38.0, 262.0), Vector2(62.0, 34.0), "Trống")
	_emote_popup_panel.add_child(_emote_popup_btn_none)

	# IDA dword_E453A8 (sub_80F280 @0x80f2a8): 4 slots row 1 + 5 slots row 2, each 61x54.
	const EMOTE_POPUP_SLOT_RECTS: Array[Vector2] = [
		Vector2(102.0, 261.0), Vector2(166.0, 261.0), Vector2(230.0, 261.0), Vector2(294.0, 261.0),
		Vector2(38.0, 317.0), Vector2(102.0, 317.0), Vector2(166.0, 317.0), Vector2(230.0, 317.0), Vector2(294.0, 317.0),
	]
	_emote_popup_slots.clear()
	for i: int in range(9):
		var pslot := CACtrlSlotLayout.new(i, Vector2(61.0, 54.0))
		pslot.no_fallback_draw = true
		pslot.compact_frame_mode = true
		pslot.position = EMOTE_POPUP_SLOT_RECTS[i]
		pslot.slot_clicked.connect(func(idx: int, _iid: int) -> void:
			_on_emote_popup_tile_clicked(idx)
		)
		pslot.slot_double_clicked.connect(func(idx: int, _iid: int) -> void:
			_on_emote_popup_tile_clicked(idx)
			_on_command(CMD_EMOTE_POPUP_OK)
		)
		_emote_popup_panel.add_child(pslot)
		_emote_popup_slots.append(pslot)

	_emote_popup_btn_prev = _make_orig_btn(CMD_EMOTE_POPUP_PREV, Vector2(108.0, 380.0), Vector2(28.0, 22.0), "<")
	_emote_popup_panel.add_child(_emote_popup_btn_prev)

	_emote_popup_page_lbl = CACtrlLabel.new(8012, "1 / 1")
	_emote_popup_page_lbl.set_orig_rect(164.0, 384.0, 62.0, 18.0)
	_emote_popup_page_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_emote_popup_page_lbl.apply_outline_style(10, COL_VALUE_WHITE, COL_VALUE_OUT)
	_emote_popup_panel.add_child(_emote_popup_page_lbl)

	_emote_popup_btn_next = _make_orig_btn(CMD_EMOTE_POPUP_NEXT, Vector2(258.0, 380.0), Vector2(28.0, 22.0), ">")
	_emote_popup_panel.add_child(_emote_popup_btn_next)

	_emote_popup_btn_ok = _make_orig_btn(CMD_EMOTE_POPUP_OK, Vector2(88.0, 428.0), Vector2(88.0, 26.0), "Đồng ý")
	_emote_popup_panel.add_child(_emote_popup_btn_ok)

	_emote_popup_btn_cancel = _make_orig_btn(ID_EMOTE_POPUP_CANCEL, Vector2(204.0, 428.0), Vector2(88.0, 26.0), "Hủy")
	_emote_popup_panel.add_child(_emote_popup_btn_cancel)


func _build_char_selector_layer() -> void:
	_char_sel_layer = Control.new()
	_char_sel_layer.position = Vector2.ZERO
	_char_sel_layer.size = _mypage_size
	_char_sel_layer.visible = false
	_char_sel_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	_char_sel_layer.draw.connect(_draw_char_selector_bg)
	_mypage_panel.add_child(_char_sel_layer)

	_char_sel_tab_list.clear(true)
	_char_slot_btns.clear()
	_char_sel_tab_list.init_list(_char_sel_layer)
	for i: int in range(CHAR_SLOT_POS.size()):
		var sb := _make_orig_btn(ID_CHAR_SLOT_BASE + i, CHAR_SLOT_POS[i], Vector2(88.0, 62.0), CAOrigUI.get_char_vn_name(i))
		sb.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		_char_sel_tab_list.register_button(ID_CHAR_SLOT_BASE + i, sb)
		_char_slot_btns.append(sb)


func _make_orig_btn(cid: int, pos: Vector2, sz: Vector2, caption: String) -> CACtrlButton:
	var b := CACtrlButton.new(cid, pos)
	b.no_fallback_draw = true
	b.fixed_hitbox_size = sz
	b.bind_sprite(null, [], pos, caption, sz, "blue", false)
	b.command_triggered.connect(_on_command)
	return b


func _sync_dialog_positions() -> void:
	_ensure_sim_windows()
	var layout: Dictionary = sim_dialog.compute_dock_layout(Vector2(800.0, 600.0), _pet_size, _mypage_size)
	if _mypage_panel != null:
		_mypage_panel.position = layout["mypage_pos"]
		_mypage_panel.size = _mypage_size
	if _pet_panel != null:
		_pet_panel.position = layout["pet_pos"]
		_pet_panel.size = _pet_size
	if _mypage_bg_draw != null:
		_mypage_bg_draw.size = _mypage_size
		_mypage_bg_draw.queue_redraw()
	if _pet_bg_draw != null:
		_pet_bg_draw.size = _pet_size
		_pet_bg_draw.queue_redraw()
	if _inv_pager_fg != null:
		_inv_pager_fg.size = _mypage_size
		_inv_pager_fg.queue_redraw()
	if _pet_pager_fg != null:
		_pet_pager_fg.size = _pet_size
		_pet_pager_fg.queue_redraw()


func _has_guild() -> bool:
	return ctx != null and not ctx.active_guild_name.is_empty()


func _apply_text_tab_highlight(btn: CACtrlButton, is_act: bool, is_sub: bool = false) -> void:
	if btn == null:
		return
	if btn.has_orig_sprite:
		return
	var col: Color = COL_TAB_ORANGE if is_act else (Color(1.0, 0.98, 0.90) if is_sub else COL_VALUE_WHITE)
	var out_col: Color = COL_TAB_ORANGE_OUT if is_act else (Color(0.46, 0.22, 0.02) if is_sub else COL_VALUE_OUT)
	btn.add_theme_color_override("font_color", col)
	btn.add_theme_color_override("font_hover_color", COL_TAB_ORANGE)
	btn.add_theme_color_override("font_pressed_color", COL_TAB_ORANGE)
	btn.add_theme_color_override("font_outline_color", out_col)
	btn.add_theme_constant_override("outline_size", 2)


func _rebuild_main_tabs_layout() -> void:
	_ensure_sim_windows()
	sim_dialog.my_page_wnd.has_guild = _has_guild()
	var tab_count: int = sim_dialog.my_page_wnd.get_main_tab_count()
	var start_x: float = sim_dialog.my_page_wnd.get_main_tab_start_x()
	for i: int in range(_main_tab_btns.size()):
		var b: CACtrlButton = _main_tab_btns[i]
		b.visible = (i < tab_count)
		# sub_95A8EB -> sub_A84E05(this+1567, 84, 14): inactive=84px, active=98px (+14px shifts tabs to its right)
		var is_act: bool = (i == active_main_tab)
		var extra_x: float = 14.0 if (i > active_main_tab) else 0.0
		var tab_w: float = 98.0 if is_act else 84.0
		var tab_h: float = 49.0 if is_act else 37.0
		b.fixed_hitbox_size = Vector2(tab_w, tab_h)
		b.size = Vector2(tab_w, tab_h)
		b.set_orig_pos(start_x + float(i) * 84.0 + extra_x, 27.0)
		_apply_text_tab_highlight(b, is_act, false)
	_main_tab_list.select_tab(ID_TAB_MAIN_BASE + active_main_tab, true, false)
	if img_lib != null and _main_tab_btns.size() >= 2:
		var item_tab_spr: String = MyPageWnd.SPRITE_TAB_MYITEM_2 if tab_count == 2 else MyPageWnd.SPRITE_TAB_MYITEM
		_main_tab_btns[1].bind_sprite(img_lib, [item_tab_spr, MyPageWnd.SPRITE_TAB_MYITEM], _main_tab_btns[1].orig_pos, "", _main_tab_btns[1].fixed_hitbox_size)
		_apply_text_tab_highlight(_main_tab_btns[1], 1 == active_main_tab, false)
	if active_main_tab >= 0 and active_main_tab < _main_tab_btns.size():
		var active_btn: CACtrlButton = _main_tab_btns[active_main_tab]
		if active_btn.get_parent() != null:
			active_btn.get_parent().move_child(active_btn, active_btn.get_parent().get_child_count() - 1)


func _rebuild_subtab_buttons() -> void:
	_subtab_list.clear(true)
	_subtab_btns.clear()
	_subtab_list.init_list(_mypage_panel)

	var defs: Array[Dictionary] = []
	var origin: Vector2 = Vector2(243.0, 82.0)
	if active_main_tab == 0:
		defs = MYINFO_SUBTAB_DEFS
	elif active_main_tab == 1:
		defs = MYITEM_SUBTAB_DEFS
	else:
		defs = MYGUILD_SUBTAB_DEFS

	var cur_x: float = origin.x
	var can_guild_admin: bool = (sim_dialog != null and sim_dialog.my_page_wnd != null and sim_dialog.my_page_wnd.my_guild_wnd != null and sim_dialog.my_page_wnd.my_guild_wnd.can_access_admin())
	for d: Dictionary in defs:
		var sid: int = int(d["id"])
		if sid == MyPageWnd.SUBTAB_GUILD_ADMIN and not can_guild_admin:
			continue
		var label_str: String = str(d["label"])
		var w: float = maxf(40.0, float(label_str.length()) * 6.0 + 12.0)
		var btn_id: int = ID_SUBTAB_BASE + (sid - 3)
		var b := _make_orig_btn(btn_id, Vector2(cur_x, origin.y), Vector2(w, 18.0), label_str)
		b.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		_apply_text_tab_highlight(b, sid == active_sub_tab, true)
		_subtab_list.register_button(btn_id, b, label_str)
		_subtab_btns.append(b)
		cur_x += w + 3.0
	_subtab_list.select_tab(ID_SUBTAB_BASE + (active_sub_tab - 3), false)
	if _btn_guild_act != null and active_main_tab == 2:
		var gx: float = maxf(478.0, cur_x + 4.0)
		_btn_guild_act.set_orig_pos(minf(gx, _mypage_size.x - _btn_guild_act.size.x - 16.0), 81.0)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	icon_renderer = CAIconRenderer.new(img_lib, null)
	_ensure_sim_windows()
	if ctx != null:
		ctx.ensure_shop_catalog_loaded()
		sim_dialog.sync_from_context(ctx)
	if img_lib != null:
		var mp_bg: CAImageResource = img_lib.load_sprite_candidates(["MyInfo/MP_Stage"])
		_has_mypage_bg = (mp_bg != null and mp_bg.is_valid())
		if _has_mypage_bg:
			_mypage_panel.set_bg_image(mp_bg)
			_mypage_size = mp_bg.get_frame_size(0) + Vector2(2.0, 2.0)
			if _title_lbl != null:
				_title_lbl.visible = false
			if _lucci_title_lbl != null:
				_lucci_title_lbl.visible = false
			for ll: CACtrlLabel in _left_lbls:
				ll.visible = false
		else:
			_mypage_size = FALLBACK_MYPAGE_SIZE
			if _title_lbl != null:
				_title_lbl.visible = true
			if _lucci_title_lbl != null:
				_lucci_title_lbl.visible = true
			for ll: CACtrlLabel in _left_lbls:
				ll.visible = true

		var pet_bg: CAImageResource = img_lib.load_sprite_candidates(["MyInfo/MP_Stage_Pet"])
		_has_pet_bg = (pet_bg != null and pet_bg.is_valid())
		if _has_pet_bg:
			_pet_panel.set_bg_image(pet_bg)
			var psz: Vector2 = pet_bg.get_frame_size(0) + Vector2(2.0, 2.0)
			_pet_size = Vector2(maxf(psz.x, FALLBACK_PET_SIZE.x), maxf(psz.y, FALLBACK_PET_SIZE.y))
			if _pet_affection_lbl != null:
				_pet_affection_lbl.visible = false
		else:
			_pet_size = FALLBACK_PET_SIZE
			if _pet_affection_lbl != null:
				_pet_affection_lbl.visible = true

		# Fixed CMyPageWnd buttons (verified names in assets_compact.txt)
		_btn_close.bind_sprite(img_lib, ["MyInfo/MP_BtExit"], Vector2(54.0, 490.0), "", Vector2(118.0, 28.0))
		_btn_sel_char.bind_sprite(img_lib, ["MyInfo/MP_BtSelChaDown"], Vector2(21.0, 73.0), "", Vector2(204.0, 38.0))
		_btn_buy_inven.bind_sprite(img_lib, ["MyInfo/MP_BtBuyBag"], Vector2(504.0, 486.0), "", Vector2(78.0, 26.0))
		_btn_search_inven.bind_sprite(img_lib, ["MyInfo/MP_BtSearchItem"], Vector2(242.0, 43.0), "", Vector2(56.0, 24.0))
		_btn_guild_act.bind_sprite(img_lib, ["MyInfo/MP_TabBar-Guildsearch"], Vector2(460.0, 81.0), "", Vector2(102.0, 24.0))
		_left_chk_1.bind_sprite(img_lib, ["Etc/BtCheckBox"])
		_left_chk_2.bind_sprite(img_lib, ["Etc/BtCheckBox"])
		_profile_chk_show.bind_sprite(img_lib, ["Etc/BtCheckBox"])
		_chk_ladder_show.bind_sprite(img_lib, ["MyInfo/MP_BtLadderCheckBox", "Etc/BtCheckBox"])
		_profile_btn_chg_pwd.bind_sprite(img_lib, ["MyInfo/MP_BtChangePW"], Vector2(314.0, 487.0), "", Vector2(96.0, 24.0))
		_profile_btn_mon_rank.bind_sprite(img_lib, ["MyInfo/MP_BtRank"], Vector2(324.0, 452.0), "", Vector2(68.0, 22.0))
		_profile_btn_bat_rank.bind_sprite(img_lib, ["MyInfo/MP_BtRank"], Vector2(477.0, 452.0), "", Vector2(68.0, 22.0))

		# Pager buttons (CInventoryWndNew / CPetWnd)
		_inv_page_prev_btn.bind_sprite(img_lib, ["Etc/BtItemBagLeft"], Vector2(258.0, 488.0), "", Vector2(26.0, 22.0))
		_inv_page_next_btn.bind_sprite(img_lib, ["Etc/BtItemBagRight"], Vector2(474.0, 488.0), "", Vector2(26.0, 22.0))
		for ip: int in range(_inv_page_btns.size()):
			_inv_page_btns[ip].bind_sprite(img_lib, ["MyInfo/MP_ScrNumBack"], Vector2(293.0 + float(ip) * 34.0, 489.0), "", Vector2(30.0, 22.0))
		_pet_page_prev_btn.bind_sprite(img_lib, ["Etc/BtItemBagLeft"], Vector2(18.0, 377.0), "", Vector2(22.0, 20.0))
		_pet_page_next_btn.bind_sprite(img_lib, ["Etc/BtItemBagRight"], Vector2(131.0, 377.0), "", Vector2(22.0, 20.0))
		for pp: int in range(_pet_page_btns.size()):
			_pet_page_btns[pp].bind_sprite(img_lib, ["MyInfo/MP_ScrNumBack"], Vector2(54.0 + float(pp) * 34.0, 378.0), "", Vector2(28.0, 20.0))

		# CPetWnd buttons (sub_95E257: sub_40176C()==0 in VN -> Feed_Short + Unseal + LimitlessUnseal)
		_pet_btn_upgrade.bind_sprite(img_lib, [PetWnd.SPRITE_BT_UPGRADE], Vector2(108.0, 14.0), "", Vector2(54.0, 22.0))
		_pet_btn_feed.bind_sprite(img_lib, [PetWnd.SPRITE_BT_FEED_SHORT, PetWnd.SPRITE_BT_FEED], Vector2(19.0, 201.0), "", Vector2(62.0, 22.0))
		_pet_btn_unseal.bind_sprite(img_lib, [PetWnd.SPRITE_BT_UNSEAL, PetWnd.SPRITE_BT_LOCK_CLEAR], Vector2(19.0, 201.0), "", Vector2(62.0, 22.0))
		_pet_btn_limitless.bind_sprite(img_lib, [PetWnd.SPRITE_BT_LIMITLESS_UNSEAL], Vector2(87.0, 201.0), "", Vector2(68.0, 22.0))

		# Main tab sprites
		_main_tab_btns[0].bind_sprite(img_lib, [MyPageWnd.SPRITE_TAB_MYINFO], _main_tab_btns[0].orig_pos, "", _main_tab_btns[0].fixed_hitbox_size)
		_main_tab_btns[1].bind_sprite(img_lib, [MyPageWnd.SPRITE_TAB_MYITEM], _main_tab_btns[1].orig_pos, "", _main_tab_btns[1].fixed_hitbox_size)
		_main_tab_btns[2].bind_sprite(img_lib, [MyPageWnd.SPRITE_TAB_MYGUILD], _main_tab_btns[2].orig_pos, "", _main_tab_btns[2].fixed_hitbox_size)

		# Shared sub-panel and slot cell sprites
		_spr_tabbar_info = img_lib.load_sprite_candidates([MyPageWnd.SPRITE_TABBAR_MYINFO])
		_spr_tabbar_item = img_lib.load_sprite_candidates([MyPageWnd.SPRITE_TABBAR_MYITEM])
		_spr_tabbar_guild = img_lib.load_sprite_candidates(["MyInfo/MP_BarMyguild"])
		_spr_bar_myinfo = img_lib.load_sprite_candidates(["MyInfo/MP_BarMyInfo"])
		_spr_bar_myitem = img_lib.load_sprite_candidates(["MyInfo/MP_BarMyItem"])
		_spr_bar_sub_tap = img_lib.load_sprite_candidates([MyInfoWnd.SPRITE_BAR_SUB_TAP])
		_spr_exp_bar = img_lib.load_sprite_candidates(["Etc/ExpImg"])
		_spr_char_sel_bg = img_lib.load_sprite_candidates([MyPageWnd.SPRITE_BAR_SEL_CHA])
		_spr_char_memo_bg = img_lib.load_sprite_candidates([MyPageWnd.SPRITE_CHA_MEMO])
		_spr_char_sel_zero = img_lib.load_sprite_candidates([MyPageWnd.SPRITE_SEL_ZERO])
		_spr_sub_back_profile = img_lib.load_sprite_candidates([MyInfoWnd.SPRITE_BACK_PROFILE_MY])
		_spr_sub_back_record = img_lib.load_sprite_candidates([MyInfoWnd.SPRITE_BACK_LADDER_RECORD, MyInfoWnd.SPRITE_BACK_INFO_RECORD_MY])
		_spr_sub_back_record_win = img_lib.load_sprite_candidates([MyInfoWnd.SPRITE_BACK_WINNING_RECORD])
		_spr_sub_back_couple = img_lib.load_sprite_candidates(["Couple/CC_BackMyinfoCouple"])
		_spr_sub_back_guild = img_lib.load_sprite_candidates([MyGuildWnd.SPRITE_BACK_MYINFO_GUILD])
		_spr_sub_back_ladder = img_lib.load_sprite_candidates([SeasonLadderWnd.SPRITE_BG_VN])
		_spr_sub_back_win = img_lib.load_sprite_candidates([SeasonWinningWnd.SPRITE_BG_ACTIVE, SeasonWinningWnd.SPRITE_BG_INACTIVE])
		_spr_sub_back_title = img_lib.load_sprite_candidates([TitleWordView.SPRITE_BACK])
		_spr_sub_back_item = img_lib.load_sprite_candidates([ItemWnd.SPRITE_BACK_ITEM_DECO])
		_spr_sub_back_chara = img_lib.load_sprite_candidates([CharDecoWnd.SPRITE_BACK_CHAR_DECO])
		_spr_sub_back_emote = img_lib.load_sprite_candidates([EmotionWnd.SPRITE_BACK_EMOTION])
		_spr_sub_back_present = img_lib.load_sprite_candidates([GameCardWnd.SPRITE_BACK_PREMIUM_DECO])
		_spr_sub_back_slot = img_lib.load_sprite_candidates([SlotDecoWnd.SPRITE_BACK_SLOT_DECO, SlotDecoWnd.SPRITE_BACK_SLOT_DECO_ALT])
		_spr_item_back = img_lib.load_sprite_candidates([ItemWnd.SPRITE_ITEM_BAG])

		_spr_mp_img = img_lib.load_sprite_candidates(["MyInfo/MP_Img"])
		_spr_mp_ico_new = img_lib.load_sprite_candidates(["MyInfo/MP_IcoNew"])
		_spr_s_icon_time = img_lib.load_sprite_candidates(["Shop/S_IconTime"])
		_spr_s_icon_rent = img_lib.load_sprite_candidates(["Shop/S_IconRent"])
		_spr_scr_num_back = img_lib.load_sprite_candidates(["MyInfo/MP_ScrNumBack"])
		_spr_s_scr_num = img_lib.load_sprite_candidates(["Shop/S_ScrNum"])
		_spr_money_count = img_lib.load_sprite_candidates(["Shop/S_MoneyCount"])
		_spr_money_lucci = null
		_spr_pet_lock = img_lib.load_sprite_candidates(["MyInfo/MP_Pet_Lock"])
		_spr_pet_heart = img_lib.load_sprite_candidates(["MyInfo/MP_Pet_Heart"])

		_wire_slot_sprites(_inv_slot_nodes)
		_wire_slot_sprites(_pet_slot_nodes)
		_wire_slot_sprites(_chara_slot_nodes)
		_wire_slot_sprites(_emote_slot_nodes)
		_wire_slot_sprites(_deco_slot_nodes)

		for ci: int in range(_item_cat_btns.size()):
			_item_cat_btns[ci].bind_sprite(img_lib, ["MyInfo/MP_BtItemBack%02d" % ci], _item_cat_btns[ci].orig_pos, "", _item_cat_btns[ci].fixed_hitbox_size)

		var dig_em: CAImageResource = img_lib.load_sprite_candidates(["MyInfo/MP_DigEmotion"])
		var cnm := CharacterNameMan.new()
		for si: int in range(_char_slot_btns.size()):
			var cid_map: int = si if si < 8 else (si + 2 if si < 10 else 99)
			var spr_p: String = cnm.get_etc_sel_chara_sprite(cid_map)
			if not spr_p.is_empty() and spr_p != CharacterNameMan.NOT_FOUND_SENTINEL:
				_char_slot_btns[si].bind_sprite(img_lib, [spr_p], CHAR_SLOT_POS[si], "", Vector2(88.0, 62.0))
		if dig_em != null and dig_em.is_valid() and _emote_popup_panel != null:
			_emote_popup_panel.set_bg_image(dig_em)
			var dsz: Vector2 = dig_em.get_frame_size(0)
			if dsz.x > 0.0 and dsz.y > 0.0:
				_emote_popup_panel.size = dsz
		_emote_popup_btn_ok.bind_sprite(img_lib, ["Etc/BtOk"], Vector2(88.0, 428.0), "", Vector2(88.0, 26.0))
		_emote_popup_btn_cancel.bind_sprite(img_lib, ["Etc/BtCancel"], Vector2(204.0, 428.0), "", Vector2(88.0, 26.0))
		_emote_popup_btn_none.bind_sprite(img_lib, ["MyInfo/MP_BtNoenter"], Vector2(38.0, 262.0), "", Vector2(62.0, 34.0))
		_emote_popup_btn_prev.bind_sprite(img_lib, ["Etc/BtLeft"], Vector2(108.0, 380.0), "", Vector2(28.0, 22.0))
		_emote_popup_btn_next.bind_sprite(img_lib, ["Etc/BtRight"], Vector2(258.0, 380.0), "", Vector2(28.0, 22.0))
		_spr_emote_popup_pagenum = img_lib.load_sprite_candidates(["Etc/PageNum"])
		if _emote_popup_page_lbl != null:
			_emote_popup_page_lbl.visible = (_spr_emote_popup_pagenum == null or not _spr_emote_popup_pagenum.is_valid())

	_sync_dialog_positions()
	_refresh_all()


func _wire_slot_sprites(slots: Array[CACtrlSlotLayout]) -> void:
	for s: CACtrlSlotLayout in slots:
		s.frame_sprite = _spr_mp_img
		s.new_badge_sprite = _spr_mp_ico_new
		s.time_badge_sprite = _spr_s_icon_time
		s.rent_badge_sprite = _spr_s_icon_rent
		s.queue_redraw()


func open_profile(tab_idx: int = 0, p_player_slot: int = 0) -> void:
	target_player_slot = 1 if p_player_slot == 1 else 0
	if ctx != null:
		ctx.ensure_shop_catalog_loaded()
	_ensure_sim_windows()
	sim_dialog.sync_from_context(ctx)
	sim_dialog.open_tab(tab_idx)
	active_main_tab = sim_dialog.my_page_wnd.active_main_tab
	active_sub_tab = sim_dialog.my_page_wnd.active_sub_tab
	char_selector_open = sim_dialog.my_page_wnd.char_selector_open
	_sync_char_selector_ui()
	_refresh_all()
	visible = true
	if ctx != null:
		ctx.emit_ui_sound("Bt_c_Pop")


func show_system_notice(_message: String, _loading_pct: float = 100.0) -> void:
	open_profile(0)


func close_dialog() -> void:
	_ensure_sim_windows()
	_search_bar_visible = false
	if _search_edit != null:
		_search_edit.visible = false
	sim_dialog.close()
	visible = false
	dialog_closed.emit()


func _select_main_tab(tab_idx: int) -> void:
	_ensure_sim_windows()
	sim_dialog.my_page_wnd.has_guild = _has_guild()
	sim_dialog.my_page_wnd.change_tab(tab_idx)
	active_main_tab = sim_dialog.my_page_wnd.active_main_tab
	active_sub_tab = sim_dialog.my_page_wnd.active_sub_tab
	_refresh_all()


func _select_sub_tab(sub_id: int) -> void:
	_ensure_sim_windows()
	sim_dialog.my_page_wnd.has_guild = _has_guild()
	sim_dialog.my_page_wnd.change_tab(sub_id)
	active_main_tab = sim_dialog.my_page_wnd.active_main_tab
	active_sub_tab = sim_dialog.my_page_wnd.active_sub_tab
	_refresh_all()


func _toggle_char_selector() -> void:
	_ensure_sim_windows()
	char_selector_open = sim_dialog.my_page_wnd.toggle_char_selector()
	_sync_char_selector_ui()


func _sync_char_selector_ui() -> void:
	if _char_sel_layer != null:
		_char_sel_layer.visible = char_selector_open
		_char_sel_layer.queue_redraw()
		if char_selector_open and _char_sel_layer.get_parent() != null:
			_char_sel_layer.get_parent().move_child(_char_sel_layer, _char_sel_layer.get_parent().get_child_count() - 1)
	if _btn_sel_char != null:
		var y_pos: float = 445.0 if char_selector_open else 73.0
		_btn_sel_char.set_orig_pos(21.0, y_pos)
		if char_selector_open and _btn_sel_char.get_parent() != null:
			_btn_sel_char.get_parent().move_child(_btn_sel_char, _btn_sel_char.get_parent().get_child_count() - 1)
		if img_lib != null:
			var spr_name: String = "MyInfo/MP_BtSelChaUp" if char_selector_open else "MyInfo/MP_BtSelChaDown"
			_btn_sel_char.bind_sprite(img_lib, [spr_name], Vector2(21.0, y_pos), "", Vector2(204.0, 38.0))
	var show_left: bool = not char_selector_open
	if _avatar_view != null:
		_avatar_view.visible = show_left
	if _avatar_header_lbl != null:
		_avatar_header_lbl.visible = show_left
	if _avatar_hitbox != null:
		_avatar_hitbox.visible = show_left
	if _lucci_title_lbl != null:
		_lucci_title_lbl.visible = show_left and not _has_mypage_bg
	if _lucci_val_lbl != null:
		_lucci_val_lbl.visible = show_left and (_spr_money_count == null or not _spr_money_count.is_valid())
	for ll: CACtrlLabel in _left_lbls:
		ll.visible = show_left
	if _left_id_val != null:
		_left_id_val.visible = show_left
	if _left_edit_1 != null:
		_left_edit_1.visible = show_left
	if _left_edit_2 != null:
		_left_edit_2.visible = show_left
	if _left_birthday_lbl != null:
		_left_birthday_lbl.visible = show_left
	if _left_lvl_lbl != null:
		_left_lvl_lbl.visible = show_left and (_spr_exp_bar == null or not _spr_exp_bar.is_valid())
	if _left_chk_1 != null:
		_left_chk_1.visible = show_left
	if _left_chk_2 != null:
		_left_chk_2.visible = show_left
	if _left_chk_3 != null:
		_left_chk_3.visible = show_left


func _refresh_all() -> void:
	_rebuild_main_tabs_layout()
	_rebuild_subtab_buttons()
	_refresh_left_column()
	_refresh_active_pane()
	if _mypage_bg_draw != null:
		_mypage_bg_draw.queue_redraw()


static func _format_comma_number(val: int) -> String:
	var neg: bool = val < 0
	var s: String = str(absi(val))
	var out: String = ""
	var cnt: int = 0
	for i: int in range(s.length() - 1, -1, -1):
		if cnt > 0 and cnt % 3 == 0:
			out = "," + out
		out = s.substr(i, 1) + out
		cnt += 1
	return ("-" + out) if neg else out


func _refresh_left_column() -> void:
	var pname: String = ctx.player_name if ctx != null and not ctx.player_name.is_empty() else "Player1"
	var char_id: int = ctx.selected_character_id if ctx != null else 0
	var loadout: Dictionary = ctx.get_active_cosmetic_loadout() if ctx != null else {}
	var lvl: int = ctx.user_dynamic_info.level if (ctx != null and ctx.user_dynamic_info != null) else 1
	var lucci_val: int = ctx.item_inventory.lucci_balance if (ctx != null and ctx.item_inventory != null) else 0
	if _avatar_view != null:
		_avatar_view.bind_slot(img_lib, null, char_id, loadout, pname, "myinfo", -1, lvl)
		_sync_avatar_facing(_avatar_view)
	if _avatar_header_lbl != null:
		_avatar_header_lbl.text = pname
		_avatar_header_lbl.visible = not char_selector_open
	if _lucci_val_lbl != null:
		_lucci_val_lbl.text = _format_comma_number(lucci_val)
		_lucci_val_lbl.visible = (not char_selector_open) and (_spr_money_count == null or not _spr_money_count.is_valid())
	if ctx != null and ctx.user_dynamic_info != null:
		if _left_chk_1 != null:
			_left_chk_1.set_checked(ctx.user_dynamic_info.gender == 1)
		if _left_chk_2 != null:
			_left_chk_2.set_checked(ctx.user_dynamic_info.gender == 2)
	if _left_edit_1 != null:
		_left_edit_1.text = pname
	if _left_edit_2 != null:
		_left_edit_2.text = "%d" % lvl
	if _left_lvl_lbl != null:
		var pct: int = 0
		if ctx != null and ctx.user_dynamic_info != null:
			var req: int = maxi(1, ctx.user_dynamic_info.get_required_exp_for_next_level())
			pct = clampi(int(ctx.user_dynamic_info.exp * 100 / req), 0, 100)
		_left_lvl_lbl.text = "%d%%" % pct
		_left_lvl_lbl.visible = (not char_selector_open) and (_spr_exp_bar == null or not _spr_exp_bar.is_valid())
	if _left_birthday_lbl != null:
		var bday: String = "01/01"
		if ctx != null and ctx.user_dynamic_info != null and ctx.user_dynamic_info.has_method("get"):
			var raw_bd: Variant = ctx.user_dynamic_info.get("birthday")
			if raw_bd is String and not str(raw_bd).is_empty():
				bday = str(raw_bd)
		_left_birthday_lbl.text = bday
	if _left_id_val != null:
		var acc_name: String = pname
		_left_id_val.text = acc_name
	if sim_dialog != null and sim_dialog.my_page_wnd.avatar_ctx != null and sim_dialog.my_page_wnd.avatar_ctx.preview_data != null:
		sim_dialog.my_page_wnd.avatar_ctx.preview_data.char_id = char_id
	_char_sel_tab_list.select_tab(ID_CHAR_SLOT_BASE + char_id, true, false)
	_refresh_pet_pane()


func _sync_avatar_facing(slot_v: CAGameSlotView) -> void:
	if slot_v == null or sim_dialog == null or sim_dialog.my_page_wnd.avatar_ctx == null:
		return
	var f_idx: int = posmod(sim_dialog.my_page_wnd.avatar_ctx.preview_facing, 4)
	slot_v.set_facing(FACING_KEYS[f_idx])


func _rotate_avatar_preview() -> void:
	_ensure_sim_windows()
	if sim_dialog.my_page_wnd.avatar_ctx == null:
		return
	sim_dialog.my_page_wnd.avatar_ctx.rotate_preview(1)
	_sync_avatar_facing(_avatar_view)
	if ctx != null:
		ctx.emit_ui_sound("Bt_c_Pop")


func _refresh_pet_pane() -> void:
	_ensure_sim_windows()
	if ctx != null:
		sim_dialog.sync_from_context(ctx)
	var pw: PetWnd = sim_dialog.pet_wnd
	if _pet_name_edit != null:
		_pet_name_edit.text = sim_dialog.active_pet_name
	var has_pet: bool = pw.active_pet_id >= 0
	if _pet_btn_feed != null:
		_pet_btn_feed.visible = (not pw.is_sealed) and (not pw.is_limitless)
		_pet_btn_feed.enable_btn(has_pet and not pw.is_sealed)
	if _pet_btn_unseal != null:
		_pet_btn_unseal.visible = pw.is_sealed and (not pw.is_limitless)
		_pet_btn_unseal.enable_btn(has_pet and pw.is_sealed)
	if _pet_btn_limitless != null:
		_pet_btn_limitless.visible = has_pet and not pw.is_limitless
		_pet_btn_limitless.enable_btn(has_pet and not pw.is_limitless)
	if _pet_limitless_lbl != null:
		if has_pet and pw.is_limitless:
			_pet_limitless_lbl.text = "Đã hồi phục vô hạn"
		elif has_pet and pw.is_sealed:
			_pet_limitless_lbl.text = "Đã phong ấn"
		else:
			_pet_limitless_lbl.text = ""
		_pet_limitless_lbl.visible = not _pet_limitless_lbl.text.is_empty() and not _pet_btn_feed.visible

	# Refresh docked 2x2 Pet bag grid + 01/02 pager (sub_95E772)
	var pets: Array[UserItem] = sim_dialog.pet_bag.pet_items
	var per_page: int = PET_GRID_COLS * PET_GRID_ROWS
	var total_pages: int = clampi(maxi(1, int((pets.size() + per_page - 1) / per_page)), 1, PET_PAGE_COUNT)
	_pet_page_index = clampi(_pet_page_index, 0, total_pages - 1)
	var start_idx: int = _pet_page_index * per_page
	for i: int in range(_pet_slot_nodes.size()):
		var slot: CACtrlSlotLayout = _pet_slot_nodes[i]
		slot.icon_renderer = icon_renderer
		var p_idx: int = start_idx + i
		if p_idx < pets.size():
			var pui: UserItem = pets[p_idx]
			var icon_p: String = ctx.resolve_item_icon_path(pui) if ctx != null else ""
			var disp_n: String = ctx.resolve_item_display_name(pui) if ctx != null else pui.item_name
			slot.set_slot_item(pui.item_id, pui.quantity, icon_p)
			slot.equipped = pui.equipped
			slot.locked = pui.locked
			slot.is_timed = (not pui.is_permanent())
			slot.tooltip_text = "%s\n%s" % [disp_n, "Đang mang" if pui.equipped else "Nhấp để trang bị thú cưng"]
		else:
			slot.clear_slot()
			slot.locked = false
			slot.tooltip_text = ""

	for p: int in range(_pet_page_btns.size()):
		_pet_page_btns[p].set_selected(p == _pet_page_index)
		_apply_text_tab_highlight(_pet_page_btns[p], p == _pet_page_index, true)
	if _pet_page_prev_btn != null:
		_pet_page_prev_btn.enable_btn(_pet_page_index > 0)
	if _pet_page_next_btn != null:
		_pet_page_next_btn.enable_btn(_pet_page_index + 1 < total_pages)
	if _pet_bg_draw != null:
		_pet_bg_draw.queue_redraw()
	if _pet_pager_fg != null:
		_pet_pager_fg.queue_redraw()


func _on_pet_bag_slot_clicked(slot_idx: int, _is_double: bool) -> void:
	_ensure_sim_windows()
	if ctx == null or ctx.item_inventory == null:
		return
	var pets: Array[UserItem] = sim_dialog.pet_bag.pet_items
	var list_idx: int = _pet_page_index * (PET_GRID_COLS * PET_GRID_ROWS) + slot_idx
	if list_idx < 0 or list_idx >= pets.size():
		return
	var pui: UserItem = pets[list_idx]
	if pui == null:
		return
	if sim_dialog.pet_bag.equip_pet(ctx.item_inventory, pui.item_sn):
		ctx.sync_privileges_from_inventory()
		ctx.emit_ui_sound("Bt_c_Success")
		_refresh_pet_pane()
		item_equipped_changed.emit(pui.item_sn, true)
	else:
		ctx.emit_ui_sound("Bt_c_Cancle")


func _refresh_active_pane() -> void:
	var is_profile: bool = (active_main_tab == 0 and active_sub_tab == 3)
	var is_item: bool = (active_main_tab == 1)

	if _pane_profile != null:
		_pane_profile.visible = is_profile
	if _pane_item != null:
		_pane_item.visible = is_item
	if _btn_buy_inven != null:
		_btn_buy_inven.visible = is_item
	if _btn_search_inven != null:
		_btn_search_inven.visible = true
	if _search_edit != null and not is_item and _search_bar_visible:
		_search_bar_visible = false
		_search_edit.visible = false
	if _btn_guild_act != null:
		_btn_guild_act.visible = (active_main_tab == 2)
	if not is_item and _emote_popup_panel != null:
		_emote_popup_panel.visible = false
	for cb: CACtrlButton in _item_cat_btns:
		cb.visible = (active_main_tab == 1 and active_sub_tab == MyPageWnd.SUBTAB_ITEM)
	if _chk_ladder_show != null:
		_chk_ladder_show.visible = (active_main_tab == 1 and active_sub_tab == MyPageWnd.SUBTAB_SLOT and _is_slot_deco_extended())
		_chk_ladder_show.set_checked(sim_dialog.my_page_wnd.ladder_show_enabled, false)
	if _chara_slots_root != null:
		_chara_slots_root.visible = (active_main_tab == 1 and active_sub_tab == MyPageWnd.SUBTAB_CHARA)
	if _item_belt_slots_root != null:
		_item_belt_slots_root.visible = (active_main_tab == 1 and active_sub_tab == MyPageWnd.SUBTAB_ITEM)
	if _card_slots_root != null:
		_card_slots_root.visible = (active_main_tab == 1 and active_sub_tab == MyPageWnd.SUBTAB_PRESENT)
	if _emote_slots_root != null:
		_emote_slots_root.visible = (active_main_tab == 1 and active_sub_tab == MyPageWnd.SUBTAB_EMOTE)
	if _deco_slots_root != null:
		_deco_slots_root.visible = (active_main_tab == 1 and active_sub_tab == MyPageWnd.SUBTAB_SLOT)

	if is_profile:
		_refresh_profile_pane()
	elif is_item:
		_refresh_item_pane()


func _refresh_profile_pane() -> void:
	_ensure_sim_windows()
	var mi: MyInfoWnd = sim_dialog.my_page_wnd.my_info_wnd
	mi.sync_from_context(ctx)
	mi.record_mode = profile_record_mode

	if _profile_title_lbl != null:
		_profile_title_lbl.text = mi.title_text
	if _profile_edit_intro != null and _profile_edit_intro.text != mi.intro_text:
		_profile_edit_intro.text = mi.intro_text
	if _profile_chk_show != null:
		_profile_chk_show.set_checked(mi.show_profile, false)

	var is_win_mode: bool = (mi.record_mode == MyInfoWnd.ID_BTN_TAB_WINNING)
	var gname: String = mi.guild_name if not mi.guild_name.is_empty() else "-"
	var couple_str: String = mi.couple_name if not mi.couple_name.is_empty() else "-"
	var total_games: int = mi.wins + mi.losses + mi.draws
	var win_rate_str: String = ("%d%%" % int(mi.wins * 100 / maxi(1, total_games))) if total_games > 0 else "0%"

	if _profile_field_lbls.size() >= 9:
		if is_win_mode:
			_profile_field_lbls[4].text = "Thắng"
			_profile_field_lbls[5].text = "Bại"
			_profile_field_lbls[6].text = "Hòa"
			_profile_field_lbls[7].text = "Tỷ lệ"
			_profile_field_lbls[8].text = ""
		else:
			_profile_field_lbls[4].text = "Điểm"
			_profile_field_lbls[5].text = "Hội nhóm"
			_profile_field_lbls[6].text = "Cặp đôi"
			_profile_field_lbls[7].text = "Vàng"
			_profile_field_lbls[8].text = "Xu"

	if _profile_value_lbls.size() >= 8:
		if is_win_mode:
			_profile_value_lbls[3].set_orig_pos(350.0, 367.0)
			_profile_value_lbls[4].set_orig_pos(350.0, 391.0)
			_profile_value_lbls[5].set_orig_pos(350.0, 415.0)
			_profile_value_lbls[6].set_orig_pos(499.0, 367.0)
			_profile_value_lbls[7].set_orig_pos(500.0, 391.0)
		else:
			_profile_value_lbls[3].set_orig_pos(352.0, 367.0)
			_profile_value_lbls[4].set_orig_pos(352.0, 391.0)
			_profile_value_lbls[5].set_orig_pos(352.0, 415.0)
			_profile_value_lbls[6].set_orig_pos(505.0, 367.0)
			_profile_value_lbls[7].set_orig_pos(500.0, 391.0)

	var vals: Array[String] = [
		"%dT / %dH / %dB" % [mi.wins, mi.draws, mi.losses],
		"Lv.%d" % mi.level,
		"%d / %d" % [mi.cur_exp, mi.req_exp],
		"%d" % mi.ladder_wins if is_win_mode else "%d" % mi.ladder_rating,
		"%d" % mi.ladder_losses if is_win_mode else gname,
		"%d" % mi.ladder_draws if is_win_mode else couple_str,
		win_rate_str if is_win_mode else "%d" % mi.lucci_balance,
		"" if is_win_mode else "%d" % mi.cash_balance,
	]
	for i: int in range(mini(_profile_value_lbls.size(), vals.size())):
		_profile_value_lbls[i].text = vals[i]

	if _profile_mon_rank_val != null:
		_profile_mon_rank_val.text = mi.mon_rank_text
	if _profile_bat_rank_val != null:
		_profile_bat_rank_val.text = mi.battle_rank_text

	if _profile_btn_ladder != null:
		_profile_btn_ladder.set_selected(not is_win_mode)
	if _profile_btn_winning != null:
		_profile_btn_winning.set_selected(is_win_mode)
	if _mypage_bg_draw != null:
		_mypage_bg_draw.queue_redraw()


func _refresh_item_pane() -> void:
	_ensure_sim_windows()
	var mp: MyPageWnd = sim_dialog.my_page_wnd
	mp.active_sub_tab = active_sub_tab
	var paged: Dictionary = mp.get_paged_visible_entries(ctx)
	var all_items: Array[UserItem] = []
	var raw_all: Variant = paged.get("all_items", [])
	if raw_all is Array:
		all_items.assign(raw_all as Array)
	visible_items.clear()
	var raw_page: Variant = paged.get("page_items", [])
	if raw_page is Array:
		visible_items.assign(raw_page as Array)
	_visible_item_entries.clear()
	var raw_entries: Variant = paged.get("page_entries", [])
	if raw_entries is Array:
		for re in (raw_entries as Array):
			if re is Dictionary:
				_visible_item_entries.append(re as Dictionary)
	for i: int in range(_item_cat_btns.size()):
		_item_cat_btns[i].set_selected(i == mp.selected_item_category)
	if selected_item != null:
		var matched_sel: UserItem = null
		for cand_sel: UserItem in all_items:
			if cand_sel != null and cand_sel.item_sn == selected_item.item_sn:
				matched_sel = cand_sel
				break
		if matched_sel != null:
			selected_item = matched_sel
		else:
			selected_item = null
			mp.inven_wnd.selected_sn = -1

	var cur_page: int = int(paged.get("page_index", 0))
	var total_pages: int = int(paged.get("total_pages", 1))
	for p: int in range(_inv_page_btns.size()):
		_inv_page_btns[p].set_selected(p == cur_page)
		_inv_page_btns[p].enable_btn(p < total_pages)
		_apply_text_tab_highlight(_inv_page_btns[p], p == cur_page, true)
	if _inv_page_prev_btn != null:
		_inv_page_prev_btn.enable_btn(cur_page > 0)
	if _inv_page_next_btn != null:
		_inv_page_next_btn.enable_btn(cur_page + 1 < total_pages)

	for i: int in range(_inv_slot_nodes.size()):
		var slot: CACtrlSlotLayout = _inv_slot_nodes[i]
		slot.icon_renderer = icon_renderer
		if i < visible_items.size():
			var ui: UserItem = visible_items[i]
			var ent: Dictionary = _visible_item_entries[i] if i < _visible_item_entries.size() else {}
			var alpha_val: int = int(ent.get("alpha", 255))
			var icon_path: String = ctx.resolve_item_icon_path(ui) if ctx != null else ""
			var disp_name: String = ctx.resolve_item_display_name(ui) if ctx != null else ui.item_name
			slot.set_slot_item(ui.item_id, ui.quantity, icon_path)
			slot.locked = ui.locked or bool(ent.get("locked", false))
			slot.equipped = ui.equipped
			slot.is_new = false
			slot.is_timed = (not ui.is_permanent())
			slot.is_rent = false
			slot.selected = (selected_item != null and selected_item.item_sn == ui.item_sn)
			slot.modulate = Color(1.0, 1.0, 1.0, clampf(float(alpha_val) / 255.0, 0.2, 1.0))
			slot.drag_enabled = bool(ent.get("compatible", true))
			slot.drag_tag = "mypage_inv"
			slot.drag_payload = {"tag": "mypage_inv", "item_sn": ui.item_sn, "item_id": ui.item_id, "equip_slot": ui.equip_slot}
			var status_tag: String = "Đang mặc" if ui.equipped else (("Cần trang bị 1 vệt bóng mờ trước" if (active_sub_tab == MyPageWnd.SUBTAB_PRESENT and ui.equip_slot == CosmeticRegistry.SLOT_ADV_MOTION_BLUR) else "Không tương thích NV") if alpha_val < 255 else "Trong kho")
			var lock_tag: String = " • Đã khóa" if slot.locked else ""
			var dur_tag: String = "Vĩnh viễn" if ui.is_permanent() else ("%d ngày" % ui.remaining_days)
			slot.tooltip_text = "%s (x%d)\n%s%s • %s" % [disp_name, ui.quantity, status_tag, lock_tag, dur_tag]
		else:
			slot.clear_slot()
			slot.locked = false
			slot.modulate = Color.WHITE
			slot.drag_enabled = false
			slot.drag_payload = {}
			slot.selected = false
			slot.tooltip_text = ""

	if active_sub_tab == MyPageWnd.SUBTAB_CHARA:
		_refresh_chara_slots_ui()
	elif active_sub_tab == MyPageWnd.SUBTAB_ITEM:
		_refresh_item_belt_slots_ui()
	elif active_sub_tab == MyPageWnd.SUBTAB_PRESENT:
		_refresh_card_slots_ui()
	elif active_sub_tab == MyPageWnd.SUBTAB_EMOTE:
		_refresh_emote_slots_ui()
	elif active_sub_tab == MyPageWnd.SUBTAB_SLOT:
		_refresh_deco_slots_ui()
	if _mypage_bg_draw != null:
		_mypage_bg_draw.queue_redraw()
	if _inv_pager_fg != null:
		_inv_pager_fg.queue_redraw()


func _refresh_chara_slots_ui() -> void:
	var mp: MyPageWnd = sim_dialog.my_page_wnd
	if ctx != null and ctx.item_inventory != null and ctx.user_inventory_man != null:
		ctx.sync_inventory_managers()
		if mp.char_deco_wnd != null:
			mp.char_deco_wnd.refresh_from_inventory(ctx.user_inventory_man, ctx.selected_character_id)
	var entries: Array[Dictionary] = mp.get_chara_slot_entries(ctx)
	for i: int in range(mini(entries.size(), _chara_slot_nodes.size())):
		var e: Dictionary = entries[i]
		var slot: CACtrlSlotLayout = _chara_slot_nodes[i]
		slot.icon_renderer = icon_renderer
		var bound: UserItem = e.get("bound_item", null) as UserItem
		if bound != null:
			var icon_p: String = ctx.resolve_item_icon_path(bound) if ctx != null else ""
			var disp_n: String = ctx.resolve_item_display_name(bound) if ctx != null else bound.item_name
			slot.set_slot_item(bound.item_id, bound.quantity, icon_p)
			slot.equipped = true
			slot.is_timed = (not bound.is_permanent())
			slot.drag_enabled = true
			slot.drag_tag = "mypage_equipped"
			slot.drag_payload = {"tag": "mypage_equipped", "item_sn": bound.item_sn, "item_id": bound.item_id}
			slot.tooltip_text = "%s: %s\n(Nhấp đúp hoặc chuột phải để tháo)" % [str(e["label"]), disp_n]
		else:
			slot.clear_slot()
			slot.drag_enabled = false
			slot.drag_payload = {}
			slot.tooltip_text = "%s: Trống (kéo đồ vào đây hoặc chọn bên dưới)" % str(e["label"])


func _refresh_emote_slots_ui() -> void:
	if ctx != null:
		ctx.ensure_emote_slots_size()
	var em_wnd: EmotionWnd = sim_dialog.my_page_wnd.emotion_wnd if sim_dialog != null else null
	if em_wnd != null and ctx != null and ctx.item_inventory != null:
		em_wnd.refresh_items(ctx.item_inventory.items, ctx.selected_character_id)
	var is_coupled: bool = ctx != null and ctx.couple_mgr != null and ctx.couple_mgr.is_coupled()
	for i: int in range(mini(8, _emote_slot_nodes.size())):
		var slot: CACtrlSlotLayout = _emote_slot_nodes[i]
		slot.icon_renderer = icon_renderer
		var data: Dictionary = ctx.get_emote_slot(i) if ctx != null else {"item_id": 0, "text": ""}
		var eid: int = int(data.get("item_id", 0))
		var etxt: String = str(data.get("text", ""))
		if em_wnd != null:
			em_wnd.bind_hotkey(i, eid if eid > 0 else -1)
		slot.selected = (i == _selected_emote_slot)
		slot.locked = (i == 7 and not is_coupled)
		if eid > 0:
			var icon_p: String = ctx.resolve_item_icon_path_by_id(eid, UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_EMOTE) if ctx != null else ""
			var ename: String = ctx.resolve_item_name_by_id(eid, "", UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_EMOTE) if ctx != null else ("Emote #%d" % eid)
			slot.set_slot_item(eid, 1, icon_p)
			slot.equipped = true
			slot.tooltip_text = "Phím %d: %s\nCâu nhanh: \"%s\"\n(Click để sửa • Chuột phải để thử)" % [i + 1, ename, etxt]
		else:
			slot.clear_slot()
			slot.tooltip_text = "Phím %d: Trống%s" % [i + 1, " (Cần kết đôi)" if (i == 7 and not is_coupled) else " (Click để gán)"]
		if i < _emote_slot_lbls.size():
			_emote_slot_lbls[i].visible = (i < 7 or not _is_legacy_locale_40176c())


func _is_legacy_locale_40176c() -> bool:
	return false


func _is_slot_deco_extended() -> bool:
	return not _is_legacy_locale_40176c()


func _refresh_deco_slots_ui() -> void:
	var mp: MyPageWnd = sim_dialog.my_page_wnd
	var entries: Array[Dictionary] = mp.get_deco_slot_entries(ctx)
	var sd_wnd: SlotDecoWnd = mp.slot_deco_wnd
	if sd_wnd != null:
		sd_wnd.set_ladder_visible(mp.ladder_show_enabled)
	var visible_deco_count: int = 10 if _is_slot_deco_extended() else 8
	for i: int in range(mini(entries.size(), _deco_slot_nodes.size())):
		var e: Dictionary = entries[i]
		var slot: CACtrlSlotLayout = _deco_slot_nodes[i]
		var is_shown: bool = (i < visible_deco_count)
		slot.visible = is_shown
		if i < _deco_slot_lbls.size():
			_deco_slot_lbls[i].visible = is_shown
		if not is_shown:
			continue
		slot.icon_renderer = icon_renderer
		var bound: UserItem = e.get("bound_item", null) as UserItem
		if sd_wnd != null:
			sd_wnd.equip_slot_deco(i, int(e.get("layer_idx", -1)), bound.item_id if bound != null else -1)
		if bound != null:
			var icon_p: String = ctx.resolve_item_icon_path(bound) if ctx != null else ""
			var disp_n: String = ctx.resolve_item_display_name(bound) if ctx != null else bound.item_name
			slot.set_slot_item(bound.item_id, bound.quantity, icon_p)
			slot.equipped = true
			slot.is_timed = (not bound.is_permanent())
			slot.drag_enabled = true
			slot.drag_tag = "mypage_equipped"
			slot.drag_payload = {"tag": "mypage_equipped", "item_sn": bound.item_sn, "item_id": bound.item_id}
			slot.tooltip_text = "%s: %s\n(Nhấp đúp hoặc chuột phải để tháo)" % [str(e["label"]), disp_n]
		else:
			slot.clear_slot()
			slot.drag_enabled = false
			slot.drag_payload = {}
			slot.tooltip_text = "%s: Trống" % str(e["label"])


func _on_inv_slot_clicked(slot_idx: int) -> void:
	_ensure_sim_windows()
	if slot_idx >= 0 and slot_idx < visible_items.size():
		selected_item = visible_items[slot_idx]
		sim_dialog.my_page_wnd.inven_wnd.selected_sn = selected_item.item_sn
		if active_sub_tab == MyPageWnd.SUBTAB_EMOTE and selected_item.equip_slot == CosmeticRegistry.SLOT_EMOTE:
			_preview_emote_item(selected_item.item_id, CosmeticRegistry.get_emote_preset_text(selected_item.item_id), false)
	else:
		selected_item = null
		sim_dialog.my_page_wnd.inven_wnd.selected_sn = -1
	_refresh_item_pane()


func _on_inv_slot_right_clicked(slot_idx: int) -> void:
	_on_inv_slot_clicked(slot_idx)
	_toggle_lock_selected()


func _activate_selected_item_by_subtab() -> void:
	if selected_item == null:
		return
	var sel_idx: int = visible_items.find(selected_item)
	if sel_idx >= 0 and sel_idx < _visible_item_entries.size():
		var ent: Dictionary = _visible_item_entries[sel_idx]
		if (active_sub_tab == MyPageWnd.SUBTAB_CHARA or (active_sub_tab == MyPageWnd.SUBTAB_PRESENT and selected_item.equip_slot == CosmeticRegistry.SLOT_ADV_MOTION_BLUR)) and not bool(ent.get("compatible", true)):
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Cancle")
			return
	if active_sub_tab == MyPageWnd.SUBTAB_EMOTE or selected_item.equip_slot == CosmeticRegistry.SLOT_EMOTE:
		if ctx != null and ctx.set_emote_slot(_selected_emote_slot, selected_item.item_id):
			_preview_emote_item(selected_item.item_id, CosmeticRegistry.get_emote_preset_text(selected_item.item_id), true)
			_refresh_all()
			item_equipped_changed.emit(selected_item.item_sn, true)
		return
	if active_sub_tab == MyPageWnd.SUBTAB_ITEM:
		_toggle_consumable_belt_item(selected_item)
		return
	_toggle_equip_selected()


func _build_item_belt_slots_ui() -> void:
	_item_belt_slots_root = Control.new()
	_item_belt_slots_root.position = Vector2.ZERO
	_item_belt_slots_root.size = _mypage_size
	_item_belt_slots_root.visible = false
	_item_belt_slots_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pane_item.add_child(_item_belt_slots_root)
	_item_belt_slot_nodes.clear()
	# Numbered cross boxes 1..6 measured on MP_Back_ItemDeco (drawn at 239, 114)
	var belt_rects: Array[Rect2] = [
		Rect2(386.0, 161.0, 31.0, 29.0), # 1: up inner
		Rect2(306.0, 221.0, 31.0, 29.0), # 2: left inner
		Rect2(386.0, 281.0, 31.0, 29.0), # 3: down inner
		Rect2(466.0, 221.0, 31.0, 29.0), # 4: right inner
		Rect2(386.0, 126.0, 31.0, 29.0), # 5: up outer
		Rect2(267.0, 221.0, 31.0, 29.0), # 6: left outer
	]
	for i: int in range(belt_rects.size()):
		var r: Rect2 = belt_rects[i]
		var bslot := CACtrlSlotLayout.new(i, r.size)
		bslot.inner_padding = Vector2(2.0, 2.0)
		bslot.no_fallback_draw = true
		bslot.compact_frame_mode = true
		bslot.position = r.position
		bslot.slot_index = i
		bslot.accept_drop_tags = ["mypage_inv", "mypage_belt"]
		bslot.tooltip_text = "Ô vật dụng %d (trống)" % (i + 1)
		bslot.slot_clicked.connect(func(s_idx: int, _iid: int) -> void:
			_on_belt_slot_clicked(s_idx)
		)
		bslot.slot_double_clicked.connect(func(s_idx: int, _iid: int) -> void:
			_unequip_belt_slot_idx(s_idx)
		)
		bslot.slot_right_clicked.connect(func(s_idx: int, _iid: int) -> void:
			_unequip_belt_slot_idx(s_idx)
		)
		bslot.slot_item_dropped.connect(func(s_idx: int, payload: Dictionary) -> void:
			_on_belt_payload_dropped(s_idx, payload)
		)
		_item_belt_slots_root.add_child(bslot)
		_item_belt_slot_nodes.append(bslot)

	# CItemWnd center avatar preview (IDA sub_8118F6: CGOAvatar @ (382, 268)) clipped to inner dark box
	var center_clip := Control.new()
	center_clip.position = Vector2(346.0, 189.0)
	center_clip.size = Vector2(111.0, 95.0)
	center_clip.clip_contents = true
	center_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_item_belt_slots_root.add_child(center_clip)

	_item_center_avatar_view = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_MY_INFO, Vector2(98.0, 98.0))
	_item_center_avatar_view.skip_slot_decorators = true
	_item_center_avatar_view.skip_ground_shadow = true
	_item_center_avatar_view.position = Vector2(22.0, -3.0)
	_item_center_avatar_view.size = Vector2(98.0, 98.0)
	_item_center_avatar_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_clip.add_child(_item_center_avatar_view)

	# Gold-purchased 2x2 corner expansion blocks (0..4 => 8..24 slots in Etc/ItemBox)
	_btn_unlock_item_block = Button.new()
	_btn_unlock_item_block.position = Vector2(276.0, 318.0)
	_btn_unlock_item_block.size = Vector2(250.0, 26.0)
	_btn_unlock_item_block.add_theme_font_size_override("font_size", 11)
	_btn_unlock_item_block.pressed.connect(func() -> void:
		if ctx != null and ctx.buy_item_box_block(target_player_slot):
			_refresh_item_belt_slots_ui()
			_refresh_left_column()
	)
	_item_belt_slots_root.add_child(_btn_unlock_item_block)


func _refresh_item_belt_slots_ui() -> void:
	if _item_center_avatar_view != null and ctx != null:
		var cid_i: int = ctx.selected_character_id
		var ld_i: Dictionary = ctx.get_active_cosmetic_loadout()
		_item_center_avatar_view.facing_state = _avatar_view.facing_state if _avatar_view != null else "Down"
		_item_center_avatar_view.cosmetic_loadout = ld_i.duplicate(true)
		_item_center_avatar_view.bind_context(img_lib, null, cid_i, ld_i)
	if _item_belt_slot_nodes.is_empty():
		return
	if _btn_unlock_item_block != null and ctx != null:
		var blk: int = ctx.get_item_box_unlocked_blocks(target_player_slot)
		var max_sl: int = ctx.get_item_box_max_slots(target_player_slot)
		if blk >= AppContext.ITEM_BOX_MAX_BLOCKS:
			_btn_unlock_item_block.text = "Đã mở đủ %d/24 ô [%d/4 khối]" % [max_sl, blk]
			_btn_unlock_item_block.disabled = true
		else:
			var can_buy: bool = ctx.item_inventory != null and ctx.item_inventory.lucci_balance >= AppContext.ITEM_BOX_BLOCK_COST_LUCCI
			_btn_unlock_item_block.text = "Mở khối 2×2 (+4 ô): %d vàng [%d/4 | %d ô]" % [AppContext.ITEM_BOX_BLOCK_COST_LUCCI, blk, max_sl]
			_btn_unlock_item_block.disabled = not can_buy
	var belt: Array[Dictionary] = _active_belt()
	for i: int in range(_item_belt_slot_nodes.size()):
		var slot: CACtrlSlotLayout = _item_belt_slot_nodes[i]
		slot.icon_renderer = icon_renderer
		if i < belt.size():
			var ent: Dictionary = belt[i]
			var ec: int = int(ent.get("item_code", 0))
			var cnt: int = maxi(int(ent.get("count", 1)), 1)
			var ui_match: UserItem = null
			if ctx != null and ctx.item_inventory != null:
				for it: UserItem in ctx.item_inventory.items:
					if it != null and it.category == UserItem.CATEGORY_CONSUME and ctx.resolve_inventory_consumable_code(it) == ec:
						ui_match = it
						break
			var icon_p: String = ctx.resolve_item_icon_path(ui_match) if ui_match != null else ""
			var disp_name: String = ctx.resolve_item_display_name(ui_match) if ui_match != null else ""
			if icon_p.is_empty() or disp_name.is_empty():
				var spec: Dictionary = ActiveItemMan.get_item_spec(ec)
				if icon_p.is_empty():
					icon_p = ActiveItemMan.get_item_pickup_template(ec)
				if disp_name.is_empty():
					disp_name = str(spec.get("name_vn", "Vật dụng #%d" % ec))
			slot.set_slot_item(ui_match.item_id if ui_match != null else ec, cnt, icon_p)
			slot.equipped = true
			slot.drag_enabled = true
			slot.drag_tag = "mypage_belt"
			slot.drag_payload = {"tag": "mypage_belt", "belt_idx": i, "item_code": ec}
			slot.tooltip_text = "Ô vật dụng %d: %s (x%d) — kéo để sắp xếp, nhấp đúp/chuột phải để gỡ" % [i + 1, disp_name, cnt]
		else:
			slot.clear_slot()
			slot.equipped = false
			slot.drag_enabled = false
			slot.drag_payload = {}
			slot.tooltip_text = "Ô vật dụng %d (trống — kéo hoặc nhấp đúp vật dụng để trang bị)" % (i + 1)


var target_player_slot: int = 0


func _active_belt() -> Array[Dictionary]:
	if ctx == null:
		return []
	return ctx.active_starter_belt_p2 if target_player_slot == 1 else ctx.active_starter_belt


func _on_belt_slot_clicked(slot_idx: int) -> void:
	var belt: Array[Dictionary] = _active_belt()
	if ctx == null or slot_idx < 0 or slot_idx >= belt.size():
		return
	var ec: int = int(belt[slot_idx].get("item_code", 0))
	if ec <= 0:
		return
	for it: UserItem in visible_items:
		if it != null and ctx.resolve_inventory_consumable_code(it) == ec:
			selected_item = it
			_refresh_item_pane()
			return


func _on_belt_payload_dropped(target_idx: int, payload: Dictionary) -> void:
	if ctx == null or target_idx < 0 or target_idx >= ActiveItemMan.MAX_BELT_SLOTS:
		return
	var tag: String = str(payload.get("tag", ""))
	if tag == "mypage_belt":
		var belt: Array[Dictionary] = _active_belt()
		var src_idx: int = int(payload.get("belt_idx", -1))
		if src_idx < 0 or src_idx >= belt.size() or src_idx == target_idx:
			return
		var src_ent: Dictionary = belt[src_idx]
		if target_idx < belt.size():
			belt[src_idx] = belt[target_idx]
			belt[target_idx] = src_ent
		else:
			belt.remove_at(src_idx)
			belt.append(src_ent)
		ctx.sync_active_account_snapshot()
		ctx.emit_ui_sound("Bt_c_Success")
		_refresh_all()
		item_equipped_changed.emit(-1, true)
		return
	if tag == "mypage_inv" and ctx.item_inventory != null:
		var sn: int = int(payload.get("item_sn", -1))
		var it: UserItem = ctx.item_inventory.find_by_sn(sn)
		if it == null:
			return
		var ec: int = ctx.resolve_inventory_consumable_code(it)
		if ec <= 0:
			ctx.emit_ui_sound("Bt_c_Cancle")
			return
		var belt: Array[Dictionary] = _active_belt()
		var existing_idx: int = -1
		for i: int in range(belt.size()):
			if int(belt[i].get("item_code", 0)) == ec:
				existing_idx = i
				break
		if existing_idx >= 0:
			if existing_idx != target_idx:
				var mov_ent: Dictionary = belt[existing_idx]
				if target_idx < belt.size():
					belt[existing_idx] = belt[target_idx]
					belt[target_idx] = mov_ent
				else:
					belt.remove_at(existing_idx)
					belt.append(mov_ent)
		elif target_idx < belt.size():
			belt[target_idx] = {"item_code": ec, "count": maxi(it.quantity, 1)}
		elif belt.size() < ActiveItemMan.MAX_BELT_SLOTS:
			belt.append({"item_code": ec, "count": maxi(it.quantity, 1)})
		else:
			ctx.emit_ui_sound("Bt_c_Cancle")
			return
		ctx.sync_active_account_snapshot()
		ctx.emit_ui_sound("Bt_c_Success")
		_refresh_all()
		item_equipped_changed.emit(it.item_sn, true)


func _toggle_consumable_belt_item(it: UserItem) -> void:
	if it == null or ctx == null:
		return
	var ec: int = ctx.resolve_inventory_consumable_code(it)
	if ec <= 0:
		ctx.emit_ui_sound("Bt_c_Cancle")
		return
	var belt: Array[Dictionary] = _active_belt()
	var found_idx: int = -1
	for i: int in range(belt.size()):
		if int(belt[i].get("item_code", 0)) == ec:
			found_idx = i
			break
	if found_idx >= 0:
		belt.remove_at(found_idx)
		ctx.sync_active_account_snapshot()
		ctx.emit_ui_sound("Bt_c_Cancle")
		_refresh_all()
		item_equipped_changed.emit(it.item_sn, false)
	elif belt.size() < ActiveItemMan.MAX_BELT_SLOTS:
		belt.append({"item_code": ec, "count": maxi(it.quantity, 1)})
		ctx.sync_active_account_snapshot()
		ctx.emit_ui_sound("Bt_c_Success")
		_refresh_all()
		item_equipped_changed.emit(it.item_sn, true)
	else:
		ctx.emit_ui_sound("Bt_c_Cancle")


func _unequip_belt_slot_idx(slot_idx: int) -> void:
	var belt: Array[Dictionary] = _active_belt()
	if ctx == null or slot_idx < 0 or slot_idx >= belt.size():
		return
	belt.remove_at(slot_idx)
	ctx.sync_active_account_snapshot()
	ctx.emit_ui_sound("Bt_c_Cancle")
	_refresh_all()
	item_equipped_changed.emit(-1, false)


func _toggle_equip_selected() -> void:
	if selected_item == null or ctx == null or ctx.item_inventory == null:
		return
	_ensure_sim_windows()
	var mp: MyPageWnd = sim_dialog.my_page_wnd
	var equipped_flag_id: int = -1
	if selected_item.equipped:
		if mp.inven_strategy.on_item_clicked(ctx.item_inventory, selected_item):
			ctx.sync_privileges_from_inventory()
			ctx.sync_active_account_snapshot()
			ctx.emit_ui_sound("Bt_c_Cancle")
			item_equipped_changed.emit(selected_item.item_sn, false)
	else:
		var res: Dictionary = ctx.item_inventory.equip_by_sn_for_char(selected_item.item_sn, ctx.selected_character_id)
		if bool(res.get("ok", false)):
			if mp.avatar_ctx != null:
				mp.avatar_ctx.equip_preview(selected_item.equip_slot, selected_item.item_id)
			ctx.sync_privileges_from_inventory()
			ctx.sync_active_account_snapshot()
			var is_fanfare: bool = (selected_item.equip_slot == CosmeticRegistry.SLOT_FLAG)
			if is_fanfare:
				equipped_flag_id = ShopStageView._resolve_fanfare_id(selected_item.item_id)
				ctx.emit_flag_fanfare(CosmeticRegistry.get_spec(selected_item.item_id), ctx.selected_character_id, true)
			else:
				ctx.emit_ui_sound("Bt_c_Success")
			item_equipped_changed.emit(selected_item.item_sn, true)
		else:
			ctx.emit_ui_sound("Bt_c_Cancle")
	mp.item_wnd.sync_from_inventory(ctx.item_inventory)
	_refresh_all()
	if equipped_flag_id >= 0 and _avatar_view != null:
		_avatar_view.play_fanfare(equipped_flag_id, 60, false, false, true)


func _toggle_lock_selected() -> void:
	if selected_item == null or ctx == null or ctx.item_inventory == null:
		return
	var res: Dictionary = ctx.item_inventory.toggle_lock_by_sn(selected_item.item_sn)
	if bool(res.get("ok", false)):
		ctx.emit_ui_sound("Bt_c_CheckBox")
		_refresh_item_pane()


func _on_equip_payload_dropped(payload: Dictionary) -> void:
	if ctx == null or ctx.item_inventory == null:
		return
	var sn: int = int(payload.get("item_sn", -1))
	if sn < 0:
		return
	var target: UserItem = ctx.item_inventory.find_by_sn(sn)
	if target == null:
		return
	selected_item = target
	if selected_item.equipped:
		_refresh_item_pane()
		return
	_toggle_equip_selected()


func _on_emote_payload_dropped(slot_idx: int, payload: Dictionary) -> void:
	if ctx == null or ctx.item_inventory == null:
		return
	var sn: int = int(payload.get("item_sn", -1))
	var iid: int = int(payload.get("item_id", 0))
	if sn >= 0:
		var it: UserItem = ctx.item_inventory.find_by_sn(sn)
		if it != null:
			iid = it.item_id
	if iid <= 0:
		return
	if ctx.set_emote_slot(slot_idx, iid):
		_selected_emote_slot = slot_idx
		_preview_emote_item(iid, CosmeticRegistry.get_emote_preset_text(iid), true)
		ctx.emit_ui_sound("Bt_c_Success")
		_refresh_all()
		item_equipped_changed.emit(sn, true)
	elif slot_idx == 7:
		ctx.emit_ui_sound("Bt_c_Cancle")


func _on_inv_slot_unequip_dropped(payload: Dictionary) -> void:
	if ctx == null or ctx.item_inventory == null:
		return
	if str(payload.get("tag", "")) == "mypage_belt":
		_unequip_belt_slot_idx(int(payload.get("belt_idx", -1)))
		return
	var sn: int = int(payload.get("item_sn", -1))
	var it: UserItem = ctx.item_inventory.find_by_sn(sn)
	if it != null and it.equipped:
		if ctx.item_inventory.unequip_by_sn(sn):
			ctx.sync_privileges_from_inventory()
			ctx.sync_active_account_snapshot()
			ctx.emit_ui_sound("Bt_c_Cancle")
			item_equipped_changed.emit(sn, false)
			_refresh_all()


func _on_chara_slot_clicked(slot_idx: int) -> void:
	_ensure_sim_windows()
	var entries: Array[Dictionary] = sim_dialog.my_page_wnd.get_chara_slot_entries(ctx)
	if slot_idx < 0 or slot_idx >= entries.size():
		return
	var e: Dictionary = entries[slot_idx]
	sim_dialog.my_page_wnd.prioritize_slot(int(e.get("equip_slot", -1)))
	var bound: UserItem = e.get("bound_item", null) as UserItem
	if bound != null:
		selected_item = bound
	_refresh_item_pane()


func _unequip_chara_slot_idx(slot_idx: int) -> void:
	if ctx == null or ctx.item_inventory == null:
		return
	_ensure_sim_windows()
	var entries: Array[Dictionary] = sim_dialog.my_page_wnd.get_chara_slot_entries(ctx)
	if slot_idx < 0 or slot_idx >= entries.size():
		return
	var bound: UserItem = entries[slot_idx].get("bound_item", null) as UserItem
	if bound == null:
		return
	if ctx.item_inventory.unequip_by_sn(bound.item_sn):
		ctx.sync_privileges_from_inventory()
		ctx.sync_active_account_snapshot()
		ctx.emit_ui_sound("Bt_c_Cancle")
		item_equipped_changed.emit(bound.item_sn, false)
		_refresh_all()


func _on_deco_slot_clicked(slot_idx: int) -> void:
	_ensure_sim_windows()
	var entries: Array[Dictionary] = sim_dialog.my_page_wnd.get_deco_slot_entries(ctx)
	if slot_idx < 0 or slot_idx >= entries.size():
		return
	var e: Dictionary = entries[slot_idx]
	sim_dialog.my_page_wnd.prioritize_slot(int(e.get("equip_slot", -1)), int(e.get("layer_idx", -1)))
	var bound: UserItem = e.get("bound_item", null) as UserItem
	if bound != null:
		selected_item = bound
	_refresh_item_pane()


func _unequip_deco_slot_idx(slot_idx: int) -> void:
	if ctx == null or ctx.item_inventory == null:
		return
	_ensure_sim_windows()
	var entries: Array[Dictionary] = sim_dialog.my_page_wnd.get_deco_slot_entries(ctx)
	if slot_idx < 0 or slot_idx >= entries.size():
		return
	var bound: UserItem = entries[slot_idx].get("bound_item", null) as UserItem
	if bound == null:
		return
	if ctx.item_inventory.unequip_by_sn(bound.item_sn):
		ctx.sync_privileges_from_inventory()
		ctx.sync_active_account_snapshot()
		ctx.emit_ui_sound("Bt_c_Cancle")
		item_equipped_changed.emit(bound.item_sn, false)
		_refresh_all()


func _on_emote_slot_clicked(slot_idx: int, open_modal: bool = true) -> void:
	_selected_emote_slot = clampi(slot_idx, 0, 7)
	var is_coupled: bool = ctx != null and ctx.couple_mgr != null and ctx.couple_mgr.is_coupled()
	if _selected_emote_slot == 7 and not is_coupled:
		if ctx != null:
			ctx.emit_ui_sound("Bt_c_Cancle")
		_refresh_emote_slots_ui()
		return
	_preview_emote_slot(_selected_emote_slot)
	_refresh_emote_slots_ui()
	if open_modal:
		open_emote_popup_for_slot(_selected_emote_slot)


func _preview_emote_slot(slot_idx: int) -> void:
	if ctx == null:
		return
	var sd: Dictionary = ctx.get_emote_slot(slot_idx)
	var eid: int = int(sd.get("item_id", 0))
	var etxt: String = str(sd.get("text", ""))
	if eid > 0:
		_preview_emote_item(eid, etxt, true)


func _preview_emote_item(item_id: int, custom_text: String = "", emit_chat_signal: bool = true) -> void:
	var st_name: String = CosmeticRegistry.get_emote_custom_state_name(item_id)
	var spec: Dictionary = CosmeticRegistry.get_spec(item_id)
	if not spec.is_empty():
		var cid: int = ctx.selected_character_id if ctx != null else 0
		spec["resolved_template"] = CosmeticRegistry.resolve_template_for_char(spec, cid)
	var pname: String = ctx.player_name if ctx != null and not ctx.player_name.is_empty() else "Player1"
	var lvl: int = ctx.user_dynamic_info.level if (ctx != null and ctx.user_dynamic_info != null) else 1
	var base_ld: Dictionary = ctx.get_active_cosmetic_loadout() if ctx != null else {}
	if not spec.is_empty():
		base_ld["emote"] = spec
	if _avatar_view != null:
		_avatar_view.custom_state_name = st_name
		_avatar_view.bind_slot(img_lib, null, ctx.selected_character_id if ctx != null else 0, base_ld, pname, "myinfo", -1, lvl)
		var em_num: int = maxi(1, int(spec.get("emotion_num", 1)))
		_avatar_view.trigger_emotion_actor(7, em_num, false)
	var chat_txt: String = custom_text.strip_edges()
	if chat_txt.is_empty():
		chat_txt = CosmeticRegistry.get_emote_preset_text(item_id)
	if emit_chat_signal:
		var ename: String = ctx.resolve_item_name_by_id(item_id, "", UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_EMOTE) if ctx != null else ("Emote #%d" % item_id)
		var msg_out: String = ("%s (%s)" % [chat_txt, ename]) if not chat_txt.is_empty() else ename
		emotion_triggered.emit(msg_out)
		if ctx != null:
			ctx.emit_ui_sound("Bt_c_Pop")


func open_emote_popup_for_slot(slot_idx: int) -> void:
	_ensure_sim_windows()
	_emote_popup_editing_slot = clampi(slot_idx, 0, 7)
	_emote_popup_items = sim_dialog.my_page_wnd.get_popup_emote_items(ctx)
	_emote_popup_page = 0
	var cur_d: Dictionary = ctx.get_emote_slot(_emote_popup_editing_slot) if ctx != null else {"item_id": 0, "text": ""}
	_emote_popup_chosen_id = int(cur_d.get("item_id", 0))
	if _emote_popup_macro_edit != null:
		_emote_popup_macro_edit.text = str(cur_d.get("text", ""))
	if _emote_popup_tip_lbl != null:
		_emote_popup_tip_lbl.text = ""
	if _emote_popup_slot_lbl != null:
		_emote_popup_slot_lbl.text = EmotionWnd.SLOT_LABELS_VI[_emote_popup_editing_slot]
	_refresh_emote_popup_modal()
	if _emote_popup_panel != null:
		_emote_popup_panel.z_index = 20
		_emote_popup_panel.move_to_front()
		_emote_popup_panel.visible = true


func _refresh_emote_popup_modal() -> void:
	var total_pages: int = maxi(1, int((_emote_popup_items.size() + 8) / 9))
	_emote_popup_page = clampi(_emote_popup_page, 0, total_pages - 1)
	var start_i: int = _emote_popup_page * 9
	for i: int in range(mini(9, _emote_popup_slots.size())):
		var slot: CACtrlSlotLayout = _emote_popup_slots[i]
		slot.icon_renderer = icon_renderer
		var list_idx: int = start_i + i
		if list_idx < _emote_popup_items.size():
			var it: UserItem = _emote_popup_items[list_idx]
			var icon_p: String = ctx.resolve_item_icon_path_by_id(it.item_id, UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_EMOTE) if ctx != null else ""
			var ename: String = ctx.resolve_item_name_by_id(it.item_id, it.item_name, UserItem.CATEGORY_DECO, CosmeticRegistry.SLOT_EMOTE) if ctx != null else it.item_name
			slot.set_slot_item(it.item_id, 1, icon_p)
			slot.selected = (it.item_id == _emote_popup_chosen_id)
			slot.tooltip_text = "%s\nCâu mẫu: \"%s\"" % [ename, CosmeticRegistry.get_emote_preset_text(it.item_id)]
		else:
			slot.clear_slot()
			slot.selected = false
			slot.tooltip_text = ""
	if _emote_popup_page_lbl != null:
		_emote_popup_page_lbl.visible = (_spr_emote_popup_pagenum == null or not _spr_emote_popup_pagenum.is_valid())
		_emote_popup_page_lbl.text = "%d / %d" % [_emote_popup_page + 1, total_pages]
	if _emote_popup_btn_prev != null:
		_emote_popup_btn_prev.enable_btn(_emote_popup_page > 0)
	if _emote_popup_btn_next != null:
		_emote_popup_btn_next.enable_btn(_emote_popup_page + 1 < total_pages)
	if _emote_popup_bg_draw != null:
		_emote_popup_bg_draw.queue_redraw()


func _on_emote_popup_tile_clicked(tile_idx: int) -> void:
	var list_idx: int = _emote_popup_page * 9 + tile_idx
	if list_idx < 0 or list_idx >= _emote_popup_items.size():
		return
	var chosen: UserItem = _emote_popup_items[list_idx]
	_emote_popup_chosen_id = chosen.item_id
	if _emote_popup_macro_edit != null and _emote_popup_macro_edit.text.strip_edges().is_empty():
		_emote_popup_macro_edit.text = CosmeticRegistry.get_emote_preset_text(_emote_popup_chosen_id)
	_preview_emote_item(_emote_popup_chosen_id, _emote_popup_macro_edit.text if _emote_popup_macro_edit != null else "", false)
	_refresh_emote_popup_modal()


func _save_intro() -> void:
	_ensure_sim_windows()
	if _profile_edit_intro != null:
		sim_dialog.my_page_wnd.my_info_wnd.save_intro(_profile_edit_intro.text, ctx)
		if ctx != null:
			ctx.emit_ui_sound("Bt_c_Success")


func _draw_subtab_list_frames(spr: CAImageResource) -> void:
	_subtab_list.draw_bar_frames(_mypage_bg_draw, spr)


func _draw_tabbar_3slice(spr: CAImageResource) -> void:
	if spr == null or not spr.is_valid():
		return
	var t_left: Texture2D = spr.get_frame_texture(0)
	if t_left != null:
		_mypage_bg_draw.draw_texture(t_left, Vector2(226.0, 73.0))
	if spr.get_frame_count() >= 3:
		var t_mid: Texture2D = spr.get_frame_texture(1)
		if t_mid != null:
			_mypage_bg_draw.draw_texture_rect(t_mid, Rect2(230.0, 73.0, 342.0, 35.0), false)
		var t_right: Texture2D = spr.get_frame_texture(2)
		if t_right != null:
			_mypage_bg_draw.draw_texture(t_right, Vector2(572.0, 73.0))


func _draw_bar_sub_tap(btn: CACtrlButton) -> void:
	if btn == null or not btn.is_selected or _spr_bar_sub_tap == null or not _spr_bar_sub_tap.is_valid():
		return
	var p: Vector2 = btn.orig_pos
	var sz: Vector2 = btn.fixed_hitbox_size
	var t_l: Texture2D = _spr_bar_sub_tap.get_frame_texture(0)
	if t_l != null:
		_mypage_bg_draw.draw_texture(t_l, p)
	if _spr_bar_sub_tap.get_frame_count() >= 3:
		var t_m: Texture2D = _spr_bar_sub_tap.get_frame_texture(1)
		if t_m != null:
			_mypage_bg_draw.draw_texture_rect(t_m, Rect2(p.x + 2.0, p.y, maxf(0.0, sz.x - 4.0), sz.y), false)
		var t_r: Texture2D = _spr_bar_sub_tap.get_frame_texture(2)
		if t_r != null:
			_mypage_bg_draw.draw_texture(t_r, Vector2(p.x + sz.x - 2.0, p.y))


func _process(_delta: float) -> void:
	if not is_visible_in_tree() or char_selector_open:
		return
	var anim_tick: int = int(Time.get_ticks_msec() / 120)
	if anim_tick != _id_deco_anim_tick:
		_id_deco_anim_tick = anim_tick
		if _mypage_bg_draw != null:
			_mypage_bg_draw.queue_redraw()
		if _pet_bg_draw != null and _pet_bg_draw.is_visible_in_tree():
			_pet_bg_draw.queue_redraw()


func _draw_mypage_overlays() -> void:
	if active_main_tab == 0:
		_draw_tabbar_3slice(_spr_tabbar_info)
		_draw_subtab_list_frames(_spr_bar_myinfo)
	elif active_main_tab == 1:
		_draw_tabbar_3slice(_spr_tabbar_item)
		_draw_subtab_list_frames(_spr_bar_myitem)
	elif active_main_tab == 2:
		_draw_tabbar_3slice(_spr_tabbar_guild)
		_draw_subtab_list_frames(_spr_tabbar_guild)

	if active_main_tab == 0:
		match active_sub_tab:
			3:
				_draw_spr(_spr_sub_back_profile, Vector2(239.0, 114.0))
				var rec_spr: CAImageResource = _spr_sub_back_record_win if profile_record_mode == ID_BTN_TAB_WINNING else _spr_sub_back_record
				if rec_spr == null or not rec_spr.is_valid():
					rec_spr = _spr_sub_back_record
				_draw_spr(rec_spr, Vector2(237.0, 259.0))
				_draw_bar_sub_tap(_profile_btn_ladder)
				_draw_bar_sub_tap(_profile_btn_winning)
			4:
				_draw_spr(_spr_sub_back_couple, Vector2(239.0, 114.0))
			5:
				_draw_spr(_spr_sub_back_guild, Vector2(239.0, 114.0))
			6:
				_draw_spr(_spr_sub_back_ladder, Vector2(239.0, 114.0))
			7:
				_draw_spr(_spr_sub_back_win, Vector2(239.0, 114.0))
			8:
				_draw_spr(_spr_sub_back_title, Vector2(239.0, 114.0))
	elif active_main_tab == 1:
		match active_sub_tab:
			9:
				_draw_spr(_spr_sub_back_present, Vector2(239.0, 114.0))
			10:
				_draw_spr(_spr_sub_back_item, Vector2(239.0, 114.0))
			11:
				_draw_spr(_spr_sub_back_chara, Vector2(239.0, 114.0))
			12:
				_draw_spr(_spr_sub_back_emote, Vector2(239.0, 114.0))
			13:
				_draw_spr(_spr_sub_back_slot, Vector2(239.0, 114.0))
		_draw_spr(_spr_item_back, Vector2(239.0, 361.0))
	elif active_main_tab == 2:
		_draw_spr(_spr_sub_back_guild, Vector2(239.0, 114.0))

	# Left column sprite overlays (IDA sub_957A7F: gender icons MP_Img 13/14, lucci Shop/S_MoneyCount, EXP bar sub_955DBD)
	if not char_selector_open:
		# Avatar header strip: IDDeco (animated 120ms) + Ladder/Small_LD (+5,+3) + Etc/LevelIcons (+28,+5) matching Lobby
		if img_lib != null and ctx != null:
			var ld: Dictionary = ctx.get_active_cosmetic_loadout()
			var id_spec: Dictionary = ld.get("id_deco", {}) as Dictionary
			if not id_spec.is_empty():
				var id_tpl: String = str(id_spec.get("resolved_template", id_spec.get("template", "")))
				var id_res: CAImageResource = img_lib.load_sprite_candidates(CosmeticRegistry.expand_sprite_candidates(id_tpl, "Down"))
				if id_res != null and id_res.is_valid():
					var id_f: int = int(Time.get_ticks_msec() / 120) % maxi(1, id_res.get_frame_count())
					var id_tex: Texture2D = id_res.get_frame_texture(id_f)
					if id_tex != null:
						_mypage_bg_draw.draw_texture(id_tex, Vector2(59.0, 121.0) + id_res.get_frame_offset(id_f))
			var rank_res: CAImageResource = img_lib.load_sprite_candidates(["Ladder/Small_LD"])
			LobbyStageView._draw_rank_badge(_mypage_bg_draw, rank_res, Vector2(64.0, 124.0), int(ld.get("rank_icon", 1)))
			var lv_val: int = ctx.user_dynamic_info.level if ctx.user_dynamic_info != null else 1
			var lv_res: CAImageResource = img_lib.load_sprite_candidates([LevelIconDrawer.get_sprite_key()])
			if lv_res != null and lv_res.is_valid():
				for lv_idx: int in LevelIconDrawer.get_composite_frames(lv_val):
					if lv_idx >= 0 and lv_idx < lv_res.get_frame_count():
						var ltex: Texture2D = lv_res.get_frame_texture(lv_idx)
						if ltex != null:
							_mypage_bg_draw.draw_texture(ltex, Vector2(87.0, 126.0) + lv_res.get_frame_offset(lv_idx))
		if _spr_mp_img != null and _spr_mp_img.is_valid():
			if _spr_mp_img.get_frame_count() > 14:
				_draw_spr_frame_on(_mypage_bg_draw, _spr_mp_img, 13, Vector2(134.0, 389.0))
				_draw_spr_frame_on(_mypage_bg_draw, _spr_mp_img, 14, Vector2(184.0, 389.0))
		if _spr_money_count != null and _spr_money_count.is_valid() and _spr_money_count.get_frame_count() > 21:
			# Measured pixel-exact against MP_Stage faint LED '8' grid: 13 digits (9x13, step 10) + 4 commas (2x4, step 4), x=48..193, y=305
			var lucci_num: int = ctx.item_inventory.lucci_balance if (ctx != null and ctx.item_inventory != null) else 0
			var m_str: String = _format_comma_number(lucci_num)
			var total_w: float = 0.0
			for ci: int in range(m_str.length()):
				total_w += 4.0 if m_str.substr(ci, 1) == "," else 10.0
			var cur_x: float = 194.0 - total_w
			var money_y: float = 305.0
			for ci: int in range(m_str.length()):
				var ch: String = m_str.substr(ci, 1)
				if ch == ",":
					_draw_spr_frame_on(_mypage_bg_draw, _spr_money_count, 21, Vector2(cur_x + 1.0, money_y))
					cur_x += 4.0
				elif ch >= "0" and ch <= "9":
					_draw_spr_frame_on(_mypage_bg_draw, _spr_money_count, 11 + (ch.unicode_at(0) - 48), Vector2(cur_x, money_y))
					cur_x += 10.0
		if _spr_exp_bar != null and _spr_exp_bar.is_valid():
			if _spr_exp_bar.get_frame_count() > 16:
				var bg_t: Texture2D = _spr_exp_bar.get_frame_texture(16)
				if bg_t != null:
					_mypage_bg_draw.draw_texture(bg_t, Vector2(138.0, 415.0) + _spr_exp_bar.get_frame_offset(16))
			var permille: int = 0
			if ctx != null and ctx.user_dynamic_info != null:
				var req: int = maxi(1, ctx.user_dynamic_info.get_required_exp_for_next_level())
				permille = clampi(int(ctx.user_dynamic_info.exp * 999 / req), 0, 999)
			var bar_w: int = int(60 * permille / 999)
			if bar_w > 0 and _spr_exp_bar.get_frame_count() > 17:
				var fill_t: Texture2D = _spr_exp_bar.get_frame_texture(17)
				if fill_t != null:
					var f_off: Vector2 = _spr_exp_bar.get_frame_offset(17)
					var src_w: float = minf(float(bar_w), fill_t.get_size().x)
					var src_h: float = fill_t.get_size().y
					if src_w > 0.0 and src_h > 0.0:
						_mypage_bg_draw.draw_texture_rect_region(
							fill_t,
							Rect2(Vector2(139.0, 414.0) + f_off, Vector2(float(bar_w), src_h)),
							Rect2(Vector2.ZERO, Vector2(src_w, src_h))
						)
			if _spr_exp_bar.get_frame_count() > 11:
				var whole_pct: int = int(permille / 10)
				var tens_d: int = int(whole_pct / 10) % 10
				var ones_d: int = whole_pct % 10
				var tenths_d: int = permille % 10
				if whole_pct >= 10:
					_draw_spr_frame_on(_mypage_bg_draw, _spr_exp_bar, tens_d, Vector2(148.0, 418.0))
				_draw_spr_frame_on(_mypage_bg_draw, _spr_exp_bar, ones_d, Vector2(157.0, 418.0))
				_draw_spr_frame_on(_mypage_bg_draw, _spr_exp_bar, 11, Vector2(166.0, 418.0))
				_draw_spr_frame_on(_mypage_bg_draw, _spr_exp_bar, tenths_d, Vector2(172.0, 418.0))
				_draw_spr_frame_on(_mypage_bg_draw, _spr_exp_bar, 10, Vector2(181.0, 418.0))


func _draw_inv_pager_fg() -> void:
	if _inv_pager_fg == null or active_main_tab != 1:
		return
	var cur_page: int = sim_dialog.my_page_wnd.item_page_index if (sim_dialog != null and sim_dialog.my_page_wnd != null) else 0
	var block_start: int = int(cur_page / INV_PAGE_COUNT) * INV_PAGE_COUNT
	for p: int in range(INV_PAGE_COUNT):
		var page_idx: int = block_start + p
		var rect := Rect2(Vector2(293.0 + float(p) * 34.0, 489.0), Vector2(30.0, 22.0))
		var is_enabled: bool = (p < _inv_page_btns.size() and not _inv_page_btns[p].disabled)
		_draw_pager_two_digits(_inv_pager_fg, rect, page_idx + 1, page_idx == cur_page, is_enabled)


func _draw_pet_pager_fg() -> void:
	if _pet_pager_fg == null:
		return
	for p: int in range(PET_PAGE_COUNT):
		var rect := Rect2(Vector2(54.0 + float(p) * 34.0, 378.0), Vector2(28.0, 20.0))
		_draw_pager_two_digits(_pet_pager_fg, rect, p + 1, p == _pet_page_index, true)


func _draw_pager_two_digits(target: Control, rect: Rect2, page_num: int, is_active: bool, is_enabled: bool = true) -> void:
	if target == null:
		return
	var label_str: String = "%02d" % page_num
	if _spr_s_scr_num != null and _spr_s_scr_num.is_valid() and _spr_s_scr_num.get_frame_count() >= 10:
		# Shop/S_ScrNum: frames 0..9 = cyan (inactive), frames 11..20 = bright white (active)
		var base_idx: int = 11 if (is_active and _spr_s_scr_num.get_frame_count() >= 21) else 0
		var glyphs: Array[Texture2D] = []
		var total_w: float = 0.0
		for ci: int in range(label_str.length()):
			var d: int = int(label_str.substr(ci, 1))
			var tex: Texture2D = _spr_s_scr_num.get_frame_texture(base_idx + d)
			if tex != null:
				glyphs.append(tex)
				total_w += tex.get_size().x
		if glyphs.size() == 2:
			var cur_x: float = rect.position.x + roundf((rect.size.x - total_w) * 0.5)
			var mod_col: Color = Color.WHITE if (is_active or is_enabled) else Color(0.45, 0.58, 0.72, 0.55)
			for tex: Texture2D in glyphs:
				var tsz: Vector2 = tex.get_size()
				var dy: float = rect.position.y + roundf((rect.size.y - tsz.y) * 0.5)
				target.draw_texture(tex, Vector2(cur_x, dy), mod_col)
				cur_x += tsz.x
			return
	var font: Font = ThemeDB.fallback_font
	if font != null:
		var txt_col: Color = Color.WHITE if is_active else Color(0.58, 0.88, 1.0, 0.95)
		var baseline_y: float = rect.position.y + rect.size.y * 0.74
		target.draw_string_outline(font, Vector2(rect.position.x, baseline_y), label_str, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 11, 2, Color(0.03, 0.14, 0.38, 1.0))
		target.draw_string(font, Vector2(rect.position.x, baseline_y), label_str, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 11, txt_col)


func _draw_pet_overlays() -> void:
	_ensure_sim_windows()
	var pw: PetWnd = sim_dialog.pet_wnd
	if pw.active_pet_id >= 0:
		var drew_anim_pet: bool = false
		if img_lib != null and pw.active_pet_id > 0:
			var pet_spr: CAImageResource = img_lib.load_sprite_candidates([
				"Pet/Pet%03d_WalkingDown" % pw.active_pet_id,
				"Pet/Pet%03d_Blink" % pw.active_pet_id,
				"Pet/Pet%03d_blink" % pw.active_pet_id,
			])
			if pet_spr != null and pet_spr.is_valid():
				var pf: int = int(Time.get_ticks_msec() / 120) % maxi(1, pet_spr.get_frame_count())
				var ptex: Texture2D = pet_spr.get_frame_texture(pf)
				if ptex != null:
					var psz: Vector2 = ptex.get_size()
					var ppos: Vector2 = Vector2(roundf(87.0 - psz.x * 0.5), roundf(121.0 - psz.y * 0.5))
					_pet_bg_draw.draw_texture(ptex, ppos)
					drew_anim_pet = true
		if not drew_anim_pet and icon_renderer != null:
			var pet_path: String = ctx.resolve_item_icon_path_by_id(pw.active_pet_id, UserItem.CATEGORY_PET, CosmeticRegistry.SLOT_PET) if ctx != null else ""
			icon_renderer.draw_icon(_pet_bg_draw, pw.active_pet_id, Vector2(54.0, 88.0), 0, Vector2(66.0, 66.0), pet_path, Color.WHITE, true)
	if pw.is_sealed and _spr_pet_lock != null and _spr_pet_lock.is_valid():
		_draw_spr_on(_pet_bg_draw, _spr_pet_lock, Vector2(21.0, 79.0))

	# 10 hearts YÊU THƯƠNG bar (ca_part2.c sub_95D50C: (21 + 13*i, 179))
	var lit_hearts: int = clampi(int(round(clampf(float(pw.satiety) / float(maxi(1, pw.max_satiety)), 0.0, 1.0) * 10.0)), 0, 10)
	if pw.active_pet_id < 0:
		lit_hearts = 0
	var font: Font = ThemeDB.fallback_font
	for i: int in range(10):
		var hp := Vector2(21.0 + float(i) * 13.0, 179.0)
		if _spr_pet_heart != null and _spr_pet_heart.is_valid():
			var f_idx: int = 0 if i < lit_hearts else (1 if _spr_pet_heart.get_frame_count() > 1 else 0)
			var mod: Color = Color.WHITE if i < lit_hearts else Color(0.45, 0.45, 0.55, 0.5)
			var tex: Texture2D = _spr_pet_heart.get_frame_texture(f_idx)
			if tex != null:
				_pet_bg_draw.draw_texture(tex, hp + _spr_pet_heart.get_frame_offset(f_idx), mod)
		elif font != null:
			var hcol: Color = Color(1.0, 0.34, 0.56, 1.0) if i < lit_hearts else Color(0.32, 0.44, 0.62, 0.6)
			_pet_bg_draw.draw_string_outline(font, hp + Vector2(0.0, 11.0), "♥", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 1, Color(0.12, 0.06, 0.16))
			_pet_bg_draw.draw_string(font, hp + Vector2(0.0, 11.0), "♥", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, hcol)


func _draw_number_right_aligned(target: Control, spr: CAImageResource, val: int, right_pos: Vector2) -> void:
	if target == null or spr == null or not spr.is_valid():
		return
	var s: String = str(maxi(0, val))
	var step_x: float = 10.0
	var x: float = right_pos.x
	for i: int in range(s.length() - 1, -1, -1):
		var d: int = int(s.substr(i, 1))
		var tex: Texture2D = spr.get_frame_texture(d)
		if tex != null:
			x -= maxf(step_x, tex.get_size().x)
			target.draw_texture(tex, Vector2(x, right_pos.y) + spr.get_frame_offset(d))


func _draw_char_selector_bg() -> void:
	# Cover left column cleanly (202x372 @ (21, 73)) behind MP_BarSelCha 3-slice so nothing bleeds through
	_char_sel_layer.draw_rect(Rect2(21.0, 73.0, 202.0, 372.0), Color8(0, 128, 224), true)
	if _spr_char_sel_bg != null and _spr_char_sel_bg.is_valid():
		var t: Texture2D = _spr_char_sel_bg.get_frame_texture(0)
		if t != null:
			_char_sel_layer.draw_texture_rect(t, Rect2(21.0, 73.0, 202.0, 372.0), false)
	_draw_spr_on(_char_sel_layer, _spr_char_memo_bg, Vector2(28.0, 414.0))
	_draw_spr_on(_char_sel_layer, _spr_char_sel_zero, Vector2(120.0, 343.0))


func _draw_emote_popup_overlays() -> void:
	if _spr_emote_popup_pagenum == null or not _spr_emote_popup_pagenum.is_valid():
		return
	var total_pages: int = maxi(1, int((_emote_popup_items.size() + 8) / 9))
	var cur_page: int = clampi(_emote_popup_page + 1, 1, total_pages)
	_draw_pagenum_digits(_emote_popup_bg_draw, _spr_emote_popup_pagenum, cur_page, Vector2(164.0, 384.0), 13.0)
	var slash_t: Texture2D = _spr_emote_popup_pagenum.get_frame_texture(10)
	if slash_t != null:
		_emote_popup_bg_draw.draw_texture(slash_t, Vector2(190.0, 384.0))
	_draw_pagenum_digits(_emote_popup_bg_draw, _spr_emote_popup_pagenum, total_pages, Vector2(206.0, 384.0), 13.0)


func _draw_pagenum_digits(target: Control, spr: CAImageResource, num: int, pos: Vector2, step_x: float) -> void:
	var tens: int = clampi(int(num / 10) % 10, 0, 9)
	var ones: int = clampi(num % 10, 0, 9)
	var t_tens: Texture2D = spr.get_frame_texture(tens)
	var t_ones: Texture2D = spr.get_frame_texture(ones)
	if num >= 10 and t_tens != null:
		target.draw_texture(t_tens, pos)
	if t_ones != null:
		target.draw_texture(t_ones, Vector2(pos.x + step_x, pos.y))


func _draw_spr(spr: CAImageResource, pos: Vector2) -> void:
	_draw_spr_on(_mypage_bg_draw, spr, pos)


func _draw_spr_on(target: Control, spr: CAImageResource, pos: Vector2) -> void:
	_draw_spr_frame_on(target, spr, 0, pos)


func _draw_spr_frame_on(target: Control, spr: CAImageResource, frame_idx: int, pos: Vector2) -> void:
	if target == null or spr == null or not spr.is_valid():
		return
	if frame_idx < 0 or frame_idx >= spr.get_frame_count():
		return
	var tex: Texture2D = spr.get_frame_texture(frame_idx)
	if tex != null:
		target.draw_texture(tex, pos + spr.get_frame_offset(frame_idx))


func _on_command(cid: int) -> void:
	if cid >= ID_TAB_MAIN_BASE and cid <= ID_TAB_MAIN_BASE + 2:
		_select_main_tab(cid - ID_TAB_MAIN_BASE)
		return
	if cid >= ID_SUBTAB_BASE and cid <= ID_SUBTAB_BASE + 14:
		_select_sub_tab(3 + (cid - ID_SUBTAB_BASE))
		return
	if cid >= ID_CHAR_SLOT_BASE and cid <= ID_CHAR_SLOT_BASE + 9:
		if ctx != null:
			ctx.selected_character_id = cid - ID_CHAR_SLOT_BASE
		char_selector_open = false
		_sync_char_selector_ui()
		_refresh_all()
		return
	if cid >= ID_BTN_ITEM_CAT_BASE and cid <= ID_BTN_ITEM_CAT_BASE + 3:
		_ensure_sim_windows()
		sim_dialog.my_page_wnd.selected_item_category = cid - ID_BTN_ITEM_CAT_BASE
		sim_dialog.my_page_wnd.item_page_index = 0
		_refresh_item_pane()
		return
	if cid >= ID_INV_PAGE_BASE and cid < ID_INV_PAGE_BASE + INV_PAGE_COUNT:
		_ensure_sim_windows()
		sim_dialog.my_page_wnd.item_page_index = cid - ID_INV_PAGE_BASE
		if ctx != null:
			ctx.emit_ui_sound("Bt_c_Pop")
		_refresh_item_pane()
		return
	if cid >= ID_PET_PAGE_BASE and cid < ID_PET_PAGE_BASE + PET_PAGE_COUNT:
		_pet_page_index = cid - ID_PET_PAGE_BASE
		if ctx != null:
			ctx.emit_ui_sound("Bt_c_Pop")
		_refresh_pet_pane()
		return
	match cid:
		ID_BTN_CLOSE:
			close_dialog()
		ID_BTN_SELECT_CHAR:
			_toggle_char_selector()
		ID_INV_PAGE_PREV:
			_ensure_sim_windows()
			sim_dialog.my_page_wnd.item_page_index = maxi(0, sim_dialog.my_page_wnd.item_page_index - 1)
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Pop")
			_refresh_item_pane()
		ID_INV_PAGE_NEXT:
			_ensure_sim_windows()
			sim_dialog.my_page_wnd.item_page_index += 1
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Pop")
			_refresh_item_pane()
		ID_PET_PAGE_PREV:
			_pet_page_index = maxi(0, _pet_page_index - 1)
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Pop")
			_refresh_pet_pane()
		ID_PET_PAGE_NEXT:
			_pet_page_index += 1
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Pop")
			_refresh_pet_pane()
		ID_BTN_TAB_LADDER:
			_ensure_sim_windows()
			sim_dialog.my_page_wnd.my_info_wnd.on_ctrl_event(ID_BTN_TAB_LADDER)
			profile_record_mode = sim_dialog.my_page_wnd.my_info_wnd.record_mode
			_refresh_profile_pane()
		ID_BTN_TAB_WINNING:
			_ensure_sim_windows()
			sim_dialog.my_page_wnd.my_info_wnd.on_ctrl_event(ID_BTN_TAB_WINNING)
			profile_record_mode = sim_dialog.my_page_wnd.my_info_wnd.record_mode
			_refresh_profile_pane()
		ID_BTN_MON_RANK:
			_select_sub_tab(6)
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Pop")
		ID_BTN_BATTLE_RANK:
			_select_sub_tab(7)
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Pop")
		ID_BTN_GUILD_ACTION:
			_select_sub_tab(14 if _has_guild() else 5)
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Pop")
		ID_BTN_CHANGE_PWD:
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Pop")
		ID_BTN_BUY_INVEN:
			if ctx != null and ctx.item_inventory != null:
				var exp_res: Dictionary = ctx.item_inventory.expand_bag_slots(1000, 8, 120)
				if bool(exp_res.get("ok", false)):
					if ctx.lucci_display != null:
						ctx.lucci_display.set_lucci(ctx.item_inventory.lucci_balance, false)
					ctx.emit_ui_sound("Bt_c_Success")
					_refresh_all()
					item_equipped_changed.emit(-1, true)
				else:
					ctx.emit_ui_sound("Bt_c_Cancle")
		ID_BTN_SEARCH_INVEN:
			_search_bar_visible = not _search_bar_visible
			if active_main_tab != 1:
				_select_main_tab(1)
				_search_bar_visible = true
			if _search_edit != null:
				_search_edit.visible = _search_bar_visible
				if _search_bar_visible:
					_search_edit.grab_focus()
				else:
					_search_edit.text = ""
					_ensure_sim_windows()
					sim_dialog.my_page_wnd.item_search_query = ""
					_refresh_item_pane()
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Pop")
		CMD_EMOTE_POPUP_PREV:
			_emote_popup_page = maxi(0, _emote_popup_page - 1)
			_refresh_emote_popup_modal()
		CMD_EMOTE_POPUP_NEXT:
			_emote_popup_page += 1
			_refresh_emote_popup_modal()
		CMD_EMOTE_POPUP_NONE:
			_emote_popup_chosen_id = 0
			if _emote_popup_macro_edit != null:
				_emote_popup_macro_edit.text = ""
			_refresh_emote_popup_modal()
		CMD_EMOTE_POPUP_OK:
			if ctx != null:
				var macro_txt: String = _emote_popup_macro_edit.text if _emote_popup_macro_edit != null else ""
				if ctx.set_emote_slot(_emote_popup_editing_slot, _emote_popup_chosen_id, macro_txt):
					ctx.emit_ui_sound("Bt_c_Success")
					if _emote_popup_chosen_id > 0:
						_preview_emote_item(_emote_popup_chosen_id, macro_txt, true)
					item_equipped_changed.emit(-1, true)
				else:
					ctx.emit_ui_sound("Bt_c_Cancle")
			if _emote_popup_panel != null:
				_emote_popup_panel.visible = false
			_refresh_all()
		ID_EMOTE_POPUP_CANCEL:
			if _emote_popup_panel != null:
				_emote_popup_panel.visible = false
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Cancle")
		ID_PET_UPGRADE:
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Pop")
		ID_PET_FEED:
			_ensure_sim_windows()
			if sim_dialog.pet_wnd.feed_pet():
				if ctx != null:
					if ctx.user_pet_man != null:
						ctx.user_pet_man.feed_pet(-1, 1)
					ctx.sync_active_account_snapshot()
					ctx.emit_ui_sound("Bt_c_Success")
				_refresh_pet_pane()
		ID_PET_UNSEAL:
			_ensure_sim_windows()
			if sim_dialog.pet_wnd.unseal_pet():
				if ctx != null:
					if ctx.user_pet_man != null:
						ctx.user_pet_man.feed_pet(-1, 1)
					ctx.sync_active_account_snapshot()
					ctx.emit_ui_sound("Bt_c_Success")
				_refresh_pet_pane()
		ID_PET_LIMITLESS:
			_ensure_sim_windows()
			if sim_dialog.pet_wnd.set_limitless():
				if ctx != null:
					if ctx.user_pet_man != null:
						ctx.user_pet_man.unseal_limitless(-1)
					ctx.sync_active_account_snapshot()
					ctx.emit_ui_sound("Bt_c_Success")
				_refresh_pet_pane()
