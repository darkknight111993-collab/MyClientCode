# @orig_class: CLobbyStage, CLobbyStageWithSquareUI, CLobbyTopWnd, CLobbyRoomUIWnd, CGameSessionSlot, CUserListWnd, CLobbyStrategy, CNormalLobbyStrategy, CLadderLobbyStrategy, CRPGLobbyStrategy, CMissionLobbyStrategy, CStageClearLobbyStrategy, CWinningLobbyStrategy, CHiddenCatchLobbyStrategy, CExchangeLobbyStrategy, CSpecialTournamentLobbyStrategy
# @port_phase: P3_3_LOBBY_PREPARE
class_name LobbyStageView
extends CAStageBaseView

# Authentic 800x600 Crazy Arcade Lobby Screen mirroring CLobbyStage + CLobbyRoomUIWnd
# + CGameSessionSlot + CUserListWnd + CCtrlMsgView + CGlobalUI.
# Layout & coordinates verified against ca_part1.c (sub_6B3758, sub_6AECD3, sub_4CCB1F,
# sub_4D0618, sub_4C8F8F, sub_6AD29D..sub_6ADB1C, sub_5144DC, sub_514ED9, sub_684EAE).

signal create_room_requested
signal quick_join_requested
signal join_room_requested(room_def: Dictionary)
signal open_shop_requested
signal open_myroom_requested
signal open_shop_stage_requested
signal open_square_requested
signal open_lan_requested
signal practice_requested
signal hidden_catch_requested
signal feature_dialog_requested(dialog_key: String)
signal back_to_server_requested
signal lobby_chat_sent(channel: int, target: String, msg: String)

const ROOMS_PER_PAGE: int = 6
const USERS_PER_PAGE: int = 10

const SLOT_POSITIONS: Array = [
	Vector2(218.0, 122.0),
	Vector2(496.0, 122.0),
	Vector2(218.0, 204.0),
	Vector2(496.0, 204.0),
	Vector2(218.0, 286.0),
	Vector2(496.0, 286.0),
]
const SLOT_FALLBACK_SIZE: Vector2 = Vector2(272.0, 76.0)

const GAMETYPE_FILTERS: Array = [
	{"id": -1, "label": "TẤT CẢ", "short": "ALL", "color": Color(0.95, 0.96, 1.0)},
	{"id": GameplayEnums.EGameMode.MODE_NORMAL, "label": "CỔ ĐIỂN", "short": "PvP", "color": Color(0.45, 0.88, 1.0)},
	{"id": GameplayEnums.EGameMode.MODE_CAPTAIN, "label": "ĐỘI TRƯỞNG", "short": "CAP", "color": Color(1.0, 0.85, 0.30)},
	{"id": GameplayEnums.EGameMode.MODE_ZOMBIE, "label": "ZOMBIE", "short": "ZMB", "color": Color(0.55, 1.0, 0.45)},
	{"id": GameplayEnums.EGameMode.MODE_MONSTER, "label": "SĂN QUÁI", "short": "PVE", "color": Color(1.0, 0.62, 0.35)},
	{"id": GameplayEnums.EGameMode.MODE_LADDER, "label": "ĐẤU HẠNG", "short": "LAD", "color": Color(0.88, 0.62, 1.0)},
]

# Top Notice Marquee (sub_67BE81 at 220, 8, 542, 12)
var _notice_lbl: Label = null
var _notice_full_text: String = "Chào mừng đến Boom Online — Chọn phòng hoặc nhấn Tạo Phòng / Chơi Nhanh để bắt đầu!"
var _notice_scroll_acc: float = 0.0

# Left Player Card + Channel Ribbon + CUserListWnd (21, 175)
var _avatar_view: CAAvatarRenderer = null
var _profile_btn: Button = null
var _profile_name_lbl: Label = null
var _profile_meta_lbl: Label = null
var _channel_lbl: Label = null

var _btn_user_all: CACtrlButton = null
var _btn_user_guild: CACtrlButton = null
var _btn_pcroom: CACtrlButton = null
var _user_tab: int = 0 # 0=All, 1=Guild
var _user_page: int = 0
var _selected_user_row: int = -1
var _all_users: Array[Dictionary] = []
var _guild_users: Array[Dictionary] = []
var _user_row_btns: Array[Button] = []
var _user_row_overlay: Control = null
var _btn_user_left: CACtrlButton = null
var _btn_user_right: CACtrlButton = null
var _user_page_lbl: Label = null

# Right/Center CLobbyRoomUIWnd (origin 201, 41)
var _btn_create: CACtrlButton = null
var _btn_quick: CACtrlButton = null
var _btn_gametype: CACtrlButton = null
var _btn_waitroom: CACtrlButton = null
var _btn_practice: CACtrlButton = null
var _gametype_badge_lbl: Label = null
var _gametype_idx: int = 0
var _waiting_only: bool = false

var _rooms: Array[Dictionary] = []
var _filtered_rooms: Array[Dictionary] = []
var _room_page: int = 0
var _slot_btns: Array[CACtrlButton] = []
var _slot_info_btns: Array[CACtrlButton] = []
var _slot_overlay: Control = null
var _btn_room_left: CACtrlButton = null
var _btn_room_right: CACtrlButton = null
var _room_page_lbl: Label = null

# Cached room slot sprites
var _spr_lb_img: CAImageResource = null
var _spr_room_num: CAImageResource = null
var _spr_mode_norm: CAImageResource = null
var _spr_mode_battle: CAImageResource = null
var _spr_mode_gametype: CAImageResource = null
var _spr_ready_box: CAImageResource = null

# Bottom Chat Area (sub_6B3758 + sub_684EAE)
var _chat_filter_idx: int = 1 # 0=System/Notice, 1=Whole/All, 2=Guild
var _chat_tab_btns: Array[CACtrlButton] = []
var _chat_tab_lbls: Array[Label] = []
var _msg_view: CACtrlMsgView = null
var _chat_scroll: CACtrlScrollBar = null
var _btn_ignore: CACtrlButton = null
var _btn_speaker: CACtrlButton = null
var _chat_edit: CACtrlChatEdit = null
var _ignore_chat: bool = false
var _chat_history_all: Array[Dictionary] = []

# Global Bar + Middle Slot Community/Mode Launcher
var _global_bar: CACtrlGlobalBar = null
var _btn_mid_square: CACtrlButton = null
var _btn_mid_event: CACtrlButton = null
var _btn_mid_myinfo: CACtrlButton = null
var _btn_mid_menu: CACtrlButton = null
var _comm_menu_panel: PanelContainer = null
var _channel_type: int = StageEnums.EChannelType.CHANNEL_FREE

# Room Detail Inspector Modal (CGameSessionSlot RoomInfo button 2600+i)
var _room_detail_panel: PanelContainer = null
var _room_detail_title: Label = null
var _room_detail_body: Label = null
var _room_detail_target: Dictionary = {}

# Fallback structural frames (only visible when stage background sprite is unavailable)
var _fallback_frames: Array[PanelContainer] = []


func _init() -> void:
	super._init("LobbyStage")
	_build_ui()


func _process(delta: float) -> void:
	if not visible:
		return
	_notice_scroll_acc += delta
	if _notice_lbl != null and _notice_full_text.length() > 64:
		var step: int = int(floor(_notice_scroll_acc * 4.0)) % (_notice_full_text.length() + 12)
		var padded: String = _notice_full_text + "   ★   " + _notice_full_text
		_notice_lbl.text = padded.substr(step, 74)


