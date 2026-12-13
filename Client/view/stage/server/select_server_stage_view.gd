# @orig_class: CSelectServerStage, CSelectServerDlg, CSelectServerMan, CChannelInfo, CChannelCache, CChannelEnterTimer, CCandyExitDlg
# @port_phase: P3_2_SERVER_COMMON
class_name SelectServerStageView
extends CAStageBaseView

# Authentic 800x600 Crazy Arcade Server & Channel Selection Screen mirroring CSelectServerStage
# (Renew layout: SelectServerStage/CAStage_Renew, fallback Classic: SelectServerStage/CAStage).
# Coordinates and sprites verified directly against ca.exe (sub_854E1D, sub_856010, sub_857C23,
# sub_857EE1, sub_858AB4, sub_859233, sub_859747) and CGlobalUI (sub_5E1C29, sub_5E229A).

signal channel_entered(channel_def: Dictionary)
signal back_to_login_requested
signal open_option_requested
signal open_guide_requested
signal hidden_catch_requested

const MODE_CA: int = 0
const MODE_HC: int = 1

# Exact C++ tab order from sub_857C23 / sub_8585B8 (dword_E474E0..dword_E47534):
# 0=Novice, 1=Free, 2=Ladder, 3=Special, 4=Event
const TAB_DEFS: Array = [
	{
		"key": "Novice",
		"type": StageEnums.EChannelType.CHANNEL_NOVICE,
		"label": "Tân Thủ",
		"tab_sprite": "SelectServerStage/CH_Tab_Novice",
		"bar_sprite": "SelectServerStage/CH_ChBar_Novice",
		"explain": "Kênh dành cho người mới bắt đầu — tốc độ chuẩn, dễ làm quen.",
		"explain_color": Color(0.5647, 0.1882, 0.0, 1.0),
		"fallback_variant": "orange",
	},
	{
		"key": "Free",
		"type": StageEnums.EChannelType.CHANNEL_FREE,
		"label": "Tự Do",
		"tab_sprite": "SelectServerStage/CH_Tab_Free",
		"bar_sprite": "SelectServerStage/CH_ChBar_Free",
		"explain": "Kênh Tự Do — đầy đủ chế độ PvP Cổ Điển, Cướp Cờ, Zombie, Đội Trưởng.",
		"explain_color": Color(0.5412, 0.0, 0.0, 1.0),
		"fallback_variant": "red",
	},
	{
		"key": "Ladder",
		"type": StageEnums.EChannelType.CHANNEL_LADDER,
		"label": "Đấu Hạng",
		"tab_sprite": "SelectServerStage/CH_Tab_Ladder",
		"bar_sprite": "SelectServerStage/CH_ChBar_Ladder",
		"explain": "Kênh Đấu Hạng (Ladder) — thi đấu tích điểm xếp hạng mùa giải.",
		"explain_color": Color(0.3137, 0.0, 0.4471, 1.0),
		"fallback_variant": "purple",
	},
	{
		"key": "Special",
		"type": StageEnums.EChannelType.CHANNEL_SPECIAL,
		"label": "Đặc Biệt",
		"tab_sprite": "SelectServerStage/CH_Tab_Special",
		"bar_sprite": "SelectServerStage/CH_ChBar_Special",
		"explain": "Kênh Đặc Biệt — Săn Quái Vật, Boss Đột Kích & Chế độ RPG.",
		"explain_color": Color(0.5412, 0.0, 0.1804, 1.0),
		"fallback_variant": "purple",
	},
	{
		"key": "Event",
		"type": StageEnums.EChannelType.CHANNEL_EVENT,
		"label": "Sự Kiện",
		"tab_sprite": "SelectServerStage/CH_Tab_Event",
		"bar_sprite": "SelectServerStage/CH_ChBar_Event",
		"explain": "Kênh Sự Kiện & Mạng LAN (UDP :27015) — tổ chức phòng chơi nội bộ.",
		"explain_color": Color(0.0235, 0.3569, 0.0, 1.0),
		"fallback_variant": "green",
	},
]

const HC_CHANNELS: Array = [
	{"id": 901, "channel_id": 901, "type": StageEnums.EChannelType.CHANNEL_FREE, "name": "Ẩn Số Tự Do 01", "users": 68, "max_users": 200, "is_hc": true},
	{"id": 902, "channel_id": 902, "type": StageEnums.EChannelType.CHANNEL_FREE, "name": "Ẩn Số Tự Do 02", "users": 42, "max_users": 200, "is_hc": true},
	{"id": 903, "channel_id": 903, "type": StageEnums.EChannelType.CHANNEL_FREE, "name": "Ẩn Số Tự Do 03", "users": 19, "max_users": 200, "is_hc": true},
	{"id": 904, "channel_id": 904, "type": StageEnums.EChannelType.CHANNEL_FREE, "name": "Ẩn Số Cao Thủ 04", "users": 115, "max_users": 200, "is_hc": true},
]

const NOTICE_SLIDES: Array = [
	{
		"title": "CHÀO MỪNG ĐẾN VỚI CRAZY ARCADE",
		"body": "Chọn thẻ Kênh bên phải rồi nhấn trực tiếp vào một kênh để vào sảnh chờ.\nDùng mũi tên phía trên để chuyển giữa Boom Cổ Điển và Truy Tìm Ẩn Số.",
		"use_notice_img": true,
	},
	{
		"title": "CHẾ ĐỘ ĐẤU ĐA DẠNG & SĂN BOSS RPG",
		"body": "Thẻ Đặc Biệt mở các kênh Săn Quái Vật Mùa 1–2 và Đột Kích RPG.\nThẻ Đấu Hạng hỗ trợ thi đấu xếp hạng mùa giải cùng bảng thành tích.",
		"use_notice_img": false,
	},
	{
		"title": "CHƠI 2 NGƯỜI CÙNG MÁY & MẠNG LAN",
		"body": "Hỗ trợ 2 người chơi chung bàn phím ngay trong phòng chờ.\nVào thẻ Sự Kiện để tạo hoặc tham gia phòng chơi qua mạng nội bộ UDP.",
		"use_notice_img": false,
	},
]

