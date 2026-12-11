class_name StageFlowUI
extends CanvasLayer

signal quick_play_requested
signal start_match_requested
signal open_meta_tab_requested(tab_index: int)
signal stage_action_toast(message: String)

const MODE_OPTIONS: Array[Dictionary] = [
	{"id": GameplayEnums.EGameMode.MODE_NORMAL, "label": "Thường (Cổ điển)"},
	{"id": GameplayEnums.EGameMode.MODE_MONSTER, "label": "Săn Quái vật (Boss)"},
	{"id": GameplayEnums.EGameMode.MODE_MONSTER_SEASON2, "label": "Quái vật Mùa 2"},
	{"id": GameplayEnums.EGameMode.MODE_RPG, "label": "Đột kích RPG"},
	{"id": GameplayEnums.EGameMode.MODE_ZOMBIE, "label": "Đại dịch Zombie"},
	{"id": GameplayEnums.EGameMode.MODE_IAM_BOSS, "label": "Ta là Trùm (Boss)"},
	{"id": GameplayEnums.EGameMode.MODE_GOLD_FLAG, "label": "Cướp Cờ Vàng"},
	{"id": GameplayEnums.EGameMode.MODE_CAPTAIN, "label": "Bảo vệ Đội trưởng"},
	{"id": GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT, "label": "Ném bóng tuyết"},
	{"id": GameplayEnums.EGameMode.MODE_SURVIVAL, "label": "Sinh tồn"},
	{"id": GameplayEnums.EGameMode.MODE_HEDGEHOG, "label": "Nhím xù lông"},
	{"id": GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT, "label": "Loạn chiến"},
	{"id": GameplayEnums.EGameMode.MODE_AI_BATTLE, "label": "Đấu Máy AI"},
	{"id": GameplayEnums.EGameMode.MODE_LADDER, "label": "Đấu Hạng (Ladder)"},
	{"id": GameplayEnums.EGameMode.MODE_PRACTICE, "label": "Tập luyện"},
]

const CHAR_IDS: Array[int] = [
	GameplayEnums.ECharacterId.CHAR_C00,
	GameplayEnums.ECharacterId.CHAR_C01,
	GameplayEnums.ECharacterId.CHAR_C02,
	GameplayEnums.ECharacterId.CHAR_C03,
	GameplayEnums.ECharacterId.CHAR_C04,
	GameplayEnums.ECharacterId.CHAR_C05,
	GameplayEnums.ECharacterId.CHAR_C06,
	GameplayEnums.ECharacterId.CHAR_C07,
]

var ctx: AppContext = null
var router: StageRouter = null
var catalog: CatalogDB = null
var available_maps: Array[String] = []

var _backdrop: Control = null
var _login_root: Control = null
var _server_root: Control = null
var _lobby_root: Control = null
var _prepare_root: Control = null
var _hidden_catch_root: Control = null

# Modal Popups (backed by real UIDialog pushed onto ctx.window_man)
var _map_modal_backdrop: ColorRect = null
var _map_modal_list: ItemList = null
var _map_modal_desc: Label = null
var _map_modal_theme_opt: OptionButton = null
var _filtered_maps: Array[String] = []
var _map_uidialog: UIDialog = null

const TEAM_DEFS: Array[Dictionary] = [
	{"id": GameplayEnums.ETeamColor.TEAM_RED, "name": "Đỏ", "short": "Đỏ", "color": Color(0.86, 0.22, 0.18), "bg": Color(1.0, 0.91, 0.90)},
	{"id": GameplayEnums.ETeamColor.TEAM_BLUE, "name": "Xanh dương", "short": "X.Dương", "color": Color(0.14, 0.46, 0.90), "bg": Color(0.88, 0.95, 1.0)},
	{"id": GameplayEnums.ETeamColor.TEAM_YELLOW, "name": "Vàng", "short": "Vàng", "color": Color(0.84, 0.64, 0.06), "bg": Color(1.0, 0.98, 0.84)},
	{"id": GameplayEnums.ETeamColor.TEAM_GREEN, "name": "Xanh lá", "short": "X.Lá", "color": Color(0.16, 0.66, 0.28), "bg": Color(0.88, 0.98, 0.90)},
	{"id": GameplayEnums.ETeamColor.TEAM_PURPLE, "name": "Tím", "short": "Tím", "color": Color(0.56, 0.24, 0.82), "bg": Color(0.95, 0.90, 1.0)},
	{"id": GameplayEnums.ETeamColor.TEAM_ORANGE, "name": "Cam", "short": "Cam", "color": Color(0.92, 0.46, 0.10), "bg": Color(1.0, 0.94, 0.86)},
	{"id": GameplayEnums.ETeamColor.TEAM_PINK, "name": "Hồng", "short": "Hồng", "color": Color(0.88, 0.30, 0.60), "bg": Color(1.0, 0.90, 0.96)},
	{"id": GameplayEnums.ETeamColor.TEAM_CYAN, "name": "Ngọc", "short": "Ngọc", "color": Color(0.08, 0.64, 0.72), "bg": Color(0.86, 0.98, 0.99)},
]

var _create_modal_backdrop: ColorRect = null
var _create_title_edit: LineEdit = null
var _create_password_edit: LineEdit = null
var _create_mode_opt: OptionButton = null
var _create_layout_preview_lbl: Label = null
var _create_uidialog: UIDialog = null

# Login controls (Original CLoginStage / CLoginStageChina 800x600 layout)
var _login_bg_rect: TextureRect = null
var _login_bg_frames: Array[Texture2D] = []
var _login_bg_anim_idx: int = 0
var _login_bg_anim_accum: float = 0.0
var _login_fallback_logo: PanelContainer = null
var _login_2p_guide_rect: TextureRect = null
var _login_table_rect: TextureRect = null
var _login_table_fallback: PanelContainer = null
var _login_table_fallback_p2_lbl: Label = null
var _login_has_bg_sprite: bool = false
var _login_has_table_sprite: bool = false
var _login_layout_is_china: bool = false
var _login_has_pw_btn_sprite: bool = false

var _mock_account_opt: OptionButton = null
var _p2_mock_opt: OptionButton = null
var _nick_edit: LineEdit = null
var _pass_edit: LineEdit = null
var _nick2_edit: LineEdit = null
var _pass2_edit: LineEdit = null
var _p2_row_box: VBoxContainer = null
var _btn_mode_1p: Button = null
var _btn_mode_2p: Button = null
var _btn_login_pw: Button = null
var _btn_login_new_id: Button = null
var _btn_login_ok: Button = null
var _btn_login_exit: Button = null
var _btn_login_helper_toggle: Button = null
var _login_helper_backdrop: ColorRect = null
var _login_error_panel: PanelContainer = null
var _login_scenario_lbl: Label = null
var _login_keymap_lbl: Label = null
var _login_error_lbl: Label = null
var _save_id_check: CheckBox = null

# Select Server controls
var _server_selected_idx: int = 0
var _server_cards_box: VBoxContainer = null
var _server_defs: Array[Dictionary] = [
	{"id": 1, "channel_id": 1, "type": StageEnums.EChannelType.CHANNEL_NOVICE, "sprite": "SelectServer/ChannelBalloonNovice", "variant": "green", "name": "Kênh Tân Thủ 01", "sub": "Dành cho người mới bắt đầu - Tốc độ chuẩn", "users": "28/200"},
	{"id": 2, "channel_id": 2, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServer/ChannelBalloonFree", "variant": "blue", "name": "Kênh Tự Do 01 (Cổ Điển)", "sub": "Tất cả chế độ PvP, Cướp Cờ, Zombie, Đội Trưởng", "users": "96/200"},
	{"id": 3, "channel_id": 3, "type": StageEnums.EChannelType.CHANNEL_LADDER, "sprite": "SelectServer/ChannelBalloonLadder", "variant": "gold", "name": "Kênh Đấu Hạng (Ladder)", "sub": "Thi đấu tính điểm xếp hạng mùa giải", "users": "42/200"},
	{"id": 4, "channel_id": 4, "type": StageEnums.EChannelType.CHANNEL_SPECIAL, "sprite": "SelectServer/ChannelBalloonSpecial", "variant": "purple", "name": "Kênh Săn Boss / RPG Raid", "sub": "Săn Quái vật Mùa 1, Mùa 2 (Sand King), Đột kích RPG", "users": "64/200"},
	{"id": 5, "channel_id": 5, "type": StageEnums.EChannelType.CHANNEL_EVENT, "sprite": "SelectServer/ChannelBalloonEvent", "variant": "orange", "name": "Kênh Sự Kiện & Mạng LAN (UDP)", "sub": "Tổ chức phòng chơi mạng nội bộ UDP :27015", "users": "15/200"},
]

# Lobby controls
var _lobby_channel_lbl: Label = null
var _lobby_rooms_grid: GridContainer = null
var _lobby_profile_portrait_slot: CenterContainer = null
var _lobby_profile_text: Label = null
var _chat_log_label: Label = null
var _chat_input: LineEdit = null

# Prepare Room controls
var _prepare_header_lbl: Label = null
var _prepare_layout_host: VBoxContainer = null
var _prepare_char_edit_slot: int = 0
var _prepare_char_toggle_row: HBoxContainer = null
var _prepare_btn_pick_p1: Button = null
var _prepare_btn_pick_p2: Button = null
var _prepare_char_grid: GridContainer = null
var _prepare_char_desc_lbl: Label = null
var _prepare_map_name_lbl: Label = null
var _prepare_map_desc_lbl: Label = null
var _prepare_mode_opt: OptionButton = null
var _prepare_info_lbl: Label = null
var _prepare_chat_log: Label = null
var _prepare_chat_input: LineEdit = null

# Hidden Catch controls
var _hc_status_label: Label = null
var _hc_buttons: Array[Button] = []
var _hc_secret_indices: Dictionary = {}

var _lobby_presets: Array[Dictionary] = [
	{"id": 101, "title": "Hải Tặc Cổ Điển", "mode": GameplayEnums.EGameMode.MODE_NORMAL, "map": "Patrit01", "bots": 1},
	{"id": 102, "title": "Săn Boss Golem", "mode": GameplayEnums.EGameMode.MODE_MONSTER, "map": "Patrit01", "bots": 1},
	{"id": 103, "title": "Đại Dịch Zombie", "mode": GameplayEnums.EGameMode.MODE_ZOMBIE, "map": "Village01", "bots": 3},
	{"id": 104, "title": "Cướp Cờ Vàng 4P", "mode": GameplayEnums.EGameMode.MODE_GOLD_FLAG, "map": "Camp01", "bots": 3},
	{"id": 105, "title": "Quái Vật Mùa 2", "mode": GameplayEnums.EGameMode.MODE_MONSTER_SEASON2, "map": "Forest01", "bots": 1},
	{"id": 106, "title": "Ta Là Trùm Boss", "mode": GameplayEnums.EGameMode.MODE_IAM_BOSS, "map": "Aqua01", "bots": 3},
]


func _ready() -> void:
	layer = 5
	CAOrigUI.ensure_locale_loaded()

	_backdrop = CAOrigUI.create_aquatic_backdrop(Vector2(800.0, 600.0))
	add_child(_backdrop)

	_build_login_screen()
	_build_server_screen()
	_build_lobby_screen()
	_build_prepare_screen()
	_build_hidden_catch_screen()
	_build_map_select_modal()
	_build_create_room_modal()


func _process(delta: float) -> void:
	if _login_root != null and _login_root.visible and _login_bg_frames.size() > 1 and _login_bg_rect != null:
		_login_bg_anim_accum += delta
		if _login_bg_anim_accum >= 0.14:
			_login_bg_anim_accum = 0.0
			_login_bg_anim_idx = (_login_bg_anim_idx + 1) % _login_bg_frames.size()
			_login_bg_rect.texture = _login_bg_frames[_login_bg_anim_idx]


func bind_runtime(p_ctx: AppContext, p_router: StageRouter, p_maps: Array[String], p_catalog: CatalogDB = null) -> void:
	ctx = p_ctx
	router = p_router
	catalog = p_catalog
	available_maps = p_maps.duplicate()
	if ctx != null and ctx.map_select_dlg != null:
		ctx.map_select_dlg.load_catalog(available_maps)
	if _nick_edit != null and ctx != null:
		_nick_edit.text = ctx.player_name
	if _nick2_edit != null and ctx != null:
		_nick2_edit.text = ctx.player2_name
	_refresh_login_assets()
	_populate_mock_account_options()
	_sync_login_mode_ui()
	_populate_map_theme_filter()
	refresh_for_stage(router.current_stage if router != null else null)


func has_open_modal() -> bool:
	return (
		(_map_modal_backdrop != null and _map_modal_backdrop.visible)
		or (_create_modal_backdrop != null and _create_modal_backdrop.visible)
		or (_login_helper_backdrop != null and _login_helper_backdrop.visible)
	)


func close_active_modal() -> void:
	_close_map_modal()
	_close_create_modal()
	_close_login_helper_modal()


func refresh_for_stage(stage: Stage) -> void:
	close_active_modal()
	if stage == null:
		visible = false
		return
	var sid: int = stage.stage_id
	var show_flow: bool = (sid != StageEnums.EStageId.STAGE_GAME)
	visible = show_flow
	if _backdrop != null:
		_backdrop.visible = show_flow and not (sid == StageEnums.EStageId.STAGE_LOGIN and _login_has_bg_sprite)
	if _login_root != null:
		_login_root.visible = (sid == StageEnums.EStageId.STAGE_LOGIN)
	if _server_root != null:
		_server_root.visible = (sid == StageEnums.EStageId.STAGE_SELECT_SERVER)
	if _lobby_root != null:
		_lobby_root.visible = (sid == StageEnums.EStageId.STAGE_LOBBY)
	if _prepare_root != null:
		_prepare_root.visible = (sid == StageEnums.EStageId.STAGE_PREPARE)
	if _hidden_catch_root != null:
		_hidden_catch_root.visible = (sid == StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME)

	if sid == StageEnums.EStageId.STAGE_LOGIN:
		_sync_login_mode_ui()
	elif sid == StageEnums.EStageId.STAGE_SELECT_SERVER:
		_refresh_server_screen(stage as SelectServerStage)
	elif sid == StageEnums.EStageId.STAGE_LOBBY:
		_refresh_lobby_screen(stage as LobbyStage)
	elif sid == StageEnums.EStageId.STAGE_PREPARE:
		_refresh_prepare_screen(stage as PrepareStage)
	elif sid == StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME:
		_refresh_hidden_catch_screen(stage as HiddenCatchGameStage)


# ==============================================================================
# 1. LOGIN SCREEN (Original CLoginStage / CLoginStageChina 800x600 Layout)
#    Assets: Client/Assets/fx/LoginStage/
#      - CAStage            : (0, 0) 800x600 stage backdrop
#      - Dlg2PGuide         : (169, 91) 2P guide banner (2P mode only)
#      - Lo_LogTable00      : (188, 411) 1P login table  [China: Lo_LoginTable00 @ (172, 393)]
#      - Lo_LogTable01      : (142, 411) 2P login table  [China: Lo_LoginTable01 @ (95, 393)]
#      - Lo_Bt1P (6004)     : 1P (194, 435) / 2P (149, 435) [China: (178, 420) / (101, 420)]
#      - Lo_Bt2P (6005)     : 1P (529, 435) / 2P (574, 435) [China: (538, 420) / (615, 420)]
#      - Edit P1 ID (6000)  : 1P (408, 466) / 2P (363, 466) [China: (403, 478) / (286, 478)]
#      - Edit P1 PW (6002)  : 1P (408, 491) / 2P (363, 491) [China: (403, 503) / (286, 503)]
#      - Edit P2 ID (6001)  : 2P (456, 466)                 [China: (488, 478)]
#      - Edit P2 PW (6003)  : 2P (456, 491)                 [China: (488, 503)]
#      - Lo_BtLogPw (1005)  : (187, 558)
#      - Lo_BtLogNewId(1001): (296, 558) [China: (240, 556)]
#      - Lo_BtLogOk (1002)  : (405, 558) [China: (350, 556)]
#      - Lo_BtLogExit (1003): (514, 558) [China: (460, 556)]
# ==============================================================================
func _build_login_screen() -> void:
	_login_root = Control.new()
	_login_root.position = Vector2.ZERO
	_login_root.size = Vector2(800.0, 600.0)
	add_child(_login_root)

	# 1. Original full-screen backdrop (LoginStage/CAStage @ 0,0)
	_login_bg_rect = TextureRect.new()
	_login_bg_rect.position = Vector2.ZERO
	_login_bg_rect.size = Vector2(800.0, 600.0)
	_login_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_login_bg_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_login_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_login_bg_rect.visible = false
	_login_root.add_child(_login_bg_rect)

	# Fallback logo banner (ONLY visible when LoginStage/CAStage PNG is not unpacked)
	_login_fallback_logo = PanelContainer.new()
	_login_fallback_logo.position = Vector2(180.0, 72.0)
	_login_fallback_logo.size = Vector2(440.0, 84.0)
	_login_fallback_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_login_fallback_logo.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.08, 0.44, 0.88, 0.90), Color(1.0, 0.86, 0.22), 18, 4, 12, 8, 6))
	_login_root.add_child(_login_fallback_logo)

	var logo_vb := VBoxContainer.new()
	logo_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	_login_fallback_logo.add_child(logo_vb)

	var logo_title := Label.new()
	logo_title.text = "BOOM ONLINE"
	logo_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(logo_title, 30, Color(1.0, 0.90, 0.20))
	logo_vb.add_child(logo_title)

	var logo_sub := Label.new()
	logo_sub.text = "CRAZY ARCADE — LoginStage"
	logo_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(logo_sub, 12, Color(0.88, 0.97, 1.0))
	logo_vb.add_child(logo_sub)

	# 2. Original 2P guide banner (LoginStage/Dlg2PGuide @ 169, 91 in 2P mode)
	_login_2p_guide_rect = TextureRect.new()
	_login_2p_guide_rect.position = Vector2(169.0, 91.0)
	_login_2p_guide_rect.stretch_mode = TextureRect.STRETCH_KEEP
	_login_2p_guide_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_login_2p_guide_rect.visible = false
	_login_root.add_child(_login_2p_guide_rect)

	# 3. Fallback login table container (ONLY visible if Lo_LogTable00/Lo_LoginTable00 PNG is missing)
	_login_table_fallback = PanelContainer.new()
	_login_table_fallback.position = Vector2(188.0, 411.0)
	_login_table_fallback.size = Vector2(424.0, 126.0)
	_login_table_fallback.mouse_filter = Control.MOUSE_FILTER_IGNORE
	CAOrigUI.style_dialog_panel(_login_table_fallback)
	_login_root.add_child(_login_table_fallback)

	var fb_labels := Control.new()
	fb_labels.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_login_table_fallback.add_child(fb_labels)

	var fb_id_lbl := Label.new()
	fb_id_lbl.text = "ID:"
	fb_id_lbl.position = Vector2(148.0, 42.0)
	CAOrigUI.style_label_title(fb_id_lbl, 13, Color(1.0, 0.98, 0.88))
	fb_labels.add_child(fb_id_lbl)

	var fb_pw_lbl := Label.new()
	fb_pw_lbl.text = "PW:"
	fb_pw_lbl.position = Vector2(142.0, 67.0)
	CAOrigUI.style_label_title(fb_pw_lbl, 13, Color(1.0, 0.98, 0.88))
	fb_labels.add_child(fb_pw_lbl)

	_login_table_fallback_p2_lbl = Label.new()
	_login_table_fallback_p2_lbl.text = "1P  |  2P"
	_login_table_fallback_p2_lbl.position = Vector2(180.0, 14.0)
	_login_table_fallback_p2_lbl.visible = false
	CAOrigUI.style_label_title(_login_table_fallback_p2_lbl, 12, Color(1.0, 0.92, 0.45))
	fb_labels.add_child(_login_table_fallback_p2_lbl)

	# 4. Original login table sprite (LoginStage/Lo_LogTable00 & Lo_LogTable01)
	_login_table_rect = TextureRect.new()
	_login_table_rect.position = Vector2(188.0, 411.0)
	_login_table_rect.stretch_mode = TextureRect.STRETCH_KEEP
	_login_table_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_login_table_rect.visible = false
	_login_root.add_child(_login_table_rect)

	# 5. Original 1P / 2P mode buttons (Lo_Bt1P = 6004, Lo_Bt2P = 6005)
	_btn_mode_1p = Button.new()
	_btn_mode_1p.position = Vector2(194.0, 435.0)
	_btn_mode_1p.pressed.connect(func() -> void:
		if ctx != null:
			ctx.set_local_player_count(1)
		_sync_login_mode_ui()
	)
	_login_root.add_child(_btn_mode_1p)

	_btn_mode_2p = Button.new()
	_btn_mode_2p.position = Vector2(529.0, 435.0)
	_btn_mode_2p.pressed.connect(func() -> void:
		if ctx != null:
			ctx.set_local_player_count(2)
		_sync_login_mode_ui()
	)
	_login_root.add_child(_btn_mode_2p)

	# 6. Original CUIEdit inputs (6000 P1 ID, 6002 P1 PW, 6001 P2 ID, 6003 P2 PW)
	_nick_edit = LineEdit.new()
	_nick_edit.text = "test01"
	_nick_edit.max_length = 24
	_nick_edit.placeholder_text = "ID"
	_nick_edit.text_submitted.connect(func(_t: String) -> void: _on_login_pressed())
	_nick_edit.gui_input.connect(func(ev: InputEvent) -> void: _on_login_edit_gui_input(ev, _nick_edit))
	_login_root.add_child(_nick_edit)

	_pass_edit = LineEdit.new()
	_pass_edit.text = "123456"
	_pass_edit.max_length = 24
	_pass_edit.secret = true
	_pass_edit.placeholder_text = "******"
	_pass_edit.text_submitted.connect(func(_t: String) -> void: _on_login_pressed())
	_pass_edit.gui_input.connect(func(ev: InputEvent) -> void: _on_login_edit_gui_input(ev, _pass_edit))
	_login_root.add_child(_pass_edit)

	_nick2_edit = LineEdit.new()
	_nick2_edit.text = "test02"
	_nick2_edit.max_length = 24
	_nick2_edit.placeholder_text = "ID 2P"
	_nick2_edit.visible = false
	_nick2_edit.text_submitted.connect(func(_t: String) -> void: _on_login_pressed())
	_nick2_edit.gui_input.connect(func(ev: InputEvent) -> void: _on_login_edit_gui_input(ev, _nick2_edit))
	_login_root.add_child(_nick2_edit)

	_pass2_edit = LineEdit.new()
	_pass2_edit.text = "123456"
	_pass2_edit.max_length = 24
	_pass2_edit.secret = true
	_pass2_edit.placeholder_text = "******"
	_pass2_edit.visible = false
	_pass2_edit.text_submitted.connect(func(_t: String) -> void: _on_login_pressed())
	_pass2_edit.gui_input.connect(func(ev: InputEvent) -> void: _on_login_edit_gui_input(ev, _pass2_edit))
	_login_root.add_child(_pass2_edit)

	# 7. Original bottom action buttons: Lo_BtLogPw (1005), Lo_BtLogNewId (1001), Lo_BtLogOk (1002), Lo_BtLogExit (1003)
	_btn_login_pw = Button.new()
	_btn_login_pw.position = Vector2(187.0, 558.0)
	_btn_login_pw.visible = false
	_btn_login_pw.pressed.connect(func() -> void:
		_show_login_notice("Mật khẩu mặc định tài khoản ảo test01..test10 là: 123456 (hoặc nhấn 'Tạo TK / TK Test')")
	)
	_login_root.add_child(_btn_login_pw)

	_btn_login_new_id = Button.new()
	_btn_login_new_id.position = Vector2(296.0, 558.0)
	_btn_login_new_id.pressed.connect(_open_login_helper_modal)
	_login_root.add_child(_btn_login_new_id)

	_btn_login_ok = Button.new()
	_btn_login_ok.position = Vector2(405.0, 558.0)
	_btn_login_ok.pressed.connect(_on_login_pressed)
	_login_root.add_child(_btn_login_ok)

	_btn_login_exit = Button.new()
	_btn_login_exit.position = Vector2(514.0, 558.0)
	_btn_login_exit.pressed.connect(func() -> void:
		if get_tree() != null:
			get_tree().quit()
	)
	_login_root.add_child(_btn_login_exit)

	# 8. Compact floating error/notice banner above the login table (hidden by default)
	_login_error_panel = PanelContainer.new()
	_login_error_panel.position = Vector2(150.0, 366.0)
	_login_error_panel.size = Vector2(500.0, 32.0)
	_login_error_panel.visible = false
	_login_error_panel.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.08, 0.14, 0.28, 0.90), Color(1.0, 0.78, 0.24), 8, 2, 10, 4, 2))
	_login_root.add_child(_login_error_panel)

	_login_error_lbl = Label.new()
	_login_error_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_login_error_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_login_error_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_login_error_lbl, 12, Color(1.0, 0.90, 0.56))
	_login_error_panel.add_child(_login_error_lbl)

	# 9. Unobtrusive corner trigger for Offline Mock Accounts & Quick Play modal
	_btn_login_helper_toggle = Button.new()
	_btn_login_helper_toggle.text = "TK Test / Chơi nhanh"
	_btn_login_helper_toggle.position = Vector2(648.0, 8.0)
	_btn_login_helper_toggle.size = Vector2(144.0, 24.0)
	_btn_login_helper_toggle.add_theme_font_size_override("font_size", 11)
	_btn_login_helper_toggle.add_theme_stylebox_override("normal", CAOrigUI.make_box(Color(0.06, 0.22, 0.48, 0.72), Color(0.56, 0.84, 1.0, 0.85), 6, 1, 6, 2, 0))
	_btn_login_helper_toggle.add_theme_stylebox_override("hover", CAOrigUI.make_box(Color(0.12, 0.36, 0.70, 0.90), Color(1.0, 0.86, 0.28), 6, 1, 6, 2, 0))
	_btn_login_helper_toggle.add_theme_stylebox_override("pressed", CAOrigUI.make_box(Color(0.05, 0.18, 0.40, 0.95), Color(1.0, 0.86, 0.28), 6, 1, 6, 2, 0))
	_btn_login_helper_toggle.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))
	_btn_login_helper_toggle.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_btn_login_helper_toggle.pressed.connect(_open_login_helper_modal)
	_login_root.add_child(_btn_login_helper_toggle)

	# 10. Toggleable Offline Mock Account & Quick Play Helper Modal (hidden by default)
	_build_login_helper_modal()
	_refresh_login_assets()
	_sync_login_mode_ui()