func refresh_assets() -> void:
	var bg_cands: Array = (
		["Lobby/CAStage_LadderRenew", "Lobby/CAStage_Ladder", "Lobby/CAStageRenew", "Lobby/CAStage"]
		if _channel_type == StageEnums.EChannelType.CHANNEL_LADDER
		else CAUISkinRegistry.get_stage_backgrounds("lobby")
	)
	var has_bg: bool = load_stage_background(bg_cands)
	for fb: PanelContainer in _fallback_frames:
		if fb != null:
			fb.visible = not has_bg

	if img_lib != null:
		CAUISkinRegistry.bind_button(_btn_create, img_lib, "lobby_create", "TẠO PHÒNG", Vector2(136.0, 63.0), "gold", true)
		CAUISkinRegistry.bind_button(_btn_quick, img_lib, "lobby_quick", "CHƠI NHANH", Vector2(124.0, 63.0), "green", true)
		CAUISkinRegistry.bind_button(_btn_gametype, img_lib, "lobby_gametype", "Lọc", Vector2(36.0, 38.0), "blue", true)
		_bind_waitroom_button()
		CAUISkinRegistry.bind_button(_btn_practice, img_lib, "lobby_practice", "TẬP LUYỆN", Vector2(99.0, 49.0), "green", true)

		CAUISkinRegistry.bind_button(_btn_user_all, img_lib, "lobby_user_all", "Tất cả", Vector2(62.0, 22.0), "blue", true)
		CAUISkinRegistry.bind_button(_btn_user_guild, img_lib, "lobby_user_guild", "Bang hội", Vector2(62.0, 22.0), "blue", true)
		if _btn_pcroom != null:
			_btn_pcroom.bind_sprite(null, [], Vector2(150.0, 176.0), "LAN", Vector2(34.0, 20.0), "purple", false)
			_btn_pcroom.add_theme_font_size_override("font_size", 9)
		CAUISkinRegistry.bind_button(_btn_user_left, img_lib, "lobby_left_user", "◀", Vector2(24.0, 20.0), "blue", true)
		CAUISkinRegistry.bind_button(_btn_user_right, img_lib, "lobby_right_user", "▶", Vector2(24.0, 20.0), "blue", true)

		CAUISkinRegistry.bind_button(_btn_room_left, img_lib, "lobby_left", "◀", Vector2(26.0, 24.0), "blue", true)
		CAUISkinRegistry.bind_button(_btn_room_right, img_lib, "lobby_right", "▶", Vector2(26.0, 24.0), "blue", true)

		var tab_skins: Array[String] = ["lobby_chat_tab_l", "lobby_chat_tab_c", "lobby_chat_tab_r"]
		var tab_labels: Array[String] = ["Thông báo", "Toàn bộ", "Bang hội"]
		for ti: int in range(_chat_tab_btns.size()):
			CAUISkinRegistry.bind_button(_chat_tab_btns[ti], img_lib, tab_skins[ti], tab_labels[ti], Vector2(184.0, 22.0), "blue", true)

		CAUISkinRegistry.bind_button(_btn_ignore, img_lib, "lobby_ignore", "Chặn", Vector2(46.0, 20.0), "blue", true)
		CAUISkinRegistry.bind_button(_btn_speaker, img_lib, "lobby_speaker", "Loa", Vector2(42.0, 24.0), "gold", true)

		for si: int in range(_slot_btns.size()):
			CAUISkinRegistry.bind_button(_slot_btns[si], img_lib, "lobby_session_slot", "", SLOT_FALLBACK_SIZE, "blue", true)
			CAUISkinRegistry.bind_button(_slot_info_btns[si], img_lib, "lobby_room_info", "i", Vector2(24.0, 22.0), "blue", true)

		_spr_lb_img = img_lib.load_sprite_candidates(["Lobby/LB_Img"])
		_spr_room_num = img_lib.load_sprite_candidates(["Etc/Room_Num"])
		_spr_mode_norm = img_lib.load_sprite_candidates(["Lobby/Normal_bt01"])
		_spr_mode_battle = img_lib.load_sprite_candidates(["Lobby/Battle_bt01"])
		_spr_mode_gametype = img_lib.load_sprite_candidates(["Lobby/Gametype_bt01"])
		_spr_ready_box = img_lib.load_sprite_candidates(["Lobby/ReadyBox"])

		if _chat_scroll != null:
			_chat_scroll.bind_sprites(img_lib)
		if _global_bar != null:
			_global_bar.bind_assets(img_lib)
			_global_bar.configure_for_stage("lobby")

		CAUISkinRegistry.bind_button(_btn_mid_square, img_lib, "lobby_square", "Quảng trường", Vector2(78.0, 28.0), "green", false)
		CAUISkinRegistry.bind_button(_btn_mid_event, img_lib, "lobby_event", "Sự kiện", Vector2(72.0, 28.0), "orange", false)
		CAUISkinRegistry.bind_button(_btn_mid_myinfo, img_lib, "lobby_inven", "Hồ sơ", Vector2(68.0, 28.0), "blue", false)
		_relayout_mid_global_bar()

	if _msg_view != null:
		_msg_view.set_transparent_over_sprite(has_bg, 11)
	if _chat_edit != null:
		_chat_edit.apply_orig_style(has_bg, 10)
	if _avatar_view != null:
		var cid: int = ctx.selected_character_id if ctx != null else 0
		var ld: Dictionary = ctx.get_active_cosmetic_loadout(cid) if ctx != null else {}
		_avatar_view.bind_context(img_lib, null, cid, ld)

	_sync_chat_tab_visuals()
	_sync_user_tab_visuals()
	_rebuild_room_cards()
	_rebuild_user_rows()


func set_lobby_data(channel_name: String, profile_summary: String, rooms: Array) -> void:
	if _channel_lbl != null:
		_channel_lbl.text = channel_name
	_apply_profile_summary(profile_summary)
	if _avatar_view != null and ctx != null:
		_avatar_view.bind_context(img_lib, null, ctx.selected_character_id, ctx.get_active_cosmetic_loadout())
	_rooms.clear()
	for r in rooms:
		if r is Dictionary:
			_rooms.append(r as Dictionary)
	_sync_users_from_context()
	_rebuild_room_cards()
	_rebuild_user_rows()


func set_channel_type(p_channel_type: int) -> void:
	if _channel_type == p_channel_type:
		return
	_channel_type = p_channel_type
	var bg_cands: Array = (
		["Lobby/CAStage_LadderRenew", "Lobby/CAStage_Ladder", "Lobby/CAStageRenew", "Lobby/CAStage"]
		if _channel_type == StageEnums.EChannelType.CHANNEL_LADDER
		else CAUISkinRegistry.get_stage_backgrounds("lobby")
	)
	var has_bg: bool = load_stage_background(bg_cands)
	for fb: PanelContainer in _fallback_frames:
		if fb != null:
			fb.visible = not has_bg
	if _msg_view != null:
		_msg_view.set_transparent_over_sprite(has_bg, 11)
	if _chat_edit != null:
		_chat_edit.apply_orig_style(has_bg, 10)


func set_lobby_users(all_users: Array, guild_users: Array = []) -> void:
	_all_users.clear()
	for u in all_users:
		if u is Dictionary:
			_all_users.append(u as Dictionary)
	_guild_users.clear()
	for g in guild_users:
		if g is Dictionary:
			_guild_users.append(g as Dictionary)
	_rebuild_user_rows()


func set_notice_text(notice_txt: String) -> void:
	if notice_txt.strip_edges().is_empty():
		return
	_notice_full_text = notice_txt.strip_edges()
	_notice_scroll_acc = 0.0
	if _notice_lbl != null:
		_notice_lbl.text = _notice_full_text.substr(0, 74)


func append_chat(sender: String, body: String, kind: int = CACtrlMsgView.EMsgKind.MSG_NORMAL) -> void:
	if _ignore_chat and kind == CACtrlMsgView.EMsgKind.MSG_NORMAL:
		return
	_chat_history_all.append({"sender": sender, "body": body, "kind": kind})
	if _chat_history_all.size() > 140:
		_chat_history_all.pop_front()
	if _msg_view != null and _passes_chat_filter(kind):
		_msg_view.append_message(sender, body, kind)


func _build_ui() -> void:
	_build_fallback_frames()

	# 1. Top Notice Marquee (sub_67BE81: 220, 8, 542, 12)
	_notice_lbl = CACtrlLabel.new(2090, _notice_full_text, Vector2(220.0, 5.0))
	_notice_lbl.size = Vector2(542.0, 18.0)
	_notice_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_notice_lbl.clip_text = true
	_notice_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notice_lbl.text = _notice_full_text
	_notice_lbl.add_theme_font_size_override("font_size", 11)
	_notice_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.62))
	_notice_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.14, 0.34))
	_notice_lbl.add_theme_constant_override("outline_size", 2)
	add_child(_notice_lbl)

	# 2. Left Top Player Info + Channel Name (0..200, 36..172; channel centered at x=101, y=151)
	_build_left_profile_and_channel()

	# 3. Left CUserListWnd (21, 175)
	_build_user_list_wnd()

	# 4. Right/Center CLobbyRoomUIWnd (origin 201, 41)
	_build_room_ui_wnd()

	# 5. Chat Filter Tabs + CCtrlMsgView + ScrollBar + Ignore + Edit + Speaker
	_build_chat_area()

	# 6. Global Navigation Bar (y=560) + Middle Empty-Slot Community/Mode Shortcuts
	_build_global_and_community_bar()

	# 7. Room Detail Popup (for LB_Bt_RoomInfo 2600+i)
	_build_room_detail_popup()