var channel_defs: Array[Dictionary] = []
var selected_idx: int = 0
var enter_cooldown_sec: float = 0.0

var _is_renew: bool = true
var _game_mode: int = MODE_CA
var _active_tab: int = 1 # Default to Free tab like original CA when user has channels
var _current_page: int = 0
var _active_banner_idx: int = 0
var _global_bar_y: float = 560.0

# Cached original sprites
var _spr_logo_ca: CAImageResource = null
var _spr_logo_hc: CAImageResource = null
var _spr_mode_norm_ca: CAImageResource = null
var _spr_mode_norm_hc: CAImageResource = null
var _spr_notice_img: CAImageResource = null
var _spr_ch_bars: Array[CAImageResource] = []
var _spr_bar_user: CAImageResource = null
var _spr_rpg_bar_user: CAImageResource = null
var _spr_lobby_square: CAImageResource = null
var _spr_global_bar: CAImageResource = null
var _spr_ch_btn_norm: CAImageResource = null
var _spr_ch_btn_rpg: CAImageResource = null
var _spr_tab_res: Array[CAImageResource] = []
var _spr_page_num_res: CAImageResource = null

# Top Game Mode Switcher controls (Renew only)
var _btn_mode_left_card: CACtrlButton = null
var _btn_mode_right_card: CACtrlButton = null
var _btn_mode_arrow_l: CACtrlButton = null
var _btn_mode_arrow_r: CACtrlButton = null
var _mode_fallback_lbl: Label = null

# Left Notice Banner controls
var _banner_card_panel: PanelContainer = null
var _banner_title_lbl: Label = null
var _banner_body_lbl: Label = null
var _banner_num_btns: Array[CACtrlButton] = []

# Right Channel Panel controls
var _tab_btns: Array[CACtrlButton] = []
var _explain_lbl: Label = null
var _channel_btns: Array[CACtrlButton] = []
var _channel_overlay: Control = null
var _btn_page_left: CACtrlButton = null
var _btn_page_right: CACtrlButton = null
var _page_num_btns: Array[CACtrlButton] = []
var _page_num_lbls: Array[Label] = []

# GlobalUI Bottom Bar controls
var _btn_opt: CACtrlButton = null
var _btn_back: CACtrlButton = null
var _btn_guide: CACtrlButton = null
var _btn_exit: CACtrlButton = null

# Currently visible page slice (up to 8 in Renew / 10 in Classic)
var _visible_channels: Array[Dictionary] = []


func _init() -> void:
	super._init("SelectServerStage")
	_build_ui()


func _slots_per_page() -> int:
	# Mirrors sub_854E09: 8 slots (4x2) in Renew, 10 slots (5x2) in Classic
	return 8 if _is_renew else 10


func _tab_y() -> float:
	return 122.0 if _is_renew else 63.0


func _chbar_y() -> float:
	return 224.0 if _is_renew else 165.0


func _grid_y() -> float:
	return 278.0 if _is_renew else 218.0


func _page_btn_y() -> float:
	return 516.0 if _is_renew else 508.0


func _page_num_y() -> float:
	return 519.0 if _is_renew else 511.0


func _banner_y() -> float:
	return 164.0 if _is_renew else 118.0


func _banum_y() -> float:
	return 523.0 if _is_renew else 478.0


