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
signal select_user_requested(user_name: String)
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
var _ignored_users: Array[String] = []
var _chat_history_all: Array[Dictionary] = []

# Shared Global Navigation Bar (CGlobalButtonDlg, 9 fixed core buttons)
var _global_bar: CACtrlGlobalBar = null
var _channel_type: int = StageEnums.EChannelType.CHANNEL_FREE

# Room Detail Inspector Modal (CRoomDetailInfoDialog)
var _room_detail_backdrop: Control = null
var _room_detail_panel: CAUIPanel = null
var _room_detail_overlay: Control = null
var _room_detail_ok_btn: CACtrlButton = null
var _room_detail_join_btn: CACtrlButton = null
var _spr_room_detail_img: CAImageResource = null
var _room_detail_sim: RoomDetailInfoDialog = RoomDetailInfoDialog.new()
var _room_detail_target: Dictionary = {}
var _room_detail_players: Array[Dictionary] = []
var _room_detail_is_large: bool = false
var _room_detail_elapsed_ms: int = 0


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

	if img_lib != null:
		CAUISkinRegistry.bind_button(_btn_create, img_lib, "lobby_create", "TẠO PHÒNG", Vector2(136.0, 63.0), "gold", true)
		CAUISkinRegistry.bind_button(_btn_quick, img_lib, "lobby_quick", "CHƠI NHANH", Vector2(124.0, 63.0), "green", true)
		CAUISkinRegistry.bind_button(_btn_gametype, img_lib, "lobby_gametype", "Lọc", Vector2(36.0, 38.0), "blue", true)
		_bind_waitroom_button()
		CAUISkinRegistry.bind_button(_btn_practice, img_lib, "lobby_practice", "TẬP LUYỆN", Vector2(99.0, 49.0), "green", true)

		CAUISkinRegistry.bind_button(_btn_user_all, img_lib, "lobby_user_all", "Tất cả", Vector2(62.0, 22.0), "blue", true)
		CAUISkinRegistry.bind_button(_btn_user_guild, img_lib, "lobby_user_guild", "Bang hội", Vector2(62.0, 22.0), "blue", true)
		if _btn_pcroom != null:
			CAUISkinRegistry.bind_button(_btn_pcroom, img_lib, "lobby_pcroom", "LAN", Vector2(34.0, 20.0), "purple", true)
			if not _btn_pcroom.has_orig_sprite:
				_btn_pcroom.add_theme_font_size_override("font_size", 9)
		CAUISkinRegistry.bind_button(_btn_user_left, img_lib, "lobby_left_user", "◀", Vector2(24.0, 20.0), "blue", true)
		CAUISkinRegistry.bind_button(_btn_user_right, img_lib, "lobby_right_user", "▶", Vector2(24.0, 20.0), "blue", true)

		CAUISkinRegistry.bind_button(_btn_room_left, img_lib, "lobby_left", "◀", Vector2(26.0, 24.0), "blue", true)
		CAUISkinRegistry.bind_button(_btn_room_right, img_lib, "lobby_right", "▶", Vector2(26.0, 24.0), "blue", true)

		var tab_skins: Array[String] = ["lobby_chat_tab_l", "lobby_chat_tab_c", "lobby_chat_tab_r"]
		var tab_labels: Array[String] = ["Thông báo", "Toàn bộ", "Bang hội"]
		for ti: int in range(_chat_tab_btns.size()):
			CAUISkinRegistry.bind_button(_chat_tab_btns[ti], img_lib, tab_skins[ti], "", Vector2(184.0, 22.0), "blue", true)
			_chat_tab_btns[ti].tooltip_text = tab_labels[ti]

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
		_spr_room_detail_img = img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds("room_detail_img"))
		_sync_room_detail_skin()

		if _chat_scroll != null:
			_chat_scroll.bind_sprites(img_lib)

	if _global_bar != null:
		_global_bar.bind_assets(img_lib)
		_global_bar.configure_for_stage("lobby")
		_global_bar.set_no_fallback_draw(true)

	if _msg_view != null:
		_msg_view.set_no_fallback_draw(true, 11)
	if _chat_edit != null:
		_chat_edit.no_fallback_draw = true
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
	if _msg_view != null:
		_msg_view.set_no_fallback_draw(true, 11)
	if _chat_edit != null:
		_chat_edit.no_fallback_draw = true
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