func _build_fallback_frames() -> void:
	var left_top := PanelContainer.new()
	left_top.position = Vector2(14.0, 38.0)
	left_top.size = Vector2(178.0, 134.0)
	CAOrigUI.style_dialog_panel(left_top)
	add_child(left_top)
	_fallback_frames.append(left_top)

	var user_box := PanelContainer.new()
	user_box.position = Vector2(14.0, 174.0)
	user_box.size = Vector2(178.0, 382.0)
	CAOrigUI.style_dialog_panel(user_box)
	add_child(user_box)
	_fallback_frames.append(user_box)

	var room_box := PanelContainer.new()
	room_box.position = Vector2(201.0, 41.0)
	room_box.size = Vector2(586.0, 358.0)
	CAOrigUI.style_dialog_panel(room_box)
	add_child(room_box)
	_fallback_frames.append(room_box)

	var chat_box := PanelContainer.new()
	chat_box.position = Vector2(201.0, 402.0)
	chat_box.size = Vector2(586.0, 154.0)
	CAOrigUI.style_dialog_panel(chat_box)
	add_child(chat_box)
	_fallback_frames.append(chat_box)


func _build_left_profile_and_channel() -> void:
	_avatar_view = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_MY_INFO, Vector2(64.0, 68.0))
	_avatar_view.position = Vector2(20.0, 46.0)
	_avatar_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_avatar_view)

	_profile_name_lbl = CACtrlLabel.new(2091, "", Vector2(88.0, 44.0))
	_profile_name_lbl.size = Vector2(96.0, 20.0)
	_profile_name_lbl.clip_text = true
	CAOrigUI.style_label_title(_profile_name_lbl, 11, Color(1.0, 0.96, 0.65))
	add_child(_profile_name_lbl)

	_profile_meta_lbl = CACtrlLabel.new(2092, "", Vector2(88.0, 64.0))
	_profile_meta_lbl.size = Vector2(98.0, 74.0)
	_profile_meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_profile_meta_lbl, 10, Color(0.95, 0.98, 1.0))
	_profile_meta_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.14, 0.36))
	_profile_meta_lbl.add_theme_constant_override("outline_size", 2)
	add_child(_profile_meta_lbl)

	_profile_btn = CACtrlButton.new(2093, Vector2(18.0, 40.0))
	_profile_btn.size = Vector2(168.0, 100.0)
	_profile_btn.flat = true
	_profile_btn.tooltip_text = "Nhấn để mở Hồ sơ nhân vật"
	_profile_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	_profile_btn.add_theme_stylebox_override("hover", CAOrigUI.make_box(Color(1.0, 1.0, 1.0, 0.08), Color(0.75, 0.92, 1.0, 0.55), 6, 1, 0, 0, 0))
	_profile_btn.add_theme_stylebox_override("pressed", CAOrigUI.make_box(Color(0.2, 0.5, 0.9, 0.16), Color(1.0, 0.9, 0.4, 0.8), 6, 1, 0, 0, 0))
	_profile_btn.pressed.connect(func() -> void: feature_dialog_requested.emit("profile"))
	add_child(_profile_btn)

	# Centered channel text matching sub_6AECD3: 101 - (7*len)/2, y=151
	_channel_lbl = CACtrlLabel.new(2094, "Kênh Tự Do 01", Vector2(18.0, 146.0))
	_channel_lbl.size = Vector2(166.0, 20.0)
	_channel_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_channel_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_channel_lbl.clip_text = true
	_channel_lbl.text = "Kênh Tự Do 01"
	_channel_lbl.add_theme_font_size_override("font_size", 11)
	_channel_lbl.add_theme_color_override("font_color", Color(1.0, 0.98, 0.84))
	_channel_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.10, 0.28))
	_channel_lbl.add_theme_constant_override("outline_size", 2)
	add_child(_channel_lbl)


func _build_user_list_wnd() -> void:
	# CUserListWnd anchored at (21, 175)
	_btn_user_all = CACtrlButton.new(2700, Vector2(21.0, 175.0))
	_btn_user_all.click_sound_wave = "Bt_c_Pop"
	_btn_user_all.tooltip_text = "Danh sách người chơi trong kênh"
	_btn_user_all.bind_sprite(null, [], Vector2(21.0, 175.0), "Tất cả", Vector2(62.0, 22.0), "blue", true)
	_btn_user_all.pressed.connect(func() -> void:
		_user_tab = 0
		_user_page = 0
		_selected_user_row = -1
		_sync_user_tab_visuals()
		_rebuild_user_rows()
	)
	add_child(_btn_user_all)

	_btn_user_guild = CACtrlButton.new(2701, Vector2(85.0, 175.0))
	_btn_user_guild.click_sound_wave = "Bt_c_Pop"
	_btn_user_guild.tooltip_text = "Danh sách thành viên Bang hội"
	_btn_user_guild.bind_sprite(null, [], Vector2(85.0, 175.0), "Bang hội", Vector2(62.0, 22.0), "blue", true)
	_btn_user_guild.pressed.connect(func() -> void:
		_user_tab = 1
		_user_page = 0
		_selected_user_row = -1
		_sync_user_tab_visuals()
		_rebuild_user_rows()
	)
	add_child(_btn_user_guild)

	# PC-Room / LAN quick button at (152, 176) matching sub_6B3623
	_btn_pcroom = CACtrlButton.new(2106, Vector2(150.0, 176.0))
	_btn_pcroom.click_sound_wave = "Bt_c_Pop"
	_btn_pcroom.tooltip_text = "Phòng máy / Mạng LAN (UDP :27015)"
	_btn_pcroom.bind_sprite(null, [], Vector2(150.0, 176.0), "LAN", Vector2(34.0, 20.0), "purple", false)
	_btn_pcroom.add_theme_font_size_override("font_size", 9)
	_btn_pcroom.pressed.connect(func() -> void: open_lan_requested.emit())
	add_child(_btn_pcroom)

	for r_idx: int in range(USERS_PER_PAGE):
		var ry: float = 204.0 + 31.0 * float(r_idx)
		var rbtn := CACtrlButton.new(2720 + r_idx, Vector2(22.0, ry))
		rbtn.size = Vector2(162.0, 28.0)
		rbtn.flat = true
		rbtn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		rbtn.add_theme_stylebox_override("hover", CAOrigUI.make_box(Color(0.18, 0.52, 0.92, 0.25), Color(0.55, 0.85, 1.0, 0.65), 4, 1, 0, 0, 0))
		rbtn.add_theme_stylebox_override("pressed", CAOrigUI.make_box(Color(0.95, 0.78, 0.20, 0.30), Color(1.0, 0.92, 0.45, 0.85), 4, 1, 0, 0, 0))
		var row_cap: int = r_idx
		rbtn.pressed.connect(func() -> void: _on_user_row_clicked(row_cap))
		add_child(rbtn)
		_user_row_btns.append(rbtn)

	_user_row_overlay = _UserListOverlay.new(self)
	add_child(_user_row_overlay)

	# Bottom user pagination arrows (LB_Bt_Left02 / LB_Bt_Right02)
	_btn_user_left = CACtrlButton.new(2050, Vector2(44.0, 526.0))
	_btn_user_left.click_sound_wave = "Bt_c_Pop"
	_btn_user_left.bind_sprite(null, [], Vector2(44.0, 526.0), "◀", Vector2(24.0, 20.0), "blue", true)
	_btn_user_left.pressed.connect(func() -> void:
		_user_page = maxi(0, _user_page - 1)
		_selected_user_row = -1
		_rebuild_user_rows()
	)
	add_child(_btn_user_left)

	_user_page_lbl = CACtrlLabel.new(2095, "1/1", Vector2(72.0, 526.0))
	_user_page_lbl.size = Vector2(58.0, 20.0)
	_user_page_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_user_page_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_user_page_lbl.text = "1/1"
	_user_page_lbl.add_theme_font_size_override("font_size", 10)
	_user_page_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.80))
	_user_page_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.12, 0.30))
	_user_page_lbl.add_theme_constant_override("outline_size", 2)
	add_child(_user_page_lbl)

	_btn_user_right = CACtrlButton.new(2051, Vector2(134.0, 526.0))
	_btn_user_right.click_sound_wave = "Bt_c_Pop"
	_btn_user_right.bind_sprite(null, [], Vector2(134.0, 526.0), "▶", Vector2(24.0, 20.0), "blue", true)
	_btn_user_right.pressed.connect(func() -> void:
		var active_list: Array[Dictionary] = _guild_users if _user_tab == 1 else _all_users
		var max_p: int = maxi(0, ceili(float(active_list.size()) / float(USERS_PER_PAGE)) - 1)
		_user_page = mini(max_p, _user_page + 1)
		_selected_user_row = -1
		_rebuild_user_rows()
	)
	add_child(_btn_user_right)


