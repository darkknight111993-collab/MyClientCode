# @orig_class: CLobbyStage, CLobbyStageWithSquareUI, CLobbyTopWnd, CLobbyRoomUIWnd, CGameSessionSlot, CUserListUIWnd, CLobbyStrategy, CNormalLobbyStrategy, CLadderLobbyStrategy, CRPGLobbyStrategy, CMissionLobbyStrategy, CStageClearLobbyStrategy, CWinningLobbyStrategy, CHiddenCatchLobbyStrategy, CExchangeLobbyStrategy, CSpecialTournamentLobbyStrategy
# @port_phase: P3_3_LOBBY_PREPARE
class_name LobbyStageView
extends CAStageBaseView

# Authentic 800x600 Crazy Arcade Lobby Screen mirroring CLobbyStage + CLobbyRoomUIWnd
# + CGameSessionSlot + CUserListUIWnd + CCtrlMsgView + CGlobalUI.
# Layout & coordinates verified against ca_part1.c:
# - sub_6B3758 (CLobbyStage::Init), sub_6AECD3 (CLobbyStage::Render), sub_6B3623 (PCRoom btn 2106)
# - sub_5144DC / sub_5140A8 / sub_51238F / sub_514ED9 / sub_512DEF / sub_5130D4 (CUserListUIWnd)
# - sub_4D2F74 / sub_4CCB1F / sub_4D0618 / sub_4C8DE1 / sub_4C8F8F / sub_4CE886 (CLobbyRoomUIWnd)
# - sub_6B75D3 / sub_6AD29D..sub_6ADB1C (CGameSessionSlot)
# - sub_684EAE (Chat area), sub_61F588 / sub_61F6B8 / sub_61FAA2 (CRoomDetailInfoDialog)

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
signal exit_game_requested
signal lobby_chat_sent(channel: int, target: String, msg: String)

const ROOMS_PER_PAGE: int = 6
const USERS_PER_PAGE: int = 11 # CUserListUIWnd sub_514ED9: v59 = 11

# CUserListUIWnd origin (sub_6B3758: v25 = 21, v26 = 175)
const USERLIST_ORIGIN: Vector2 = Vector2(21.0, 175.0)
const USERLIST_TAB_Y: float = 228.0
const USERLIST_ROW_START_Y: float = 255.0
const USERLIST_ROW_STEP_Y: float = 23.0
const USERLIST_ROW_HEIGHT: float = 22.0 # sub_5130D4: v104 = 22

# CLobbyRoomUIWnd origin (sub_6B3758: v50[2] = 201, v50[3] = 41)
const ROOM_WND_ORIGIN: Vector2 = Vector2(201.0, 41.0)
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
	{"id": -1, "c_mode": 0},
	{"id": GameplayEnums.EGameMode.MODE_NORMAL, "c_mode": 0},
	{"id": GameplayEnums.EGameMode.MODE_CAPTAIN, "c_mode": 12},
	{"id": GameplayEnums.EGameMode.MODE_ZOMBIE, "c_mode": 18},
	{"id": GameplayEnums.EGameMode.MODE_MONSTER, "c_mode": 10},
	{"id": GameplayEnums.EGameMode.MODE_LADDER, "c_mode": 13},
]

# Top Notice Marquee (sub_67BE81 at 220, 8, 542, 12)
var _notice_lbl: Label = null
var _notice_full_text: String = ""
var _notice_scroll_acc: float = 0.0

# Left Channel Name (sub_6AECD3: centered around x=101, y=151; NO fabricated avatar/profile card)
var _channel_lbl: Label = null

# Left CUserListUIWnd (origin 21, 175: own account bar + All/Guild tabs + 11 rows + Left/Right arrows)
var _own_account_btn: CACtrlButton = null
var _own_account_slot: int = 0 # 0 = P1, 1 = P2 (sub_5140A8: this[1284])
var _own_account_info: Dictionary = {}
var _btn_user_all: CACtrlButton = null
var _btn_user_guild: CACtrlButton = null
var _btn_pcroom: CACtrlButton = null # sub_6B3623 id=2106 at (152, 176), hidden unless PC-room quest active
var _user_tab: int = 0 # 0=All, 1=Guild (sub_5144DC: this[1232])
var _user_page: int = 0
var _selected_user_row: int = -1 # 0..10 = user row, 11 = own account row (sub_512DEF: v7 == 11)
var _all_users: Array[Dictionary] = []
var _guild_users: Array[Dictionary] = []
var _user_row_btns: Array[Button] = []
var _user_row_overlay: Control = null
var _btn_user_left: CACtrlButton = null
var _btn_user_right: CACtrlButton = null

# Right/Center CLobbyRoomUIWnd (origin 201, 41)
var _btn_create: CACtrlButton = null
var _btn_quick: CACtrlButton = null
var _btn_gametype: CACtrlButton = null
var _btn_waitroom: CACtrlButton = null
var _btn_practice: CACtrlButton = null
var _gametype_idx: int = 0
var _waiting_only: bool = false

var _rooms: Array[Dictionary] = []
var _filtered_rooms: Array[Dictionary] = []
var _room_page: int = 0
var _lobby_room_wnd: LobbyRoomUIWnd = null
var _session_slots: Array[GameSessionSlot] = []
var _slot_btns: Array[CACtrlButton] = []
var _slot_info_btns: Array[CACtrlButton] = []
var _slot_overlay: Control = null
var _btn_room_left: CACtrlButton = null
var _btn_room_right: CACtrlButton = null

