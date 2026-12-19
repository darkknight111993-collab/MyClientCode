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
var _spr_exp_bar: CAImageResource = null
var _spr_char_sel_bg: CAImageResource = null
var _spr_char_memo_bg: CAImageResource = null
var _spr_char_sel_zero: CAImageResource = null
var _spr_sub_back_profile: CAImageResource = null
var _spr_sub_back_record: CAImageResource = null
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

# Kept as _avatar_view and _equip_avatar_view (CAGameSlotView 98x118) for compatibility
var _avatar_view: CAGameSlotView = null
var _equip_avatar_view: CAGameSlotView = null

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
var _profile_edit_title: CACtrlEdit = null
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

# Sub-tabs 4..8 (simple C-aligned panes bound to existing sim managers)
var _pane_simple_info: Control = null
var _simple_info_lbl: CACtrlLabel = null

# Tab 1 (MyItem) controls
var _pane_item: Control = null
var _item_cat_btns: Array[CACtrlButton] = []
var _chk_ladder_show: CACtrlToggle = null
var _inv_slot_nodes: Array[CACtrlSlotLayout] = []
var _item_info_lbl: CACtrlLabel = null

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

	_pet_btn_unseal = _make_orig_btn(ID_PET_UNSEAL, Vector2(19.0, 225.0), Vector2(62.0, 22.0), "Mở ấn")
	_pet_panel.add_child(_pet_btn_unseal)

	_pet_btn_limitless = _make_orig_btn(ID_PET_LIMITLESS, Vector2(87.0, 201.0), Vector2(68.0, 22.0), "Vĩnh viễn")
	_pet_panel.add_child(_pet_btn_limitless)

	_pet_name_edit = CACtrlEdit.new(ID_PET_NAME_EDIT, 20, false)
	_pet_name_edit.no_fallback_draw = true
	_pet_name_edit.set_orig_rect(19.0, 57.0, 138.0, 17.0)
	_pet_name_edit.apply_orig_style(true, 11)
	_pet_name_edit.editable = false
	_pet_panel.add_child(_pet_name_edit)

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

	# Fixed left controls (sub_95AF99, ca_part2.c:231950-232058)
	_btn_close = _make_orig_btn(ID_BTN_CLOSE, Vector2(54.0, 490.0), Vector2(118.0, 28.0), "Đóng")
	_mypage_panel.add_child(_btn_close)

	_btn_sel_char = _make_orig_btn(ID_BTN_SELECT_CHAR, Vector2(21.0, 73.0), Vector2(204.0, 38.0), "Chọn nhân vật")
	_mypage_panel.add_child(_btn_sel_char)

	_left_chk_1 = CACtrlToggle.new(ID_CHK_LEFT_1, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "", false)
	_left_chk_1.no_fallback_draw = true
	_left_chk_1.set_orig_pos(112.0, 390.0)
	_mypage_panel.add_child(_left_chk_1)

	_left_chk_2 = CACtrlToggle.new(ID_CHK_LEFT_2, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "", false)
	_left_chk_2.no_fallback_draw = true
	_left_chk_2.set_orig_pos(157.0, 390.0)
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
	# Build generic C-aligned info pane for Sub-Tabs 4..8 and Guild (14..17)
	_build_simple_info_pane()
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

	# 8013: (269, 130, 274, 29)
	_profile_edit_title = CACtrlEdit.new(ID_EDIT_PROFILE_TITLE, 48, false)
	_profile_edit_title.no_fallback_draw = true
	_profile_edit_title.set_orig_rect(269.0, 130.0, 274.0, 29.0)
	_profile_edit_title.apply_orig_style(true, 12)
	_profile_edit_title.text_submitted.connect(func(_t: String) -> void: _save_intro())
	_pane_profile.add_child(_profile_edit_title)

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
	_pane_profile.add_child(_profile_chk_show)

	_profile_lbl_show = CACtrlLabel.new(8020, "Hiển thị hồ sơ")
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

	# Field labels (sub_813A85, ca_part1.c:862097-862159)
	var fdefs: Array[Dictionary] = [
		{"x": 255.0, "y": 177.0, "w": 84.0, "t": "Giới thiệu"},
		{"x": 255.0, "y": 283.0, "w": 84.0, "t": "Thành tích"},
		{"x": 255.0, "y": 307.0, "w": 84.0, "t": "Cấp bậc"},
		{"x": 255.0, "y": 331.0, "w": 84.0, "t": "Kinh nghiệm"},
		{"x": 255.0, "y": 370.0, "w": 84.0, "t": "Điểm"},
		{"x": 255.0, "y": 394.0, "w": 84.0, "t": "Bang hội"},
		{"x": 255.0, "y": 418.0, "w": 84.0, "t": "Cặp đôi"},
		{"x": 405.0, "y": 370.0, "w": 84.0, "t": "Lucci"},
		{"x": 405.0, "y": 394.0, "w": 84.0, "t": "Cash"},
	]
	_profile_field_lbls.clear()
	for i: int in range(fdefs.size()):
		var d: Dictionary = fdefs[i]
		var fl := CACtrlLabel.new(8100 + i, str(d["t"]))
		fl.set_orig_rect(float(d["x"]), float(d["y"]), float(d["w"]), 16.0)
		fl.apply_outline_style(10, COL_LEFT_LABEL, COL_LEFT_LABEL_OUT)
		_pane_profile.add_child(fl)
		_profile_field_lbls.append(fl)

	# Value labels (sub_813E36, ca_part1.c:862224-862291)
	var vpos: Array[Vector2] = [
		Vector2(351.0, 283.0), # Win/Draw/Lose
		Vector2(351.0, 308.0), # Level
		Vector2(351.0, 333.0), # EXP
		Vector2(352.0, 370.0), # Ladder/Winning
		Vector2(352.0, 394.0), # Guild
		Vector2(352.0, 418.0), # Couple
		Vector2(505.0, 370.0), # Lucci
		Vector2(500.0, 394.0), # Cash
	]
	_profile_value_lbls.clear()
	for i: int in range(vpos.size()):
		var vl := CACtrlLabel.new(8200 + i, "")
		vl.set_orig_rect(vpos[i].x, vpos[i].y, 150.0, 16.0)
		vl.apply_outline_style(10, COL_VALUE_WHITE, COL_VALUE_OUT)
		_pane_profile.add_child(vl)
		_profile_value_lbls.append(vl)