func set_ignored_users(users: Array[String]) -> void:
	_ignored_users.clear()
	for u: String in users:
		var clean: String = u.strip_edges()
		if not clean.is_empty():
			_ignored_users.append(clean)
	if _btn_ignore != null:
		_btn_ignore.modulate = Color(1.0, 0.65, 0.65) if (_ignore_chat or not _ignored_users.is_empty()) else Color.WHITE
	_rebuild_chat_log()


func start_whisper_to(target_name: String) -> void:
	var uname: String = target_name.strip_edges()
	if _chat_edit == null or uname.is_empty():
		return
	_chat_edit.text = "/w %s " % uname
	_chat_edit.grab_focus()
	_chat_edit.caret_column = _chat_edit.text.length()


func _is_sender_ignored(sender: String, kind: int) -> bool:
	if kind != CACtrlMsgView.EMsgKind.MSG_NORMAL:
		return false
	if _ignore_chat:
		return true
	var clean: String = sender.strip_edges()
	return not clean.is_empty() and _ignored_users.has(clean)


func append_chat(sender: String, body: String, kind: int = CACtrlMsgView.EMsgKind.MSG_NORMAL) -> void:
	if _is_sender_ignored(sender, kind):
		return
	_chat_history_all.append({"sender": sender, "body": body, "kind": kind})
	if _chat_history_all.size() > 140:
		_chat_history_all.pop_front()
	if _msg_view != null and _passes_chat_filter(kind):
		_msg_view.append_message(sender, body, kind)


func is_room_detail_open() -> bool:
	return _room_detail_backdrop != null and _room_detail_backdrop.visible


func close_room_detail() -> void:
	if _room_detail_backdrop != null:
		_room_detail_backdrop.visible = false