# Cached C sprites (ca_part1.c: sub_5144DC, sub_6AD2EF, sub_4D2F74)
var _spr_lb_img: CAImageResource = null       # Lobby/LB_Img
var _spr_exp_img: CAImageResource = null      # Etc/ExpImg (sub_5144DC: this[1289])
var _spr_level_icons: CAImageResource = null  # Etc/LevelIcons (sub_905AD2 / LevelIconDrawer)
var _spr_room_num: CAImageResource = null     # Etc/Room_Num (sub_6AD2EF: this[5])
var _spr_quick_mode_bg: CAImageResource = null # CLobbyRoomUIWnd this+285424 (sub_4C8F8F at +282, +7)
var _theme_preview_cache: Dictionary = {}     # map_name -> CAImageResource (Theme/<Key> frame 2)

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
	_lobby_room_wnd = LobbyRoomUIWnd.new()
	_lobby_room_wnd.rooms_per_page = ROOMS_PER_PAGE
	_session_slots.clear()
	for si: int in range(ROOMS_PER_PAGE):
		_session_slots.append(GameSessionSlot.new(si))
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
		CAUISkinRegistry.bind_button(_btn_gametype, img_lib, "lobby_gametype", "", Vector2(36.0, 38.0), "blue", true)
		_bind_waitroom_button()
		CAUISkinRegistry.bind_button(_btn_practice, img_lib, "lobby_practice", "TẬP LUYỆN", Vector2(99.0, 49.0), "green", true)

		# CUserListUIWnd tabs (sub_5144DC: 2700 Lobby/LB_Bt_All, 2701 Lobby/LB_Bt_Guild, flags |= 0x40 radio tab)
		_bind_user_tab_button(_btn_user_all, "lobby_user_all", "Tất cả")
		_bind_user_tab_button(_btn_user_guild, "lobby_user_guild", "Bang hội")
		if _btn_pcroom != null:
			CAUISkinRegistry.bind_button(_btn_pcroom, img_lib, "lobby_pcroom", "", Vector2(34.0, 20.0), "blue", true)
		CAUISkinRegistry.bind_button(_btn_user_left, img_lib, "lobby_left_user", "", Vector2(24.0, 20.0), "blue", true)
		CAUISkinRegistry.bind_button(_btn_user_right, img_lib, "lobby_right_user", "", Vector2(24.0, 20.0), "blue", true)

		CAUISkinRegistry.bind_button(_btn_room_left, img_lib, "lobby_left", "", Vector2(26.0, 24.0), "blue", true)
		CAUISkinRegistry.bind_button(_btn_room_right, img_lib, "lobby_right", "", Vector2(26.0, 24.0), "blue", true)

		var tab_skins: Array[String] = ["lobby_chat_tab_l", "lobby_chat_tab_c", "lobby_chat_tab_r"]
		var tab_labels: Array[String] = ["Thông báo", "Toàn bộ", "Bang hội"]
		for ti: int in range(_chat_tab_btns.size()):
			CAUISkinRegistry.bind_button(_chat_tab_btns[ti], img_lib, tab_skins[ti], "", Vector2(184.0, 22.0), "blue", true)
			_chat_tab_btns[ti].tooltip_text = tab_labels[ti]

		CAUISkinRegistry.bind_button(_btn_ignore, img_lib, "lobby_ignore", "", Vector2(46.0, 20.0), "blue", true)
		CAUISkinRegistry.bind_button(_btn_speaker, img_lib, "lobby_speaker", "", Vector2(42.0, 24.0), "gold", true)

		for si: int in range(_slot_btns.size()):
			CAUISkinRegistry.bind_button(_slot_btns[si], img_lib, "lobby_session_slot", "", SLOT_FALLBACK_SIZE, "blue", true)
			CAUISkinRegistry.bind_button(_slot_info_btns[si], img_lib, "lobby_room_info", "", Vector2(24.0, 22.0), "blue", true)

		_spr_lb_img = img_lib.load_sprite_candidates(["Lobby/LB_Img"])
		_spr_exp_img = img_lib.load_sprite_candidates(["Etc/ExpImg"])
		_spr_level_icons = img_lib.load_sprite_candidates([LevelIconDrawer.get_sprite_key()])
		_spr_room_num = img_lib.load_sprite_candidates(["Etc/Room_Num"])
		_spr_quick_mode_bg = img_lib.load_sprite_candidates(["Lobby/LB_Bt_T_QuickJoin_Mode", "Lobby/LB_Bt_T_QuickJoinMode"])
		_spr_room_detail_img = img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds("room_detail_img"))
		_theme_preview_cache.clear()
		_sync_room_detail_skin()

		if _chat_scroll != null:
			_chat_scroll.bind_sprites(img_lib)

	if _global_bar != null:
		_global_bar.set_no_fallback_draw(true)
		_global_bar.bind_assets(img_lib)
		if ctx != null:
			_global_bar.set_two_player_mode(ctx.is_two_player_mode())
			_global_bar.bind_event_config(ctx.event_config)
		_global_bar.configure_for_stage("lobby")

	if _msg_view != null:
		_msg_view.set_no_fallback_draw(true, 11)
	if _chat_edit != null:
		_chat_edit.no_fallback_draw = true
		_chat_edit.apply_orig_style(has_bg, 10)

	_sync_chat_tab_visuals()
	_sync_user_tab_visuals()
	_rebuild_room_cards()
	_rebuild_user_rows()


func _bind_user_tab_button(btn: CACtrlButton, skin_key: String, fallback_lbl: String) -> void:
	if btn == null or img_lib == null:
		return
	var cands: Array = CAUISkinRegistry.get_button_candidates(skin_key)
	btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
	btn.bind_sprite(
		img_lib,
		cands,
		btn.orig_pos,
		fallback_lbl,
		Vector2(80.0, 22.0),
		"blue",
		true
	)


# @c_ref: sub_6AECD3, sub_5140A8, sub_4CE886
func set_lobby_data(channel_name: String, own_account: Variant, rooms: Array) -> void:
	if _channel_lbl != null:
		_channel_lbl.text = channel_name
	if own_account is Dictionary:
		_own_account_info = (own_account as Dictionary).duplicate()
	else:
		_own_account_info = _build_own_account_from_ctx()
	if not bool(_own_account_info.get("two_player", false)):
		_own_account_slot = 0
	_rooms.clear()
	for r in rooms:
		if r is Dictionary:
			_rooms.append((r as Dictionary).duplicate())
	if _global_bar != null:
		_global_bar.set_two_player_mode(bool(_own_account_info.get("two_player", false)))
		if ctx != null:
			_global_bar.bind_event_config(ctx.event_config)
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


func set_pcroom_quest_visible(is_active: bool) -> void:
	# sub_6B3623: id=2106 Dialog/LB_Bt_PCRoom is shown only when PC-room quest flag v11 != 0
	if _btn_pcroom != null:
		_btn_pcroom.visible = is_active


func set_lobby_users(all_users: Array, guild_users: Array = []) -> void:
	_all_users.clear()
	for u in all_users:
		if u is Dictionary:
			_all_users.append((u as Dictionary).duplicate())
	_guild_users.clear()
	for g in guild_users:
		if g is Dictionary:
			_guild_users.append((g as Dictionary).duplicate())
	_selected_user_row = -1
	_rebuild_user_rows()


func set_notice_text(notice_txt: String) -> void:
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


func _build_own_account_from_ctx() -> Dictionary:
	if ctx == null:
		return {}
	var lvl: int = ctx.user_dynamic_info.level if ctx.user_dynamic_info != null else 1
	var cur_exp: int = ctx.user_dynamic_info.exp if ctx.user_dynamic_info != null else 0
	var req_exp: int = ctx.user_dynamic_info.get_required_exp_for_next_level() if ctx.user_dynamic_info != null else 200
	var exp_permille: int = clampi(int(cur_exp * 1000 / maxi(1, req_exp)), 0, 999)
	return {
		"name": ctx.player_name,
		"level": lvl,
		"exp_permille": exp_permille,
		"two_player": ctx.is_two_player_mode(),
		"p2_name": ctx.player2_name,
		"p2_level": lvl,
		"p2_exp_permille": exp_permille,
	}


func _get_active_own_account() -> Dictionary:
	var info: Dictionary = _own_account_info if not _own_account_info.is_empty() else _build_own_account_from_ctx()
	if info.is_empty():
		return {}
	if _own_account_slot == 1 and bool(info.get("two_player", false)):
		return {
			"name": str(info.get("p2_name", "")),
			"level": int(info.get("p2_level", info.get("level", 1))),
			"exp_permille": clampi(int(info.get("p2_exp_permille", info.get("exp_permille", 0))), 0, 999),
		}
	return {
		"name": str(info.get("name", "")),
		"level": int(info.get("level", 1)),
		"exp_permille": clampi(int(info.get("exp_permille", 0)), 0, 999),
	}