func _build_login_helper_modal() -> void:
	_login_helper_backdrop = ColorRect.new()
	_login_helper_backdrop.position = Vector2.ZERO
	_login_helper_backdrop.size = Vector2(800.0, 600.0)
	_login_helper_backdrop.color = Color(0.02, 0.08, 0.18, 0.56)
	_login_helper_backdrop.visible = false
	_login_root.add_child(_login_helper_backdrop)

	var dlg := PanelContainer.new()
	dlg.position = Vector2(150.0, 120.0)
	dlg.size = Vector2(500.0, 336.0)
	CAOrigUI.style_dialog_panel(dlg)
	_login_helper_backdrop.add_child(dlg)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	dlg.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("TÀI KHOẢN TEST OFFLINE & CHƠI NHANH", Callable(self, "_close_login_helper_modal")))

	var inner := PanelContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(inner)
	vb.add_child(inner)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 6)
	inner.add_child(ivb)

	var lbl_mock := Label.new()
	lbl_mock.text = "Chọn nhanh tài khoản ảo P1 (data/mock_accounts.json):"
	CAOrigUI.style_label_body(lbl_mock, 12, Color(0.10, 0.34, 0.72))
	ivb.add_child(lbl_mock)

	_mock_account_opt = OptionButton.new()
	_mock_account_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mock_account_opt.custom_minimum_size = Vector2(0.0, 28.0)
	_mock_account_opt.item_selected.connect(_on_mock_account_selected)
	ivb.add_child(_mock_account_opt)

	_p2_row_box = VBoxContainer.new()
	_p2_row_box.add_theme_constant_override("separation", 4)
	_p2_row_box.visible = false
	ivb.add_child(_p2_row_box)

	var lbl_id2 := Label.new()
	lbl_id2.text = "Chọn nhanh tài khoản ảo P2 (Chế độ 2P cùng máy):"
	CAOrigUI.style_label_body(lbl_id2, 12, Color(0.10, 0.36, 0.78))
	_p2_row_box.add_child(lbl_id2)

	_p2_mock_opt = OptionButton.new()
	_p2_mock_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_p2_mock_opt.custom_minimum_size = Vector2(0.0, 28.0)
	_p2_mock_opt.item_selected.connect(_on_p2_mock_selected)
	_p2_row_box.add_child(_p2_mock_opt)

	_login_scenario_lbl = Label.new()
	_login_scenario_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_login_scenario_lbl, 11, Color(0.16, 0.42, 0.16))
	ivb.add_child(_login_scenario_lbl)

	_login_keymap_lbl = Label.new()
	_login_keymap_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_login_keymap_lbl, 11, Color(0.10, 0.34, 0.64))
	ivb.add_child(_login_keymap_lbl)

	_save_id_check = CheckBox.new()
	_save_id_check.text = "Lưu tên tài khoản cho lần sau"
	_save_id_check.button_pressed = true
	_save_id_check.add_theme_color_override("font_color", CAOrigUI.COL_TEXT_NAVY)
	ivb.add_child(_save_id_check)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 8)
	vb.add_child(btn_row)

	var btn_apply := Button.new()
	btn_apply.text = "ÁP DỤNG & ĐĂNG NHẬP"
	btn_apply.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_apply.custom_minimum_size = Vector2(0.0, 34.0)
	CAOrigUI.style_button(btn_apply, "gold")
	btn_apply.pressed.connect(func() -> void:
		_close_login_helper_modal()
		_on_login_pressed()
	)
	btn_row.add_child(btn_apply)

	var btn_quick := Button.new()
	btn_quick.text = "CHƠI NGAY OFFLINE"
	btn_quick.custom_minimum_size = Vector2(170.0, 34.0)
	CAOrigUI.style_button(btn_quick, "green")
	btn_quick.pressed.connect(func() -> void:
		_close_login_helper_modal()
		_on_quick_play_pressed()
	)
	btn_row.add_child(btn_quick)


func _open_login_helper_modal() -> void:
	if _login_helper_backdrop != null:
		_login_helper_backdrop.visible = true


func _close_login_helper_modal() -> void:
	if _login_helper_backdrop != null:
		_login_helper_backdrop.visible = false


func _show_login_notice(msg: String) -> void:
	if _login_error_lbl != null:
		_login_error_lbl.text = msg
		_login_error_lbl.visible = true
	if _login_error_panel != null:
		_login_error_panel.visible = true


func _hide_login_notice() -> void:
	if _login_error_lbl != null:
		_login_error_lbl.visible = false
	if _login_error_panel != null:
		_login_error_panel.visible = false


func _on_login_edit_gui_input(ev: InputEvent, source: LineEdit) -> void:
	if not (ev is InputEventKey):
		return
	var kev: InputEventKey = ev as InputEventKey
	if not kev.pressed or kev.echo:
		return
	var is_2p: bool = ctx != null and ctx.is_two_player_mode()
	var chain: Array[LineEdit] = [_nick_edit, _pass_edit]
	if is_2p and _nick2_edit != null and _pass2_edit != null:
		chain.append(_nick2_edit)
		chain.append(_pass2_edit)
	var cur_i: int = chain.find(source)
	if cur_i < 0:
		return
	# Original CLoginStage::OnKeyDown (0x008517E0): VK_UP (38) / VK_DOWN (40) cycle fields
	if kev.keycode == KEY_DOWN:
		var nxt: LineEdit = chain[(cur_i + 1) % chain.size()]
		if nxt != null:
			nxt.grab_focus()
		get_viewport().set_input_as_handled()
	elif kev.keycode == KEY_UP:
		var prv: LineEdit = chain[(cur_i - 1 + chain.size()) % chain.size()]
		if prv != null:
			prv.grab_focus()
		get_viewport().set_input_as_handled()


