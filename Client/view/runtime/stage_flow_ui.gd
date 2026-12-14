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
var _create_modal_panel: PanelContainer = null
var _create_title_edit: LineEdit = null
var _create_password_edit: LineEdit = null
var _create_pwd_toggle: CACtrlToggle = null
var _create_mode_opt: OptionButton = null
var _create_layout_preview_lbl: CACtrlLabel = null
var _create_uidialog: UIDialog = null

var img_lib: CAImageLib = null
var window_man_view: CAWindowManagerView = null
var _login_view: LoginStageView = null
var _server_view: SelectServerStageView = null
var _lobby_view: LobbyStageView = null
var _lobby_square_view: LobbySquareView = null
var _shop_stage_view: ShopStageView = null
var _hidden_catch_view: HiddenCatchStageView = null
var _prepare_bg_view: CAStageBaseView = null
var _map_dlg_view: MapSelectDlgView = null

# Ported G3-G5 Interactive Modal Hub & FX Overlay
var _modal_scrim: ColorRect = null
var _option_dlg: GameOptionDlgView = null
var _guide_dlg: GuideTutorialDlgView = null
var _security_dlg: LoginSecurityDlgView = null
var _rpg_mode_dlg: RpgModeViews = null
var _shop_buy_dlg: ShopBuyPresentDlgView = null
var _special_market_dlg: ShopSpecialMarketDlgView = null
var _inventory_dlg: InventoryWndView = null
var _pet_dlg: PetAndCompanionWndView = null
var _magic_box_dlg: MagicBoxAndRewardDlgView = null
var _exchange_dlg: ExchangeAndScrollViews = null
var _social_dlg: SocialChatFriendDlgView = null
var _couple_dlg: CoupleDlgView = null
var _guild_dlg: GuildWndView = null
var _ranking_dlg: RankingLadderWndView = null
var _quest_title_dlg: QuestTitleWndView = null
var _event_navi_dlg: EventNaviWndView = null
var _minigame_dlg: MinigameCareDlgView = null
var _profile_party_dlg: ProfilePartySystemDlgView = null
var _utility_dlg: UtilityAdminMinigameDlgView = null
var _fx_overlay: CAUiFxOverlayView = null
var _hub_dialogs: Array[Control] = []

# Aliases into LoginStageView (for auth & smoke test compatibility)
var _nick_edit: LineEdit = null
var _pass_edit: LineEdit = null
var _nick2_edit: LineEdit = null
var _pass2_edit: LineEdit = null
var _save_id_check: CheckBox = null