func _build_ui() -> void:
	# 1. Top Notice Marquee (sub_67BE81: 220, 8, 542, 12)
	_notice_lbl = CACtrlLabel.new(2090, "", Vector2(220.0, 5.0))
	_notice_lbl.size = Vector2(542.0, 18.0)
	_notice_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_notice_lbl.clip_text = true
	_notice_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notice_lbl.text = ""
	_notice_lbl.add_theme_font_size_override("font_size", 11)
	_notice_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.62))
	_notice_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.14, 0.34))
	_notice_lbl.add_theme_constant_override("outline_size", 2)
	add_child(_notice_lbl)

	# 2. Left Channel Name (sub_6AECD3: centered on x=101, y=151; top-left 0..150 is pure Lobby/CAStageRenew bg)
	_build_channel_label()

	# 3. Left CUserListUIWnd (sub_6B3758: origin 21, 175)
	_build_user_list_wnd()

	# 4. Right/Center CLobbyRoomUIWnd (sub_6B3758: origin 201, 41)
	_build_room_ui_wnd()

	# 5. Chat Filter Tabs + CCtrlMsgView + ScrollBar + Ignore + Edit + Speaker
	_build_chat_area()

	# 6. Global Navigation Bar (y=566)
	_build_global_and_community_bar()

	# 7. Room Detail Popup (CRoomDetailInfoDialog)
	_build_room_detail_popup()


# @c_ref: sub_6AECD3 (CLobbyStage::Render channel name at 101 - (7*len)/2, y=151)
func _build_channel_label() -> void:
	_channel_lbl = CACtrlLabel.new(2094, "", Vector2(18.0, 146.0))
	_channel_lbl.size = Vector2(166.0, 20.0)
	_channel_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_channel_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_channel_lbl.clip_text = true
	_channel_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_channel_lbl.text = ""
	_channel_lbl.add_theme_font_size_override("font_size", 11)
	_channel_lbl.add_theme_color_override("font_color", Color.WHITE)
	_channel_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	_channel_lbl.add_theme_constant_override("outline_size", 2)
	add_child(_channel_lbl)


# @c_ref: sub_5144DC, sub_5140A8, sub_514ED9, sub_6B3623 (CUserListUIWnd at 21, 175)
func _build_user_list_wnd() -> void:
	# Own-account interactive hitbox (sub_5140A8 / sub_512DEF v7 == 11 / sub_514420 2P tab switch)
	_own_account_btn = CACtrlButton.new(2711, USERLIST_ORIGIN)
	_own_account_btn.size = Vector2(160.0, 48.0)
	_own_account_btn.flat = true
	_own_account_btn.no_fallback_draw = true
	_own_account_btn.hover_sound_wave = ""
	_own_account_btn.click_sound_wave = "Bt_c_Pop"
	var own_empty := StyleBoxEmpty.new()
	_own_account_btn.add_theme_stylebox_override("normal", own_empty)
	_own_account_btn.add_theme_stylebox_override("hover", own_empty)
	_own_account_btn.add_theme_stylebox_override("pressed", own_empty)
	_own_account_btn.add_theme_stylebox_override("focus", own_empty)
	_own_account_btn.pressed.connect(_on_own_account_clicked)
	_own_account_btn.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
				_on_own_account_right_clicked()
				_own_account_btn.accept_event()
	)
	add_child(_own_account_btn)

	# PC-Room Quest button (sub_6B3623: id=2106 Dialog/LB_Bt_PCRoom at 152, 176; hidden by default unless v11 != 0)
	_btn_pcroom = CACtrlButton.new(2106, Vector2(152.0, 176.0))
	_btn_pcroom.no_fallback_draw = true
	_btn_pcroom.click_sound_wave = "Bt_c_Pop"
	_btn_pcroom.visible = false
	_btn_pcroom.bind_sprite(null, [], Vector2(152.0, 176.0), "", Vector2(34.0, 20.0), "blue", true)
	_btn_pcroom.pressed.connect(func() -> void: feature_dialog_requested.emit("quest"))
	add_child(_btn_pcroom)

	# All / Guild tabs (sub_5144DC: 2700 Lobby/LB_Bt_All, 2701 Lobby/LB_Bt_Guild, 80px wide each, below own account bar)
	_btn_user_all = CACtrlButton.new(2700, Vector2(USERLIST_ORIGIN.x, USERLIST_TAB_Y))
	_btn_user_all.no_fallback_draw = true
	_btn_user_all.click_sound_wave = "Bt_c_Pop"
	_btn_user_all.bind_sprite(null, [], Vector2(USERLIST_ORIGIN.x, USERLIST_TAB_Y), "Tất cả", Vector2(80.0, 22.0), "blue", true)
	_btn_user_all.pressed.connect(func() -> void:
		_user_tab = 0
		_user_page = 0
		_selected_user_row = -1
		_sync_user_tab_visuals()
		_rebuild_user_rows()
	)
	add_child(_btn_user_all)

	_btn_user_guild = CACtrlButton.new(2701, Vector2(USERLIST_ORIGIN.x + 80.0, USERLIST_TAB_Y))
	_btn_user_guild.no_fallback_draw = true
	_btn_user_guild.click_sound_wave = "Bt_c_Pop"
	_btn_user_guild.bind_sprite(null, [], Vector2(USERLIST_ORIGIN.x + 80.0, USERLIST_TAB_Y), "Bang hội", Vector2(80.0, 22.0), "blue", true)
	_btn_user_guild.pressed.connect(func() -> void:
		_user_tab = 1
		_user_page = 0
		_selected_user_row = -1
		_sync_user_tab_visuals()
		_rebuild_user_rows()
	)
	add_child(_btn_user_guild)

	# 11 User list row hitboxes (sub_514ED9: v59 = 11; sub_5130D4: h = 22)
	for r_idx: int in range(USERS_PER_PAGE):
		var ry: float = USERLIST_ROW_START_Y + USERLIST_ROW_STEP_Y * float(r_idx)
		var rbtn := CACtrlButton.new(2720 + r_idx, Vector2(USERLIST_ORIGIN.x, ry))
		rbtn.size = Vector2(160.0, USERLIST_ROW_HEIGHT)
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

	# Bottom user pagination arrows ONLY (sub_5144DC: 2050 LB_Bt_Left02, 2051 LB_Bt_Right02; NO page label in C)
	_btn_user_left = CACtrlButton.new(2050, Vector2(44.0, 526.0))
	_btn_user_left.no_fallback_draw = true
	_btn_user_left.click_sound_wave = "Bt_c_Pop"
	_btn_user_left.bind_sprite(null, [], Vector2(44.0, 526.0), "", Vector2(24.0, 20.0), "blue", true)
	_btn_user_left.pressed.connect(func() -> void:
		_user_page = maxi(0, _user_page - 1)
		_selected_user_row = -1
		_rebuild_user_rows()
	)
	add_child(_btn_user_left)

	_btn_user_right = CACtrlButton.new(2051, Vector2(134.0, 526.0))
	_btn_user_right.no_fallback_draw = true
	_btn_user_right.click_sound_wave = "Bt_c_Pop"
	_btn_user_right.bind_sprite(null, [], Vector2(134.0, 526.0), "", Vector2(24.0, 20.0), "blue", true)
	_btn_user_right.pressed.connect(func() -> void:
		var active_list: Array[Dictionary] = _guild_users if _user_tab == 1 else _all_users
		var max_p: int = maxi(0, ceili(float(active_list.size()) / float(USERS_PER_PAGE)) - 1)
		_user_page = mini(max_p, _user_page + 1)
		_selected_user_row = -1
		_rebuild_user_rows()
	)
	add_child(_btn_user_right)