func _refresh_login_assets() -> void:
	if _login_root == null:
		return
	_login_bg_frames.clear()
	_login_bg_anim_idx = 0
	_login_bg_anim_accum = 0.0
	_login_has_bg_sprite = false
	_login_has_table_sprite = false
	_login_layout_is_china = false
	_login_has_pw_btn_sprite = false

	# 1. Stage background: LoginStage/CAStage (fallback LoginStage/CAStage_Renew)
	var bg_vis: Dictionary = CAOrigUI.try_load_orig_visual_candidates(catalog, [
		"LoginStage/CAStage",
		"LoginStage/CAStage_Renew",
	], 0)
	var bg_tex: Texture2D = bg_vis.get("texture", null) as Texture2D
	if bg_tex != null and _login_bg_rect != null:
		_login_has_bg_sprite = true
		var bg_path: String = str(bg_vis.get("path", "LoginStage/CAStage"))
		var fcount: int = catalog.get_sprite_frame_count(bg_path) if catalog != null else 1
		for fi in range(maxi(1, mini(fcount, 32))):
			var ft: Texture2D = CAOrigUI.try_load_orig_texture(catalog, bg_path, fi)
			if ft != null:
				_login_bg_frames.append(ft)
		_login_bg_rect.texture = bg_tex
		_login_bg_rect.visible = true
	elif _login_bg_rect != null:
		_login_bg_rect.visible = false

	if _login_fallback_logo != null:
		_login_fallback_logo.visible = not _login_has_bg_sprite

	# 2. Detect standard CLoginStage (Lo_LogTable00) vs CLoginStageChina (Lo_LoginTable00)
	var std_t0: Dictionary = CAOrigUI.try_load_orig_visual(catalog, "LoginStage/Lo_LogTable00", 0)
	var cn_t0: Dictionary = CAOrigUI.try_load_orig_visual(catalog, "LoginStage/Lo_LoginTable00", 0)
	if not std_t0.is_empty():
		_login_has_table_sprite = true
		_login_layout_is_china = false
	elif not cn_t0.is_empty():
		_login_has_table_sprite = true
		_login_layout_is_china = true
	else:
		_login_has_table_sprite = false
		_login_layout_is_china = false

	# 3. 2P Guide banner (LoginStage/Dlg2PGuide @ 169, 91)
	if _login_2p_guide_rect != null:
		var gvis: Dictionary = CAOrigUI.try_load_orig_visual_candidates(catalog, [
			"LoginStage/Dlg2PGuide",
			"LoginStage/Dlg_2PGuide",
		], 0)
		var gtex: Texture2D = gvis.get("texture", null) as Texture2D
		if gtex != null:
			var goff: Vector2 = gvis.get("offset", Vector2.ZERO) as Vector2
			_login_2p_guide_rect.texture = gtex
			_login_2p_guide_rect.size = gtex.get_size()
			_login_2p_guide_rect.position = Vector2(169.0, 91.0) + goff
		else:
			_login_2p_guide_rect.texture = null

	# 4. Bottom action buttons (exact CLoginStage / CLoginStageChina positions)
	var pos_pw := Vector2(187.0, 558.0)
	var pos_new := Vector2(240.0, 556.0) if _login_layout_is_china else Vector2(296.0, 558.0)
	var pos_ok := Vector2(350.0, 556.0) if _login_layout_is_china else Vector2(405.0, 558.0)
	var pos_exit := Vector2(460.0, 556.0) if _login_layout_is_china else Vector2(514.0, 558.0)

	if _btn_login_pw != null:
		_login_has_pw_btn_sprite = CAOrigUI.apply_orig_sprite_button(
			_btn_login_pw, catalog,
			["LoginStage/Lo_BtLogPw", "LoginStage/Lo_BtFindPw"],
			"Quên MK", Vector2(98.0, 30.0), "blue", pos_pw, true
		)
		_btn_login_pw.visible = _login_has_pw_btn_sprite and not _login_layout_is_china

	if _btn_login_new_id != null:
		CAOrigUI.apply_orig_sprite_button(
			_btn_login_new_id, catalog,
			["LoginStage/Lo_BtLogNewId"],
			"Tài khoản", Vector2(98.0, 30.0), "blue", pos_new, true
		)

	if _btn_login_ok != null:
		CAOrigUI.apply_orig_sprite_button(
			_btn_login_ok, catalog,
			["LoginStage/Lo_BtLogOk"],
			"Đăng nhập", Vector2(98.0, 30.0), "gold", pos_ok, true
		)

	if _btn_login_exit != null:
		CAOrigUI.apply_orig_sprite_button(
			_btn_login_exit, catalog,
			["LoginStage/Lo_BtLogExit"],
			"Thoát", Vector2(98.0, 30.0), "red", pos_exit, true
		)

	# 5. Style input boxes (transparent over original sprite slots, crisp white box in fallback)
	for le: LineEdit in [_nick_edit, _pass_edit, _nick2_edit, _pass2_edit]:
		if le != null:
			CAOrigUI.style_orig_transparent_edit(le, _login_has_table_sprite, 12)


func _populate_mock_account_options() -> void:
	if _mock_account_opt == null or _p2_mock_opt == null or ctx == null or ctx.mock_accounts == null:
		return
	_mock_account_opt.clear()
	_p2_mock_opt.clear()
	_mock_account_opt.add_item("-- Nhập tay (Tài khoản Khách) --", 0)
	_p2_mock_opt.add_item("-- Nhập tay P2 --", 0)
	var accs: Array[Dictionary] = ctx.mock_accounts.accounts
	for i in range(accs.size()):
		var a: Dictionary = accs[i]
		var aid: String = str(a.get("account_id", ""))
		var nick: String = str(a.get("nickname", aid))
		var prof: Dictionary = a.get("profile", {}) as Dictionary
		var lvl: int = int(prof.get("level", 1))
		var role_tag: String = "[BỊ KHÓA]" if bool(a.get("banned", false)) else ("Lv.%d • %s" % [lvl, str(a.get("role", "PLAYER"))])
		var label: String = "%s — %s (%s)" % [aid, nick, role_tag]
		_mock_account_opt.add_item(label, i + 1)
		if not bool(a.get("banned", false)):
			_p2_mock_opt.add_item(label, i + 1)
	if accs.size() >= 1:
		_mock_account_opt.select(1)
		_on_mock_account_selected(1)
	if _p2_mock_opt.item_count >= 3:
		_p2_mock_opt.select(2)
		_on_p2_mock_selected(2)


func _on_mock_account_selected(idx: int) -> void:
	_hide_login_notice()
	if idx <= 0 or ctx == null or ctx.mock_accounts == null:
		if _login_scenario_lbl != null:
			_login_scenario_lbl.text = "Kịch bản: Tự do nhập tên bất kỳ để vào chế độ Khách (không cần mật khẩu)."
		return
	var acc_idx: int = _mock_account_opt.get_item_id(idx) - 1
	if acc_idx < 0 or acc_idx >= ctx.mock_accounts.accounts.size():
		return
	var a: Dictionary = ctx.mock_accounts.accounts[acc_idx]
	if _nick_edit != null:
		_nick_edit.text = str(a.get("account_id", ""))
	if _pass_edit != null:
		_pass_edit.text = str(a.get("password", "123456"))
	if _login_scenario_lbl != null:
		_login_scenario_lbl.text = "Kịch bản (%s): %s" % [str(a.get("nickname", "")), str(a.get("test_scenario", ""))]


func _on_p2_mock_selected(idx: int) -> void:
	if idx <= 0 or ctx == null or ctx.mock_accounts == null or _p2_mock_opt == null:
		return
	var acc_idx: int = _p2_mock_opt.get_item_id(idx) - 1
	if acc_idx < 0 or acc_idx >= ctx.mock_accounts.accounts.size():
		return
	var a: Dictionary = ctx.mock_accounts.accounts[acc_idx]
	if _nick2_edit != null:
		_nick2_edit.text = str(a.get("account_id", ""))
	if _pass2_edit != null:
		_pass2_edit.text = str(a.get("password", "123456"))


func _sync_login_mode_ui() -> void:
	var is_2p: bool = ctx != null and ctx.is_two_player_mode()

	# 1. Login Table Sprite (Lo_LogTable00 / Lo_LogTable01 or China Lo_LoginTable00 / Lo_LoginTable01)
	var table_pos: Vector2
	var table_candidates: Array[String]
	if _login_layout_is_china:
		table_pos = Vector2(95.0, 393.0) if is_2p else Vector2(172.0, 393.0)
		table_candidates = ["LoginStage/Lo_LoginTable01", "LoginStage/Lo_LogTable01"] if is_2p else ["LoginStage/Lo_LoginTable00", "LoginStage/Lo_LogTable00"]
	else:
		table_pos = Vector2(142.0, 411.0) if is_2p else Vector2(188.0, 411.0)
		table_candidates = ["LoginStage/Lo_LogTable01", "LoginStage/Lo_LoginTable01"] if is_2p else ["LoginStage/Lo_LogTable00", "LoginStage/Lo_LoginTable00"]

	var tvis: Dictionary = CAOrigUI.try_load_orig_visual_candidates(catalog, table_candidates, 0)
	var ttex: Texture2D = tvis.get("texture", null) as Texture2D
	if ttex != null and _login_table_rect != null:
		var toff: Vector2 = tvis.get("offset", Vector2.ZERO) as Vector2
		_login_table_rect.texture = ttex
		_login_table_rect.size = ttex.get_size()
		_login_table_rect.position = table_pos + toff
		_login_table_rect.visible = true
		if _login_table_fallback != null:
			_login_table_fallback.visible = false
	else:
		if _login_table_rect != null:
			_login_table_rect.visible = false
		if _login_table_fallback != null:
			_login_table_fallback.visible = true
			_login_table_fallback.position = Vector2(142.0, 411.0) if is_2p else Vector2(188.0, 411.0)
			_login_table_fallback.size = Vector2(516.0, 126.0) if is_2p else Vector2(424.0, 126.0)
		if _login_table_fallback_p2_lbl != null:
			_login_table_fallback_p2_lbl.visible = is_2p

	# 2. 2P Guide overlay (LoginStage/Dlg2PGuide @ 169, 91)
	if _login_2p_guide_rect != null:
		_login_2p_guide_rect.visible = is_2p and (_login_2p_guide_rect.texture != null)

	# 3. 1P / 2P Toggle Buttons (Lo_Bt1P / Lo_Bt2P) — active tab is disabled (frame 3) just like original sub_850DEA
	var pos_bt1p: Vector2
	var pos_bt2p: Vector2
	if _login_layout_is_china:
		pos_bt1p = Vector2(101.0, 420.0) if is_2p else Vector2(178.0, 420.0)
		pos_bt2p = Vector2(615.0, 420.0) if is_2p else Vector2(538.0, 420.0)
	else:
		pos_bt1p = Vector2(149.0, 435.0) if is_2p else Vector2(194.0, 435.0)
		pos_bt2p = Vector2(574.0, 435.0) if is_2p else Vector2(529.0, 435.0)

	if _btn_mode_1p != null:
		var has_1p: bool = CAOrigUI.apply_orig_sprite_button(
			_btn_mode_1p, catalog, ["LoginStage/Lo_Bt1P"],
			"1P", Vector2(72.0, 56.0), "gold" if not is_2p else "blue", pos_bt1p, true
		)
		_btn_mode_1p.disabled = not is_2p
		if not has_1p:
			_btn_mode_1p.text = "★ 1P" if not is_2p else "1P"

	if _btn_mode_2p != null:
		var has_2p: bool = CAOrigUI.apply_orig_sprite_button(
			_btn_mode_2p, catalog, ["LoginStage/Lo_Bt2P"],
			"2P", Vector2(72.0, 56.0), "gold" if is_2p else "blue", pos_bt2p, true
		)
		_btn_mode_2p.disabled = is_2p
		if not has_2p:
			_btn_mode_2p.text = "★ 2P" if is_2p else "2P"

	# 4. Exact EditBox positions & sizes (Original 84x12, padded slightly to 88x18 for Godot 12px font metrics)
	var edit_sz := Vector2(88.0, 18.0)
	var edit_pad := Vector2(-2.0, -3.0)
	var p1_id_pos: Vector2
	var p1_pw_pos: Vector2
	var p2_id_pos: Vector2
	var p2_pw_pos: Vector2
	if _login_layout_is_china:
		p1_id_pos = Vector2(286.0, 478.0) if is_2p else Vector2(403.0, 478.0)
		p1_pw_pos = Vector2(286.0, 503.0) if is_2p else Vector2(403.0, 503.0)
		p2_id_pos = Vector2(488.0, 478.0)
		p2_pw_pos = Vector2(488.0, 503.0)
	else:
		p1_id_pos = Vector2(363.0, 466.0) if is_2p else Vector2(408.0, 466.0)
		p1_pw_pos = Vector2(363.0, 491.0) if is_2p else Vector2(408.0, 491.0)
		p2_id_pos = Vector2(456.0, 466.0)
		p2_pw_pos = Vector2(456.0, 491.0)

	if _nick_edit != null:
		_nick_edit.position = p1_id_pos + edit_pad
		_nick_edit.size = edit_sz
		_nick_edit.visible = true
	if _pass_edit != null:
		_pass_edit.position = p1_pw_pos + edit_pad
		_pass_edit.size = edit_sz
		_pass_edit.visible = true
	if _nick2_edit != null:
		_nick2_edit.position = p2_id_pos + edit_pad
		_nick2_edit.size = edit_sz
		_nick2_edit.visible = is_2p
	if _pass2_edit != null:
		_pass2_edit.position = p2_pw_pos + edit_pad
		_pass2_edit.size = edit_sz
		_pass2_edit.visible = is_2p

	# 5. Update helper modal 2P section & keymap hint
	if _p2_row_box != null:
		_p2_row_box.visible = is_2p
	if _login_keymap_lbl != null:
		if is_2p:
			_login_keymap_lbl.text = "Phím 2P tách đôi: P1 (WASD + Space/LShift + 1~6) | P2 (↑↓←→ + Enter/RShift + 7~=)"
		else:
			_login_keymap_lbl.text = "Phím 1P: Mũi tên / WASD đi | Space đặt bom | Shift/E/Ctrl dùng đồ | 1~6 túi đồ | Q kỹ năng"


# ==============================================================================
# 2. SELECT SERVER / CHANNEL SCREEN (800x600)
# ==============================================================================
func _build_server_screen() -> void:
	_server_root = Control.new()
	_server_root.size = Vector2(800.0, 600.0)
	add_child(_server_root)

	var frame := PanelContainer.new()
	frame.position = Vector2(48.0, 26.0)
	frame.size = Vector2(704.0, 548.0)
	CAOrigUI.style_dialog_panel(frame, catalog, "SelectServer/Bg")
	_server_root.add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("CHỌN MÁY CHỦ & KÊNH THI ĐẤU", Callable(self, "_on_server_back_to_login")))

	# Mode banner row matching SelectServer/ModeSelectImg_Normal_CA & HC
	var mode_row := HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 10)
	vb.add_child(mode_row)

	var btn_ca := Button.new()
	btn_ca.text = "BOOM CỔ ĐIỂN (15 Chế độ đấu)"
	btn_ca.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_ca.custom_minimum_size = Vector2(0.0, 42.0)
	CAOrigUI.style_button(btn_ca, "blue", catalog, "SelectServer/ModeSelectImg_Normal_CA")
	btn_ca.pressed.connect(func() -> void: _enter_channel_by_idx(_server_selected_idx))
	mode_row.add_child(btn_ca)

	var btn_hc := Button.new()
	btn_hc.text = "TRUY TÌM ẨN SỐ (Hidden Catch)"
	btn_hc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_hc.custom_minimum_size = Vector2(0.0, 42.0)
	CAOrigUI.style_button(btn_hc, "purple", catalog, "SelectServer/ModeSelectImg_Normal_HC")
	btn_hc.pressed.connect(_on_hidden_catch_pressed)
	mode_row.add_child(btn_hc)

	var inner := PanelContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(inner)
	vb.add_child(inner)

	_server_cards_box = VBoxContainer.new()
	_server_cards_box.add_theme_constant_override("separation", 8)
	inner.add_child(_server_cards_box)

	var bottom_row := HBoxContainer.new()
	bottom_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom_row.add_theme_constant_override("separation", 12)
	vb.add_child(bottom_row)

	var btn_enter := Button.new()
	btn_enter.text = "VÀO SẢNH CHỜ"
	btn_enter.custom_minimum_size = Vector2(200.0, 40.0)
	CAOrigUI.style_button(btn_enter, "gold")
	btn_enter.pressed.connect(func() -> void: _enter_channel_by_idx(_server_selected_idx))
	bottom_row.add_child(btn_enter)

	var btn_back := Button.new()
	btn_back.text = "QUAY LẠI ĐĂNG NHẬP"
	btn_back.custom_minimum_size = Vector2(180.0, 40.0)
	CAOrigUI.style_button(btn_back, "red")
	btn_back.pressed.connect(func() -> void:
		if router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_LOGIN)
	)
	bottom_row.add_child(btn_back)