func _build_simple_info_pane() -> void:
	_pane_simple_info = Control.new()
	_pane_simple_info.position = Vector2.ZERO
	_pane_simple_info.size = _mypage_size
	_pane_simple_info.visible = false
	_pane_simple_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mypage_panel.add_child(_pane_simple_info)

	_simple_info_lbl = CACtrlLabel.new(8300, "")
	_simple_info_lbl.set_orig_rect(256.0, 130.0, 300.0, 320.0)
	_simple_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_simple_info_lbl.apply_outline_style(11, COL_VALUE_WHITE, COL_VALUE_OUT)
	_pane_simple_info.add_child(_simple_info_lbl)


func _build_item_pane() -> void:
	_pane_item = Control.new()
	_pane_item.position = Vector2.ZERO
	_pane_item.size = _mypage_size
	_pane_item.visible = false
	_pane_item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mypage_panel.add_child(_pane_item)

	# Kept 98x118 CAGameSlotView for live equipment preview & test_ui_framework.gd
	_equip_avatar_view = CAGameSlotView.new("myinfo", true, "bottom")
	_equip_avatar_view.position = Vector2(246.0, 128.0)
	_equip_avatar_view.size = Vector2(98.0, 118.0)
	_pane_item.add_child(_equip_avatar_view)

	# 4 category sub-buttons (sub_8116E1: IDs 5100..5103)
	var cat_titles: Array[String] = ["Tất cả", "Đồ", "Trang trí", "Tiêu hao"]
	_item_cat_btns.clear()
	for i: int in range(4):
		var cb := _make_orig_btn(ID_BTN_ITEM_CAT_BASE + i, Vector2(360.0 + float(i) * 52.0, 118.0), Vector2(50.0, 20.0), cat_titles[i])
		cb.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		_pane_item.add_child(cb)
		_item_cat_btns.append(cb)

	# Selected item info label inside right upper pane
	_item_info_lbl = CACtrlLabel.new(5120, "")
	_item_info_lbl.set_orig_rect(356.0, 148.0, 210.0, 100.0)
	_item_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_item_info_lbl.apply_outline_style(10, COL_VALUE_WHITE, COL_VALUE_OUT)
	_pane_item.add_child(_item_info_lbl)

	# 4800: Ladder show checkbox @ (499, 326) (sub_82786A, ca_part1.c:876567-876569)
	_chk_ladder_show = CACtrlToggle.new(ID_CHK_LADDER_SHOW, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "", false)
	_chk_ladder_show.no_fallback_draw = true
	_chk_ladder_show.set_orig_pos(499.0, 326.0)
	_pane_item.add_child(_chk_ladder_show)

	# Shared inventory grid (sub_88E9F7 @ (259, 367))
	_inv_slot_nodes.clear()
	for r: int in range(INV_GRID_ROWS):
		for c: int in range(INV_GRID_COLS):
			var idx: int = r * INV_GRID_COLS + c
			var slot := CACtrlSlotLayout.new(idx, INV_CELL_SIZE)
			slot.position = INV_GRID_ORIGIN + Vector2(float(c) * (INV_CELL_SIZE.x + 1.0), float(r) * (INV_CELL_SIZE.y + 1.0))
			slot.slot_clicked.connect(func(s_idx: int, _iid: int) -> void:
				_on_inv_slot_clicked(s_idx)
			)
			slot.slot_double_clicked.connect(func(s_idx: int, _iid: int) -> void:
				_on_inv_slot_clicked(s_idx)
				_toggle_equip_selected()
			)
			_pane_item.add_child(slot)
			_inv_slot_nodes.append(slot)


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
	for d: Dictionary in defs:
		var sid: int = int(d["id"])
		var label_str: String = str(d["label"])
		var w: float = maxf(46.0, float(label_str.length()) * 7.0 + 16.0)
		var b := _make_orig_btn(ID_SUBTAB_BASE + (sid - 3), Vector2(cur_x, origin.y), Vector2(w, 20.0), label_str)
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

		# Fixed CMyPageWnd buttons (ca_part2.c: sub_95AF99)
		_btn_close.bind_sprite(img_lib, ["MyInfo/MP_BtExit"], Vector2(54.0, 490.0))
		_btn_sel_char.bind_sprite(img_lib, ["MyInfo/MP_BtSelChar"], Vector2(21.0, 73.0))
		_btn_buy_inven.bind_sprite(img_lib, ["MyInfo/MP_BtBuyBag"], Vector2(504.0, 486.0))
		_btn_search_inven.bind_sprite(img_lib, ["MyInfo/MP_BtSearch"], Vector2(242.0, 43.0))
		_btn_nexon_id.bind_sprite(img_lib, ["MyInfo/MP_BtNexonId"], Vector2(29.0, 437.0))
		_left_chk_1.bind_sprite(img_lib, ["Etc/BtCheckBox"])
		_left_chk_2.bind_sprite(img_lib, ["Etc/BtCheckBox"])
		_profile_chk_show.bind_sprite(img_lib, ["Etc/BtCheckBox"])
		_chk_ladder_show.bind_sprite(img_lib, ["MyInfo/MP_BtLadderShow", "Etc/BtCheckBox"])
		_profile_btn_chg_pwd.bind_sprite(img_lib, ["MyInfo/MP_BtChangePwd"], Vector2(314.0, 487.0))
		_profile_btn_mon_rank.bind_sprite(img_lib, ["MyInfo/MP_BtRank"], Vector2(324.0, 452.0))
		_profile_btn_bat_rank.bind_sprite(img_lib, ["MyInfo/MP_BtRank"], Vector2(477.0, 452.0))

		# CPetWnd buttons (ca_part2.c: sub_95E257)
		_pet_btn_upgrade.bind_sprite(img_lib, ["MyInfo/MP_Pet_Bt_Upgrade"], Vector2(108.0, 14.0))
		_pet_btn_feed.bind_sprite(img_lib, ["MyInfo/MP_Pet_feed", "MyInfo/MP_Pet_Feed_Short"], Vector2(19.0, 201.0))
		_pet_btn_unseal.bind_sprite(img_lib, ["MyInfo/MP_Pet_Unseal", "MyInfo/MP_Pet_Lock"], Vector2(19.0, 225.0))
		_pet_btn_limitless.bind_sprite(img_lib, ["MyInfo/MP_Pet_Limitless"], Vector2(87.0, 201.0))

		# Main tab sprites (ca_part2.c: sub_95A8EB)
		_main_tab_btns[0].bind_sprite(img_lib, ["MyInfo/MP_Tab_MyInfo"], _main_tab_btns[0].orig_pos)
		_main_tab_btns[1].bind_sprite(img_lib, ["MyInfo/MP_Tab_MyItem"], _main_tab_btns[1].orig_pos)
		_main_tab_btns[2].bind_sprite(img_lib, ["MyInfo/MP_Tab_MyGuild"], _main_tab_btns[2].orig_pos)

		# Shared sub-panel sprites
		_spr_tabbar_info = img_lib.load_sprite_candidates(["MyInfo/MP_BarMyInfo_Top", "MyInfo/MP_TabBar"])
		_spr_tabbar_item = img_lib.load_sprite_candidates(["MyInfo/MP_BarMyItem", "MyInfo/MP_TabBar_Item"])
		_spr_exp_bar = img_lib.load_sprite_candidates(["Etc/ExpImg"])
		_spr_char_sel_bg = img_lib.load_sprite_candidates(["MyInfo/MP_BarSelChar"])
		_spr_char_memo_bg = img_lib.load_sprite_candidates(["MyInfo/Cha_Memo"])
		_spr_char_sel_zero = img_lib.load_sprite_candidates(["MyInfo/SelZero"])
		_spr_sub_back_profile = img_lib.load_sprite_candidates(["MyInfo/MP_BackProfile"])
		_spr_sub_back_record = img_lib.load_sprite_candidates(["MyInfo/MP_BackInfoRecord"])
		_spr_sub_back_couple = img_lib.load_sprite_candidates(["Couple/CC_BackMyinfoCouple"])
		_spr_sub_back_guild = img_lib.load_sprite_candidates(["MyInfo/MP_Back_MyinfoGuild"])
		_spr_sub_back_ladder = img_lib.load_sprite_candidates(["MyInfo/MP_BackLadder"])
		_spr_sub_back_win = img_lib.load_sprite_candidates(["MyInfo/MP_BackWin"])
		_spr_sub_back_title = img_lib.load_sprite_candidates(["MyInfo/MP_Back_MyTitle"])
		_spr_sub_back_item = img_lib.load_sprite_candidates(["MyInfo/MP_Back_Item"])
		_spr_sub_back_chara = img_lib.load_sprite_candidates(["MyInfo/MP_Back_Chara"])
		_spr_sub_back_emote = img_lib.load_sprite_candidates(["MyInfo/MP_Back_Emote"])
		_spr_sub_back_present = img_lib.load_sprite_candidates(["MyInfo/MP_Back_Present"])
		_spr_sub_back_slot = img_lib.load_sprite_candidates(["MyInfo/MP_Back_Slot"])
		_spr_item_back = img_lib.load_sprite_candidates(["MyInfo/MP_ItemBack"])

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
			var spr_name: String = "MyInfo/MP_BtSelChar_Close" if char_selector_open else "MyInfo/MP_BtSelChar"
			_btn_sel_char.bind_sprite(img_lib, [spr_name, "MyInfo/MP_BtSelChar"], Vector2(21.0, y_pos))
	if _avatar_view != null:
		_avatar_view.visible = not char_selector_open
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
	if _equip_avatar_view != null:
		_equip_avatar_view.bind_slot(img_lib, null, char_id, loadout, pname, "myinfo", -1, lvl)
	if _left_edit_1 != null:
		_left_edit_1.text = pname
	if _left_edit_2 != null:
		_left_edit_2.text = "Lv.%d" % lvl
	if _left_id_val != null:
		_left_id_val.text = CAOrigUI.get_char_vn_name(char_id)
	if sim_dialog != null and sim_dialog.my_page_wnd.avatar_ctx != null and sim_dialog.my_page_wnd.avatar_ctx.preview_data != null:
		sim_dialog.my_page_wnd.avatar_ctx.preview_data.char_id = char_id
	for i: int in range(_char_slot_btns.size()):
		_char_slot_btns[i].set_selected(i == char_id)
	_refresh_pet_pane()