func _build_room_ui_wnd() -> void:
	# Exact CLobbyRoomUIWnd (origin 201, 41) toolbar coordinates:
	# Create (201+17, 41+7) = (218, 48)
	_btn_create = CACtrlButton.new(2011, Vector2(218.0, 48.0))
	_btn_create.click_sound_wave = "Bt_c_Pop"
	_btn_create.tooltip_text = "Tạo phòng mới"
	_btn_create.bind_sprite(null, [], Vector2(218.0, 48.0), "TẠO PHÒNG", Vector2(136.0, 63.0), "gold", true)
	_btn_create.pressed.connect(func() -> void: create_room_requested.emit())
	add_child(_btn_create)

	# Quick Join (201+158, 41+7) = (359, 48)
	_btn_quick = CACtrlButton.new(2012, Vector2(359.0, 48.0))
	_btn_quick.click_sound_wave = "Bt_c_GameStart"
	_btn_quick.tooltip_text = "Vào nhanh phòng đang chờ"
	_btn_quick.bind_sprite(null, [], Vector2(359.0, 48.0), "CHƠI NHANH", Vector2(124.0, 63.0), "green", true)
	_btn_quick.pressed.connect(func() -> void: quick_join_requested.emit())
	add_child(_btn_quick)

	# GameType mode badge between QuickJoin & GameType filter (484, 52)
	_gametype_badge_lbl = CACtrlLabel.new(2096, "", Vector2(483.0, 52.0))
	_gametype_badge_lbl.size = Vector2(42.0, 54.0)
	_gametype_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gametype_badge_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_gametype_badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gametype_badge_lbl.add_theme_font_size_override("font_size", 10)
	_gametype_badge_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.12, 0.30))
	_gametype_badge_lbl.add_theme_constant_override("outline_size", 2)
	add_child(_gametype_badge_lbl)
	_update_gametype_badge()

	# GameType Filter (201+324, 41+20) = (525, 61)
	_btn_gametype = CACtrlButton.new(2013, Vector2(525.0, 61.0))
	_btn_gametype.click_sound_wave = "Bt_c_Pop"
	_btn_gametype.tooltip_text = "Lọc phòng theo chế độ chơi"
	_btn_gametype.bind_sprite(null, [], Vector2(525.0, 61.0), "Lọc", Vector2(36.0, 38.0), "blue", true)
	_btn_gametype.pressed.connect(func() -> void:
		_gametype_idx = (_gametype_idx + 1) % GAMETYPE_FILTERS.size()
		_room_page = 0
		_update_gametype_badge()
		_rebuild_room_cards()
	)
	add_child(_btn_gametype)

	# WaitRoom / ShowAll Toggle (201+371, 41+16) = (572, 57)
	_btn_waitroom = CACtrlButton.new(2010, Vector2(572.0, 57.0))
	_btn_waitroom.click_sound_wave = "Bt_c_Pop"
	_btn_waitroom.tooltip_text = "Chuyển giữa Phòng đang chờ / Tất cả phòng"
	_btn_waitroom.bind_sprite(null, [], Vector2(572.0, 57.0), "PHÒNG CHỜ", Vector2(99.0, 49.0), "blue", true)
	_btn_waitroom.pressed.connect(func() -> void:
		_waiting_only = not _waiting_only
		_room_page = 0
		_bind_waitroom_button()
		_rebuild_room_cards()
	)
	add_child(_btn_waitroom)

	# Practice / Single (201+474, 41+16) = (675, 57)
	_btn_practice = CACtrlButton.new(2016, Vector2(675.0, 57.0))
	_btn_practice.click_sound_wave = "Bt_c_Pop"
	_btn_practice.tooltip_text = "Chế độ Tập luyện một mình"
	_btn_practice.bind_sprite(null, [], Vector2(675.0, 57.0), "TẬP LUYỆN", Vector2(99.0, 49.0), "green", true)
	_btn_practice.pressed.connect(func() -> void: practice_requested.emit())
	add_child(_btn_practice)

	# 6 CGameSessionSlot Buttons (2 cols x 3 rows) + RoomInfo Buttons (2600+i)
	for si: int in range(ROOMS_PER_PAGE):
		var spos: Vector2 = SLOT_POSITIONS[si] as Vector2
		var sbtn := CACtrlButton.new(2500 + si, spos)
		sbtn.click_sound_wave = "Bt_c_Pop"
		sbtn.bind_sprite(null, [], spos, "", SLOT_FALLBACK_SIZE, "blue", true)
		var slot_cap: int = si
		sbtn.pressed.connect(func() -> void: _on_room_slot_pressed(slot_cap))
		add_child(sbtn)
		_slot_btns.append(sbtn)

	_slot_overlay = _RoomSlotsOverlay.new(self)
	add_child(_slot_overlay)

	for si: int in range(ROOMS_PER_PAGE):
		var spos2: Vector2 = SLOT_POSITIONS[si] as Vector2
		var ipos: Vector2 = spos2 + Vector2(242.0, 49.0)
		var ibtn := CACtrlButton.new(2600 + si, ipos)
		ibtn.click_sound_wave = "Bt_c_Pop"
		ibtn.tooltip_text = "Xem thông tin phòng"
		ibtn.bind_sprite(null, [], ipos, "i", Vector2(24.0, 22.0), "blue", true)
		ibtn.z_index = 4
		var info_cap: int = si
		ibtn.pressed.connect(func() -> void: _on_room_info_pressed(info_cap))
		add_child(ibtn)
		_slot_info_btns.append(ibtn)

	# Room Page Arrows (201+230, 41+335) = (431, 376) & (201+293, 41+335) = (494, 376)
	_btn_room_left = CACtrlButton.new(2014, Vector2(431.0, 376.0))
	_btn_room_left.click_sound_wave = "Bt_c_Pop"
	_btn_room_left.bind_sprite(null, [], Vector2(431.0, 376.0), "◀", Vector2(26.0, 24.0), "blue", true)
	_btn_room_left.pressed.connect(func() -> void:
		_room_page = maxi(0, _room_page - 1)
		_rebuild_room_cards()
	)
	add_child(_btn_room_left)

	_room_page_lbl = CACtrlLabel.new(2097, "1/1", Vector2(458.0, 376.0))
	_room_page_lbl.size = Vector2(36.0, 24.0)
	_room_page_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_room_page_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_room_page_lbl.text = "1/1"
	_room_page_lbl.add_theme_font_size_override("font_size", 11)
	_room_page_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.78))
	_room_page_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.12, 0.30))
	_room_page_lbl.add_theme_constant_override("outline_size", 2)
	add_child(_room_page_lbl)

	_btn_room_right = CACtrlButton.new(2015, Vector2(494.0, 376.0))
	_btn_room_right.click_sound_wave = "Bt_c_Pop"
	_btn_room_right.bind_sprite(null, [], Vector2(494.0, 376.0), "▶", Vector2(26.0, 24.0), "blue", true)
	_btn_room_right.pressed.connect(func() -> void:
		var max_p: int = maxi(0, ceili(float(_filtered_rooms.size()) / float(ROOMS_PER_PAGE)) - 1)
		_room_page = mini(max_p, _room_page + 1)
		_rebuild_room_cards()
	)
	add_child(_btn_room_right)