# Select Server definitions (mirrors CSelectServerStage 5 tabs: Novice, Free, Ladder, Special, Event)
var _server_selected_idx: int = 0
var _server_defs: Array[Dictionary] = [
	# Tab 0: Novice (Tân Thủ)
	{"id": 1, "channel_id": 1, "type": StageEnums.EChannelType.CHANNEL_NOVICE, "sprite": "SelectServerStage/CH_ChBar_Novice", "variant": "green", "name": "Tân Thủ 01", "sub": "Dành cho người mới bắt đầu - Tốc độ chuẩn", "users": 34, "max_users": 200, "has_square": true},
	{"id": 102, "channel_id": 102, "type": StageEnums.EChannelType.CHANNEL_NOVICE, "sprite": "SelectServerStage/CH_ChBar_Novice", "variant": "green", "name": "Tân Thủ 02", "sub": "Luyện tập cơ bản", "users": 18, "max_users": 200},
	{"id": 103, "channel_id": 103, "type": StageEnums.EChannelType.CHANNEL_NOVICE, "sprite": "SelectServerStage/CH_ChBar_Novice", "variant": "green", "name": "Tân Thủ 03", "sub": "Tốc độ chuẩn cho người mới", "users": 52, "max_users": 200},
	{"id": 104, "channel_id": 104, "type": StageEnums.EChannelType.CHANNEL_NOVICE, "sprite": "SelectServerStage/CH_ChBar_Novice", "variant": "green", "name": "Tân Thủ 04", "sub": "Tân thủ tự do", "users": 12, "max_users": 200},
	# Tab 1: Free (Tự Do — 10 channels to exercise 2-page CH_Bt_ChNum pagination)
	{"id": 2, "channel_id": 2, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Tự Do 01", "sub": "Tất cả chế độ PvP, Cướp Cờ, Zombie, Đội Trưởng", "users": 146, "max_users": 200, "has_square": true},
	{"id": 202, "channel_id": 202, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Tự Do 02", "sub": "Đấu tự do cổ điển", "users": 112, "max_users": 200, "has_square": true},
	{"id": 203, "channel_id": 203, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Tự Do 03", "sub": "Đấu tự do mọi cấp độ", "users": 84, "max_users": 200},
	{"id": 204, "channel_id": 204, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Tự Do 04", "sub": "Đấu tự do tốc độ cao", "users": 67, "max_users": 200},
	{"id": 205, "channel_id": 205, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Tự Do 05", "sub": "Đấu đội & Cướp cờ", "users": 91, "max_users": 200},
	{"id": 206, "channel_id": 206, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Tự Do 06", "sub": "Chế độ Zombie & Đội Trưởng", "users": 54, "max_users": 200},
	{"id": 207, "channel_id": 207, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Tự Do 07", "sub": "Phòng đấu cộng đồng", "users": 29, "max_users": 200},
	{"id": 208, "channel_id": 208, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Tự Do 08", "sub": "Phòng đấu cộng đồng", "users": 41, "max_users": 200},
	{"id": 209, "channel_id": 209, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Tự Do 09", "sub": "Phòng đấu cộng đồng", "users": 19, "max_users": 200},
	{"id": 210, "channel_id": 210, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Tự Do 10", "sub": "Phòng đấu cộng đồng", "users": 8, "max_users": 200},
	# Tab 2: Ladder (Đấu Hạng)
	{"id": 3, "channel_id": 3, "type": StageEnums.EChannelType.CHANNEL_LADDER, "sprite": "SelectServerStage/CH_ChBar_Ladder", "variant": "gold", "name": "Đấu Hạng 01", "sub": "Thi đấu tính điểm xếp hạng mùa giải", "users": 88, "max_users": 200},
	{"id": 302, "channel_id": 302, "type": StageEnums.EChannelType.CHANNEL_LADDER, "sprite": "SelectServerStage/CH_ChBar_Ladder", "variant": "gold", "name": "Đấu Hạng 02", "sub": "Thi đấu xếp hạng đội", "users": 56, "max_users": 200},
	{"id": 303, "channel_id": 303, "type": StageEnums.EChannelType.CHANNEL_LADDER, "sprite": "SelectServerStage/CH_ChBar_Ladder", "variant": "gold", "name": "Đấu Hạng Cao Thủ", "sub": "Dành cho cao thủ xếp hạng", "users": 124, "max_users": 200},
	{"id": 304, "channel_id": 304, "type": StageEnums.EChannelType.CHANNEL_LADDER, "sprite": "SelectServerStage/CH_ChBar_Ladder", "variant": "gold", "name": "Đấu Hạng Tự Do", "sub": "Thi đấu giao hữu xếp hạng", "users": 32, "max_users": 200},
	# Tab 3: Special (Săn Boss / RPG Raid)
	{"id": 4, "channel_id": 4, "type": StageEnums.EChannelType.CHANNEL_SPECIAL, "sprite": "SelectServerStage/CH_ChBar_Special", "variant": "purple", "name": "Săn Boss 01", "sub": "Săn Quái vật Mùa 1, Mùa 2 (Sand King)", "users": 108, "max_users": 200},
	{"id": 402, "channel_id": 402, "type": StageEnums.EChannelType.CHANNEL_SPECIAL, "sprite": "SelectServerStage/CH_ChBar_Special", "variant": "purple", "name": "Săn Boss 02", "sub": "Săn Boss & Đột kích nhóm", "users": 74, "max_users": 200},
	{"id": 403, "channel_id": 403, "type": StageEnums.EChannelType.CHANNEL_SPECIAL, "sprite": "SelectServerStage/CH_ChBar_Special", "variant": "purple", "name": "RPG Đột Kích 01", "sub": "Kênh chuyên biệt chế độ RPG", "users": 132, "max_users": 200, "is_rpg": true, "is_new": true},
	{"id": 404, "channel_id": 404, "type": StageEnums.EChannelType.CHANNEL_SPECIAL, "sprite": "SelectServerStage/CH_ChBar_Special", "variant": "purple", "name": "RPG Đột Kích 02", "sub": "Kênh chuyên biệt chế độ RPG", "users": 63, "max_users": 200, "is_rpg": true, "is_new": true},
	# Tab 4: Event & LAN
	{"id": 5, "channel_id": 5, "type": StageEnums.EChannelType.CHANNEL_EVENT, "sprite": "SelectServerStage/CH_ChBar_Event", "variant": "orange", "name": "Sự Kiện 01", "sub": "Kênh sự kiện đặc biệt & giải đấu", "users": 95, "max_users": 200, "has_square": true, "is_new": true},
	{"id": 502, "channel_id": 502, "type": StageEnums.EChannelType.CHANNEL_EVENT, "sprite": "SelectServerStage/CH_ChBar_Event", "variant": "orange", "name": "Sự Kiện 02", "sub": "Giải đấu cộng đồng", "users": 47, "max_users": 200},
	{"id": 503, "channel_id": 503, "type": StageEnums.EChannelType.CHANNEL_EVENT, "sprite": "SelectServerStage/CH_ChBar_Event", "variant": "orange", "name": "Mạng LAN UDP 01", "sub": "Tổ chức phòng chơi mạng nội bộ UDP :27015", "users": 15, "max_users": 200},
	{"id": 504, "channel_id": 504, "type": StageEnums.EChannelType.CHANNEL_EVENT, "sprite": "SelectServerStage/CH_ChBar_Event", "variant": "orange", "name": "Mạng LAN UDP 02", "sub": "Phòng chơi nội bộ tốc độ cao", "users": 6, "max_users": 200},
	# Hidden Catch mode channels (sub_994D51 == -56 / 0xC8)
	{"id": 901, "channel_id": 901, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Ẩn Số Tự Do 01", "sub": "Truy Tìm Ẩn Số", "users": 68, "max_users": 200, "is_hc": true},
	{"id": 902, "channel_id": 902, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Ẩn Số Tự Do 02", "sub": "Truy Tìm Ẩn Số", "users": 42, "max_users": 200, "is_hc": true},
	{"id": 903, "channel_id": 903, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Ẩn Số Tự Do 03", "sub": "Truy Tìm Ẩn Số", "users": 19, "max_users": 200, "is_hc": true},
	{"id": 904, "channel_id": 904, "type": StageEnums.EChannelType.CHANNEL_FREE, "sprite": "SelectServerStage/CH_ChBar_Free", "variant": "blue", "name": "Ẩn Số Cao Thủ 04", "sub": "Truy Tìm Ẩn Số", "users": 115, "max_users": 200, "is_hc": true},
]

# Prepare Room controls
var _prepare_top_bar: PanelContainer = null
var _prepare_slots_frame: PanelContainer = null
var _prepare_rchat_frame: PanelContainer = null
var _prepare_rc_inner: PanelContainer = null
var _prepare_right_frame: PanelContainer = null
var _prepare_ch_inner: PanelContainer = null
var _prepare_map_card: PanelContainer = null
var _prepare_header_lbl: CACtrlLabel = null
var _prepare_layout_host: VBoxContainer = null
var _prepare_char_edit_slot: int = 0
var _prepare_char_group: int = CharacterCatalog.GROUP_CORE
var _prepare_char_page: int = 0
var _prepare_char_toggle_row: HBoxContainer = null
var _prepare_btn_pick_p1: CACtrlButton = null
var _prepare_btn_pick_p2: CACtrlButton = null
var _prepare_char_group_row: HBoxContainer = null
var _prepare_char_group_btns: Array[CACtrlButton] = []
var _prepare_char_paginator: CACtrlPaginator = null
var _prepare_global_bar: CACtrlGlobalBar = null
var _prepare_char_grid: GridContainer = null
var _prepare_char_desc_lbl: CACtrlLabel = null
var _prepare_map_thumb: CACtrlImage = null
var _prepare_map_name_lbl: CACtrlLabel = null
var _prepare_map_desc_lbl: CACtrlLabel = null
var _prepare_mode_opt: OptionButton = null
var _prepare_info_lbl: CACtrlLabel = null
var _prepare_chat_log: CACtrlLabel = null
var _prepare_chat_input: LineEdit = null
var _prepare_bg_skin_key: String = ""

# Hidden Catch controls (legacy compatibility + HiddenCatchStageView)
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
	_build_lobby_square_screen()
	_build_shop_stage_screen()
	_build_prepare_screen()
	_build_hidden_catch_screen()
	_build_map_select_modal()
	_build_create_room_modal()
	_build_feature_modal_hub()

	window_man_view = CAWindowManagerView.new()
	add_child(window_man_view)

	_fx_overlay = CAUiFxOverlayView.new()
	add_child(_fx_overlay)


func _process(_delta: float) -> void:
	pass


func bind_runtime(p_ctx: AppContext, p_router: StageRouter, p_maps: Array[String], p_catalog: CatalogDB = null) -> void:
	ctx = p_ctx
	router = p_router
	catalog = p_catalog
	img_lib = CAImageLib.new(catalog)
	available_maps = p_maps.duplicate()
	if ctx != null and ctx.map_select_dlg != null:
		ctx.map_select_dlg.load_catalog(available_maps)
	if _login_view != null:
		_login_view.bind_context(ctx, img_lib, window_man_view)
	if _server_view != null:
		_server_view.bind_stage_services(ctx, img_lib, window_man_view)
		_server_view.refresh_assets()
	if _lobby_view != null:
		_lobby_view.bind_stage_services(ctx, img_lib, window_man_view)
		_lobby_view.refresh_assets()
	if _lobby_square_view != null:
		_lobby_square_view.bind_stage_services(ctx, img_lib, window_man_view)
		_lobby_square_view.refresh_assets()
	if _shop_stage_view != null:
		_shop_stage_view.bind_context(ctx, img_lib, window_man_view)
	if _hidden_catch_view != null:
		_hidden_catch_view.bind_context(ctx, img_lib, window_man_view)
	if _prepare_bg_view != null:
		_prepare_bg_view.bind_stage_services(ctx, img_lib, window_man_view)
		_prepare_bg_skin_key = "prepare"
		_prepare_bg_view.load_stage_background(CAUISkinRegistry.get_stage_backgrounds("prepare"))
		_sync_prepare_panel_transparency()
	if _prepare_root != null:
		CAUISkinRegistry.bind_tree_buttons(_prepare_root, img_lib, {
			7001: "rpg_accept",
			7002: "server_option",
			7003: "server_guide",
			7004: "lobby_inven",
			7005: "common_messenger",
			7006: "prepare_leave",
			7007: "common_ok",
			7010: "prepare_map",
			7011: "prepare_roominfo",
			7012: "prepare_start",
		})
	if _prepare_char_paginator != null:
		_prepare_char_paginator.bind_compact_sprites(img_lib)
	if _prepare_global_bar != null:
		_prepare_global_bar.bind_assets(img_lib)
		_prepare_global_bar.configure_for_stage("prepare")
	if _create_modal_panel != null:
		CAOrigUI.style_dialog_panel(_create_modal_panel, catalog, "Lobby/Dlg_LB-NMCreate")
	if _create_pwd_toggle != null:
		_create_pwd_toggle.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("create_checkbox"))
	if _create_modal_backdrop != null:
		CAUISkinRegistry.bind_tree_buttons(_create_modal_backdrop, img_lib, {
			7031: "create_ok",
			7032: "create_cancel",
			9999: "common_close",
		})
	if _map_dlg_view != null:
		_map_dlg_view.set_map_catalog(available_maps)
		_map_dlg_view.bind_image_lib(img_lib)
	_bind_feature_modal_hub()
	if _fx_overlay != null:
		_fx_overlay.bind_image_lib(img_lib)
	if ctx != null and ctx.event_config != null and not ctx.event_config.events_changed.is_connected(refresh_event_visuals):
		ctx.event_config.events_changed.connect(refresh_event_visuals)
	_populate_map_theme_filter()
	refresh_for_stage(router.current_stage if router != null else null)


func refresh_event_visuals() -> void:
	if router == null or router.current_stage == null:
		return
	var st: Stage = router.current_stage
	if st.stage_id == StageEnums.EStageId.STAGE_LOBBY and not (st is ShopStageNew):
		_refresh_lobby_screen(st as LobbyStage)
	elif st.stage_id == StageEnums.EStageId.STAGE_PREPARE:
		_refresh_prepare_screen(st as PrepareStage)
	elif st.stage_id == StageEnums.EStageId.STAGE_LOBBY_SQUARE or st.stage_id == StageEnums.EStageId.STAGE_SQUARE:
		if _lobby_square_view != null:
			_lobby_square_view.refresh_assets()


func has_open_modal() -> bool:
	for dlg: Control in _hub_dialogs:
		if dlg != null and dlg.visible:
			return true
	return (
		(_map_modal_backdrop != null and _map_modal_backdrop.visible)
		or (_create_modal_backdrop != null and _create_modal_backdrop.visible)
		or (_login_view != null and _login_view.is_helper_modal_open())
		or (window_man_view != null and window_man_view.has_open_modal())
	)


func close_active_modal() -> void:
	_close_map_modal()
	_close_create_modal()
	_close_hub_dialogs()
	if _login_view != null:
		_login_view.close_helper_modal()
	if window_man_view != null:
		window_man_view.close_all_modals()


func open_feature_dialog(dialog_key: String) -> void:
	_close_hub_dialogs()
	var opened: bool = true
	match dialog_key:
		"option":
			if _option_dlg != null:
				_option_dlg.open_dialog()
		"guide":
			if _guide_dlg != null:
				_guide_dlg.open_dialog(0)
		"security":
			if _security_dlg != null:
				_security_dlg.open_mode(LoginSecurityDlgView.ESecurityMode.MODE_SECOND_PWD)
		"rpg":
			if _rpg_mode_dlg != null:
				_rpg_mode_dlg.open_sheet(0)
		"special_market":
			if _special_market_dlg != null:
				_special_market_dlg.open_market(0)
		"inventory":
			if _inventory_dlg != null:
				_inventory_dlg.open_inventory(InventoryWndView.EInvenStrategy.STRAT_MY_INFO)
		"pet":
			if _pet_dlg != null:
				_pet_dlg.open_pet_window()
		"magic_box":
			if _magic_box_dlg != null:
				_magic_box_dlg.open_dialog(0)
		"exchange":
			if _exchange_dlg != null:
				_exchange_dlg.open_exchange("test02")
		"social":
			if _social_dlg != null:
				_social_dlg.open_social(0)
		"couple":
			if _couple_dlg != null:
				_couple_dlg.open_couple()
		"guild":
			if _guild_dlg != null:
				_guild_dlg.open_guild(0)
		"ranking":
			if _ranking_dlg != null:
				_ranking_dlg.open_ranking(0)
		"quest":
			if _quest_title_dlg != null:
				_quest_title_dlg.open_quests(0)
		"event":
			if _event_navi_dlg != null:
				_event_navi_dlg.open_navi()
		"minigame":
			if _minigame_dlg != null:
				_minigame_dlg.open_minigame(0)
		"profile":
			if _profile_party_dlg != null:
				_profile_party_dlg.open_profile(0)
		"utility":
			if _utility_dlg != null:
				_utility_dlg.open_utility(0)
		_:
			opened = false
	if _modal_scrim != null:
		_modal_scrim.visible = opened


func _close_hub_dialogs() -> void:
	for dlg: Control in _hub_dialogs:
		if dlg != null:
			dlg.visible = false
	if _modal_scrim != null:
		_modal_scrim.visible = false


func _sync_scrim_visibility() -> void:
	if _modal_scrim == null:
		return
	for dlg: Control in _hub_dialogs:
		if dlg != null and dlg.visible:
			_modal_scrim.visible = true
			return
	_modal_scrim.visible = false


func refresh_for_stage(stage: Stage) -> void:
	close_active_modal()
	if stage == null:
		visible = false
		return
	var sid: int = stage.stage_id
	var is_shop_stage: bool = (stage is ShopStageNew)
	var is_square_stage: bool = (sid == StageEnums.EStageId.STAGE_LOBBY_SQUARE or sid == StageEnums.EStageId.STAGE_SQUARE)
	var show_flow: bool = (sid != StageEnums.EStageId.STAGE_GAME)
	visible = show_flow

	var has_stage_bg: bool = false
	if sid == StageEnums.EStageId.STAGE_LOGIN and _login_view != null:
		has_stage_bg = _login_view.has_bg_sprite
	elif sid == StageEnums.EStageId.STAGE_SELECT_SERVER and _server_view != null:
		has_stage_bg = _server_view.has_bg_sprite
	elif sid == StageEnums.EStageId.STAGE_LOBBY and _lobby_view != null:
		has_stage_bg = _lobby_view.has_bg_sprite
	elif sid == StageEnums.EStageId.STAGE_PREPARE and _prepare_bg_view != null:
		has_stage_bg = _prepare_bg_view.has_bg_sprite
	elif is_shop_stage and _shop_stage_view != null:
		has_stage_bg = _shop_stage_view.has_bg_sprite
	elif sid == StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME and _hidden_catch_view != null:
		has_stage_bg = _hidden_catch_view.has_bg_sprite

	if _backdrop != null:
		_backdrop.visible = show_flow and not has_stage_bg
	if _login_root != null:
		_login_root.visible = (sid == StageEnums.EStageId.STAGE_LOGIN)
	if _server_root != null:
		_server_root.visible = (sid == StageEnums.EStageId.STAGE_SELECT_SERVER)
	if _lobby_root != null:
		_lobby_root.visible = (sid == StageEnums.EStageId.STAGE_LOBBY and not is_shop_stage)
	if _lobby_square_view != null:
		_lobby_square_view.visible = is_square_stage
	if _shop_stage_view != null:
		_shop_stage_view.visible = is_shop_stage
	if _prepare_root != null:
		_prepare_root.visible = (sid == StageEnums.EStageId.STAGE_PREPARE)
	if _hidden_catch_root != null:
		_hidden_catch_root.visible = (sid == StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME)

	if is_shop_stage:
		if _shop_stage_view != null:
			_shop_stage_view.refresh_balances()
			_shop_stage_view.rebuild_catalog_view()
	elif sid == StageEnums.EStageId.STAGE_LOGIN:
		_sync_login_mode_ui()
	elif sid == StageEnums.EStageId.STAGE_SELECT_SERVER:
		_refresh_server_screen(stage as SelectServerStage)
	elif sid == StageEnums.EStageId.STAGE_LOBBY:
		_refresh_lobby_screen(stage as LobbyStage)
	elif sid == StageEnums.EStageId.STAGE_PREPARE:
		_refresh_prepare_screen(stage as PrepareStage)
	elif sid == StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME:
		_refresh_hidden_catch_screen(stage as HiddenCatchGameStage)
	elif sid == StageEnums.EStageId.STAGE_EXCHANGE:
		open_feature_dialog("exchange")
	elif sid == StageEnums.EStageId.STAGE_MAGIC_BOOK_MARKET or sid == StageEnums.EStageId.STAGE_USER_MARKET:
		open_feature_dialog("special_market")


# ==============================================================================
# 1. LOGIN SCREEN (Ported 1:1 via LoginStageView -> P1_GFX + P2_UI_CORE + P3_1)
# ==============================================================================
func _build_login_screen() -> void:
	_login_view = LoginStageView.new()
	_login_view.login_requested.connect(_on_login_pressed)
	_login_view.quick_play_requested.connect(_on_quick_play_pressed)
	_login_view.exit_requested.connect(func() -> void:
		if get_tree() != null:
			get_tree().quit()
	)
	add_child(_login_view)
	_login_root = _login_view
	_nick_edit = _login_view.edit_p1_id
	_pass_edit = _login_view.edit_p1_pw
	_nick2_edit = _login_view.edit_p2_id
	_pass2_edit = _login_view.edit_p2_pw
	_save_id_check = _login_view._save_id_check


func _show_login_notice(msg: String) -> void:
	if _login_view != null:
		_login_view.show_notice(msg)


func _hide_login_notice() -> void:
	if _login_view != null:
		_login_view.hide_notice()


func _sync_login_mode_ui() -> void:
	if _login_view != null:
		_login_view.sync_mode_ui()


# ==============================================================================
# 2. SELECT SERVER / CHANNEL SCREEN (Ported G3.2 SelectServerStageView)
# ==============================================================================
func _build_server_screen() -> void:
	_server_view = SelectServerStageView.new()
	_server_view.channel_defs = _server_defs.duplicate(true)
	_server_view.channel_entered.connect(func(cd: Dictionary) -> void:
		var cid: int = int(cd.get("channel_id", 1))
		for i in range(_server_defs.size()):
			if int(_server_defs[i].get("channel_id", -1)) == cid:
				_server_selected_idx = i
				break
		_enter_channel_by_idx(_server_selected_idx)
	)
	_server_view.back_to_login_requested.connect(_on_server_back_to_login)
	_server_view.exit_requested.connect(func() -> void:
		if get_tree() != null:
			get_tree().quit()
	)
	_server_view.open_option_requested.connect(func() -> void: open_feature_dialog("option"))
	_server_view.open_guide_requested.connect(func() -> void: open_feature_dialog("guide"))
	_server_view.hidden_catch_requested.connect(_on_hidden_catch_pressed)
	add_child(_server_view)
	_server_root = _server_view


# ==============================================================================
# 3. LOBBY SCREEN (Ported G3.3 LobbyStageView + G5 Community Hub)
# ==============================================================================
func _build_lobby_screen() -> void:
	_lobby_view = LobbyStageView.new()
	_lobby_view.create_room_requested.connect(_open_create_modal)
	_lobby_view.quick_join_requested.connect(_on_quick_play_pressed)
	_lobby_view.join_room_requested.connect(func(room_def: Dictionary) -> void:
		var pidx: int = int(room_def.get("preset_index", 0))
		_join_room_preset(pidx)
	)
	_lobby_view.open_shop_requested.connect(func() -> void: open_meta_tab_requested.emit(0))
	_lobby_view.open_myroom_requested.connect(func() -> void: open_meta_tab_requested.emit(1))
	_lobby_view.open_shop_stage_requested.connect(func() -> void:
		if router != null:
			router.enter_shop_stage()
	)
	_lobby_view.open_square_requested.connect(func() -> void:
		if router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_LOBBY_SQUARE)
	)
	_lobby_view.open_lan_requested.connect(func() -> void: open_meta_tab_requested.emit(3))
	_lobby_view.practice_requested.connect(_on_practice_pressed)
	_lobby_view.hidden_catch_requested.connect(_on_hidden_catch_pressed)
	_lobby_view.feature_dialog_requested.connect(open_feature_dialog)
	_lobby_view.back_to_server_requested.connect(_on_lobby_change_channel_pressed)
	_lobby_view.lobby_chat_sent.connect(_on_lobby_view_chat_sent)
	_lobby_view.append_chat("Hệ thống", "Chào mừng đến Sảnh Chờ Boom Online! Nhấn thanh công cụ để mở Quảng trường, Shop G4, Xã hội, Cài đặt.", CACtrlMsgView.EMsgKind.MSG_SYSTEM)
	add_child(_lobby_view)
	_lobby_root = _lobby_view


# ==============================================================================
# 3B. LOBBY SQUARE & FULL-SCREEN SHOP STAGE (Ported G3.3 + G4.1)
# ==============================================================================
func _build_lobby_square_screen() -> void:
	_lobby_square_view = LobbySquareView.new()
	_lobby_square_view.visible = false
	_lobby_square_view.square_npc_interacted.connect(func(npc_id: String) -> void:
		if npc_id == "quest_npc":
			open_feature_dialog("quest")
		else:
			open_feature_dialog("event")
	)
	_lobby_square_view.square_quick_join_requested.connect(func() -> void: _join_room_preset(0))
	_lobby_square_view.back_to_lobby_requested.connect(func() -> void:
		if router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_LOBBY)
	)
	_lobby_square_view.open_shop_stage_requested.connect(func() -> void:
		if router != null:
			router.enter_shop_stage()
	)
	_lobby_square_view.feature_dialog_requested.connect(open_feature_dialog)
	_lobby_square_view.back_to_server_requested.connect(_on_lobby_change_channel_pressed)
	add_child(_lobby_square_view)


func _build_shop_stage_screen() -> void:
	_shop_stage_view = ShopStageView.new()
	_shop_stage_view.visible = false
	_shop_stage_view.buy_item_requested.connect(func(si: ShopItem) -> void:
		if _shop_buy_dlg != null:
			_close_hub_dialogs()
			_shop_buy_dlg.open_for_item(si, ShopBuyPresentDlgView.EShopDlgMode.MODE_BUY)
			_sync_scrim_visibility()
	)
	_shop_stage_view.gift_item_requested.connect(func(si: ShopItem) -> void:
		if _shop_buy_dlg != null:
			_close_hub_dialogs()
			_shop_buy_dlg.open_for_item(si, ShopBuyPresentDlgView.EShopDlgMode.MODE_PRESENT)
			_sync_scrim_visibility()
	)
	_shop_stage_view.rent_item_requested.connect(func(si: ShopItem) -> void:
		if _shop_buy_dlg != null:
			_close_hub_dialogs()
			_shop_buy_dlg.open_for_item(si, ShopBuyPresentDlgView.EShopDlgMode.MODE_RENT)
			_sync_scrim_visibility()
	)
	_shop_stage_view.open_inventory_requested.connect(func() -> void: open_feature_dialog("inventory"))
	_shop_stage_view.open_special_shop_requested.connect(func() -> void: open_feature_dialog("special_market"))
	_shop_stage_view.open_pet_window_requested.connect(func() -> void: open_feature_dialog("pet"))
	_shop_stage_view.feature_dialog_requested.connect(open_feature_dialog)
	_shop_stage_view.back_to_lobby_requested.connect(func() -> void:
		if router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_LOBBY)
	)
	add_child(_shop_stage_view)


# ==============================================================================
# 4. PREPARE ROOM SCREEN (800x600 Classic Boom Online CPrepareStage Coords)
# ==============================================================================
func _build_prepare_screen() -> void:
	_prepare_root = Control.new()
	_prepare_root.size = Vector2(800.0, 600.0)
	add_child(_prepare_root)

	_prepare_bg_view = CAStageBaseView.new("PrepareStage")
	_prepare_bg_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prepare_root.add_child(_prepare_bg_view)

	# Room Top Bar (aligned to CPrepareStage header strip y=4..42)
	_prepare_top_bar = PanelContainer.new()
	_prepare_top_bar.position = Vector2(16.0, 4.0)
	_prepare_top_bar.size = Vector2(768.0, 38.0)
	_prepare_top_bar.add_theme_stylebox_override("panel", CAOrigUI.make_box(CAOrigUI.COL_HEADER_BLUE, CAOrigUI.COL_FRAME_DARK, 10, 2, 10, 4, 3))
	_prepare_root.add_child(_prepare_top_bar)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 5)
	_prepare_top_bar.add_child(top_row)

	_prepare_header_lbl = CACtrlLabel.new(7050, "PHÒNG #101 — Hải Tặc Cổ Điển")
	_prepare_header_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prepare_header_lbl.apply_outline_style(13, Color(1.0, 0.96, 0.70), Color(0.04, 0.14, 0.34), 2)
	top_row.add_child(_prepare_header_lbl)

	var btn_rpg := CACtrlButton.new(7001)
	btn_rpg.bind_sprite(null, [], Vector2.ZERO, "RPG", Vector2(54.0, 26.0), "purple", false)
	btn_rpg.pressed.connect(func() -> void: open_feature_dialog("rpg"))
	top_row.add_child(btn_rpg)

	var btn_opt := CACtrlButton.new(7002)
	btn_opt.bind_sprite(null, [], Vector2.ZERO, "Cài đặt", Vector2(68.0, 26.0), "blue", false)
	btn_opt.pressed.connect(func() -> void: open_feature_dialog("option"))
	top_row.add_child(btn_opt)

	var btn_guide := CACtrlButton.new(7003)
	btn_guide.bind_sprite(null, [], Vector2.ZERO, "HD", Vector2(44.0, 26.0), "green", false)
	btn_guide.pressed.connect(func() -> void: open_feature_dialog("guide"))
	top_row.add_child(btn_guide)

	var btn_shop := CACtrlButton.new(7004)
	btn_shop.bind_sprite(null, [], Vector2.ZERO, "Kho/Pet", Vector2(72.0, 26.0), "orange", false)
	btn_shop.pressed.connect(func() -> void: open_meta_tab_requested.emit(1))
	top_row.add_child(btn_shop)

	var btn_lan := CACtrlButton.new(7005)
	btn_lan.bind_sprite(null, [], Vector2.ZERO, "LAN", Vector2(48.0, 26.0), "blue", false)
	btn_lan.pressed.connect(func() -> void: open_meta_tab_requested.emit(3))
	top_row.add_child(btn_lan)

	var btn_leave := CACtrlButton.new(7006)
	btn_leave.bind_sprite(null, [], Vector2.ZERO, "Rời phòng", Vector2(82.0, 26.0), "red", false)
	btn_leave.pressed.connect(func() -> void:
		if router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_LOBBY)
	)
	top_row.add_child(btn_leave)

	# Left Dynamic Room Layout Frame (aligned to CPrepareStage 8-slot area x=22..466, y=54..388)
	_prepare_slots_frame = PanelContainer.new()
	_prepare_slots_frame.position = Vector2(22.0, 54.0)
	_prepare_slots_frame.size = Vector2(444.0, 334.0)
	CAOrigUI.style_dialog_panel(_prepare_slots_frame)
	_prepare_root.add_child(_prepare_slots_frame)

	_prepare_layout_host = VBoxContainer.new()
	_prepare_layout_host.add_theme_constant_override("separation", 5)
	_prepare_slots_frame.add_child(_prepare_layout_host)

	# Left Bottom Room Chat & Pet Status (aligned to CPrepareStage MsgView + ChatEdit x=24..466, y=392..552)
	_prepare_rchat_frame = PanelContainer.new()
	_prepare_rchat_frame.position = Vector2(24.0, 392.0)
	_prepare_rchat_frame.size = Vector2(442.0, 160.0)
	CAOrigUI.style_dialog_panel(_prepare_rchat_frame)
	_prepare_root.add_child(_prepare_rchat_frame)

	var rcvb := VBoxContainer.new()
	rcvb.add_theme_constant_override("separation", 4)
	_prepare_rchat_frame.add_child(rcvb)

	_prepare_info_lbl = CACtrlLabel.new(7051)
	_prepare_info_lbl.apply_outline_style(11, Color(1.0, 0.94, 0.62), Color(0.04, 0.14, 0.34), 2)
	rcvb.add_child(_prepare_info_lbl)

	_prepare_rc_inner = PanelContainer.new()
	_prepare_rc_inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_prepare_rc_inner)
	rcvb.add_child(_prepare_rc_inner)

	_prepare_chat_log = CACtrlLabel.new(7052, "[Phòng] Chọn nhân vật, bản đồ và chế độ rồi nhấn BẮT ĐẦU!")
	_prepare_chat_log.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prepare_chat_log.apply_body_style(11, CAOrigUI.COL_TEXT_NAVY, true)
	_prepare_rc_inner.add_child(_prepare_chat_log)

	var rc_row := HBoxContainer.new()
	rc_row.add_theme_constant_override("separation", 6)
	rcvb.add_child(rc_row)

	_prepare_chat_input = CACtrlEdit.new(7020)
	_prepare_chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prepare_chat_input.placeholder_text = "Nhắn trong phòng chờ..."
	CAOrigUI.style_line_edit(_prepare_chat_input)
	_prepare_chat_input.text_submitted.connect(func(_t: String) -> void: _on_send_chat_pressed(_prepare_chat_input, _prepare_chat_log))
	rc_row.add_child(_prepare_chat_input)

	var btn_rc_send := CACtrlButton.new(7007)
	btn_rc_send.bind_sprite(null, [], Vector2.ZERO, "Gửi", Vector2(56.0, 24.0), "blue", false)
	btn_rc_send.pressed.connect(func() -> void: _on_send_chat_pressed(_prepare_chat_input, _prepare_chat_log))
	rc_row.add_child(btn_rc_send)

	# Right Panel: Character Grid + Map Card + Mode + START (aligned to CPrepareStage x=480..786, y=54..552)
	_prepare_right_frame = PanelContainer.new()
	_prepare_right_frame.position = Vector2(480.0, 54.0)
	_prepare_right_frame.size = Vector2(306.0, 498.0)
	CAOrigUI.style_dialog_panel(_prepare_right_frame)
	_prepare_root.add_child(_prepare_right_frame)

	var rgt_vb := VBoxContainer.new()
	rgt_vb.add_theme_constant_override("separation", 5)
	_prepare_right_frame.add_child(rgt_vb)

	var ch_hdr := CACtrlLabel.new(7053, "CHỌN NHÂN VẬT")
	ch_hdr.apply_outline_style(12, Color(1.0, 0.96, 0.72), Color(0.05, 0.18, 0.40), 2)
	rgt_vb.add_child(ch_hdr)

	_prepare_ch_inner = PanelContainer.new()
	CAOrigUI.style_inner_panel(_prepare_ch_inner)
	rgt_vb.add_child(_prepare_ch_inner)

	var ch_ivb := VBoxContainer.new()
	ch_ivb.add_theme_constant_override("separation", 4)
	_prepare_ch_inner.add_child(ch_ivb)

	_prepare_char_toggle_row = HBoxContainer.new()
	_prepare_char_toggle_row.add_theme_constant_override("separation", 4)
	_prepare_char_toggle_row.visible = false
	ch_ivb.add_child(_prepare_char_toggle_row)

	_prepare_btn_pick_p1 = CACtrlButton.new(7041)
	_prepare_btn_pick_p1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prepare_btn_pick_p1.bind_sprite(null, [], Vector2.ZERO, "★ Chọn NV P1", Vector2(120.0, 22.0), "gold", false)
	_prepare_btn_pick_p1.pressed.connect(func() -> void:
		_prepare_char_edit_slot = 0
		if router != null and router.current_stage is PrepareStage:
			_refresh_prepare_screen(router.current_stage as PrepareStage)
	)
	_prepare_char_toggle_row.add_child(_prepare_btn_pick_p1)

	_prepare_btn_pick_p2 = CACtrlButton.new(7042)
	_prepare_btn_pick_p2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prepare_btn_pick_p2.bind_sprite(null, [], Vector2.ZERO, "Chọn NV P2", Vector2(120.0, 22.0), "card", false)
	_prepare_btn_pick_p2.pressed.connect(func() -> void:
		_prepare_char_edit_slot = 1
		if router != null and router.current_stage is PrepareStage:
			_refresh_prepare_screen(router.current_stage as PrepareStage)
	)
	_prepare_char_toggle_row.add_child(_prepare_btn_pick_p2)

	_prepare_char_group_row = HBoxContainer.new()
	_prepare_char_group_row.add_theme_constant_override("separation", 3)
	ch_ivb.add_child(_prepare_char_group_row)
	_prepare_char_group_btns.clear()
	var group_labels: Array[String] = ["C00-C07", "C08-C18", "N01-B01"]
	for gi in range(group_labels.size()):
		var g_idx: int = gi
		var gbtn := CACtrlButton.new(7045 + gi)
		gbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gbtn.bind_sprite(null, [], Vector2.ZERO, group_labels[gi], Vector2(82.0, 22.0), "card", false)
		gbtn.pressed.connect(func() -> void:
			_prepare_char_group = g_idx
			_prepare_char_page = 0
			if router != null and router.current_stage is PrepareStage:
				_refresh_prepare_screen(router.current_stage as PrepareStage)
		)
		_prepare_char_group_row.add_child(gbtn)
		_prepare_char_group_btns.append(gbtn)

	_prepare_char_grid = GridContainer.new()
	_prepare_char_grid.columns = 4
	_prepare_char_grid.add_theme_constant_override("h_separation", 4)
	_prepare_char_grid.add_theme_constant_override("v_separation", 4)
	ch_ivb.add_child(_prepare_char_grid)

	_prepare_char_paginator = CACtrlPaginator.new(7008, CACtrlPaginator.EPaginatorMode.MODE_COMPACT, Vector2.ZERO, Vector2(0.0, 22.0))
	_prepare_char_paginator.set_compact_style(Vector2(64.0, 20.0), 10, "card", CAOrigUI.COL_TEXT_NAVY, true)
	_prepare_char_paginator.visible = false
	_prepare_char_paginator.page_changed.connect(func(page_idx: int) -> void:
		_prepare_char_page = page_idx
		if router != null and router.current_stage is PrepareStage:
			_refresh_prepare_screen(router.current_stage as PrepareStage)
	)
	ch_ivb.add_child(_prepare_char_paginator)

	_prepare_char_desc_lbl = CACtrlLabel.new(7054)
	_prepare_char_desc_lbl.custom_minimum_size = Vector2(0.0, 32.0)
	_prepare_char_desc_lbl.apply_body_style(10, CAOrigUI.COL_TEXT_SUB, true)
	ch_ivb.add_child(_prepare_char_desc_lbl)

	# Mode picker
	var mode_lbl := CACtrlLabel.new(7055, "CHẾ ĐỘ CHƠI:")
	mode_lbl.apply_outline_style(11, Color(1.0, 1.0, 1.0), Color(0.05, 0.16, 0.36), 2)
	rgt_vb.add_child(mode_lbl)

	_prepare_mode_opt = OptionButton.new()
	for m: Dictionary in MODE_OPTIONS:
		_prepare_mode_opt.add_item(str(m["label"]), int(m["id"]))
	CAOrigUI.style_option_button(_prepare_mode_opt)
	_prepare_mode_opt.item_selected.connect(_on_mode_selected)
	rgt_vb.add_child(_prepare_mode_opt)

	# Map Preview Card (with CACtrlImage thumbnail 144x62 + info)
	_prepare_map_card = PanelContainer.new()
	_prepare_map_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_prepare_map_card)
	rgt_vb.add_child(_prepare_map_card)

	var mvb := VBoxContainer.new()
	mvb.add_theme_constant_override("separation", 4)
	_prepare_map_card.add_child(mvb)

	var map_top_hb := HBoxContainer.new()
	map_top_hb.add_theme_constant_override("separation", 6)
	mvb.add_child(map_top_hb)

	_prepare_map_thumb = CACtrlImage.new(7056, Vector2.ZERO, Vector2(96.0, 66.0))
	_prepare_map_thumb.keep_aspect = true
	_prepare_map_thumb.fallback_fill = Color(0.12, 0.34, 0.64, 0.55)
	_prepare_map_thumb.fallback_border = Color(0.45, 0.78, 1.0, 0.85)
	map_top_hb.add_child(_prepare_map_thumb)

	var map_txt_vb := VBoxContainer.new()
	map_txt_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_txt_vb.add_theme_constant_override("separation", 2)
	map_top_hb.add_child(map_txt_vb)

	_prepare_map_name_lbl = CACtrlLabel.new(7057, "Bản đồ: Patrit01")
	_prepare_map_name_lbl.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY, true)
	map_txt_vb.add_child(_prepare_map_name_lbl)

	_prepare_map_desc_lbl = CACtrlLabel.new(7058)
	_prepare_map_desc_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_prepare_map_desc_lbl.apply_body_style(10, CAOrigUI.COL_TEXT_SUB, true)
	map_txt_vb.add_child(_prepare_map_desc_lbl)

	var map_btn_row := HBoxContainer.new()
	map_btn_row.add_theme_constant_override("separation", 6)
	mvb.add_child(map_btn_row)

	var btn_pick_map := CACtrlButton.new(7010)
	btn_pick_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_pick_map.bind_sprite(null, [], Vector2.ZERO, "CHỌN BẢN ĐỒ", Vector2(120.0, 28.0), "blue", false)
	btn_pick_map.pressed.connect(_open_map_modal)
	map_btn_row.add_child(btn_pick_map)

	var btn_rand := CACtrlButton.new(7011)
	btn_rand.bind_sprite(null, [], Vector2.ZERO, "Ngẫu nhiên", Vector2(92.0, 28.0), "purple", false)
	btn_rand.pressed.connect(_on_random_map_pressed)
	map_btn_row.add_child(btn_rand)

	# Huge iconic START button
	var btn_start := CACtrlButton.new(7012)
	btn_start.bind_sprite(null, [], Vector2.ZERO, "BẮT ĐẦU TRẬN ĐẤU", Vector2(220.0, 44.0), "gold", false)
	btn_start.add_theme_font_size_override("font_size", 16)
	btn_start.pressed.connect(_on_start_match_pressed)
	rgt_vb.add_child(btn_start)

	# Bottom Global Navigation Bar (reusable CACtrlGlobalBar)
	_prepare_global_bar = CACtrlGlobalBar.new("prepare")
	_prepare_global_bar.action_triggered.connect(func(action_key: String) -> void:
		match action_key:
			"option":
				open_feature_dialog("option")
			"back", "exit":
				if router != null:
					router.enter_stage(StageEnums.EStageId.STAGE_LOBBY)
			"quest":
				open_feature_dialog("quest")
			"profile":
				open_feature_dialog("profile")
			"guild":
				open_feature_dialog("guild")
			"myitem":
				open_feature_dialog("inventory")
			"guide":
				open_feature_dialog("guide")
			"messenger":
				open_feature_dialog("social")
	)
	_prepare_root.add_child(_prepare_global_bar)


func _sync_prepare_panel_transparency() -> void:
	var has_spr: bool = (_prepare_bg_view != null and _prepare_bg_view.has_bg_sprite)
	if has_spr:
		var trans_dark: StyleBoxFlat = CAOrigUI.make_box(Color(0.04, 0.16, 0.36, 0.28), Color(0.45, 0.78, 1.0, 0.45), 8, 1, 6, 4, 0)
		var trans_ice: StyleBoxFlat = CAOrigUI.make_box(Color(0.94, 0.98, 1.0, 0.88), Color(0.42, 0.74, 0.96, 0.85), 8, 1, 6, 4, 0)
		if _prepare_top_bar != null:
			_prepare_top_bar.add_theme_stylebox_override("panel", trans_dark)
		if _prepare_slots_frame != null:
			_prepare_slots_frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		if _prepare_rchat_frame != null:
			_prepare_rchat_frame.add_theme_stylebox_override("panel", trans_dark)
		if _prepare_rc_inner != null:
			_prepare_rc_inner.add_theme_stylebox_override("panel", trans_ice)
		if _prepare_right_frame != null:
			_prepare_right_frame.add_theme_stylebox_override("panel", trans_dark)
		if _prepare_ch_inner != null:
			_prepare_ch_inner.add_theme_stylebox_override("panel", trans_ice)
		if _prepare_map_card != null:
			_prepare_map_card.add_theme_stylebox_override("panel", trans_ice)
	else:
		if _prepare_top_bar != null:
			_prepare_top_bar.add_theme_stylebox_override("panel", CAOrigUI.make_box(CAOrigUI.COL_HEADER_BLUE, CAOrigUI.COL_FRAME_DARK, 10, 2, 10, 4, 3))
		if _prepare_slots_frame != null:
			CAOrigUI.style_dialog_panel(_prepare_slots_frame)
		if _prepare_rchat_frame != null:
			CAOrigUI.style_dialog_panel(_prepare_rchat_frame)
		if _prepare_rc_inner != null:
			CAOrigUI.style_inner_panel(_prepare_rc_inner)
		if _prepare_right_frame != null:
			CAOrigUI.style_dialog_panel(_prepare_right_frame)
		if _prepare_ch_inner != null:
			CAOrigUI.style_inner_panel(_prepare_ch_inner)
		if _prepare_map_card != null:
			CAOrigUI.style_inner_panel(_prepare_map_card)


# ==============================================================================
# 5. HIDDEN CATCH MINI-GAME SCREEN (Ported G3.5 HiddenCatchStageView)
# ==============================================================================
func _build_hidden_catch_screen() -> void:
	_hidden_catch_view = HiddenCatchStageView.new()
	_hidden_catch_view.visible = false
	_hidden_catch_view.spot_found.connect(func(_spot_idx: int, _rem: int) -> void:
		if router != null and router.current_stage is HiddenCatchGameStage:
			(router.current_stage as HiddenCatchGameStage).record_find(0, 200)
	)
	_hidden_catch_view.stage_cleared.connect(func(theme_id: int, total_score: int) -> void:
		if ctx != null:
			ctx.on_match_completed(GameplayEnums.EGameResult.RESULT_WIN)
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("HOÀN THÀNH ẨN SỐ CHỦ ĐỀ %d! (+%d ĐIỂM)" % [theme_id, total_score])
	)
	_hidden_catch_view.exit_hidden_catch.connect(_on_hc_back_to_lobby)
	add_child(_hidden_catch_view)
	_hidden_catch_root = _hidden_catch_view


# ==============================================================================
# 6. ORIGINAL MODAL DIALOGS (Ported G3.3 MapSelectDlgView & CreateDlgRenew)
# ==============================================================================
func _build_map_select_modal() -> void:
	_map_modal_backdrop = ColorRect.new()
	_map_modal_backdrop.color = Color(0.02, 0.08, 0.20, 0.68)
	_map_modal_backdrop.size = Vector2(800.0, 600.0)
	_map_modal_backdrop.visible = false
	add_child(_map_modal_backdrop)

	_map_dlg_view = MapSelectDlgView.new()
	_map_dlg_view.map_confirmed.connect(func(chosen: String) -> void:
		if ctx != null and not chosen.is_empty():
			ctx.selected_map_name = chosen
			if ctx.map_select_dlg != null:
				ctx.map_select_dlg.select_map(chosen)
			if router != null and router.current_stage is PrepareStage:
				(router.current_stage as PrepareStage).apply_map_selection(chosen)
				_refresh_prepare_screen(router.current_stage as PrepareStage)
	)
	_map_dlg_view.dialog_closed.connect(_close_map_modal)
	_map_modal_backdrop.add_child(_map_dlg_view)


func _build_create_room_modal() -> void:
	_create_modal_backdrop = ColorRect.new()
	_create_modal_backdrop.color = Color(0.02, 0.08, 0.20, 0.68)
	_create_modal_backdrop.size = Vector2(800.0, 600.0)
	_create_modal_backdrop.visible = false
	add_child(_create_modal_backdrop)

	# CCreateDlgRenew centered (440x436)
	_create_modal_panel = PanelContainer.new()
	_create_modal_panel.position = Vector2(180.0, 82.0)
	_create_modal_panel.size = Vector2(440.0, 436.0)
	CAOrigUI.style_dialog_panel(_create_modal_panel)
	_create_modal_backdrop.add_child(_create_modal_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_create_modal_panel.add_child(vb)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 6)
	vb.add_child(hdr_row)

	var hdr_lbl := CACtrlLabel.new(7035, "TẠO PHÒNG MỚI")
	hdr_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_lbl.apply_outline_style(15, Color(1.0, 0.96, 0.78), Color(0.04, 0.16, 0.38), 2)
	hdr_row.add_child(hdr_lbl)

	var btn_close := CACtrlButton.new(9999)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "×", Vector2(28.0, 24.0), "red", false)
	btn_close.pressed.connect(_close_create_modal)
	hdr_row.add_child(btn_close)

	var inner := PanelContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.95, 0.98, 1.0, 0.88), CAOrigUI.COL_CARD_BORDER, 8, 1, 10, 8, 0))
	vb.add_child(inner)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 6)
	inner.add_child(ivb)

	var l1 := CACtrlLabel.new(7036, "Tên phòng đấu:")
	l1.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
	ivb.add_child(l1)

	_create_title_edit = CACtrlEdit.new(7033)
	_create_title_edit.text = "Phòng Boom Vui Vẻ!"
	_create_title_edit.custom_minimum_size = Vector2(0.0, 24.0)
	CAOrigUI.style_line_edit(_create_title_edit)
	ivb.add_child(_create_title_edit)

	var pw_hdr := HBoxContainer.new()
	pw_hdr.add_theme_constant_override("separation", 8)
	ivb.add_child(pw_hdr)

	var l_pw := CACtrlLabel.new(7037, "Mật khẩu phòng:")
	l_pw.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l_pw.apply_body_style(12, CAOrigUI.COL_TEXT_SUB)
	pw_hdr.add_child(l_pw)

	_create_pwd_toggle = CACtrlToggle.new(7038, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "Khóa phòng", false)
	_create_pwd_toggle.toggled_state.connect(func(is_priv: bool) -> void:
		if _create_password_edit != null:
			_create_password_edit.editable = is_priv
			if not is_priv:
				_create_password_edit.text = ""
	)
	pw_hdr.add_child(_create_pwd_toggle)

	_create_password_edit = CACtrlEdit.new(7034)
	_create_password_edit.placeholder_text = "Không có mật khẩu (công khai)"
	_create_password_edit.secret = true
	_create_password_edit.editable = false
	_create_password_edit.custom_minimum_size = Vector2(0.0, 24.0)
	CAOrigUI.style_line_edit(_create_password_edit)
	ivb.add_child(_create_password_edit)

	var l2 := CACtrlLabel.new(7039, "Chế độ chơi (15 chế độ):")
	l2.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
	ivb.add_child(l2)

	_create_mode_opt = OptionButton.new()
	for m: Dictionary in MODE_OPTIONS:
		_create_mode_opt.add_item(str(m["label"]), int(m["id"]))
	CAOrigUI.style_option_button(_create_mode_opt)
	_create_mode_opt.item_selected.connect(func(_idx: int) -> void: _update_create_layout_preview())
	ivb.add_child(_create_mode_opt)

	_create_layout_preview_lbl = CACtrlLabel.new(7040)
	_create_layout_preview_lbl.apply_body_style(11, Color(0.08, 0.36, 0.72), true)
	ivb.add_child(_create_layout_preview_lbl)

	var brow := HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 12)
	vb.add_child(brow)

	var btn_ok := CACtrlButton.new(7031)
	btn_ok.bind_sprite(null, [], Vector2.ZERO, "TẠO PHÒNG", Vector2(130.0, 34.0), "gold", false)
	btn_ok.pressed.connect(_confirm_create_room)
	brow.add_child(btn_ok)

	var btn_no := CACtrlButton.new(7032)
	btn_no.bind_sprite(null, [], Vector2.ZERO, "HỦY", Vector2(110.0, 34.0), "red", false)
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
	if stage == null or _server_view == null:
		return
	stage.set_server_list(_server_defs)
	stage.set_channels(_server_defs)
	_server_view.sim_stage = stage
	_server_view.channel_defs = _server_defs.duplicate(true)
	_server_view.selected_idx = clampi(_server_selected_idx, 0, _server_defs.size() - 1)
	_server_view.refresh_assets()