func _refresh_pet_pane() -> void:
	_ensure_sim_windows()
	if ctx != null:
		sim_dialog.sync_from_context(ctx)
	if _pet_name_edit != null:
		_pet_name_edit.text = sim_dialog.active_pet_name
	if _pet_limitless_lbl != null:
		if sim_dialog.pet_wnd.active_pet_id >= 0:
			_pet_limitless_lbl.text = "%d / %d" % [sim_dialog.pet_wnd.satiety, sim_dialog.pet_wnd.max_satiety]
		else:
			_pet_limitless_lbl.text = ""


func _refresh_active_pane() -> void:
	var is_profile: bool = (active_main_tab == 0 and active_sub_tab == 3)
	var is_item: bool = (active_main_tab == 1)
	var is_simple: bool = not is_profile and not is_item

	if _pane_profile != null:
		_pane_profile.visible = is_profile
	if _pane_item != null:
		_pane_item.visible = is_item
	if _pane_simple_info != null:
		_pane_simple_info.visible = is_simple
	if _btn_buy_inven != null:
		_btn_buy_inven.visible = is_item
	if _btn_guild_act != null:
		_btn_guild_act.visible = (active_main_tab == 2)

	if is_profile:
		_refresh_profile_pane()
	elif is_item:
		_refresh_item_pane()
	else:
		_refresh_simple_pane()