func _build_chat_area() -> void:
	# Filter Tabs from sub_684EAE: (210, 405), (398, 405), (586, 405)
	var tab_xs: Array[float] = [210.0, 398.0, 586.0]
	var tab_titles: Array[String] = ["Thông báo", "Toàn bộ", "Bang hội"]
	for ti: int in range(3):
		var tx: float = tab_xs[ti]
		var tbtn := CACtrlButton.new(23100 + ti, Vector2(tx, 405.0))
		tbtn.click_sound_wave = "Bt_c_Pop"
		tbtn.bind_sprite(null, [], Vector2(tx, 405.0), tab_titles[ti], Vector2(184.0, 22.0), "blue", true)
		var t_cap: int = ti
		tbtn.pressed.connect(func() -> void:
			_chat_filter_idx = t_cap
			_sync_chat_tab_visuals()
			_rebuild_chat_log()
		)
		add_child(tbtn)
		_chat_tab_btns.append(tbtn)

		var tlbl := CACtrlLabel.new(2098 + ti, tab_titles[ti], Vector2(tx + 8.0, 406.0))
		tlbl.size = Vector2(168.0, 18.0)
		tlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tlbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tlbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tlbl.text = tab_titles[ti]
		tlbl.add_theme_font_size_override("font_size", 10)
		tlbl.add_theme_color_override("font_outline_color", Color(0.03, 0.12, 0.30))
		tlbl.add_theme_constant_override("outline_size", 2)
		add_child(tlbl)
		_chat_tab_lbls.append(tlbl)

	# Message View (218, 432, 516, 86)
	_msg_view = CACtrlMsgView.new(24000, Vector2(516.0, 86.0))
	_msg_view.position = Vector2(218.0, 432.0)
	add_child(_msg_view)

	# ScrollBar (747, 429, 19, 88)
	_chat_scroll = CACtrlScrollBar.new(24002, CACtrlScrollBar.EOrientation.VERTICAL, Vector2(19.0, 88.0))
	_chat_scroll.position = Vector2(747.0, 429.0)
	add_child(_chat_scroll)

	var vsb: VScrollBar = _msg_view.get_v_scroll_bar()
	if vsb != null:
		vsb.value_changed.connect(func(v: float) -> void:
			_chat_scroll.configure_range(int(round(vsb.min_value)), maxi(0, int(round(vsb.max_value - vsb.page))), maxi(1, int(round(vsb.page))))
			_chat_scroll.set_scroll_pos(int(round(v)), false)
		)
		vsb.changed.connect(func() -> void:
			_chat_scroll.configure_range(int(round(vsb.min_value)), maxi(0, int(round(vsb.max_value - vsb.page))), maxi(1, int(round(vsb.page))))
			_chat_scroll.set_scroll_pos(int(round(vsb.value)), false)
		)
		_chat_scroll.scroll_changed.connect(func(pos: int) -> void:
			vsb.value = float(pos)
		)

	# Ignore (217, 527)
	_btn_ignore = CACtrlButton.new(24010, Vector2(217.0, 527.0))
	_btn_ignore.click_sound_wave = "Bt_c_Pop"
	_btn_ignore.tooltip_text = "Chặn / Bỏ chặn chat thường ở Sảnh"
	_btn_ignore.bind_sprite(null, [], Vector2(217.0, 527.0), "Chặn", Vector2(46.0, 20.0), "blue", true)
	_btn_ignore.pressed.connect(func() -> void:
		_ignore_chat = not _ignore_chat
		_btn_ignore.modulate = Color(1.0, 0.55, 0.55) if _ignore_chat else Color.WHITE
		append_chat("Hệ thống", "Đã bật chặn tin nhắn chat thường." if _ignore_chat else "Đã tắt chặn chat sảnh.", CACtrlMsgView.EMsgKind.MSG_SYSTEM)
	)
	add_child(_btn_ignore)

	# Chat Input (365, 530, 347, 16)
	_chat_edit = CACtrlChatEdit.new(24001, 96)
	_chat_edit.set_orig_rect(365.0, 530.0, 347.0, 16.0)
	_chat_edit.apply_orig_style(false, 10)
	_chat_edit.chat_submitted.connect(func(ch: int, target: String, msg: String) -> void:
		lobby_chat_sent.emit(ch, target, msg)
	)
	add_child(_chat_edit)

	# Speaker / Megaphone (720, 524)
	_btn_speaker = CACtrlButton.new(24011, Vector2(720.0, 524.0))
	_btn_speaker.click_sound_wave = "Bt_c_Pop"
	_btn_speaker.tooltip_text = "Gửi loa phát thanh kênh"
	_btn_speaker.bind_sprite(null, [], Vector2(720.0, 524.0), "Loa", Vector2(42.0, 24.0), "gold", true)
	_btn_speaker.pressed.connect(func() -> void:
		if _chat_edit != null and not _chat_edit.text.strip_edges().is_empty():
			var msg: String = _chat_edit.text.strip_edges()
			_chat_edit.text = ""
			lobby_chat_sent.emit(CACtrlChatEdit.EChatChannel.CHAN_ALL, "", "[Loa] " + msg)
		else:
			append_chat("Hệ thống", "Nhập nội dung vào ô chat rồi nhấn nút Loa để phát kênh.", CACtrlMsgView.EMsgKind.MSG_SYSTEM)
	)
	add_child(_btn_speaker)


