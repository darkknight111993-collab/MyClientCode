# @orig_class: CSelectServerStage, CSelectServerDlg, CSelectServerMan, CWaitForConnSvrDlg, CFailedToConnSvrDlg, CChannelInfo, CChannelCache, CChannelEnterTimer, CCandyExitDlg
# @port_phase: P3_2_SERVER_COMMON
class_name SelectServerStageView
extends CAStageBaseView

# Authentic 800x600 Crazy Arcade Server & Channel Selection Screen mirroring CSelectServerStage
# (Renew layout: SelectServerStage/CAStage_Renew, Classic fallback: SelectServerStage/CAStage).
# Coordinates, CCtrlTabExt expansion (+33px), CCtrlButton frame modes (sub_A7A804), painter's z-order,
# animations, validation, connecting/failed overlays, and GlobalUI buttons verified directly against
# ca_part2.c (sub_854623, sub_8546E1, sub_854B68, sub_854C4D, sub_854E1D, sub_855466, sub_855632,
# sub_856010, sub_856799, sub_856905, sub_856BAC, sub_85718D, sub_85781C, sub_857C23, sub_857EE1,
# sub_8580CB, sub_8585B8, sub_85872F, sub_858AB4, sub_859233, sub_859747, sub_859EA9, sub_A84E05,
# sub_A84E26, sub_A84E68, sub_A84FDC, sub_A852CA, sub_A8539A, sub_A7A804, sub_A7ADEF).

signal channel_entered(channel_def: Dictionary)
signal back_to_login_requested
signal exit_requested
signal open_option_requested
signal open_guide_requested
signal open_messenger_requested
signal hidden_catch_requested

const MODE_CA: int = 0
const MODE_HC: int = 1

const ANIM_PHASE_BLUR: int = 0
const ANIM_PHASE_POPING: int = 1
const ANIM_PHASE_NORMAL: int = 2

# Exact CCtrlTabExt geometry from sub_858AB4 (ca_part2.c:11768-11775) & sub_A84E05/sub_A84E26:
# Container (401, tab_y, 388, 102): 4 * 71 + (71 + 33) = 388, height = 77 + 25 = 102.
const TAB_ORIGIN_X: float = 401.0
const TAB_NORMAL_W: float = 71.0
const TAB_EXPAND_W: float = 33.0
const TAB_SELECTED_W: float = 104.0
const TAB_TOTAL_H: float = 102.0

# Exact C++ tab order from sub_857C23 / sub_8585B8: 0=Novice, 1=Free, 2=Ladder, 3=Special, 4=Event
const TAB_DEFS: Array = [
	{
		"key": "Novice",
		"type": StageEnums.EChannelType.CHANNEL_NOVICE,
		"label": "Tân Thủ",
		"tab_sprite": "SelectServerStage/CH_Tab_Novice",
		"balloon_cands": ["SelectServer/ChannelBalloonNovice", "SelectServerStage/CH_Tab_Novice_Ba"],
		"bar_sprite": "SelectServerStage/CH_ChBar_Novice",
		"explain": "Kênh dành cho người mới bắt đầu — tốc độ chuẩn, dễ làm quen.",
		"explain_color": Color8(144, 48, 0),
		"fallback_variant": "orange",
	},
	{
		"key": "Free",
		"type": StageEnums.EChannelType.CHANNEL_FREE,
		"label": "Tự Do",
		"tab_sprite": "SelectServerStage/CH_Tab_Free",
		"balloon_cands": ["SelectServer/ChannelBalloonFree", "SelectServerStage/CH_Tab_Free_Ba"],
		"bar_sprite": "SelectServerStage/CH_ChBar_Free",
		"explain": "Kênh Tự Do — đầy đủ chế độ PvP Cổ Điển, Cướp Cờ, Zombie, Đội Trưởng.",
		"explain_color": Color8(138, 0, 0),
		"fallback_variant": "red",
	},
	{
		"key": "Ladder",
		"type": StageEnums.EChannelType.CHANNEL_LADDER,
		"label": "Đấu Hạng",
		"tab_sprite": "SelectServerStage/CH_Tab_Ladder",
		"balloon_cands": ["SelectServer/ChannelBalloonLadder", "SelectServerStage/CH_Tab_Ladder_Ba"],
		"bar_sprite": "SelectServerStage/CH_ChBar_Ladder",
		"explain": "Kênh Đấu Hạng (Ladder) — thi đấu tích điểm xếp hạng mùa giải.",
		"explain_color": Color8(80, 0, 114),
		"fallback_variant": "purple",
	},
	{
		"key": "Special",
		"type": StageEnums.EChannelType.CHANNEL_SPECIAL,
		"label": "Đặc Biệt",
		"tab_sprite": "SelectServerStage/CH_Tab_Special",
		"balloon_cands": ["SelectServer/ChannelBalloonSpecial", "SelectServerStage/CH_Tab_Special_Ba"],
		"bar_sprite": "SelectServerStage/CH_ChBar_Special",
		"explain": "Kênh Đặc Biệt — Săn Quái Vật, Boss Đột Kích & Chế độ RPG.",
		"explain_color": Color8(138, 0, 46),
		"fallback_variant": "purple",
	},
	{
		"key": "Event",
		"type": StageEnums.EChannelType.CHANNEL_EVENT,
		"label": "Sự Kiện",
		"tab_sprite": "SelectServerStage/CH_Tab_Event",
		"balloon_cands": ["SelectServer/ChannelBalloonEvent", "SelectServerStage/CH_Tab_Event_Ba"],
		"bar_sprite": "SelectServerStage/CH_ChBar_Event",
		"explain": "Kênh Sự Kiện & Mạng LAN (UDP :27015) — tổ chức phòng chơi nội bộ.",
		"explain_color": Color8(6, 91, 0),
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
		"ticker": "Chào mừng đến Boom Online — Chọn kênh để bắt đầu!\nHỗ trợ Đấu Thường, Săn Boss RPG, 2P chung máy & Truy Tìm Ẩn Số.",
		"body": "Chọn thẻ Kênh bên phải rồi nhấn trực tiếp vào một kênh để vào sảnh chờ.\nDùng mũi tên phía trên để chuyển giữa Boom Cổ Điển và Truy Tìm Ẩn Số.",
		"use_notice_img": true,
	},
	{
		"title": "CHẾ ĐỘ ĐẤU ĐA DẠNG & SĂN BOSS RPG",
		"ticker": "Thẻ Đặc Biệt mở các kênh Săn Quái Vật & RPG Đột Kích",
		"body": "Thẻ Đặc Biệt mở các kênh Săn Quái Vật Mùa 1–2 và Đột Kích RPG.\nThẻ Đấu Hạng hỗ trợ thi đấu xếp hạng mùa giải cùng bảng thành tích.",
		"use_notice_img": false,
	},
	{
		"title": "CHƠI 2 NGƯỜI CÙNG MÁY & MẠNG LAN",
		"ticker": "Vào thẻ Sự Kiện để tạo hoặc tham gia phòng LAN UDP :27015",
		"body": "Hỗ trợ 2 người chơi chung bàn phím ngay trong phòng chờ.\nVào thẻ Sự Kiện để tạo hoặc tham gia phòng chơi qua mạng nội bộ UDP.",
		"use_notice_img": false,
	},
]

var sim_stage: SelectServerStage = null
var channel_defs: Array[Dictionary] = []
var selected_idx: int = 0
var enter_cooldown_sec: float = 0.0

var _is_renew: bool = true
var _game_mode: int = MODE_CA
var _active_tab: int = 1
var _active_banner_idx: int = 0
var _did_auto_recommend: bool = false
var _recommended_channel_id: int = -1

# Animation timers (mirrors CAAniCtrl / sub_855632 / sub_859EA9)
var _mode_anim_phase: int = ANIM_PHASE_NORMAL
var _mode_anim_elapsed: float = 0.0
var _mode_frame_idx: int = 0
var _fx_elapsed: float = 0.0
var _recommend_pulse_ticks: float = 0.0

# Pending CWaitForConnSvrDlg state
var _is_connecting: bool = false
var _connect_elapsed: float = 0.0
var _connect_duration: float = 0.45
var _pending_channel_def: Dictionary = {}

# Cached original sprites
var _spr_logo_ca: CAImageResource = null
var _spr_logo_hc: CAImageResource = null
var _spr_mode_norm_ca: CAImageResource = null
var _spr_mode_norm_hc: CAImageResource = null
var _spr_mode_pop_ca: CAImageResource = null
var _spr_mode_pop_hc: CAImageResource = null
var _spr_mode_blur_ca: CAImageResource = null
var _spr_mode_blur_hc: CAImageResource = null
var _spr_mode_back_ca: CAImageResource = null
var _spr_mode_back_hc: CAImageResource = null
var _spr_mode_backbtn_ca: CAImageResource = null
var _spr_mode_backbtn_hc: CAImageResource = null