# ==============================================================================
# 3. LOBBY SCREEN (800x600 Classic Boom Online Layout)
# ==============================================================================
func _build_lobby_screen() -> void:
	_lobby_root = Control.new()
	_lobby_root.size = Vector2(800.0, 600.0)
	add_child(_lobby_root)

	# Top Bar (y=6..48)
	var top_panel := PanelContainer.new()
	top_panel.position = Vector2(10.0, 6.0)
	top_panel.size = Vector2(780.0, 44.0)
	top_panel.add_theme_stylebox_override("panel", CAOrigUI.make_box(CAOrigUI.COL_HEADER_BLUE, CAOrigUI.COL_FRAME_DARK, 10, 2, 8, 4, 3))
	_lobby_root.add_child(top_panel)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 6)
	top_panel.add_child(top_row)

	_lobby_channel_lbl = Label.new()
	_lobby_channel_lbl.text = "SẢNH TỰ DO"
	_lobby_channel_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_label_title(_lobby_channel_lbl, 15, Color(1.0, 0.94, 0.50))
	top_row.add_child(_lobby_channel_lbl)

	var nav_defs: Array[Dictionary] = [
		{"text": "Tạo phòng", "var": "gold", "cb": Callable(self, "_open_create_modal")},
		{"text": "Chơi nhanh", "var": "green", "cb": Callable(self, "_on_quick_play_pressed")},
		{"text": "Cửa hàng", "var": "orange", "cb": func() -> void: open_meta_tab_requested.emit(0)},
		{"text": "Kho đồ/Pet", "var": "blue", "cb": func() -> void: open_meta_tab_requested.emit(1)},
		{"text": "Nhiệm vụ", "var": "purple", "cb": func() -> void: open_meta_tab_requested.emit(2)},
		{"text": "LAN UDP", "var": "blue", "cb": func() -> void: open_meta_tab_requested.emit(3)},
		{"text": "Đổi kênh", "var": "red", "cb": Callable(self, "_on_lobby_change_channel_pressed")},
	]
	for nd: Dictionary in nav_defs:
		var b := Button.new()
		b.text = str(nd["text"])
		CAOrigUI.style_button(b, str(nd["var"]))
		b.pressed.connect(nd["cb"] as Callable)
		top_row.add_child(b)

	# Left 2-column Room List Panel (x=10..548, y=56..398)
	var rooms_frame := PanelContainer.new()
	rooms_frame.position = Vector2(10.0, 56.0)
	rooms_frame.size = Vector2(538.0, 342.0)
	CAOrigUI.style_dialog_panel(rooms_frame)
	_lobby_root.add_child(rooms_frame)

	var rvb := VBoxContainer.new()
	rvb.add_theme_constant_override("separation", 6)
	rooms_frame.add_child(rvb)

	var r_title := Label.new()
	r_title.text = "DANH SÁCH PHÒNG ĐẤU (Bấm vào phòng để tham gia)"
	CAOrigUI.style_label_title(r_title, 13, Color(1.0, 1.0, 1.0))
	rvb.add_child(r_title)

	var r_inner := PanelContainer.new()
	r_inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(r_inner)
	rvb.add_child(r_inner)

	_lobby_rooms_grid = GridContainer.new()
	_lobby_rooms_grid.columns = 2
	_lobby_rooms_grid.add_theme_constant_override("h_separation", 8)
	_lobby_rooms_grid.add_theme_constant_override("v_separation", 8)
	r_inner.add_child(_lobby_rooms_grid)

	# Right Profile Card (x=556..790, y=56..398)
	var prof_frame := PanelContainer.new()
	prof_frame.position = Vector2(556.0, 56.0)
	prof_frame.size = Vector2(234.0, 342.0)
	CAOrigUI.style_dialog_panel(prof_frame)
	_lobby_root.add_child(prof_frame)

	var pvb := VBoxContainer.new()
	pvb.add_theme_constant_override("separation", 6)
	prof_frame.add_child(pvb)

	var p_hdr := Label.new()
	p_hdr.text = "THÔNG TIN NHÂN VẬT"
	p_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(p_hdr, 13, Color(1.0, 0.96, 0.72))
	pvb.add_child(p_hdr)

	var p_inner := PanelContainer.new()
	p_inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(p_inner)
	pvb.add_child(p_inner)

	var pivb := VBoxContainer.new()
	pivb.add_theme_constant_override("separation", 6)
	p_inner.add_child(pivb)

	_lobby_profile_portrait_slot = CenterContainer.new()
	_lobby_profile_portrait_slot.custom_minimum_size = Vector2(180.0, 82.0)
	pivb.add_child(_lobby_profile_portrait_slot)

	_lobby_profile_text = Label.new()
	_lobby_profile_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_lobby_profile_text, 12)
	pivb.add_child(_lobby_profile_text)

	var btn_prac := Button.new()
	btn_prac.text = "Phòng Tập Luyện"
	CAOrigUI.style_button(btn_prac, "green")
	btn_prac.pressed.connect(_on_practice_pressed)
	pvb.add_child(btn_prac)

	var btn_hc := Button.new()
	btn_hc.text = "Truy Tìm Ẩn Số"
	CAOrigUI.style_button(btn_hc, "purple")
	btn_hc.pressed.connect(_on_hidden_catch_pressed)
	pvb.add_child(btn_hc)

	# Bottom Lobby Chat Panel (x=10..790, y=404..592)
	var chat_frame := PanelContainer.new()
	chat_frame.position = Vector2(10.0, 404.0)
	chat_frame.size = Vector2(780.0, 188.0)
	CAOrigUI.style_dialog_panel(chat_frame)
	_lobby_root.add_child(chat_frame)

	var cvb := VBoxContainer.new()
	cvb.add_theme_constant_override("separation", 6)
	chat_frame.add_child(cvb)

	var c_inner := PanelContainer.new()
	c_inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(c_inner, Color(0.96, 0.99, 1.0, 0.98))
	cvb.add_child(c_inner)

	_chat_log_label = Label.new()
	_chat_log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_chat_log_label, 12)
	_chat_log_label.text = "[Hệ thống] Chào mừng đến với Sảnh Chờ Boom Online! (Gõ /help hoặc trò chuyện cùng Bang hội)"
	c_inner.add_child(_chat_log_label)

	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 6)
	cvb.add_child(crow)

	_chat_input = LineEdit.new()
	_chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chat_input.placeholder_text = "Nhập tin nhắn trò chuyện..."
	CAOrigUI.style_line_edit(_chat_input)
	_chat_input.text_submitted.connect(func(_t: String) -> void: _on_send_chat_pressed(_chat_input, _chat_log_label))
	crow.add_child(_chat_input)

	var btn_send := Button.new()
	btn_send.text = "Gửi"
	btn_send.custom_minimum_size = Vector2(74.0, 0.0)
	CAOrigUI.style_button(btn_send, "blue")
	btn_send.pressed.connect(func() -> void: _on_send_chat_pressed(_chat_input, _chat_log_label))
	crow.add_child(btn_send)


# ==============================================================================
# 4. PREPARE ROOM SCREEN (800x600 Classic Boom Online 2x4 Slots + Char/Map Right)
# ==============================================================================
func _build_prepare_screen() -> void:
	_prepare_root = Control.new()
	_prepare_root.size = Vector2(800.0, 600.0)
	add_child(_prepare_root)

	# Room Top Bar (y=6..48)
	var top_bar := PanelContainer.new()
	top_bar.position = Vector2(10.0, 6.0)
	top_bar.size = Vector2(780.0, 42.0)
	top_bar.add_theme_stylebox_override("panel", CAOrigUI.make_box(CAOrigUI.COL_HEADER_BLUE, CAOrigUI.COL_FRAME_DARK, 10, 2, 10, 4, 3))
	_prepare_root.add_child(top_bar)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 6)
	top_bar.add_child(top_row)

	_prepare_header_lbl = Label.new()
	_prepare_header_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prepare_header_lbl.text = "PHÒNG #101 — Hải Tặc Cổ Điển"
	CAOrigUI.style_label_title(_prepare_header_lbl, 15, Color(1.0, 0.96, 0.70))
	top_row.add_child(_prepare_header_lbl)

	var btn_shop := Button.new()
	btn_shop.text = "Cửa hàng / Pet"
	CAOrigUI.style_button(btn_shop, "orange")
	btn_shop.pressed.connect(func() -> void: open_meta_tab_requested.emit(1))
	top_row.add_child(btn_shop)

	var btn_lan := Button.new()
	btn_lan.text = "LAN UDP"
	CAOrigUI.style_button(btn_lan, "blue")
	btn_lan.pressed.connect(func() -> void: open_meta_tab_requested.emit(3))
	top_row.add_child(btn_lan)

	var btn_leave := Button.new()
	btn_leave.text = "Rời phòng"
	CAOrigUI.style_button(btn_leave, "red")
	btn_leave.pressed.connect(func() -> void:
		if router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_LOBBY)
	)
	top_row.add_child(btn_leave)

	# Left Dynamic Room Layout Frame (x=10..514, y=54..394)
	# Automatically switches between: PvP 8-slot + Team Colors / PvE Boss 4-slot / AI Battle 2-Faction / Practice
	var slots_frame := PanelContainer.new()
	slots_frame.position = Vector2(10.0, 54.0)
	slots_frame.size = Vector2(504.0, 340.0)
	CAOrigUI.style_dialog_panel(slots_frame)
	_prepare_root.add_child(slots_frame)

	_prepare_layout_host = VBoxContainer.new()
	_prepare_layout_host.add_theme_constant_override("separation", 6)
	slots_frame.add_child(_prepare_layout_host)

	# Left Bottom Room Chat & Pet Status (x=10..514, y=400..592)
	var rchat_frame := PanelContainer.new()
	rchat_frame.position = Vector2(10.0, 400.0)
	rchat_frame.size = Vector2(504.0, 192.0)
	CAOrigUI.style_dialog_panel(rchat_frame)
	_prepare_root.add_child(rchat_frame)

	var rcvb := VBoxContainer.new()
	rcvb.add_theme_constant_override("separation", 5)
	rchat_frame.add_child(rcvb)

	_prepare_info_lbl = Label.new()
	CAOrigUI.style_label_title(_prepare_info_lbl, 12, Color(1.0, 0.94, 0.62))
	rcvb.add_child(_prepare_info_lbl)

	var rc_inner := PanelContainer.new()
	rc_inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(rc_inner)
	rcvb.add_child(rc_inner)

	_prepare_chat_log = Label.new()
	_prepare_chat_log.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_prepare_chat_log, 12)
	_prepare_chat_log.text = "[Phòng] Chọn nhân vật, bản đồ và chế độ rồi nhấn BẮT ĐẦU!"
	rc_inner.add_child(_prepare_chat_log)

	var rc_row := HBoxContainer.new()
	rc_row.add_theme_constant_override("separation", 6)
	rcvb.add_child(rc_row)

	_prepare_chat_input = LineEdit.new()
	_prepare_chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prepare_chat_input.placeholder_text = "Nhắn trong phòng chờ..."
	CAOrigUI.style_line_edit(_prepare_chat_input)
	_prepare_chat_input.text_submitted.connect(func(_t: String) -> void: _on_send_chat_pressed(_prepare_chat_input, _prepare_chat_log))
	rc_row.add_child(_prepare_chat_input)

	var btn_rc_send := Button.new()
	btn_rc_send.text = "Gửi"
	CAOrigUI.style_button(btn_rc_send, "blue")
	btn_rc_send.pressed.connect(func() -> void: _on_send_chat_pressed(_prepare_chat_input, _prepare_chat_log))
	rc_row.add_child(btn_rc_send)

	# Right Panel: Character Grid + Map Card + Mode + START (x=522..790, y=54..592)
	var right_frame := PanelContainer.new()
	right_frame.position = Vector2(522.0, 54.0)
	right_frame.size = Vector2(268.0, 538.0)
	CAOrigUI.style_dialog_panel(right_frame)
	_prepare_root.add_child(right_frame)

	var rgt_vb := VBoxContainer.new()
	rgt_vb.add_theme_constant_override("separation", 7)
	right_frame.add_child(rgt_vb)

	var ch_hdr := Label.new()
	ch_hdr.text = "CHỌN NHÂN VẬT"
	CAOrigUI.style_label_title(ch_hdr, 13, Color(1.0, 0.96, 0.72))
	rgt_vb.add_child(ch_hdr)

	var ch_inner := PanelContainer.new()
	CAOrigUI.style_inner_panel(ch_inner)
	rgt_vb.add_child(ch_inner)

	var ch_ivb := VBoxContainer.new()
	ch_ivb.add_theme_constant_override("separation", 4)
	ch_inner.add_child(ch_ivb)

	_prepare_char_toggle_row = HBoxContainer.new()
	_prepare_char_toggle_row.add_theme_constant_override("separation", 4)
	_prepare_char_toggle_row.visible = false
	ch_ivb.add_child(_prepare_char_toggle_row)

	_prepare_btn_pick_p1 = Button.new()
	_prepare_btn_pick_p1.text = "★ Chọn NV P1"
	_prepare_btn_pick_p1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prepare_btn_pick_p1.pressed.connect(func() -> void:
		_prepare_char_edit_slot = 0
		if router != null and router.current_stage is PrepareStage:
			_refresh_prepare_screen(router.current_stage as PrepareStage)
	)
	_prepare_char_toggle_row.add_child(_prepare_btn_pick_p1)

	_prepare_btn_pick_p2 = Button.new()
	_prepare_btn_pick_p2.text = "Chọn NV P2"
	_prepare_btn_pick_p2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prepare_btn_pick_p2.pressed.connect(func() -> void:
		_prepare_char_edit_slot = 1
		if router != null and router.current_stage is PrepareStage:
			_refresh_prepare_screen(router.current_stage as PrepareStage)
	)
	_prepare_char_toggle_row.add_child(_prepare_btn_pick_p2)

	_prepare_char_grid = GridContainer.new()
	_prepare_char_grid.columns = 4
	_prepare_char_grid.add_theme_constant_override("h_separation", 4)
	_prepare_char_grid.add_theme_constant_override("v_separation", 4)
	ch_ivb.add_child(_prepare_char_grid)

	_prepare_char_desc_lbl = Label.new()
	_prepare_char_desc_lbl.custom_minimum_size = Vector2(0.0, 38.0)
	_prepare_char_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_prepare_char_desc_lbl, 11, CAOrigUI.COL_TEXT_SUB)
	ch_ivb.add_child(_prepare_char_desc_lbl)

	# Mode picker
	var mode_lbl := Label.new()
	mode_lbl.text = "CHẾ ĐỘ CHƠI:"
	CAOrigUI.style_label_title(mode_lbl, 12, Color(1.0, 1.0, 1.0))
	rgt_vb.add_child(mode_lbl)

	_prepare_mode_opt = OptionButton.new()
	for m: Dictionary in MODE_OPTIONS:
		_prepare_mode_opt.add_item(str(m["label"]), int(m["id"]))
	CAOrigUI.style_option_button(_prepare_mode_opt)
	_prepare_mode_opt.item_selected.connect(_on_mode_selected)
	rgt_vb.add_child(_prepare_mode_opt)

	# Map Preview Card
	var map_card := PanelContainer.new()
	map_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(map_card)
	rgt_vb.add_child(map_card)

	var mvb := VBoxContainer.new()
	mvb.add_theme_constant_override("separation", 5)
	map_card.add_child(mvb)

	_prepare_map_name_lbl = Label.new()
	_prepare_map_name_lbl.text = "Bản đồ: Patrit01 (Cướp biển)"
	CAOrigUI.style_label_body(_prepare_map_name_lbl, 13)
	mvb.add_child(_prepare_map_name_lbl)

	_prepare_map_desc_lbl = Label.new()
	_prepare_map_desc_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_prepare_map_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_prepare_map_desc_lbl, 11, CAOrigUI.COL_TEXT_SUB)
	mvb.add_child(_prepare_map_desc_lbl)

	var map_btn_row := HBoxContainer.new()
	map_btn_row.add_theme_constant_override("separation", 6)
	mvb.add_child(map_btn_row)

	var btn_pick_map := Button.new()
	btn_pick_map.text = "CHỌN BẢN ĐỒ"
	btn_pick_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_button(btn_pick_map, "blue")
	btn_pick_map.pressed.connect(_open_map_modal)
	map_btn_row.add_child(btn_pick_map)

	var btn_rand := Button.new()
	btn_rand.text = "Ngẫu nhiên"
	CAOrigUI.style_button(btn_rand, "purple")
	btn_rand.pressed.connect(_on_random_map_pressed)
	map_btn_row.add_child(btn_rand)

	# Huge iconic START button
	var btn_start := Button.new()
	btn_start.text = "BẮT ĐẦU TRẬN ĐẤU"
	btn_start.custom_minimum_size = Vector2(0.0, 48.0)
	CAOrigUI.style_button(btn_start, "gold")
	btn_start.add_theme_font_size_override("font_size", 17)
	btn_start.pressed.connect(_on_start_match_pressed)
	rgt_vb.add_child(btn_start)


# ==============================================================================
# 5. HIDDEN CATCH MINI-GAME SCREEN
# ==============================================================================
func _build_hidden_catch_screen() -> void:
	_hidden_catch_root = Control.new()
	_hidden_catch_root.size = Vector2(800.0, 600.0)
	add_child(_hidden_catch_root)

	var dlg := PanelContainer.new()
	dlg.position = Vector2(96.0, 36.0)
	dlg.size = Vector2(608.0, 528.0)
	CAOrigUI.style_dialog_panel(dlg)
	_hidden_catch_root.add_child(dlg)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	dlg.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("TRUY TÌM ẨN SỐ (HIDDEN CATCH)", Callable(self, "_on_hc_back_to_lobby")))

	_hc_status_label = Label.new()
	_hc_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(_hc_status_label, 14, Color(1.0, 0.96, 0.72))
	vb.add_child(_hc_status_label)

	var inner := PanelContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(inner)
	vb.add_child(inner)

	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	inner.add_child(g)

	_hc_buttons.clear()
	for idx in range(16):
		var btn := Button.new()
		btn.text = "Điểm %d" % (idx + 1)
		btn.custom_minimum_size = Vector2(130.0, 76.0)
		CAOrigUI.style_button(btn, "card")
		var captured_idx: int = idx
		btn.pressed.connect(func() -> void: _on_hc_tile_pressed(captured_idx))
		g.add_child(btn)
		_hc_buttons.append(btn)

	var btn_back := Button.new()
	btn_back.text = "QUAY LẠI SẢNH CHỜ"
	btn_back.custom_minimum_size = Vector2(0.0, 36.0)
	CAOrigUI.style_button(btn_back, "red")
	btn_back.pressed.connect(func() -> void:
		if router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_LOBBY)
	)
	vb.add_child(btn_back)


