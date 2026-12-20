# @orig_class: CMyPageDialog, CMyPageWnd, CPetWnd
# @port_phase: P5_SOCIAL_MODES
class_name ProfilePartySystemDlgView
extends CAUIPanel

# Authentic C++ port of CMyPageDialog (ca_part1.c: sub_812697..sub_812A31),
# CMyPageWnd (ca_part2.c: sub_955218..sub_95BED0), and CPetWnd (ca_part2.c: sub_95D94F..sub_95E6E3).
# Zero invented tabs/cards/headers/emojis. Missing Assets degrade cleanly (no fallback boxes).

signal emotion_triggered(emote_code: String)
signal auto_match_requested(mode_label: String)
signal item_equipped_changed(item_sn: int, equipped: bool)
signal dialog_closed

# CMyPageWnd control IDs (ca_part2.c: sub_95AF99, sub_95A8EB, sub_959F13, sub_95863D)
const ID_BTN_CLOSE: int = 4500            # aMyinfoMpBtexit @ (54, 490)
const ID_CHK_LEFT_1: int = 4501           # aEtcBtcheckbox @ (112, 390)
const ID_CHK_LEFT_2: int = 4502           # aEtcBtcheckbox @ (157, 390)
const ID_BTN_BUY_INVEN: int = 4503        # aMyinfoMpBtbuyb @ (504, 486)
const ID_BTN_SELECT_CHAR: int = 4504      # aMyinfoMpBtselc @ (21, 73) / open (21, 440)
const ID_BTN_NEXON_ID: int = 4505         # aMyinfoMpBtnexo @ (29, 437)
const ID_EDIT_LEFT_1: int = 4507          # (119, 340, 90, 12)
const ID_EDIT_LEFT_2: int = 4508          # (119, 366, 90, 12)
const ID_BTN_GUILD_ACTION: int = 4509     # aMyinfoMpTabbar_1 @ (460, 81)
const ID_BTN_SEARCH_INVEN: int = 4511     # aMyinfoMpBtsear @ (242, 43)
const ID_CHAR_SLOT_BASE: int = 4600       # 4600..4609 (2x5 grid)
const ID_TAB_MAIN_BASE: int = 4700        # 4700=MyInfo, 4701=MyItem, 4702=MyGuild
const ID_SUBTAB_BASE: int = 4703          # 4703..4708 (MyInfo), 4709..4713 (MyItem), 4714..4717 (MyGuild)
const ID_CHK_LADDER_SHOW: int = 4800      # (499, 326)
const ID_BTN_ITEM_CAT_BASE: int = 5100    # 5100..5103 (sub_8116E1)

# Sub-tab 3 (CMyInfoWnd / sub_817366, sub_8152AB, ca_part1.c:863140-863487)
const ID_BTN_CHANGE_PWD: int = 8000       # (314, 487)
const ID_CHK_SHOW_PROFILE: int = 8001     # (412, 232)
const ID_BTN_TAB_LADDER: int = 8008       # (247, 349)
const ID_BTN_TAB_WINNING: int = 8009      # (297, 349)
const ID_BTN_MON_RANK: int = 8010         # (324, 452)
const ID_BTN_BATTLE_RANK: int = 8011      # (477, 452)
const ID_EDIT_PROFILE_INTRO: int = 8012   # (348, 179, 200, 40), max 90 chars
const ID_EDIT_PROFILE_TITLE: int = 8013   # (269, 130, 274, 29)

# CPetWnd control IDs (ca_part2.c: sub_95E257, sub_95E503)
const ID_PET_UPGRADE: int = 90000         # (108, 14)
const ID_PET_FEED: int = 90001            # (19, 201)
const ID_PET_UNSEAL: int = 90002          # (19, 201) / (21, 201)
const ID_PET_LIMITLESS: int = 90003       # (87, 201)
const ID_PET_NAME_EDIT: int = 90004       # (19, 57, 138, 17)
const ID_PET_LIMITLESS_LBL: int = 90005   # (24, 206, 124, 30)

# Fallback layout dimensions only used when MP_Stage / MP_Stage_Pet PNGs are absent
const FALLBACK_MYPAGE_SIZE: Vector2 = Vector2(598.0, 530.0)
const FALLBACK_PET_SIZE: Vector2 = Vector2(174.0, 340.0)

# C++ colors (ca_part2.c:228367-228370, ca_part1.c:862083-862084, 862212-862213)
const COL_LEFT_LABEL: Color = Color(119.0 / 255.0, 236.0 / 255.0, 1.0, 1.0)
const COL_LEFT_LABEL_OUT: Color = Color(0.0, 86.0 / 255.0, 161.0 / 255.0, 1.0)
const COL_LEFT_VAL: Color = Color(198.0 / 255.0, 247.0 / 255.0, 1.0, 1.0)
const COL_LEFT_VAL_OUT: Color = Color(0.0, 94.0 / 255.0, 193.0 / 255.0, 1.0)
const COL_VALUE_WHITE: Color = Color(1.0, 1.0, 1.0, 1.0)
const COL_VALUE_OUT: Color = Color(0.0, 105.0 / 255.0, 189.0 / 255.0, 1.0)
const COL_PET_LIMIT: Color = Color(13.0 / 255.0, 223.0 / 255.0, 1.0, 1.0)
const COL_PET_LIMIT_OUT: Color = Color(0.0, 61.0 / 255.0, 161.0 / 255.0, 1.0)
const COL_SEL_CHAR: Color = Color(24.0 / 255.0, 202.0 / 255.0, 1.0, 1.0)

# C++ 2x5 character slot positions (ca_part2.c:232322-232342, this[29563..29582])
const CHAR_SLOT_POS: Array[Vector2] = [
	Vector2(25.0, 79.0), Vector2(120.0, 79.0),
	Vector2(25.0, 145.0), Vector2(120.0, 145.0),
	Vector2(25.0, 211.0), Vector2(120.0, 211.0),
	Vector2(25.0, 277.0), Vector2(120.0, 277.0),
	Vector2(25.0, 343.0), Vector2(120.0, 343.0),
]

# Tab / sub-tab labels matching C++ sub_95A8EB / sub_95681B
const MYINFO_SUBTAB_DEFS: Array[Dictionary] = [
	{"id": 3, "label": "Hồ sơ"},
	{"id": 4, "label": "Cặp đôi"},
	{"id": 5, "label": "Bang hội"},
	{"id": 6, "label": "Đấu hạng"},
	{"id": 7, "label": "Thắng"},
	{"id": 8, "label": "Danh hiệu"},
]

const MYITEM_SUBTAB_DEFS: Array[Dictionary] = [
	{"id": 9, "label": "Quà"},
	{"id": 10, "label": "Vật phẩm"},
	{"id": 11, "label": "Nhân vật"},
	{"id": 12, "label": "Biểu cảm"},
	{"id": 13, "label": "Ô đồ"},
]

const MYGUILD_SUBTAB_DEFS: Array[Dictionary] = [
	{"id": 14, "label": "Thông tin"},
	{"id": 15, "label": "Thành viên"},
	{"id": 16, "label": "Bảng tin"},
	{"id": 17, "label": "Quản lý"},
]

# Inventory grid params from sub_88E9F7 call (ca_part2.c:227910)
const INV_GRID_ORIGIN: Vector2 = Vector2(259.0, 367.0)
const INV_GRID_COLS: int = 8
const INV_GRID_ROWS: int = 5
const INV_CELL_SIZE: Vector2 = Vector2(40.0, 38.0)

var ctx: AppContext = null
var img_lib: CAImageLib = null
var icon_renderer: CAIconRenderer = null

# Single CMyPageDialog sim instance (docks PetWnd, PetBagDialog, MyPageWnd, MyInfoWnd & reused sim sub-windows)
var sim_dialog: MyPageDialog = null

var active_main_tab: int = 0   # 0=MyInfo, 1=MyItem, 2=MyGuild
var active_sub_tab: int = 3    # 3..8 (MyInfo), 9..13 (MyItem), 14..17 (MyGuild)
var profile_record_mode: int = ID_BTN_TAB_LADDER # 8008=Ladder, 8009=Winning
var char_selector_open: bool = false
var selected_item: UserItem = null
var visible_items: Array[UserItem] = []

var _mypage_panel: CAUIPanel = null
var _pet_panel: CAUIPanel = null
var _mypage_size: Vector2 = FALLBACK_MYPAGE_SIZE
var _pet_size: Vector2 = FALLBACK_PET_SIZE

# Shared sprites (loaded verbatim by original MyInfo/ paths; null when Assets missing)
var _spr_tabbar_info: CAImageResource = null
var _spr_tabbar_item: CAImageResource = null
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

# Single left-column avatar preview (sub_95899F: center anchor (73, 155))
var _avatar_view: CAGameSlotView = null