var _spr_notice_img: CAImageResource = null
var _spr_ch_bars: Array[CAImageResource] = []
var _spr_tab_res: Array[CAImageResource] = []
var _spr_tab_balloons: Array[CAImageResource] = []
var _spr_tab_new_tooltip: CAImageResource = null
var _spr_bar_user: CAImageResource = null
var _spr_rpg_bar_user: CAImageResource = null
var _spr_lobby_square: CAImageResource = null
var _spr_img_new: CAImageResource = null
var _spr_recommend_tip: CAImageResource = null
var _spr_ch_btn_norm: CAImageResource = null
var _spr_ch_btn_rpg: CAImageResource = null

var _spr_loading_dlg: CAImageResource = null
var _spr_loading_msg: CAImageResource = null
var _spr_loading_signal: CAImageResource = null
var _spr_loading_failed: CAImageResource = null
var _spr_exit_dlg: CAImageResource = null

# Top Game Mode Switcher controls (Renew only)
var _btn_mode_left_card: CACtrlButton = null
var _btn_mode_right_card: CACtrlButton = null
var _btn_mode_arrow_l: CACtrlButton = null
var _btn_mode_arrow_r: CACtrlButton = null
var _mode_fallback_lbl: Label = null

# Left Notice Banner controls
var _banner_text_panel: Control = null
var _banner_title_lbl: Label = null
var _banner_body_lbl: Label = null
var _banner_num_btns: Array[CACtrlButton] = []

# Right Channel Panel controls
var _tab_btns: Array[CACtrlButton] = []
var _chbar_overlay: Control = null
var _explain_lbl: Label = null
var _channel_btns: Array[CACtrlButton] = []
var _channel_overlay: Control = null
var _paginator: CACtrlPaginator = null

# GlobalUI Bottom Bar (reusable CACtrlGlobalBar mirroring CGlobalButtonDlg)
var _global_bar: CACtrlGlobalBar = null

# CWaitForConnSvrDlg & CFailedToConnSvrDlg overlays
var _wait_scrim: ColorRect = null
var _wait_panel: Control = null
var _wait_draw_ctrl: Control = null
var _wait_status_lbl: Label = null

var _fail_scrim: ColorRect = null
var _fail_panel: Control = null
var _fail_draw_ctrl: Control = null
var _fail_msg_lbl: Label = null
var _fail_close_btn: CACtrlButton = null

# Fallback exit confirmation overlay when standalone (window_man_view == null).
# At runtime, sub_8565DD (ca_part2.c:10143) routes through sub_5FCF72 (CNoticeDlg in CWindowMan).
var _active_exit_dlg: CANoticeDlg = null
var _exit_scrim: ColorRect = null
var _exit_panel: Control = null
var _exit_bg_rect: TextureRect = null
var _exit_ok_btn: CACtrlButton = null
var _exit_cancel_btn: CACtrlButton = null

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


func _get_tab_x(tab_idx: int) -> float:
	# Mirrors CCtrlTabExt::sub_A84E68 / sub_A84FDC / sub_A85577 (ca_part2.c:485879-485994):
	# Tabs <= active sit at 401 + 71*i; tabs > active shift right by +33px (expand_w).
	if tab_idx <= _active_tab:
		return TAB_ORIGIN_X + TAB_NORMAL_W * float(tab_idx)
	return TAB_ORIGIN_X + TAB_EXPAND_W + TAB_NORMAL_W * float(tab_idx)


func _build_ui() -> void:
	# 1. Top Game Mode Switcher (Renew coordinates from ca_part2.c:11896-11982 & 12292-12297)
	_btn_mode_left_card = CACtrlButton.new(3003, Vector2(135.0, 0.0))
	_btn_mode_left_card.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_mode_left_card.no_fallback_draw = true
	_btn_mode_left_card.click_sound_wave = "Bt_c_Pop"
	_btn_mode_left_card.hover_sound_wave = "Bt_r_Default"
	_btn_mode_left_card.z_index = 1
	_btn_mode_left_card.pressed.connect(func() -> void: _toggle_game_mode(-1))
	add_child(_btn_mode_left_card)

	_btn_mode_right_card = CACtrlButton.new(3004, Vector2(548.0, 0.0))
	_btn_mode_right_card.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_mode_right_card.no_fallback_draw = true
	_btn_mode_right_card.click_sound_wave = "Bt_c_Pop"
	_btn_mode_right_card.hover_sound_wave = "Bt_r_Default"
	_btn_mode_right_card.z_index = 1
	_btn_mode_right_card.pressed.connect(func() -> void: _toggle_game_mode(1))
	add_child(_btn_mode_right_card)

	_mode_fallback_lbl = CACtrlLabel.new(3010, "", Vector2(280.0, 26.0))
	_mode_fallback_lbl.size = Vector2(188.0, 44.0)
	_mode_fallback_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mode_fallback_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mode_fallback_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mode_fallback_lbl.z_index = 1
	_mode_fallback_lbl.add_theme_font_size_override("font_size", 16)
	_mode_fallback_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.72))
	_mode_fallback_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.16, 0.36))
	_mode_fallback_lbl.add_theme_constant_override("outline_size", 3)
	add_child(_mode_fallback_lbl)

	_btn_mode_arrow_l = CACtrlButton.new(3001, Vector2(249.0, 43.0))
	_btn_mode_arrow_l.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_mode_arrow_l.no_fallback_draw = true
	_btn_mode_arrow_l.click_sound_wave = "Bt_c_Pop"
	_btn_mode_arrow_l.hover_sound_wave = "Bt_r_Default"
	_btn_mode_arrow_l.z_index = 2
	_btn_mode_arrow_l.pressed.connect(func() -> void: _toggle_game_mode(-1))
	add_child(_btn_mode_arrow_l)

	_btn_mode_arrow_r = CACtrlButton.new(3002, Vector2(472.0, 43.0))
	_btn_mode_arrow_r.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_mode_arrow_r.no_fallback_draw = true
	_btn_mode_arrow_r.click_sound_wave = "Bt_c_Pop"
	_btn_mode_arrow_r.hover_sound_wave = "Bt_r_Default"
	_btn_mode_arrow_r.z_index = 2
	_btn_mode_arrow_r.pressed.connect(func() -> void: _toggle_game_mode(1))
	add_child(_btn_mode_arrow_r)

	# 2. Left Notice Banner text container (no invented opaque box; shown when notice slide lacks bitmap)
	_banner_text_panel = Control.new()
	_banner_text_panel.position = Vector2(36.0, 174.0)
	_banner_text_panel.size = Vector2(340.0, 324.0)
	_banner_text_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_text_panel.z_index = 1
	add_child(_banner_text_panel)

	var bvb := VBoxContainer.new()
	bvb.set_anchors_preset(Control.PRESET_FULL_RECT)
	bvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bvb.add_theme_constant_override("separation", 10)
	_banner_text_panel.add_child(bvb)

	_banner_title_lbl = CACtrlLabel.new(3011, "")
	_banner_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_title_lbl.add_theme_font_size_override("font_size", 15)
	_banner_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.42))
	_banner_title_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.12, 0.28))
	_banner_title_lbl.add_theme_constant_override("outline_size", 2)
	bvb.add_child(_banner_title_lbl)

	_banner_body_lbl = CACtrlLabel.new(3012, "")
	_banner_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_banner_body_lbl.add_theme_font_size_override("font_size", 13)
	_banner_body_lbl.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))
	_banner_body_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.10, 0.24))
	_banner_body_lbl.add_theme_constant_override("outline_size", 2)
	bvb.add_child(_banner_body_lbl)

	# Banner page buttons CH_Bt_BaNum01..0N centered around x=206, y=523 (ca_part2.c:11255-11298, flags |= 0x10)
	_banner_num_btns.clear()
	for bi: int in range(NOTICE_SLIDES.size()):
		var b_btn := CACtrlButton.new(3000 + bi, Vector2.ZERO)
		b_btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_TOGGLE_BANNER
		b_btn.no_fallback_draw = true
		b_btn.click_sound_wave = "Bt_c_Pop"
		b_btn.hover_sound_wave = "Bt_r_Default"
		b_btn.z_index = 2
		var b_cap: int = bi
		b_btn.pressed.connect(func() -> void: _select_banner(b_cap))
		add_child(b_btn)
		_banner_num_btns.append(b_btn)

	# 3. Right Panel — 5 CCtrlTabExt Category Tabs (IDs 1000..1004 inside container 900, ca_part2.c:11141-11147)
	_tab_btns.clear()
	for ti: int in range(TAB_DEFS.size()):
		var t_btn := CACtrlButton.new(1000 + ti, Vector2(_get_tab_x(ti), _tab_y()))
		# C++ ca_part2.c:11141 (v22 |= 0x40u) + ca_part2.c:11777 (sub_A854D6(1))
		t_btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		t_btn.hover_hold_last_frame = true
		t_btn.no_fallback_draw = true
		t_btn.click_sound_wave = "Bt_c_Pop"
		t_btn.hover_sound_wave = "Bt_r_Default"
		t_btn.z_index = 1
		var t_cap: int = ti
		t_btn.pressed.connect(func() -> void: _select_tab(t_cap))
		add_child(t_btn)
		_tab_btns.append(t_btn)

	# CH_ChBar_<Tab> (401, chbar_y) + Classic-only ChannelBalloon (366 + 71*tab, 25)
	# Drawn AFTER tabs and BEFORE explain text per ca_part2.c:9972 -> 9974 -> 9988 -> 10001
	_chbar_overlay = _ChBarOverlayControl.new(self)
	_chbar_overlay.position = Vector2.ZERO
	_chbar_overlay.size = Vector2(800.0, 600.0)
	_chbar_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chbar_overlay.z_index = 3
	add_child(_chbar_overlay)

	# Channel Explanation Text at (420, chbar_y + 12) (ca_part2.c:10001)
	_explain_lbl = CACtrlLabel.new(3013, "", Vector2(420.0, _chbar_y() + 10.0))
	_explain_lbl.size = Vector2(360.0, 26.0)
	_explain_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_explain_lbl.clip_text = true
	_explain_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_explain_lbl.z_index = 4
	_explain_lbl.add_theme_font_size_override("font_size", 12)
	add_child(_explain_lbl)

	# 4. Right Panel — Channel Slot Buttons (1500..1509, 2 cols x up to 5 rows, ca_part2.c:11858-11895)
	_channel_btns.clear()
	for si: int in range(10):
		var col: int = si % 2
		var row: int = floori(float(si) * 0.5)
		var bx: float = 595.0 if col == 1 else 428.0
		var by: float = _grid_y() + 56.0 * float(row)
		var c_btn := CACtrlButton.new(1500 + si, Vector2(bx, by))
		c_btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
		c_btn.no_fallback_draw = true
		c_btn.click_sound_wave = "Bt_c_Success"
		c_btn.hover_sound_wave = "Bt_r_Default"
		c_btn.z_index = 4
		var s_cap: int = si
		c_btn.pressed.connect(func() -> void: _on_channel_slot_pressed(s_cap))
		add_child(c_btn)
		_channel_btns.append(c_btn)

	# Painter's overlay on top of channel buttons (draws Tab_Img_NewTooltip, channel names, load bars,
	# LobbySquare, CH_Img_New, Tutorial/CH_RecommendToolTip, notice ticker, CH_Logo_CA/HC)
	_channel_overlay = _ChannelOverlayControl.new(self)
	_channel_overlay.position = Vector2.ZERO
	_channel_overlay.size = Vector2(800.0, 600.0)
	_channel_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_channel_overlay.z_index = 5
	add_child(_channel_overlay)

	# 5. Pagination Controls (CH_Bt_Left, 5x CH_Bt_ChNum + CH_NuBg, CH_Bt_Right, ca_part2.c:11778-11850)
	_paginator = CACtrlPaginator.new(2500, CACtrlPaginator.EPaginatorMode.MODE_NUMBERED_5, Vector2(490.0, _page_btn_y()))
	_paginator.set_no_fallback_draw(true)
	_paginator.z_index = 4
	_paginator.page_changed.connect(func(_page_idx: int) -> void:
		_sync_channels_and_pages()
		if _channel_overlay != null:
			_channel_overlay.queue_redraw()
	)
	add_child(_paginator)

	# 6. GlobalUI Bottom Bar (reusable CACtrlGlobalBar mirroring CGlobalButtonDlg)
	_global_bar = CACtrlGlobalBar.new("server")
	_global_bar.set_no_fallback_draw(true)
	_global_bar.z_index = 6
	_global_bar.action_triggered.connect(_on_global_bar_action)
	add_child(_global_bar)

	# 7. CWaitForConnSvrDlg & CFailedToConnSvrDlg Overlays (ca_part2.c:8565-8690, 12591-12732)
	_build_connection_overlays()

	_sync_all_visuals()