func _refresh_profile_pane() -> void:
	_ensure_sim_windows()
	var mi: MyInfoWnd = sim_dialog.my_page_wnd.my_info_wnd
	mi.sync_from_context(ctx)
	mi.record_mode = profile_record_mode

	if _profile_edit_title != null and _profile_edit_title.text != mi.title_text:
		_profile_edit_title.text = mi.title_text
	if _profile_edit_intro != null and _profile_edit_intro.text != mi.intro_text:
		_profile_edit_intro.text = mi.intro_text

	var gname: String = mi.guild_name if not mi.guild_name.is_empty() else "-"
	var couple_str: String = mi.couple_name if not mi.couple_name.is_empty() else "-"
	var lad_str: String = "0"
	if ctx != null and ctx.ladder_man != null and ctx.ladder_man.my_ladder_info != null:
		if mi.record_mode == MyInfoWnd.ID_BTN_TAB_WINNING:
			lad_str = "%dT-%dB-%dH" % [mi.ladder_wins, mi.ladder_losses, mi.ladder_draws]
		else:
			lad_str = "%d" % mi.ladder_rating

	var vals: Array[String] = [
		"%dT / %dH / %dB" % [mi.wins, mi.draws, mi.losses],
		"Lv.%d" % mi.level,
		"%d / %d" % [mi.cur_exp, mi.req_exp],
		lad_str,
		gname,
		couple_str,
		"%d" % mi.lucci_balance,
		"%d" % mi.cash_balance,
	]
	for i: int in range(mini(_profile_value_lbls.size(), vals.size())):
		_profile_value_lbls[i].text = vals[i]

	if _profile_btn_ladder != null:
		_profile_btn_ladder.set_selected(mi.record_mode == MyInfoWnd.ID_BTN_TAB_LADDER)
	if _profile_btn_winning != null:
		_profile_btn_winning.set_selected(mi.record_mode == MyInfoWnd.ID_BTN_TAB_WINNING)