# Main overlays
var _mypage_bg_draw: Control = null
var _main_tab_btns: Array[CACtrlButton] = []
var _subtab_btns: Array[CACtrlButton] = []
var _left_chk_1: CACtrlToggle = null
var _left_chk_2: CACtrlToggle = null
var _left_edit_1: CACtrlEdit = null
var _left_edit_2: CACtrlEdit = null
var _btn_close: CACtrlButton = null
var _btn_sel_char: CACtrlButton = null
var _btn_buy_inven: CACtrlButton = null
var _btn_search_inven: CACtrlButton = null
var _btn_nexon_id: CACtrlButton = null
var _btn_guild_act: CACtrlButton = null

# Character selector overlay (sub_95863D / sub_957855)
var _char_sel_layer: Control = null
var _char_slot_btns: Array[CACtrlButton] = []

# Left column labels (sub_9563CE)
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


const FACING_KEYS: Array[String] = ["Down", "Left", "Up", "Right"]
# CEmotionPopupDlg control IDs (ca_part1.c:859446-859473, 859838-859939)
const ID_EMOTE_POPUP_EDIT: int = 8000     # (159, 221, 180, 20), max 28 chars
const CMD_EMOTE_POPUP_OK: int = 8001      # Etc/BtOk @ (88, 428)
const ID_EMOTE_POPUP_CANCEL: int = 2      # Etc/BtCancel @ (204, 428)
const CMD_EMOTE_POPUP_NONE: int = 8002    # MyInfo/MP_BtNoenter @ (38, 262)
const CMD_EMOTE_POPUP_PREV: int = 8003    # Etc/BtLeft @ (108, 380)
const CMD_EMOTE_POPUP_NEXT: int = 8004    # Etc/BtRight @ (258, 380)
const ID_EMOTE_POPUP_TIP: int = 8005      # (33, 76, 330, 43)

# Tab 1 (MyItem) controls
var _pane_item: Control = null
var _avatar_hitbox: AvatarPreviewHitbox = null
var _item_cat_btns: Array[CACtrlButton] = []
var _chk_ladder_show: CACtrlToggle = null
var _inv_slot_nodes: Array[CACtrlSlotLayout] = []

# CMyPageCharaWnd (subtab 11)
var _chara_slots_root: Control = null
var _chara_slot_nodes: Array[CACtrlSlotLayout] = []
var _chara_slot_lbls: Array[CACtrlLabel] = []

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

# CSlotDecoWnd (subtab 13)
var _deco_slots_root: Control = null
var _deco_slot_nodes: Array[CACtrlSlotLayout] = []
var _deco_slot_lbls: Array[CACtrlLabel] = []

# CPetWnd controls
var _pet_btn_upgrade: CACtrlButton = null
var _pet_btn_feed: CACtrlButton = null
var _pet_btn_unseal: CACtrlButton = null
var _pet_btn_limitless: CACtrlButton = null
var _pet_name_edit: CACtrlEdit = null
var _pet_limitless_lbl: CACtrlLabel = null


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
	# Left window: CPetWnd (ca_part2.c: sub_95D94F)
	_pet_panel = CAUIPanel.new(90000, Vector2.ZERO, _pet_size)
	_pet_panel.draw_fallback_frame = false
	add_child(_pet_panel)

	_pet_btn_upgrade = _make_orig_btn(ID_PET_UPGRADE, Vector2(108.0, 14.0), Vector2(54.0, 22.0), "Nâng cấp")
	_pet_panel.add_child(_pet_btn_upgrade)

	_pet_btn_feed = _make_orig_btn(ID_PET_FEED, Vector2(19.0, 201.0), Vector2(62.0, 22.0), "Cho ăn")
	_pet_panel.add_child(_pet_btn_feed)

	# C++ sub_95E257: ID 90002 shares (19, 201) with ID 90001 (mutually exclusive feed vs unseal)
	_pet_btn_unseal = _make_orig_btn(ID_PET_UNSEAL, Vector2(19.0, 201.0), Vector2(62.0, 22.0), "Mở ấn")
	_pet_btn_unseal.visible = false
	_pet_panel.add_child(_pet_btn_unseal)

	_pet_btn_limitless = _make_orig_btn(ID_PET_LIMITLESS, Vector2(87.0, 201.0), Vector2(68.0, 22.0), "Vĩnh viễn")
	_pet_panel.add_child(_pet_btn_limitless)

	_pet_name_edit = CACtrlEdit.new(ID_PET_NAME_EDIT, 20, false)
	_pet_name_edit.no_fallback_draw = true
	_pet_name_edit.set_orig_rect(19.0, 57.0, 138.0, 17.0)
	_pet_name_edit.apply_orig_style(true, 11)
	_pet_name_edit.editable = false
	_pet_panel.add_child(_pet_name_edit)

	# C++ sub_95E503: 90005 shows aPetLimitlessun_0 ("Mở ấn vĩnh viễn"), not satiety
	_pet_limitless_lbl = CACtrlLabel.new(ID_PET_LIMITLESS_LBL, "")
	_pet_limitless_lbl.set_orig_rect(24.0, 206.0, 124.0, 30.0)
	_pet_limitless_lbl.apply_outline_style(10, COL_PET_LIMIT, COL_PET_LIMIT_OUT)
	_pet_limitless_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pet_panel.add_child(_pet_limitless_lbl)

	# Right window: CMyPageWnd (ca_part2.c: sub_95B832)
	_mypage_panel = CAUIPanel.new(9950, Vector2.ZERO, _mypage_size)
	_mypage_panel.draw_fallback_frame = false
	add_child(_mypage_panel)

	# Draw layer for CMyPageWnd sub-tab backdrops, EXP bar, tab bar caps (sub_955B8F / sub_955DBD / sub_81430D)
	_mypage_bg_draw = Control.new()
	_mypage_bg_draw.position = Vector2.ZERO
	_mypage_bg_draw.size = _mypage_size
	_mypage_bg_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mypage_bg_draw.draw.connect(_draw_mypage_overlays)
	_mypage_panel.add_child(_mypage_bg_draw)

	# Main tabs (sub_95A8EB: 4700=MyInfo, 4701=MyItem, 4702=MyGuild)
	_main_tab_btns.clear()
	var main_titles: Array[String] = ["Cá nhân", "Vật phẩm", "Bang hội"]
	for i: int in range(3):
		var tb := _make_orig_btn(ID_TAB_MAIN_BASE + i, Vector2(310.0 + float(i) * 84.0, 27.0), Vector2(84.0, 49.0), main_titles[i])
		tb.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		_mypage_panel.add_child(tb)
		_main_tab_btns.append(tb)

	# Avatar preview (sub_95899F: center anchor (73, 155), kept 98x118 for test_ui_framework.gd)
	_avatar_view = CAGameSlotView.new("myinfo", true, "bottom")
	_avatar_view.position = Vector2(24.0, 120.0)
	_avatar_view.size = Vector2(98.0, 118.0)
	_mypage_panel.add_child(_avatar_view)

	_avatar_hitbox = AvatarPreviewHitbox.new(Rect2(_avatar_view.position, _avatar_view.size), false)
	_avatar_hitbox.tooltip_text = "Chuột phải để xoay hướng nhân vật"
	_avatar_hitbox.right_clicked.connect(_rotate_avatar_preview)
	_mypage_panel.add_child(_avatar_hitbox)

	# Fixed left controls (sub_95AF99, ca_part2.c:231950-232058)
	_btn_close = _make_orig_btn(ID_BTN_CLOSE, Vector2(54.0, 490.0), Vector2(118.0, 28.0), "Đóng")
	_mypage_panel.add_child(_btn_close)

	_btn_sel_char = _make_orig_btn(ID_BTN_SELECT_CHAR, Vector2(21.0, 73.0), Vector2(204.0, 38.0), "Chọn nhân vật")
	_mypage_panel.add_child(_btn_sel_char)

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

	_btn_buy_inven = _make_orig_btn(ID_BTN_BUY_INVEN, Vector2(504.0, 486.0), Vector2(78.0, 26.0), "Mua túi")
	_mypage_panel.add_child(_btn_buy_inven)

	_btn_search_inven = _make_orig_btn(ID_BTN_SEARCH_INVEN, Vector2(242.0, 43.0), Vector2(64.0, 24.0), "Tìm")
	_mypage_panel.add_child(_btn_search_inven)

	_btn_nexon_id = _make_orig_btn(ID_BTN_NEXON_ID, Vector2(29.0, 437.0), Vector2(168.0, 24.0), "ID")
	_mypage_panel.add_child(_btn_nexon_id)

	_btn_guild_act = _make_orig_btn(ID_BTN_GUILD_ACTION, Vector2(460.0, 81.0), Vector2(102.0, 24.0), "Bang hội")
	_mypage_panel.add_child(_btn_guild_act)

	# Left edit controls (sub_959F13, ca_part2.c:231240-231257)
	_left_edit_1 = CACtrlEdit.new(ID_EDIT_LEFT_1, 12, false)
	_left_edit_1.no_fallback_draw = true
	_left_edit_1.set_orig_rect(119.0, 340.0, 90.0, 14.0)
	_left_edit_1.apply_orig_style(true, 10)
	_left_edit_1.editable = false
	_mypage_panel.add_child(_left_edit_1)

	_left_edit_2 = CACtrlEdit.new(ID_EDIT_LEFT_2, 10, false)
	_left_edit_2.no_fallback_draw = true
	_left_edit_2.set_orig_rect(119.0, 366.0, 90.0, 14.0)
	_left_edit_2.apply_orig_style(true, 10)
	_left_edit_2.editable = false
	_mypage_panel.add_child(_left_edit_2)

	# Left labels (sub_9563CE, ca_part2.c:228371-228387)
	var left_ys: Array[float] = [340.0, 366.0, 392.0, 418.0]
	var left_txts: Array[String] = ["Tên:", "Cấp:", "Hiển thị:", "Hạng:"]
	_left_lbls.clear()
	for i: int in range(left_ys.size()):
		var ll := CACtrlLabel.new(4520 + i, left_txts[i])
		ll.set_orig_rect(25.0, left_ys[i], 88.0, 16.0)
		ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ll.apply_outline_style(10, COL_LEFT_LABEL, COL_LEFT_LABEL_OUT)
		_mypage_panel.add_child(ll)
		_left_lbls.append(ll)

	_left_id_val = CACtrlLabel.new(4530, "")
	_left_id_val.set_orig_rect(115.0, 418.0, 96.0, 16.0)
	_left_id_val.apply_outline_style(10, COL_LEFT_VAL, COL_LEFT_VAL_OUT)
	_mypage_panel.add_child(_left_id_val)

	# Build Sub-Tab 3 (Profile & Record: sub_817366 / sub_8152AB / sub_813A85 / sub_813E36)
	_build_profile_pane()
	# Build Tab 1 (MyItem) pane with shared inventory grid (sub_88E9F7)
	_build_item_pane()
	# Build Character Selector overlay (sub_95863D / sub_957855) — on top of left column
	_build_char_selector_layer()

	_sync_dialog_positions()