# @c_ref: sub_4D2F74, sub_4CCB1F, sub_4D0618, sub_4C8F8F (CLobbyRoomUIWnd at 201, 41)
func _build_room_ui_wnd() -> void:
	# Create (201+17, 41+7) = (218, 48)
	_btn_create = CACtrlButton.new(2011, Vector2(218.0, 48.0))
	_btn_create.no_fallback_draw = true
	_btn_create.click_sound_wave = "Bt_c_Pop"
	_btn_create.bind_sprite(null, [], Vector2(218.0, 48.0), "TẠO PHÒNG", Vector2(136.0, 63.0), "gold", true)
	_btn_create.pressed.connect(func() -> void: create_room_requested.emit())
	add_child(_btn_create)

	# Quick Join (201+158, 41+7) = (359, 48)
	_btn_quick = CACtrlButton.new(2012, Vector2(359.0, 48.0))
	_btn_quick.no_fallback_draw = true
	_btn_quick.click_sound_wave = "Bt_c_GameStart"
	_btn_quick.bind_sprite(null, [], Vector2(359.0, 48.0), "CHƠI NHANH", Vector2(124.0, 63.0), "green", true)
	_btn_quick.pressed.connect(func() -> void: quick_join_requested.emit())
	add_child(_btn_quick)

	# GameType Filter (201+324, 41+20) = (525, 61); mode icon drawn at (201+291, 41+28) by _RoomSlotsOverlay (sub_4C8F8F)
	_btn_gametype = CACtrlButton.new(2013, Vector2(525.0, 61.0))
	_btn_gametype.no_fallback_draw = true
	_btn_gametype.click_sound_wave = "Bt_c_Pop"
	_btn_gametype.bind_sprite(null, [], Vector2(525.0, 61.0), "", Vector2(36.0, 38.0), "blue", true)
	_btn_gametype.pressed.connect(func() -> void:
		_gametype_idx = (_gametype_idx + 1) % GAMETYPE_FILTERS.size()
		_room_page = 0
		_rebuild_room_cards()
	)
	add_child(_btn_gametype)

	# WaitRoom / ShowAll Toggle (201+371, 41+16) = (572, 57)
	_btn_waitroom = CACtrlButton.new(2010, Vector2(572.0, 57.0))
	_btn_waitroom.no_fallback_draw = true
	_btn_waitroom.click_sound_wave = "Bt_c_Pop"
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
		ibtn.bind_sprite(null, [], ipos, "", Vector2(24.0, 22.0), "blue", true)
		ibtn.z_index = 4
		var info_cap: int = si
		ibtn.pressed.connect(func() -> void: _on_room_info_pressed(info_cap))
		add_child(ibtn)
		_slot_info_btns.append(ibtn)

	# Room Page Arrows ONLY (sub_4CCB1F: 2014 LB_Bt_Left01 at 431,376 & 2015 LB_Bt_Right01 at 494,376; NO page label in C)
	_btn_room_left = CACtrlButton.new(2014, Vector2(431.0, 376.0))
	_btn_room_left.no_fallback_draw = true
	_btn_room_left.click_sound_wave = "Bt_c_Pop"
	_btn_room_left.bind_sprite(null, [], Vector2(431.0, 376.0), "", Vector2(26.0, 24.0), "blue", true)
	_btn_room_left.pressed.connect(func() -> void:
		_room_page = maxi(0, _room_page - 1)
		_rebuild_room_cards()
	)
	add_child(_btn_room_left)

	_btn_room_right = CACtrlButton.new(2015, Vector2(494.0, 376.0))
	_btn_room_right.no_fallback_draw = true
	_btn_room_right.click_sound_wave = "Bt_c_Pop"
	_btn_room_right.bind_sprite(null, [], Vector2(494.0, 376.0), "", Vector2(26.0, 24.0), "blue", true)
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
	_btn_ignore.bind_sprite(null, [], Vector2(217.0, 527.0), "", Vector2(46.0, 20.0), "blue", true)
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
	_btn_speaker.bind_sprite(null, [], Vector2(720.0, 524.0), "", Vector2(42.0, 24.0), "gold", true)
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


func _sync_user_tab_visuals() -> void:
	if _btn_user_all != null:
		_btn_user_all.set_selected(_user_tab == 0)
		_btn_user_all.modulate = Color.WHITE if (_user_tab == 0 or _btn_user_all.has_orig_sprite) else Color(0.75, 0.82, 0.92)
	if _btn_user_guild != null:
		_btn_user_guild.set_selected(_user_tab == 1)
		_btn_user_guild.modulate = Color.WHITE if (_user_tab == 1 or _btn_user_guild.has_orig_sprite) else Color(0.75, 0.82, 0.92)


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


# @c_ref: sub_4CE886 (CLobbyRoomUIWnd slot enable/disable)
func _rebuild_room_cards() -> void:
	var gf: Dictionary = GAMETYPE_FILTERS[clampi(_gametype_idx, 0, GAMETYPE_FILTERS.size() - 1)] as Dictionary
	var filter_mode: int = int(gf.get("id", -1))

	_filtered_rooms.clear()
	for idx: int in range(_rooms.size()):
		var r: Dictionary = _rooms[idx].duplicate()
		var is_playing: bool = bool(r.get("playing", int(r.get("state", StageEnums.ERoomState.ROOM_WAITING)) == StageEnums.ERoomState.ROOM_PLAYING))
		if filter_mode != -1 and int(r.get("mode", GameplayEnums.EGameMode.MODE_NORMAL)) != filter_mode:
			continue
		if _waiting_only and is_playing:
			continue
		_filtered_rooms.append(r)

	var total_pages: int = maxi(1, ceili(float(_filtered_rooms.size()) / float(ROOMS_PER_PAGE)))
	_room_page = clampi(_room_page, 0, total_pages - 1)
	if _lobby_room_wnd == null:
		_lobby_room_wnd = LobbyRoomUIWnd.new()
	_lobby_room_wnd.rooms_per_page = ROOMS_PER_PAGE
	_lobby_room_wnd.refresh_page(_filtered_rooms, _room_page)
	_room_page = _lobby_room_wnd.page_index
	if _session_slots.size() < ROOMS_PER_PAGE:
		_session_slots.clear()
		for i_s: int in range(ROOMS_PER_PAGE):
			_session_slots.append(GameSessionSlot.new(i_s))

	for si: int in range(ROOMS_PER_PAGE):
		var has_room: bool = si < _lobby_room_wnd.displayed_rooms.size()
		var gs: GameSessionSlot = _session_slots[si]
		if has_room:
			var rd: Dictionary = _lobby_room_wnd.displayed_rooms[si]
			gs.slot_index = int(rd.get("id", si + 1))
			gs.nickname = str(rd.get("title", ""))
			gs.char_id = int(rd.get("mode", 0))
			gs.score = int(rd.get("players", 1))
			gs.is_alive = not bool(rd.get("playing", int(rd.get("state", StageEnums.ERoomState.ROOM_WAITING)) == StageEnums.ERoomState.ROOM_PLAYING))
		else:
			gs.slot_index = -1
			gs.nickname = ""
			gs.score = 0
		if si < _slot_btns.size() and _slot_btns[si] != null:
			# sub_4CE886: disable empty slot (no fabricated translucent modulate)
			_slot_btns[si].enable_btn(has_room)
			_slot_btns[si].modulate = Color.WHITE
		if si < _slot_info_btns.size() and _slot_info_btns[si] != null:
			_slot_info_btns[si].enable_btn(has_room)
			_slot_info_btns[si].visible = has_room

	if _btn_room_left != null:
		_btn_room_left.enable_btn(_room_page > 0)
	if _btn_room_right != null:
		_btn_room_right.enable_btn((_room_page + 1) < total_pages)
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
	if _user_row_overlay != null:
		_user_row_overlay.queue_redraw()