func _build_ui() -> void:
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

	# 6. Global Navigation Bar (y=566) + Middle Empty-Slot Community/Mode Shortcuts
	_build_global_and_community_bar()

	# 7. Room Detail Popup (CRoomDetailInfoDialog)
	_build_room_detail_popup()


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
	_profile_btn.no_fallback_draw = true
	_profile_btn.hover_sound_wave = ""
	_profile_btn.click_sound_wave = "Bt_c_Pop"
	_profile_btn.tooltip_text = "Nhấn để mở Hồ sơ nhân vật"
	var empty_sb := StyleBoxEmpty.new()
	_profile_btn.add_theme_stylebox_override("normal", empty_sb)
	_profile_btn.add_theme_stylebox_override("hover", empty_sb)
	_profile_btn.add_theme_stylebox_override("pressed", empty_sb)
	_profile_btn.add_theme_stylebox_override("focus", empty_sb)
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
	_btn_user_all.no_fallback_draw = true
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
	_btn_user_guild.no_fallback_draw = true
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
	_btn_pcroom = CACtrlButton.new(2106, Vector2(152.0, 176.0))
	_btn_pcroom.no_fallback_draw = true
	_btn_pcroom.click_sound_wave = "Bt_c_Pop"
	_btn_pcroom.tooltip_text = "Phòng máy / Mạng LAN (UDP :27015)"
	_btn_pcroom.bind_sprite(null, [], Vector2(152.0, 176.0), "LAN", Vector2(34.0, 20.0), "purple", true)
	_btn_pcroom.add_theme_font_size_override("font_size", 9)
	_btn_pcroom.pressed.connect(func() -> void: open_lan_requested.emit())
	add_child(_btn_pcroom)

	for r_idx: int in range(USERS_PER_PAGE):
		var ry: float = 204.0 + 31.0 * float(r_idx)
		var rbtn := CACtrlButton.new(2720 + r_idx, Vector2(22.0, ry))
		rbtn.size = Vector2(162.0, 28.0)
		rbtn.flat = true
		rbtn.no_fallback_draw = true
		rbtn.hover_sound_wave = "Bt_r_List"
		rbtn.click_sound_wave = "Bt_c_Pop"
		var row_empty := StyleBoxEmpty.new()
		rbtn.add_theme_stylebox_override("normal", row_empty)
		rbtn.add_theme_stylebox_override("hover", row_empty)
		rbtn.add_theme_stylebox_override("pressed", row_empty)
		rbtn.add_theme_stylebox_override("focus", row_empty)
		var row_cap: int = r_idx
		rbtn.pressed.connect(func() -> void: _on_user_row_clicked(row_cap))
		rbtn.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton:
				var mb: InputEventMouseButton = ev as InputEventMouseButton
				if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
					_selected_user_row = row_cap
					if _user_row_overlay != null:
						_user_row_overlay.queue_redraw()
					var active_list: Array[Dictionary] = _guild_users if _user_tab == 1 else _all_users
					var abs_idx: int = _user_page * USERS_PER_PAGE + row_cap
					if abs_idx >= 0 and abs_idx < active_list.size():
						var uname: String = str(active_list[abs_idx].get("name", ""))
						if not uname.is_empty():
							if AppContext.active_instance != null:
								AppContext.active_instance.emit_ui_sound("Bt_c_Pop")
							select_user_requested.emit(uname)
					rbtn.accept_event()
		)
		add_child(rbtn)
		_user_row_btns.append(rbtn)

	_user_row_overlay = _UserListOverlay.new(self)
	add_child(_user_row_overlay)

	# Bottom user pagination arrows (LB_Bt_Left02 / LB_Bt_Right02)
	_btn_user_left = CACtrlButton.new(2050, Vector2(44.0, 526.0))
	_btn_user_left.no_fallback_draw = true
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
	_btn_user_right.no_fallback_draw = true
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
	_btn_create.no_fallback_draw = true
	_btn_create.click_sound_wave = "Bt_c_Pop"
	_btn_create.tooltip_text = "Tạo phòng mới"
	_btn_create.bind_sprite(null, [], Vector2(218.0, 48.0), "TẠO PHÒNG", Vector2(136.0, 63.0), "gold", true)
	_btn_create.pressed.connect(func() -> void: create_room_requested.emit())
	add_child(_btn_create)

	# Quick Join (201+158, 41+7) = (359, 48)
	_btn_quick = CACtrlButton.new(2012, Vector2(359.0, 48.0))
	_btn_quick.no_fallback_draw = true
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
	_btn_gametype.no_fallback_draw = true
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
	_btn_waitroom.no_fallback_draw = true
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
	_btn_practice.no_fallback_draw = true
	_btn_practice.click_sound_wave = "Bt_c_Pop"
	_btn_practice.tooltip_text = "Chế độ Tập luyện một mình"
	_btn_practice.bind_sprite(null, [], Vector2(675.0, 57.0), "TẬP LUYỆN", Vector2(99.0, 49.0), "green", true)
	_btn_practice.pressed.connect(func() -> void: practice_requested.emit())
	add_child(_btn_practice)

	# 6 CGameSessionSlot Buttons (2 cols x 3 rows) + RoomInfo Buttons (2600+i)
	for si: int in range(ROOMS_PER_PAGE):
		var spos: Vector2 = SLOT_POSITIONS[si] as Vector2
		var sbtn := CACtrlButton.new(2500 + si, spos)
		sbtn.no_fallback_draw = true
		sbtn.hover_sound_wave = "Bt_r_List"
		sbtn.click_sound_wave = "Bt_c_GameStart"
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
		ibtn.no_fallback_draw = true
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
	_btn_room_left.no_fallback_draw = true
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
	_btn_room_right.no_fallback_draw = true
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
		tbtn.no_fallback_draw = true
		tbtn.click_sound_wave = "Bt_c_Pop"
		tbtn.tooltip_text = tab_titles[ti]
		tbtn.bind_sprite(null, [], Vector2(tx, 405.0), "", Vector2(184.0, 22.0), "blue", true)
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

	# Message View (218, 432, 516, 86) matching sub_684EAE rect shrunk by 18px tabs
	_msg_view = CACtrlMsgView.new(24000, Vector2(516.0, 86.0))
	_msg_view.position = Vector2(218.0, 432.0)
	_msg_view.set_no_fallback_draw(true, 11)
	add_child(_msg_view)

	# ScrollBar (747, 429, 19, 88)
	_chat_scroll = CACtrlScrollBar.new(24002, CACtrlScrollBar.EOrientation.VERTICAL, Vector2(19.0, 88.0))
	_chat_scroll.position = Vector2(747.0, 429.0)
	_chat_scroll.set_no_fallback_draw(true)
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

	# Ignore (217, 527) -> CChatIgnoreDlg (sub_522921 -> sub_6164EF)
	_btn_ignore = CACtrlButton.new(24010, Vector2(217.0, 527.0))
	_btn_ignore.no_fallback_draw = true
	_btn_ignore.click_sound_wave = "Bt_c_Pop"
	_btn_ignore.tooltip_text = "Mở danh sách chặn chat"
	_btn_ignore.bind_sprite(null, [], Vector2(217.0, 527.0), "Chặn", Vector2(46.0, 20.0), "blue", true)
	_btn_ignore.pressed.connect(func() -> void:
		feature_dialog_requested.emit("chat_ignore")
	)
	add_child(_btn_ignore)

	# Chat Input (365, 532, 347, 12) matching sub_6B3758
	_chat_edit = CACtrlChatEdit.new(24001, 96)
	_chat_edit.no_fallback_draw = true
	_chat_edit.set_orig_rect(365.0, 531.0, 347.0, 14.0)
	_chat_edit.apply_orig_style(false, 10)
	_chat_edit.chat_submitted.connect(func(ch: int, target: String, msg: String) -> void:
		if AppContext.active_instance != null:
			AppContext.active_instance.emit_ui_sound("Bt_c_Pop")
		lobby_chat_sent.emit(ch, target, msg)
	)
	add_child(_chat_edit)

	# Speaker / Megaphone (720, 524)
	_btn_speaker = CACtrlButton.new(24011, Vector2(720.0, 524.0))
	_btn_speaker.no_fallback_draw = true
	_btn_speaker.click_sound_wave = ""
	_btn_speaker.tooltip_text = "Gửi loa phát thanh kênh"
	_btn_speaker.bind_sprite(null, [], Vector2(720.0, 524.0), "Loa", Vector2(42.0, 24.0), "gold", true)
	_btn_speaker.pressed.connect(func() -> void:
		if _chat_edit != null and not _chat_edit.text.strip_edges().is_empty():
			var msg: String = _chat_edit.text.strip_edges()
			_chat_edit.text = ""
			if AppContext.active_instance != null:
				AppContext.active_instance.emit_ui_sound("Bt_c_Success")
			lobby_chat_sent.emit(CACtrlChatEdit.EChatChannel.CHAN_ALL, "", "[Loa] " + msg)
		else:
			if AppContext.active_instance != null:
				AppContext.active_instance.emit_ui_sound("Bt_c_Cancle")
			append_chat("Hệ thống", "Nhập nội dung vào ô chat rồi nhấn nút Loa để phát kênh.", CACtrlMsgView.EMsgKind.MSG_SYSTEM)
	)
	add_child(_btn_speaker)