func _refresh_lobby_screen(stage: LobbyStage) -> void:
	if stage == null or ctx == null or _lobby_view == null:
		return
	if stage.room_list.is_empty():
		for p: Dictionary in _lobby_presets:
			stage.upsert_room(int(p["id"]), str(p["title"]), StageEnums.ERoomState.ROOM_WAITING, 1, 8)

	var ch_info: ChannelInfo = ctx.channel_cache.get_channel(ctx.channel_cache.selected_channel_id)
	var ch_name: String = ch_info.channel_name if ch_info != null else "Kênh Tự Do 01"
	var ch_type: int = ch_info.channel_type if ch_info != null else StageEnums.EChannelType.CHANNEL_FREE
	var p_badge: String = " [2P CÙNG MÁY]" if ctx.is_two_player_mode() else " [1P]"

	var lvl: int = ctx.profile_mgr.level if ctx.profile_mgr != null else 1
	var wins: int = ctx.profile_mgr.wins if ctx.profile_mgr != null else 0
	var losses: int = ctx.profile_mgr.losses if ctx.profile_mgr != null else 0
	var lucci: int = ctx.item_inventory.lucci_balance if ctx.item_inventory != null else 0
	var cash: int = ctx.item_inventory.cash_balance if ctx.item_inventory != null else 0
	var guild_txt: String = ctx.active_guild_name if not ctx.active_guild_name.is_empty() else "Không"
	var couple_txt: String = ctx.couple_mgr.partner_name if (ctx.couple_mgr != null and ctx.couple_mgr.is_coupled()) else "Độc thân"
	var p_mode_line: String = "2P (%s & %s)" % [ctx.player_name, ctx.player2_name] if ctx.is_two_player_mode() else "1P (%s)" % ctx.player_name
	var profile_summary: String = "%s\nNV: %s • Lv.%d (%dT/%dB)\nLucci: %d | Cash: %d\nBang: %s | Bạn: %d" % [
		p_mode_line,
		CAOrigUI.get_char_vn_name(ctx.selected_character_id),
		lvl,
		wins,
		losses,
		lucci,
		cash,
		guild_txt,
		ctx.active_friends.size(),
	]
	var notice_txt: String = "Kênh %s (%s) • %s • Bang: %s" % [ch_name, couple_txt, p_mode_line, guild_txt]
	if ctx.event_config != null:
		var act_evs: Array[Dictionary] = ctx.event_config.get_active_events()
		if not act_evs.is_empty():
			var ev_names: PackedStringArray = PackedStringArray()
			for ev: Dictionary in act_evs:
				ev_names.append(str(ev.get("title", ev.get("name", "Sự kiện"))))
			notice_txt = "★ Sự kiện đang diễn ra (%d): %s  •  %s" % [act_evs.size(), ", ".join(ev_names), notice_txt]
	_lobby_view.set_channel_type(ch_type)
	_lobby_view.set_notice_text(notice_txt)
	_lobby_view.set_lobby_data(ch_name + p_badge, profile_summary, _lobby_presets)