# ==============================================================================
# 6. ORIGINAL MODAL DIALOGS (MapSelectDialog & CreateDlgRenew via WindowMan)
# ==============================================================================
func _build_map_select_modal() -> void:
	_map_modal_backdrop = ColorRect.new()
	_map_modal_backdrop.color = Color(0.02, 0.08, 0.20, 0.68)
	_map_modal_backdrop.size = Vector2(800.0, 600.0)
	_map_modal_backdrop.visible = false
	add_child(_map_modal_backdrop)

	var dlg := PanelContainer.new()
	dlg.position = Vector2(110.0, 52.0)
	dlg.size = Vector2(580.0, 496.0)
	CAOrigUI.style_dialog_panel(dlg)
	_map_modal_backdrop.add_child(dlg)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	dlg.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("CHỌN BẢN ĐỒ THI ĐẤU (MapSelectDialog)", Callable(self, "_close_map_modal")))

	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 8)
	vb.add_child(filter_row)

	var flbl := Label.new()
	flbl.text = "Chủ đề bản đồ:"
	CAOrigUI.style_label_title(flbl, 13)
	filter_row.add_child(flbl)

	_map_modal_theme_opt = OptionButton.new()
	_map_modal_theme_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_option_button(_map_modal_theme_opt)
	_map_modal_theme_opt.item_selected.connect(func(_idx: int) -> void: _refresh_map_modal_list())
	filter_row.add_child(_map_modal_theme_opt)

	_map_modal_list = ItemList.new()
	_map_modal_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_item_list(_map_modal_list)
	_map_modal_list.item_selected.connect(_on_map_modal_item_selected)
	_map_modal_list.item_activated.connect(func(_idx: int) -> void: _confirm_map_modal())
	vb.add_child(_map_modal_list)

	var desc_box := PanelContainer.new()
	CAOrigUI.style_inner_panel(desc_box)
	vb.add_child(desc_box)

	_map_modal_desc = Label.new()
	_map_modal_desc.custom_minimum_size = Vector2(0.0, 46.0)
	_map_modal_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_map_modal_desc, 12)
	desc_box.add_child(_map_modal_desc)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 10)
	vb.add_child(btn_row)

	var btn_ok := Button.new()
	btn_ok.text = "CHỌN BẢN ĐỒ NÀY"
	btn_ok.custom_minimum_size = Vector2(180.0, 38.0)
	CAOrigUI.style_button(btn_ok, "gold")
	btn_ok.pressed.connect(_confirm_map_modal)
	btn_row.add_child(btn_ok)

	var btn_rand := Button.new()
	btn_rand.text = "NGẪU NHIÊN"
	btn_rand.custom_minimum_size = Vector2(120.0, 38.0)
	CAOrigUI.style_button(btn_rand, "purple")
	btn_rand.pressed.connect(func() -> void:
		_on_random_map_pressed()
		_close_map_modal()
	)
	btn_row.add_child(btn_rand)

	var btn_cancel := Button.new()
	btn_cancel.text = "HỦY"
	btn_cancel.custom_minimum_size = Vector2(100.0, 38.0)
	CAOrigUI.style_button(btn_cancel, "red")
	btn_cancel.pressed.connect(_close_map_modal)
	btn_row.add_child(btn_cancel)


func _build_create_room_modal() -> void:
	_create_modal_backdrop = ColorRect.new()
	_create_modal_backdrop.color = Color(0.02, 0.08, 0.20, 0.68)
	_create_modal_backdrop.size = Vector2(800.0, 600.0)
	_create_modal_backdrop.visible = false
	add_child(_create_modal_backdrop)

	var dlg := PanelContainer.new()
	dlg.position = Vector2(180.0, 124.0)
	dlg.size = Vector2(440.0, 340.0)
	CAOrigUI.style_dialog_panel(dlg)
	_create_modal_backdrop.add_child(dlg)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	dlg.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("TẠO PHÒNG MỚI (CreateDlgRenew)", Callable(self, "_close_create_modal")))

	var inner := PanelContainer.new()
	CAOrigUI.style_inner_panel(inner)
	vb.add_child(inner)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 6)
	inner.add_child(ivb)

	var l1 := Label.new()
	l1.text = "Tên phòng đấu:"
	CAOrigUI.style_label_body(l1, 13)
	ivb.add_child(l1)

	_create_title_edit = LineEdit.new()
	_create_title_edit.text = "Phòng Boom Vui Vẻ!"
	CAOrigUI.style_line_edit(_create_title_edit)
	ivb.add_child(_create_title_edit)

	var l_pw := Label.new()
	l_pw.text = "Mật khẩu phòng (để trống nếu mở công khai):"
	CAOrigUI.style_label_body(l_pw, 12, CAOrigUI.COL_TEXT_SUB)
	ivb.add_child(l_pw)

	_create_password_edit = LineEdit.new()
	_create_password_edit.placeholder_text = "Không có mật khẩu"
	_create_password_edit.secret = true
	CAOrigUI.style_line_edit(_create_password_edit)
	ivb.add_child(_create_password_edit)

	var l2 := Label.new()
	l2.text = "Chế độ chơi (15 chế độ):"
	CAOrigUI.style_label_body(l2, 13)
	ivb.add_child(l2)

	_create_mode_opt = OptionButton.new()
	for m: Dictionary in MODE_OPTIONS:
		_create_mode_opt.add_item(str(m["label"]), int(m["id"]))
	CAOrigUI.style_option_button(_create_mode_opt)
	_create_mode_opt.item_selected.connect(func(_idx: int) -> void: _update_create_layout_preview())
	ivb.add_child(_create_mode_opt)

	_create_layout_preview_lbl = Label.new()
	_create_layout_preview_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_create_layout_preview_lbl, 11, Color(0.08, 0.36, 0.72))
	ivb.add_child(_create_layout_preview_lbl)

	var brow := HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 10)
	vb.add_child(brow)

	var btn_ok := Button.new()
	btn_ok.text = "TẠO PHÒNG"
	btn_ok.custom_minimum_size = Vector2(150.0, 38.0)
	CAOrigUI.style_button(btn_ok, "gold")
	btn_ok.pressed.connect(_confirm_create_room)
	brow.add_child(btn_ok)

	var btn_no := Button.new()
	btn_no.text = "HỦY"
	btn_no.custom_minimum_size = Vector2(100.0, 38.0)
	CAOrigUI.style_button(btn_no, "red")
	btn_no.pressed.connect(_close_create_modal)
	brow.add_child(btn_no)


static func _get_team_def(team_id: int) -> Dictionary:
	for td: Dictionary in TEAM_DEFS:
		if int(td["id"]) == team_id:
			return td
	return TEAM_DEFS[0]


static func _next_team_id(team_id: int) -> int:
	for i in range(TEAM_DEFS.size()):
		if int(TEAM_DEFS[i]["id"]) == team_id:
			return int(TEAM_DEFS[(i + 1) % TEAM_DEFS.size()]["id"])
	return GameplayEnums.ETeamColor.TEAM_RED


static func _layout_summary_text(mode_id: int) -> String:
	match PrepareStage.get_layout_for_mode(mode_id):
		PrepareStage.LAYOUT_PVE_4:
			return "Bố cục phòng: Tổ đội PvE 4 ô + Bảng Boss & chọn Độ khó (Dễ/Thường/Khó)"
		PrepareStage.LAYOUT_AI_BATTLE:
			return "Bố cục phòng: Đấu Máy AI 2 phe (Đỏ vs Xanh) + Chọn cấp độ AI (Lv.1–Lv.5)"
		PrepareStage.LAYOUT_PRACTICE:
			return "Bố cục phòng: Phòng Tập Luyện cá nhân + Bảng hướng dẫn & bật/tắt Bot tập"
		_:
			return "Bố cục phòng: Đấu PvP 8 ô (2×4) + Thanh chọn 8 màu đội gốc"


func _update_create_layout_preview() -> void:
	if _create_layout_preview_lbl == null or _create_mode_opt == null:
		return
	var idx: int = clampi(_create_mode_opt.selected, 0, MODE_OPTIONS.size() - 1)
	_create_layout_preview_lbl.text = _layout_summary_text(int(MODE_OPTIONS[idx]["id"]))


# ==============================================================================
# REFRESH HELPERS
# ==============================================================================
func _clear_children(node: Node) -> void:
	if node == null:
		return
	for ch: Node in node.get_children():
		ch.queue_free()


func _refresh_server_screen(stage: SelectServerStage) -> void:
	if stage == null or _server_cards_box == null:
		return
	stage.set_server_list(_server_defs)
	_clear_children(_server_cards_box)
	for i in range(_server_defs.size()):
		var sd: Dictionary = _server_defs[i]
		var idx: int = i
		var btn := Button.new()
		var mark: String = "▶ " if i == _server_selected_idx else "   "
		btn.text = "%s%s   [%s]\n    %s" % [mark, str(sd["name"]), str(sd["users"]), str(sd["sub"])]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0.0, 58.0)
		CAOrigUI.style_button(btn, str(sd["variant"]), catalog, str(sd["sprite"]))
		btn.pressed.connect(func() -> void:
			_server_selected_idx = idx
			_enter_channel_by_idx(idx)
		)
		_server_cards_box.add_child(btn)


func _refresh_lobby_screen(stage: LobbyStage) -> void:
	if stage == null or ctx == null:
		return
	if stage.room_list.is_empty():
		for p: Dictionary in _lobby_presets:
			stage.upsert_room(int(p["id"]), str(p["title"]), StageEnums.ERoomState.ROOM_WAITING, 1, 8)

	var ch_info: ChannelInfo = ctx.channel_cache.get_channel(ctx.channel_cache.selected_channel_id)
	var ch_name: String = ch_info.channel_name if ch_info != null else "Kênh Tự Do 01"
	var p_badge: String = "  [2P CÙNG MÁY]" if ctx.is_two_player_mode() else "  [1P]"
	_lobby_channel_lbl.text = "SẢNH CHỜ — %s%s" % [ch_name, p_badge]

	# Rebuild 2-column room cards
	_clear_children(_lobby_rooms_grid)
	for i in range(_lobby_presets.size()):
		var p: Dictionary = _lobby_presets[i]
		var idx: int = i
		var m_info: Dictionary = CAOrigUI.get_map_vn_info(str(p["map"]))
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(246.0, 82.0)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.text = "#%d  %s\nChế độ: %s\nBản đồ: %s (%s)  |  %d/8" % [
			int(p["id"]),
			str(p["title"]),
			CAOrigUI.get_mode_vn_name(int(p["mode"])),
			str(p["map"]),
			str(m_info["theme_vn"]),
			(2 if ctx.is_two_player_mode() else 1) + int(p["bots"]),
		]
		CAOrigUI.style_button(btn, "card")
		btn.pressed.connect(func() -> void: _join_room_preset(idx))
		_lobby_rooms_grid.add_child(btn)

	# Rebuild character profile card
	_clear_children(_lobby_profile_portrait_slot)
	_lobby_profile_portrait_slot.add_child(CAOrigUI.create_char_portrait(ctx.selected_character_id, catalog, Vector2(74.0, 74.0), ctx.get_active_cosmetic_loadout()))
	var lvl: int = ctx.profile_mgr.level if ctx.profile_mgr != null else 1
	var wins: int = ctx.profile_mgr.wins if ctx.profile_mgr != null else 0
	var losses: int = ctx.profile_mgr.losses if ctx.profile_mgr != null else 0
	var lucci: int = ctx.item_inventory.lucci_balance if ctx.item_inventory != null else 0
	var cash: int = ctx.item_inventory.cash_balance if ctx.item_inventory != null else 0
	var guild_txt: String = ctx.active_guild_name if not ctx.active_guild_name.is_empty() else "Không"
	var couple_txt: String = ctx.couple_mgr.partner_name if (ctx.couple_mgr != null and ctx.couple_mgr.is_coupled()) else "Độc thân"
	var p_mode_line: String = "2P (%s & %s)" % [ctx.player_name, ctx.player2_name] if ctx.is_two_player_mode() else "1P (%s)" % ctx.player_name
	_lobby_profile_text.text = "%s\nNV: %s • Lv.%d (%dT/%dB)\nLucci: %d | Cash: %d\nBang: %s\nCặp đôi: %s | Bạn: %d" % [
		p_mode_line,
		CAOrigUI.get_char_vn_name(ctx.selected_character_id),
		lvl,
		wins,
		losses,
		lucci,
		cash,
		guild_txt,
		couple_txt,
		ctx.active_friends.size(),
	]