func _build_profile_pane() -> void:
	_pane_profile = Control.new()
	_pane_profile.position = Vector2.ZERO
	_pane_profile.size = _mypage_size
	_pane_profile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mypage_panel.add_child(_pane_profile)

	# 8013: (269, 130, 274, 29) — static label in CMyInfoWnd (sub_41787F, ca_part1.c:863467-863482)
	_profile_title_lbl = CACtrlLabel.new(ID_EDIT_PROFILE_TITLE, "")
	_profile_title_lbl.set_orig_rect(269.0, 130.0, 274.0, 29.0)
	_profile_title_lbl.apply_outline_style(12, COL_VALUE_WHITE, COL_VALUE_OUT)
	_profile_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pane_profile.add_child(_profile_title_lbl)

	# 8012: (348, 179, 200, 40), max 90 chars (ca_part1.c:863170-863176)
	_profile_edit_intro = CACtrlMultiEdit.new(ID_EDIT_PROFILE_INTRO, 90)
	_profile_edit_intro.set_orig_rect(348.0, 179.0, 200.0, 40.0)
	_profile_edit_intro.apply_orig_style(true, 11)
	_profile_edit_intro.submit_requested.connect(func(_t: String) -> void: _save_intro())
	_profile_edit_intro.focus_exited.connect(_save_intro)
	_pane_profile.add_child(_profile_edit_intro)

	# 8001: Show My Profile checkbox @ (412, 232) + label @ (434, 233)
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

	# sub_813A85 (ca_part1.c:862176-862179): draws aShowmyprofile text directly at (434, 233)
	_profile_lbl_show = CACtrlLabel.new(0, "Hiển thị hồ sơ")
	_profile_lbl_show.set_orig_rect(434.0, 233.0, 120.0, 16.0)
	_profile_lbl_show.apply_outline_style(10, COL_LEFT_LABEL, COL_LEFT_LABEL_OUT)
	_pane_profile.add_child(_profile_lbl_show)

	# 8008 / 8009: Ladder / Winning buttons @ (247, 349), (297, 349), h=14 (ca_part1.c:863385-863440)
	_profile_btn_ladder = _make_orig_btn(ID_BTN_TAB_LADDER, Vector2(247.0, 349.0), Vector2(46.0, 14.0), "Ladder")
	_profile_btn_ladder.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
	_pane_profile.add_child(_profile_btn_ladder)

	_profile_btn_winning = _make_orig_btn(ID_BTN_TAB_WINNING, Vector2(297.0, 349.0), Vector2(52.0, 14.0), "Winning")
	_profile_btn_winning.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
	_pane_profile.add_child(_profile_btn_winning)

	# 8010 / 8011: Show rank buttons @ (324, 452) and (477, 452) (ca_part1.c:863189-863219)
	_profile_btn_mon_rank = _make_orig_btn(ID_BTN_MON_RANK, Vector2(324.0, 452.0), Vector2(68.0, 22.0), "Hạng quái")
	_pane_profile.add_child(_profile_btn_mon_rank)

	_profile_btn_bat_rank = _make_orig_btn(ID_BTN_BATTLE_RANK, Vector2(477.0, 452.0), Vector2(68.0, 22.0), "Hạng đấu")
	_pane_profile.add_child(_profile_btn_bat_rank)

	# 8000: Change Password button @ (314, 487), aMyinfoMpBtchan / aChangePassword (ca_part1.c:863139-863148)
	_profile_btn_chg_pwd = _make_orig_btn(ID_BTN_CHANGE_PWD, Vector2(314.0, 487.0), Vector2(96.0, 24.0), "Đổi mật khẩu")
	_pane_profile.add_child(_profile_btn_chg_pwd)

	# Field labels (sub_813A85, ca_part1.c:862097-862159) — centered around x=291/290 and x=446
	var fdefs: Array[Dictionary] = [
		{"x": 249.0, "y": 177.0, "w": 84.0, "t": "Giới thiệu"},
		{"x": 249.0, "y": 283.0, "w": 84.0, "t": "Thành tích"},
		{"x": 249.0, "y": 307.0, "w": 84.0, "t": "Cấp bậc"},
		{"x": 249.0, "y": 331.0, "w": 84.0, "t": "Kinh nghiệm"},
		{"x": 248.0, "y": 370.0, "w": 84.0, "t": "Điểm"},
		{"x": 248.0, "y": 394.0, "w": 84.0, "t": "Bang hội"},
		{"x": 248.0, "y": 418.0, "w": 84.0, "t": "Cặp đôi"},
		{"x": 404.0, "y": 370.0, "w": 84.0, "t": "Lucci"},
		{"x": 404.0, "y": 395.0, "w": 84.0, "t": "Cash"},
	]
	_profile_field_lbls.clear()
	for i: int in range(fdefs.size()):
		var d: Dictionary = fdefs[i]
		var fl := CACtrlLabel.new(8100 + i, str(d["t"]))
		fl.set_orig_rect(float(d["x"]), float(d["y"]), float(d["w"]), 16.0)
		fl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fl.apply_outline_style(10, COL_LEFT_LABEL, COL_LEFT_LABEL_OUT)
		_pane_profile.add_child(fl)
		_profile_field_lbls.append(fl)

	# Value labels (sub_813E36, ca_part1.c:862224-862299)
	var vpos: Array[Vector2] = [
		Vector2(351.0, 283.0), # Win/Draw/Lose
		Vector2(351.0, 308.0), # Level
		Vector2(351.0, 333.0), # EXP
		Vector2(352.0, 370.0), # Ladder/Winning
		Vector2(352.0, 394.0), # Guild / Win-Draw-Lose
		Vector2(352.0, 418.0), # Couple / Win rate
		Vector2(505.0, 370.0), # Lucci / Winning secondary
		Vector2(500.0, 394.0), # Cash
	]
	_profile_value_lbls.clear()
	for i: int in range(vpos.size()):
		var vl := CACtrlLabel.new(8200 + i, "")
		vl.set_orig_rect(vpos[i].x, vpos[i].y, 140.0, 16.0)
		vl.apply_outline_style(10, COL_VALUE_WHITE, COL_VALUE_OUT)
		_pane_profile.add_child(vl)
		_profile_value_lbls.append(vl)

	# Map rank value labels (sub_813E36, ca_part1.c:862251, 862264)
	_profile_mon_rank_val = CACtrlLabel.new(8210, "-")
	_profile_mon_rank_val.set_orig_rect(256.0, 457.0, 60.0, 16.0)
	_profile_mon_rank_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_profile_mon_rank_val.apply_outline_style(10, COL_VALUE_WHITE, COL_VALUE_OUT)
	_pane_profile.add_child(_profile_mon_rank_val)

	_profile_bat_rank_val = CACtrlLabel.new(8211, "-")
	_profile_bat_rank_val.set_orig_rect(409.0, 457.0, 60.0, 16.0)
	_profile_bat_rank_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_profile_bat_rank_val.apply_outline_style(10, COL_VALUE_WHITE, COL_VALUE_OUT)
	_pane_profile.add_child(_profile_bat_rank_val)