func _refresh_prepare_screen(stage: PrepareStage) -> void:
	if stage == null or ctx == null:
		return
	var layout: int = stage.configure_for_mode(ctx.selected_game_mode)
	var is_2p: bool = ctx.is_two_player_mode()
	var human_count: int = 2 if is_2p else 1
	if not is_2p:
		_prepare_char_edit_slot = 0
	stage.selected_map_name = ctx.selected_map_name

	# Mode-specific background skin on Prepare/CAStage*
	var wanted_skin: String = "prepare"
	if ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_MONSTER or ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
		wanted_skin = "prepare_monster"
	elif ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_LADDER:
		wanted_skin = "prepare_ladder"
	if _prepare_bg_view != null and wanted_skin != _prepare_bg_skin_key:
		_prepare_bg_skin_key = wanted_skin
		_prepare_bg_view.load_stage_background(CAUISkinRegistry.get_stage_backgrounds(wanted_skin))
		_sync_prepare_panel_transparency()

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
			var p1_t: String = ("★ " if _prepare_char_edit_slot == 0 else "") + "NV P1"
			_prepare_btn_pick_p1.bind_sprite(null, [], Vector2.ZERO, p1_t, Vector2(120.0, 22.0), "gold" if _prepare_char_edit_slot == 0 else "card", false)
			_prepare_btn_pick_p1.add_theme_font_size_override("font_size", 10)
		if _prepare_btn_pick_p2 != null:
			var p2_t: String = ("★ " if _prepare_char_edit_slot == 1 else "") + "NV P2"
			_prepare_btn_pick_p2.bind_sprite(null, [], Vector2.ZERO, p2_t, Vector2(120.0, 22.0), "gold" if _prepare_char_edit_slot == 1 else "card", false)
			_prepare_btn_pick_p2.add_theme_font_size_override("font_size", 10)

	# Style group switcher tabs (C00-C07 / C08-C18 / N01-N19 + Z01 + B01)
	var grp_labels: Array[String] = ["C00-C07", "C08-C18", "N01-B01"]
	for gi in range(_prepare_char_group_btns.size()):
		var gbtn: CACtrlButton = _prepare_char_group_btns[gi]
		gbtn.bind_sprite(null, [], Vector2.ZERO, grp_labels[gi], Vector2(82.0, 22.0), "gold" if gi == _prepare_char_group else "card", false)
		gbtn.add_theme_font_size_override("font_size", 9)

	# Rebuild 4x2 Character Selector Grid (edits P1 or P2 depending on toggle)
	var active_char_id: int = ctx.selected_character_id_p2 if (is_2p and _prepare_char_edit_slot == 1) else ctx.selected_character_id
	var group_ids: Array[int] = CharacterCatalog.get_group_char_ids(_prepare_char_group)
	var total_pages: int = maxi(1, int((group_ids.size() + 7) / 8))
	if _prepare_char_paginator != null:
		_prepare_char_paginator.visible = (total_pages > 1)
		_prepare_char_page = _prepare_char_paginator.set_pagination(_prepare_char_page, group_ids.size(), 8, "NV")
	else:
		_prepare_char_page = clampi(_prepare_char_page, 0, total_pages - 1)
	var page_start: int = _prepare_char_page * 8
	var page_end: int = mini(page_start + 8, group_ids.size())
	_clear_children(_prepare_char_grid)
	for idx in range(page_start, page_end):
		var cid: int = group_ids[idx]
		var c_id: int = cid
		var selected: bool = (cid == active_char_id)
		var cell := PanelContainer.new()
		cell.custom_minimum_size = Vector2(64.0, 44.0)
		var brd: Color = Color(1.0, 0.72, 0.10) if selected else Color(0.45, 0.70, 0.94)
		var bg_c: Color = Color(1.0, 0.95, 0.72) if selected else Color(0.92, 0.96, 1.0)
		cell.add_theme_stylebox_override("panel", CAOrigUI.make_box(bg_c, brd, 6, 2 if selected else 1, 2, 2, 0))

		var spr_path: String = CAOrigUI.get_char_select_sprite(cid)
		var c_img := CACtrlImage.new(7100 + idx, Vector2.ZERO, Vector2(60.0, 40.0))
		c_img.keep_aspect = true
		if img_lib != null:
			c_img.bind_sprite(img_lib, [spr_path], Vector2.ZERO, false, Vector2(60.0, 40.0), false, false)
		cell.add_child(c_img)

		var btn := CACtrlButton.new(7200 + idx)
		var short_name: String = CAOrigUI.get_char_vn_name(cid).split(" ")[0] if cid <= 7 else CharacterCatalog.get_char_code(cid)
		btn.bind_sprite(null, [], Vector2.ZERO, ("★" if selected else "") + short_name, Vector2(60.0, 40.0), "gold" if selected else "card", false)
		if c_img.image_res != null and c_img.image_res.is_valid():
			btn.modulate = Color(1.0, 1.0, 1.0, 0.18)
		btn.tooltip_text = "%s (%s) — %s" % [CAOrigUI.get_char_vn_name(cid), CharacterCatalog.get_char_code(cid), CAOrigUI.get_char_vn_desc(cid)]
		btn.add_theme_font_size_override("font_size", 9)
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
		cell.add_child(btn)
		_prepare_char_grid.add_child(cell)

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

	# Sync map card & CACtrlImage thumbnail
	var m_info: Dictionary = CAOrigUI.get_map_vn_info(ctx.selected_map_name)
	_prepare_map_name_lbl.text = "Bản đồ: %s (%s)" % [str(m_info["name_vn"]), str(m_info["theme_vn"])]
	_prepare_map_desc_lbl.text = str(m_info["desc_vn"])
	if _prepare_map_thumb != null:
		var tres: CAImageResource = CAUISkinRegistry.resolve_theme_preview(img_lib, ctx.selected_map_name) if img_lib != null else null
		_prepare_map_thumb.bind_image(tres, Vector2.ZERO, false, false)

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
	team_bar.add_theme_constant_override("separation", 3)
	_prepare_layout_host.add_child(team_bar)

	var t_lbl := CACtrlLabel.new(7301, "Màu đội:")
	t_lbl.apply_outline_style(11, Color(1.0, 0.96, 0.72), Color(0.05, 0.16, 0.36), 2)
	team_bar.add_child(t_lbl)

	var my_team: int = ctx.room_slot_teams[0]
	for td: Dictionary in TEAM_DEFS:
		var tid: int = int(td["id"])
		var tcol: Color = td["color"] as Color
		var is_sel: bool = (tid == my_team)
		var tb := CACtrlButton.new(7310 + tid)
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.bind_sprite(null, [], Vector2.ZERO, ("★" if is_sel else "") + str(td["short"]), Vector2(44.0, 22.0), "card", false)
		var brd: Color = Color(1.0, 0.94, 0.25) if is_sel else Color(0.08, 0.16, 0.30)
		tb.add_theme_stylebox_override("normal", CAOrigUI.make_box(tcol, brd, 6, 2 if is_sel else 1, 2, 1, 1))
		tb.add_theme_stylebox_override("hover", CAOrigUI.make_box(tcol.lightened(0.15), Color(1.0, 1.0, 1.0), 6, 2, 2, 1, 1))
		tb.add_theme_stylebox_override("pressed", CAOrigUI.make_box(tcol.darkened(0.15), brd, 6, 2, 2, 1, 0))
		tb.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
		tb.add_theme_font_size_override("font_size", 9)
		tb.pressed.connect(func() -> void:
			ctx.room_slot_teams[0] = tid
			_refresh_prepare_screen(stage)
		)
		team_bar.add_child(tb)

	# 2x4 Classic 8-Slot PvP Grid (aligned to 102x140 C++ slot cards)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	_prepare_layout_host.add_child(grid)

	var is_2p: bool = ctx.is_two_player_mode()
	var human_count: int = 2 if is_2p else 1
	var has_spr: bool = (_prepare_bg_view != null and _prepare_bg_view.has_bg_sprite)
	for slot_i in range(8):
		var sd: Dictionary = stage.slots[slot_i]
		var occupied: bool = bool(sd.get("occupied", false))
		var is_p2_slot: bool = is_2p and slot_i == 1
		var slot_team: int = int(sd.get("team", GameplayEnums.ETeamColor.TEAM_BLUE))
		var td: Dictionary = _get_team_def(slot_team)
		var team_col: Color = td["color"] as Color
		var team_bg: Color = td["bg"] as Color

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(104.0, 138.0)
		var bg_c: Color = Color(team_bg.r, team_bg.g, team_bg.b, 0.80 if has_spr else 1.0) if occupied else Color(0.84, 0.89, 0.94, 0.48 if has_spr else 0.72)
		var brd_c: Color = team_col if occupied else Color(0.55, 0.65, 0.75)
		card.add_theme_stylebox_override("panel", CAOrigUI.make_box(bg_c, brd_c, 8, 3 if (slot_i == 0 or is_p2_slot) else 2, 4, 3, 1))

		var cvb := VBoxContainer.new()
		cvb.alignment = BoxContainer.ALIGNMENT_CENTER
		cvb.add_theme_constant_override("separation", 2)
		card.add_child(cvb)

		if slot_i == 0:
			var badge := CACtrlLabel.new(7330 + slot_i, "P1 CHỦ PHÒNG (%s)" % str(td["short"]) if is_2p else "CHỦ PHÒNG (%s)" % str(td["short"]))
			badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			badge.apply_body_style(9, team_col.darkened(0.15))
			cvb.add_child(badge)
		elif is_p2_slot:
			var p2_t_btn := CACtrlButton.new(7340 + slot_i)
			p2_t_btn.bind_sprite(null, [], Vector2.ZERO, "P2 • %s ↻" % str(td["short"]), Vector2(92.0, 18.0), "card", false)
			p2_t_btn.add_theme_stylebox_override("normal", CAOrigUI.make_box(team_col, Color(1.0, 1.0, 1.0, 0.85), 5, 1, 3, 1, 0))
			p2_t_btn.add_theme_stylebox_override("hover", CAOrigUI.make_box(team_col.lightened(0.12), Color(1.0, 1.0, 1.0), 5, 1, 3, 1, 0))
			p2_t_btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
			p2_t_btn.add_theme_font_size_override("font_size", 9)
			p2_t_btn.pressed.connect(func() -> void:
				ctx.room_slot_teams[1] = _next_team_id(ctx.room_slot_teams[1])
				_refresh_prepare_screen(stage)
			)
			cvb.add_child(p2_t_btn)
		elif occupied:
			var t_btn := CACtrlButton.new(7340 + slot_i)
			var bot_num: int = slot_i - human_count + 1
			t_btn.bind_sprite(null, [], Vector2.ZERO, "BOT %d • %s ↻" % [bot_num, str(td["short"])], Vector2(92.0, 18.0), "card", false)
			t_btn.add_theme_stylebox_override("normal", CAOrigUI.make_box(team_col, Color(1.0, 1.0, 1.0, 0.8), 5, 1, 3, 1, 0))
			t_btn.add_theme_stylebox_override("hover", CAOrigUI.make_box(team_col.lightened(0.12), Color(1.0, 1.0, 1.0), 5, 1, 3, 1, 0))
			t_btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
			t_btn.add_theme_font_size_override("font_size", 9)
			var captured_s: int = slot_i
			t_btn.pressed.connect(func() -> void:
				ctx.room_slot_teams[captured_s] = _next_team_id(ctx.room_slot_teams[captured_s])
				_refresh_prepare_screen(stage)
			)
			cvb.add_child(t_btn)
		else:
			var badge := CACtrlLabel.new(7330 + slot_i, "Ô TRỐNG #%d" % (slot_i + 1))
			badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			badge.apply_body_style(9, Color(0.32, 0.40, 0.50))
			cvb.add_child(badge)

		if occupied:
			var cid: int = ctx.selected_character_id if slot_i == 0 else (ctx.selected_character_id_p2 if is_p2_slot else ((ctx.selected_character_id + slot_i) % CHAR_IDS.size()))
			var cc := CenterContainer.new()
			var slot_ld: Dictionary = ctx.get_active_cosmetic_loadout() if slot_i == 0 else (ctx.get_p2_cosmetic_loadout() if is_p2_slot else {})
			cc.add_child(CAOrigUI.create_char_portrait(cid, catalog, Vector2(46.0, 46.0), slot_ld))
			cvb.add_child(cc)

			var n_lbl := CACtrlLabel.new(7350 + slot_i, ctx.player_name if slot_i == 0 else (ctx.player2_name if is_p2_slot else CAOrigUI.get_char_vn_name(cid)))
			n_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			n_lbl.apply_body_style(10, CAOrigUI.COL_TEXT_NAVY)
			cvb.add_child(n_lbl)

			if slot_i == 0 or is_p2_slot:
				var rdy := CACtrlLabel.new(7360 + slot_i, "★ P2 SẴN SÀNG" if is_p2_slot else "★ SẴN SÀNG")
				rdy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				rdy.apply_body_style(9, Color(0.10, 0.46, 0.80) if is_p2_slot else Color(0.12, 0.56, 0.20))
				cvb.add_child(rdy)
			else:
				var rem_btn := CACtrlButton.new(7370 + slot_i)
				rem_btn.bind_sprite(null, [], Vector2.ZERO, "Đóng ô", Vector2(72.0, 20.0), "red", false)
				rem_btn.add_theme_font_size_override("font_size", 9)
				var target_cnt: int = maxi(slot_i - human_count, 0 if is_2p else 1)
				rem_btn.pressed.connect(func() -> void:
					ctx.room_bot_count = target_cnt
					_refresh_prepare_screen(stage)
				)
				cvb.add_child(rem_btn)
		else:
			var add_btn := CACtrlButton.new(7380 + slot_i)
			add_btn.bind_sprite(null, [], Vector2.ZERO, "+ Thêm Bot", Vector2(88.0, 46.0), "card", false)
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
	boss_banner.custom_minimum_size = Vector2(0.0, 118.0)
	boss_banner.add_theme_stylebox_override("panel", CAOrigUI.make_box(boss_accent.darkened(0.32), Color(1.0, 0.84, 0.25), 10, 2, 8, 6, 2))
	_prepare_layout_host.add_child(boss_banner)

	var b_vb := VBoxContainer.new()
	b_vb.add_theme_constant_override("separation", 5)
	boss_banner.add_child(b_vb)

	var b_hdr := CACtrlLabel.new(7401, "☠  %s" % boss_title)
	b_hdr.apply_outline_style(14, Color(1.0, 0.92, 0.32), Color(0.10, 0.04, 0.16), 2)
	b_vb.add_child(b_hdr)

	var b_sub := CACtrlLabel.new(7402, boss_desc)
	b_sub.apply_body_style(11, Color(0.94, 0.97, 1.0), true)
	b_vb.add_child(b_sub)

	var diff_row := HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 6)
	b_vb.add_child(diff_row)

	var dlbl := CACtrlLabel.new(7403, "Độ Khó:")
	dlbl.apply_outline_style(11, Color(1.0, 0.96, 0.78), Color(0.10, 0.04, 0.16), 2)
	diff_row.add_child(dlbl)

	var diffs: Array[Dictionary] = [
		{"id": 1, "label": "Dễ (x1.0)", "var": "green"},
		{"id": 2, "label": "Thường (x1.5)", "var": "orange"},
		{"id": 3, "label": "Khó (x2.0)", "var": "red"},
	]
	for df: Dictionary in diffs:
		var did: int = int(df["id"])
		var active: bool = (ctx.pve_difficulty == did)
		var db := CACtrlButton.new(7410 + did)
		db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		db.bind_sprite(null, [], Vector2.ZERO, ("★ " if active else "") + str(df["label"]), Vector2(96.0, 24.0), "gold" if active else str(df["var"]), false)
		db.pressed.connect(func() -> void:
			ctx.pve_difficulty = did
			_refresh_prepare_screen(stage)
		)
		diff_row.add_child(db)

	var coop_lbl := CACtrlLabel.new(7404, "TỔ ĐỘI HỢP TÁC PvE (TỐI ĐA 4 Ô — CÙNG PHE ĐỎ)")
	coop_lbl.apply_outline_style(11, Color(1.0, 0.95, 0.65), Color(0.05, 0.16, 0.36), 2)
	_prepare_layout_host.add_child(coop_lbl)

	# 1x4 Co-op Player Slots (authentic 4-player Boom Online Monster/RPG layout)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 4)
	_prepare_layout_host.add_child(grid)

	var is_2p: bool = ctx.is_two_player_mode()
	var human_count: int = 2 if is_2p else 1
	for slot_i in range(4):
		var sd: Dictionary = stage.slots[slot_i]
		var occupied: bool = bool(sd.get("occupied", false))
		var is_p2_slot: bool = is_2p and slot_i == 1
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(104.0, 148.0)
		var bg_c: Color = Color(1.0, 0.95, 0.88) if (slot_i == 0 or is_p2_slot) else (Color(0.99, 0.92, 0.91) if occupied else Color(0.84, 0.89, 0.94, 0.72))
		var brd_c: Color = Color(0.95, 0.56, 0.10) if slot_i == 0 else (Color(0.14, 0.46, 0.88) if is_p2_slot else (Color(0.84, 0.24, 0.20) if occupied else Color(0.55, 0.65, 0.75)))
		card.add_theme_stylebox_override("panel", CAOrigUI.make_box(bg_c, brd_c, 8, 2, 4, 4, 1))

		var cvb := VBoxContainer.new()
		cvb.alignment = BoxContainer.ALIGNMENT_CENTER
		cvb.add_theme_constant_override("separation", 3)
		card.add_child(cvb)

		var badge := CACtrlLabel.new(7420 + slot_i)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if slot_i == 0:
			badge.text = "ĐỘI TRƯỞNG (P1)"
			badge.apply_body_style(9, Color(0.82, 0.22, 0.10))
		elif is_p2_slot:
			badge.text = "NGƯỜI CHƠI 2"
			badge.apply_body_style(9, Color(0.10, 0.42, 0.84))
		elif occupied:
			badge.text = "ĐỒNG ĐỘI AI #%d" % (slot_i - human_count + 1)
			badge.apply_body_style(9, Color(0.76, 0.18, 0.18))
		else:
			badge.text = "Ô TỔ ĐỘI #%d" % (slot_i + 1)
			badge.apply_body_style(9, Color(0.42, 0.48, 0.56))
		cvb.add_child(badge)

		if occupied:
			var cid: int = ctx.selected_character_id if slot_i == 0 else (ctx.selected_character_id_p2 if is_p2_slot else ((ctx.selected_character_id + slot_i) % CHAR_IDS.size()))
			var cc := CenterContainer.new()
			var slot_ld: Dictionary = ctx.get_active_cosmetic_loadout() if slot_i == 0 else (ctx.get_p2_cosmetic_loadout() if is_p2_slot else {})
			cc.add_child(CAOrigUI.create_char_portrait(cid, catalog, Vector2(52.0, 52.0), slot_ld))
			cvb.add_child(cc)

			var n_lbl := CACtrlLabel.new(7430 + slot_i, ctx.player_name if slot_i == 0 else (ctx.player2_name if is_p2_slot else CAOrigUI.get_char_vn_name(cid)))
			n_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			n_lbl.apply_body_style(10, CAOrigUI.COL_TEXT_NAVY)
			cvb.add_child(n_lbl)

			if slot_i == 0 or is_p2_slot:
				var rdy := CACtrlLabel.new(7440 + slot_i, "★ P2 SẴN SÀNG" if is_p2_slot else "★ SẴN SÀNG")
				rdy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				rdy.apply_body_style(9, Color(0.10, 0.46, 0.80) if is_p2_slot else Color(0.12, 0.56, 0.20))
				cvb.add_child(rdy)
			else:
				var rem_btn := CACtrlButton.new(7450 + slot_i)
				rem_btn.bind_sprite(null, [], Vector2.ZERO, "Đóng ô", Vector2(76.0, 22.0), "red", false)
				var target_cnt: int = maxi(slot_i - human_count, 0)
				rem_btn.pressed.connect(func() -> void:
					ctx.room_bot_count = target_cnt
					_refresh_prepare_screen(stage)
				)
				cvb.add_child(rem_btn)
		else:
			var add_btn := CACtrlButton.new(7460 + slot_i)
			add_btn.bind_sprite(null, [], Vector2.ZERO, "+ Đồng đội AI", Vector2(88.0, 52.0), "card", false)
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
	tier_bar.add_theme_constant_override("separation", 4)
	_prepare_layout_host.add_child(tier_bar)

	var tl := CACtrlLabel.new(7501, "Cấp độ Máy AI:")
	tl.apply_outline_style(11, Color(1.0, 0.94, 0.62), Color(0.05, 0.16, 0.36), 2)
	tier_bar.add_child(tl)

	for lv in range(1, 6):
		var cur_lv: int = lv
		var is_sel: bool = (ctx.ai_battle_tier == lv)
		var lb := CACtrlButton.new(7510 + lv)
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lb.bind_sprite(null, [], Vector2.ZERO, ("★ " if is_sel else "") + "Lv.%d" % lv, Vector2(54.0, 24.0), "gold" if is_sel else "blue", false)
		lb.pressed.connect(func() -> void:
			ctx.ai_battle_tier = cur_lv
			_refresh_prepare_screen(stage)
		)
		tier_bar.add_child(lb)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 5)
	_prepare_layout_host.add_child(split)

	# Left Faction: RED (Player + up to 3 Ally AI)
	var red_box := PanelContainer.new()
	red_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	red_box.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.98, 0.91, 0.90), Color(0.84, 0.22, 0.18), 8, 2, 5, 5, 1))
	split.add_child(red_box)

	var r_vb := VBoxContainer.new()
	r_vb.add_theme_constant_override("separation", 3)
	red_box.add_child(r_vb)

	var r_hdr := CACtrlLabel.new(7502, "PHE NGƯỜI CHƠI (ĐỎ)")
	r_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r_hdr.apply_body_style(11, Color(0.76, 0.14, 0.12))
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
		card.custom_minimum_size = Vector2(86.0, 102.0)
		card.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(1.0, 0.97, 0.94) if occ else Color(0.92, 0.88, 0.88, 0.7), Color(0.14, 0.46, 0.88) if is_p2_slot else (Color(0.86, 0.24, 0.20) if occ else Color(0.68, 0.56, 0.56)), 6, 2, 3, 3, 1))
		var cvb := VBoxContainer.new()
		cvb.alignment = BoxContainer.ALIGNMENT_CENTER
		cvb.add_theme_constant_override("separation", 2)
		card.add_child(cvb)
		if occ:
			var cid: int = ctx.selected_character_id if i == 0 else (ctx.selected_character_id_p2 if is_p2_slot else ((ctx.selected_character_id + i) % CHAR_IDS.size()))
			var cc := CenterContainer.new()
			var slot_ld: Dictionary = ctx.get_active_cosmetic_loadout() if i == 0 else (ctx.get_p2_cosmetic_loadout() if is_p2_slot else {})
			cc.add_child(CAOrigUI.create_char_portrait(cid, catalog, Vector2(38.0, 38.0), slot_ld))
			cvb.add_child(cc)
			var nl := CACtrlLabel.new(7520 + i, ctx.player_name if i == 0 else (ctx.player2_name if is_p2_slot else ("Đồng đội %d" % (i - human_count + 1))))
			nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nl.apply_body_style(9, CAOrigUI.COL_TEXT_NAVY)
			cvb.add_child(nl)
			if i == 0 or is_p2_slot:
				var rl := CACtrlLabel.new(7530 + i, "★ P2 (NGƯỜI)" if is_p2_slot else "★ P1 (BẠN)")
				rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				rl.apply_body_style(9, Color(0.10, 0.46, 0.80) if is_p2_slot else Color(0.12, 0.56, 0.20))
				cvb.add_child(rl)
			else:
				var rb := CACtrlButton.new(7540 + i)
				rb.bind_sprite(null, [], Vector2.ZERO, "Bỏ", Vector2(54.0, 18.0), "red", false)
				rb.add_theme_font_size_override("font_size", 9)
				var new_allies: int = maxi(i - human_count, 0)
				rb.pressed.connect(func() -> void:
					ctx.ai_ally_count = new_allies
					_refresh_prepare_screen(stage)
				)
				cvb.add_child(rb)
		else:
			var ab := CACtrlButton.new(7550 + i)
			ab.bind_sprite(null, [], Vector2.ZERO, "+ Đồng đội", Vector2(74.0, 38.0), "card", false)
			ab.add_theme_font_size_override("font_size", 9)
			var set_allies: int = i - human_count + 1
			ab.pressed.connect(func() -> void:
				ctx.ai_ally_count = clampi(set_allies, 0, 4 - human_count)
				_refresh_prepare_screen(stage)
			)
			cvb.add_child(ab)
		red_grid.add_child(card)

	# Center VS emblem
	var vs_cc := CenterContainer.new()
	vs_cc.custom_minimum_size = Vector2(32.0, 0.0)
	var vs_badge := PanelContainer.new()
	vs_badge.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.98, 0.72, 0.10), Color(0.54, 0.24, 0.0), 14, 2, 5, 5, 2))
	var vs_lbl := CACtrlLabel.new(7503, "VS")
	vs_lbl.apply_outline_style(13, Color(1.0, 1.0, 1.0), Color(0.54, 0.24, 0.0), 2)
	vs_badge.add_child(vs_lbl)
	vs_cc.add_child(vs_badge)
	split.add_child(vs_cc)

	# Right Faction: BLUE (1 to 4 Enemy AI Squad)
	var blue_box := PanelContainer.new()
	blue_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	blue_box.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.89, 0.95, 1.0), Color(0.14, 0.46, 0.88), 8, 2, 5, 5, 1))
	split.add_child(blue_box)

	var b_vb := VBoxContainer.new()
	b_vb.add_theme_constant_override("separation", 3)
	blue_box.add_child(b_vb)

	var b_hdr := CACtrlLabel.new(7504, "PHE MÁY AI (Lv.%d — %s)" % [ctx.ai_battle_tier, CharacterCatalog.get_ai_battle_tier_label(ctx.ai_battle_tier)])
	b_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b_hdr.apply_body_style(11, Color(0.08, 0.34, 0.76))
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
		card.custom_minimum_size = Vector2(86.0, 102.0)
		card.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.94, 0.98, 1.0) if occ else Color(0.86, 0.90, 0.95, 0.7), Color(0.14, 0.48, 0.88) if occ else Color(0.55, 0.65, 0.75), 6, 2, 3, 3, 1))
		var cvb := VBoxContainer.new()
		cvb.alignment = BoxContainer.ALIGNMENT_CENTER
		cvb.add_theme_constant_override("separation", 2)
		card.add_child(cvb)
		if occ:
			var cid: int = CharacterCatalog.get_ai_battle_opponent_char_id(ctx.ai_battle_tier, i)
			var cc := CenterContainer.new()
			cc.add_child(CAOrigUI.create_char_portrait(cid, catalog, Vector2(38.0, 38.0)))
			cvb.add_child(cc)
			var name_parts: PackedStringArray = CAOrigUI.get_char_vn_name(cid).split("·")
			var short_ai_name: String = name_parts[name_parts.size() - 1].strip_edges().left(10) if name_parts.size() > 0 else ""
			var nl := CACtrlLabel.new(7560 + i, "%s (%s)" % [CharacterCatalog.get_char_code(cid), short_ai_name])
			nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nl.apply_body_style(9, CAOrigUI.COL_TEXT_NAVY)
			cvb.add_child(nl)
			if i == 0:
				var rl := CACtrlLabel.new(7570 + i, "ĐỘI TRƯỞNG AI")
				rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				rl.apply_body_style(9, Color(0.08, 0.36, 0.78))
				cvb.add_child(rl)
			else:
				var rb := CACtrlButton.new(7580 + i)
				rb.bind_sprite(null, [], Vector2.ZERO, "Giảm AI", Vector2(62.0, 18.0), "red", false)
				rb.add_theme_font_size_override("font_size", 9)
				var new_enemies: int = maxi(i, 1)
				rb.pressed.connect(func() -> void:
					ctx.ai_enemy_count = new_enemies
					_refresh_prepare_screen(stage)
				)
				cvb.add_child(rb)
		else:
			var ab := CACtrlButton.new(7590 + i)
			ab.bind_sprite(null, [], Vector2.ZERO, "+ Thêm AI", Vector2(74.0, 38.0), "card", false)
			ab.add_theme_font_size_override("font_size", 9)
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
	split.add_theme_constant_override("separation", 8)
	_prepare_layout_host.add_child(split)

	var left_card := PanelContainer.new()
	left_card.custom_minimum_size = Vector2(186.0, 0.0)
	left_card.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.99, 0.96, 0.86), Color(0.95, 0.58, 0.12), 10, 2, 8, 8, 2))
	split.add_child(left_card)

	var lvb := VBoxContainer.new()
	lvb.alignment = BoxContainer.ALIGNMENT_CENTER
	lvb.add_theme_constant_override("separation", 6)
	left_card.add_child(lvb)

	var is_2p: bool = ctx.is_two_player_mode()
	var l_badge := CACtrlLabel.new(7601, "PHÒNG TẬP 2P (CÙNG MÁY)" if is_2p else "PHÒNG TẬP CÁ NHÂN")
	l_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l_badge.apply_body_style(10, Color(0.80, 0.28, 0.06))
	lvb.add_child(l_badge)

	var cc := CenterContainer.new()
	if is_2p:
		var p_row := HBoxContainer.new()
		p_row.add_theme_constant_override("separation", 8)
		p_row.add_child(CAOrigUI.create_char_portrait(ctx.selected_character_id, catalog, Vector2(58.0, 58.0), ctx.get_active_cosmetic_loadout()))
		p_row.add_child(CAOrigUI.create_char_portrait(ctx.selected_character_id_p2, catalog, Vector2(58.0, 58.0), ctx.get_p2_cosmetic_loadout()))
		cc.add_child(p_row)
	else:
		cc.add_child(CAOrigUI.create_char_portrait(ctx.selected_character_id, catalog, Vector2(74.0, 74.0), ctx.get_active_cosmetic_loadout()))
	lvb.add_child(cc)

	var nl := CACtrlLabel.new(7602)
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if is_2p:
		nl.text = "P1: %s\nP2: %s" % [ctx.player_name, ctx.player2_name]
	else:
		nl.text = "%s (%s)" % [ctx.player_name, CAOrigUI.get_char_vn_name(ctx.selected_character_id)]
	nl.apply_body_style(11, CAOrigUI.COL_TEXT_NAVY)
	lvb.add_child(nl)

	var gear := CACtrlLabel.new(7603)
	gear.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gear.text = "Trang bị sẵn (mỗi người):\n3 Bóng • 3 Tia • 3 Kim • Sâm • Phi tiêu" if is_2p else "Trang bị sẵn:\n3 Bóng nước • 3 Tia • 3 Kim"
	gear.apply_body_style(10, Color(0.14, 0.46, 0.22), true)
	lvb.add_child(gear)

	if not is_2p:
		var btn_dummy := CACtrlButton.new(7604)
		btn_dummy.bind_sprite(null, [], Vector2.ZERO, "Bot bia tập: BẬT (1 Bot)" if ctx.practice_dummy_enabled else "Bot bia tập: TẮT (Solo)", Vector2(160.0, 26.0), "green" if ctx.practice_dummy_enabled else "blue", false)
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
	gvb.add_theme_constant_override("separation", 5)
	guide_card.add_child(gvb)

	var ghdr := CACtrlLabel.new(7605, "MỤC TIÊU & PHÍM TẮT TẬP LUYỆN")
	ghdr.apply_body_style(12, Color(0.08, 0.34, 0.72))
	gvb.add_child(ghdr)

	var gbody := CACtrlLabel.new(7606)
	gbody.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if is_2p:
		gbody.text = "• P1: [W/A/S/D] đi • [Space / LShift] đặt bóng • [E / LCtrl] Kim/Đồ • [1~6] Túi đồ • [Q] Skill\n• P2: [↑↓←→] đi • [Enter / RShift / NP0] đặt bóng • [/ / RCtrl] Kim/Đồ • [7~= / NP1~6] Túi đồ\n• [F5]: Chơi lại ngay  |  [F6]: Đổi bản đồ  |  [ESC]: Về phòng\n\nMẹo 2P: Cả hai đều có đủ Bóng, Kim, Nhân Sâm, Bàn nhảy, Phi tiêu, Bẫy & Bom điều khiển để tập luyện!"
	else:
		gbody.text = "• [WASD / Mũi tên]: Di chuyển lướt góc 40×40px chuẩn gốc\n• [Space]: Đặt bóng nước phá thùng & ăn vật phẩm\n• [E / Shift / Ctrl]: Dùng Kim tự thoát & vật phẩm chủ động • [1~6] Túi đồ\n• [Q]: Kích hoạt kỹ năng né đòn / miễn nhiễm\n• [R / F5]: Chơi lại ngay lập tức  |  [M / F6]: Đổi bản đồ nhanh\n\nMẹo: Tắt 'Bot bia tập' nếu muốn luyện tập đặt bóng tự do 1 mình không giới hạn!"
	gbody.apply_body_style(10 if is_2p else 11, CAOrigUI.COL_TEXT_NAVY, true)
	gvb.add_child(gbody)