func _build_global_and_community_bar() -> void:
	_global_bar = CACtrlGlobalBar.new("lobby")
	_global_bar.set_no_fallback_draw(true)
	_global_bar.action_triggered.connect(_on_global_bar_action)
	add_child(_global_bar)


func _build_room_detail_popup() -> void:
	# CRoomDetailInfoDialog (sub_61F588 / sub_61F6B8 / sub_61FAA2)
	_room_detail_backdrop = Control.new()
	_room_detail_backdrop.position = Vector2.ZERO
	_room_detail_backdrop.size = Vector2(800.0, 600.0)
	_room_detail_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_room_detail_backdrop.visible = false
	_room_detail_backdrop.z_index = 30
	add_child(_room_detail_backdrop)

	_room_detail_panel = CAUIPanel.new(2680, Vector2(242.0, 110.0), Vector2(316.0, 380.0))
	_room_detail_panel.draw_fallback_frame = false
	_room_detail_backdrop.add_child(_room_detail_panel)

	_room_detail_overlay = _RoomDetailOverlay.new(self)
	_room_detail_panel.add_child(_room_detail_overlay)

	_room_detail_join_btn = CACtrlButton.new(2692, Vector2(18.0, 340.0))
	_room_detail_join_btn.no_fallback_draw = true
	_room_detail_join_btn.click_sound_wave = "Bt_c_GameStart"
	_room_detail_join_btn.bind_sprite(null, [], Vector2(18.0, 340.0), "Vào phòng", Vector2(76.0, 26.0), "gold", true)
	_room_detail_join_btn.pressed.connect(func() -> void:
		_room_detail_backdrop.visible = false
		if not _room_detail_target.is_empty():
			join_room_requested.emit(_room_detail_target)
	)
	_room_detail_panel.add_child(_room_detail_join_btn)

	# C Etc/BtOk button id=101 at (101, 340) normal / (101, 452) large (sub_61FAA2)
	_room_detail_ok_btn = CACtrlButton.new(2693, Vector2(101.0, 340.0))
	_room_detail_ok_btn.no_fallback_draw = true
	_room_detail_ok_btn.click_sound_wave = "Bt_c_Pop"
	_room_detail_ok_btn.bind_sprite(null, [], Vector2(101.0, 340.0), "ĐỒNG Ý", Vector2(114.0, 26.0), "blue", true)
	_room_detail_ok_btn.pressed.connect(func() -> void: _room_detail_backdrop.visible = false)
	_room_detail_panel.add_child(_room_detail_ok_btn)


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
				"char_id": ctx.selected_character_id_p2,
				"status": "2P chung máy",
				"is_self": true,
			})
		for f_raw: String in ctx.active_friends:
			var fname: String = f_raw.strip_edges()
			if not fname.is_empty():
				out_all.append({"name": fname, "level": 1, "char_id": 0, "status": "Trực tuyến"})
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
		var sender: String = str(entry.get("sender", ""))
		var k: int = int(entry.get("kind", CACtrlMsgView.EMsgKind.MSG_NORMAL))
		if _passes_chat_filter(k) and not _is_sender_ignored(sender, k):
			_msg_view.append_message(sender, str(entry.get("body", "")), k)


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
	if _selected_user_row == row_idx and not uname.is_empty():
		select_user_requested.emit(uname)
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