func _build_item_pane() -> void:
	_pane_item = Control.new()
	_pane_item.position = Vector2.ZERO
	_pane_item.size = _mypage_size
	_pane_item.visible = false
	_pane_item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mypage_panel.add_child(_pane_item)

	# 4 category sub-buttons (sub_8116E1: IDs 5100..5103, MP_BtItemBack00..03)
	var cat_titles: Array[String] = ["Tất cả", "Đồ", "Trang trí", "Tiêu hao"]
	_item_cat_btns.clear()
	for i: int in range(4):
		var cb := _make_orig_btn(ID_BTN_ITEM_CAT_BASE + i, Vector2(252.0 + float(i) * 76.0, 124.0), Vector2(72.0, 22.0), cat_titles[i])
		cb.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		_pane_item.add_child(cb)
		_item_cat_btns.append(cb)

	# Build specialized CMyPageCharaWnd (11), CEmotionWnd (12), and CSlotDecoWnd (13) slot panels
	_build_chara_slots_ui()
	_build_emote_slots_ui()
	_build_deco_slots_ui()

	# 4800: Ladder show checkbox @ (499, 326) (sub_82786A, ca_part1.c:876567-876607) — visible only on SUBTAB_SLOT (13)
	_chk_ladder_show = CACtrlToggle.new(ID_CHK_LADDER_SHOW, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "Hiện hạng", true)
	_chk_ladder_show.no_fallback_draw = true
	_chk_ladder_show.set_orig_pos(499.0, 326.0)
	_chk_ladder_show.toggled_state.connect(func(chk: bool) -> void:
		_ensure_sim_windows()
		sim_dialog.my_page_wnd.set_ladder_show(ctx, chk)
		if ctx != null:
			ctx.emit_ui_sound("Bt_c_CheckBox")
		_refresh_left_column()
		item_equipped_changed.emit(-1, chk)
	)
	_pane_item.add_child(_chk_ladder_show)

	# Shared inventory grid (sub_88E9F7 @ (259, 367))
	_inv_slot_nodes.clear()
	for r: int in range(INV_GRID_ROWS):
		for c: int in range(INV_GRID_COLS):
			var idx: int = r * INV_GRID_COLS + c
			var slot := CACtrlSlotLayout.new(idx, INV_CELL_SIZE)
			slot.position = INV_GRID_ORIGIN + Vector2(float(c) * (INV_CELL_SIZE.x + 1.0), float(r) * (INV_CELL_SIZE.y + 1.0))
			slot.accept_drop_tags = ["mypage_equipped"]
			slot.slot_clicked.connect(func(s_idx: int, _iid: int) -> void:
				_on_inv_slot_clicked(s_idx)
			)
			slot.slot_double_clicked.connect(func(s_idx: int, _iid: int) -> void:
				_on_inv_slot_clicked(s_idx)
				_activate_selected_item_by_subtab()
			)
			slot.slot_item_dropped.connect(func(_s_idx: int, payload: Dictionary) -> void:
				_on_inv_slot_unequip_dropped(payload)
			)
			_pane_item.add_child(slot)
			_inv_slot_nodes.append(slot)

	_build_emote_popup_modal()


func _build_chara_slots_ui() -> void:
	# CMyPageCharaWnd (ca_part1.c:855851, 856265-856317): 4 cols, label centered @ (288 + 75*(i%4), 179 + 78*(i/4))
	_chara_slots_root = Control.new()
	_chara_slots_root.position = Vector2.ZERO
	_chara_slots_root.size = _mypage_size
	_chara_slots_root.visible = false
	_chara_slots_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pane_item.add_child(_chara_slots_root)

	_chara_slot_nodes.clear()
	_chara_slot_lbls.clear()
	for i: int in range(10):
		var col: int = i % 4
		var row: int = int(i / 4)
		var lbl_cx: float = 288.0 + float(col) * 75.0
		var lbl_y: float = 179.0 + float(row) * 78.0
		var pos := Vector2(lbl_cx - 20.0, lbl_y - 40.0)
		var cslot := CACtrlSlotLayout.new(i, Vector2(40.0, 38.0))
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
		lbl.set_orig_rect(lbl_cx - 34.0, lbl_y, 68.0, 14.0)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.apply_outline_style(9, COL_LEFT_VAL, COL_LEFT_VAL_OUT)
		_chara_slots_root.add_child(lbl)
		_chara_slot_lbls.append(lbl)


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
	for i: int in range(8):
		var col: int = i % 4
		var row: int = int(i / 4)
		var lbl_cx: float = 289.0 + float(col) * 75.0
		var lbl_y: float = 246.0 + float(row) * 87.0
		var pos := Vector2(lbl_cx - 22.0, lbl_y - 42.0)
		var eslot := CACtrlSlotLayout.new(i, Vector2(44.0, 38.0))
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

		var lbl_txt: String = "Ô %d (Cặp)" % (i + 1) if i == 7 else "Phím %d" % (i + 1)
		var lbl := CACtrlLabel.new(4920 + i, lbl_txt)
		lbl.set_orig_rect(lbl_cx - 34.0, lbl_y, 68.0, 14.0)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.apply_outline_style(9, COL_LEFT_VAL, COL_LEFT_VAL_OUT)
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
	for i: int in range(10):
		var col: int = i % 5
		var row: int = int(i / 5)
		var extra_x: float = 6.0 if i == 9 else 0.0
		var lbl_cx: float = 279.0 + float(col) * 62.0 + extra_x
		var lbl_y: float = 212.0 + float(row) * 115.0
		var pos := Vector2(lbl_cx - 20.0, lbl_y - 42.0)
		var dslot := CACtrlSlotLayout.new(i, Vector2(40.0, 38.0))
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
		lbl.set_orig_rect(lbl_cx - 28.0, lbl_y, 56.0, 14.0)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.apply_outline_style(9, COL_LEFT_VAL, COL_LEFT_VAL_OUT)
		_deco_slots_root.add_child(lbl)
		_deco_slot_lbls.append(lbl)


func _build_emote_popup_modal() -> void:
	# CEmotionPopupDlg (ca_part1.c:859147..859945): MyInfo/MP_DigEmotion backdrop, IDs 8000..8005 & 2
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

	# 8005: Static tip box @ (33, 76, 330, 43) (ca_part1.c:859715-859720)
	_emote_popup_tip_lbl = CACtrlLabel.new(ID_EMOTE_POPUP_TIP, "")
	_emote_popup_tip_lbl.set_orig_rect(33.0, 76.0, 330.0, 43.0)
	_emote_popup_tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_emote_popup_tip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_emote_popup_tip_lbl.apply_outline_style(10, COL_VALUE_WHITE, COL_VALUE_OUT)
	_emote_popup_panel.add_child(_emote_popup_tip_lbl)

	# sub_80FD86 (ca_part1.c:859223-859243): headers @ (159, 142) / (159, 194) and slot desc @ (159, 168)
	_emote_popup_hdr_0 = CACtrlLabel.new(0, "Biểu cảm")
	_emote_popup_hdr_0.set_orig_rect(99.0, 142.0, 120.0, 16.0)
	_emote_popup_hdr_0.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_emote_popup_hdr_0.apply_outline_style(10, COL_LEFT_LABEL, COL_LEFT_LABEL_OUT)
	_emote_popup_panel.add_child(_emote_popup_hdr_0)

	_emote_popup_slot_lbl = CACtrlLabel.new(0, "")
	_emote_popup_slot_lbl.set_orig_rect(159.0, 168.0, 180.0, 16.0)
	_emote_popup_slot_lbl.apply_outline_style(10, COL_VALUE_WHITE, Color.BLACK)
	_emote_popup_panel.add_child(_emote_popup_slot_lbl)

	_emote_popup_hdr_1 = CACtrlLabel.new(0, "Câu nhanh")
	_emote_popup_hdr_1.set_orig_rect(99.0, 194.0, 120.0, 16.0)
	_emote_popup_hdr_1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_emote_popup_hdr_1.apply_outline_style(10, COL_LEFT_LABEL, COL_LEFT_LABEL_OUT)
	_emote_popup_panel.add_child(_emote_popup_hdr_1)

	# 8000: Macro text edit @ (159, 221, 180, 20), max 28 chars (ca_part1.c:859932-859938)
	_emote_popup_macro_edit = CACtrlEdit.new(ID_EMOTE_POPUP_EDIT, 28, false)
	_emote_popup_macro_edit.no_fallback_draw = true
	_emote_popup_macro_edit.set_orig_rect(159.0, 221.0, 180.0, 20.0)
	_emote_popup_macro_edit.apply_orig_style(true, 11)
	_emote_popup_panel.add_child(_emote_popup_macro_edit)

	# 8002: None button @ (38, 262) (ca_part1.c:859865-859876)
	_emote_popup_btn_none = _make_orig_btn(CMD_EMOTE_POPUP_NONE, Vector2(38.0, 262.0), Vector2(62.0, 34.0), "Trống")
	_emote_popup_panel.add_child(_emote_popup_btn_none)

	# 9 emote tiles (3x3 between None button on left and Prev/Next row @ y=380)
	_emote_popup_slots.clear()
	for i: int in range(9):
		var col: int = i % 3
		var row: int = int(i / 3)
		var pslot := CACtrlSlotLayout.new(i, Vector2(48.0, 36.0))
		pslot.position = Vector2(118.0 + float(col) * 56.0, 260.0 + float(row) * 38.0)
		pslot.slot_clicked.connect(func(idx: int, _iid: int) -> void:
			_on_emote_popup_tile_clicked(idx)
		)
		pslot.slot_double_clicked.connect(func(idx: int, _iid: int) -> void:
			_on_emote_popup_tile_clicked(idx)
			_on_command(CMD_EMOTE_POPUP_OK)
		)
		_emote_popup_panel.add_child(pslot)
		_emote_popup_slots.append(pslot)

	# 8003: Left button @ (108, 380) (ca_part1.c:859882-859892)
	_emote_popup_btn_prev = _make_orig_btn(CMD_EMOTE_POPUP_PREV, Vector2(108.0, 380.0), Vector2(28.0, 22.0), "<")
	_emote_popup_panel.add_child(_emote_popup_btn_prev)

	# Page label @ (164, 384) used only when Etc/PageNum sprite is absent
	_emote_popup_page_lbl = CACtrlLabel.new(8012, "1 / 1")
	_emote_popup_page_lbl.set_orig_rect(164.0, 384.0, 62.0, 18.0)
	_emote_popup_page_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_emote_popup_page_lbl.apply_outline_style(10, COL_VALUE_WHITE, COL_VALUE_OUT)
	_emote_popup_panel.add_child(_emote_popup_page_lbl)

	# 8004: Right button @ (258, 380) (ca_part1.c:859899-859907)
	_emote_popup_btn_next = _make_orig_btn(CMD_EMOTE_POPUP_NEXT, Vector2(258.0, 380.0), Vector2(28.0, 22.0), ">")
	_emote_popup_panel.add_child(_emote_popup_btn_next)

	# 8001: OK button @ (88, 428) (ca_part1.c:859838-859848)
	_emote_popup_btn_ok = _make_orig_btn(CMD_EMOTE_POPUP_OK, Vector2(88.0, 428.0), Vector2(88.0, 26.0), "Đồng ý")
	_emote_popup_panel.add_child(_emote_popup_btn_ok)

	# 2: Cancel button @ (204, 428) (ca_part1.c:859852-859862)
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

	_char_slot_btns.clear()
	for i: int in range(CHAR_SLOT_POS.size()):
		var sb := _make_orig_btn(ID_CHAR_SLOT_BASE + i, CHAR_SLOT_POS[i], Vector2(88.0, 62.0), CAOrigUI.get_char_vn_name(i))
		sb.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		_char_sel_layer.add_child(sb)
		_char_slot_btns.append(sb)