func _build_global_and_community_bar() -> void:
	_global_bar = CACtrlGlobalBar.new("lobby")
	_global_bar.action_triggered.connect(_on_global_bar_action)
	add_child(_global_bar)

	# Original empty middle span on GlobalBar (x=282..622, y=566):
	_btn_mid_square = CACtrlButton.new(6003, Vector2(286.0, 566.0))
	_btn_mid_square.click_sound_wave = "Bt_c_Pop"
	_btn_mid_square.tooltip_text = "Vào Quảng trường Boom"
	_btn_mid_square.bind_sprite(null, [], Vector2(286.0, 566.0), "Quảng trường", Vector2(82.0, 28.0), "green", false)
	_btn_mid_square.pressed.connect(func() -> void: open_square_requested.emit())
	add_child(_btn_mid_square)

	_btn_mid_event = CACtrlButton.new(6020, Vector2(374.0, 566.0))
	_btn_mid_event.click_sound_wave = "Bt_c_Pop"
	_btn_mid_event.tooltip_text = "Sự kiện & Điểm danh"
	_btn_mid_event.bind_sprite(null, [], Vector2(374.0, 566.0), "Sự kiện", Vector2(72.0, 28.0), "orange", false)
	_btn_mid_event.pressed.connect(func() -> void: feature_dialog_requested.emit("event"))
	add_child(_btn_mid_event)

	_btn_mid_myinfo = CACtrlButton.new(6021, Vector2(452.0, 566.0))
	_btn_mid_myinfo.click_sound_wave = "Bt_c_Pop"
	_btn_mid_myinfo.tooltip_text = "Hồ sơ & Thành tích"
	_btn_mid_myinfo.bind_sprite(null, [], Vector2(452.0, 566.0), "Hồ sơ", Vector2(66.0, 28.0), "blue", false)
	_btn_mid_myinfo.pressed.connect(func() -> void: feature_dialog_requested.emit("profile"))
	add_child(_btn_mid_myinfo)

	_btn_mid_menu = CACtrlButton.new(6022, Vector2(524.0, 566.0))
	_btn_mid_menu.click_sound_wave = "Bt_c_Pop"
	_btn_mid_menu.tooltip_text = "Mở danh mục Cộng đồng & Chế độ chơi"
	_btn_mid_menu.bind_sprite(null, [], Vector2(524.0, 566.0), "Cộng đồng ▲", Vector2(96.0, 28.0), "purple", false)
	_btn_mid_menu.add_theme_font_size_override("font_size", 10)
	_btn_mid_menu.pressed.connect(func() -> void:
		if _comm_menu_panel != null:
			_comm_menu_panel.visible = not _comm_menu_panel.visible
	)
	add_child(_btn_mid_menu)

	_comm_menu_panel = PanelContainer.new()
	_comm_menu_panel.position = Vector2(438.0, 260.0)
	_comm_menu_panel.size = Vector2(188.0, 296.0)
	_comm_menu_panel.visible = false
	_comm_menu_panel.z_index = 25
	CAOrigUI.style_dialog_panel(_comm_menu_panel)
	add_child(_comm_menu_panel)

	var mvb := VBoxContainer.new()
	mvb.add_theme_constant_override("separation", 4)
	_comm_menu_panel.add_child(mvb)

	var mtitle := CACtrlLabel.new(6029, "CỘNG ĐỒNG & CHẾ ĐỘ")
	mtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(mtitle, 11, Color(1.0, 0.94, 0.65))
	mvb.add_child(mtitle)

	var menu_items: Array = [
		{"text": "Bang hội", "action": "guild", "var": "purple"},
		{"text": "Cặp đôi", "action": "couple", "var": "orange"},
		{"text": "Xếp hạng", "action": "ranking", "var": "gold"},
		{"text": "Nhiệm vụ", "action": "quest", "var": "green"},
		{"text": "MiniGame", "action": "minigame", "var": "purple"},
		{"text": "Tiện ích & VIP", "action": "utility", "var": "blue"},
		{"text": "Truy Tìm Ẩn Số", "action": "_hc", "var": "orange"},
		{"text": "Mạng LAN (UDP :27015)", "action": "_lan", "var": "blue"},
		{"text": "Cửa hàng (Popup)", "action": "_shop_dlg", "var": "blue"},
		{"text": "Kho đồ (Popup)", "action": "_inv_dlg", "var": "blue"},
	]
	var mi_idx: int = 0
	for raw_mi in menu_items:
		var mi: Dictionary = raw_mi as Dictionary
		var mbtn := CACtrlButton.new(6030 + mi_idx)
		mbtn.bind_sprite(null, [], Vector2.ZERO, str(mi["text"]), Vector2(0.0, 22.0), str(mi["var"]), false)
		mbtn.add_theme_font_size_override("font_size", 10)
		mi_idx += 1
		var act: String = str(mi["action"])
		mbtn.pressed.connect(func() -> void:
			_comm_menu_panel.visible = false
			match act:
				"_hc":
					hidden_catch_requested.emit()
				"_lan":
					open_lan_requested.emit()
				"_shop_dlg":
					open_shop_requested.emit()
				"_inv_dlg":
					open_myroom_requested.emit()
				_:
					feature_dialog_requested.emit(act)
		)
		mvb.add_child(mbtn)

	_relayout_mid_global_bar()


func _build_room_detail_popup() -> void:
	_room_detail_panel = PanelContainer.new()
	_room_detail_panel.position = Vector2(260.0, 140.0)
	_room_detail_panel.size = Vector2(280.0, 210.0)
	_room_detail_panel.visible = false
	_room_detail_panel.z_index = 30
	CAOrigUI.style_dialog_panel(_room_detail_panel)
	add_child(_room_detail_panel)

	var dvb := VBoxContainer.new()
	dvb.add_theme_constant_override("separation", 6)
	_room_detail_panel.add_child(dvb)

	_room_detail_title = CACtrlLabel.new(2690, "")
	_room_detail_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(_room_detail_title, 13, Color(1.0, 0.95, 0.65))
	dvb.add_child(_room_detail_title)

	_room_detail_body = CACtrlLabel.new(2691, "")
	_room_detail_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_room_detail_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_room_detail_body, 11, Color(0.95, 0.98, 1.0))
	dvb.add_child(_room_detail_body)

	var dhb := HBoxContainer.new()
	dhb.alignment = BoxContainer.ALIGNMENT_CENTER
	dhb.add_theme_constant_override("separation", 8)
	dvb.add_child(dhb)

	var join_btn := CACtrlButton.new(2692)
	join_btn.bind_sprite(null, [], Vector2.ZERO, "Vào phòng", Vector2(96.0, 26.0), "gold", false)
	join_btn.pressed.connect(func() -> void:
		_room_detail_panel.visible = false
		if not _room_detail_target.is_empty():
			join_room_requested.emit(_room_detail_target)
	)
	dhb.add_child(join_btn)

	var close_btn := CACtrlButton.new(2693)
	close_btn.bind_sprite(null, [], Vector2.ZERO, "Đóng", Vector2(76.0, 26.0), "blue", false)
	close_btn.pressed.connect(func() -> void: _room_detail_panel.visible = false)
	dhb.add_child(close_btn)


func _relayout_mid_global_bar() -> void:
	# Fit BtSquare, BtEvent, BtMyInfo, and Comm Menu neatly inside x=282..622 at y=566
	var cur_x: float = 286.0
	for btn: CACtrlButton in [_btn_mid_square, _btn_mid_event, _btn_mid_myinfo, _btn_mid_menu]:
		if btn == null:
			continue
		var bw: float = maxf(32.0, btn.size.x)
		var by: float = 560.0 + maxf(2.0, (40.0 - btn.size.y) * 0.5)
		btn.set_orig_pos(cur_x, by)
		cur_x += bw + 6.0


func _bind_waitroom_button() -> void:
	if _btn_waitroom == null:
		return
	var sk: String = "lobby_showall" if _waiting_only else "lobby_waitroom"
	var lbl: String = "TẤT CẢ" if _waiting_only else "PHÒNG CHỜ"
	if img_lib != null:
		CAUISkinRegistry.bind_button(_btn_waitroom, img_lib, sk, lbl, Vector2(99.0, 49.0), "blue", true)
	else:
		_btn_waitroom.bind_sprite(null, [], Vector2(572.0, 57.0), lbl, Vector2(99.0, 49.0), "blue", true)


func _update_gametype_badge() -> void:
	if _gametype_badge_lbl == null:
		return
	var gf: Dictionary = GAMETYPE_FILTERS[clampi(_gametype_idx, 0, GAMETYPE_FILTERS.size() - 1)] as Dictionary
	_gametype_badge_lbl.text = str(gf.get("short", "ALL"))
	_gametype_badge_lbl.add_theme_color_override("font_color", gf.get("color", Color.WHITE) as Color)


func _apply_profile_summary(profile_summary: String) -> void:
	var lines: PackedStringArray = profile_summary.split("\n", false)
	var first_line: String = lines[0] if lines.size() >= 1 else (ctx.player_name if ctx != null else "Player")
	if _profile_name_lbl != null:
		_profile_name_lbl.text = first_line
	if _profile_meta_lbl != null:
		var rest: PackedStringArray = PackedStringArray()
		for li: int in range(1, lines.size()):
			rest.append(lines[li])
		_profile_meta_lbl.text = "\n".join(rest)


func _sync_users_from_context() -> void:
	var out_all: Array[Dictionary] = []
	var out_guild: Array[Dictionary] = []
	if ctx != null:
		var my_lvl: int = ctx.profile_mgr.level if ctx.profile_mgr != null else 1
		var my_guild: String = ctx.active_guild_name
		out_all.append({
			"name": ctx.player_name,
			"level": my_lvl,
			"char_id": ctx.selected_character_id,
			"status": "Sảnh chờ",
			"is_self": true,
		})
		if ctx.is_two_player_mode():
			out_all.append({
				"name": ctx.player2_name,
				"level": my_lvl,
				"char_id": ctx.player2_character_id,
				"status": "2P chung máy",
				"is_self": true,
			})
		for f_raw in ctx.active_friends:
			var fname: String = ""
			var flvl: int = 1
			var fstatus: String = "Sảnh chờ"
			if f_raw is Dictionary:
				var fd: Dictionary = f_raw as Dictionary
				fname = str(fd.get("name", fd.get("nick", "")))
				flvl = int(fd.get("level", 1))
				fstatus = str(fd.get("status", "Trực tuyến"))
			else:
				fname = str(f_raw)
			if not fname.is_empty():
				out_all.append({"name": fname, "level": flvl, "char_id": 0, "status": fstatus})
		if not my_guild.is_empty():
			out_guild.append({"name": ctx.player_name, "level": my_lvl, "char_id": ctx.selected_character_id, "status": my_guild, "is_self": true})
	_all_users = out_all
	_guild_users = out_guild