func _build_connection_overlays() -> void:
	# Connecting overlay (CWaitForConnSvrDlg, ca_part2.c:12591-12732)
	# Note: ID 1235 at (102, 147, 130, 30) is CCtrlMsgView ("ConnectingToSvr") in RGB(0,76,161), NOT a button.
	_wait_scrim = ColorRect.new()
	_wait_scrim.position = Vector2.ZERO
	_wait_scrim.size = Vector2(800.0, 600.0)
	_wait_scrim.color = Color(0.0, 0.04, 0.12, 0.45)
	_wait_scrim.z_index = 20
	_wait_scrim.visible = false
	add_child(_wait_scrim)

	_wait_panel = Control.new()
	_wait_panel.size = Vector2(334.0, 206.0)
	_wait_panel.position = Vector2(233.0, 197.0)
	_wait_scrim.add_child(_wait_panel)

	_wait_draw_ctrl = _WaitConnOverlayControl.new(self)
	_wait_draw_ctrl.position = Vector2.ZERO
	_wait_draw_ctrl.size = Vector2(334.0, 206.0)
	_wait_draw_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wait_panel.add_child(_wait_draw_ctrl)

	_wait_status_lbl = CACtrlLabel.new(1235, "", Vector2(102.0, 147.0))
	_wait_status_lbl.size = Vector2(130.0, 30.0)
	_wait_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_wait_status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_wait_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_wait_status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wait_status_lbl.add_theme_font_size_override("font_size", 11)
	_wait_status_lbl.add_theme_color_override("font_color", Color8(0, 76, 161))
	_wait_panel.add_child(_wait_status_lbl)

	# Failed connection / restriction alert overlay (CFailedToConnSvrDlg, ca_part2.c:8565-8690)
	_fail_scrim = ColorRect.new()
	_fail_scrim.position = Vector2.ZERO
	_fail_scrim.size = Vector2(800.0, 600.0)
	_fail_scrim.color = Color(0.0, 0.04, 0.12, 0.50)
	_fail_scrim.z_index = 20
	_fail_scrim.visible = false
	add_child(_fail_scrim)

	_fail_panel = Control.new()
	_fail_panel.size = Vector2(330.0, 232.0)
	_fail_panel.position = Vector2(235.0, 184.0)
	_fail_scrim.add_child(_fail_panel)

	_fail_draw_ctrl = _FailedConnOverlayControl.new(self)
	_fail_draw_ctrl.position = Vector2.ZERO
	_fail_draw_ctrl.size = Vector2(330.0, 232.0)
	_fail_draw_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fail_panel.add_child(_fail_draw_ctrl)

	# ID 1236 at (55, 130, 220, 30) in RGB(0,76,161) (ca_part2.c:8645-8677)
	_fail_msg_lbl = CACtrlLabel.new(1236, "", Vector2(55.0, 130.0))
	_fail_msg_lbl.size = Vector2(220.0, 30.0)
	_fail_msg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fail_msg_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_fail_msg_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fail_msg_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fail_msg_lbl.add_theme_font_size_override("font_size", 11)
	_fail_msg_lbl.add_theme_color_override("font_color", Color8(0, 76, 161))
	_fail_panel.add_child(_fail_msg_lbl)

	# ID 1237 at (109, 189) -> SelectServerStage/CH_Loading_Bt_Move (ca_part2.c:8631-8641)
	_fail_close_btn = CACtrlButton.new(1237, Vector2(109.0, 189.0))
	_fail_close_btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_fail_close_btn.no_fallback_draw = true
	_fail_close_btn.click_sound_wave = "Bt_c_Pop"
	_fail_close_btn.hover_sound_wave = "Bt_r_Default"
	_fail_close_btn.pressed.connect(_close_failed_dialog)
	_fail_panel.add_child(_fail_close_btn)

	# Exit confirmation overlay (WannaExitGame -> Etc/Dlg_Notice_Ret)
	_exit_scrim = ColorRect.new()
	_exit_scrim.position = Vector2.ZERO
	_exit_scrim.size = Vector2(800.0, 600.0)
	_exit_scrim.color = Color(0.0, 0.04, 0.12, 0.50)
	_exit_scrim.z_index = 20
	_exit_scrim.visible = false
	add_child(_exit_scrim)

	_exit_panel = Control.new()
	_exit_panel.size = Vector2(320.0, 252.0)
	_exit_panel.position = Vector2(240.0, 174.0)
	_exit_scrim.add_child(_exit_panel)

	_exit_bg_rect = TextureRect.new()
	_exit_bg_rect.position = Vector2.ZERO
	_exit_bg_rect.size = Vector2(320.0, 252.0)
	_exit_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP
	_exit_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_exit_bg_rect.visible = false
	_exit_panel.add_child(_exit_bg_rect)

	var exit_msg := CACtrlLabel.new(3017, "Bạn có muốn thoát trò chơi không?", Vector2(34.0, 118.0))
	exit_msg.size = Vector2(252.0, 48.0)
	exit_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	exit_msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	exit_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	exit_msg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	exit_msg.add_theme_font_size_override("font_size", 12)
	exit_msg.add_theme_color_override("font_color", Color8(0, 76, 161))
	_exit_panel.add_child(exit_msg)

	_exit_ok_btn = CACtrlButton.new(8000, Vector2(56.0, 198.0))
	_exit_ok_btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_exit_ok_btn.no_fallback_draw = true
	_exit_ok_btn.click_sound_wave = "Bt_c_Pop"
	_exit_ok_btn.hover_sound_wave = "Bt_r_Default"
	_exit_ok_btn.bind_sprite(null, [], Vector2(56.0, 198.0), "Thoát", Vector2(96.0, 30.0), "red", true)
	_exit_ok_btn.pressed.connect(func() -> void:
		_close_exit_dialog()
		exit_requested.emit()
	)
	_exit_panel.add_child(_exit_ok_btn)

	_exit_cancel_btn = CACtrlButton.new(8001, Vector2(168.0, 198.0))
	_exit_cancel_btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_exit_cancel_btn.no_fallback_draw = true
	_exit_cancel_btn.click_sound_wave = "Bt_c_Out"
	_exit_cancel_btn.hover_sound_wave = "Bt_r_Default"
	_exit_cancel_btn.bind_sprite(null, [], Vector2(168.0, 198.0), "Hủy", Vector2(96.0, 30.0), "blue", true)
	_exit_cancel_btn.pressed.connect(_close_exit_dialog)
	_exit_panel.add_child(_exit_cancel_btn)