func _build_ui() -> void:
	# 1. Top Game Mode Switcher (Renew coordinates from ca_part2.c:11896-11982 & 12292-12297)
	_btn_mode_left_card = CACtrlButton.new(3003, Vector2(135.0, 0.0))
	_btn_mode_left_card.click_sound_wave = "Bt_c_Pop"
	_btn_mode_left_card.pressed.connect(func() -> void: _toggle_game_mode(-1))
	add_child(_btn_mode_left_card)

	_btn_mode_right_card = CACtrlButton.new(3004, Vector2(548.0, 0.0))
	_btn_mode_right_card.click_sound_wave = "Bt_c_Pop"
	_btn_mode_right_card.pressed.connect(func() -> void: _toggle_game_mode(1))
	add_child(_btn_mode_right_card)

	_mode_fallback_lbl = Label.new()
	_mode_fallback_lbl.position = Vector2(280.0, 26.0)
	_mode_fallback_lbl.size = Vector2(188.0, 44.0)
	_mode_fallback_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mode_fallback_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mode_fallback_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mode_fallback_lbl.add_theme_font_size_override("font_size", 16)
	_mode_fallback_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.72))
	_mode_fallback_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.16, 0.36))
	_mode_fallback_lbl.add_theme_constant_override("outline_size", 3)
	add_child(_mode_fallback_lbl)

	_btn_mode_arrow_l = CACtrlButton.new(3001, Vector2(249.0, 43.0))
	_btn_mode_arrow_l.click_sound_wave = "Bt_c_Pop"
	_btn_mode_arrow_l.pressed.connect(func() -> void: _toggle_game_mode(-1))
	add_child(_btn_mode_arrow_l)

	_btn_mode_arrow_r = CACtrlButton.new(3002, Vector2(472.0, 43.0))
	_btn_mode_arrow_r.click_sound_wave = "Bt_c_Pop"
	_btn_mode_arrow_r.pressed.connect(func() -> void: _toggle_game_mode(1))
	add_child(_btn_mode_arrow_r)

	# 2. Left Notice Banner fallback card (hidden when original notice image is drawn on slide 0)
	_banner_card_panel = PanelContainer.new()
	_banner_card_panel.position = Vector2(26.0, 164.0)
	_banner_card_panel.size = Vector2(360.0, 344.0)
	_banner_card_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_card_panel.add_theme_stylebox_override("panel", CAOrigUI.make_box(
		Color(0.08, 0.24, 0.48, 0.86),
		Color(0.55, 0.82, 1.0, 0.95),
		10, 2, 16, 16, 2
	))
	add_child(_banner_card_panel)

	var bvb := VBoxContainer.new()
	bvb.add_theme_constant_override("separation", 10)
	_banner_card_panel.add_child(bvb)

	_banner_title_lbl = Label.new()
	_banner_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_title_lbl.add_theme_font_size_override("font_size", 15)
	_banner_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.42))
	_banner_title_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.12, 0.28))
	_banner_title_lbl.add_theme_constant_override("outline_size", 2)
	bvb.add_child(_banner_title_lbl)

	_banner_body_lbl = Label.new()
	_banner_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_banner_body_lbl.add_theme_font_size_override("font_size", 13)
	_banner_body_lbl.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))
	bvb.add_child(_banner_body_lbl)

	# Banner page buttons CH_Bt_BaNum01..03 centered around x=206, y=523 (27px spacing, ca_part2.c:11264-11298)
	_banner_num_btns.clear()
	for bi: int in range(NOTICE_SLIDES.size()):
		var b_btn := CACtrlButton.new(4000 + bi, Vector2.ZERO)
		b_btn.click_sound_wave = "Bt_c_Pop"
		var b_cap: int = bi
		b_btn.pressed.connect(func() -> void: _select_banner(b_cap))
		add_child(b_btn)
		_banner_num_btns.append(b_btn)

	# 3. Right Panel — 5 Category Tabs (x = 401 + 71*i, y = 122 Renew / 63 Classic)
	_tab_btns.clear()
	for ti: int in range(TAB_DEFS.size()):
		var t_btn := CACtrlButton.new(900 + ti, Vector2(401.0 + 71.0 * float(ti), _tab_y()))
		t_btn.click_sound_wave = "Bt_c_Pop"
		var t_cap: int = ti
		t_btn.pressed.connect(func() -> void: _select_tab(t_cap))
		add_child(t_btn)
		_tab_btns.append(t_btn)

	# Channel Explanation Text at (420, chbar_y + 12) (ca_part2.c:10001)
	_explain_lbl = Label.new()
	_explain_lbl.position = Vector2(420.0, _chbar_y() + 10.0)
	_explain_lbl.size = Vector2(360.0, 26.0)
	_explain_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_explain_lbl.clip_text = true
	_explain_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_explain_lbl.add_theme_font_size_override("font_size", 12)
	add_child(_explain_lbl)

	# 4. Right Panel — Channel Slot Buttons (1500..1509, 2 cols x up to 5 rows)
	# Col 0: x = 428, Col 1: x = 595 (428 + 167), Row step: 56px (ca_part2.c:11871-11881)
	_channel_btns.clear()
	for si: int in range(10):
		var col: int = si % 2
		var row: int = floori(float(si) * 0.5)
		var bx: float = 595.0 if col == 1 else 428.0
		var by: float = _grid_y() + 56.0 * float(row)
		var c_btn := CACtrlButton.new(1500 + si, Vector2(bx, by))
		c_btn.click_sound_wave = "Bt_c_Success"
		var s_cap: int = si
		c_btn.pressed.connect(func() -> void: _on_channel_slot_pressed(s_cap))
		add_child(c_btn)
		_channel_btns.append(c_btn)

	# Painter's overlay on top of channel buttons (draws channel name, 6-segment user load bar, LobbySquare icon)
	_channel_overlay = _ChannelOverlayControl.new(self)
	_channel_overlay.position = Vector2.ZERO
	_channel_overlay.size = Vector2(800.0, 600.0)
	_channel_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_channel_overlay)

	# 5. Pagination Controls: CH_Bt_Left (490, 516), 5x CH_Bt_ChNum (521 + 30*i, 519), CH_Bt_Right (676, 516)
	_btn_page_left = CACtrlButton.new(0, Vector2(490.0, _page_btn_y()))
	_btn_page_left.click_sound_wave = "Bt_c_Pop"
	_btn_page_left.pressed.connect(func() -> void: _step_page(-1))
	add_child(_btn_page_left)

	_page_num_btns.clear()
	_page_num_lbls.clear()
	for pi: int in range(5):
		var px: float = 521.0 + 30.0 * float(pi)
		var py: float = _page_num_y()
		var p_btn := CACtrlButton.new(2500 + pi, Vector2(px, py))
		p_btn.click_sound_wave = "Bt_c_Pop"
		var p_cap: int = pi
		p_btn.pressed.connect(func() -> void: _set_page(p_cap))
		add_child(p_btn)
		_page_num_btns.append(p_btn)

		var p_lbl := Label.new()
		p_lbl.position = Vector2(px + 2.0, py + 1.0)
		p_lbl.size = Vector2(22.0, 20.0)
		p_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		p_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		p_lbl.text = str(pi + 1)
		p_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_lbl.add_theme_font_size_override("font_size", 11)
		p_lbl.add_theme_color_override("font_color", Color.WHITE)
		p_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.14, 0.34))
		p_lbl.add_theme_constant_override("outline_size", 2)
		add_child(p_lbl)
		_page_num_lbls.append(p_lbl)

	_btn_page_right = CACtrlButton.new(1, Vector2(676.0, _page_btn_y()))
	_btn_page_right.click_sound_wave = "Bt_c_Pop"
	_btn_page_right.pressed.connect(func() -> void: _step_page(1))
	add_child(_btn_page_right)

	# 6. GlobalUI Bottom Bar buttons (exact CGlobalUI X coords from ca_part1.c:399112-399491)
	_btn_opt = CACtrlButton.new(6000, Vector2(17.0, _global_bar_y + 6.0))
	_btn_opt.click_sound_wave = "Bt_c_Pop"
	_btn_opt.tooltip_text = "Cài đặt hệ thống"
	_btn_opt.pressed.connect(func() -> void: open_option_requested.emit())
	add_child(_btn_opt)

	_btn_back = CACtrlButton.new(6001, Vector2(101.0, _global_bar_y + 6.0))
	_btn_back.click_sound_wave = "Bt_c_Out"
	_btn_back.tooltip_text = "Quay lại màn hình đăng nhập"
	_btn_back.pressed.connect(_on_back_pressed)
	add_child(_btn_back)

	_btn_guide = CACtrlButton.new(6009, Vector2(662.0, _global_bar_y + 6.0))
	_btn_guide.click_sound_wave = "Bt_c_Pop"
	_btn_guide.tooltip_text = "Hướng dẫn chơi"
	_btn_guide.pressed.connect(func() -> void: open_guide_requested.emit())
	add_child(_btn_guide)

	_btn_exit = CACtrlButton.new(6014, Vector2(749.0, _global_bar_y + 6.0))
	_btn_exit.click_sound_wave = "Bt_c_Out"
	_btn_exit.tooltip_text = "Đăng xuất"
	_btn_exit.pressed.connect(_on_back_pressed)
	add_child(_btn_exit)

	_sync_all_visuals()