# @c_ref: sub_512DEF (v7 == 11), sub_514420 (2P account slot toggle)
func _on_own_account_clicked() -> void:
	var own: Dictionary = _get_active_own_account()
	if own.is_empty():
		return
	var is_2p: bool = bool(_own_account_info.get("two_player", false))
	if is_2p and _selected_user_row == 11:
		_own_account_slot = 1 - _own_account_slot
		if _user_row_overlay != null:
			_user_row_overlay.queue_redraw()
		return
	_selected_user_row = 11
	if _user_row_overlay != null:
		_user_row_overlay.queue_redraw()


func _on_own_account_right_clicked() -> void:
	var own: Dictionary = _get_active_own_account()
	var uname: String = str(own.get("name", "")).strip_edges()
	if uname.is_empty():
		return
	_selected_user_row = 11
	if _user_row_overlay != null:
		_user_row_overlay.queue_redraw()
	if AppContext.active_instance != null:
		AppContext.active_instance.emit_ui_sound("Bt_c_Pop")
	select_user_requested.emit(uname)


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
	if _lobby_room_wnd != null:
		_lobby_room_wnd.select_room_at(slot_idx)
	var abs_idx: int = _room_page * ROOMS_PER_PAGE + slot_idx
	if abs_idx < 0 or abs_idx >= _filtered_rooms.size():
		return
	var r_cap: Dictionary = _filtered_rooms[abs_idx].duplicate()
	join_room_requested.emit(r_cap)


func _get_theme_preview_sprite(map_name: String) -> CAImageResource:
	if img_lib == null or map_name.is_empty():
		return null
	if _theme_preview_cache.has(map_name):
		return _theme_preview_cache[map_name] as CAImageResource
	var res: CAImageResource = CAUISkinRegistry.resolve_theme_preview(img_lib, map_name)
	_theme_preview_cache[map_name] = res
	return res


# @c_ref: sub_8DAA1E (ca_part2.c:123326 -> Lobby/LB_Img mode icon frame)
static func get_c_mode_lb_img_frame(c_mode: int) -> int:
	match c_mode:
		0: return 5
		10: return 7
		11: return 8
		12: return 6
		13: return 9
		14, 17, 22: return 14
		16: return 13
		18, 21, 25: return 15
		19: return 16
		20: return 17
		27: return 18
		28: return 19
		29: return 20
		31: return 23
		_: return 4