func _refresh_simple_pane() -> void:
	if _simple_info_lbl == null:
		return
	_ensure_sim_windows()
	var mp: MyPageWnd = sim_dialog.my_page_wnd
	mp.sync_from_context(ctx)
	match active_sub_tab:
		4:
			if not mp.couple_wnd.partner_display.is_empty():
				var ring_txt: String = ctx.couple_mgr.ring_name if (ctx != null and ctx.couple_mgr != null) else ""
				_simple_info_lbl.text = "%s\n%s\nLv.%d (+%d%% EXP)" % [mp.couple_wnd.partner_display, ring_txt, mp.couple_wnd.couple_level, mp.couple_wnd.bonus_exp_pct]
			else:
				_simple_info_lbl.text = "Chưa có cặp đôi"
		5, 14, 15, 16, 17:
			var g_tab: int = clampi(active_sub_tab - 14, 0, 3) if active_sub_tab >= 14 else 0
			mp.my_guild_wnd.select_tab(g_tab)
			_simple_info_lbl.text = mp.my_guild_wnd.info_wnd.guild_name if mp.has_guild else "Chưa gia nhập Bang hội"
		6:
			if ctx != null and ctx.ladder_man != null and ctx.ladder_man.my_ladder_info != null:
				var li: LadderInfo = ctx.ladder_man.my_ladder_info
				var rank_s: String = ("#%d" % mp.ladder_wnd.local_rank) if mp.ladder_wnd.local_rank > 0 else "-"
				_simple_info_lbl.text = "%s (%s)\n%d\n%dT-%dB-%dH" % [mp.ladder_wnd.season_title, rank_s, li.rating, li.wins, li.losses, li.draws]
			else:
				_simple_info_lbl.text = "0"
		7:
			_simple_info_lbl.text = "%dT / %dH / %dB" % [mp.my_info_wnd.wins, mp.my_info_wnd.draws, mp.my_info_wnd.losses]
		8:
			_simple_info_lbl.text = ("#%d" % mp.title_wnd.equipped_title_id) if mp.title_wnd.equipped_title_id > 0 else "Chưa đeo danh hiệu"
		_:
			_simple_info_lbl.text = ""