func _refresh_hidden_catch_screen(stage: HiddenCatchGameStage) -> void:
	if stage == null:
		return
	if stage.hidden_target_count <= 0:
		stage.configure_round(5, 3)
	if _hidden_catch_view != null:
		_hidden_catch_view.start_stage(_hidden_catch_view.active_theme_id, "Single")


# ==============================================================================
# MAP SELECT & CREATE ROOM MODAL LOGIC (WindowMan + MapSelectDlgView + CreateDlgRenew)
# ==============================================================================
func _populate_map_theme_filter() -> void:
	if _map_dlg_view != null:
		_map_dlg_view.set_map_catalog(available_maps)


func _open_map_modal() -> void:
	if _map_modal_backdrop == null:
		return
	_map_modal_backdrop.visible = true
	if _map_dlg_view != null:
		_map_dlg_view.set_map_catalog(available_maps)
		_map_dlg_view.open_dialog(ctx.selected_map_name if ctx != null else "")
	if ctx != null and ctx.window_man != null:
		_map_uidialog = ctx.map_select_dlg if ctx.map_select_dlg != null else UIDialog.new()
		_map_uidialog.create({"id": 5001}, true)
		ctx.window_man.push_dialog(_map_uidialog)


func _close_map_modal() -> void:
	if _map_modal_backdrop != null:
		_map_modal_backdrop.visible = false
	if _map_dlg_view != null:
		_map_dlg_view.visible = false
	if ctx != null and ctx.window_man != null and _map_uidialog != null:
		ctx.window_man.pop_dialog(_map_uidialog)
		_map_uidialog = null