func refresh_assets() -> void:
	# Detect Renew vs Classic background
	_is_renew = true
	if img_lib != null:
		var renew_res: CAImageResource = img_lib.load_static_bitmap_candidates(["SelectServerStage/CAStage_Renew"])
		if renew_res != null and renew_res.is_valid():
			_is_renew = true
			has_stage_bg = true
			has_bg_sprite = true
			_bg_res = renew_res
			if canvas != null:
				canvas.set_background(renew_res, true)
		else:
			var classic_res: CAImageResource = img_lib.load_static_bitmap_candidates(["SelectServerStage/CAStage"])
			if classic_res != null and classic_res.is_valid():
				_is_renew = false
				has_stage_bg = true
				has_bg_sprite = true
				_bg_res = classic_res
				if canvas != null:
					canvas.set_background(classic_res, true)
			else:
				load_stage_background(CAUISkinRegistry.get_stage_backgrounds("server"))
	else:
		load_stage_background(CAUISkinRegistry.get_stage_backgrounds("server"))

	# Cache SelectServerStage & GlobalUI sprites
	_spr_ch_bars.clear()
	_spr_tab_res.clear()
	if img_lib != null:
		_spr_logo_ca = img_lib.load_sprite_candidates(["SelectServerStage/CH_Logo_CA"])
		_spr_logo_hc = img_lib.load_sprite_candidates(["SelectServerStage/CH_Logo_HC"])
		_spr_mode_norm_ca = img_lib.load_sprite_candidates(["SelectServerStage/CH_GameMode_Normal_CA"])
		_spr_mode_norm_hc = img_lib.load_sprite_candidates(["SelectServerStage/CH_GameMode_Normal_HC"])
		_spr_notice_img = img_lib.load_sprite_candidates(["SelectServerStage/CH_NoticeImg_20041110"])
		_spr_bar_user = img_lib.load_sprite_candidates(["SelectServerStage/CH_Bar_User"])
		_spr_rpg_bar_user = img_lib.load_sprite_candidates(["SelectServerStage/RPG_CH_Bar_User", "SelectServerStage/CH_Bar_User"])
		_spr_lobby_square = img_lib.load_sprite_candidates(["SelectServerStage/CH_Img_LobbySquare"])
		_spr_global_bar = img_lib.load_sprite_candidates(["GlobalUI/GlobalBar"])
		_spr_ch_btn_norm = img_lib.load_sprite_candidates(["SelectServerStage/CH_Bt_Channel"])
		_spr_ch_btn_rpg = img_lib.load_sprite_candidates(["SelectServerStage/RPG_CH_Bt_Channel", "SelectServerStage/CH_Bt_Channel"])
		_spr_page_num_res = img_lib.load_sprite_candidates(["SelectServerStage/CH_Bt_ChNum"])

		for td: Dictionary in TAB_DEFS:
			_spr_ch_bars.append(img_lib.load_sprite_candidates([str(td["bar_sprite"])]))
			_spr_tab_res.append(img_lib.load_sprite_candidates([str(td["tab_sprite"])]))

	# Compute exact GlobalBar Y from sprite height (fallback 560.0)
	_global_bar_y = 560.0
	if _spr_global_bar != null and _spr_global_bar.is_valid():
		var gtex: Texture2D = _spr_global_bar.get_frame_texture(0)
		if gtex != null and gtex.get_height() > 0:
			_global_bar_y = 600.0 - float(gtex.get_height())

	# Sync active tab with selected_idx if valid
	if selected_idx >= 0 and selected_idx < channel_defs.size():
		var sel_type: int = int(channel_defs[selected_idx].get("type", StageEnums.EChannelType.CHANNEL_FREE))
		for ti: int in range(TAB_DEFS.size()):
			if int(TAB_DEFS[ti]["type"]) == sel_type:
				_active_tab = ti
				break

	_bind_static_buttons()
	_sync_all_visuals()