func _make_orig_btn(cid: int, pos: Vector2, sz: Vector2, caption: String) -> CACtrlButton:
	var b := CACtrlButton.new(cid, pos)
	b.no_fallback_draw = true
	b.fixed_hitbox_size = sz
	b.bind_sprite(null, [], pos, caption, sz, "blue", false)
	b.command_triggered.connect(_on_command)
	return b


func _sync_dialog_positions() -> void:
	# Exact CMyPageDialog::OnInit layout via sim_dialog (ca_part1.c:861282-861289)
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


func _has_guild() -> bool:
	return ctx != null and not ctx.active_guild_name.is_empty()


func _rebuild_main_tabs_layout() -> void:
	# Exact sub_95A8EB math via MyPageWnd
	_ensure_sim_windows()
	sim_dialog.my_page_wnd.has_guild = _has_guild()
	var tab_count: int = sim_dialog.my_page_wnd.get_main_tab_count()
	var start_x: float = sim_dialog.my_page_wnd.get_main_tab_start_x()
	for i: int in range(_main_tab_btns.size()):
		var b: CACtrlButton = _main_tab_btns[i]
		b.visible = (i < tab_count)
		b.set_orig_pos(start_x + float(i) * 84.0, 27.0)
		b.set_selected(i == active_main_tab)
	# sub_95A8EB (ca_part2.c:231742-231745): MyItem switches to MP_Tab_MyItem_2 when 3 tabs shown
	if img_lib != null and _main_tab_btns.size() >= 2:
		var item_tab_spr: String = "MyInfo/MP_Tab_MyItem" if tab_count == 2 else "MyInfo/MP_Tab_MyItem_2"
		_main_tab_btns[1].bind_sprite(img_lib, [item_tab_spr, "MyInfo/MP_Tab_MyItem"], _main_tab_btns[1].orig_pos)