func _ensure_sim_stage() -> SelectServerStage:
	if sim_stage == null:
		sim_stage = SelectServerStage.new()
	sim_stage.set_channels(channel_defs)
	return sim_stage


func refresh_assets() -> void:
	_cancel_pending_connect()
	_close_failed_dialog()
	_close_exit_dialog()

	# Detect Renew vs Classic background (sub_8555F3, ca_part2.c:9378-9385)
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
			var classic_res: CAImageResource = img_lib.load_static_bitmap_candidates(["SelectServerStage/CAStage", "SelectServerStage/CAStage_LGU"])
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

	# Cache ALL SelectServerStage, GlobalUI & Tutorial sprites verified from ca_part2.c
	_spr_ch_bars.clear()
	_spr_tab_res.clear()
	_spr_tab_balloons.clear()
	if img_lib != null:
		_spr_logo_ca = img_lib.load_sprite_candidates(["SelectServerStage/CH_Logo_CA"])
		_spr_logo_hc = img_lib.load_sprite_candidates(["SelectServerStage/CH_Logo_HC"])
		_spr_mode_norm_ca = img_lib.load_sprite_candidates(["SelectServerStage/CH_GameMode_Normal_CA"])
		_spr_mode_norm_hc = img_lib.load_sprite_candidates(["SelectServerStage/CH_GameMode_Normal_HC"])
		_spr_mode_pop_ca = img_lib.load_sprite_candidates(["SelectServerStage/CH_GameMode_Poping_CA"])
		_spr_mode_pop_hc = img_lib.load_sprite_candidates(["SelectServerStage/CH_GameMode_Poping_HC"])
		_spr_mode_blur_ca = img_lib.load_sprite_candidates(["SelectServerStage/CH_GameMode_Blur_CA"])
		_spr_mode_blur_hc = img_lib.load_sprite_candidates(["SelectServerStage/CH_GameMode_Blur_HC"])
		_spr_mode_back_ca = img_lib.load_sprite_candidates(["SelectServerStage/CH_GameMode_Back_CA"])
		_spr_mode_back_hc = img_lib.load_sprite_candidates(["SelectServerStage/CH_GameMode_Back_HC"])
		_spr_mode_backbtn_ca = img_lib.load_sprite_candidates(["SelectServerStage/CH_GameMode_BackBtn_CA"])
		_spr_mode_backbtn_hc = img_lib.load_sprite_candidates(["SelectServerStage/CH_GameMode_BackBtn_HC"])

		_spr_notice_img = img_lib.load_sprite_candidates(["SelectServerStage/CH_NoticeImg_20041110"])
		_spr_bar_user = img_lib.load_sprite_candidates(["SelectServerStage/CH_Bar_User"])
		_spr_rpg_bar_user = img_lib.load_sprite_candidates(["SelectServerStage/RPG_CH_Bar_User", "SelectServerStage/CH_Bar_User"])
		_spr_lobby_square = img_lib.load_sprite_candidates(["SelectServerStage/CH_Img_LobbySquare"])
		_spr_img_new = img_lib.load_sprite_candidates(["SelectServerStage/CH_Img_New", "SelectServer/New"])
		_spr_tab_new_tooltip = img_lib.load_sprite_candidates(["SelectServerStage/Tab_Img_NewTooltip", "SelectServer/TabNewTooltip"])
		_spr_recommend_tip = img_lib.load_sprite_candidates(["Tutorial/CH_RecommendToolTip"])
		_spr_ch_btn_norm = img_lib.load_sprite_candidates(["SelectServerStage/CH_Bt_Channel"])
		_spr_ch_btn_rpg = img_lib.load_sprite_candidates(["SelectServerStage/RPG_CH_Bt_Channel", "SelectServerStage/CH_Bt_Channel"])

		_spr_loading_dlg = img_lib.load_sprite_candidates(["SelectServerStage/CH_Loading_Dlg"])
		_spr_loading_msg = img_lib.load_sprite_candidates(["SelectServerStage/CH_Loading_Msg"])
		_spr_loading_signal = img_lib.load_sprite_candidates(["SelectServerStage/CH_Loading_Signal"])
		_spr_loading_failed = img_lib.load_sprite_candidates(["SelectServerStage/CH_Loading_Failed"])
		_spr_exit_dlg = img_lib.load_sprite_candidates(["Etc/Dlg_Notice_Ret"])

		for td: Dictionary in TAB_DEFS:
			_spr_ch_bars.append(img_lib.load_sprite_candidates([str(td["bar_sprite"])]))
			_spr_tab_res.append(img_lib.load_sprite_candidates([str(td["tab_sprite"])]))
			_spr_tab_balloons.append(img_lib.load_sprite_candidates(td["balloon_cands"] as Array))

	_log_asset_diagnostics()

	# Determine recommended channel matching CSelectServerStage::sub_8580CB
	_apply_recommended_channel()

	_bind_static_buttons()
	_sync_all_visuals()


func _log_asset_diagnostics() -> void:
	var dir_path: String = "res://Assets/fx/SelectServerStage"
	if DirAccess.dir_exists_absolute(dir_path):
		var entries: PackedStringArray = PackedStringArray()
		var d: DirAccess = DirAccess.open(dir_path)
		if d != null:
			d.list_dir_begin()
			var fn: String = d.get_next()
			while not fn.is_empty():
				if not fn.begins_with("."):
					entries.append(fn)
				fn = d.get_next()
			d.list_dir_end()
		entries.sort()
		print("[SelectServerStageView] Assets/fx/SelectServerStage entries (%d): %s" % [entries.size(), ", ".join(entries)])
	var tab_summary: PackedStringArray = PackedStringArray()
	for ti: int in range(TAB_DEFS.size()):
		var spr: CAImageResource = _spr_tab_res[ti] if ti < _spr_tab_res.size() else null
		if spr != null and spr.is_valid():
			var f3_sz: Vector2 = spr.get_frame_size(mini(3, spr.get_frame_count() - 1))
			var f3_off: Vector2 = spr.get_frame_offset(mini(3, spr.get_frame_count() - 1))
			tab_summary.append("%s(cnt=%d f0=%s@%s f3=%s@%s)" % [
				str(TAB_DEFS[ti]["key"]),
				spr.get_frame_count(),
				str(spr.get_frame_size(0)),
				str(spr.get_frame_offset(0)),
				str(f3_sz),
				str(f3_off),
			])
		else:
			tab_summary.append("%s(MISSING)" % str(TAB_DEFS[ti]["key"]))
	print("[SelectServerStageView] Layout=%s Tabs=[%s]" % ["Renew" if _is_renew else "Classic", ", ".join(tab_summary)])


func _apply_recommended_channel() -> void:
	# Delegate to SelectServerStage (sub_8580CB)
	var st: SelectServerStage = _ensure_sim_stage()
	var p_level: int = 1
	if ctx != null and ctx.user_dynamic_info != null:
		p_level = maxi(1, int(ctx.user_dynamic_info.level))

	var auto_tab: bool = not _did_auto_recommend
	_did_auto_recommend = true
	_recommended_channel_id = st.compute_recommended_channel(p_level, auto_tab)
	if auto_tab:
		_active_tab = st.active_tab_index
		if _paginator != null:
			_paginator.reset_to_first(false)
		return

	# Keep active tab synced with selected_idx if valid
	if selected_idx >= 0 and selected_idx < channel_defs.size():
		var sel_type: int = int(channel_defs[selected_idx].get("type", StageEnums.EChannelType.CHANNEL_FREE))
		for ti: int in range(TAB_DEFS.size()):
			if int(TAB_DEFS[ti]["type"]) == sel_type:
				st.set_active_tab(ti)
				_active_tab = st.active_tab_index
				break