func _confirm_map_modal() -> void:
	if _map_dlg_view != null:
		_map_dlg_view._confirm()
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
func _on_hc_tile_pressed(_idx: int) -> void:
	if router == null or not (router.current_stage is HiddenCatchGameStage):
		return
	var hc: HiddenCatchGameStage = router.current_stage as HiddenCatchGameStage
	hc.record_find(0, 100)
	if _hidden_catch_view != null:
		_hidden_catch_view._use_hint()
	if hc.found_target_count >= hc.hidden_target_count and ctx != null:
		ctx.on_match_completed(GameplayEnums.EGameResult.RESULT_WIN)


func _authenticate_login_inputs() -> bool:
	if ctx == null:
		return false
	var id_txt: String = _nick_edit.text if _nick_edit != null else ""
	var pw_txt: String = _pass_edit.text if _pass_edit != null else ""
	var res: Dictionary = ctx.login_mock_account(id_txt, pw_txt, false)
	if not bool(res.get("ok", false)):
		ctx.emit_ui_sound("Bt_c_Cancle")
		_show_login_notice("⚠ " + str(res.get("error", "Đăng nhập thất bại.")))
		return false
	ctx.emit_ui_sound("Bt_c_Success")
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
		router.step_tick(Time.get_ticks_msec())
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
		router.step_tick(Time.get_ticks_msec())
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