func _sync_user_tab_visuals() -> void:
	if _btn_user_all != null:
		_btn_user_all.modulate = Color(1.0, 1.0, 1.0) if _user_tab == 0 else Color(0.75, 0.82, 0.92)
	if _btn_user_guild != null:
		_btn_user_guild.modulate = Color(1.0, 1.0, 1.0) if _user_tab == 1 else Color(0.75, 0.82, 0.92)


func _sync_chat_tab_visuals() -> void:
	for i: int in range(_chat_tab_btns.size()):
		var is_sel: bool = (i == _chat_filter_idx)
		_chat_tab_btns[i].modulate = Color.WHITE if is_sel else Color(0.76, 0.84, 0.94)
		if i < _chat_tab_lbls.size():
			_chat_tab_lbls[i].add_theme_color_override("font_color", Color(1.0, 0.95, 0.55) if is_sel else Color(0.85, 0.93, 1.0))


func _passes_chat_filter(kind: int) -> bool:
	if _chat_filter_idx == 0:
		return kind == CACtrlMsgView.EMsgKind.MSG_SYSTEM or kind == CACtrlMsgView.EMsgKind.MSG_ADMIN
	if _chat_filter_idx == 2:
		return kind == CACtrlMsgView.EMsgKind.MSG_GUILD or kind == CACtrlMsgView.EMsgKind.MSG_SYSTEM
	return true


func _rebuild_chat_log() -> void:
	if _msg_view == null:
		return
	_msg_view.clear_messages()
	for entry: Dictionary in _chat_history_all:
		var k: int = int(entry.get("kind", CACtrlMsgView.EMsgKind.MSG_NORMAL))
		if _passes_chat_filter(k):
			_msg_view.append_message(str(entry.get("sender", "")), str(entry.get("body", "")), k)


func _rebuild_room_cards() -> void:
	var gf: Dictionary = GAMETYPE_FILTERS[clampi(_gametype_idx, 0, GAMETYPE_FILTERS.size() - 1)] as Dictionary
	var filter_mode: int = int(gf.get("id", -1))

	_filtered_rooms.clear()
	for idx: int in range(_rooms.size()):
		var r: Dictionary = _rooms[idx].duplicate()
		r["preset_index"] = idx
		if filter_mode != -1 and int(r.get("mode", GameplayEnums.EGameMode.MODE_NORMAL)) != filter_mode:
			continue
		if _waiting_only and bool(r.get("playing", false)):
			continue
		_filtered_rooms.append(r)

	var total_pages: int = maxi(1, ceili(float(_filtered_rooms.size()) / float(ROOMS_PER_PAGE)))
	_room_page = clampi(_room_page, 0, total_pages - 1)
	var start_idx: int = _room_page * ROOMS_PER_PAGE

	for si: int in range(ROOMS_PER_PAGE):
		var has_room: bool = (start_idx + si) < _filtered_rooms.size()
		if si < _slot_btns.size() and _slot_btns[si] != null:
			_slot_btns[si].enable_btn(has_room)
			_slot_btns[si].modulate = Color.WHITE if has_room else Color(0.62, 0.70, 0.82, 0.55)
		if si < _slot_info_btns.size() and _slot_info_btns[si] != null:
			_slot_info_btns[si].visible = has_room

	if _btn_room_left != null:
		_btn_room_left.enable_btn(_room_page > 0)
	if _btn_room_right != null:
		_btn_room_right.enable_btn((_room_page + 1) < total_pages)
	if _room_page_lbl != null:
		_room_page_lbl.text = "%d/%d" % [_room_page + 1, total_pages]
	if _slot_overlay != null:
		_slot_overlay.queue_redraw()


func _rebuild_user_rows() -> void:
	var active_list: Array[Dictionary] = _guild_users if _user_tab == 1 else _all_users
	var total_pages: int = maxi(1, ceili(float(active_list.size()) / float(USERS_PER_PAGE)))
	_user_page = clampi(_user_page, 0, total_pages - 1)
	var start_idx: int = _user_page * USERS_PER_PAGE
	for r_idx: int in range(_user_row_btns.size()):
		var has_u: bool = (start_idx + r_idx) < active_list.size()
		_user_row_btns[r_idx].visible = has_u
	if _btn_user_left != null:
		_btn_user_left.enable_btn(_user_page > 0)
	if _btn_user_right != null:
		_btn_user_right.enable_btn((_user_page + 1) < total_pages)
	if _user_page_lbl != null:
		_user_page_lbl.text = "%d/%d" % [_user_page + 1, total_pages]
	if _user_row_overlay != null:
		_user_row_overlay.queue_redraw()


func _on_user_row_clicked(row_idx: int) -> void:
	var active_list: Array[Dictionary] = _guild_users if _user_tab == 1 else _all_users
	var abs_idx: int = _user_page * USERS_PER_PAGE + row_idx
	if abs_idx < 0 or abs_idx >= active_list.size():
		return
	var u: Dictionary = active_list[abs_idx]
	var uname: String = str(u.get("name", ""))
	if _selected_user_row == row_idx and _chat_edit != null and not uname.is_empty():
		_chat_edit.text = "/w %s " % uname
		_chat_edit.grab_focus()
		_chat_edit.caret_column = _chat_edit.text.length()
	else:
		_selected_user_row = row_idx
	if _user_row_overlay != null:
		_user_row_overlay.queue_redraw()


func _on_room_slot_pressed(slot_idx: int) -> void:
	var abs_idx: int = _room_page * ROOMS_PER_PAGE + slot_idx
	if abs_idx < 0 or abs_idx >= _filtered_rooms.size():
		return
	var r_cap: Dictionary = _filtered_rooms[abs_idx].duplicate()
	join_room_requested.emit(r_cap)


func _on_room_info_pressed(slot_idx: int) -> void:
	var abs_idx: int = _room_page * ROOMS_PER_PAGE + slot_idx
	if abs_idx < 0 or abs_idx >= _filtered_rooms.size() or _room_detail_panel == null:
		return
	var r: Dictionary = _filtered_rooms[abs_idx]
	_room_detail_target = r.duplicate()
	var rid: int = int(r.get("id", abs_idx + 1))
	var rtitle: String = str(r.get("title", "Phòng"))
	var rmode: String = CAOrigUI.get_mode_vn_name(int(r.get("mode", GameplayEnums.EGameMode.MODE_NORMAL)))
	var rmap: String = str(r.get("map", "Patrit01"))
	var rbots: int = int(r.get("bots", 1))
	var cur_p: int = int(r.get("players", 1))
	var max_p: int = int(r.get("max_players", 8))
	var playing: bool = bool(r.get("playing", false))
	var locked: bool = bool(r.get("has_password", false))
	_room_detail_title.text = "THÔNG TIN PHÒNG #%03d" % rid
	_room_detail_body.text = "Tên phòng: %s\nChế độ: %s\nBản đồ: %s\nNgười chơi: %d/%d (Bot: %d)\nTrạng thái: %s%s" % [
		rtitle,
		rmode,
		rmap,
		cur_p,
		max_p,
		rbots,
		"Đang đấu" if playing else "Đang chờ",
		"\nMật khẩu: Có" if locked else "",
	]
	_room_detail_panel.visible = true


func _on_global_bar_action(action_key: String) -> void:
	if _comm_menu_panel != null:
		_comm_menu_panel.visible = false
	match action_key:
		"option":
			feature_dialog_requested.emit("option")
		"back", "exit":
			back_to_server_requested.emit()
		"shop":
			open_shop_stage_requested.emit()
		"market":
			feature_dialog_requested.emit("special_market")
		"myitem":
			feature_dialog_requested.emit("inventory")
		"guide":
			feature_dialog_requested.emit("guide")
		"messenger":
			feature_dialog_requested.emit("social")