func _bind_static_buttons() -> void:
	# Game Mode arrows (Renew only, ca_part2.c:11896-11931)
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

	# Pagination control sprites (ca_part2.c:11778-11850)
	if _paginator != null:
		_paginator.set_no_fallback_draw(true)
		_paginator.bind_numbered_sprites(img_lib)

	# Banner page buttons CH_Bt_BaNum01..0N centered around x=206, y=_banum_y() (27px step, ca_part2.c:11264-11298)
	var bcount: int = _banner_num_btns.size()
	var parity_shift: float = 12.0 if (bcount % 2) != 0 else 2.0
	var start_x: float = 206.0 - 27.0 * floorf(float(bcount) * 0.5) - parity_shift
	for bi: int in range(bcount):
		var sp_name: String = "SelectServerStage/CH_Bt_BaNum%02d" % (bi + 1)
		_banner_num_btns[bi].visible = bcount > 1
		_banner_num_btns[bi].bind_sprite(
			img_lib,
			[sp_name],
			Vector2(start_x + 27.0 * float(bi), _banum_y()),
			str(bi + 1),
			Vector2(22.0, 20.0),
			"blue",
			true
		)

	# GlobalUI Bottom Bar sprites & stage permissions
	if _global_bar != null:
		_global_bar.set_no_fallback_draw(true)
		_global_bar.bind_assets(img_lib)
		if ctx != null:
			_global_bar.set_two_player_mode(ctx.is_two_player_mode())
			_global_bar.bind_event_config(ctx.event_config)
		_global_bar.configure_for_stage("server")

	# CWaitForConnSvrDlg sizing (ca_part2.c:12591-12650)
	if _wait_panel != null:
		var dlg_sz: Vector2 = Vector2(334.0, 206.0)
		if _spr_loading_dlg != null and _spr_loading_dlg.is_valid():
			dlg_sz = _spr_loading_dlg.get_frame_size(0)
		_wait_panel.size = dlg_sz
		_wait_panel.position = ((Vector2(800.0, 600.0) - dlg_sz) * 0.5).round()
		if _wait_draw_ctrl != null:
			_wait_draw_ctrl.size = dlg_sz

	# CFailedToConnSvrDlg button 1237 at (109, 189) -> SelectServerStage/CH_Loading_Bt_Move (ca_part2.c:8631-8641)
	if _fail_close_btn != null:
		_fail_close_btn.bind_sprite(
			img_lib,
			["SelectServerStage/CH_Loading_Bt_Move", "Etc/BtClose", "Etc/BtOk"],
			Vector2(109.0, 189.0),
			"Đóng",
			Vector2(110.0, 28.0),
			"blue",
			true
		)
	if _fail_panel != null:
		var fsz: Vector2 = Vector2(330.0, 232.0)
		if _spr_loading_failed != null and _spr_loading_failed.is_valid():
			fsz = _spr_loading_failed.get_frame_size(0)
		_fail_panel.size = fsz
		_fail_panel.position = ((Vector2(800.0, 600.0) - fsz) * 0.5).round()
		if _fail_draw_ctrl != null:
			_fail_draw_ctrl.size = fsz

	# Exit confirmation dialog (Etc/Dlg_Notice_Ret)
	if _exit_panel != null:
		var esz: Vector2 = Vector2(320.0, 252.0)
		var has_exit_art: bool = _spr_exit_dlg != null and _spr_exit_dlg.is_valid()
		if has_exit_art:
			esz = _spr_exit_dlg.get_frame_size(0)
			if _exit_bg_rect != null:
				_exit_bg_rect.texture = _spr_exit_dlg.get_frame_texture(0)
				_exit_bg_rect.size = esz
				_exit_bg_rect.visible = _exit_bg_rect.texture != null
		elif _exit_bg_rect != null:
			_exit_bg_rect.visible = false
		_exit_panel.size = esz
		_exit_panel.position = ((Vector2(800.0, 600.0) - esz) * 0.5).round()
	if _exit_ok_btn != null:
		_exit_ok_btn.bind_sprite(img_lib, ["Etc/BtYes", "Etc/BtOk"], Vector2(56.0, 198.0), "Thoát", Vector2(96.0, 30.0), "red", true)
	if _exit_cancel_btn != null:
		_exit_cancel_btn.bind_sprite(img_lib, ["Etc/BtNo", "Etc/BtCancel"], Vector2(168.0, 198.0), "Hủy", Vector2(96.0, 30.0), "blue", true)


func _sync_all_visuals() -> void:
	_sync_mode_switcher()
	_sync_tabs()
	_sync_channels_and_pages()
	_sync_banner_area()
	_redraw_canvas_layers()
	if _chbar_overlay != null:
		_chbar_overlay.queue_redraw()
	if _channel_overlay != null:
		_channel_overlay.queue_redraw()


func _bind_mode_card_button(btn: CACtrlButton, pos: Vector2, idle_res: CAImageResource, hover_name: String, fallback_txt: String, fallback_var: String) -> void:
	# Mirrors sub_856010 (ca_part2.c:9908-9951):
	# Unhovered draws CGameObject CH_GameMode_Back_*; hovered/pressed draws CCtrlButton CH_GameMode_BackBtn_*.
	btn.set_idle_anim_sprite(idle_res)
	btn.bind_sprite(img_lib, [hover_name], pos, fallback_txt, Vector2(106.0, 44.0), fallback_var, true)
	if not btn.has_orig_sprite and idle_res != null and idle_res.is_valid():
		btn.bind_sprite(img_lib, [idle_res.resource_path], pos, fallback_txt, Vector2(106.0, 44.0), fallback_var, true)


func _sync_mode_switcher() -> void:
	if not _is_renew:
		if _mode_fallback_lbl != null:
			_mode_fallback_lbl.visible = false
		return

	var idle_res: CAImageResource = _spr_mode_back_hc if _game_mode == MODE_CA else _spr_mode_back_ca
	var hover_name: String = "SelectServerStage/CH_GameMode_BackBtn_HC" if _game_mode == MODE_CA else "SelectServerStage/CH_GameMode_BackBtn_CA"
	var other_label: String = "Ẩn Số" if _game_mode == MODE_CA else "Boom CA"
	var other_variant: String = "purple" if _game_mode == MODE_CA else "blue"

	_bind_mode_card_button(_btn_mode_left_card, Vector2(135.0, 0.0), idle_res, hover_name, other_label, other_variant)
	_bind_mode_card_button(_btn_mode_right_card, Vector2(548.0, 0.0), idle_res, hover_name, other_label, other_variant)

	if not _btn_mode_left_card.has_orig_sprite:
		_btn_mode_left_card.position = Vector2(135.0, 34.0)
	if not _btn_mode_right_card.has_orig_sprite:
		_btn_mode_right_card.position = Vector2(548.0, 34.0)

	var active_mode_spr: CAImageResource = _get_active_mode_sprite()
	var has_center_art: bool = active_mode_spr != null and active_mode_spr.is_valid()
	if _mode_fallback_lbl != null:
		_mode_fallback_lbl.visible = not has_center_art
		_mode_fallback_lbl.text = "BOOM CỔ ĐIỂN" if _game_mode == MODE_CA else "TRUY TÌM ẨN SỐ"


func _get_active_mode_sprite() -> CAImageResource:
	match _mode_anim_phase:
		ANIM_PHASE_BLUR:
			var b: CAImageResource = _spr_mode_blur_ca if _game_mode == MODE_CA else _spr_mode_blur_hc
			if b != null and b.is_valid():
				return b
		ANIM_PHASE_POPING:
			var p: CAImageResource = _spr_mode_pop_ca if _game_mode == MODE_CA else _spr_mode_pop_hc
			if p != null and p.is_valid():
				return p
	return _spr_mode_norm_ca if _game_mode == MODE_CA else _spr_mode_norm_hc