func _bind_static_buttons() -> void:
	# Game Mode arrows (Renew only)
	_btn_mode_arrow_l.visible = _is_renew
	_btn_mode_arrow_r.visible = _is_renew
	_btn_mode_left_card.visible = _is_renew
	_btn_mode_right_card.visible = _is_renew

	_btn_mode_arrow_l.bind_sprite(
		img_lib,
		["SelectServerStage/CH_bt_GameModeSelectLeftArrow"],
		Vector2(249.0, 43.0),
		"◀",
		Vector2(28.0, 32.0),
		"blue",
		true
	)
	_btn_mode_arrow_r.bind_sprite(
		img_lib,
		["SelectServerStage/CH_bt_GameModeSelectRightArrow"],
		Vector2(472.0, 43.0),
		"▶",
		Vector2(28.0, 32.0),
		"blue",
		true
	)

	# Pagination Prev / Next buttons
	_btn_page_left.bind_sprite(
		img_lib,
		["SelectServerStage/CH_Bt_Left"],
		Vector2(490.0, _page_btn_y()),
		"◀",
		Vector2(26.0, 24.0),
		"blue",
		true
	)
	_btn_page_right.bind_sprite(
		img_lib,
		["SelectServerStage/CH_Bt_Right"],
		Vector2(676.0, _page_btn_y()),
		"▶",
		Vector2(26.0, 24.0),
		"blue",
		true
	)

	# Banner page buttons CH_Bt_BaNum01..03 centered around x=206, y=_banum_y() (27px step)
	var bcount: int = _banner_num_btns.size()
	var start_x: float = 206.0 - float(bcount) * 27.0 * 0.5
	for bi: int in range(bcount):
		var sp_name: String = "SelectServerStage/CH_Bt_BaNum%02d" % (bi + 1)
		_banner_num_btns[bi].bind_sprite(
			img_lib,
			[sp_name],
			Vector2(start_x + 27.0 * float(bi), _banum_y()),
			str(bi + 1),
			Vector2(22.0, 20.0),
			"blue",
			true
		)

	# GlobalUI Bottom Bar buttons (exact CGlobalUI offsets from ca_part1.c:399112-399491)
	var gby: float = _global_bar_y + 6.0
	_btn_opt.bind_sprite(img_lib, ["GlobalUI/BtMenu", "GlobalUI/MenuIcon"], Vector2(17.0, gby), "Cài đặt", Vector2(76.0, 28.0), "blue", true)
	_btn_back.bind_sprite(img_lib, ["GlobalUI/BtBack"], Vector2(101.0, gby), "Quay lại", Vector2(76.0, 28.0), "blue", true)
	_btn_guide.bind_sprite(img_lib, ["GlobalUI/Bt_IconHelp"], Vector2(662.0, gby), "Hướng dẫn", Vector2(78.0, 28.0), "green", true)
	_btn_exit.bind_sprite(img_lib, ["GlobalUI/BtExit", "GlobalUI/BtBack"], Vector2(749.0, gby), "Thoát", Vector2(44.0, 28.0), "red", true)


func _sync_all_visuals() -> void:
	_sync_mode_switcher()
	_sync_tabs()
	_sync_channels_and_pages()
	_sync_banner_area()
	_redraw_canvas_layers()
	if _channel_overlay != null:
		_channel_overlay.queue_redraw()


func _sync_mode_switcher() -> void:
	if not _is_renew:
		if _mode_fallback_lbl != null:
			_mode_fallback_lbl.visible = false
		return

	var other_sprite: String = "SelectServerStage/CH_GameMode_BackBtn_HC" if _game_mode == MODE_CA else "SelectServerStage/CH_GameMode_BackBtn_CA"
	var other_label: String = "Ẩn Số" if _game_mode == MODE_CA else "Boom CA"
	var other_variant: String = "purple" if _game_mode == MODE_CA else "blue"

	_btn_mode_left_card.bind_sprite(
		img_lib,
		[other_sprite],
		Vector2(135.0, 0.0),
		other_label,
		Vector2(106.0, 44.0),
		other_variant,
		true
	)
	_btn_mode_right_card.bind_sprite(
		img_lib,
		[other_sprite],
		Vector2(548.0, 0.0),
		other_label,
		Vector2(106.0, 44.0),
		other_variant,
		true
	)
	if not _btn_mode_left_card.has_orig_sprite:
		_btn_mode_left_card.position = Vector2(135.0, 34.0)
	if not _btn_mode_right_card.has_orig_sprite:
		_btn_mode_right_card.position = Vector2(548.0, 34.0)

	var active_mode_spr: CAImageResource = _spr_mode_norm_ca if _game_mode == MODE_CA else _spr_mode_norm_hc
	var has_center_art: bool = active_mode_spr != null and active_mode_spr.is_valid()
	if _mode_fallback_lbl != null:
		_mode_fallback_lbl.visible = not has_center_art
		_mode_fallback_lbl.text = "BOOM CỔ ĐIỂN" if _game_mode == MODE_CA else "TRUY TÌM ẨN SỐ"