func _rebuild_subtab_buttons() -> void:
	for b: CACtrlButton in _subtab_btns:
		b.queue_free()
	_subtab_btns.clear()

	var defs: Array[Dictionary] = []
	var origin: Vector2 = Vector2(243.0, 82.0)
	if active_main_tab == 0:
		defs = MYINFO_SUBTAB_DEFS
		origin = Vector2(243.0, 82.0)
	elif active_main_tab == 1:
		defs = MYITEM_SUBTAB_DEFS
		origin = Vector2(243.0, 82.0)
	else:
		defs = MYGUILD_SUBTAB_DEFS
		origin = Vector2(243.0, 82.0)

	var cur_x: float = origin.x
	var can_guild_admin: bool = (sim_dialog != null and sim_dialog.my_page_wnd != null and sim_dialog.my_page_wnd.my_guild_wnd != null and sim_dialog.my_page_wnd.my_guild_wnd.can_access_admin())
	for d: Dictionary in defs:
		var sid: int = int(d["id"])
		# sub_95AF99 (ca_part2.c:232164-232165): guild admin sub-tab 17 only when sub_99B18B(...) == 3
		if sid == MyPageWnd.SUBTAB_GUILD_ADMIN and not can_guild_admin:
			continue
		var label_str: String = str(d["label"])
		# sub_957B91 (ca_part2.c:229402-229408): width = measured_text + 8, height = 18
		var w: float = maxf(38.0, float(label_str.length()) * 7.0 + 8.0)
		var b := _make_orig_btn(ID_SUBTAB_BASE + (sid - 3), Vector2(cur_x, origin.y), Vector2(w, 18.0), label_str)
		b.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		b.set_selected(sid == active_sub_tab)
		_mypage_panel.add_child(b)
		_subtab_btns.append(b)
		cur_x += w + 4.0


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	icon_renderer = CAIconRenderer.new(img_lib, null)
	_ensure_sim_windows()
	if ctx != null:
		ctx.ensure_shop_catalog_loaded()
		sim_dialog.sync_from_context(ctx)
	if img_lib != null:
		# Main backgrounds (ca_part2.c:232228, 233929)
		var mp_bg: CAImageResource = img_lib.load_sprite_candidates(["MyInfo/MP_Stage"])
		if mp_bg != null and mp_bg.is_valid():
			_mypage_panel.set_bg_image(mp_bg)
			_mypage_size = mp_bg.get_frame_size(0) + Vector2(2.0, 2.0)
		else:
			_mypage_size = FALLBACK_MYPAGE_SIZE

		var pet_bg: CAImageResource = img_lib.load_sprite_candidates(["MyInfo/MP_Stage_Pet"])
		if pet_bg != null and pet_bg.is_valid():
			_pet_panel.set_bg_image(pet_bg)
			_pet_size = pet_bg.get_frame_size(0) + Vector2(2.0, 2.0)
		else:
			_pet_size = FALLBACK_PET_SIZE

		# Fixed CMyPageWnd buttons (ca_part2.c: sub_95AF99) — exact verified names from assets_compact.txt
		_btn_close.bind_sprite(img_lib, ["MyInfo/MP_BtExit"], Vector2(54.0, 490.0))
		_btn_sel_char.bind_sprite(img_lib, ["MyInfo/MP_BtSelChaDown"], Vector2(21.0, 73.0))
		_btn_buy_inven.bind_sprite(img_lib, ["MyInfo/MP_BtBuyBag"], Vector2(504.0, 486.0))
		_btn_search_inven.bind_sprite(img_lib, ["MyInfo/MP_BtSearchItem"], Vector2(242.0, 43.0))
		_btn_nexon_id.bind_sprite(img_lib, ["MyInfo/MP_BtNexonID"], Vector2(29.0, 437.0))
		_btn_guild_act.bind_sprite(img_lib, ["MyInfo/MP_TabBar-Guildsearch"], Vector2(460.0, 81.0))
		_left_chk_1.bind_sprite(img_lib, ["Etc/BtCheckBox"])
		_left_chk_2.bind_sprite(img_lib, ["Etc/BtCheckBox"])
		_profile_chk_show.bind_sprite(img_lib, ["Etc/BtCheckBox"])
		_chk_ladder_show.bind_sprite(img_lib, ["MyInfo/MP_BtLadderCheckBox", "Etc/BtCheckBox"])
		_profile_btn_chg_pwd.bind_sprite(img_lib, ["MyInfo/MP_BtChangePW"], Vector2(314.0, 487.0))
		_profile_btn_mon_rank.bind_sprite(img_lib, ["MyInfo/MP_BtRank"], Vector2(324.0, 452.0))
		_profile_btn_bat_rank.bind_sprite(img_lib, ["MyInfo/MP_BtRank"], Vector2(477.0, 452.0))

		# CPetWnd buttons (ca_part2.c: sub_95E257)
		_pet_btn_upgrade.bind_sprite(img_lib, ["MyInfo/MP_Pet_Bt_Upgrade"], Vector2(108.0, 14.0))
		_pet_btn_feed.bind_sprite(img_lib, ["MyInfo/MP_Pet_feed", "MyInfo/MP_Pet_Feed_Short"], Vector2(19.0, 201.0))
		_pet_btn_unseal.bind_sprite(img_lib, ["MyInfo/MP_Pet_Unseal", "MyInfo/MP_Pet_Lock"], Vector2(19.0, 201.0))
		_pet_btn_limitless.bind_sprite(img_lib, ["MyInfo/MP_Pet_LimitlessUnseal"], Vector2(87.0, 201.0))

		# Main tab sprites (ca_part2.c: sub_95A8EB)
		_main_tab_btns[0].bind_sprite(img_lib, ["MyInfo/MP_Tab_MyInfo"], _main_tab_btns[0].orig_pos)
		_main_tab_btns[1].bind_sprite(img_lib, ["MyInfo/MP_Tab_MyItem"], _main_tab_btns[1].orig_pos)
		_main_tab_btns[2].bind_sprite(img_lib, ["MyInfo/MP_Tab_Myguild"], _main_tab_btns[2].orig_pos)

		# Shared sub-panel sprites (exact case-sensitive paths from assets_compact.txt & C++)
		_spr_tabbar_info = img_lib.load_sprite_candidates(["MyInfo/MP_TabBarMyInfo"])
		_spr_tabbar_item = img_lib.load_sprite_candidates(["MyInfo/MP_TabBarMyItem"])
		_spr_bar_sub_tap = img_lib.load_sprite_candidates(["MyInfo/MP_BarSubTap"])
		_spr_exp_bar = img_lib.load_sprite_candidates(["Etc/ExpImg"])
		_spr_char_sel_bg = img_lib.load_sprite_candidates(["MyInfo/MP_BarSelCha"])
		_spr_char_memo_bg = img_lib.load_sprite_candidates(["MyInfo/Cha_memo"])
		_spr_char_sel_zero = img_lib.load_sprite_candidates(["MyInfo/Selzero"])
		_spr_sub_back_profile = img_lib.load_sprite_candidates(["MyInfo/MP_BackProfile"])
		_spr_sub_back_record = img_lib.load_sprite_candidates(["MyInfo/MP_BackInfoRecord"])
		_spr_sub_back_record_win = img_lib.load_sprite_candidates(["MyInfo/MP_BackWinningRecord"])
		_spr_sub_back_couple = img_lib.load_sprite_candidates(["Couple/CC_BackMyinfoCouple"])
		_spr_sub_back_guild = img_lib.load_sprite_candidates(["MyInfo/MP_Back_MyinfoGuild"])
		_spr_sub_back_ladder = img_lib.load_sprite_candidates(["MyInfo/MP_BackLadderSn", "MyInfo/MP_BackLadderRecord"])
		_spr_sub_back_win = img_lib.load_sprite_candidates(["MyInfo/MP_BackWinnigSeason"])
		_spr_sub_back_title = img_lib.load_sprite_candidates(["MyInfo/MP_Back_MyTitleSee"])
		_spr_sub_back_item = img_lib.load_sprite_candidates(["MyInfo/MP_Back_ItemDeco"])
		_spr_sub_back_chara = img_lib.load_sprite_candidates(["MyInfo/MP_Back_CharDeco"])
		_spr_sub_back_emote = img_lib.load_sprite_candidates(["MyInfo/MP_Back_Emotion"])
		_spr_sub_back_present = img_lib.load_sprite_candidates(["MyInfo/MP_Back_PremiumDeco"])
		_spr_sub_back_slot = img_lib.load_sprite_candidates(["MyInfo/MP_Back_SlotDeco"])
		_spr_item_back = img_lib.load_sprite_candidates(["MyInfo/MP_ItemBag"])

		# CItemWnd category tab sprites (sub_8116E1, ca_part1.c:860458-860466)
		for ci: int in range(_item_cat_btns.size()):
			_item_cat_btns[ci].bind_sprite(img_lib, ["MyInfo/MP_BtItemBack%02d" % ci], _item_cat_btns[ci].orig_pos)

		# CEmotionPopupDlg sprites (ca_part1.c:859188, 859844-859931)
		var dig_em: CAImageResource = img_lib.load_sprite_candidates(["MyInfo/MP_DigEmotion"])
		if dig_em != null and dig_em.is_valid() and _emote_popup_panel != null:
			_emote_popup_panel.set_bg_image(dig_em)
			var dsz: Vector2 = dig_em.get_frame_size(0)
			if dsz.x > 0.0 and dsz.y > 0.0:
				_emote_popup_panel.size = dsz
		_emote_popup_btn_ok.bind_sprite(img_lib, ["Etc/BtOk"], Vector2(88.0, 428.0))
		_emote_popup_btn_cancel.bind_sprite(img_lib, ["Etc/BtCancel"], Vector2(204.0, 428.0))
		_emote_popup_btn_none.bind_sprite(img_lib, ["MyInfo/MP_BtNoenter"], Vector2(38.0, 262.0))
		_emote_popup_btn_prev.bind_sprite(img_lib, ["Etc/BtLeft"], Vector2(108.0, 380.0))
		_emote_popup_btn_next.bind_sprite(img_lib, ["Etc/BtRight"], Vector2(258.0, 380.0))
		_spr_emote_popup_pagenum = img_lib.load_sprite_candidates(["Etc/PageNum"])
		if _emote_popup_page_lbl != null:
			_emote_popup_page_lbl.visible = (_spr_emote_popup_pagenum == null or not _spr_emote_popup_pagenum.is_valid())

	_sync_dialog_positions()
	_refresh_all()


func open_profile(tab_idx: int = 0) -> void:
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
	# CMyPageWnd has no invented System Notice tab; keep API compatible cleanly.
	open_profile(0)


func close_dialog() -> void:
	_ensure_sim_windows()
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
	if _btn_sel_char != null:
		var y_pos: float = 445.0 if char_selector_open else 73.0
		_btn_sel_char.set_orig_pos(21.0, y_pos)
		if img_lib != null:
			var spr_name: String = "MyInfo/MP_BtSelChaUp" if char_selector_open else "MyInfo/MP_BtSelChaDown"
			_btn_sel_char.bind_sprite(img_lib, [spr_name], Vector2(21.0, y_pos))
	if _avatar_view != null:
		_avatar_view.visible = not char_selector_open
	if _avatar_hitbox != null:
		_avatar_hitbox.visible = not char_selector_open
	for ll: CACtrlLabel in _left_lbls:
		ll.visible = not char_selector_open
	if _left_id_val != null:
		_left_id_val.visible = not char_selector_open
	if _left_edit_1 != null:
		_left_edit_1.visible = not char_selector_open
	if _left_edit_2 != null:
		_left_edit_2.visible = not char_selector_open
	if _left_chk_1 != null:
		_left_chk_1.visible = not char_selector_open
	if _left_chk_2 != null:
		_left_chk_2.visible = not char_selector_open
	if _btn_nexon_id != null:
		_btn_nexon_id.visible = not char_selector_open


func _refresh_all() -> void:
	_rebuild_main_tabs_layout()
	_rebuild_subtab_buttons()
	_refresh_left_column()
	_refresh_active_pane()
	if _mypage_bg_draw != null:
		_mypage_bg_draw.queue_redraw()