func _sync_tabs() -> void:
	# Mirrors sub_8585B8 (ca_part2.c:11518-11523) + CCtrlTabExt::sub_A84E68/sub_A84FDC/sub_A8539A:
	# - In HC mode only tab 1 (Free) is enabled; others are disabled (frame 2).
	# - Selected tab expands to (401 + 71*sel, tab_y, 104, 102) showing frame 3 (native size, unstretched).
	# - Unselected tabs i < sel sit at (401 + 71*i, tab_y, 71, 102).
	# - Unselected tabs i > sel shift right by +33px to (401 + 33 + 71*i, tab_y, 71, 102).
	if _game_mode == MODE_HC:
		_active_tab = 1

	var ty: float = _tab_y()
	for ti: int in range(TAB_DEFS.size()):
		var td: Dictionary = TAB_DEFS[ti]
		var t_btn: CACtrlButton = _tab_btns[ti]
		var tab_enabled: bool = true if _game_mode == MODE_CA else (ti == 1)
		var is_sel: bool = (ti == _active_tab) and tab_enabled
		var tx: float = _get_tab_x(ti)
		var tw: float = TAB_SELECTED_W if is_sel else TAB_NORMAL_W
		var th: float = TAB_TOTAL_H
		var spr: CAImageResource = _spr_tab_res[ti] if ti < _spr_tab_res.size() else null

		t_btn.enable_btn(tab_enabled)
		t_btn.fixed_hitbox_size = Vector2(tw, th)
		t_btn.z_index = 2 if is_sel else 1
		if spr != null and spr.is_valid():
			t_btn.bind_sprite(
				img_lib,
				[str(td["tab_sprite"])],
				Vector2(tx, ty),
				str(td["label"]),
				Vector2(tw, th),
				str(td["fallback_variant"]),
				true
			)
			t_btn.set_selected(is_sel)
		else:
			t_btn.bind_sprite(
				null,
				[],
				Vector2(tx, _chbar_y() - 34.0),
				str(td["label"]),
				Vector2(tw - 2.0, 32.0),
				"gold" if is_sel else str(td["fallback_variant"]),
				true
			)
			t_btn.set_selected(is_sel)
			t_btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if is_sel else (Color(0.85, 0.90, 0.98, 0.88) if tab_enabled else Color(0.55, 0.60, 0.68, 0.55))

	# Channel Explain bar text at (420, chbar_y + 12) (ca_part2.c:10001)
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
	var st: SelectServerStage = _ensure_sim_stage()
	st.set_game_mode(_game_mode)
	st.set_active_tab(_active_tab)
	var out: Array[Dictionary] = st.get_filtered_channels()
	if _game_mode == MODE_HC and out.is_empty():
		for hc_item: Variant in HC_CHANNELS:
			if hc_item is Dictionary:
				out.append((hc_item as Dictionary).duplicate(true))
	return out


func _sync_channels_and_pages() -> void:
	var list: Array[Dictionary] = _get_active_tab_channels()
	var per_page: int = _slots_per_page()
	var cur_page: int = 0
	if _paginator != null:
		_paginator.position = Vector2(490.0, _page_btn_y())
		cur_page = _paginator.set_pagination(_paginator.current_page, list.size(), per_page)

	var start_idx: int = cur_page * per_page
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
			var is_open: bool = bool(cd.get("is_open", true))
			var users: int = int(cd.get("users", 0))
			var max_u: int = maxi(1, int(cd.get("max_users", 200)))
			var is_full: bool = (not is_open) or (users >= max_u)
			var sp_candidates: Array = ["SelectServerStage/RPG_CH_Bt_Channel", "SelectServerStage/CH_Bt_Channel"] if is_rpg else ["SelectServerStage/CH_Bt_Channel"]
			btn.visible = true
			btn.enable_btn(not is_full)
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


func _sync_banner_area() -> void:
	_active_banner_idx = clampi(_active_banner_idx, 0, NOTICE_SLIDES.size() - 1)
	var slide: Dictionary = NOTICE_SLIDES[_active_banner_idx]
	var has_notice_art: bool = bool(slide.get("use_notice_img", false)) and _spr_notice_img != null and _spr_notice_img.is_valid()

	if _banner_text_panel != null:
		_banner_text_panel.position = Vector2(36.0, _banner_y() + 10.0)
		_banner_text_panel.visible = not has_notice_art
	if _banner_title_lbl != null:
		_banner_title_lbl.text = str(slide.get("title", ""))
	if _banner_body_lbl != null:
		_banner_body_lbl.text = str(slide.get("body", ""))

	# Mirrors sub_854C4D (ca_part2.c:8913-8938): selected button uses state 4 -> frame 3 (flags |= 0x10)
	var show_btns: bool = _banner_num_btns.size() > 1
	for bi: int in range(_banner_num_btns.size()):
		var b_btn: CACtrlButton = _banner_num_btns[bi]
		var is_cur: bool = (bi == _active_banner_idx)
		b_btn.visible = show_btns
		b_btn.set_selected(is_cur)
		if not b_btn.has_orig_sprite:
			b_btn.add_theme_color_override("font_color", Color(1.0, 0.94, 0.42) if is_cur else Color(0.92, 0.96, 1.0))


func _redraw_canvas_layers() -> void:
	if canvas == null:
		return
	canvas.clear_layers()

	# 1. Top Center Active Game Mode Banner at (249, 0) (Renew only, ca_part2.c:9907, 12294-12295)
	if _is_renew:
		var mode_spr: CAImageResource = _get_active_mode_sprite()
		if mode_spr != null and mode_spr.is_valid():
			var mf: int = _mode_frame_idx % maxi(1, mode_spr.get_frame_count())
			canvas.add_sprite_layer(Vector2(249.0, 0.0), mode_spr, mf, true)

	# 2. Left Notice Banner image at (26, 164) Renew / (26, 118) Classic (ca_part2.c:8860-8868)
	var slide: Dictionary = NOTICE_SLIDES[clampi(_active_banner_idx, 0, NOTICE_SLIDES.size() - 1)]
	if bool(slide.get("use_notice_img", false)) and _spr_notice_img != null and _spr_notice_img.is_valid():
		canvas.add_sprite_layer(Vector2(26.0, _banner_y()), _spr_notice_img, 0, true)


func _on_global_bar_action(action_key: String) -> void:
	match action_key:
		"option":
			open_option_requested.emit()
		"guide":
			open_guide_requested.emit()
		"messenger":
			open_messenger_requested.emit()
		"back":
			_on_back_pressed()
		"exit":
			_cancel_pending_connect()
			_close_failed_dialog()
			_show_exit_dialog()


func _toggle_game_mode(delta_dir: int) -> void:
	var st: SelectServerStage = _ensure_sim_stage()
	if delta_dir == 0:
		st.set_game_mode(SelectServerStage.EGameMode.MODE_CA)
	else:
		st.set_game_mode(_game_mode)
		st.toggle_game_mode()
	_game_mode = st.game_mode
	_active_tab = st.active_tab_index
	_mode_anim_phase = ANIM_PHASE_BLUR
	_mode_anim_elapsed = 0.0
	_mode_frame_idx = 0
	if _paginator != null:
		_paginator.reset_to_first(false)
	_sync_all_visuals()


func _select_tab(tab_idx: int) -> void:
	# Mirrors CSelectServerStage::OnCommand (ca_part2.c:12038): ignore if already selected
	if tab_idx == _active_tab:
		return
	var st: SelectServerStage = _ensure_sim_stage()
	st.set_game_mode(_game_mode)
	if not st.set_active_tab(tab_idx):
		return
	_active_tab = st.active_tab_index
	if _paginator != null:
		_paginator.reset_to_first(false)
	_sync_all_visuals()


func _select_banner(idx: int) -> void:
	var target: int = clampi(idx, 0, NOTICE_SLIDES.size() - 1)
	if target == _active_banner_idx:
		return
	_active_banner_idx = target
	_sync_banner_area()
	_redraw_canvas_layers()
	if _channel_overlay != null:
		_channel_overlay.queue_redraw()


func _show_failed_dialog(msg: String) -> void:
	if _fail_msg_lbl != null:
		_fail_msg_lbl.text = msg
	if _fail_scrim != null:
		_fail_scrim.visible = true
	if _fail_draw_ctrl != null:
		_fail_draw_ctrl.queue_redraw()


func _close_failed_dialog() -> void:
	if _fail_scrim != null:
		_fail_scrim.visible = false


# @c_ref: sub_8565DD (ca_part2.c:10143), sub_5FCF72 (ca_part1.c:420005)
# In C, CSelectServerStage exit calls sub_5FCF72 (CNoticeDlg with Etc/Dlg_Notice_Ret, mode 1 Yes/No, RGB(0,76,161)).
func _show_exit_dialog() -> void:
	if window_man_view != null:
		_close_exit_dialog()
		_active_exit_dlg = window_man_view.show_confirm_notice_dlg(
			"Bạn có muốn thoát trò chơi không?",
			func() -> void:
				_active_exit_dlg = null
				exit_requested.emit(),
			func() -> void:
				_active_exit_dlg = null,
			CANoticeDlg.ENoticeLayout.LAYOUT_YES_NO,
			img_lib
		)
		return
	if _exit_scrim != null:
		_exit_scrim.visible = true


func _close_exit_dialog() -> void:
	if _active_exit_dlg != null and is_instance_valid(_active_exit_dlg):
		var dlg: CANoticeDlg = _active_exit_dlg
		_active_exit_dlg = null
		dlg.close_with_result(CANoticeDlg.CTRL_ID_CANCEL)
	else:
		_active_exit_dlg = null
	if _exit_scrim != null:
		_exit_scrim.visible = false


func _begin_channel_connect(cd: Dictionary) -> void:
	_pending_channel_def = cd.duplicate(true)
	_is_connecting = true
	_connect_elapsed = 0.0
	if _wait_status_lbl != null:
		_wait_status_lbl.text = "Đang kết nối %s..." % str(cd.get("name", ""))
	if _wait_scrim != null:
		_wait_scrim.visible = true
	if _wait_draw_ctrl != null:
		_wait_draw_ctrl.queue_redraw()