func _sync_room_detail_skin() -> void:
	if _room_detail_panel == null:
		return
	var skin_key: String = "room_detail_large" if _room_detail_is_large else "room_detail_normal"
	var dlg_sz: Vector2 = Vector2(316.0, 492.0) if _room_detail_is_large else Vector2(316.0, 380.0)
	var has_bg: bool = false
	if img_lib != null:
		has_bg = _room_detail_panel.apply_dialog_bg_skin(img_lib, skin_key)
		if has_bg and _room_detail_panel.bg_image != null:
			var bsz: Vector2 = _room_detail_panel.bg_image.get_frame_size(0)
			if bsz.x > 0.0 and bsz.y > 0.0:
				dlg_sz = bsz
		if _room_detail_ok_btn != null:
			CAUISkinRegistry.bind_button(_room_detail_ok_btn, img_lib, "common_ok", "ĐỒNG Ý", Vector2(114.0, 26.0), "blue", true)
		if _room_detail_join_btn != null:
			CAUISkinRegistry.bind_button(_room_detail_join_btn, img_lib, "lobby_quick", "Vào phòng", Vector2(76.0, 26.0), "gold", true)
	_room_detail_panel.size = dlg_sz
	_room_detail_panel.position = Vector2(roundf((800.0 - dlg_sz.x) * 0.5), roundf((600.0 - dlg_sz.y) * 0.5))
	var ok_y: float = 452.0 if _room_detail_is_large else 340.0
	if ok_y + 28.0 > dlg_sz.y:
		ok_y = maxf(20.0, dlg_sz.y - 36.0)
	if _room_detail_ok_btn != null:
		_room_detail_ok_btn.position = Vector2(101.0, ok_y)
	if _room_detail_join_btn != null:
		_room_detail_join_btn.position = Vector2(18.0, ok_y)
	if _room_detail_overlay != null:
		_room_detail_overlay.size = dlg_sz
		_room_detail_overlay.queue_redraw()