func _sync_tabs() -> void:
	# Mirrors sub_8585B8 (ca_part2.c:11518-11523): in HC mode only tab 1 (Free) is enabled
	if _game_mode == MODE_HC:
		_active_tab = 1

	for ti: int in range(TAB_DEFS.size()):
		var td: Dictionary = TAB_DEFS[ti]
		var t_btn: CACtrlButton = _tab_btns[ti]
		var tab_enabled: bool = true if _game_mode == MODE_CA else (ti == 1)
		var is_sel: bool = (ti == _active_tab) and tab_enabled
		var pos: Vector2 = Vector2(401.0 + 71.0 * float(ti), _tab_y())
		var spr: CAImageResource = _spr_tab_res[ti] if ti < _spr_tab_res.size() else null

		t_btn.disabled = not tab_enabled
		if spr != null and spr.is_valid():
			t_btn.bind_sprite(img_lib, [str(td["tab_sprite"])], pos, str(td["label"]), Vector2(71.0, 36.0), str(td["fallback_variant"]), true)
			if is_sel:
				# Lock active tab to its selected/pressed frame (frame 2 if available, else frame 1)
				var sel_idx: int = 2 if spr.get_frame_count() > 2 else (1 if spr.get_frame_count() > 1 else 0)
				var sel_tex: Texture2D = spr.get_frame_texture(sel_idx)
				if sel_tex != null:
					var sb := CACtrlButton._make_tex_sb(sel_tex)
					t_btn.add_theme_stylebox_override("normal", sb)
					t_btn.add_theme_stylebox_override("hover", sb)
		else:
			t_btn.bind_sprite(null, [], Vector2(pos.x, _chbar_y() - 34.0), str(td["label"]), Vector2(69.0, 32.0), "gold" if is_sel else str(td["fallback_variant"]), true)
			t_btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if is_sel else (Color(0.85, 0.90, 0.98, 0.88) if tab_enabled else Color(0.6, 0.6, 0.65, 0.5))

	# Channel Explain bar text (ca_part2.c:10001)
	if _explain_lbl != null:
		var td_act: Dictionary = TAB_DEFS[clampi(_active_tab, 0, TAB_DEFS.size() - 1)]
		_explain_lbl.position = Vector2(420.0, _chbar_y() + 10.0)
		if _game_mode == MODE_HC:
			_explain_lbl.text = "Chế độ Truy Tìm Ẩn Số — chọn kênh để tìm các hình ảnh ẩn giấu."
		else:
			_explain_lbl.text = str(td_act["explain"])
		var has_bar_art: bool = _active_tab < _spr_ch_bars.size() and _spr_ch_bars[_active_tab] != null and _spr_ch_bars[_active_tab].is_valid()
		_explain_lbl.add_theme_color_override("font_color", td_act["explain_color"] if has_bar_art else Color(1.0, 0.96, 0.82))


func _get_active_tab_channels() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if _game_mode == MODE_HC:
		for hc_item: Variant in HC_CHANNELS:
			if hc_item is Dictionary:
				out.append((hc_item as Dictionary).duplicate(true))
		return out

	var target_type: int = int(TAB_DEFS[clampi(_active_tab, 0, TAB_DEFS.size() - 1)]["type"])
	for cd: Dictionary in channel_defs:
		if int(cd.get("type", -1)) == target_type:
			out.append(cd)
	return out


func _sync_channels_and_pages() -> void:
	var list: Array[Dictionary] = _get_active_tab_channels()
	var per_page: int = _slots_per_page()
	var total_pages: int = maxi(1, int(ceil(float(list.size()) / float(per_page))))
	_current_page = clampi(_current_page, 0, total_pages - 1)

	var start_idx: int = _current_page * per_page
	_visible_channels.clear()
	for si: int in range(_channel_btns.size()):
		var btn: CACtrlButton = _channel_btns[si]
		var col: int = si % 2
		var row: int = floori(float(si) * 0.5)
		var bx: float = 595.0 if col == 1 else 428.0
		var by: float = _grid_y() + 56.0 * float(row)

		if si < per_page and (start_idx + si) < list.size():
			var cd: Dictionary = list[start_idx + si]
			_visible_channels.append(cd)
			var is_rpg: bool = bool(cd.get("is_rpg", false))
			var users: int = int(cd.get("users", 0))
			var max_u: int = maxi(1, int(cd.get("max_users", 200)))
			var is_full: bool = users >= max_u
			var sp_candidates: Array = ["SelectServerStage/RPG_CH_Bt_Channel", "SelectServerStage/CH_Bt_Channel"] if is_rpg else ["SelectServerStage/CH_Bt_Channel"]
			btn.visible = true
			btn.disabled = is_full
			btn.tooltip_text = "%s (%d/%d người)" % [str(cd.get("name", "")), users, max_u]
			var bound: bool = btn.bind_sprite(
				img_lib,
				sp_candidates,
				Vector2(bx, by),
				"",
				Vector2(160.0, 50.0),
				"purple" if is_rpg else "blue",
				true
			)
			if not bound:
				btn.text = ""
		else:
			btn.visible = false

	# Sync Pagination controls
	_btn_page_left.disabled = (_current_page <= 0)
	_btn_page_right.disabled = (_current_page >= total_pages - 1)

	for pi: int in range(5):
		var p_btn: CACtrlButton = _page_num_btns[pi]
		var p_lbl: Label = _page_num_lbls[pi]
		var show_page: bool = (pi < total_pages)
		var is_cur: bool = (pi == _current_page)
		p_btn.visible = show_page
		p_lbl.visible = show_page
		if not show_page:
			continue

		var px: float = 521.0 + 30.0 * float(pi)
		var py: float = _page_num_y()
		p_btn.bind_sprite(img_lib, ["SelectServerStage/CH_Bt_ChNum"], Vector2(px, py), "", Vector2(24.0, 22.0), "gold" if is_cur else "blue", true)
		if p_btn.has_orig_sprite and _spr_page_num_res != null and _spr_page_num_res.is_valid():
			if is_cur:
				var fidx: int = mini(4, _spr_page_num_res.get_frame_count() - 1)
				var ftex: Texture2D = _spr_page_num_res.get_frame_texture(fidx)
				if ftex != null:
					var sb := CACtrlButton._make_tex_sb(ftex)
					p_btn.add_theme_stylebox_override("normal", sb)
					p_btn.add_theme_stylebox_override("hover", sb)
			p_lbl.position = Vector2(p_btn.position.x, p_btn.position.y)
			p_lbl.size = p_btn.size
		else:
			p_btn.text = ""
			p_lbl.position = Vector2(px, py)
			p_lbl.size = Vector2(24.0, 22.0)

		p_lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.42) if is_cur else Color.WHITE)