func _cancel_pending_connect() -> void:
	_is_connecting = false
	_connect_elapsed = 0.0
	_pending_channel_def.clear()
	if _wait_scrim != null:
		_wait_scrim.visible = false


func _complete_pending_connect() -> void:
	var cd: Dictionary = _pending_channel_def.duplicate(true)
	_cancel_pending_connect()
	if cd.is_empty():
		return

	var cid: int = int(cd.get("channel_id", -1))
	for i: int in range(channel_defs.size()):
		if int(channel_defs[i].get("channel_id", -2)) == cid:
			selected_idx = i
			break
	channel_entered.emit(cd)


func _on_channel_slot_pressed(slot_idx: int) -> void:
	if enter_cooldown_sec > 0.0 or _is_connecting or slot_idx < 0 or slot_idx >= _visible_channels.size():
		return
	var cd: Dictionary = _visible_channels[slot_idx]
	enter_cooldown_sec = 0.35

	var st: SelectServerStage = _ensure_sim_stage()
	var p_level: int = 1
	if ctx != null and ctx.user_dynamic_info != null:
		p_level = maxi(1, int(ctx.user_dynamic_info.level))
	var is_2p: bool = ctx != null and ctx.is_two_player_mode()
	var err_msg: String = st.validate_channel_entry(cd, p_level, is_2p)
	if not err_msg.is_empty():
		_show_failed_dialog(err_msg)
		return

	_begin_channel_connect(cd)


func _on_enter_pressed() -> void:
	if enter_cooldown_sec > 0.0 or selected_idx < 0 or selected_idx >= channel_defs.size():
		return
	enter_cooldown_sec = 0.35
	channel_entered.emit(channel_defs[selected_idx])


func _on_back_pressed() -> void:
	_cancel_pending_connect()
	_close_failed_dialog()
	_close_exit_dialog()
	back_to_login_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE:
				if _exit_scrim != null and _exit_scrim.visible:
					_close_exit_dialog()
					get_viewport().set_input_as_handled()
					return
				if _is_connecting:
					_cancel_pending_connect()
					get_viewport().set_input_as_handled()
					return
				if _fail_scrim != null and _fail_scrim.visible:
					_close_failed_dialog()
					get_viewport().set_input_as_handled()
					return
			# Mirrors sub_85781C: Left/Right arrows switch channel tabs (no wrap-around)
			if ke.keycode == KEY_LEFT and _game_mode == MODE_CA and not _is_connecting:
				if _active_tab > 0:
					if ctx != null:
						ctx.emit_ui_sound("Bt_c_Pop")
					_select_tab(_active_tab - 1)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_RIGHT and _game_mode == MODE_CA and not _is_connecting:
				if _active_tab + 1 < TAB_DEFS.size():
					if ctx != null:
						ctx.emit_ui_sound("Bt_c_Pop")
					_select_tab(_active_tab + 1)
				get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if enter_cooldown_sec > 0.0:
		enter_cooldown_sec = maxf(0.0, enter_cooldown_sec - delta)

	if not visible:
		return

	_fx_elapsed += delta
	_recommend_pulse_ticks = fmod(_recommend_pulse_ticks + delta * 60.0, 166.0)

	# GameMode Blur -> Poping -> Normal sequence & continuous Normal frame animation
	var need_canvas_redraw: bool = false
	if _is_renew:
		_mode_anim_elapsed += delta
		if _mode_anim_phase == ANIM_PHASE_BLUR:
			var blur_spr: CAImageResource = _spr_mode_blur_ca if _game_mode == MODE_CA else _spr_mode_blur_hc
			var blur_cnt: int = blur_spr.get_frame_count() if (blur_spr != null and blur_spr.is_valid()) else 1
			var blur_delay: float = blur_spr.get_frame_delay_sec(_mode_frame_idx) if (blur_spr != null and blur_spr.is_valid()) else 0.06
			if _mode_anim_elapsed >= blur_delay:
				_mode_anim_elapsed -= blur_delay
				_mode_frame_idx += 1
				need_canvas_redraw = true
				if _mode_frame_idx >= blur_cnt:
					_mode_anim_phase = ANIM_PHASE_POPING
					_mode_anim_elapsed = 0.0
					_mode_frame_idx = 0
		elif _mode_anim_phase == ANIM_PHASE_POPING:
			var pop_spr: CAImageResource = _spr_mode_pop_ca if _game_mode == MODE_CA else _spr_mode_pop_hc
			var pop_cnt: int = pop_spr.get_frame_count() if (pop_spr != null and pop_spr.is_valid()) else 1
			var pop_delay: float = pop_spr.get_frame_delay_sec(_mode_frame_idx) if (pop_spr != null and pop_spr.is_valid()) else 0.06
			if _mode_anim_elapsed >= pop_delay:
				_mode_anim_elapsed -= pop_delay
				_mode_frame_idx += 1
				need_canvas_redraw = true
				if _mode_frame_idx >= pop_cnt:
					_mode_anim_phase = ANIM_PHASE_NORMAL
					_mode_anim_elapsed = 0.0
					_mode_frame_idx = 0
		else:
			var norm_spr: CAImageResource = _spr_mode_norm_ca if _game_mode == MODE_CA else _spr_mode_norm_hc
			if norm_spr != null and norm_spr.is_valid() and norm_spr.get_frame_count() > 1:
				var norm_delay: float = norm_spr.get_frame_delay_sec(_mode_frame_idx)
				if _mode_anim_elapsed >= norm_delay:
					_mode_anim_elapsed = fmod(_mode_anim_elapsed, norm_delay)
					_mode_frame_idx = (_mode_frame_idx + 1) % norm_spr.get_frame_count()
					need_canvas_redraw = true

	if need_canvas_redraw:
		_redraw_canvas_layers()

	if not _is_renew and _chbar_overlay != null:
		_chbar_overlay.queue_redraw()
	if _channel_overlay != null:
		_channel_overlay.queue_redraw()

	# Pending CWaitForConnSvrDlg animation & completion
	if _is_connecting:
		_connect_elapsed += delta
		if _wait_draw_ctrl != null:
			_wait_draw_ctrl.queue_redraw()
		if _connect_elapsed >= _connect_duration:
			_complete_pending_connect()


# ==============================================================================
# CH_ChBar + Classic ChannelBalloon Layer (z_index = 3: above tabs, below explain text)
# Mirrors ca_part2.c:9972 (tabs) -> 9974 (Classic balloon) -> 9988 (CH_ChBar) -> 10001 (explain)
# ==============================================================================
class _ChBarOverlayControl extends Control:
	var _owner_view: SelectServerStageView = null

	func _init(p_owner: SelectServerStageView) -> void:
		_owner_view = p_owner

	func _draw() -> void:
		if _owner_view == null:
			return
		var tab_i: int = clampi(_owner_view._active_tab, 0, SelectServerStageView.TAB_DEFS.size() - 1)

		# 1. Classic-ONLY Tab Balloon at (366 + 71*tab_i, 25) (ca_part2.c:9974-9982: if (sub_40176C()))
		if not _owner_view._is_renew and tab_i < _owner_view._spr_tab_balloons.size():
			var bal_spr: CAImageResource = _owner_view._spr_tab_balloons[tab_i]
			if bal_spr != null and bal_spr.is_valid():
				var fx_tick: int = int(floor(_owner_view._fx_elapsed * 10.0))
				var bf: int = fx_tick % maxi(1, bal_spr.get_frame_count())
				var btex: Texture2D = bal_spr.get_frame_texture(bf)
				if btex != null:
					var bal_pos := Vector2(366.0 + 71.0 * float(tab_i), 25.0)
					draw_texture(btex, bal_pos + bal_spr.get_frame_offset(bf))

		# 2. CH_ChBar_<Tab> at (401, chbar_y) (ca_part2.c:9988)
		if tab_i < _owner_view._spr_ch_bars.size():
			var bar_spr: CAImageResource = _owner_view._spr_ch_bars[tab_i]
			if bar_spr != null and bar_spr.is_valid():
				var bar_tex: Texture2D = bar_spr.get_frame_texture(0)
				if bar_tex != null:
					draw_texture(bar_tex, Vector2(401.0, _owner_view._chbar_y()) + bar_spr.get_frame_offset(0))