func _on_room_info_pressed(slot_idx: int) -> void:
	var abs_idx: int = _room_page * ROOMS_PER_PAGE + slot_idx
	if abs_idx < 0 or abs_idx >= _filtered_rooms.size() or _room_detail_backdrop == null:
		return
	var r: Dictionary = _filtered_rooms[abs_idx]
	_room_detail_target = r.duplicate()
	var rid: int = int(r.get("id", abs_idx + 1))
	var rtitle: String = str(r.get("title", "Phòng"))
	var rmode: int = int(r.get("mode", GameplayEnums.EGameMode.MODE_NORMAL))
	var rmap: String = str(r.get("map", "Patrit01"))
	var cur_p: int = int(r.get("players", 1))
	var max_p: int = int(r.get("max_players", 8))
	var playing: bool = bool(r.get("playing", false))
	_room_detail_is_large = max_p > 8
	_room_detail_elapsed_ms = int(r.get("elapsed_ms", 65000 if playing else 0))

	_room_detail_players.clear()
	var pnames: Array = []
	var raw_p: Variant = r.get("player_names", [])
	if raw_p is Array:
		pnames = raw_p as Array
	for pi: int in range(mini(cur_p, max_p)):
		var pname: String = str(pnames[pi]) if pi < pnames.size() else ("Chủ phòng" if pi == 0 else "Người chơi %d" % (pi + 1))
		_room_detail_players.append({
			"name": pname,
			"level": 1 + ((rid + pi) % 20),
			"team": pi % 2,
			"status": 2 if playing else (0 if pi == 0 else 1),
			"is_host": pi == 0,
		})

	var sim_names: Array[String] = []
	for pd: Dictionary in _room_detail_players:
		sim_names.append(str(pd.get("name", "")))
	_room_detail_sim.inspect_room({
		"id": rid,
		"title": rtitle,
		"map_name": rmap,
		"game_mode": rmode,
		"player_names": sim_names,
	})
	_sync_room_detail_skin()
	_room_detail_backdrop.visible = true


func _on_global_bar_action(action_key: String) -> void:
	match action_key:
		"toggle_ui":
			open_square_requested.emit()
		"option":
			feature_dialog_requested.emit("option")
		"back", "exit":
			back_to_server_requested.emit()
		"shop":
			open_shop_stage_requested.emit()
		"market":
			feature_dialog_requested.emit("special_market")
		"quest":
			feature_dialog_requested.emit("quest")
		"profile":
			feature_dialog_requested.emit("profile")
		"guild":
			feature_dialog_requested.emit("guild")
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
			elif font != null:
				var mshort: String = CAOrigUI.get_mode_vn_name(mode_id).substr(0, 6)
				draw_string_outline(font, spos + Vector2(10.0, 34.0), mshort, HORIZONTAL_ALIGNMENT_CENTER, 40.0, 9, 2, Color(0.02, 0.14, 0.34))
				draw_string(font, spos + Vector2(10.0, 34.0), mshort, HORIZONTAL_ALIGNMENT_CENTER, 40.0, 9, Color(0.85, 0.96, 1.0))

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

			# Password marker (sub_6AD83D at +176, +50 -> Lobby/LB_Img frame 0)
			if locked:
				var drew_lock_spr: bool = false
				if _owner_view._spr_lb_img != null and _owner_view._spr_lb_img.is_valid():
					var ltex: Texture2D = _owner_view._spr_lb_img.get_frame_texture(0)
					if ltex != null:
						draw_texture_rect(ltex, Rect2(spos + Vector2(176.0, 50.0), ltex.get_size()), false)
						drew_lock_spr = true
				if not drew_lock_spr and font != null:
					draw_string_outline(font, spos + Vector2(168.0, 62.0), "KHÓA", HORIZONTAL_ALIGNMENT_LEFT, 32.0, 9, 2, Color(0.03, 0.14, 0.34))
					draw_string(font, spos + Vector2(168.0, 62.0), "KHÓA", HORIZONTAL_ALIGNMENT_LEFT, 32.0, 9, Color(1.0, 0.85, 0.30))

			if font != null:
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
			var lvl: int = int(u.get("level", 1))
			var uname: String = str(u.get("name", "Player"))
			var ustat: String = str(u.get("status", "Sảnh chờ"))
			var name_col: Color = Color(1.0, 0.86, 0.22) if is_sel else (Color(1.0, 0.94, 0.35) if is_self else Color(0.96, 0.98, 1.0))
			if is_sel:
				draw_string_outline(font, Vector2(15.0, ry + 13.0), ">", HORIZONTAL_ALIGNMENT_LEFT, 12.0, 10, 2, Color(0.02, 0.10, 0.28))
				draw_string(font, Vector2(15.0, ry + 13.0), ">", HORIZONTAL_ALIGNMENT_LEFT, 12.0, 10, Color(1.0, 0.86, 0.22))
			var lv_txt: String = "Lv%d" % lvl
			draw_string_outline(font, Vector2(26.0, ry + 13.0), lv_txt, HORIZONTAL_ALIGNMENT_LEFT, 34.0, 9, 2, Color(0.02, 0.10, 0.28))
			draw_string(font, Vector2(26.0, ry + 13.0), lv_txt, HORIZONTAL_ALIGNMENT_LEFT, 34.0, 9, Color(0.55, 0.95, 1.0))
			draw_string_outline(font, Vector2(60.0, ry + 13.0), uname, HORIZONTAL_ALIGNMENT_LEFT, 120.0, 10, 2, Color(0.02, 0.10, 0.28))
			draw_string(font, Vector2(60.0, ry + 13.0), uname, HORIZONTAL_ALIGNMENT_LEFT, 120.0, 10, name_col)
			draw_string(font, Vector2(60.0, ry + 25.0), ustat, HORIZONTAL_ALIGNMENT_LEFT, 120.0, 8, Color(0.76, 0.88, 0.98, 0.92))