func _refresh_item_pane() -> void:
	_ensure_sim_windows()
	var mp: MyPageWnd = sim_dialog.my_page_wnd
	mp.active_sub_tab = active_sub_tab
	visible_items = mp.get_visible_items_for_active_subtab(ctx)

	for i: int in range(_inv_slot_nodes.size()):
		var slot: CACtrlSlotLayout = _inv_slot_nodes[i]
		slot.icon_renderer = icon_renderer
		if i < visible_items.size():
			var ui: UserItem = visible_items[i]
			var icon_path: String = ""
			if ctx != null:
				var si: ShopItem = ctx.get_shop_item_for_inventory_id(ui.item_id)
				if si != null:
					icon_path = si.icon_png_path
			slot.set_slot_item(ui.item_id, ui.quantity, icon_path)
			slot.locked = ui.locked
			slot.equipped = ui.equipped
			slot.selected = (selected_item != null and selected_item.item_sn == ui.item_sn)
		else:
			slot.clear_slot()
			slot.selected = false

	if _item_info_lbl != null:
		if selected_item != null:
			var eq_s: String = "Đang mặc" if selected_item.equipped else "Trong kho"
			_item_info_lbl.text = "%s\nx%d • %s" % [selected_item.item_name, selected_item.quantity, eq_s]
		else:
			_item_info_lbl.text = ""


func _on_inv_slot_clicked(slot_idx: int) -> void:
	_ensure_sim_windows()
	if slot_idx >= 0 and slot_idx < visible_items.size():
		selected_item = visible_items[slot_idx]
		sim_dialog.my_page_wnd.inven_wnd.selected_sn = selected_item.item_sn
	else:
		selected_item = null
		sim_dialog.my_page_wnd.inven_wnd.selected_sn = -1
	_refresh_item_pane()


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
			ctx.emit_ui_sound("Bt_c_Success")
			item_equipped_changed.emit(selected_item.item_sn, true)
		else:
			ctx.emit_ui_sound("Bt_c_Cancle")
	mp.item_wnd.sync_from_inventory(ctx.item_inventory)
	_refresh_all()