func _refresh_prepare_screen(stage: PrepareStage) -> void:
	if stage == null or ctx == null:
		return
	var layout: int = stage.configure_for_mode(ctx.selected_game_mode)
	var is_2p: bool = ctx.is_two_player_mode()
	var human_count: int = 2 if is_2p else 1
	if not is_2p:
		_prepare_char_edit_slot = 0
	stage.selected_map_name = ctx.selected_map_name

	# Reset slot occupancy cleanly according to the active mode layout & 1P/2P count
	for s_i in range(8):
		stage.vacate_slot(s_i)
	if layout == PrepareStage.LAYOUT_PVE_4:
		ctx.room_bot_count = clampi(ctx.room_bot_count, 0, 4 - human_count)
		stage.occupy_slot(0, 1, GameplayEnums.ETeamColor.TEAM_RED)
		stage.set_slot_ready(0, true)
		if is_2p:
			stage.occupy_slot(1, 2, GameplayEnums.ETeamColor.TEAM_RED)
			stage.set_slot_ready(1, true)
		for s_idx in range(human_count, 4):
			if (s_idx - human_count) < ctx.room_bot_count:
				stage.occupy_slot(s_idx, 100 + s_idx, GameplayEnums.ETeamColor.TEAM_RED)
				stage.set_slot_ready(s_idx, true)
	elif layout == PrepareStage.LAYOUT_AI_BATTLE:
		ctx.ai_ally_count = clampi(ctx.ai_ally_count, 0, 4 - human_count)
		ctx.ai_enemy_count = clampi(ctx.ai_enemy_count, 1, 4)
		stage.occupy_slot(0, 1, GameplayEnums.ETeamColor.TEAM_RED)
		stage.set_slot_ready(0, true)
		if is_2p:
			stage.occupy_slot(1, 2, GameplayEnums.ETeamColor.TEAM_RED)
			stage.set_slot_ready(1, true)
		for a_idx in range(human_count, 4):
			if (a_idx - human_count) < ctx.ai_ally_count:
				stage.occupy_slot(a_idx, 100 + a_idx, GameplayEnums.ETeamColor.TEAM_RED)
				stage.set_slot_ready(a_idx, true)
		for e_idx in range(4, 8):
			if (e_idx - 4) < ctx.ai_enemy_count:
				stage.occupy_slot(e_idx, 200 + e_idx, GameplayEnums.ETeamColor.TEAM_BLUE)
				stage.set_slot_ready(e_idx, true)
	elif layout == PrepareStage.LAYOUT_PRACTICE:
		stage.occupy_slot(0, 1, GameplayEnums.ETeamColor.TEAM_RED)
		stage.set_slot_ready(0, true)
		if is_2p:
			stage.occupy_slot(1, 2, GameplayEnums.ETeamColor.TEAM_BLUE)
			stage.set_slot_ready(1, true)
		elif ctx.practice_dummy_enabled:
			stage.occupy_slot(1, 101, GameplayEnums.ETeamColor.TEAM_BLUE)
			stage.set_slot_ready(1, true)
	else:
		ctx.room_bot_count = clampi(ctx.room_bot_count, 0 if is_2p else 1, 8 - human_count)
		var host_team: int = ctx.room_slot_teams[0] if not ctx.room_slot_teams.is_empty() else GameplayEnums.ETeamColor.TEAM_RED
		stage.occupy_slot(0, 1, host_team)
		stage.set_slot_ready(0, true)
		if is_2p:
			var p2_team: int = ctx.room_slot_teams[1] if ctx.room_slot_teams.size() > 1 else GameplayEnums.ETeamColor.TEAM_BLUE
			stage.occupy_slot(1, 2, p2_team)
			stage.set_slot_ready(1, true)
		for s_idx in range(human_count, 8):
			if (s_idx - human_count) < ctx.room_bot_count:
				var st_team: int = ctx.room_slot_teams[s_idx] if s_idx < ctx.room_slot_teams.size() else GameplayEnums.ETeamColor.TEAM_BLUE
				stage.occupy_slot(s_idx, 100 + s_idx, st_team)
				stage.set_slot_ready(s_idx, true)

	var priv_sum: Dictionary = ctx.get_privilege_summary()
	stage.apply_context_privileges(priv_sum)
	var rtitle: String = stage.room_title if not stage.room_title.is_empty() else "Phòng Boom Cổ Điển"
	var rid: int = stage.room_id if stage.room_id > 0 else 101
	var mode_tag: String = "2P CÙNG MÁY" if is_2p else "1P"
	var vip_tag: String = "  ★VIP" if bool(priv_sum.get("super_chief", false)) or bool(priv_sum.get("premium", false)) else ""
	_prepare_header_lbl.text = "PHÒNG #%d — %s  [%s • %s%s]" % [rid, rtitle, CAOrigUI.get_mode_vn_name(ctx.selected_game_mode), mode_tag, vip_tag]

	# Dynamically rebuild Left Room Area according to the active mode group!
	_clear_children(_prepare_layout_host)
	match layout:
		PrepareStage.LAYOUT_PVE_4:
			_build_prepare_layout_pve(stage)
		PrepareStage.LAYOUT_AI_BATTLE:
			_build_prepare_layout_ai_battle(stage)
		PrepareStage.LAYOUT_PRACTICE:
			_build_prepare_layout_practice(stage)
		_:
			_build_prepare_layout_pvp(stage)

	# Sync 1P/2P Character Editor Toggle
	if _prepare_char_toggle_row != null:
		_prepare_char_toggle_row.visible = is_2p
		if _prepare_btn_pick_p1 != null:
			_prepare_btn_pick_p1.text = ("★ " if _prepare_char_edit_slot == 0 else "") + "NV P1"
			CAOrigUI.style_button(_prepare_btn_pick_p1, "gold" if _prepare_char_edit_slot == 0 else "card")
			_prepare_btn_pick_p1.add_theme_font_size_override("font_size", 10)
		if _prepare_btn_pick_p2 != null:
			_prepare_btn_pick_p2.text = ("★ " if _prepare_char_edit_slot == 1 else "") + "NV P2"
			CAOrigUI.style_button(_prepare_btn_pick_p2, "gold" if _prepare_char_edit_slot == 1 else "card")
			_prepare_btn_pick_p2.add_theme_font_size_override("font_size", 10)

	# Rebuild 4x2 Character Selector Grid (edits P1 or P2 depending on toggle)
	var active_char_id: int = ctx.selected_character_id_p2 if (is_2p and _prepare_char_edit_slot == 1) else ctx.selected_character_id
	_clear_children(_prepare_char_grid)
	for cid: int in CHAR_IDS:
		var c_id: int = cid
		var selected: bool = (cid == active_char_id)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(54.0, 44.0)
		var short_name: String = CAOrigUI.get_char_vn_name(cid).split(" ")[0]
		btn.text = ("★" if selected else "") + short_name
		btn.tooltip_text = "%s — %s" % [CAOrigUI.get_char_vn_name(cid), CAOrigUI.get_char_vn_desc(cid)]
		CAOrigUI.style_button(btn, "gold" if selected else "card", catalog, CAOrigUI.get_char_select_sprite(cid))
		btn.add_theme_font_size_override("font_size", 10)
		btn.pressed.connect(func() -> void:
			if is_2p and _prepare_char_edit_slot == 1:
				ctx.selected_character_id_p2 = c_id
			else:
				ctx.selected_character_id = c_id
				if ctx.avatar_context != null and ctx.avatar_context.avatar_data != null:
					ctx.avatar_context.avatar_data.char_id = c_id
				if ctx.profile_mgr != null:
					ctx.profile_mgr.preferred_character_id = c_id
			_refresh_prepare_screen(stage)
		)
		_prepare_char_grid.add_child(btn)

	var char_owner_prefix: String = ("[P2] " if _prepare_char_edit_slot == 1 else "[P1] ") if is_2p else ""
	_prepare_char_desc_lbl.text = "%s%s: %s" % [
		char_owner_prefix,
		CAOrigUI.get_char_vn_name(active_char_id),
		CAOrigUI.get_char_vn_desc(active_char_id),
	]

	# Sync mode dropdown
	for i in range(MODE_OPTIONS.size()):
		if int(MODE_OPTIONS[i]["id"]) == ctx.selected_game_mode:
			_prepare_mode_opt.select(i)
			break

	# Sync map card
	var m_info: Dictionary = CAOrigUI.get_map_vn_info(ctx.selected_map_name)
	_prepare_map_name_lbl.text = "Bản đồ: %s (%s)" % [str(m_info["name_vn"]), str(m_info["theme_vn"])]
	_prepare_map_desc_lbl.text = str(m_info["desc_vn"])

	# Equipped pet & mode status strip
	var pet_name: String = "Chưa trang bị (Mở Kho đồ để đeo)"
	for pit: UserItem in ctx.item_inventory.get_items_in_bag(ItemBagMapper.BAG_PET):
		if pit.equipped:
			pet_name = pit.item_name
			break
	var mode_summary: String = ""
	if layout == PrepareStage.LAYOUT_PVE_4:
		var diff_names: Array[String] = ["Dễ", "Thường", "Khó"]
		var d_lbl: String = diff_names[clampi(ctx.pve_difficulty - 1, 0, 2)]
		mode_summary = "Tổ đội: %d/4  |  Độ khó: %s" % [human_count + ctx.room_bot_count, d_lbl]
	elif layout == PrepareStage.LAYOUT_AI_BATTLE:
		mode_summary = "Phe Đỏ: %d vs AI Xanh: %d (Lv.%d)" % [human_count + ctx.ai_ally_count, ctx.ai_enemy_count, ctx.ai_battle_tier]
	elif layout == PrepareStage.LAYOUT_PRACTICE:
		mode_summary = "Tập luyện 2P (P1 vs P2)" if is_2p else ("Tập luyện: %s" % ("Có Bot bia" if ctx.practice_dummy_enabled else "Solo tự do"))
	else:
		var h_td: Dictionary = _get_team_def(ctx.room_slot_teams[0])
		if is_2p:
			var p2_td: Dictionary = _get_team_def(ctx.room_slot_teams[1])
			mode_summary = "2P: P1(%s) vs P2(%s)  |  Bot: %d" % [str(h_td["short"]), str(p2_td["short"]), ctx.room_bot_count]
		else:
			mode_summary = "Đội của bạn: %s  |  Bot: %d" % [str(h_td["name"]), ctx.room_bot_count]
	var priv_tags: Array = priv_sum.get("tags", []) as Array
	var priv_txt: String = ("  |  Đặc quyền: %s" % ", ".join(priv_tags)) if not priv_tags.is_empty() else ""
	_prepare_info_lbl.text = "Pet: %s  |  Lucci: %d  |  %s%s" % [pet_name, ctx.item_inventory.lucci_balance, mode_summary, priv_txt]


func _build_prepare_layout_pvp(stage: PrepareStage) -> void:
	# Authentic Boom Online PvP Team Color Strip (8 classic team colors)
	var team_bar := HBoxContainer.new()
	team_bar.add_theme_constant_override("separation", 4)
	_prepare_layout_host.add_child(team_bar)

	var t_lbl := Label.new()
	t_lbl.text = "Màu đội:"
	CAOrigUI.style_label_title(t_lbl, 11, Color(1.0, 0.96, 0.72))
	team_bar.add_child(t_lbl)

	var my_team: int = ctx.room_slot_teams[0]
	for td: Dictionary in TEAM_DEFS:
		var tid: int = int(td["id"])
		var tcol: Color = td["color"] as Color
		var is_sel: bool = (tid == my_team)
		var tb := Button.new()
		tb.text = ("★" if is_sel else "") + str(td["short"])
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size = Vector2(0.0, 24.0)
		var brd: Color = Color(1.0, 0.94, 0.25) if is_sel else Color(0.08, 0.16, 0.30)
		tb.add_theme_stylebox_override("normal", CAOrigUI.make_box(tcol, brd, 6, 2 if is_sel else 1, 3, 2, 1))
		tb.add_theme_stylebox_override("hover", CAOrigUI.make_box(tcol.lightened(0.15), Color(1.0, 1.0, 1.0), 6, 2, 3, 2, 1))
		tb.add_theme_stylebox_override("pressed", CAOrigUI.make_box(tcol.darkened(0.15), brd, 6, 2, 3, 2, 0))
		tb.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
		tb.add_theme_font_size_override("font_size", 10)
		tb.pressed.connect(func() -> void:
			ctx.room_slot_teams[0] = tid
			_refresh_prepare_screen(stage)
		)
		team_bar.add_child(tb)

	# 2x4 Classic 8-Slot PvP Grid
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	_prepare_layout_host.add_child(grid)

	var is_2p: bool = ctx.is_two_player_mode()
	var human_count: int = 2 if is_2p else 1
	for slot_i in range(8):
		var sd: Dictionary = stage.slots[slot_i]
		var occupied: bool = bool(sd.get("occupied", false))
		var is_p2_slot: bool = is_2p and slot_i == 1
		var slot_team: int = int(sd.get("team", GameplayEnums.ETeamColor.TEAM_BLUE))
		var td: Dictionary = _get_team_def(slot_team)
		var team_col: Color = td["color"] as Color
		var team_bg: Color = td["bg"] as Color

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(114.0, 134.0)
		var bg_c: Color = team_bg if occupied else Color(0.84, 0.89, 0.94, 0.72)
		var brd_c: Color = team_col if occupied else Color(0.55, 0.65, 0.75)
		card.add_theme_stylebox_override("panel", CAOrigUI.make_box(bg_c, brd_c, 10, 3 if (slot_i == 0 or is_p2_slot) else 2, 5, 4, 2))

		var cvb := VBoxContainer.new()
		cvb.alignment = BoxContainer.ALIGNMENT_CENTER
		cvb.add_theme_constant_override("separation", 2)
		card.add_child(cvb)

		if slot_i == 0:
			var badge := Label.new()
			badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			badge.text = "P1 CHỦ PHÒNG (%s)" % str(td["short"]) if is_2p else "CHỦ PHÒNG (%s)" % str(td["short"])
			CAOrigUI.style_label_body(badge, 10, team_col.darkened(0.15))
			cvb.add_child(badge)
		elif is_p2_slot:
			var p2_t_btn := Button.new()
			p2_t_btn.text = "P2 NGƯỜI • %s ↻" % str(td["short"])
			p2_t_btn.add_theme_stylebox_override("normal", CAOrigUI.make_box(team_col, Color(1.0, 1.0, 1.0, 0.85), 6, 1, 4, 1, 0))
			p2_t_btn.add_theme_stylebox_override("hover", CAOrigUI.make_box(team_col.lightened(0.12), Color(1.0, 1.0, 1.0), 6, 1, 4, 1, 0))
			p2_t_btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
			p2_t_btn.add_theme_font_size_override("font_size", 9)
			p2_t_btn.pressed.connect(func() -> void:
				ctx.room_slot_teams[1] = _next_team_id(ctx.room_slot_teams[1])
				_refresh_prepare_screen(stage)
			)
			cvb.add_child(p2_t_btn)
		elif occupied:
			var t_btn := Button.new()
			var bot_num: int = slot_i - human_count + 1
			t_btn.text = "BOT %d • %s ↻" % [bot_num, str(td["short"])]
			t_btn.add_theme_stylebox_override("normal", CAOrigUI.make_box(team_col, Color(1.0, 1.0, 1.0, 0.8), 6, 1, 4, 1, 0))
			t_btn.add_theme_stylebox_override("hover", CAOrigUI.make_box(team_col.lightened(0.12), Color(1.0, 1.0, 1.0), 6, 1, 4, 1, 0))
			t_btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
			t_btn.add_theme_font_size_override("font_size", 9)
			var captured_s: int = slot_i
			t_btn.pressed.connect(func() -> void:
				ctx.room_slot_teams[captured_s] = _next_team_id(ctx.room_slot_teams[captured_s])
				_refresh_prepare_screen(stage)
			)
			cvb.add_child(t_btn)
		else:
			var badge := Label.new()
			badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			badge.text = "Ô TRỐNG #%d" % (slot_i + 1)
			CAOrigUI.style_label_body(badge, 10, Color(0.42, 0.48, 0.56))
			cvb.add_child(badge)

		if occupied:
			var cid: int = ctx.selected_character_id if slot_i == 0 else (ctx.selected_character_id_p2 if is_p2_slot else ((ctx.selected_character_id + slot_i) % CHAR_IDS.size()))
			var cc := CenterContainer.new()
			var slot_ld: Dictionary = ctx.get_active_cosmetic_loadout() if slot_i == 0 else (ctx.get_p2_cosmetic_loadout() if is_p2_slot else {})
			cc.add_child(CAOrigUI.create_char_portrait(cid, catalog, Vector2(48.0, 48.0), slot_ld))
			cvb.add_child(cc)

			var n_lbl := Label.new()
			n_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			n_lbl.text = ctx.player_name if slot_i == 0 else (ctx.player2_name if is_p2_slot else CAOrigUI.get_char_vn_name(cid))
			CAOrigUI.style_label_body(n_lbl, 11)
			cvb.add_child(n_lbl)

			if slot_i == 0 or is_p2_slot:
				var rdy := Label.new()
				rdy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				rdy.text = "★ P2 SẴN SÀNG" if is_p2_slot else "★ SẴN SÀNG"
				CAOrigUI.style_label_body(rdy, 10, Color(0.10, 0.46, 0.80) if is_p2_slot else Color(0.12, 0.56, 0.20))
				cvb.add_child(rdy)
			else:
				var rem_btn := Button.new()
				rem_btn.text = "Đóng ô"
				CAOrigUI.style_button(rem_btn, "red")
				rem_btn.add_theme_font_size_override("font_size", 10)
				var target_cnt: int = maxi(slot_i - human_count, 0 if is_2p else 1)
				rem_btn.pressed.connect(func() -> void:
					ctx.room_bot_count = target_cnt
					_refresh_prepare_screen(stage)
				)
				cvb.add_child(rem_btn)
		else:
			var add_btn := Button.new()
			add_btn.text = "+ Thêm Bot"
			add_btn.custom_minimum_size = Vector2(0.0, 48.0)
			CAOrigUI.style_button(add_btn, "card")
			var target_bots: int = slot_i - human_count + 1
			add_btn.pressed.connect(func() -> void:
				ctx.room_bot_count = clampi(target_bots, 0 if is_2p else 1, 8 - human_count)
				_refresh_prepare_screen(stage)
			)
			cvb.add_child(add_btn)

		grid.add_child(card)