func _refresh_left_column() -> void:
	var pname: String = ctx.player_name if ctx != null and not ctx.player_name.is_empty() else "Player1"
	var char_id: int = ctx.selected_character_id if ctx != null else 0
	var loadout: Dictionary = ctx.get_active_cosmetic_loadout() if ctx != null else {}
	var lvl: int = ctx.profile_mgr.level if (ctx != null and ctx.profile_mgr != null) else 1
	if _avatar_view != null:
		_avatar_view.bind_slot(img_lib, null, char_id, loadout, pname, "myinfo", -1, lvl)
		_sync_avatar_facing(_avatar_view)
	if _left_edit_1 != null:
		_left_edit_1.text = pname
	if _left_edit_2 != null:
		_left_edit_2.text = "Lv.%d" % lvl
	if _left_id_val != null:
		# sub_9563CE (ca_part2.c:228374-228378) & sub_95A25A (231610-231612): numeric field formatted from v2[41]
		var rating: int = sim_dialog.my_page_wnd.my_info_wnd.ladder_rating if (sim_dialog != null and sim_dialog.my_page_wnd != null and sim_dialog.my_page_wnd.my_info_wnd != null) else 0
		_left_id_val.text = str(rating) if rating > 0 else "-"
	if sim_dialog != null and sim_dialog.my_page_wnd.avatar_ctx != null and sim_dialog.my_page_wnd.avatar_ctx.preview_data != null:
		sim_dialog.my_page_wnd.avatar_ctx.preview_data.char_id = char_id
	for i: int in range(_char_slot_btns.size()):
		_char_slot_btns[i].set_selected(i == char_id)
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
		_pet_btn_feed.visible = not pw.is_sealed
		_pet_btn_feed.enable_btn(has_pet and not pw.is_sealed)
	if _pet_btn_unseal != null:
		_pet_btn_unseal.visible = pw.is_sealed
		_pet_btn_unseal.enable_btn(has_pet and pw.is_sealed)
	if _pet_btn_limitless != null:
		_pet_btn_limitless.visible = has_pet and not pw.is_limitless
		_pet_btn_limitless.enable_btn(has_pet and not pw.is_limitless)
	if _pet_limitless_lbl != null:
		# C++ sub_95E503: 90005 shows aPetLimitlessun_0 ("Mở ấn vĩnh viễn"), not satiety
		if has_pet and pw.is_limitless:
			_pet_limitless_lbl.text = "Vĩnh viễn"
		elif has_pet and pw.is_sealed:
			_pet_limitless_lbl.text = "Mở ấn vĩnh viễn"
		else:
			_pet_limitless_lbl.text = ""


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
		_btn_search_inven.visible = is_item
	if _btn_guild_act != null:
		_btn_guild_act.visible = (active_main_tab == 2)
	if not is_item and _emote_popup_panel != null:
		_emote_popup_panel.visible = false
	# sub_811521 (ca_part1.c:860311) & sub_8116E1: 5100..5103 handled by SUBTAB_PRESENT (9) and SUBTAB_ITEM (10)
	for cb: CACtrlButton in _item_cat_btns:
		cb.visible = (active_main_tab == 1 and (active_sub_tab == MyPageWnd.SUBTAB_PRESENT or active_sub_tab == MyPageWnd.SUBTAB_ITEM))
	# sub_82786A (ca_part1.c:876555-876607): 4800 belongs to SUBTAB_SLOT (13) and gated by sub_943263()
	if _chk_ladder_show != null:
		_chk_ladder_show.visible = (active_main_tab == 1 and active_sub_tab == MyPageWnd.SUBTAB_SLOT and _is_slot_deco_extended())
		_chk_ladder_show.set_checked(sim_dialog.my_page_wnd.ladder_show_enabled, false)
	if _chara_slots_root != null:
		_chara_slots_root.visible = (active_main_tab == 1 and active_sub_tab == MyPageWnd.SUBTAB_CHARA)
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

	# Swap field labels between Ladder (8008) and Winning (8009) modes (sub_813A85)
	if _profile_field_lbls.size() >= 9:
		if is_win_mode:
			_profile_field_lbls[4].text = "Thắng"
			_profile_field_lbls[5].text = "Bại"
			_profile_field_lbls[6].text = "Hòa"
			_profile_field_lbls[7].text = "Tỷ lệ"
			_profile_field_lbls[8].text = ""
		else:
			_profile_field_lbls[4].text = "Điểm"
			_profile_field_lbls[5].text = "Bang hội"
			_profile_field_lbls[6].text = "Cặp đôi"
			_profile_field_lbls[7].text = "Lucci"
			_profile_field_lbls[8].text = "Cash"

	# Swap value positions & contents (sub_813E36:L862286-L862299)
	if _profile_value_lbls.size() >= 8:
		if is_win_mode:
			_profile_value_lbls[3].set_orig_pos(350.0, 370.0)
			_profile_value_lbls[4].set_orig_pos(350.0, 394.0)
			_profile_value_lbls[5].set_orig_pos(350.0, 418.0)
			_profile_value_lbls[6].set_orig_pos(499.0, 370.0)
			_profile_value_lbls[7].set_orig_pos(500.0, 394.0)
		else:
			_profile_value_lbls[3].set_orig_pos(352.0, 370.0)
			_profile_value_lbls[4].set_orig_pos(352.0, 394.0)
			_profile_value_lbls[5].set_orig_pos(352.0, 418.0)
			_profile_value_lbls[6].set_orig_pos(505.0, 370.0)
			_profile_value_lbls[7].set_orig_pos(500.0, 394.0)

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
	var paged: Dictionary = mp.get_paged_visible_items(ctx)
	var all_items: Array[UserItem] = []
	var raw_all: Variant = paged.get("all_items", [])
	if raw_all is Array:
		all_items.assign(raw_all as Array)
	visible_items.clear()
	var raw_page: Variant = paged.get("page_items", [])
	if raw_page is Array:
		visible_items.assign(raw_page as Array)
	for i: int in range(_item_cat_btns.size()):
		_item_cat_btns[i].set_selected(i == mp.selected_item_category)
	if selected_item != null and not all_items.has(selected_item):
		selected_item = null
		mp.inven_wnd.selected_sn = -1

	for i: int in range(_inv_slot_nodes.size()):
		var slot: CACtrlSlotLayout = _inv_slot_nodes[i]
		slot.icon_renderer = icon_renderer
		if i < visible_items.size():
			var ui: UserItem = visible_items[i]
			var icon_path: String = ctx.resolve_item_icon_path(ui) if ctx != null else ""
			var disp_name: String = ctx.resolve_item_display_name(ui) if ctx != null else ui.item_name
			slot.set_slot_item(ui.item_id, ui.quantity, icon_path)
			slot.locked = ui.locked
			slot.equipped = ui.equipped
			slot.selected = (selected_item != null and selected_item.item_sn == ui.item_sn)
			slot.drag_enabled = true
			slot.drag_tag = "mypage_inv"
			slot.drag_payload = {"tag": "mypage_inv", "item_sn": ui.item_sn, "item_id": ui.item_id, "equip_slot": ui.equip_slot}
			var status_tag: String = "Đang mặc" if ui.equipped else "Trong kho"
			var lock_tag: String = " • Đã khóa" if ui.locked else ""
			var dur_tag: String = "Vĩnh viễn" if ui.is_permanent() else ("%d ngày" % ui.remaining_days)
			slot.tooltip_text = "%s (x%d)\n%s%s • %s" % [disp_name, ui.quantity, status_tag, lock_tag, dur_tag]
		else:
			slot.clear_slot()
			slot.locked = false
			slot.drag_enabled = false
			slot.drag_payload = {}
			slot.selected = false
			slot.tooltip_text = ""

	if active_sub_tab == MyPageWnd.SUBTAB_CHARA:
		_refresh_chara_slots_ui()
	elif active_sub_tab == MyPageWnd.SUBTAB_EMOTE:
		_refresh_emote_slots_ui()
	elif active_sub_tab == MyPageWnd.SUBTAB_SLOT:
		_refresh_deco_slots_ui()


func _refresh_chara_slots_ui() -> void:
	var entries: Array[Dictionary] = sim_dialog.my_page_wnd.get_chara_slot_entries(ctx)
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
	var is_coupled: bool = ctx != null and ctx.couple_mgr != null and ctx.couple_mgr.is_coupled()
	for i: int in range(mini(8, _emote_slot_nodes.size())):
		var slot: CACtrlSlotLayout = _emote_slot_nodes[i]
		slot.icon_renderer = icon_renderer
		var data: Dictionary = ctx.get_emote_slot(i) if ctx != null else {"item_id": 0, "text": ""}
		var eid: int = int(data.get("item_id", 0))
		var etxt: String = str(data.get("text", ""))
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
		# sub_80F3C3 (ca_part1.c:858790): hide slot 7 label when sub_40176C() is true
		if i < _emote_slot_lbls.size():
			_emote_slot_lbls[i].visible = (i < 7 or not _is_legacy_locale_40176c())


func _is_legacy_locale_40176c() -> bool:
	# Mirrors C++ sub_40176C() (false in VN/non-KR build).
	return false


func _is_slot_deco_extended() -> bool:
	# Mirrors C++ sub_943263() (ca_part2.c:212090: returns sub_40176C() == 0).
	return not _is_legacy_locale_40176c()


func _refresh_deco_slots_ui() -> void:
	var entries: Array[Dictionary] = sim_dialog.my_page_wnd.get_deco_slot_entries(ctx)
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
		if bound != null:
			var icon_p: String = ctx.resolve_item_icon_path(bound) if ctx != null else ""
			var disp_n: String = ctx.resolve_item_display_name(bound) if ctx != null else bound.item_name
			slot.set_slot_item(bound.item_id, bound.quantity, icon_p)
			slot.equipped = true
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


func _on_inv_slot_right_clicked(_slot_idx: int) -> void:
	pass