class _RoomDetailOverlay:
	extends Control

	var _owner_view: LobbyStageView = null

	func _init(p_owner: LobbyStageView) -> void:
		_owner_view = p_owner
		position = Vector2.ZERO
		size = Vector2(316.0, 380.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 2

	func _draw() -> void:
		if _owner_view == null:
			return
		var font: Font = ThemeDB.fallback_font
		if font == null:
			return
		var r: Dictionary = _owner_view._room_detail_target
		var rid: int = int(r.get("id", 1))
		var rtitle: String = str(r.get("title", "Phòng"))
		var rmode: String = CAOrigUI.get_mode_vn_name(int(r.get("mode", GameplayEnums.EGameMode.MODE_NORMAL)))
		var rmap: String = str(r.get("map", "Patrit01"))
		var playing: bool = bool(r.get("playing", false))

		var col_hdr := Color(119.0 / 255.0, 236.0 / 255.0, 1.0)
		var col_out := Color(0.0, 86.0 / 255.0, 161.0 / 255.0)
		var col_row_out := Color(0.0, 105.0 / 255.0, 189.0 / 255.0)

		var has_bg: bool = (_owner_view._room_detail_panel != null and _owner_view._room_detail_panel.bg_image != null and _owner_view._room_detail_panel.bg_image.is_valid())
		if not has_bg:
			var dlg_title: String = "THÔNG TIN PHÒNG #%03d" % rid
			draw_string_outline(font, Vector2(16.0, 28.0), dlg_title, HORIZONTAL_ALIGNMENT_CENTER, size.x - 32.0, 13, 3, col_out)
			draw_string(font, Vector2(16.0, 28.0), dlg_title, HORIZONTAL_ALIGNMENT_CENTER, size.x - 32.0, 13, Color(1.0, 0.94, 0.45))

		# Header left centered around x=112, y=76; Header right centered around x=240, y=76 (sub_61F6B8)
		var left_hdr: String = "#%03d %s" % [rid, rtitle]
		var right_hdr: String = "%s | %s" % [rmode, rmap]
		draw_string_outline(font, Vector2(22.0, 88.0), left_hdr, HORIZONTAL_ALIGNMENT_CENTER, 180.0, 11, 2, col_out)
		draw_string(font, Vector2(22.0, 88.0), left_hdr, HORIZONTAL_ALIGNMENT_CENTER, 180.0, 11, col_hdr)
		draw_string_outline(font, Vector2(180.0, 88.0), right_hdr, HORIZONTAL_ALIGNMENT_CENTER, 120.0, 10, 2, col_out)
		draw_string(font, Vector2(180.0, 88.0), right_hdr, HORIZONTAL_ALIGNMENT_CENTER, 120.0, 10, col_hdr)

		# Elapsed timer (mm:ss) at (209, 40) and (241, 40) (sub_61F6B8)
		var total_sec: int = maxi(0, _owner_view._room_detail_elapsed_ms / 1000)
		var mins: int = clampi(total_sec / 60, 0, 59)
		var secs: int = clampi(total_sec % 60, 0, 59)
		var spr_img: CAImageResource = _owner_view._spr_room_detail_img
		var drew_timer_spr: bool = false
		if spr_img != null and spr_img.is_valid() and spr_img.get_frame_count() >= 16:
			var digits: Array[int] = [mins / 10, mins % 10, secs / 10, secs % 10]
			var dxs: Array[float] = [209.0, 223.0, 241.0, 255.0]
			var all_ok: bool = true
			for di: int in range(4):
				var dtex: Texture2D = spr_img.get_frame_texture(6 + digits[di])
				if dtex == null:
					all_ok = false
					break
				draw_texture_rect(dtex, Rect2(Vector2(dxs[di], 40.0), dtex.get_size()), false)
			drew_timer_spr = all_ok
		if not drew_timer_spr:
			var t_str: String = "%02d:%02d" % [mins, secs]
			draw_string_outline(font, Vector2(209.0, 54.0), t_str, HORIZONTAL_ALIGNMENT_LEFT, 72.0, 12, 2, col_out)
			draw_string(font, Vector2(209.0, 54.0), t_str, HORIZONTAL_ALIGNMENT_LEFT, 72.0, 12, Color(1.0, 0.96, 0.65))

		# Player rows y = 102 + 28 * i (sub_61F6B8)
		for i: int in range(_owner_view._room_detail_players.size()):
			var pd: Dictionary = _owner_view._room_detail_players[i]
			var ry: float = 102.0 + 28.0 * float(i)
			var pname: String = str(pd.get("name", "Player"))
			var lvl: int = int(pd.get("level", 1))
			var team_f: int = 1 if int(pd.get("team", 0)) != 0 else 0
			var st_i: int = int(pd.get("status", 2 if playing else 0))
			var is_host: bool = bool(pd.get("is_host", false))

			var drew_slot_spr: bool = false
			if spr_img != null and spr_img.is_valid():
				var stex: Texture2D = spr_img.get_frame_texture(team_f)
				if stex != null:
					draw_texture_rect(stex, Rect2(Vector2(33.0, ry), stex.get_size()), false)
					drew_slot_spr = true
			if not drew_slot_spr:
				var slot_tag: String = "Đ%d" % (team_f + 1)
				draw_string_outline(font, Vector2(26.0, ry + 15.0), slot_tag, HORIZONTAL_ALIGNMENT_LEFT, 24.0, 9, 2, col_row_out)
				draw_string(font, Vector2(26.0, ry + 15.0), slot_tag, HORIZONTAL_ALIGNMENT_LEFT, 24.0, 9, col_hdr)

			var lv_txt: String = "L%d" % lvl
			draw_string_outline(font, Vector2(50.0, ry + 15.0), lv_txt, HORIZONTAL_ALIGNMENT_LEFT, 22.0, 9, 2, col_row_out)
			draw_string(font, Vector2(50.0, ry + 15.0), lv_txt, HORIZONTAL_ALIGNMENT_LEFT, 22.0, 9, Color(0.65, 0.96, 1.0))

			var p_col: Color = Color(1.0, 0.92, 0.25) if is_host else Color(0.96, 0.98, 1.0)
			draw_string_outline(font, Vector2(73.0, ry + 15.0), pname, HORIZONTAL_ALIGNMENT_LEFT, 148.0, 10, 2, col_row_out)
			draw_string(font, Vector2(73.0, ry + 15.0), pname, HORIZONTAL_ALIGNMENT_LEFT, 148.0, 10, p_col)

			var st_frame: int = 2 if st_i == 0 else (3 if st_i == 1 else 5)
			var drew_st_spr: bool = false
			if spr_img != null and spr_img.is_valid() and st_frame < spr_img.get_frame_count():
				var st_tex: Texture2D = spr_img.get_frame_texture(st_frame)
				if st_tex != null:
					draw_texture_rect(st_tex, Rect2(Vector2(227.0, ry - 1.0), st_tex.get_size()), false)
					drew_st_spr = true
			if not drew_st_spr:
				var st_str: String = "Chờ" if st_i == 0 else ("Sẵn sàng" if st_i == 1 else "Đang đấu")
				var st_col: Color = Color(1.0, 0.85, 0.35) if st_i == 0 else (Color(0.45, 1.0, 0.45) if st_i == 1 else Color(1.0, 0.48, 0.40))
				draw_string_outline(font, Vector2(227.0, ry + 15.0), st_str, HORIZONTAL_ALIGNMENT_LEFT, 74.0, 10, 2, col_row_out)
				draw_string(font, Vector2(227.0, ry + 15.0), st_str, HORIZONTAL_ALIGNMENT_LEFT, 74.0, 10, st_col)