func _build_prepare_layout_pve(stage: PrepareStage) -> void:
	# Authentic Boom Online Monster / Monster S2 / RPG Boss Showcase Banner + 4 Co-op Player Slots
	var boss_title: String = "VUA GOLEM ĐÁ — SĂN QUÁI MÙA 1"
	var boss_desc: String = "Tiêu diệt 2 Quái hộ vệ + Boss Golem giữa bản đồ để giành chiến thắng!"
	var boss_accent: Color = Color(0.58, 0.16, 0.68)
	if ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
		boss_title = "VUA CÁT SAND KING — QUÁI VẬT MÙA 2"
		boss_desc = "Chế độ Mùa 2: Đánh bại Đội cận vệ Sa mạc & Boss Sand King!"
		boss_accent = Color(0.76, 0.42, 0.08)
	elif ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_RPG:
		boss_title = "ĐỘT KÍCH RPG — HẦM NGỤC BOSS"
		boss_desc = "Dùng kỹ năng [Q] & phối hợp 4 người tiêu diệt quân đoàn RPG Raid!"
		boss_accent = Color(0.16, 0.36, 0.72)

	var boss_banner := PanelContainer.new()
	boss_banner.custom_minimum_size = Vector2(0.0, 126.0)
	boss_banner.add_theme_stylebox_override("panel", CAOrigUI.make_box(boss_accent.darkened(0.32), Color(1.0, 0.84, 0.25), 12, 2, 10, 8, 3))
	_prepare_layout_host.add_child(boss_banner)

	var b_vb := VBoxContainer.new()
	b_vb.add_theme_constant_override("separation", 6)
	boss_banner.add_child(b_vb)

	var b_hdr := Label.new()
	b_hdr.text = "☠  %s" % boss_title
	CAOrigUI.style_label_title(b_hdr, 15, Color(1.0, 0.92, 0.32))
	b_vb.add_child(b_hdr)

	var b_sub := Label.new()
	b_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b_sub.text = boss_desc
	CAOrigUI.style_label_title(b_sub, 11, Color(0.94, 0.97, 1.0))
	b_vb.add_child(b_sub)

	var diff_row := HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 6)
	b_vb.add_child(diff_row)

	var dlbl := Label.new()
	dlbl.text = "Chọn Độ Khó Boss:"
	CAOrigUI.style_label_title(dlbl, 12, Color(1.0, 0.96, 0.78))
	diff_row.add_child(dlbl)

	var diffs: Array[Dictionary] = [
		{"id": 1, "label": "Dễ (x1.0 HP)", "var": "green"},
		{"id": 2, "label": "Thường (x1.5 HP)", "var": "orange"},
		{"id": 3, "label": "Khó (x2.0 HP)", "var": "red"},
	]
	for df: Dictionary in diffs:
		var did: int = int(df["id"])
		var active: bool = (ctx.pve_difficulty == did)
		var db := Button.new()
		db.text = ("★ " if active else "") + str(df["label"])
		db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		CAOrigUI.style_button(db, "gold" if active else str(df["var"]))
		db.pressed.connect(func() -> void:
			ctx.pve_difficulty = did
			_refresh_prepare_screen(stage)
		)
		diff_row.add_child(db)

	var coop_lbl := Label.new()
	coop_lbl.text = "TỔ ĐỘI HỢP TÁC PvE (TỐI ĐA 4 Ô — TẤT CẢ CÙNG PHE ĐỎ)"
	CAOrigUI.style_label_title(coop_lbl, 11, Color(1.0, 0.95, 0.65))
	_prepare_layout_host.add_child(coop_lbl)

	# 1x4 Co-op Player Slots (authentic 4-player Boom Online Monster/RPG layout)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	_prepare_layout_host.add_child(grid)

	var is_2p: bool = ctx.is_two_player_mode()
	var human_count: int = 2 if is_2p else 1
	for slot_i in range(4):
		var sd: Dictionary = stage.slots[slot_i]
		var occupied: bool = bool(sd.get("occupied", false))
		var is_p2_slot: bool = is_2p and slot_i == 1
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(114.0, 152.0)
		var bg_c: Color = Color(1.0, 0.95, 0.88) if (slot_i == 0 or is_p2_slot) else (Color(0.99, 0.92, 0.91) if occupied else Color(0.84, 0.89, 0.94, 0.72))
		var brd_c: Color = Color(0.95, 0.56, 0.10) if slot_i == 0 else (Color(0.14, 0.46, 0.88) if is_p2_slot else (Color(0.84, 0.24, 0.20) if occupied else Color(0.55, 0.65, 0.75)))
		card.add_theme_stylebox_override("panel", CAOrigUI.make_box(bg_c, brd_c, 10, 2, 5, 5, 2))

		var cvb := VBoxContainer.new()
		cvb.alignment = BoxContainer.ALIGNMENT_CENTER
		cvb.add_theme_constant_override("separation", 4)
		card.add_child(cvb)

		var badge := Label.new()
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if slot_i == 0:
			badge.text = "ĐỘI TRƯỞNG (P1)"
			CAOrigUI.style_label_body(badge, 10, Color(0.82, 0.22, 0.10))
		elif is_p2_slot:
			badge.text = "NGƯỜI CHƠI 2 (P2)"
			CAOrigUI.style_label_body(badge, 10, Color(0.10, 0.42, 0.84))
		elif occupied:
			badge.text = "ĐỒNG ĐỘI AI #%d" % (slot_i - human_count + 1)
			CAOrigUI.style_label_body(badge, 10, Color(0.76, 0.18, 0.18))
		else:
			badge.text = "Ô TỔ ĐỘI #%d" % (slot_i + 1)
			CAOrigUI.style_label_body(badge, 10, Color(0.42, 0.48, 0.56))
		cvb.add_child(badge)

		if occupied:
			var cid: int = ctx.selected_character_id if slot_i == 0 else (ctx.selected_character_id_p2 if is_p2_slot else ((ctx.selected_character_id + slot_i) % CHAR_IDS.size()))
			var cc := CenterContainer.new()
			var slot_ld: Dictionary = ctx.get_active_cosmetic_loadout() if slot_i == 0 else (ctx.get_p2_cosmetic_loadout() if is_p2_slot else {})
			cc.add_child(CAOrigUI.create_char_portrait(cid, catalog, Vector2(54.0, 54.0), slot_ld))
			cvb.add_child(cc)

			var n_lbl := Label.new()
			n_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			n_lbl.text = ctx.player_name if slot_i == 0 else (ctx.player2_name if is_p2_slot else CAOrigUI.get_char_vn_name(cid))
			CAOrigUI.style_label_body(n_lbl, 11)
			cvb.add_child(n_lbl)

			if slot_i == 0 or is_p2_slot:
				var rdy := Label.new()
				rdy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				rdy.text = "★ P2 SẴN SÀNG" if is_p2_slot else "★ SẴN SÀNG"
				CAOrigUI.style_label_body(rdy, 10, Color(0.10, 0.46, 0.80) if is_p2_slot else Color(0.12, 0.56, 0.20))
				cvb.add_child(rdy)
			else:
				var rem_btn := Button.new()
				rem_btn.text = "Đóng ô"
				CAOrigUI.style_button(rem_btn, "red")
				var target_cnt: int = maxi(slot_i - human_count, 0)
				rem_btn.pressed.connect(func() -> void:
					ctx.room_bot_count = target_cnt
					_refresh_prepare_screen(stage)
				)
				cvb.add_child(rem_btn)
		else:
			var add_btn := Button.new()
			add_btn.text = "+ Đồng đội AI"
			add_btn.custom_minimum_size = Vector2(0.0, 56.0)
			CAOrigUI.style_button(add_btn, "card")
			var target_allies: int = slot_i - human_count + 1
			add_btn.pressed.connect(func() -> void:
				ctx.room_bot_count = clampi(target_allies, 0, 4 - human_count)
				_refresh_prepare_screen(stage)
			)
			cvb.add_child(add_btn)

		grid.add_child(card)


func _build_prepare_layout_ai_battle(stage: PrepareStage) -> void:
	# Authentic Boom Online AI Battle: AI Level Bar (Lv.1-Lv.5) + 2 Side-by-Side Factions (Red vs Blue)
	var tier_bar := HBoxContainer.new()
	tier_bar.add_theme_constant_override("separation", 5)
	_prepare_layout_host.add_child(tier_bar)

	var tl := Label.new()
	tl.text = "Cấp độ Máy AI:"
	CAOrigUI.style_label_title(tl, 12, Color(1.0, 0.94, 0.62))
	tier_bar.add_child(tl)

	for lv in range(1, 6):
		var cur_lv: int = lv
		var is_sel: bool = (ctx.ai_battle_tier == lv)
		var lb := Button.new()
		lb.text = ("★ " if is_sel else "") + "Lv.%d" % lv
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		CAOrigUI.style_button(lb, "gold" if is_sel else "blue")
		lb.pressed.connect(func() -> void:
			ctx.ai_battle_tier = cur_lv
			_refresh_prepare_screen(stage)
		)
		tier_bar.add_child(lb)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 6)
	_prepare_layout_host.add_child(split)

	# Left Faction: RED (Player + up to 3 Ally AI)
	var red_box := PanelContainer.new()
	red_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	red_box.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.98, 0.91, 0.90), Color(0.84, 0.22, 0.18), 10, 2, 6, 6, 2))
	split.add_child(red_box)

	var r_vb := VBoxContainer.new()
	r_vb.add_theme_constant_override("separation", 4)
	red_box.add_child(r_vb)

	var r_hdr := Label.new()
	r_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r_hdr.text = "PHE NGƯỜI CHƠI (ĐỎ)"
	CAOrigUI.style_label_body(r_hdr, 12, Color(0.76, 0.14, 0.12))
	r_vb.add_child(r_hdr)

	var red_grid := GridContainer.new()
	red_grid.columns = 2
	red_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	red_grid.add_theme_constant_override("h_separation", 4)
	red_grid.add_theme_constant_override("v_separation", 4)
	r_vb.add_child(red_grid)

	var is_2p: bool = ctx.is_two_player_mode()
	var human_count: int = 2 if is_2p else 1
	for i in range(4):
		var is_p2_slot: bool = is_2p and i == 1
		var occ: bool = (i < human_count + ctx.ai_ally_count)
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(96.0, 108.0)
		card.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(1.0, 0.97, 0.94) if occ else Color(0.92, 0.88, 0.88, 0.7), Color(0.14, 0.46, 0.88) if is_p2_slot else (Color(0.86, 0.24, 0.20) if occ else Color(0.68, 0.56, 0.56)), 8, 2, 4, 4, 1))
		var cvb := VBoxContainer.new()
		cvb.alignment = BoxContainer.ALIGNMENT_CENTER
		cvb.add_theme_constant_override("separation", 2)
		card.add_child(cvb)
		if occ:
			var cid: int = ctx.selected_character_id if i == 0 else (ctx.selected_character_id_p2 if is_p2_slot else ((ctx.selected_character_id + i) % CHAR_IDS.size()))
			var cc := CenterContainer.new()
			var slot_ld: Dictionary = ctx.get_active_cosmetic_loadout() if i == 0 else (ctx.get_p2_cosmetic_loadout() if is_p2_slot else {})
			cc.add_child(CAOrigUI.create_char_portrait(cid, catalog, Vector2(40.0, 40.0), slot_ld))
			cvb.add_child(cc)
			var nl := Label.new()
			nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nl.text = ctx.player_name if i == 0 else (ctx.player2_name if is_p2_slot else ("Đồng đội %d" % (i - human_count + 1)))
			CAOrigUI.style_label_body(nl, 10)
			cvb.add_child(nl)
			if i == 0 or is_p2_slot:
				var rl := Label.new()
				rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				rl.text = "★ P2 (NGƯỜI)" if is_p2_slot else "★ P1 (BẠN)"
				CAOrigUI.style_label_body(rl, 9, Color(0.10, 0.46, 0.80) if is_p2_slot else Color(0.12, 0.56, 0.20))
				cvb.add_child(rl)
			else:
				var rb := Button.new()
				rb.text = "Bỏ"
				CAOrigUI.style_button(rb, "red")
				rb.add_theme_font_size_override("font_size", 9)
				var new_allies: int = maxi(i - human_count, 0)
				rb.pressed.connect(func() -> void:
					ctx.ai_ally_count = new_allies
					_refresh_prepare_screen(stage)
				)
				cvb.add_child(rb)
		else:
			var ab := Button.new()
			ab.text = "+ Đồng đội"
			ab.custom_minimum_size = Vector2(0.0, 40.0)
			CAOrigUI.style_button(ab, "card")
			ab.add_theme_font_size_override("font_size", 10)
			var set_allies: int = i - human_count + 1
			ab.pressed.connect(func() -> void:
				ctx.ai_ally_count = clampi(set_allies, 0, 4 - human_count)
				_refresh_prepare_screen(stage)
			)
			cvb.add_child(ab)
		red_grid.add_child(card)

	# Center VS emblem
	var vs_cc := CenterContainer.new()
	vs_cc.custom_minimum_size = Vector2(36.0, 0.0)
	var vs_badge := PanelContainer.new()
	vs_badge.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.98, 0.72, 0.10), Color(0.54, 0.24, 0.0), 16, 2, 6, 6, 2))
	var vs_lbl := Label.new()
	vs_lbl.text = "VS"
	CAOrigUI.style_label_title(vs_lbl, 14, Color(1.0, 1.0, 1.0))
	vs_badge.add_child(vs_lbl)
	vs_cc.add_child(vs_badge)
	split.add_child(vs_cc)

	# Right Faction: BLUE (1 to 4 Enemy AI Squad)
	var blue_box := PanelContainer.new()
	blue_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	blue_box.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.89, 0.95, 1.0), Color(0.14, 0.46, 0.88), 10, 2, 6, 6, 2))
	split.add_child(blue_box)

	var b_vb := VBoxContainer.new()
	b_vb.add_theme_constant_override("separation", 4)
	blue_box.add_child(b_vb)

	var b_hdr := Label.new()
	b_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b_hdr.text = "PHE MÁY AI (XANH • Lv.%d)" % ctx.ai_battle_tier
	CAOrigUI.style_label_body(b_hdr, 12, Color(0.08, 0.34, 0.76))
	b_vb.add_child(b_hdr)

	var blue_grid := GridContainer.new()
	blue_grid.columns = 2
	blue_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	blue_grid.add_theme_constant_override("h_separation", 4)
	blue_grid.add_theme_constant_override("v_separation", 4)
	b_vb.add_child(blue_grid)

	for i in range(4):
		var occ: bool = (i < ctx.ai_enemy_count)
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(96.0, 108.0)
		card.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.94, 0.98, 1.0) if occ else Color(0.86, 0.90, 0.95, 0.7), Color(0.14, 0.48, 0.88) if occ else Color(0.55, 0.65, 0.75), 8, 2, 4, 4, 1))
		var cvb := VBoxContainer.new()
		cvb.alignment = BoxContainer.ALIGNMENT_CENTER
		cvb.add_theme_constant_override("separation", 2)
		card.add_child(cvb)
		if occ:
			var cid: int = (ctx.selected_character_id + 4 + i) % CHAR_IDS.size()
			var cc := CenterContainer.new()
			cc.add_child(CAOrigUI.create_char_portrait(cid, catalog, Vector2(40.0, 40.0)))
			cvb.add_child(cc)
			var nl := Label.new()
			nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nl.text = "AI #%d (%s)" % [i + 1, CAOrigUI.get_char_vn_name(cid).split(" ")[0]]
			CAOrigUI.style_label_body(nl, 10)
			cvb.add_child(nl)
			if i == 0:
				var rl := Label.new()
				rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				rl.text = "ĐỘI TRƯỞNG AI"
				CAOrigUI.style_label_body(rl, 9, Color(0.08, 0.36, 0.78))
				cvb.add_child(rl)
			else:
				var rb := Button.new()
				rb.text = "Giảm AI"
				CAOrigUI.style_button(rb, "red")
				rb.add_theme_font_size_override("font_size", 9)
				var new_enemies: int = maxi(i, 1)
				rb.pressed.connect(func() -> void:
					ctx.ai_enemy_count = new_enemies
					_refresh_prepare_screen(stage)
				)
				cvb.add_child(rb)
		else:
			var ab := Button.new()
			ab.text = "+ Thêm AI"
			ab.custom_minimum_size = Vector2(0.0, 40.0)
			CAOrigUI.style_button(ab, "card")
			ab.add_theme_font_size_override("font_size", 10)
			var set_enemies: int = i + 1
			ab.pressed.connect(func() -> void:
				ctx.ai_enemy_count = clampi(set_enemies, 1, 4)
				_refresh_prepare_screen(stage)
			)
			cvb.add_child(ab)
		blue_grid.add_child(card)