static func map_game_mode_to_c_mode(mode_id: int) -> int:
	match mode_id:
		GameplayEnums.EGameMode.MODE_NORMAL: return 0
		GameplayEnums.EGameMode.MODE_MONSTER: return 10
		GameplayEnums.EGameMode.MODE_MONSTER_SEASON2: return 11
		GameplayEnums.EGameMode.MODE_CAPTAIN: return 12
		GameplayEnums.EGameMode.MODE_LADDER: return 13
		GameplayEnums.EGameMode.MODE_ZOMBIE: return 18
		GameplayEnums.EGameMode.MODE_GOLD_FLAG: return 16
		GameplayEnums.EGameMode.MODE_IAM_BOSS: return 21
		GameplayEnums.EGameMode.MODE_AI_BATTLE: return 25
		_: return 0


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
	if _lobby_room_wnd != null:
		_lobby_room_wnd.select_room_at(slot_idx)
	var abs_idx: int = _room_page * ROOMS_PER_PAGE + slot_idx
	if abs_idx < 0 or abs_idx >= _filtered_rooms.size() or _room_detail_backdrop == null:
		return
	var r: Dictionary = _filtered_rooms[abs_idx]
	_room_detail_target = r.duplicate()
	var rid: int = int(r.get("id", abs_idx + 1))
	var rtitle: String = str(r.get("title", ""))
	var rmode: int = int(r.get("mode", GameplayEnums.EGameMode.MODE_NORMAL))
	var rmap: String = str(r.get("map", ""))
	var max_p: int = int(r.get("max_players", 8))
	var playing: bool = bool(r.get("playing", int(r.get("state", StageEnums.ERoomState.ROOM_WAITING)) == StageEnums.ERoomState.ROOM_PLAYING))
	_room_detail_is_large = max_p > 8
	_room_detail_elapsed_ms = maxi(0, int(r.get("elapsed_ms", 0)))

	# Use ONLY real player records from room dict (never fabricate fake player names/levels)
	_room_detail_players.clear()
	var raw_info: Variant = r.get("players_info", null)
	if raw_info is Array:
		for entry in (raw_info as Array):
			if entry is Dictionary:
				_room_detail_players.append((entry as Dictionary).duplicate())
	elif r.get("player_names", null) is Array:
		var pnames: Array = r.get("player_names", []) as Array
		for pi: int in range(pnames.size()):
			var pname: String = str(pnames[pi]).strip_edges()
			if pname.is_empty():
				continue
			_room_detail_players.append({
				"name": pname,
				"level": 1,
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
		"back":
			back_to_server_requested.emit()
		"exit":
			exit_game_requested.emit()
		"shop":
			open_shop_stage_requested.emit()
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
			feature_dialog_requested.emit("profile_item")
		"guide":
			feature_dialog_requested.emit("guide")
		"messenger":
			feature_dialog_requested.emit("social")
		"plant_tree", "confused_fight", "confused_fight_alt_6021", "snowy_champ", "iam_boss", "sea_champion", "special_login", "attend_king", "big_event", "bnb_olympic", "quest_marble", "ca_hero", "level_bar", "capoint_bar", "follow_me", "level_jumping", "redeem_novice", "hi_lobby_square", "ca_quiz", "funfun_binggo":
			feature_dialog_requested.emit("event")


static func _draw_level_icon_composite(canvas: CanvasItem, spr: CAImageResource, pos: Vector2, level: int) -> void:
	if spr == null or not spr.is_valid():
		return
	var frames: Array[int] = LevelIconDrawer.get_composite_frames(level)
	for fi: int in frames:
		if fi >= 0 and fi < spr.get_frame_count():
			var tex: Texture2D = spr.get_frame_texture(fi)
			if tex != null:
				var off: Vector2 = spr.get_frame_offset(fi)
				canvas.draw_texture(tex, pos + off)


class _RoomSlotsOverlay:
	extends Control

	var _owner_view: LobbyStageView = null

	func _init(p_owner: LobbyStageView) -> void:
		_owner_view = p_owner
		position = Vector2.ZERO
		size = Vector2(800.0, 600.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 2

	# @c_ref: sub_4C8F8F (mode icon), sub_6B75D3 / sub_6AD29D..sub_6ADB1C (CGameSessionSlot)
	func _draw() -> void:
		if _owner_view == null:
			return
		var font: Font = ThemeDB.fallback_font
		var lb_img: CAImageResource = _owner_view._spr_lb_img

		# 1. QuickJoin GameType mode icon (sub_4C8F8F: backdrop at 201+282, 41+7; LB_Img frame at 201+291, 41+28)
		if _owner_view._spr_quick_mode_bg != null and _owner_view._spr_quick_mode_bg.is_valid():
			var bg_tex: Texture2D = _owner_view._spr_quick_mode_bg.get_frame_texture(0)
			if bg_tex != null:
				draw_texture(bg_tex, LobbyStageView.ROOM_WND_ORIGIN + Vector2(282.0, 7.0) + _owner_view._spr_quick_mode_bg.get_frame_offset(0))
		if lb_img != null and lb_img.is_valid():
			var gf: Dictionary = LobbyStageView.GAMETYPE_FILTERS[clampi(_owner_view._gametype_idx, 0, LobbyStageView.GAMETYPE_FILTERS.size() - 1)] as Dictionary
			var mode_frame: int = LobbyStageView.get_c_mode_lb_img_frame(int(gf.get("c_mode", 0)))
			if mode_frame >= 0 and mode_frame < lb_img.get_frame_count():
				var m_tex: Texture2D = lb_img.get_frame_texture(mode_frame)
				if m_tex != null:
					draw_texture(m_tex, LobbyStageView.ROOM_WND_ORIGIN + Vector2(291.0, 28.0) + lb_img.get_frame_offset(mode_frame))

		# 2. Occupied room slots (sub_4C8DE1 + sub_6B75D3)
		var start_idx: int = _owner_view._room_page * LobbyStageView.ROOMS_PER_PAGE
		var wnd_rooms: Array[Dictionary] = _owner_view._lobby_room_wnd.displayed_rooms if _owner_view._lobby_room_wnd != null else []
		var col_outline := Color(5.0 / 255.0, 65.0 / 255.0, 138.0 / 255.0)
		var col_map := Color(1.0, 222.0 / 255.0, 20.0 / 255.0)
		for si: int in range(LobbyStageView.ROOMS_PER_PAGE):
			var abs_idx: int = start_idx + si
			var r: Dictionary = {}
			if not wnd_rooms.is_empty():
				if si >= wnd_rooms.size():
					continue
				r = wnd_rooms[si]
			else:
				if abs_idx >= _owner_view._filtered_rooms.size():
					continue
				r = _owner_view._filtered_rooms[abs_idx]
			var spos: Vector2 = LobbyStageView.SLOT_POSITIONS[si] as Vector2
			var mode_id: int = int(r.get("mode", GameplayEnums.EGameMode.MODE_NORMAL))
			var c_mode: int = LobbyStageView.map_game_mode_to_c_mode(mode_id)
			var rid: int = int(r.get("id", abs_idx + 1))
			var rtitle: String = str(r.get("title", ""))
			var map_name: String = str(r.get("map", ""))
			var cur_p: int = int(r.get("players", 1))
			var max_p: int = int(r.get("max_players", 8))
			var state_id: int = int(r.get("state", StageEnums.ERoomState.ROOM_WAITING))
			var playing: bool = bool(r.get("playing", state_id == StageEnums.ERoomState.ROOM_PLAYING))
			var locked: bool = bool(r.get("has_password", false))
			var rule_mode: int = int(r.get("rule_mode", 0))
			var is_full: bool = cur_p >= max_p or state_id == StageEnums.ERoomState.ROOM_FULL
			var is_special: bool = (c_mode == 14 or c_mode == 17)

			# Text color (sub_6AD91B)
			var text_col: Color = Color(195.0 / 255.0, 247.0 / 255.0, 1.0)
			if not playing and not is_full:
				text_col = Color(12.0 / 255.0, 1.0, 0.0) if is_special else Color(1.0, 234.0 / 255.0, 0.0)

			# Map theme thumbnail frame 2 (sub_6AD61F at +12, +12)
			var theme_spr: CAImageResource = _owner_view._get_theme_preview_sprite(map_name)
			if theme_spr != null and theme_spr.is_valid():
				var tf: int = 2 if theme_spr.get_frame_count() > 2 else 0
				var ttex: Texture2D = theme_spr.get_frame_texture(tf)
				if ttex != null:
					draw_texture(ttex, spos + Vector2(12.0, 12.0) + theme_spr.get_frame_offset(tf))

			# Special mode mini badge on map thumbnail (sub_6AD7B5 at +15, +53)
			if c_mode != 0 and lb_img != null and lb_img.is_valid():
				var sf: int = LobbyStageView.get_c_mode_lb_img_frame(c_mode)
				if sf >= 0 and sf < lb_img.get_frame_count():
					var stex: Texture2D = lb_img.get_frame_texture(sf)
					if stex != null:
						draw_texture(stex, spos + Vector2(15.0, 53.0) + lb_img.get_frame_offset(sf))

			# Map/Theme name (sub_6AD61F at +56, +64)
			if font != null and not map_name.is_empty():
				var m_info: Dictionary = CAOrigUI.get_map_vn_info(map_name)
				var map_lbl: String = str(m_info.get("theme", map_name))
				draw_string_outline(font, spos + Vector2(12.0, 68.0), map_lbl, HORIZONTAL_ALIGNMENT_CENTER, 72.0, 9, 2, Color.BLACK)
				draw_string(font, spos + Vector2(12.0, 68.0), map_lbl, HORIZONTAL_ALIGNMENT_CENTER, 72.0, 9, col_map)

			# Room Number via Etc/Room_Num 3 digits step 13px (sub_6AD473 at +87, +24)
			var num_spr: CAImageResource = _owner_view._spr_room_num
			if num_spr != null and num_spr.is_valid():
				var base_f: int = 0 if (playing or is_full) else (20 if is_special else 10)
				var clamped_id: int = clampi(rid, 0, 999)
				var digits: Array[int] = [int(clamped_id / 100) % 10, int(clamped_id / 10) % 10, clamped_id % 10]
				for di: int in range(3):
					var f_idx: int = base_f + digits[di]
					if f_idx >= 0 and f_idx < num_spr.get_frame_count():
						var dtex: Texture2D = num_spr.get_frame_texture(f_idx)
						if dtex != null:
							draw_texture(dtex, spos + Vector2(87.0 + float(di) * 13.0, 24.0) + num_spr.get_frame_offset(f_idx))

			# Room Title (sub_6ADB1C at +135, +24, truncated with "..." beyond 22 chars)
			if font != null and not rtitle.is_empty():
				var disp_title: String = rtitle if rtitle.length() <= 22 else (rtitle.substr(0, 19) + "...")
				draw_string_outline(font, spos + Vector2(135.0, 35.0), disp_title, HORIZONTAL_ALIGNMENT_LEFT, 128.0, 11, 2, col_outline)
				draw_string(font, spos + Vector2(135.0, 35.0), disp_title, HORIZONTAL_ALIGNMENT_LEFT, 128.0, 11, text_col)

			# Status Sprite (sub_6AD889 at +83, +51 -> LB_Img frames 61=playing, 62=full, 85=special, 63=waiting)
			if lb_img != null and lb_img.is_valid():
				var st_frame: int = 61 if playing else (62 if is_full else (85 if is_special else 63))
				if st_frame < lb_img.get_frame_count():
					var st_tex: Texture2D = lb_img.get_frame_texture(st_frame)
					if st_tex != null:
						draw_texture(st_tex, spos + Vector2(83.0, 51.0) + lb_img.get_frame_offset(st_frame))

				# Password Lock (sub_6AD83D at +176, +50 -> LB_Img frame 0)
				if locked and lb_img.get_frame_count() > 0:
					var ltex: Texture2D = lb_img.get_frame_texture(0)
					if ltex != null:
						draw_texture(ltex, spos + Vector2(176.0, 50.0) + lb_img.get_frame_offset(0))

				# Rule Icon (sub_6AD29D at +195, +50 -> LB_Img frames 2, 1, 22)
				var rule_frame: int = 2 if rule_mode == 0 else (1 if rule_mode == 1 else 22)
				if rule_frame < lb_img.get_frame_count():
					var rtex: Texture2D = lb_img.get_frame_texture(rule_frame)
					if rtex != null:
						draw_texture(rtex, spos + Vector2(195.0, 50.0) + lb_img.get_frame_offset(rule_frame))

			# Player Count "%d/%d" (sub_6AD9AF at +217, +56)
			if font != null:
				var p_str: String = "%d/%d" % [cur_p, max_p]
				draw_string_outline(font, spos + Vector2(217.0, 66.0), p_str, HORIZONTAL_ALIGNMENT_LEFT, 36.0, 11, 2, col_outline)
				draw_string(font, spos + Vector2(217.0, 66.0), p_str, HORIZONTAL_ALIGNMENT_LEFT, 36.0, 11, text_col)


class _UserListOverlay:
	extends Control

	var _owner_view: LobbyStageView = null

	func _init(p_owner: LobbyStageView) -> void:
		_owner_view = p_owner
		position = Vector2.ZERO
		size = Vector2(800.0, 600.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 2

	# @c_ref: sub_5140A8 (own account bar), sub_51238F (EXP gauge), sub_514ED9 (11 channel user rows)
	func _draw() -> void:
		if _owner_view == null:
			return
		var font: Font = ThemeDB.fallback_font
		var lb_img: CAImageResource = _owner_view._spr_lb_img
		var lvl_spr: CAImageResource = _owner_view._spr_level_icons
		var exp_spr: CAImageResource = _owner_view._spr_exp_img

		# 1. Own Account Bar inside CUserListUIWnd (sub_5140A8 at USERLIST_ORIGIN 21, 175)
		var own: Dictionary = _owner_view._get_active_own_account()
		if not own.is_empty():
			var ox: float = LobbyStageView.USERLIST_ORIGIN.x
			var oy: float = LobbyStageView.USERLIST_ORIGIN.y
			var own_name: String = str(own.get("name", ""))
			var own_lvl: int = maxi(1, int(own.get("level", 1)))
			var exp_pm: int = clampi(int(own.get("exp_permille", 0)), 0, 999)

			# Level composite icon (sub_905AD2 at +28, +5)
			LobbyStageView._draw_level_icon_composite(self, lvl_spr, Vector2(ox + 28.0, oy + 5.0), own_lvl)

			if font != null:
				# Nickname (sub_5140A8 at +45, +6; yellow when selected v7==11, white otherwise)
				var own_col: Color = Color(1.0, 0.92, 0.0) if _owner_view._selected_user_row == 11 else Color.WHITE
				draw_string_outline(font, Vector2(ox + 45.0, oy + 17.0), own_name, HORIZONTAL_ALIGNMENT_LEFT, 114.0, 11, 2, Color.BLACK)
				draw_string(font, Vector2(ox + 45.0, oy + 17.0), own_name, HORIZONTAL_ALIGNMENT_LEFT, 114.0, 11, own_col)

				# "Level %d" (sub_5140A8 at +2, +31; RGB(144, 255, 0) + black outline)
				var lv_txt: String = "Level %d" % own_lvl
				var lv_col := Color(144.0 / 255.0, 1.0, 0.0)
				draw_string_outline(font, Vector2(ox + 2.0, oy + 41.0), lv_txt, HORIZONTAL_ALIGNMENT_LEFT, 54.0, 10, 2, Color.BLACK)
				draw_string(font, Vector2(ox + 2.0, oy + 41.0), lv_txt, HORIZONTAL_ALIGNMENT_LEFT, 54.0, 10, lv_col)

			# EXP Gauge via Etc/ExpImg (sub_51238F: bg frame 16 at +55/+27, fill frame 17 at +56/+26, digits at y+30)
			if exp_spr != null and exp_spr.is_valid():
				if exp_spr.get_frame_count() > 16:
					var bg_tex: Texture2D = exp_spr.get_frame_texture(16)
					if bg_tex != null:
						draw_texture(bg_tex, Vector2(ox + 55.0, oy + 27.0) + exp_spr.get_frame_offset(16))
				var fill_w: int = int(60 * exp_pm / 999)
				if fill_w > 0 and exp_spr.get_frame_count() > 17:
					var f_tex: Texture2D = exp_spr.get_frame_texture(17)
					if f_tex != null:
						var f_off: Vector2 = exp_spr.get_frame_offset(17)
						var src_w: float = minf(float(fill_w), f_tex.get_size().x)
						var src_h: float = f_tex.get_size().y
						if src_w > 0.0 and src_h > 0.0:
							draw_texture_rect_region(
								f_tex,
								Rect2(Vector2(ox + 56.0, oy + 26.0) + f_off, Vector2(float(fill_w), src_h)),
								Rect2(Vector2.ZERO, Vector2(src_w, src_h))
							)
				var dy: float = oy + 30.0
				var whole_pct: int = int(exp_pm / 10)
				var tens_d: int = int(whole_pct / 10) % 10
				var ones_d: int = whole_pct % 10
				var tenths_d: int = exp_pm % 10
				if exp_spr.get_frame_count() > 11:
					if whole_pct >= 10:
						var t_tex: Texture2D = exp_spr.get_frame_texture(tens_d)
						if t_tex != null:
							draw_texture(t_tex, Vector2(ox + 65.0, dy) + exp_spr.get_frame_offset(tens_d))
					var o_tex: Texture2D = exp_spr.get_frame_texture(ones_d)
					if o_tex != null:
						draw_texture(o_tex, Vector2(ox + 74.0, dy) + exp_spr.get_frame_offset(ones_d))
					var dot_tex: Texture2D = exp_spr.get_frame_texture(11)
					if dot_tex != null:
						draw_texture(dot_tex, Vector2(ox + 83.0, dy) + exp_spr.get_frame_offset(11))
					var dec_tex: Texture2D = exp_spr.get_frame_texture(tenths_d)
					if dec_tex != null:
						draw_texture(dec_tex, Vector2(ox + 89.0, dy) + exp_spr.get_frame_offset(tenths_d))
					var pct_tex: Texture2D = exp_spr.get_frame_texture(10)
					if pct_tex != null:
						draw_texture(pct_tex, Vector2(ox + 98.0, dy) + exp_spr.get_frame_offset(10))

		# 2. Channel / Guild User List (sub_514ED9: up to 11 single-line rows)
		var active_list: Array[Dictionary] = _owner_view._guild_users if _owner_view._user_tab == 1 else _owner_view._all_users
		var start_idx: int = _owner_view._user_page * LobbyStageView.USERS_PER_PAGE
		for r_idx: int in range(LobbyStageView.USERS_PER_PAGE):
			var abs_idx: int = start_idx + r_idx
			if abs_idx >= active_list.size():
				break
			var u: Dictionary = active_list[abs_idx]
			var rx: float = LobbyStageView.USERLIST_ORIGIN.x
			var ry: float = LobbyStageView.USERLIST_ROW_START_Y + LobbyStageView.USERLIST_ROW_STEP_Y * float(r_idx)
			var is_sel: bool = (r_idx == _owner_view._selected_user_row)
			var lvl: int = maxi(1, int(u.get("level", 1)))
			var uname: String = str(u.get("name", ""))
			var in_room: bool = bool(u.get("in_room", false))

			# All tab: Lobby/LB_Img status icon (sub_514ED9: frame 11 waiting / 12 in room at +6, +3)
			if _owner_view._user_tab == 0 and lb_img != null and lb_img.is_valid():
				var st_f: int = 12 if in_room else 11
				if st_f < lb_img.get_frame_count():
					var st_tex: Texture2D = lb_img.get_frame_texture(st_f)
					if st_tex != null:
						draw_texture(st_tex, Vector2(rx + 6.0, ry + 3.0) + lb_img.get_frame_offset(st_f))

			# 3-layer composite level icon (sub_905AD2 at +28, +5)
			LobbyStageView._draw_level_icon_composite(self, lvl_spr, Vector2(rx + 28.0, ry + 5.0), lvl)

			# Nickname (sub_514ED9 at +45, +6; yellow when selected, white otherwise)
			if font != null and not uname.is_empty():
				var name_col: Color = Color(1.0, 0.92, 0.0) if is_sel else Color.WHITE
				draw_string_outline(font, Vector2(rx + 45.0, ry + 17.0), uname, HORIZONTAL_ALIGNMENT_LEFT, 114.0, 10, 2, Color.BLACK)
				draw_string(font, Vector2(rx + 45.0, ry + 17.0), uname, HORIZONTAL_ALIGNMENT_LEFT, 114.0, 10, name_col)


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
		var rtitle: String = str(r.get("title", ""))
		var rmode: String = CAOrigUI.get_mode_vn_name(int(r.get("mode", GameplayEnums.EGameMode.MODE_NORMAL)))
		var rmap: String = str(r.get("map", ""))
		var playing: bool = bool(r.get("playing", int(r.get("state", StageEnums.ERoomState.ROOM_WAITING)) == StageEnums.ERoomState.ROOM_PLAYING))

		var col_hdr := Color(119.0 / 255.0, 236.0 / 255.0, 1.0)
		var col_out := Color(0.0, 86.0 / 255.0, 161.0 / 255.0)
		var col_row_out := Color(0.0, 105.0 / 255.0, 189.0 / 255.0)

		# Header left centered around x=112, y=76; Header right centered around x=240, y=76 (sub_61F6B8)
		var left_hdr: String = "#%03d %s" % [rid, rtitle]
		var right_hdr: String = "%s | %s" % [rmode, rmap] if not rmap.is_empty() else rmode
		draw_string_outline(font, Vector2(22.0, 88.0), left_hdr, HORIZONTAL_ALIGNMENT_CENTER, 180.0, 11, 2, col_out)
		draw_string(font, Vector2(22.0, 88.0), left_hdr, HORIZONTAL_ALIGNMENT_CENTER, 180.0, 11, col_hdr)
		draw_string_outline(font, Vector2(180.0, 88.0), right_hdr, HORIZONTAL_ALIGNMENT_CENTER, 120.0, 10, 2, col_out)
		draw_string(font, Vector2(180.0, 88.0), right_hdr, HORIZONTAL_ALIGNMENT_CENTER, 120.0, 10, col_hdr)

		# Elapsed timer (mm:ss) at (209, 40) and (241, 40) (sub_61F6B8)
		var total_sec: int = maxi(0, _owner_view._room_detail_elapsed_ms / 1000)
		var mins: int = clampi(total_sec / 60, 0, 59)
		var secs: int = clampi(total_sec % 60, 0, 59)
		var spr_img: CAImageResource = _owner_view._spr_room_detail_img
		if spr_img != null and spr_img.is_valid() and spr_img.get_frame_count() >= 16:
			var digits: Array[int] = [mins / 10, mins % 10, secs / 10, secs % 10]
			var dxs: Array[float] = [209.0, 223.0, 241.0, 255.0]
			for di: int in range(4):
				var dtex: Texture2D = spr_img.get_frame_texture(6 + digits[di])
				if dtex != null:
					draw_texture_rect(dtex, Rect2(Vector2(dxs[di], 40.0), dtex.get_size()), false)

		# Player rows y = 102 + 28 * i (sub_61F6B8)
		var lvl_spr: CAImageResource = _owner_view._spr_level_icons
		for i: int in range(_owner_view._room_detail_players.size()):
			var pd: Dictionary = _owner_view._room_detail_players[i]
			var ry: float = 102.0 + 28.0 * float(i)
			var pname: String = str(pd.get("name", ""))
			var lvl: int = maxi(1, int(pd.get("level", 1)))
			var team_f: int = 1 if int(pd.get("team", 0)) != 0 else 0
			var st_i: int = int(pd.get("status", 2 if playing else 0))
			var is_host: bool = bool(pd.get("is_host", false))

			if spr_img != null and spr_img.is_valid():
				var stex: Texture2D = spr_img.get_frame_texture(team_f)
				if stex != null:
					draw_texture_rect(stex, Rect2(Vector2(33.0, ry), stex.get_size()), false)

			LobbyStageView._draw_level_icon_composite(self, lvl_spr, Vector2(53.0, ry + 3.0), lvl)

			var p_col: Color = Color(1.0, 0.92, 0.25) if is_host else Color(0.96, 0.98, 1.0)
			draw_string_outline(font, Vector2(73.0, ry + 15.0), pname, HORIZONTAL_ALIGNMENT_LEFT, 148.0, 10, 2, col_row_out)
			draw_string(font, Vector2(73.0, ry + 15.0), pname, HORIZONTAL_ALIGNMENT_LEFT, 148.0, 10, p_col)

			var st_frame: int = 2 if st_i == 0 else (3 if st_i == 1 else 5)
			if spr_img != null and spr_img.is_valid() and st_frame < spr_img.get_frame_count():
				var st_tex: Texture2D = spr_img.get_frame_texture(st_frame)
				if st_tex != null:
					draw_texture_rect(st_tex, Rect2(Vector2(227.0, ry - 1.0), st_tex.get_size()), false)