func _on_lobby_view_chat_sent(_ch: int, _target: String, msg: String) -> void:
	if ctx == null or _lobby_view == null:
		return
	var clean: String = msg.strip_edges()
	if clean.is_empty():
		return
	var parsed: Dictionary = ctx.chat_cmd.parse(clean)
	if int(parsed.get("command", ChatCommand.CMD_NONE)) != ChatCommand.CMD_NONE:
		_lobby_view.append_chat("Lệnh", str(parsed.get("arg", clean)), CACtrlMsgView.EMsgKind.MSG_SYSTEM)
	else:
		_lobby_view.append_chat(ctx.player_name, clean, CACtrlMsgView.EMsgKind.MSG_NORMAL)
		ctx.guild_msg_mgr.push_message(ctx.player_name, clean, router.total_ticks if router != null else 0)


# ==============================================================================
# 7. PORTED G3-G5 FEATURE MODAL HUB (Options, Guide, RPG, Shop G4, Social G5)
# ==============================================================================
func _build_feature_modal_hub() -> void:
	_modal_scrim = ColorRect.new()
	_modal_scrim.color = Color(0.02, 0.08, 0.20, 0.62)
	_modal_scrim.size = Vector2(800.0, 600.0)
	_modal_scrim.visible = false
	add_child(_modal_scrim)

	_option_dlg = GameOptionDlgView.new()
	_option_dlg.options_saved.connect(func(settings: Dictionary) -> void:
		if ctx != null and ctx.sound_man != null:
			var muted: bool = bool(settings.get("mute", false))
			var bgm_v: float = 0.0 if muted else float(settings.get("bgm_volume", 0.8))
			var sfx_v: float = 0.0 if muted else float(settings.get("sfx_volume", 0.85))
			ctx.sound_man.bgm_volume = bgm_v
			if "sfx_volume" in ctx.sound_man:
				ctx.sound_man.set("sfx_volume", sfx_v)
			elif "wave_volume" in ctx.sound_man:
				ctx.sound_man.set("wave_volume", sfx_v)
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("Đã lưu cài đặt hệ thống!")
		_sync_scrim_visibility()
	)
	_option_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_option_dlg)

	_guide_dlg = GuideTutorialDlgView.new()
	_guide_dlg.tutorial_completed.connect(func() -> void:
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("Hoàn tất hướng dẫn tân thủ!")
	)
	_guide_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_guide_dlg)

	_security_dlg = LoginSecurityDlgView.new()
	_security_dlg.security_confirmed.connect(func(_m: int, _c: String) -> void:
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("Xác thực bảo mật thành công!")
		_sync_scrim_visibility()
	)
	_security_dlg.security_cancelled.connect(func(_m: int) -> void: _sync_scrim_visibility())
	_register_hub_dialog(_security_dlg)

	_rpg_mode_dlg = RpgModeViews.new()
	_rpg_mode_dlg.rpg_stage_selected.connect(func(_chap: int, stage_name: String) -> void:
		if ctx != null:
			ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_RPG
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("Đã chọn RPG: " + stage_name)
		if router != null and router.current_stage is PrepareStage:
			_refresh_prepare_screen(router.current_stage as PrepareStage)
		_sync_scrim_visibility()
	)
	_rpg_mode_dlg.rpg_quest_claimed.connect(func(_qid: String) -> void:
		if ctx != null and ctx.item_inventory != null:
			ctx.item_inventory.lucci_balance += 500
		if _fx_overlay != null:
			_fx_overlay.spawn_lucci_or_exp(Vector2(400.0, 260.0), "+500 Lucci (RPG Quest)")
	)
	_rpg_mode_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_rpg_mode_dlg)

	_shop_buy_dlg = ShopBuyPresentDlgView.new()
	_shop_buy_dlg.purchase_completed.connect(func(_si: ShopItem, _ui: UserItem) -> void:
		if _shop_stage_view != null:
			_shop_stage_view.refresh_balances()
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("Mua vật phẩm thành công!")
	)
	_shop_buy_dlg.lucci_exchanged.connect(func(_spent: int, gained: int) -> void:
		if _shop_stage_view != null:
			_shop_stage_view.refresh_balances()
		if _fx_overlay != null:
			_fx_overlay.spawn_lucci_or_exp(Vector2(400.0, 260.0), "+%d Lucci" % gained)
	)
	_shop_buy_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_shop_buy_dlg)

	_special_market_dlg = ShopSpecialMarketDlgView.new()
	_special_market_dlg.special_purchase_made.connect(func(_mk: String, iname: String, _cost: int) -> void:
		if _shop_stage_view != null:
			_shop_stage_view.refresh_balances()
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("Nhận: " + iname)
	)
	_special_market_dlg.practice_map_launched.connect(func(mname: String) -> void:
		if ctx != null and available_maps.has(mname):
			ctx.selected_map_name = mname
			ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_PRACTICE
		_close_hub_dialogs()
		start_match_requested.emit()
	)
	_special_market_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_special_market_dlg)

	_inventory_dlg = InventoryWndView.new()
	_inventory_dlg.item_equipped_changed.connect(func(_sn: int, _eq: bool) -> void:
		if router != null:
			refresh_for_stage(router.current_stage)
	)
	_inventory_dlg.open_magic_box_requested.connect(func() -> void: open_feature_dialog("magic_box"))
	_inventory_dlg.open_exchange_requested.connect(func() -> void: open_feature_dialog("exchange"))
	_inventory_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_inventory_dlg)

	_pet_dlg = PetAndCompanionWndView.new()
	_pet_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_pet_dlg)

	_magic_box_dlg = MagicBoxAndRewardDlgView.new()
	_magic_box_dlg.synthesis_completed.connect(func(rname: String, _iid: int) -> void:
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("Ghép thành công: " + rname)
	)
	_magic_box_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_magic_box_dlg)

	_exchange_dlg = ExchangeAndScrollViews.new()
	_exchange_dlg.trade_confirmed.connect(func(partner: String, _lucci: int, _items: Array) -> void:
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("Giao dịch với %s thành công!" % partner)
		_sync_scrim_visibility()
	)
	_exchange_dlg.trade_cancelled.connect(_sync_scrim_visibility)
	_register_hub_dialog(_exchange_dlg)

	_social_dlg = SocialChatFriendDlgView.new()
	_social_dlg.speaker_broadcasted.connect(func(msg: String) -> void:
		if _lobby_view != null:
			_lobby_view.append_chat("LOA", msg, CACtrlMsgView.EMsgKind.MSG_SYSTEM)
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("[LOA] " + msg)
	)
	_social_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_social_dlg)

	_couple_dlg = CoupleDlgView.new()
	_couple_dlg.couple_proposed.connect(func(partner: String, _ring: String, _msg: String) -> void:
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("Chúc mừng cặp đôi cùng %s!" % partner)
		if router != null and router.current_stage is LobbyStage:
			_refresh_lobby_screen(router.current_stage as LobbyStage)
	)
	_couple_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_couple_dlg)

	_guild_dlg = GuildWndView.new()
	_guild_dlg.guild_created.connect(func(gname: String) -> void:
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("Thành lập Bang: " + gname)
		if router != null and router.current_stage is LobbyStage:
			_refresh_lobby_screen(router.current_stage as LobbyStage)
	)
	_guild_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_guild_dlg)

	_ranking_dlg = RankingLadderWndView.new()
	_ranking_dlg.ladder_match_requested.connect(func() -> void:
		if ctx != null:
			ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_LADDER
		_close_hub_dialogs()
		if router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_PREPARE)
	)
	_ranking_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_ranking_dlg)

	_quest_title_dlg = QuestTitleWndView.new()
	_quest_title_dlg.quest_reward_claimed.connect(func(_qid: String, lucci: int) -> void:
		if _fx_overlay != null:
			_fx_overlay.spawn_lucci_or_exp(Vector2(400.0, 250.0), "+%d Lucci" % lucci)
		if router != null and router.current_stage is LobbyStage:
			_refresh_lobby_screen(router.current_stage as LobbyStage)
	)
	_quest_title_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_quest_title_dlg)

	_event_navi_dlg = EventNaviWndView.new()
	_event_navi_dlg.event_reward_claimed.connect(func(_eid: String, bonus: int) -> void:
		if _fx_overlay != null:
			_fx_overlay.spawn_lucci_or_exp(Vector2(400.0, 250.0), "+%d Lucci (Sự kiện)" % bonus)
	)
	_event_navi_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_event_navi_dlg)

	_minigame_dlg = MinigameCareDlgView.new()
	_minigame_dlg.lucky_card_flipped.connect(func(_ci: int, lucci: int) -> void:
		if _fx_overlay != null:
			_fx_overlay.spawn_lucci_or_exp(Vector2(400.0, 260.0), "+%d Lucci (Thẻ May Mắn)" % lucci)
	)
	_minigame_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_minigame_dlg)

	_profile_party_dlg = ProfilePartySystemDlgView.new()
	_profile_party_dlg.item_equipped_changed.connect(func(_sn: int, _eq: bool) -> void:
		if router != null:
			refresh_for_stage(router.current_stage)
	)
	_profile_party_dlg.auto_match_requested.connect(func(_lbl: String) -> void:
		_close_hub_dialogs()
		quick_play_requested.emit()
	)
	_profile_party_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_profile_party_dlg)

	_utility_dlg = UtilityAdminMinigameDlgView.new()
	_utility_dlg.lottery_spun.connect(func(lbl: String, lucci: int) -> void:
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("Quay số: %s (+%d Lucci)" % [lbl, lucci])
	)
	_utility_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_utility_dlg)