func _sync_banner_area() -> void:
	_active_banner_idx = clampi(_active_banner_idx, 0, NOTICE_SLIDES.size() - 1)
	var slide: Dictionary = NOTICE_SLIDES[_active_banner_idx]
	var has_notice_art: bool = bool(slide.get("use_notice_img", false)) and _spr_notice_img != null and _spr_notice_img.is_valid()

	if _banner_card_panel != null:
		_banner_card_panel.position = Vector2(26.0, _banner_y())
		_banner_card_panel.visible = not has_notice_art
	if _banner_title_lbl != null:
		_banner_title_lbl.text = str(slide.get("title", ""))
	if _banner_body_lbl != null:
		_banner_body_lbl.text = str(slide.get("body", ""))

	for bi: int in range(_banner_num_btns.size()):
		var b_btn: CACtrlButton = _banner_num_btns[bi]
		var is_cur: bool = (bi == _active_banner_idx)
		if not b_btn.has_orig_sprite:
			CAOrigUI.style_button(b_btn, "gold" if is_cur else "blue")
		else:
			b_btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if is_cur else Color(0.85, 0.88, 0.95, 0.85)


func _redraw_canvas_layers() -> void:
	if canvas == null:
		return
	canvas.clear_layers()

	# Clean fallback backdrop when unpacked CAStage_Renew/CAStage PNG is not on disk
	if not has_stage_bg:
		canvas.add_rect_layer(Rect2(0.0, 0.0, 800.0, 600.0), Color(0.11, 0.44, 0.82, 1.0))
		canvas.add_rect_layer(Rect2(0.0, 0.0, 800.0, 108.0), Color(0.07, 0.30, 0.64, 1.0), Color(0.45, 0.78, 1.0, 0.6), 2.0)
		canvas.add_rect_layer(Rect2(396.0, _chbar_y() - 4.0, 396.0, 326.0), Color(0.06, 0.24, 0.50, 0.84), Color(0.55, 0.84, 1.0, 0.92), 2.0)

	# 1. Top Center Active Game Mode Banner at (249, 0) (Renew only, ca_part2.c:12294-12295)
	if _is_renew:
		var mode_spr: CAImageResource = _spr_mode_norm_ca if _game_mode == MODE_CA else _spr_mode_norm_hc
		if mode_spr != null and mode_spr.is_valid():
			canvas.add_sprite_layer(Vector2(249.0, 0.0), mode_spr, 0, true)
		else:
			canvas.add_rect_layer(Rect2(280.0, 18.0, 188.0, 56.0), Color(0.12, 0.46, 0.86, 0.95), Color(1.0, 0.84, 0.30, 1.0), 2.0)

		# 2. Mode Logo CH_Logo_CA / CH_Logo_HC at (11, 102) (ca_part2.c:10091)
		var logo_spr: CAImageResource = _spr_logo_ca if _game_mode == MODE_CA else _spr_logo_hc
		if logo_spr != null and logo_spr.is_valid():
			canvas.add_sprite_layer(Vector2(11.0, 102.0), logo_spr, 0, true)

	# 3. Left Notice Banner image at (26, 164) Renew / (26, 118) Classic (ca_part2.c:8867)
	var slide: Dictionary = NOTICE_SLIDES[clampi(_active_banner_idx, 0, NOTICE_SLIDES.size() - 1)]
	if bool(slide.get("use_notice_img", false)) and _spr_notice_img != null and _spr_notice_img.is_valid():
		canvas.add_sprite_layer(Vector2(26.0, _banner_y()), _spr_notice_img, 0, true)

	# 4. Channel Explain Bar CH_ChBar_<Tab> at (401, 224) Renew / (401, 165) Classic (ca_part2.c:9988)
	if _active_tab >= 0 and _active_tab < _spr_ch_bars.size():
		var bar_spr: CAImageResource = _spr_ch_bars[_active_tab]
		if bar_spr != null and bar_spr.is_valid():
			canvas.add_sprite_layer(Vector2(401.0, _chbar_y()), bar_spr, 0, true)
		elif not has_stage_bg:
			canvas.add_rect_layer(Rect2(401.0, _chbar_y(), 386.0, 44.0), Color(0.14, 0.38, 0.72, 0.95), Color(0.68, 0.90, 1.0, 0.85), 1.5)

	# 5. GlobalUI Bottom Bar at (0, _global_bar_y) (ca_part1.c:397919 & 401574)
	if _spr_global_bar != null and _spr_global_bar.is_valid():
		canvas.add_sprite_layer(Vector2(0.0, _global_bar_y), _spr_global_bar, 0, true)
	else:
		canvas.add_rect_layer(Rect2(0.0, _global_bar_y, 800.0, 600.0 - _global_bar_y), Color(0.06, 0.22, 0.46, 0.96), Color(0.42, 0.76, 1.0, 0.8), 1.5)


func _toggle_game_mode(delta_dir: int) -> void:
	_game_mode = MODE_HC if _game_mode == MODE_CA else MODE_CA
	if delta_dir == 0:
		_game_mode = MODE_CA
	_current_page = 0
	if _game_mode == MODE_HC:
		_active_tab = 1
	_sync_all_visuals()


func _select_tab(tab_idx: int) -> void:
	if _game_mode == MODE_HC and tab_idx != 1:
		return
	_active_tab = clampi(tab_idx, 0, TAB_DEFS.size() - 1)
	_current_page = 0
	_sync_all_visuals()


func _select_banner(idx: int) -> void:
	_active_banner_idx = clampi(idx, 0, NOTICE_SLIDES.size() - 1)
	_sync_banner_area()
	_redraw_canvas_layers()


func _set_page(page_idx: int) -> void:
	_current_page = maxi(0, page_idx)
	_sync_channels_and_pages()
	if _channel_overlay != null:
		_channel_overlay.queue_redraw()


func _step_page(step: int) -> void:
	_set_page(_current_page + step)