func _activate_selected_item_by_subtab() -> void:
	if selected_item == null:
		return
	if active_sub_tab == MyPageWnd.SUBTAB_EMOTE or selected_item.equip_slot == CosmeticRegistry.SLOT_EMOTE:
		if ctx != null and ctx.set_emote_slot(_selected_emote_slot, selected_item.item_id):
			_preview_emote_item(selected_item.item_id, CosmeticRegistry.get_emote_preset_text(selected_item.item_id), true)
			_refresh_all()
			item_equipped_changed.emit(selected_item.item_sn, true)
		return
	_toggle_equip_selected()


func _toggle_equip_selected() -> void:
	if selected_item == null or ctx == null or ctx.item_inventory == null:
		return
	_ensure_sim_windows()
	var mp: MyPageWnd = sim_dialog.my_page_wnd
	if selected_item.equipped:
		if mp.inven_strategy.on_item_clicked(ctx.item_inventory, selected_item):
			ctx.sync_privileges_from_inventory()
			ctx.emit_ui_sound("Bt_c_Cancle")
			item_equipped_changed.emit(selected_item.item_sn, false)
	else:
		var res: Dictionary = ctx.item_inventory.equip_by_sn_for_char(selected_item.item_sn, ctx.selected_character_id)
		if bool(res.get("ok", false)):
			if mp.avatar_ctx != null:
				mp.avatar_ctx.equip_preview(selected_item.equip_slot, selected_item.item_id)
			ctx.sync_privileges_from_inventory()
			if selected_item.equip_slot == CosmeticRegistry.SLOT_FLAG:
				ctx.emit_flag_fanfare(CosmeticRegistry.get_spec(selected_item.item_id), ctx.selected_character_id, true)
			else:
				ctx.emit_ui_sound("Bt_c_Success")
			item_equipped_changed.emit(selected_item.item_sn, true)
		else:
			ctx.emit_ui_sound("Bt_c_Cancle")
	mp.item_wnd.sync_from_inventory(ctx.item_inventory)
	_refresh_all()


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
	var sn: int = int(payload.get("item_sn", -1))
	var it: UserItem = ctx.item_inventory.find_by_sn(sn)
	if it != null and it.equipped:
		if ctx.item_inventory.unequip_by_sn(sn):
			ctx.sync_privileges_from_inventory()
			ctx.emit_ui_sound("Bt_c_Cancle")
			item_equipped_changed.emit(sn, false)
			_refresh_all()


func _on_chara_slot_clicked(slot_idx: int) -> void:
	_ensure_sim_windows()
	var entries: Array[Dictionary] = sim_dialog.my_page_wnd.get_chara_slot_entries(ctx)
	if slot_idx < 0 or slot_idx >= entries.size():
		return
	var bound: UserItem = entries[slot_idx].get("bound_item", null) as UserItem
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
		ctx.emit_ui_sound("Bt_c_Cancle")
		item_equipped_changed.emit(bound.item_sn, false)
		_refresh_all()


func _on_deco_slot_clicked(slot_idx: int) -> void:
	_ensure_sim_windows()
	var entries: Array[Dictionary] = sim_dialog.my_page_wnd.get_deco_slot_entries(ctx)
	if slot_idx < 0 or slot_idx >= entries.size():
		return
	var bound: UserItem = entries[slot_idx].get("bound_item", null) as UserItem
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
	var lvl: int = ctx.profile_mgr.level if (ctx != null and ctx.profile_mgr != null) else 1
	var base_ld: Dictionary = ctx.get_active_cosmetic_loadout() if ctx != null else {}
	if not spec.is_empty():
		base_ld["emote"] = spec
	if _avatar_view != null:
		_avatar_view.custom_state_name = st_name
		_avatar_view.bind_slot(img_lib, null, ctx.selected_character_id if ctx != null else 0, base_ld, pname, "myinfo", -1, lvl)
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
		_emote_popup_slot_lbl.text = "Phím %d" % (_emote_popup_editing_slot + 1)
	_refresh_emote_popup_modal()
	if _emote_popup_panel != null:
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


func _draw_tabbar_3slice(spr: CAImageResource) -> void:
	# sub_955B8F (ca_part2.c:228066-228080): left cap @ 226, stretch (230,73,342,35), right cap @ 572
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
	# sub_81430D (ca_part1.c:862357-862396): 3-slice MP_BarSubTap behind active 8008/8009 button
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


func _draw_mypage_overlays() -> void:
	# Sub-tab bar backdrops (sub_955B8F, ca_part2.c:228066-228080)
	if active_main_tab == 0:
		_draw_tabbar_3slice(_spr_tabbar_info)
	elif active_main_tab == 1:
		_draw_tabbar_3slice(_spr_tabbar_item)

	# Sub-tab back sprites (sub_81430D, sub_80EDE2, sub_83FC49, sub_8268BB, sub_4F63F9, sub_512022, sub_8112ED, sub_8116E1, sub_80BFAF, sub_810955, sub_82786A)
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
		# ca_part1.c:858504, 859981, 860287: MP_ItemBag drawn at (239, 361)
		_draw_spr(_spr_item_back, Vector2(239.0, 361.0))

	# Left EXP bar (sub_955DBD, ca_part2.c:228137-228174)
	if not char_selector_open and _spr_exp_bar != null and _spr_exp_bar.is_valid():
		var bg_t: Texture2D = _spr_exp_bar.get_frame_texture(16)
		if bg_t != null:
			_mypage_bg_draw.draw_texture(bg_t, Vector2(138.0, 415.0))
		var permille: int = 0
		if ctx != null and ctx.profile_mgr != null:
			var req: int = maxi(1, ctx.profile_mgr.get_required_exp_for_next_level())
			permille = clampi(int(ctx.profile_mgr.exp * 999 / req), 0, 999)
		var bar_w: int = int(60 * permille / 999)
		if bar_w > 0 and _spr_exp_bar.get_frame_count() >= 18:
			var fill_t: Texture2D = _spr_exp_bar.get_frame_texture(17)
			if fill_t != null:
				_mypage_bg_draw.draw_texture_rect(fill_t, Rect2(139.0, 414.0, float(bar_w), 17.0), false)
		var pct_whole: int = int(permille / 10)
		var pct_dec: int = permille % 10
		var dot_t: Texture2D = _spr_exp_bar.get_frame_texture(11) if _spr_exp_bar.get_frame_count() > 11 else null
		var pct_t: Texture2D = _spr_exp_bar.get_frame_texture(10) if _spr_exp_bar.get_frame_count() > 10 else null
		if dot_t != null and pct_t != null and _spr_exp_bar.get_frame_count() >= 10:
			var d1: int = int(pct_whole / 10) % 10
			var d2: int = pct_whole % 10
			var t1: Texture2D = _spr_exp_bar.get_frame_texture(d1)
			var t2: Texture2D = _spr_exp_bar.get_frame_texture(d2)
			var td: Texture2D = _spr_exp_bar.get_frame_texture(pct_dec)
			if t1 != null and pct_whole >= 10:
				_mypage_bg_draw.draw_texture(t1, Vector2(148.0, 418.0))
			if t2 != null:
				_mypage_bg_draw.draw_texture(t2, Vector2(157.0, 418.0))
			_mypage_bg_draw.draw_texture(dot_t, Vector2(166.0, 418.0))
			if td != null:
				_mypage_bg_draw.draw_texture(td, Vector2(172.0, 418.0))
			_mypage_bg_draw.draw_texture(pct_t, Vector2(181.0, 418.0))


func _draw_char_selector_bg() -> void:
	# Exact sub_957855 coords (ca_part2.c:229259-229264)
	_draw_spr_on(_char_sel_layer, _spr_char_sel_bg, Vector2(21.0, 73.0))
	_draw_spr_on(_char_sel_layer, _spr_char_memo_bg, Vector2(28.0, 414.0))
	_draw_spr_on(_char_sel_layer, _spr_char_sel_zero, Vector2(120.0, 343.0))


func _draw_emote_popup_overlays() -> void:
	# ca_part1.c:859266-859272: Etc/PageNum at (164, 384), slash frame 10 at (190, 384), total at (206, 384)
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
	if target == null or spr == null or not spr.is_valid():
		return
	var tex: Texture2D = spr.get_frame_texture(0)
	if tex != null:
		target.draw_texture(tex, pos + spr.get_frame_offset(0))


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
	match cid:
		ID_BTN_CLOSE:
			close_dialog()
		ID_BTN_SELECT_CHAR:
			_toggle_char_selector()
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
		ID_BTN_NEXON_ID:
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Pop")
		ID_BTN_CHANGE_PWD:
			# C++ opens CUserPasswordDlg (not yet wired in this client).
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
				_refresh_pet_pane()
				if ctx != null:
					ctx.emit_ui_sound("Bt_c_Success")
		ID_PET_UNSEAL:
			_ensure_sim_windows()
			if sim_dialog.pet_wnd.unseal_pet():
				_refresh_pet_pane()
				if ctx != null:
					ctx.emit_ui_sound("Bt_c_Success")
		ID_PET_LIMITLESS:
			_ensure_sim_windows()
			if sim_dialog.pet_wnd.set_limitless():
				_refresh_pet_pane()
				if ctx != null:
					ctx.emit_ui_sound("Bt_c_Success")