func _save_intro() -> void:
	_ensure_sim_windows()
	if _profile_edit_intro != null:
		sim_dialog.my_page_wnd.my_info_wnd.save_intro(_profile_edit_intro.text, ctx)
		if ctx != null:
			ctx.emit_ui_sound("Bt_c_Success")


func _draw_mypage_overlays() -> void:
	# Sub-tab bar backdrops (sub_955B8F, ca_part2.c:228066-228080)
	if active_main_tab == 0 and _spr_tabbar_info != null and _spr_tabbar_info.is_valid():
		var t0: Texture2D = _spr_tabbar_info.get_frame_texture(0)
		if t0 != null:
			_mypage_bg_draw.draw_texture(t0, Vector2(226.0, 73.0))
	elif active_main_tab == 1 and _spr_tabbar_item != null and _spr_tabbar_item.is_valid():
		var t1: Texture2D = _spr_tabbar_item.get_frame_texture(0)
		if t1 != null:
			_mypage_bg_draw.draw_texture(t1, Vector2(226.0, 73.0))

	# Sub-tab back sprites (sub_81430D, sub_80EDE2, sub_83FC49, sub_8268BB, sub_8116E1, ...)
	if active_main_tab == 0:
		match active_sub_tab:
			3:
				_draw_spr(_spr_sub_back_profile, Vector2(238.0, 114.0))
				_draw_spr(_spr_sub_back_record, Vector2(237.0, 259.0))
			4:
				_draw_spr(_spr_sub_back_couple, Vector2(238.0, 114.0))
			5:
				_draw_spr(_spr_sub_back_guild, Vector2(238.0, 114.0))
			6:
				_draw_spr(_spr_sub_back_ladder, Vector2(238.0, 114.0))
			7:
				_draw_spr(_spr_sub_back_win, Vector2(238.0, 114.0))
			8:
				_draw_spr(_spr_sub_back_title, Vector2(238.0, 114.0))
	elif active_main_tab == 1:
		match active_sub_tab:
			9:
				_draw_spr(_spr_sub_back_present, Vector2(238.0, 114.0))
			10:
				_draw_spr(_spr_sub_back_item, Vector2(238.0, 114.0))
			11:
				_draw_spr(_spr_sub_back_chara, Vector2(238.0, 114.0))
			12:
				_draw_spr(_spr_sub_back_emote, Vector2(238.0, 114.0))
			13:
				_draw_spr(_spr_sub_back_slot, Vector2(238.0, 114.0))
		_draw_spr(_spr_item_back, INV_GRID_ORIGIN - Vector2(6.0, 6.0))

	# Left EXP bar (sub_955DBD, ca_part2.c:228137-228174)
	if not char_selector_open and _spr_exp_bar != null and _spr_exp_bar.is_valid():
		var bg_t: Texture2D = _spr_exp_bar.get_frame_texture(16)
		if bg_t != null:
			_mypage_bg_draw.draw_texture(bg_t, Vector2(138.0, 415.0))


func _draw_char_selector_bg() -> void:
	# Exact sub_957855 coords (ca_part2.c:229259-229264)
	_draw_spr_on(_char_sel_layer, _spr_char_sel_bg, Vector2(21.0, 73.0))
	_draw_spr_on(_char_sel_layer, _spr_char_memo_bg, Vector2(28.0, 414.0))
	_draw_spr_on(_char_sel_layer, _spr_char_sel_zero, Vector2(120.0, 343.0))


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
		ID_BTN_CHANGE_PWD:
			# C++ opens CUserPasswordDlg (not yet wired here).
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Pop")
		ID_BTN_BUY_INVEN:
			if ctx != null:
				ctx.emit_ui_sound("Bt_c_Pop")
		ID_BTN_SEARCH_INVEN:
			_refresh_item_pane()
		ID_PET_FEED:
			_ensure_sim_windows()
			if sim_dialog.pet_wnd.feed_pet():
				_refresh_pet_pane()
				if ctx != null:
					ctx.emit_ui_sound("Bt_c_Success")