# ==============================================================================
# INNER OVERLAY (z_index = 5): Draws Tab_Img_NewTooltip, channel names, 6-segment
# CH_Bar_User, LobbySquare, CH_Img_New, pulsing Tutorial/CH_RecommendToolTip,
# notice ticker, and CH_Logo_CA/HC on top (ca_part2.c:10008-10092).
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
		var new_ico: CAImageResource = _owner_view._spr_img_new
		var rec_tip: CAImageResource = _owner_view._spr_recommend_tip
		var fx_tick_10fps: int = int(floor(_owner_view._fx_elapsed * 10.0))

		# 1. Tab_Img_NewTooltip (Renew & tab != 2, ca_part2.c:10008-10016 -> sub_A85577(&v36, 2); x = v36 + 19, y = chbar_y + 6)
		var new_tab_tip: CAImageResource = _owner_view._spr_tab_new_tooltip
		if _owner_view._is_renew and _owner_view._active_tab != 2 and new_tab_tip != null and new_tab_tip.is_valid():
			var tf: int = fx_tick_10fps % maxi(1, new_tab_tip.get_frame_count())
			var ttex: Texture2D = new_tab_tip.get_frame_texture(tf)
			if ttex != null:
				var tip_x: float = _owner_view._get_tab_x(2) + 19.0
				draw_texture(ttex, Vector2(tip_x, _owner_view._chbar_y() + 6.0) + new_tab_tip.get_frame_offset(tf))

		# 2. Channel slots: LobbySquare, Name, 6-segment load meter, CH_Img_New, Recommend tooltip (ca_part2.c:9015-9115)
		for i: int in range(list.size()):
			var cd: Dictionary = list[i]
			var col: int = i % 2
			var row: int = floori(float(i) * 0.5)
			var col_off: float = 167.0 if col == 1 else 0.0
			var base_x: float = 428.0 + col_off
			var base_y: float = grid_y + 56.0 * float(row)

			var cid: int = int(cd.get("channel_id", -1))
			var users: int = int(cd.get("users", 0))
			var max_u: int = maxi(1, int(cd.get("max_users", 200)))
			var is_rpg: bool = bool(cd.get("is_rpg", false))
			var is_open: bool = bool(cd.get("is_open", true))
			var can_enter: bool = is_open and users < max_u

			# Lobby Square icon at (col_off + 553, base_y + 11) (ca_part2.c:9069)
			if _owner_view._is_renew and bool(cd.get("has_square", false)) and sq_ico != null and sq_ico.is_valid():
				var stex: Texture2D = sq_ico.get_frame_texture(0)
				if stex != null:
					draw_texture(stex, Vector2(base_x + 125.0, base_y + 11.0) + sq_ico.get_frame_offset(0))

			# Channel Name at (base_x + 17, base_y + 18) top-left (baseline ~ +25) (ca_part2.c:9072, 9103)
			var ch_name: String = str(cd.get("name", ""))
			var text_col: Color = Color(1.0, 0.98, 0.88) if can_enter else Color(0.68, 0.72, 0.78)
			if font != null and not ch_name.is_empty():
				var pos := Vector2(base_x + 17.0, base_y + 25.0)
				draw_string_outline(font, pos, ch_name, HORIZONTAL_ALIGNMENT_LEFT, 134.0, 12, 3, Color(0.02, 0.12, 0.24, 0.95))
				draw_string(font, pos, ch_name, HORIZONTAL_ALIGNMENT_LEFT, 134.0, 12, text_col)

			# 6-segment User Load Meter (ca_part2.c:9073-9099, only when is_open)
			if is_open:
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
							draw_texture(btex, Vector2(base_x + 18.0 + 22.0 * float(seg), base_y + 34.0) + bar_spr.get_frame_offset(fidx))

			# CH_Img_New badge at (base_x - 4, base_y - 2) (ca_part2.c:9105-9106)
			var show_new: bool = bool(cd.get("is_new", false)) or is_rpg
			if show_new and new_ico != null and new_ico.is_valid():
				var nf: int = fx_tick_10fps % maxi(1, new_ico.get_frame_count())
				var ntex: Texture2D = new_ico.get_frame_texture(nf)
				if ntex != null:
					draw_texture(ntex, Vector2(base_x - 4.0, base_y - 2.0) + new_ico.get_frame_offset(nf))

			# Tutorial/CH_RecommendToolTip pulsing over recommended slot (ca_part2.c:9388-9433)
			var is_rec: bool = (_owner_view._recommended_channel_id != -1) and (cid == _owner_view._recommended_channel_id)
			if _owner_view._is_renew and is_rec and rec_tip != null and rec_tip.is_valid():
				var t_pulse: float = _owner_view._recommend_pulse_ticks
				var alpha_f: float = 1.0
				if t_pulse < 33.0:
					alpha_f = clampf(t_pulse / 33.0, 0.0, 1.0)
				elif t_pulse >= 133.0:
					alpha_f = clampf((166.0 - t_pulse) / 33.0, 0.0, 1.0)
				var rtex: Texture2D = rec_tip.get_frame_texture(0)
				if rtex != null:
					var rpos := Vector2(166.0 * float(col) + 428.0, 56.0 * float(row) + 208.0) + rec_tip.get_frame_offset(0)
					draw_texture(rtex, rpos, Color(1.0, 1.0, 1.0, alpha_f))

		# 3. Notice Ticker Text on Slide 0 over CH_NoticeImg (ca_part2.c:10019-10060)
		var b_idx: int = clampi(_owner_view._active_banner_idx, 0, SelectServerStageView.NOTICE_SLIDES.size() - 1)
		var b_slide: Dictionary = SelectServerStageView.NOTICE_SLIDES[b_idx]
		if font != null and bool(b_slide.get("use_notice_img", false)) and _owner_view._spr_notice_img != null and _owner_view._spr_notice_img.is_valid():
			var ticker_str: String = str(b_slide.get("ticker", ""))
			var t_lines: PackedStringArray = ticker_str.split("\n")
			for li: int in range(mini(2, t_lines.size())):
				var line_s: String = t_lines[li]
				var ly: float = (246.0 if t_lines.size() > 1 else 250.0) + float(li) * 14.0 if _owner_view._is_renew else 204.0 + float(li) * 14.0
				draw_string_outline(font, Vector2(36.0, ly), line_s, HORIZONTAL_ALIGNMENT_CENTER, 340.0, 11, 2, Color8(0, 26, 47))
				draw_string(font, Vector2(36.0, ly), line_s, HORIZONTAL_ALIGNMENT_CENTER, 340.0, 11, Color8(255, 227, 24))

		# 4. Mode Logo CH_Logo_CA / CH_Logo_HC at (11, 102) drawn last on top (ca_part2.c:10087-10092)
		if _owner_view._is_renew:
			var logo_spr: CAImageResource = _owner_view._spr_logo_ca if _owner_view._game_mode == SelectServerStageView.MODE_CA else _owner_view._spr_logo_hc
			if logo_spr != null and logo_spr.is_valid():
				var ltex: Texture2D = logo_spr.get_frame_texture(0)
				if ltex != null:
					draw_texture(ltex, Vector2(11.0, 102.0) + logo_spr.get_frame_offset(0))


# ==============================================================================
# CWaitForConnSvrDlg Drawer: CH_Loading_Dlg + CH_Loading_Msg (108,62) +
# 6-frame CH_Loading_Signal (113,107) at 200ms/frame (ca_part2.c:12716-12732)
# ==============================================================================
class _WaitConnOverlayControl extends Control:
	var _owner_view: SelectServerStageView = null

	func _init(p_owner: SelectServerStageView) -> void:
		_owner_view = p_owner

	func _draw() -> void:
		if _owner_view == null:
			return
		var dlg_spr: CAImageResource = _owner_view._spr_loading_dlg
		var msg_spr: CAImageResource = _owner_view._spr_loading_msg
		var sig_spr: CAImageResource = _owner_view._spr_loading_signal

		if dlg_spr != null and dlg_spr.is_valid():
			var dtex: Texture2D = dlg_spr.get_frame_texture(0)
			if dtex != null:
				draw_texture(dtex, dlg_spr.get_frame_offset(0))

		if msg_spr != null and msg_spr.is_valid():
			var mtex: Texture2D = msg_spr.get_frame_texture(0)
			if mtex != null:
				draw_texture(mtex, Vector2(108.0, 62.0) + msg_spr.get_frame_offset(0))

		if sig_spr != null and sig_spr.is_valid():
			var sig_cnt: int = maxi(1, sig_spr.get_frame_count())
			# Mirrors ca_part2.c:12722: v3 / 200 % 6 (200ms per frame)
			var sf: int = int(floor(_owner_view._connect_elapsed / 0.2)) % sig_cnt
			var stex: Texture2D = sig_spr.get_frame_texture(sf)
			if stex != null:
				draw_texture(stex, Vector2(113.0, 107.0) + sig_spr.get_frame_offset(sf))


# ==============================================================================
# CFailedToConnSvrDlg Drawer: CH_Loading_Failed (ca_part2.c:8583-8592)
# ==============================================================================
class _FailedConnOverlayControl extends Control:
	var _owner_view: SelectServerStageView = null

	func _init(p_owner: SelectServerStageView) -> void:
		_owner_view = p_owner

	func _draw() -> void:
		if _owner_view == null:
			return
		var fail_spr: CAImageResource = _owner_view._spr_loading_failed
		if fail_spr != null and fail_spr.is_valid():
			var ftex: Texture2D = fail_spr.get_frame_texture(0)
			if ftex != null:
				draw_texture(ftex, fail_spr.get_frame_offset(0))