func _on_channel_slot_pressed(slot_idx: int) -> void:
	if enter_cooldown_sec > 0.0 or slot_idx < 0 or slot_idx >= _visible_channels.size():
		return
	var cd: Dictionary = _visible_channels[slot_idx]
	enter_cooldown_sec = 0.35

	if bool(cd.get("is_hc", false)) or _game_mode == MODE_HC:
		hidden_catch_requested.emit()
		return

	var cid: int = int(cd.get("channel_id", -1))
	for i: int in range(channel_defs.size()):
		if int(channel_defs[i].get("channel_id", -2)) == cid:
			selected_idx = i
			break
	channel_entered.emit(cd)


func _on_enter_pressed() -> void:
	if enter_cooldown_sec > 0.0 or selected_idx < 0 or selected_idx >= channel_defs.size():
		return
	enter_cooldown_sec = 0.35
	channel_entered.emit(channel_defs[selected_idx])


func _on_back_pressed() -> void:
	back_to_login_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			# Mirrors sub_85781C: Left/Right arrows switch channel tabs
			if ke.keycode == KEY_LEFT and _game_mode == MODE_CA:
				_select_tab((_active_tab + TAB_DEFS.size() - 1) % TAB_DEFS.size())
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_RIGHT and _game_mode == MODE_CA:
				_select_tab((_active_tab + 1) % TAB_DEFS.size())
				get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if enter_cooldown_sec > 0.0:
		enter_cooldown_sec = maxf(0.0, enter_cooldown_sec - delta)


# ==============================================================================
# INNER OVERLAY: Draws channel names, 6-segment CH_Bar_User load bars & icons
# directly over channel buttons using exact sub_854E1D coordinates (ca_part2.c:9062-9106)
# ==============================================================================
class _ChannelOverlayControl extends Control:
	var _owner_view: SelectServerStageView = null

	func _init(p_owner: SelectServerStageView) -> void:
		_owner_view = p_owner

	func _draw() -> void:
		if _owner_view == null:
			return
		var font: Font = ThemeDB.fallback_font
		var grid_y: float = _owner_view._grid_y()
		var list: Array[Dictionary] = _owner_view._visible_channels
		var bar_norm: CAImageResource = _owner_view._spr_bar_user
		var bar_rpg: CAImageResource = _owner_view._spr_rpg_bar_user
		var sq_ico: CAImageResource = _owner_view._spr_lobby_square

		for i: int in range(list.size()):
			var cd: Dictionary = list[i]
			var col: int = i % 2
			var row: int = floori(float(i) * 0.5)
			var col_off: float = 167.0 if col == 1 else 0.0
			var base_x: float = 428.0 + col_off
			var base_y: float = grid_y + 56.0 * float(row)

			var users: int = int(cd.get("users", 0))
			var max_u: int = maxi(1, int(cd.get("max_users", 200)))
			var is_rpg: bool = bool(cd.get("is_rpg", false))
			var can_enter: bool = users < max_u

			# Optional Lobby Square icon at (col_off + 553, base_y + 11) (ca_part2.c:9069)
			if _owner_view._is_renew and bool(cd.get("has_square", false)) and sq_ico != null and sq_ico.is_valid():
				var stex: Texture2D = sq_ico.get_frame_texture(0)
				if stex != null:
					var soff: Vector2 = sq_ico.get_frame_offset(0)
					draw_texture(stex, Vector2(base_x + 125.0, base_y + 11.0) + soff)

			# Channel Name at (col_off + 445, base_y + 18) -> (base_x + 17, base_y + 24 baseline)
			var ch_name: String = str(cd.get("name", ""))
			var text_col: Color = Color(1.0, 0.98, 0.88) if can_enter else Color(0.68, 0.72, 0.78)
			if font != null and not ch_name.is_empty():
				var pos := Vector2(base_x + 16.0, base_y + 25.0)
				draw_string_outline(font, pos, ch_name, HORIZONTAL_ALIGNMENT_LEFT, 134.0, 12, 3, Color(0.02, 0.12, 0.24, 0.95))
				draw_string(font, pos, ch_name, HORIZONTAL_ALIGNMENT_LEFT, 134.0, 12, text_col)

			# 6-segment User Load Meter (ca_part2.c:9073-9099):
			#   bars = 0 if users == 0 else clamp(6 * users / max_users + 1, 1, 6)
			#   drawn at x = base_x + 18 + 22 * seg, y = base_y + 34
			var bars: int = 0
			if users > 0:
				bars = mini(6, floori(6.0 * float(users) / float(max_u)) + 1)
			if users >= max_u:
				bars = 6

			var bar_spr: CAImageResource = bar_rpg if is_rpg else bar_norm
			var frame_base: int = 0 if can_enter else 6

			if bar_spr != null and bar_spr.is_valid():
				for seg: int in range(bars):
					var fidx: int = mini(frame_base + seg, bar_spr.get_frame_count() - 1)
					var btex: Texture2D = bar_spr.get_frame_texture(fidx)
					if btex != null:
						var boff: Vector2 = bar_spr.get_frame_offset(fidx)
						draw_texture(btex, Vector2(base_x + 18.0 + 22.0 * float(seg), base_y + 34.0) + boff)
			else:
				# Crisp fallback 6-segment load meter at exact C++ coordinates
				for seg: int in range(6):
					var seg_r := Rect2(base_x + 18.0 + 22.0 * float(seg), base_y + 34.0, 18.0, 8.0)
					if seg < bars:
						var fill_c: Color = Color(0.28, 0.88, 0.36) if seg < 2 else (Color(1.0, 0.80, 0.18) if seg < 4 else Color(0.96, 0.30, 0.24))
						if not can_enter:
							fill_c = Color(0.55, 0.58, 0.64)
						draw_rect(seg_r, fill_c, true)
					else:
						draw_rect(seg_r, Color(0.06, 0.14, 0.28, 0.65), true)
					draw_rect(seg_r, Color(0.02, 0.08, 0.18, 0.85), false, 1.0)