func _register_hub_dialog(dlg: Control) -> void:
	dlg.visible = false
	add_child(dlg)
	_hub_dialogs.append(dlg)


func _bind_feature_modal_hub() -> void:
	if _option_dlg != null:
		_option_dlg.bind_image_lib(img_lib)
	if _guide_dlg != null:
		_guide_dlg.bind_image_lib(img_lib)
	if _security_dlg != null:
		_security_dlg.bind_image_lib(img_lib)
	if _rpg_mode_dlg != null:
		_rpg_mode_dlg.bind_context(ctx, img_lib)
	if _shop_buy_dlg != null:
		_shop_buy_dlg.bind_context(ctx, img_lib)
	if _special_market_dlg != null:
		_special_market_dlg.bind_context(ctx, img_lib)
	if _inventory_dlg != null:
		_inventory_dlg.bind_context(ctx, img_lib)
	if _pet_dlg != null:
		_pet_dlg.bind_context(ctx, img_lib)
	if _magic_box_dlg != null:
		_magic_box_dlg.bind_context(ctx, img_lib)
	if _exchange_dlg != null:
		_exchange_dlg.bind_context(ctx, img_lib)
	if _social_dlg != null:
		_social_dlg.bind_context(ctx, img_lib)
	if _couple_dlg != null:
		_couple_dlg.bind_context(ctx, img_lib)
	if _guild_dlg != null:
		_guild_dlg.bind_context(ctx, img_lib)
	if _ranking_dlg != null:
		_ranking_dlg.bind_context(ctx, img_lib)
	if _quest_title_dlg != null:
		_quest_title_dlg.bind_context(ctx, img_lib)
	if _event_navi_dlg != null:
		_event_navi_dlg.bind_context(ctx, img_lib)
	if _minigame_dlg != null:
		_minigame_dlg.bind_context(ctx, img_lib)
	if _profile_party_dlg != null:
		_profile_party_dlg.bind_context(ctx, img_lib)
	if _utility_dlg != null:
		_utility_dlg.bind_context(ctx, img_lib)