class _RoomSlotsOverlay:
	extends Control

	var _owner_view: LobbyStageView = null

	func _init(p_owner: LobbyStageView) -> void:
		_owner_view = p_owner
		position = Vector2.ZERO
		size = Vector2(800.0, 600.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 2

	func _draw() -> void:
		if _owner_view == null:
			return
		var font: Font = ThemeDB.fallback_font
		var start_idx: int = _owner_view._room_page * LobbyStageView.ROOMS_PER_PAGE
		for si: int in range(LobbyStageView.ROOMS_PER_PAGE):
			var abs_idx: int = start_idx + si
			if abs_idx >= _owner_view._filtered_rooms.size():
				continue
			var r: Dictionary = _owner_view._filtered_rooms[abs_idx]
			var spos: Vector2 = LobbyStageView.SLOT_POSITIONS[si] as Vector2
			var mode_id: int = int(r.get("mode", GameplayEnums.EGameMode.MODE_NORMAL))
			var rid: int = int(r.get("id", abs_idx + 1))
			var rtitle: String = str(r.get("title", "Phòng"))
			var map_name: String = str(r.get("map", "Patrit01"))
			var cur_p: int = int(r.get("players", maxi(1, int(r.get("bots", 1)))))
			var max_p: int = int(r.get("max_players", 8))
			var playing: bool = bool(r.get("playing", false))
			var locked: bool = bool(r.get("has_password", false))
			var is_full: bool = cur_p >= max_p
			var is_wait: bool = (not playing) and (not is_full)

			# Mode icon (sub_6AD61F at +10, +10)
			var mode_spr: CAImageResource = _owner_view._spr_mode_norm
			if mode_id == GameplayEnums.EGameMode.MODE_MONSTER or mode_id == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2 or mode_id == GameplayEnums.EGameMode.MODE_RPG:
				mode_spr = _owner_view._spr_mode_battle if _owner_view._spr_mode_battle != null else _owner_view._spr_mode_norm
			elif mode_id != GameplayEnums.EGameMode.MODE_NORMAL:
				mode_spr = _owner_view._spr_mode_gametype if _owner_view._spr_mode_gametype != null else _owner_view._spr_mode_norm
			if mode_spr != null and mode_spr.is_valid():
				var mtex: Texture2D = mode_spr.get_frame_texture(0)
				if mtex != null:
					draw_texture_rect(mtex, Rect2(spos + Vector2(10.0, 10.0), Vector2(40.0, 40.0)), false)
			else:
				draw_rect(Rect2(spos + Vector2(10.0, 10.0), Vector2(40.0, 40.0)), Color(0.14, 0.42, 0.82, 0.90), true)

			# Room Number (sub_6AD473 at +84, +14)
			var num_col: Color = Color(1.0, 0.92, 0.0) if is_wait else Color(0.76, 0.97, 1.0)
			if font != null:
				var num_str: String = "%03d" % rid
				draw_string_outline(font, spos + Vector2(84.0, 26.0), num_str, HORIZONTAL_ALIGNMENT_LEFT, 42.0, 11, 2, Color(0.02, 0.25, 0.54))
				draw_string(font, spos + Vector2(84.0, 26.0), num_str, HORIZONTAL_ALIGNMENT_LEFT, 42.0, 11, num_col)

				# Room Title (sub_6ADB1C at +126, +24)
				var title_col: Color = Color(1.0, 0.92, 0.0) if is_wait else Color(0.76, 0.97, 1.0)
				draw_string_outline(font, spos + Vector2(126.0, 26.0), rtitle, HORIZONTAL_ALIGNMENT_LEFT, 134.0, 11, 2, Color(0.02, 0.25, 0.54))
				draw_string(font, spos + Vector2(126.0, 26.0), rtitle, HORIZONTAL_ALIGNMENT_LEFT, 134.0, 11, title_col)

				# Map Name (sub_6AD61F at +56, +64)
				draw_string_outline(font, spos + Vector2(12.0, 68.0), map_name, HORIZONTAL_ALIGNMENT_LEFT, 70.0, 9, 2, Color(0.03, 0.14, 0.34))
				draw_string(font, spos + Vector2(12.0, 68.0), map_name, HORIZONTAL_ALIGNMENT_LEFT, 70.0, 9, Color(1.0, 0.87, 0.08))

				# Status Badge (sub_6AD889 at +83, +51)
				var st_txt: String = "ĐANG ĐẤU" if playing else ("ĐẦY" if is_full else "ĐANG CHỜ")
				var st_col: Color = Color(1.0, 0.45, 0.35) if playing else (Color(0.85, 0.85, 0.90) if is_full else Color(0.45, 1.0, 0.42))
				draw_string_outline(font, spos + Vector2(84.0, 62.0), st_txt, HORIZONTAL_ALIGNMENT_LEFT, 82.0, 10, 2, Color(0.03, 0.14, 0.34))
				draw_string(font, spos + Vector2(84.0, 62.0), st_txt, HORIZONTAL_ALIGNMENT_LEFT, 82.0, 10, st_col)

				# Password marker (sub_6AD83D at +176, +50)
				if locked:
					draw_string_outline(font, spos + Vector2(174.0, 62.0), "🔒", HORIZONTAL_ALIGNMENT_LEFT, 22.0, 10, 2, Color(0.03, 0.14, 0.34))
					draw_string(font, spos + Vector2(174.0, 62.0), "🔒", HORIZONTAL_ALIGNMENT_LEFT, 22.0, 10, Color(1.0, 0.85, 0.30))

				# Player Count %d/%d (sub_6AD9AF at +206, +56)
				var p_str: String = "%d/%d" % [cur_p, max_p]
				draw_string_outline(font, spos + Vector2(204.0, 62.0), p_str, HORIZONTAL_ALIGNMENT_LEFT, 36.0, 11, 2, Color(0.02, 0.25, 0.54))
				draw_string(font, spos + Vector2(204.0, 62.0), p_str, HORIZONTAL_ALIGNMENT_LEFT, 36.0, 11, num_col)


class _UserListOverlay:
	extends Control

	var _owner_view: LobbyStageView = null

	func _init(p_owner: LobbyStageView) -> void:
		_owner_view = p_owner
		position = Vector2.ZERO
		size = Vector2(800.0, 600.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 2

	func _draw() -> void:
		if _owner_view == null:
			return
		var font: Font = ThemeDB.fallback_font
		if font == null:
			return
		var active_list: Array[Dictionary] = _owner_view._guild_users if _owner_view._user_tab == 1 else _owner_view._all_users
		var start_idx: int = _owner_view._user_page * LobbyStageView.USERS_PER_PAGE
		for r_idx: int in range(LobbyStageView.USERS_PER_PAGE):
			var abs_idx: int = start_idx + r_idx
			if abs_idx >= active_list.size():
				break
			var u: Dictionary = active_list[abs_idx]
			var ry: float = 204.0 + 31.0 * float(r_idx)
			var is_sel: bool = (r_idx == _owner_view._selected_user_row)
			var is_self: bool = bool(u.get("is_self", false))
			if is_sel:
				draw_rect(Rect2(Vector2(22.0, ry), Vector2(162.0, 28.0)), Color(0.24, 0.62, 0.98, 0.35), true)
			var lvl: int = int(u.get("level", 1))
			var uname: String = str(u.get("name", "Player"))
			var ustat: String = str(u.get("status", "Sảnh chờ"))
			var name_col: Color = Color(1.0, 0.94, 0.35) if is_self else Color(0.96, 0.98, 1.0)
			var lv_txt: String = "Lv%d" % lvl
			draw_string_outline(font, Vector2(26.0, ry + 13.0), lv_txt, HORIZONTAL_ALIGNMENT_LEFT, 34.0, 9, 2, Color(0.02, 0.10, 0.28))
			draw_string(font, Vector2(26.0, ry + 13.0), lv_txt, HORIZONTAL_ALIGNMENT_LEFT, 34.0, 9, Color(0.55, 0.95, 1.0))
			draw_string_outline(font, Vector2(60.0, ry + 13.0), uname, HORIZONTAL_ALIGNMENT_LEFT, 120.0, 10, 2, Color(0.02, 0.10, 0.28))
			draw_string(font, Vector2(60.0, ry + 13.0), uname, HORIZONTAL_ALIGNMENT_LEFT, 120.0, 10, name_col)
			draw_string(font, Vector2(60.0, ry + 25.0), ustat, HORIZONTAL_ALIGNMENT_LEFT, 120.0, 8, Color(0.76, 0.88, 0.98, 0.92))