func _build_prepare_layout_practice(stage: PrepareStage) -> void:
	# Authentic Boom Online Practice Room: Solo Player Card + Practice Drill Guide
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 10)
	_prepare_layout_host.add_child(split)

	var left_card := PanelContainer.new()
	left_card.custom_minimum_size = Vector2(204.0, 0.0)
	left_card.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.99, 0.96, 0.86), Color(0.95, 0.58, 0.12), 12, 3, 10, 10, 3))
	split.add_child(left_card)

	var lvb := VBoxContainer.new()
	lvb.alignment = BoxContainer.ALIGNMENT_CENTER
	lvb.add_theme_constant_override("separation", 8)
	left_card.add_child(lvb)

	var is_2p: bool = ctx.is_two_player_mode()
	var l_badge := Label.new()
	l_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l_badge.text = "PHÒNG TẬP LUYỆN 2P (CÙNG MÁY)" if is_2p else "PHÒNG TẬP LUYỆN CÁ NHÂN"
	CAOrigUI.style_label_body(l_badge, 11, Color(0.80, 0.28, 0.06))
	lvb.add_child(l_badge)

	var cc := CenterContainer.new()
	if is_2p:
		var p_row := HBoxContainer.new()
		p_row.add_theme_constant_override("separation", 10)
		p_row.add_child(CAOrigUI.create_char_portrait(ctx.selected_character_id, catalog, Vector2(64.0, 64.0), ctx.get_active_cosmetic_loadout()))
		p_row.add_child(CAOrigUI.create_char_portrait(ctx.selected_character_id_p2, catalog, Vector2(64.0, 64.0), ctx.get_p2_cosmetic_loadout()))
		cc.add_child(p_row)
	else:
		cc.add_child(CAOrigUI.create_char_portrait(ctx.selected_character_id, catalog, Vector2(78.0, 78.0), ctx.get_active_cosmetic_loadout()))
	lvb.add_child(cc)

	var nl := Label.new()
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if is_2p:
		nl.text = "P1: %s\nP2: %s" % [ctx.player_name, ctx.player2_name]
	else:
		nl.text = "%s (%s)" % [ctx.player_name, CAOrigUI.get_char_vn_name(ctx.selected_character_id)]
	CAOrigUI.style_label_body(nl, 12)
	lvb.add_child(nl)

	var gear := Label.new()
	gear.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gear.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gear.text = "Trang bị sẵn (mỗi người):\n3 Bóng nước • 3 Tia • 3 Kim • Sâm • Phi tiêu" if is_2p else "Trang bị sẵn:\n3 Bóng nước • 3 Tia nước • 3 Kim giải cứu"
	CAOrigUI.style_label_body(gear, 11, Color(0.14, 0.46, 0.22))
	lvb.add_child(gear)

	if not is_2p:
		var btn_dummy := Button.new()
		btn_dummy.text = "Bot bia tập: BẬT (1 Bot)" if ctx.practice_dummy_enabled else "Bot bia tập: TẮT (Solo)"
		CAOrigUI.style_button(btn_dummy, "green" if ctx.practice_dummy_enabled else "blue")
		btn_dummy.pressed.connect(func() -> void:
			ctx.practice_dummy_enabled = not ctx.practice_dummy_enabled
			_refresh_prepare_screen(stage)
		)
		lvb.add_child(btn_dummy)

	var guide_card := PanelContainer.new()
	guide_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(guide_card)
	split.add_child(guide_card)

	var gvb := VBoxContainer.new()
	gvb.add_theme_constant_override("separation", 6)
	guide_card.add_child(gvb)

	var ghdr := Label.new()
	ghdr.text = "MỤC TIÊU & PHÍM TẮT TẬP LUYỆN"
	CAOrigUI.style_label_body(ghdr, 13, Color(0.08, 0.34, 0.72))
	gvb.add_child(ghdr)

	var gbody := Label.new()
	gbody.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gbody.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if is_2p:
		gbody.text = "• P1: [W/A/S/D] đi • [Space / LShift] đặt bóng • [E / LCtrl] Kim/Đồ • [1~6] Túi đồ • [Q] Skill\n• P2: [↑↓←→] đi • [Enter / RShift / NP0] đặt bóng • [/ / RCtrl] Kim/Đồ • [7~= / NP1~6] Túi đồ\n• [F5]: Chơi lại ngay  |  [F6]: Đổi bản đồ  |  [ESC]: Về phòng\n\nMẹo 2P: Cả hai đều có đủ Bóng, Kim, Nhân Sâm, Bàn nhảy, Phi tiêu, Bẫy & Bom điều khiển để tập luyện!"
	else:
		gbody.text = "• [WASD / Mũi tên]: Di chuyển lướt góc 40×40px chuẩn gốc\n• [Space]: Đặt bóng nước phá thùng & ăn vật phẩm\n• [E / Shift / Ctrl]: Dùng Kim tự thoát & vật phẩm chủ động • [1~6] Túi đồ\n• [Q]: Kích hoạt kỹ năng né đòn / miễn nhiễm\n• [R / F5]: Chơi lại ngay lập tức  |  [M / F6]: Đổi bản đồ nhanh\n\nMẹo: Tắt 'Bot bia tập' nếu muốn luyện tập đặt bóng tự do 1 mình không giới hạn!"
	CAOrigUI.style_label_body(gbody, 11 if is_2p else 12)
	gvb.add_child(gbody)


func _refresh_hidden_catch_screen(stage: HiddenCatchGameStage) -> void:
	if stage == null:
		return
	if stage.hidden_target_count <= 0:
		stage.configure_round(5, 3)
	_hc_secret_indices.clear()
	var picks: Array[int] = [2, 5, 9, 12, 14]
	for p: int in picks:
		_hc_secret_indices[p] = true
	for i in range(_hc_buttons.size()):
		_hc_buttons[i].disabled = false
		_hc_buttons[i].text = "Điểm %d" % (i + 1)
		CAOrigUI.style_button(_hc_buttons[i], "card")
	_hc_status_label.text = "Đã tìm thấy: %d / %d điểm khác biệt (Điểm: %d)" % [
		stage.found_target_count,
		stage.hidden_target_count,
		int(stage.team_scores.get(0, 0)),
	]


# ==============================================================================
# MAP SELECT & CREATE ROOM MODAL LOGIC (WindowMan + UIDialog)
# ==============================================================================
func _populate_map_theme_filter() -> void:
	if _map_modal_theme_opt == null:
		return
	_map_modal_theme_opt.clear()
	_map_modal_theme_opt.add_item("Tất cả chủ đề (%d bản đồ)" % available_maps.size(), 0)
	_map_modal_theme_opt.set_item_metadata(0, "")
	var seen: Dictionary = {}
	var idx: int = 1
	for mname: String in available_maps:
		var tkey: String = CAOrigUI.get_map_theme_key(mname)
		if tkey.is_empty() or seen.has(tkey):
			continue
		seen[tkey] = true
		var minfo: Dictionary = CAOrigUI.get_map_vn_info(mname)
		_map_modal_theme_opt.add_item("%s (%s)" % [str(minfo["theme_vn"]), tkey], idx)
		_map_modal_theme_opt.set_item_metadata(idx, tkey)
		idx += 1


func _open_map_modal() -> void:
	if _map_modal_backdrop == null:
		return
	_map_modal_backdrop.visible = true
	if ctx != null and ctx.window_man != null:
		_map_uidialog = ctx.map_select_dlg if ctx.map_select_dlg != null else UIDialog.new()
		_map_uidialog.create({"id": 5001}, true)
		ctx.window_man.push_dialog(_map_uidialog)
	_refresh_map_modal_list()


func _close_map_modal() -> void:
	if _map_modal_backdrop != null:
		_map_modal_backdrop.visible = false
	if ctx != null and ctx.window_man != null and _map_uidialog != null:
		ctx.window_man.pop_dialog(_map_uidialog)
		_map_uidialog = null


func _refresh_map_modal_list() -> void:
	if _map_modal_list == null:
		return
	var sel_idx: int = _map_modal_theme_opt.selected if _map_modal_theme_opt != null else 0
	var wanted_theme: String = str(_map_modal_theme_opt.get_item_metadata(maxi(sel_idx, 0))) if _map_modal_theme_opt != null and _map_modal_theme_opt.item_count > 0 else ""
	_filtered_maps.clear()
	_map_modal_list.clear()
	var current_sel: int = 0
	for mname: String in available_maps:
		var tkey: String = CAOrigUI.get_map_theme_key(mname)
		if not wanted_theme.is_empty() and tkey != wanted_theme:
			continue
		var minfo: Dictionary = CAOrigUI.get_map_vn_info(mname)
		if ctx != null and mname == ctx.selected_map_name:
			current_sel = _filtered_maps.size()
		_filtered_maps.append(mname)
		_map_modal_list.add_item("%s  —  [%s]" % [str(minfo["name_vn"]), str(minfo["theme_vn"])])
	if _map_modal_list.item_count > 0:
		_map_modal_list.select(current_sel)
		_on_map_modal_item_selected(current_sel)


func _on_map_modal_item_selected(index: int) -> void:
	if index < 0 or index >= _filtered_maps.size():
		return
	var mname: String = _filtered_maps[index]
	var minfo: Dictionary = CAOrigUI.get_map_vn_info(mname)
	_map_modal_desc.text = "%s (%s): %s" % [str(minfo["name_vn"]), str(minfo["theme_vn"]), str(minfo["desc_vn"])]


func _confirm_map_modal() -> void:
	if ctx == null or _map_modal_list == null:
		return
	var sel: PackedInt32Array = _map_modal_list.get_selected_items()
	if not sel.is_empty():
		var idx: int = sel[0]
		if idx >= 0 and idx < _filtered_maps.size():
			var chosen: String = _filtered_maps[idx]
			ctx.selected_map_name = chosen
			ctx.map_select_dlg.select_map(chosen)
			if router != null and router.current_stage is PrepareStage:
				(router.current_stage as PrepareStage).apply_map_selection(chosen)
	_close_map_modal()
	if router != null and router.current_stage is PrepareStage:
		_refresh_prepare_screen(router.current_stage as PrepareStage)


func _open_create_modal() -> void:
	if _create_modal_backdrop == null:
		return
	if ctx != null and _create_title_edit != null:
		_create_title_edit.text = "Phòng của %s" % ctx.player_name
	if _create_password_edit != null:
		_create_password_edit.text = ""
	_update_create_layout_preview()
	_create_modal_backdrop.visible = true
	if ctx != null and ctx.window_man != null:
		_create_uidialog = CreateDlgRenew.new()
		_create_uidialog.create({"id": 5002}, true)
		ctx.window_man.push_dialog(_create_uidialog)


func _close_create_modal() -> void:
	if _create_modal_backdrop != null:
		_create_modal_backdrop.visible = false
	if ctx != null and ctx.window_man != null and _create_uidialog != null:
		ctx.window_man.pop_dialog(_create_uidialog)
		_create_uidialog = null


func _confirm_create_room() -> void:
	if router == null or ctx == null:
		return
	var title: String = _create_title_edit.text.strip_edges() if _create_title_edit != null else "Phòng Mới"
	if title.is_empty():
		title = "Phòng của %s" % ctx.player_name
	var pwd: String = _create_password_edit.text if _create_password_edit != null else ""
	var mode_idx: int = _create_mode_opt.selected if _create_mode_opt != null else 0
	var chosen_mode: int = ctx.selected_game_mode
	if mode_idx >= 0 and mode_idx < MODE_OPTIONS.size():
		chosen_mode = int(MODE_OPTIONS[mode_idx]["id"])
		ctx.selected_game_mode = chosen_mode
	if _create_uidialog is CreateDlgRenew:
		(_create_uidialog as CreateDlgRenew).configure(title, chosen_mode, -1, pwd)
		(_create_uidialog as CreateDlgRenew).confirm_create()
	_close_create_modal()
	var st: Stage = router.enter_stage(StageEnums.EStageId.STAGE_PREPARE)
	var ps: PrepareStage = st as PrepareStage
	if ps != null:
		ps.room_id = 200
		ps.room_title = title
		ps.configure_for_mode(chosen_mode)
		_refresh_prepare_screen(ps)


# ==============================================================================
# ACTIONS
# ==============================================================================
func _on_hc_tile_pressed(idx: int) -> void:
	if router == null or not (router.current_stage is HiddenCatchGameStage):
		return
	var hc: HiddenCatchGameStage = router.current_stage as HiddenCatchGameStage
	var btn: Button = _hc_buttons[idx]
	btn.disabled = true
	if _hc_secret_indices.has(idx):
		btn.text = "★ ĐÚNG! +100"
		CAOrigUI.style_button(btn, "gold")
		hc.record_find(0, 100)
		if hc.found_target_count >= hc.hidden_target_count and ctx != null:
			ctx.on_match_completed(GameplayEnums.EGameResult.RESULT_WIN)
			_hc_status_label.text = "HOÀN THÀNH %d/%d! Chiến thắng! (+Lucci & EXP)" % [hc.found_target_count, hc.hidden_target_count]
		else:
			_hc_status_label.text = "Đã tìm thấy: %d / %d (Điểm: %d)" % [hc.found_target_count, hc.hidden_target_count, int(hc.team_scores.get(0, 0))]
	else:
		btn.text = "Trống"


func _authenticate_login_inputs() -> bool:
	if ctx == null:
		return false
	var id_txt: String = _nick_edit.text if _nick_edit != null else ""
	var pw_txt: String = _pass_edit.text if _pass_edit != null else ""
	var res: Dictionary = ctx.login_mock_account(id_txt, pw_txt, false)
	if not bool(res.get("ok", false)):
		_show_login_notice("⚠ " + str(res.get("error", "Đăng nhập thất bại.")))
		return false
	_hide_login_notice()
	if ctx.is_two_player_mode() and _nick2_edit != null:
		ctx.select_mock_p2_account(_nick2_edit.text)
	elif _nick2_edit != null:
		ctx.set_player2_name(_nick2_edit.text)
	return true


func _on_login_pressed() -> void:
	if ctx == null or router == null:
		return
	if not _authenticate_login_inputs():
		return
	var ls: LoginStage = router.current_stage as LoginStage
	if ls != null:
		ls.save_account_id = _save_id_check.button_pressed if _save_id_check != null else false
		ls.begin_login(ctx.player_name)
		ls.complete_login(true, 0)
	else:
		router.enter_stage(StageEnums.EStageId.STAGE_SELECT_SERVER)


func _on_quick_play_pressed() -> void:
	if ctx != null:
		if not _authenticate_login_inputs():
			return
	quick_play_requested.emit()


func _enter_channel_by_idx(idx: int) -> void:
	if router == null:
		return
	var safe_i: int = clampi(idx, 0, _server_defs.size() - 1)
	var sd: Dictionary = _server_defs[safe_i]
	if ctx != null and ctx.channel_cache != null:
		ctx.channel_cache.selected_channel_id = int(sd["channel_id"])
	var ss: SelectServerStage = router.current_stage as SelectServerStage
	if ss != null:
		ss.select_channel(int(sd["id"]), int(sd["channel_id"]), int(sd["type"]))
	else:
		router.enter_stage(StageEnums.EStageId.STAGE_LOBBY)


func _join_room_preset(idx: int) -> void:
	if router == null or ctx == null:
		return
	var preset: Dictionary = _lobby_presets[clampi(idx, 0, _lobby_presets.size() - 1)]
	ctx.selected_game_mode = int(preset["mode"])
	var wanted_map: String = str(preset["map"])
	if available_maps.has(wanted_map):
		ctx.selected_map_name = wanted_map
	ctx.room_bot_count = int(preset["bots"])
	var st: Stage = router.enter_stage(StageEnums.EStageId.STAGE_PREPARE)
	var ps: PrepareStage = st as PrepareStage
	if ps != null:
		ps.room_id = int(preset["id"])
		ps.room_title = str(preset["title"])
		_refresh_prepare_screen(ps)


func _on_practice_pressed() -> void:
	if router == null or ctx == null:
		return
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_PRACTICE
	ctx.room_bot_count = 1
	var st: Stage = router.enter_stage(StageEnums.EStageId.STAGE_PREPARE)
	var ps: PrepareStage = st as PrepareStage
	if ps != null:
		ps.room_id = 999
		ps.room_title = "Phòng Tập Luyện"
		_refresh_prepare_screen(ps)


func _on_hidden_catch_pressed() -> void:
	if router != null:
		router.enter_stage(StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME)


func _on_send_chat_pressed(input_edit: LineEdit, log_lbl: Label) -> void:
	if input_edit == null or log_lbl == null or ctx == null:
		return
	var msg: String = input_edit.text.strip_edges()
	if msg.is_empty():
		return
	input_edit.clear()
	var parsed: Dictionary = ctx.chat_cmd.parse(msg)
	var out_line: String = ""
	if int(parsed.get("command", ChatCommand.CMD_NONE)) != ChatCommand.CMD_NONE:
		out_line = "[Lệnh] %s" % str(parsed.get("arg", msg))
	else:
		out_line = "[%s] %s" % [ctx.player_name, msg]
		ctx.guild_msg_mgr.push_message(ctx.player_name, msg, router.total_ticks if router != null else 0)
	var lines: PackedStringArray = log_lbl.text.split("\n")
	lines.append(out_line)
	while lines.size() > 5:
		lines.remove_at(0)
	log_lbl.text = "\n".join(lines)


func _on_random_map_pressed() -> void:
	if ctx == null or available_maps.is_empty():
		return
	var seed_i: int = (router.total_ticks if router != null else 0) + Time.get_ticks_msec()
	var chosen: String = ctx.map_select_dlg.select_random(seed_i)
	if not chosen.is_empty():
		ctx.selected_map_name = chosen
		if router != null and router.current_stage is PrepareStage:
			(router.current_stage as PrepareStage).apply_map_selection(chosen)
			_refresh_prepare_screen(router.current_stage as PrepareStage)
		stage_action_toast.emit("Bản đồ ngẫu nhiên: %s" % chosen)


func _on_mode_selected(index: int) -> void:
	if ctx == null or index < 0 or index >= MODE_OPTIONS.size():
		return
	ctx.selected_game_mode = int(MODE_OPTIONS[index]["id"])
	if router != null and router.current_stage is PrepareStage:
		_refresh_prepare_screen(router.current_stage as PrepareStage)


func _on_start_match_pressed() -> void:
	if router != null and router.current_stage is PrepareStage:
		var ps: PrepareStage = router.current_stage as PrepareStage
		ps.start_room_match()
	start_match_requested.emit()


func _on_server_back_to_login() -> void:
	if router != null:
		router.enter_stage(StageEnums.EStageId.STAGE_LOGIN)


func _on_lobby_change_channel_pressed() -> void:
	if router != null:
		router.enter_stage(StageEnums.EStageId.STAGE_SELECT_SERVER)


func _on_hc_back_to_lobby() -> void:
	if router != null:
		router.enter_stage(StageEnums.EStageId.STAGE_LOBBY)
