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
	{"id": GameplayEnums.EGameMode.MODE_TIME_BOMB, "label": "Bom Hẹn Giờ"},
	{"id": GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT, "label": "Loạn chiến"},
	{"id": GameplayEnums.EGameMode.MODE_AI_BATTLE, "label": "Đấu Máy AI"},
	{"id": GameplayEnums.EGameMode.MODE_LADDER, "label": "Đấu Hạng (Ladder)"},
	{"id": GameplayEnums.EGameMode.MODE_PRACTICE, "label": "Tập luyện"},
]

# Exact 14-button CCreateDlgRenew table (ca_part2.c: sub_BF604D/sub_BF6558/sub_BF661F; ca_part1.c: sub_618A1A/sub_618BB7/L451534-451585)
# Indices 0..5 (IDs 5100..5105): event-gated mode cards (hidden unless active per sub_618A1A L440581-440586)
# Indices 6..9 (IDs 5106..5109): always-visible 4 standard cards (Normal, Monster, AI Battle, GameType group)
# Indices 10..13 (IDs 5110..5113): right-column sub-mode buttons inside card 5109 (Survival, Hedgehog, Captain, TimeBomb)
const CREATE_MODE_DEFS: Array[Dictionary] = [
	{"id": GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT, "ctrl_id": 5100, "event": true, "label": "Ném bóng tuyết", "short": "Bóng tuyết", "skin": "create_mode_snowball"},
	{"id": GameplayEnums.EGameMode.MODE_ZOMBIE, "ctrl_id": 5101, "event": true, "label": "Đại dịch Zombie", "short": "Zombie", "skin": "create_mode_zzolman"},
	{"id": GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT, "ctrl_id": 5102, "event": true, "label": "Loạn chiến", "short": "Loạn chiến", "skin": "create_mode_superf"},
	{"id": GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT, "ctrl_id": 5103, "event": true, "label": "Loạn chiến 2", "short": "Loạn chiến 2", "skin": "create_mode_superf2"},
	{"id": GameplayEnums.EGameMode.MODE_GOLD_FLAG, "ctrl_id": 5104, "event": true, "label": "Cướp Cờ Vàng", "short": "Cờ vàng", "skin": "create_mode_superf"},
	{"id": GameplayEnums.EGameMode.MODE_IAM_BOSS, "ctrl_id": 5105, "event": true, "label": "Ta là Trùm (Boss)", "short": "Ta là Trùm", "skin": "create_mode_iamboss"},
	{"id": GameplayEnums.EGameMode.MODE_NORMAL, "ctrl_id": 5106, "event": false, "label": "Thường (Cổ điển)", "short": "Thường", "skin": "create_mode_normal"},
	{"id": GameplayEnums.EGameMode.MODE_MONSTER, "ctrl_id": 5107, "event": false, "label": "Săn Quái vật (Boss)", "short": "Quái vật", "skin": "create_mode_monster2"},
	{"id": GameplayEnums.EGameMode.MODE_AI_BATTLE, "ctrl_id": 5108, "event": false, "label": "Đấu Máy AI", "short": "Đấu AI", "skin": "create_mode_battle"},
	{"id": -1, "ctrl_id": 5109, "event": false, "is_gametype_group": true, "label": "Chế độ khác", "short": "Chế độ khác", "skin": "create_mode_gametype_hdr"},
	{"id": GameplayEnums.EGameMode.MODE_SURVIVAL, "ctrl_id": 5110, "is_submode": true, "label": "Sinh tồn", "short": "Sinh tồn", "skin": "create_gametype_btn", "icon": "create_icon_survival"},
	{"id": GameplayEnums.EGameMode.MODE_HEDGEHOG, "ctrl_id": 5111, "is_submode": true, "label": "Nhím xù lông", "short": "Nhím xù", "skin": "create_gametype_btn", "icon": "create_icon_hedgehog"},
	{"id": GameplayEnums.EGameMode.MODE_CAPTAIN, "ctrl_id": 5112, "is_submode": true, "label": "Bảo vệ Đội trưởng", "short": "Đội trưởng", "skin": "create_gametype_btn", "icon": "create_icon_captain"},
	{"id": GameplayEnums.EGameMode.MODE_TIME_BOMB, "ctrl_id": 5113, "is_submode": true, "label": "Bom Hẹn Giờ", "short": "Bom hẹn giờ", "skin": "create_gametype_btn", "icon": "create_icon_timebomb"},
]

const CHAR_IDS: Array[int] = [
	GameplayEnums.ECharacterId.CHAR_C00,
	GameplayEnums.ECharacterId.CHAR_C01,
	GameplayEnums.ECharacterId.CHAR_C03,
	GameplayEnums.ECharacterId.CHAR_C05,
	GameplayEnums.ECharacterId.CHAR_C04,
	GameplayEnums.ECharacterId.CHAR_C06,
	GameplayEnums.ECharacterId.CHAR_C02,
	GameplayEnums.ECharacterId.CHAR_C07,
]

var ctx: AppContext = null
var router: StageRouter = null
var catalog: CatalogDB = null
var available_maps: Array[String] = []
var _last_synced_mode_id: int = -1

var _backdrop: Control = null
var _login_root: Control = null
var _server_root: Control = null
var _lobby_root: Control = null
var _prepare_root: Control = null
var _hidden_catch_root: Control = null

# Modal Popups (backed by real UIDialog pushed onto ctx.window_man)
var _map_modal_backdrop: Control = null
var _map_uidialog: UIDialog = null

const TEAM_DEFS: Array[Dictionary] = [
	{"id": GameplayEnums.ETeamColor.TEAM_RED, "name": "Đỏ", "short": "Đỏ", "color": Color(0.86, 0.22, 0.18), "bg": Color(1.0, 0.91, 0.90)},
	{"id": GameplayEnums.ETeamColor.TEAM_ORANGE, "name": "Cam", "short": "Cam", "color": Color(0.92, 0.46, 0.10), "bg": Color(1.0, 0.94, 0.86)},
	{"id": GameplayEnums.ETeamColor.TEAM_PINK, "name": "Hồng", "short": "Hồng", "color": Color(0.88, 0.30, 0.60), "bg": Color(1.0, 0.90, 0.96)},
	{"id": GameplayEnums.ETeamColor.TEAM_YELLOW, "name": "Vàng", "short": "Vàng", "color": Color(0.84, 0.64, 0.06), "bg": Color(1.0, 0.98, 0.84)},
	{"id": GameplayEnums.ETeamColor.TEAM_CYAN, "name": "Ngọc", "short": "Ngọc", "color": Color(0.08, 0.64, 0.72), "bg": Color(0.86, 0.98, 0.99)},
	{"id": GameplayEnums.ETeamColor.TEAM_BLUE, "name": "Xanh dương", "short": "X.Dương", "color": Color(0.14, 0.46, 0.90), "bg": Color(0.88, 0.95, 1.0)},
	{"id": GameplayEnums.ETeamColor.TEAM_GREEN, "name": "Xanh lá", "short": "X.Lá", "color": Color(0.16, 0.66, 0.28), "bg": Color(0.88, 0.98, 0.90)},
	{"id": GameplayEnums.ETeamColor.TEAM_PURPLE, "name": "Tím", "short": "Tím", "color": Color(0.56, 0.24, 0.82), "bg": Color(0.95, 0.90, 1.0)},
]

var _create_modal_backdrop: Control = null
var _create_modal_panel: CAUIPanel = null
var _create_title_edit: CACtrlEdit = null
var _create_password_edit: CACtrlEdit = null
var _create_pwd_toggle: CACtrlToggle = null
var _create_rule_toggles: Array[CACtrlToggle] = []
var _create_mode_btns: Array[CACtrlButton] = []
var _create_ok_btn: CACtrlButton = null
var _create_cancel_btn: CACtrlButton = null
var _create_selected_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
var _create_rule_mode: int = 0 # 0=Free(5001), 1=Manner(5000), 2=Random(5002)
var _create_is_wide_layout: bool = false # C++ CCreateDlgRenew::this[4009] (1 iff 1+ event mode 5100..5105 active)
var _create_pwd_bg_res: CAImageResource = null
var _create_pwd_mode_bg_res: CAImageResource = null
var _create_gametype_on_res: CAImageResource = null
var _create_lb_img_res: CAImageResource = null
var _create_small_shadow_res: CAImageResource = null
var _create_badge_small_battle_res: CAImageResource = null
var _create_badge_big_battle_res: CAImageResource = null
var _create_right_icon_res: Array[CAImageResource] = []
var _create_back_overlay: Control = null
var _create_overlay: Control = null
var _create_uidialog: UIDialog = null

var img_lib: CAImageLib = null
var main_wnd: CAMainWnd = null
var window_man_view: CAWindowManagerView = null
var loading_dlg: CALoadingDlg = null
var loading_dlg_ex: CALoadingDlgEx = null
var move_area_loading_dlg: CAMoveAreaLoadingDlg = null
var confused_fight_loading: CAConfusedFightLoading = null
var _login_view: LoginStageView = null
var _server_view: SelectServerStageView = null
var _lobby_view: LobbyStageView = null
var _lobby_square_view: LobbySquareView = null
var _shop_stage_view: ShopStageView = null
var _hidden_catch_view: HiddenCatchStageView = null
var _prepare_view: PrepareStageView = null
var _pending_prepare_meta: Dictionary = {}
var _map_dlg_view: MapSelectDlgView = null
var _room_info_dlg_view: ModifyRoomInfoDlgView = null
var _room_info_uidialog: UIDialog = null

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
var _select_user_dlg: CASelectUserDlg = null
var _pending_select_user_cb: Callable = Callable()
var _selected_ui_user_slot: int = 0
var _utility_dlg: UtilityAdminMinigameDlgView = null
var _lobby_util_dlg: LobbyUtilityDialogs = null
var _fx_overlay: CAUiFxOverlayView = null
var _hub_dialogs: Array[Control] = []
var _bound_views: Dictionary = {}

# Aliases into LoginStageView (for auth & smoke test compatibility)
var _nick_edit: LineEdit = null
var _pass_edit: LineEdit = null
var _nick2_edit: LineEdit = null
var _pass2_edit: LineEdit = null
var _save_id_check: CheckBox = null

# Select Server definitions (mirrors CSelectServerStage 5 tabs: Novice, Free, Ladder, Special, Event)
var _server_selected_idx: int = -1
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

# Offline mock room & lobby user cache loaded lazily from res://data/
var _mock_rooms_by_channel: Dictionary = {}
var _mock_rooms_loaded: bool = false
var _mock_lobby_users: Array[Dictionary] = []
var _mock_lobby_users_loaded: bool = false

# Prepare Room state (rendered by authentic C-layout PrepareStageView)
var _prepare_char_edit_slot: int = 0
var _practice_bot_levels: Array[int] = [1, 1, 1, 1, 1, 1, 1, 1]
var _ai_slot_levels: Array[int] = [2, 2, 2, 2, 2, 2, 2, 2]

# Hidden Catch controls (legacy compatibility + HiddenCatchStageView)
var _hc_status_label: Label = null
var _hc_buttons: Array[Button] = []
var _hc_secret_indices: Dictionary = {}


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
	_build_room_info_modal()
	_build_create_room_modal()
	_build_feature_modal_hub()

	_ensure_main_wnd()
	_ensure_loading_dialogs()

	_fx_overlay = CAUiFxOverlayView.new()
	add_child(_fx_overlay)


func attach_main_wnd(p_main_wnd: CAMainWnd) -> void:
	if p_main_wnd == null:
		return
	main_wnd = p_main_wnd
	window_man_view = main_wnd.window_man_view
	if main_wnd.get_parent() == null and (_fx_overlay != null or is_inside_tree()):
		add_child(main_wnd)
		if _fx_overlay != null and _fx_overlay.get_parent() == self:
			move_child(_fx_overlay, get_child_count() - 1)


func _ensure_main_wnd() -> void:
	if main_wnd == null:
		main_wnd = CAMainWnd.new()
	window_man_view = main_wnd.window_man_view
	if main_wnd.get_parent() == null:
		add_child(main_wnd)


func _ensure_loading_dialogs() -> void:
	_ensure_main_wnd()
	var host: Node = window_man_view if window_man_view != null else self
	if loading_dlg == null:
		loading_dlg = CALoadingDlg.new(7001)
		loading_dlg.show_wnd(false)
		host.add_child(loading_dlg)
	if loading_dlg_ex == null:
		loading_dlg_ex = CALoadingDlgEx.new(7002)
		loading_dlg_ex.show_wnd(false)
		host.add_child(loading_dlg_ex)
	if move_area_loading_dlg == null:
		move_area_loading_dlg = CAMoveAreaLoadingDlg.new(7003)
		move_area_loading_dlg.show_wnd(false)
		host.add_child(move_area_loading_dlg)
	if confused_fight_loading == null:
		confused_fight_loading = CAConfusedFightLoading.new(7004)
		confused_fight_loading.show_wnd(false)
		host.add_child(confused_fight_loading)


func _bind_loading_dialogs() -> void:
	_ensure_loading_dialogs()
	if img_lib == null:
		return
	if loading_dlg != null:
		loading_dlg.bind_loading_bg(img_lib)
	if loading_dlg_ex != null:
		loading_dlg_ex.bind_assets(img_lib)
	if move_area_loading_dlg != null:
		move_area_loading_dlg.bind_assets(img_lib)
	if confused_fight_loading != null:
		confused_fight_loading.bind_assets(img_lib)


func _process(_delta: float) -> void:
	pass


func bind_runtime(p_ctx: AppContext, p_router: StageRouter, p_maps: Array[String], p_catalog: CatalogDB = null) -> void:
	ctx = p_ctx
	router = p_router
	catalog = p_catalog
	img_lib = catalog.get_shared_image_lib() if catalog != null else CAImageLib.new(null)
	available_maps = p_maps.duplicate()
	_bound_views.clear()
	_ensure_main_wnd()
	if window_man_view != null:
		if ctx != null and ctx.window_man != null:
			window_man_view.bind_sim_window_man(ctx.window_man)
		window_man_view.bind_dim_sprite(img_lib)
	_bind_loading_dialogs()
	if main_wnd != null:
		if _server_view != null:
			main_wnd.register_stage_instance(StageEnums.EStageId.STAGE_SELECT_SERVER, _server_view)
		if _lobby_view != null:
			main_wnd.register_stage_instance(StageEnums.EStageId.STAGE_LOBBY, _lobby_view)
		if _lobby_square_view != null:
			main_wnd.register_stage_instance(StageEnums.EStageId.STAGE_LOBBY_SQUARE, _lobby_square_view)
			main_wnd.register_stage_instance(StageEnums.EStageId.STAGE_SQUARE, _lobby_square_view)
		if _prepare_view != null:
			main_wnd.register_stage_instance(StageEnums.EStageId.STAGE_PREPARE, _prepare_view)
	if ctx != null:
		_sync_ai_levels_from_context()
	if ctx != null and ctx.map_select_dlg != null:
		ctx.map_select_dlg.load_catalog(available_maps)
	if _login_view != null:
		_login_view.bind_context(ctx, img_lib, window_man_view)
	if _fx_overlay != null:
		_fx_overlay.bind_image_lib(img_lib)


func _ensure_server_view_bound() -> void:
	if _bound_views.get("server", false) or _server_view == null:
		return
	_bound_views["server"] = true
	_server_view.bind_stage_services(ctx, img_lib, window_man_view)
	_server_view.refresh_assets()


func _ensure_lobby_view_bound() -> void:
	if _bound_views.get("lobby", false) or _lobby_view == null:
		return
	_bound_views["lobby"] = true
	_lobby_view.bind_stage_services(ctx, img_lib, window_man_view)
	_lobby_view.refresh_assets()


func _ensure_lobby_square_view_bound() -> void:
	if _bound_views.get("square", false) or _lobby_square_view == null:
		return
	_bound_views["square"] = true
	_lobby_square_view.bind_stage_services(ctx, img_lib, window_man_view)
	_lobby_square_view.refresh_assets()


func _ensure_shop_stage_view_bound() -> void:
	if _bound_views.get("shop", false) or _shop_stage_view == null:
		return
	_bound_views["shop"] = true
	_shop_stage_view.bind_context(ctx, img_lib, window_man_view)


func _ensure_hidden_catch_view_bound() -> void:
	if _bound_views.get("hc", false) or _hidden_catch_view == null:
		return
	_bound_views["hc"] = true
	_hidden_catch_view.bind_context(ctx, img_lib, window_man_view)


func _ensure_prepare_view_bound() -> void:
	if _bound_views.get("prepare", false) or _prepare_view == null:
		return
	_bound_views["prepare"] = true
	_prepare_view.bind_stage_services(ctx, img_lib, window_man_view)


func _ensure_create_modal_bound() -> void:
	if _bound_views.get("create_modal", false) or img_lib == null:
		return
	_bound_views["create_modal"] = true
	if _create_modal_panel != null:
		_create_pwd_bg_res = _resolve_create_password_bg(false)
		_create_pwd_mode_bg_res = _resolve_create_password_bg(true)
		_create_gametype_on_res = img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds("create_gametype_on"))
		_create_lb_img_res = img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds("create_lb_img"))
		_create_small_shadow_res = img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds("create_small_shadow"))
		_create_badge_small_battle_res = img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds("create_badge_small_battle"))
		_create_badge_big_battle_res = img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds("create_badge_big_battle"))
		_create_right_icon_res.clear()
		for mi: int in range(mini(_create_mode_btns.size(), CREATE_MODE_DEFS.size())):
			var mdef: Dictionary = CREATE_MODE_DEFS[mi]
			var mbtn: CACtrlButton = _create_mode_btns[mi]
			var msz: Vector2 = Vector2(130.0, 188.0) if mi < 10 else Vector2(104.0, 26.0)
			var mlbl: String = str(mdef.get("short", mdef["label"]))
			var has_mspr: bool = CAUISkinRegistry.bind_button(mbtn, img_lib, str(mdef.get("skin", "")), mlbl, msz, "blue", false)
			if mi >= 10:
				var icon_res: CAImageResource = img_lib.load_sprite_candidates(CAUISkinRegistry.get_button_candidates(str(mdef.get("icon", ""))))
				_create_right_icon_res.append(icon_res)
				var has_icon: bool = (icon_res != null and icon_res.is_valid())
				if has_mspr or has_icon:
					mbtn.text = ""
				else:
					mbtn.text = mlbl
	if _create_pwd_toggle != null:
		_create_pwd_toggle.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("create_checkbox"))
	for r_tog: CACtrlToggle in _create_rule_toggles:
		if r_tog != null:
			r_tog.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("create_checkbox"))
	if _create_modal_backdrop != null:
		CAUISkinRegistry.bind_tree_buttons(_create_modal_backdrop, img_lib, {
			1: "create_ok",
			2: "create_cancel",
		})
	_layout_create_dialog()
	_select_create_mode(_create_selected_mode)


func _ensure_map_dlg_bound() -> void:
	if _bound_views.get("map_dlg", false) or _map_dlg_view == null:
		return
	_bound_views["map_dlg"] = true
	_map_dlg_view.set_map_catalog(available_maps)
	_map_dlg_view.bind_image_lib(img_lib)


func _ensure_room_info_dlg_bound() -> void:
	if _bound_views.get("room_info_dlg", false) or _room_info_dlg_view == null:
		return
	_bound_views["room_info_dlg"] = true
	_room_info_dlg_view.bind_image_lib(img_lib)


func _ensure_feature_hub_bound() -> void:
	if _bound_views.get("feature_hub", false):
		return
	_bound_views["feature_hub"] = true
	_bind_feature_modal_hub()
	if ctx != null and ctx.event_config != null and not ctx.event_config.events_changed.is_connected(refresh_event_visuals):
		ctx.event_config.events_changed.connect(refresh_event_visuals)
	_populate_map_theme_filter()
	refresh_for_stage(router.current_stage if router != null else null)


func refresh_event_visuals() -> void:
	if router == null or router.current_stage == null:
		return
	var st: Stage = router.current_stage
	if st.stage_id == StageEnums.EStageId.STAGE_SELECT_SERVER and _server_view != null:
		_server_view.refresh_assets()
	elif st is ShopStageNew and _shop_stage_view != null:
		_shop_stage_view.bind_context(ctx, img_lib, window_man_view)
	elif st.stage_id == StageEnums.EStageId.STAGE_LOBBY and not (st is ShopStageNew):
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
		(_lobby_util_dlg != null and _lobby_util_dlg.is_any_open())
		or (_map_modal_backdrop != null and _map_modal_backdrop.visible)
		or (_room_info_dlg_view != null and _room_info_dlg_view.visible)
		or (_create_modal_backdrop != null and _create_modal_backdrop.visible)
		or (_prepare_view != null and _prepare_view.is_ai_npc_selector_open())
		or (_lobby_view != null and _lobby_view.is_room_detail_open())
		or (_login_view != null and _login_view.is_helper_modal_open())
		or (window_man_view != null and (window_man_view.has_open_modal() or window_man_view.has_active_loading()))
	)


func close_active_modal() -> void:
	_close_map_modal()
	_close_room_info_modal()
	_close_create_modal()
	if _prepare_view != null:
		_prepare_view.close_ai_npc_selector()
	if _lobby_view != null:
		_lobby_view.close_room_detail()
	if _lobby_util_dlg != null and _lobby_util_dlg.is_any_open():
		_lobby_util_dlg.close_all()
	_close_hub_dialogs()
	if _login_view != null:
		_login_view.close_helper_modal()
	if window_man_view != null:
		window_man_view.close_all_modals()


func show_loading_dlg(bg_asset: String = CALoadingDlg.ASSET_LADDER_STAGE, duration_ms: int = CALoadingDlg.DURATION_LADDER_MS, now_ms: int = 0) -> CALoadingDlg:
	_ensure_main_wnd()
	_ensure_loading_dialogs()
	if loading_dlg != null:
		loading_dlg.set_raw_total(duration_ms)
		loading_dlg.start_ms = now_ms
		if img_lib != null:
			loading_dlg.bind_loading_bg(img_lib, bg_asset)
		loading_dlg.show_wnd(true)
		if window_man_view != null:
			window_man_view.push_loading(loading_dlg)
	return loading_dlg


func show_loading_dlg_ex(bg_override: String = "", now_ms: int = 0) -> CALoadingDlgEx:
	_ensure_main_wnd()
	_ensure_loading_dialogs()
	if loading_dlg_ex != null:
		if img_lib != null:
			loading_dlg_ex.bind_assets(img_lib, bg_override)
		loading_dlg_ex.open_loading(window_man_view, now_ms)
	return loading_dlg_ex


func show_move_area_loading(area_a: int, area_b: int, area_c: int) -> CAMoveAreaLoadingDlg:
	_ensure_main_wnd()
	_ensure_loading_dialogs()
	if move_area_loading_dlg != null:
		if img_lib != null:
			move_area_loading_dlg.bind_assets(img_lib)
		move_area_loading_dlg.set_target_area(area_a, area_b, area_c, true)
		move_area_loading_dlg.open_loading(window_man_view)
	return move_area_loading_dlg


func show_confused_fight_loading() -> CAConfusedFightLoading:
	_ensure_main_wnd()
	_ensure_loading_dialogs()
	if confused_fight_loading != null:
		if img_lib != null:
			confused_fight_loading.bind_assets(img_lib)
		confused_fight_loading.clear_fail_overlay()
		confused_fight_loading.show_loading(window_man_view)
	return confused_fight_loading


func hide_all_loading_dialogs() -> void:
	if window_man_view != null:
		window_man_view.clear_loading()
	if loading_dlg != null:
		loading_dlg.show_wnd(false)
	if loading_dlg_ex != null:
		loading_dlg_ex.show_wnd(false)
	if move_area_loading_dlg != null:
		move_area_loading_dlg.show_wnd(false)
	if confused_fight_loading != null:
		confused_fight_loading.show_wnd(false)


func step_loading_overlays(now_ms: int, now_tick: int) -> void:
	if window_man_view == null or not window_man_view.has_active_loading():
		return
	var active_ld: Control = window_man_view.get_active_loading()
	if active_ld == loading_dlg and loading_dlg != null:
		loading_dlg.compute_bar_segments(now_ms)
	elif active_ld == loading_dlg_ex and loading_dlg_ex != null:
		loading_dlg_ex.compute_bar_segments(now_ms)
	elif active_ld == move_area_loading_dlg and move_area_loading_dlg != null:
		move_area_loading_dlg.step_state(now_tick)
	elif active_ld == confused_fight_loading and confused_fight_loading != null:
		confused_fight_loading.step_tick(1)


func open_feature_dialog(dialog_key: String) -> void:
	_ensure_feature_hub_bound()
	_close_hub_dialogs()
	if _lobby_util_dlg != null and _lobby_util_dlg.is_any_open():
		_lobby_util_dlg.close_all()
	match dialog_key:
		"chat_ignore":
			if _lobby_util_dlg != null:
				_lobby_util_dlg.open_chat_ignore()
			return
		"select_user":
			if _lobby_util_dlg != null:
				var fallback_target: String = ctx.player2_name if ctx != null else "Player2"
				_lobby_util_dlg.open_select_user(fallback_target, 2)
			return
		"create_hidden_catch":
			if _lobby_util_dlg != null:
				_lobby_util_dlg.open_create_hidden_catch(false)
			return
		"practice":
			if _lobby_util_dlg != null:
				_lobby_util_dlg.open_practice_dialog()
			return
		"present_exp":
			if _lobby_util_dlg != null:
				_lobby_util_dlg.open_present_exp()
			return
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
		"user_market":
			if _special_market_dlg != null:
				_special_market_dlg.open_user_market()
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
				_open_for_selected_user("Chọn tài khoản xem Cá nhân", func(slot: int) -> void:
					if ctx != null and slot == 1:
						ctx.begin_p2_account_view()
					_profile_party_dlg.open_profile(0, slot)
					if _modal_scrim != null:
						_modal_scrim.visible = true
				)
				return
		"profile_item":
			if _profile_party_dlg != null:
				_open_for_selected_user("Chọn tài khoản xem Đồ của tôi", func(slot: int) -> void:
					if ctx != null and slot == 1:
						ctx.begin_p2_account_view()
					_profile_party_dlg.open_profile(MyPageWnd.SUBTAB_CHARA, slot)
					if _modal_scrim != null:
						_modal_scrim.visible = true
				)
				return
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


func refresh_for_stage(stage: Stage, p_close_modal: bool = true) -> void:
	if p_close_modal:
		close_active_modal()
	if stage == null:
		visible = false
		return
	var sid: int = stage.stage_id
	var is_shop_stage: bool = (stage is ShopStageNew)
	if not is_shop_stage and ctx != null and ctx.is_p2_account_view_active():
		ctx.end_p2_account_view()
	var is_square_stage: bool = (sid == StageEnums.EStageId.STAGE_LOBBY_SQUARE or sid == StageEnums.EStageId.STAGE_SQUARE)
	var show_flow: bool = (sid != StageEnums.EStageId.STAGE_GAME)
	visible = show_flow

	var has_stage_bg: bool = false
	if sid == StageEnums.EStageId.STAGE_LOGIN and _login_view != null:
		has_stage_bg = _login_view.has_bg_sprite
	elif sid == StageEnums.EStageId.STAGE_SELECT_SERVER and _server_view != null:
		_ensure_server_view_bound()
		has_stage_bg = _server_view.has_bg_sprite
	elif sid == StageEnums.EStageId.STAGE_LOBBY and _lobby_view != null:
		_ensure_lobby_view_bound()
		has_stage_bg = _lobby_view.has_bg_sprite
	elif sid == StageEnums.EStageId.STAGE_PREPARE and _prepare_view != null:
		_ensure_prepare_view_bound()
		has_stage_bg = _prepare_view.has_bg_sprite
	elif is_shop_stage and _shop_stage_view != null:
		_ensure_shop_stage_view_bound()
		has_stage_bg = _shop_stage_view.has_bg_sprite
	elif is_square_stage and _lobby_square_view != null:
		_ensure_lobby_square_view_bound()
	elif sid == StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME and _hidden_catch_view != null:
		_ensure_hidden_catch_view_bound()
		has_stage_bg = _hidden_catch_view.has_bg_sprite

	var is_main_lobby: bool = (sid == StageEnums.EStageId.STAGE_LOBBY and not is_shop_stage)
	var is_prepare_stage: bool = (sid == StageEnums.EStageId.STAGE_PREPARE)
	if _backdrop != null:
		_backdrop.visible = show_flow and not has_stage_bg and not is_main_lobby and not is_prepare_stage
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
			_shop_stage_view.sync_preview_from_context(true)
			_shop_stage_view.refresh_balances()
			_shop_stage_view.rebuild_catalog_view()
	elif sid == StageEnums.EStageId.STAGE_LOGIN:
		_sync_login_mode_ui()
	elif sid == StageEnums.EStageId.STAGE_SELECT_SERVER:
		_refresh_server_screen(stage as SelectServerStage)
	elif sid == StageEnums.EStageId.STAGE_LOBBY:
		_refresh_lobby_screen(stage as LobbyStage)
	elif sid == StageEnums.EStageId.STAGE_PREPARE:
		var ps: PrepareStage = stage as PrepareStage
		if ps != null and not _pending_prepare_meta.is_empty():
			if _pending_prepare_meta.has("room_id"):
				ps.room_id = int(_pending_prepare_meta["room_id"])
			if _pending_prepare_meta.has("room_title"):
				ps.room_title = str(_pending_prepare_meta["room_title"])
			if _pending_prepare_meta.has("room_password"):
				ps.room_password = str(_pending_prepare_meta["room_password"])
			if _pending_prepare_meta.has("room_private"):
				ps.room_private = bool(_pending_prepare_meta["room_private"])
			if _pending_prepare_meta.has("room_rule_mode"):
				ps.room_rule_mode = int(_pending_prepare_meta["room_rule_mode"])
			_pending_prepare_meta = {}
		_refresh_prepare_screen(ps)
	elif sid == StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME:
		_refresh_hidden_catch_screen(stage as HiddenCatchGameStage)
	elif sid == StageEnums.EStageId.STAGE_EXCHANGE:
		open_feature_dialog("exchange")
	elif sid == StageEnums.EStageId.STAGE_MAGIC_BOOK_MARKET or sid == StageEnums.EStageId.STAGE_USER_MARKET:
		open_feature_dialog("user_market")

	_sync_main_wnd_stage(stage)


func _sync_main_wnd_stage(stage: Stage) -> void:
	if main_wnd == null:
		return
	if stage == null:
		main_wnd.sync_external_stage(CAMainWnd.STAGE_ID_NONE, null)
		return
	var sid: int = stage.stage_id
	var stage_view: CAStageBaseView = null
	if sid == StageEnums.EStageId.STAGE_SELECT_SERVER:
		stage_view = _server_view
	elif sid == StageEnums.EStageId.STAGE_LOBBY and not (stage is ShopStageNew):
		stage_view = _lobby_view
	elif sid == StageEnums.EStageId.STAGE_LOBBY_SQUARE or sid == StageEnums.EStageId.STAGE_SQUARE:
		stage_view = _lobby_square_view
	elif sid == StageEnums.EStageId.STAGE_PREPARE:
		stage_view = _prepare_view
	main_wnd.sync_external_stage(sid, stage_view)
	if main_wnd.get_parent() == self:
		move_child(main_wnd, get_child_count() - 1)
		if _fx_overlay != null and _fx_overlay.get_parent() == self:
			move_child(_fx_overlay, get_child_count() - 1)


func _quit_game() -> void:
	var p: Node = get_parent()
	if p != null and p.has_method("request_quit_game"):
		p.call("request_quit_game")
	elif get_tree() != null:
		get_tree().quit()


# @c_ref: sub_5E127D (ca_part1.c:398603), sub_5FCF72 (ca_part1.c:420005)
# GlobalBar exit button (ID 6014) shows CNoticeDlg Yes/No before exiting.
# Note: post-confirm gift/event (sub_695B32) and CCandyDlg (sub_61524F) follow-up dialogs are not yet modeled in AppContext.
func _request_global_exit_confirm() -> void:
	_ensure_main_wnd()
	if window_man_view != null:
		window_man_view.show_confirm_notice_dlg(
			"Bạn có muốn thoát trò chơi không?",
			Callable(self, "_quit_game"),
			Callable(),
			CANoticeDlg.ENoticeLayout.LAYOUT_YES_NO,
			img_lib
		)
	else:
		_quit_game()


# ==============================================================================
# 1. LOGIN SCREEN (Ported 1:1 via LoginStageView -> P1_GFX + P2_UI_CORE + P3_1)
# ==============================================================================
func _build_login_screen() -> void:
	_login_view = LoginStageView.new()
	_login_view.login_requested.connect(_on_login_pressed)
	_login_view.quick_play_requested.connect(_on_quick_play_pressed)
	_login_view.exit_requested.connect(_quit_game)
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
	_server_view.exit_requested.connect(_quit_game)
	_server_view.open_option_requested.connect(func() -> void: open_feature_dialog("option"))
	_server_view.open_guide_requested.connect(func() -> void: open_feature_dialog("guide"))
	_server_view.open_messenger_requested.connect(func() -> void: open_feature_dialog("social"))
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
	_lobby_view.join_room_requested.connect(_join_room_def)
	_lobby_view.open_shop_requested.connect(func() -> void: open_meta_tab_requested.emit(0))
	_lobby_view.open_myroom_requested.connect(func() -> void: open_meta_tab_requested.emit(1))
	_lobby_view.open_shop_stage_requested.connect(func() -> void:
		_open_for_selected_user("Chọn tài khoản vào Siêu thị", func(slot: int) -> void:
			if ctx != null and slot == 1:
				ctx.begin_p2_account_view()
			if router != null:
				router.enter_shop_stage()
		)
	)
	_lobby_view.open_square_requested.connect(func() -> void:
		if router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_LOBBY_SQUARE)
	)
	_lobby_view.open_lan_requested.connect(func() -> void: open_meta_tab_requested.emit(3))
	_lobby_view.practice_requested.connect(_on_practice_pressed)
	_lobby_view.hidden_catch_requested.connect(_on_hidden_catch_pressed)
	_lobby_view.feature_dialog_requested.connect(open_feature_dialog)
	_lobby_view.select_user_requested.connect(func(uname: String) -> void:
		if _lobby_util_dlg != null and not uname.strip_edges().is_empty():
			_lobby_util_dlg.open_select_user(uname, 2)
	)
	_lobby_view.back_to_server_requested.connect(_on_lobby_change_channel_pressed)
	_lobby_view.exit_game_requested.connect(_request_global_exit_confirm)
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
	_lobby_square_view.square_quick_join_requested.connect(_on_quick_play_pressed)
	_lobby_square_view.back_to_lobby_requested.connect(func() -> void:
		if router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_LOBBY)
	)
	_lobby_square_view.open_shop_stage_requested.connect(func() -> void:
		_open_for_selected_user("Chọn tài khoản vào Siêu thị", func(slot: int) -> void:
			if ctx != null and slot == 1:
				ctx.begin_p2_account_view()
			if router != null:
				router.enter_shop_stage()
		)
	)
	_lobby_square_view.feature_dialog_requested.connect(open_feature_dialog)
	_lobby_square_view.back_to_server_requested.connect(_on_lobby_change_channel_pressed)
	_lobby_square_view.exit_game_requested.connect(_request_global_exit_confirm)
	add_child(_lobby_square_view)


func _build_shop_stage_screen() -> void:
	_shop_stage_view = ShopStageView.new()
	_shop_stage_view.visible = false
	_shop_stage_view.buy_item_requested.connect(func(si: ShopItem) -> void:
		if _shop_buy_dlg != null:
			_ensure_shop_buy_dlg_bound()
			_close_hub_dialogs()
			_shop_buy_dlg.open_for_item(si, ShopBuyPresentDlgView.EShopDlgMode.MODE_BUY)
			_sync_scrim_visibility()
	)
	_shop_stage_view.gift_item_requested.connect(func(si: ShopItem) -> void:
		if _shop_buy_dlg != null:
			_ensure_shop_buy_dlg_bound()
			_close_hub_dialogs()
			_shop_buy_dlg.open_for_item(si, ShopBuyPresentDlgView.EShopDlgMode.MODE_PRESENT)
			_sync_scrim_visibility()
	)
	_shop_stage_view.rent_item_requested.connect(func(si: ShopItem) -> void:
		if _shop_buy_dlg != null:
			_ensure_shop_buy_dlg_bound()
			_close_hub_dialogs()
			_shop_buy_dlg.open_for_item(si, ShopBuyPresentDlgView.EShopDlgMode.MODE_RENT)
			_sync_scrim_visibility()
	)
	_shop_stage_view.open_inventory_requested.connect(func() -> void: open_feature_dialog("profile_item"))
	_shop_stage_view.open_special_shop_requested.connect(func() -> void: open_feature_dialog("special_market"))
	_shop_stage_view.open_pet_window_requested.connect(func() -> void: open_feature_dialog("pet"))
	_shop_stage_view.lucky_box_requested.connect(func() -> void: open_feature_dialog("magic_box"))
	_shop_stage_view.charge_cash_requested.connect(func() -> void:
		if _shop_buy_dlg != null:
			_ensure_shop_buy_dlg_bound()
			_close_hub_dialogs()
			_shop_buy_dlg.open_lucci_exchange()
			_sync_scrim_visibility()
	)
	_shop_stage_view.coupon_toggled.connect(func(enabled: bool) -> void:
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("Chế độ Coupon: %s" % ("BẬT" if enabled else "TẮT"))
	)
	_shop_stage_view.notice_requested.connect(func(msg: String) -> void:
		_ensure_shop_buy_dlg_bound()
		if window_man_view != null:
			window_man_view.show_confirm_notice_dlg(msg, Callable(), Callable(), CANoticeDlg.ENoticeLayout.LAYOUT_SINGLE_CLOSE, img_lib)
		elif _fx_overlay != null:
			_fx_overlay.spawn_banner(msg)
	)
	_shop_stage_view.feature_dialog_requested.connect(open_feature_dialog)
	_shop_stage_view.back_to_lobby_requested.connect(func() -> void:
		if router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_LOBBY)
	)
	_shop_stage_view.exit_game_requested.connect(_request_global_exit_confirm)
	add_child(_shop_stage_view)


# ==============================================================================
# 4. PREPARE ROOM SCREEN (800x600 Authentic CPrepareStage View — Prepare / Prepare_HC / PraticePrepare)
# ==============================================================================
func _build_prepare_screen() -> void:
	_prepare_view = PrepareStageView.new()
	_prepare_view.visible = false
	_prepare_view.start_match_requested.connect(_on_start_match_pressed)
	_prepare_view.leave_room_requested.connect(func() -> void:
		if router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_LOBBY)
	)
	_prepare_view.exit_game_requested.connect(_request_global_exit_confirm)
	_prepare_view.open_map_select_requested.connect(_open_map_modal)
	_prepare_view.open_room_info_requested.connect(_open_room_info_modal)
	_prepare_view.random_map_requested.connect(_on_random_map_pressed)
	_prepare_view.mode_changed.connect(_on_mode_selected_by_id)
	_prepare_view.char_selected.connect(_on_prepare_char_selected)
	_prepare_view.char_random_requested.connect(_on_prepare_char_random)
	_prepare_view.char_edit_slot_changed.connect(func(edit_slot: int) -> void:
		_prepare_char_edit_slot = clampi(edit_slot, 0, 1)
		if router != null and router.current_stage is PrepareStage:
			_refresh_prepare_screen(router.current_stage as PrepareStage)
	)
	_prepare_view.team_selected.connect(func(team_id: int, edit_slot: int) -> void:
		if ctx != null and not ctx.room_slot_teams.is_empty():
			var target_slot: int = 1 if (ctx.is_two_player_mode() and edit_slot == 1 and ctx.room_slot_teams.size() > 1) else 0
			_prepare_char_edit_slot = target_slot
			ctx.room_slot_teams[target_slot] = team_id
		if router != null and router.current_stage is PrepareStage:
			_refresh_prepare_screen(router.current_stage as PrepareStage)
	)
	_prepare_view.slot_clicked.connect(_on_prepare_slot_clicked)
	_prepare_view.slot_toggle_requested.connect(_on_prepare_slot_toggle)
	_prepare_view.slot_team_cycle_requested.connect(_on_prepare_slot_team_cycle)
	_prepare_view.pve_difficulty_selected.connect(func(diff: int) -> void:
		if ctx != null:
			ctx.pve_difficulty = clampi(diff, 1, 3)
		if router != null and router.current_stage is PrepareStage:
			_refresh_prepare_screen(router.current_stage as PrepareStage)
	)
	_prepare_view.ai_tier_selected.connect(func(tier: int) -> void:
		if ctx != null:
			ctx.ai_battle_tier = clampi(tier, 1, 5)
			for i_lv: int in range(_ai_slot_levels.size()):
				_ai_slot_levels[i_lv] = ctx.ai_battle_tier
			_sync_ai_levels_to_context()
		if router != null and router.current_stage is PrepareStage:
			_refresh_prepare_screen(router.current_stage as PrepareStage)
	)
	_prepare_view.ai_npc_selected.connect(_on_prepare_ai_npc_selected)
	_prepare_view.practice_dummy_toggled.connect(func() -> void:
		if ctx != null:
			ctx.practice_dummy_enabled = not ctx.practice_dummy_enabled
		if router != null and router.current_stage is PrepareStage:
			_refresh_prepare_screen(router.current_stage as PrepareStage)
	)
	_prepare_view.practice_level_changed.connect(func(slot_idx: int, delta: int) -> void:
		if ctx != null and ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_AI_BATTLE:
			if slot_idx >= 0 and slot_idx < _ai_slot_levels.size():
				_ai_slot_levels[slot_idx] = clampi(_ai_slot_levels[slot_idx] + delta, 1, 5)
		elif slot_idx >= 0 and slot_idx < _practice_bot_levels.size():
			_practice_bot_levels[slot_idx] = clampi(_practice_bot_levels[slot_idx] + delta, 1, 5)
		_sync_ai_levels_to_context()
		if router != null and router.current_stage is PrepareStage:
			_refresh_prepare_screen(router.current_stage as PrepareStage)
	)
	_prepare_view.open_meta_tab_requested.connect(func(tab_idx: int) -> void:
		if tab_idx == 0 and router != null:
			_open_for_selected_user("Chọn tài khoản vào Siêu thị", func(slot: int) -> void:
				if ctx != null and slot == 1:
					ctx.begin_p2_account_view()
				router.enter_shop_stage()
			)
		else:
			open_meta_tab_requested.emit(tab_idx)
	)
	_prepare_view.prepare_chat_sent.connect(_on_prepare_view_chat_sent)
	_prepare_view.feature_dialog_requested.connect(open_feature_dialog)
	add_child(_prepare_view)
	_prepare_root = _prepare_view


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
	# Transparent hit blocker over 800x600 (no ColorRect scrim, preserves _map_modal_backdrop contract)
	_map_modal_backdrop = Control.new()
	_map_modal_backdrop.position = Vector2.ZERO
	_map_modal_backdrop.size = Vector2(800.0, 600.0)
	_map_modal_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_map_modal_backdrop.visible = false
	_map_modal_backdrop.z_index = 60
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


func _build_room_info_modal() -> void:
	_room_info_dlg_view = ModifyRoomInfoDlgView.new()
	_room_info_dlg_view.room_info_applied.connect(_on_room_info_applied)
	_room_info_dlg_view.dialog_closed.connect(_close_room_info_modal)
	add_child(_room_info_dlg_view)


func _build_create_room_modal() -> void:
	# CCreateDlgRenew (ca_part1.c: sub_6172B8, sub_616D92, sub_616F60, sub_61764D, sub_618A1A, sub_618BB7, sub_618EC7)
	# Transparent hit blocker over 800x600 (no ColorRect fill, preserves _create_modal_backdrop Control contract)
	_create_modal_backdrop = Control.new()
	_create_modal_backdrop.position = Vector2.ZERO
	_create_modal_backdrop.size = Vector2(800.0, 600.0)
	_create_modal_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_create_modal_backdrop.visible = false
	_create_modal_backdrop.z_index = 60
	add_child(_create_modal_backdrop)

	# Centered dialog frame (resized to Lobby/Dlg_Creat_Mode_0 or Lobby/Dlg_Creat_Mode native frame size in _layout_create_dialog)
	_create_modal_panel = CAUIPanel.new(5002, Vector2(92.0, 82.0), Vector2(616.0, 436.0))
	_create_modal_panel.draw_fallback_frame = false
	_create_modal_backdrop.add_child(_create_modal_panel)

	# Back overlay (z=1): draws Dlg_Password / Dlg_Password_Mode strictly BEHIND _create_password_edit (sub_6188EF)
	_create_back_overlay = _CreateDlgBackOverlay.new(self)
	_create_modal_panel.add_child(_create_back_overlay)

	# Front overlay (z=15): draws AI Battle corner badge (sub_616B0A), Gametype_On + sub-mode icons/labels (sub_61833F),
	# LB_Img rule/lock icons (sub_616C32), and row/rule/private labels (sub_617F22)
	_create_overlay = _CreateDlgOverlay.new(self)
	_create_modal_panel.add_child(_create_overlay)

	# Game mode buttons 5100..5109 top row (sub_618A1A, x=35, y=65) + 5110..5113 inside card 5109 (sub_618BB7, x=card5109.x+13, y=116+32*i)
	_create_mode_btns.clear()
	for mi: int in range(CREATE_MODE_DEFS.size()):
		var mdef: Dictionary = CREATE_MODE_DEFS[mi]
		var ctrl_id: int = int(mdef["ctrl_id"])
		var mode_id: int = int(mdef["id"])
		var is_group: bool = bool(mdef.get("is_gametype_group", false))
		var msz: Vector2 = Vector2(130.0, 188.0) if mi < 10 else Vector2(104.0, 26.0)
		var short_lbl: String = str(mdef.get("short", mdef["label"]))
		var mbtn := CACtrlButton.new(ctrl_id, Vector2(35.0, 65.0))
		mbtn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		mbtn.no_fallback_draw = true
		mbtn.hover_sound_wave = "Bt_r_Default"
		mbtn.click_sound_wave = "Bt_c_Pop"
		mbtn.tooltip_text = str(mdef["label"])
		mbtn.z_index = (10 - mi) if mi < 10 else 12
		mbtn.bind_sprite(null, [], Vector2(35.0, 65.0), short_lbl, msz, "blue", false)
		mbtn.add_theme_font_size_override("font_size", 9)
		if is_group:
			# C++ sub_617BE3 L439820-439827: clicking 5109 (Gametype_bt01) selects 5110 (Survival)
			mbtn.pressed.connect(func() -> void: _select_create_mode(GameplayEnums.EGameMode.MODE_SURVIVAL))
		else:
			var cap_mode: int = mode_id
			mbtn.pressed.connect(func() -> void: _select_create_mode(cap_mode))
		mbtn.mouse_entered.connect(func() -> void:
			if _create_overlay != null:
				_create_overlay.queue_redraw()
		)
		mbtn.mouse_exited.connect(func() -> void:
			if _create_overlay != null:
				_create_overlay.queue_redraw()
		)
		mbtn.button_down.connect(func() -> void:
			if _create_overlay != null:
				_create_overlay.queue_redraw()
		)
		mbtn.button_up.connect(func() -> void:
			if _create_overlay != null:
				_create_overlay.queue_redraw()
		)
		_create_modal_panel.add_child(mbtn)
		_create_mode_btns.append(mbtn)

	# Room Title Edit 5003: sub_616D92 (173, 279, 400, 19) / sub_616F60 (235, 279, 400, 19), max_len=22
	_create_title_edit = CACtrlEdit.new(5003, 22, false)
	_create_title_edit.no_fallback_draw = true
	_create_title_edit.z_index = 16
	_create_title_edit.set_orig_rect(173.0, 279.0, 400.0, 19.0)
	_create_title_edit.text = "Phòng Boom Vui Vẻ!"
	_create_title_edit.apply_orig_style(false, 10)
	_create_title_edit.text_changed.connect(func(_nt: String) -> void: _sync_create_ok_enabled())
	_create_title_edit.text_submitted.connect(func(_nt: String) -> void: _confirm_create_room())
	_create_modal_panel.add_child(_create_title_edit)

	# Rule Checkboxes / Radios 5000=Manner (171,304), 5001=Free (306,304), 5002=Random (441,304)
	# Empty caption on toggle: LB_Img icons (sub_616C32) + outlined labels (sub_617F22) are rendered by _CreateDlgOverlay
	_create_rule_toggles.clear()
	var rule_specs: Array[Dictionary] = [
		{"id": 5000, "rule": 1, "x": 171.0, "y": 304.0, "tip": "Lịch sự"},
		{"id": 5001, "rule": 0, "x": 306.0, "y": 304.0, "tip": "Tự do"},
		{"id": 5002, "rule": 2, "x": 441.0, "y": 304.0, "tip": "Ngẫu nhiên"},
	]
	for rspec: Dictionary in rule_specs:
		var rtog := CACtrlToggle.new(int(rspec["id"]), CACtrlToggle.EToggleMode.MODE_RADIO, "", int(rspec["rule"]) == _create_rule_mode)
		rtog.no_fallback_draw = true
		rtog.z_index = 16
		rtog.group_id = 5000
		rtog.tooltip_text = str(rspec["tip"])
		rtog.set_orig_pos(float(rspec["x"]), float(rspec["y"]))
		var cap_rule: int = int(rspec["rule"])
		rtog.toggled_state.connect(func(is_on: bool) -> void:
			if is_on:
				_create_rule_mode = cap_rule
		)
		_create_modal_panel.add_child(rtog)
		_create_rule_toggles.append(rtog)
	for rtog: CACtrlToggle in _create_rule_toggles:
		rtog.set_radio_peers(_create_rule_toggles)

	# Private Room CheckBox 5004: sub_616D92 (171, 331) / sub_616F60 (233, 331)
	_create_pwd_toggle = CACtrlToggle.new(5004, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "", false)
	_create_pwd_toggle.no_fallback_draw = true
	_create_pwd_toggle.z_index = 16
	_create_pwd_toggle.tooltip_text = "Khóa phòng bằng mật khẩu"
	_create_pwd_toggle.set_orig_pos(171.0, 331.0)
	_create_pwd_toggle.toggled_state.connect(func(is_priv: bool) -> void:
		_sync_create_password_visibility(is_priv, true)
	)
	_create_modal_panel.add_child(_create_pwd_toggle)

	# Password Edit 5005: sub_616D92 (379, 331, 200, 19) / sub_616F60 (474, 331, 162, 19), max_len=8, secret=true
	# Hidden when Private Room checkbox is unchecked (sub_617DA5 L439961/L439972 & sub_618EC7 L440795)
	_create_password_edit = CACtrlEdit.new(5005, 8, true)
	_create_password_edit.no_fallback_draw = true
	_create_password_edit.z_index = 16
	_create_password_edit.set_orig_rect(379.0, 331.0, 200.0, 19.0)
	_create_password_edit.editable = false
	_create_password_edit.visible = false
	_create_password_edit.apply_orig_style(false, 10)
	_create_password_edit.text_submitted.connect(func(_nt: String) -> void: _confirm_create_room())
	_create_modal_panel.add_child(_create_password_edit)

	# OK Button id=1 (201, 378) & Cancel Button id=2 (316, 378) matching sub_616D92 / sub_618CD0
	_create_ok_btn = CACtrlButton.new(1, Vector2(201.0, 378.0))
	_create_ok_btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_create_ok_btn.no_fallback_draw = true
	_create_ok_btn.z_index = 16
	_create_ok_btn.hover_sound_wave = "Bt_r_Default"
	_create_ok_btn.click_sound_wave = ""
	_create_ok_btn.bind_sprite(null, [], Vector2(201.0, 378.0), "ĐỒNG Ý", Vector2(98.0, 30.0), "gold", true)
	_create_ok_btn.pressed.connect(_confirm_create_room)
	_create_modal_panel.add_child(_create_ok_btn)

	_create_cancel_btn = CACtrlButton.new(2, Vector2(316.0, 378.0))
	_create_cancel_btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_create_cancel_btn.no_fallback_draw = true
	_create_cancel_btn.z_index = 16
	_create_cancel_btn.hover_sound_wave = "Bt_r_Default"
	_create_cancel_btn.click_sound_wave = "Bt_c_Cancle"
	_create_cancel_btn.bind_sprite(null, [], Vector2(316.0, 378.0), "HỦY BỎ", Vector2(98.0, 30.0), "red", true)
	_create_cancel_btn.pressed.connect(_close_create_modal)
	_create_modal_panel.add_child(_create_cancel_btn)

	_layout_create_dialog()
	_select_create_mode(GameplayEnums.EGameMode.MODE_NORMAL)


func _is_create_event_mode_active(_slot_idx: int) -> bool:
	# C++ sub_618A1A L440581-440586: event modes 5100..5105 are hidden unless explicitly active on server
	return false


func _has_active_create_event_mode() -> bool:
	for ei: int in range(6):
		if _is_create_event_mode_active(ei):
			return true
	return false


func _load_lobby_dialog_res(rel_path: String) -> CAImageResource:
	if img_lib == null:
		return null
	var res: CAImageResource = img_lib.load_sprite(rel_path)
	if res == null or not res.is_valid():
		res = img_lib.load_static_bitmap(rel_path)
	return res if (res != null and res.is_valid()) else null


func _resolve_create_dialog_bg(is_wide: bool) -> CAImageResource:
	if img_lib == null:
		return null
	# Discover actual Lobby/Dlg_Creat* assets on disk (IDA's aLobbyDlgCreatM vs aLobbyDlgCreatM_0):
	#   4-card standard (sub_616D92): narrower dialog (~615px wide)
	#   5-card event    (sub_616F60): wider dialog (~740px wide, +125px for 5th card)
	var lobby_entries: Array[String] = img_lib.list_entries("Lobby", "fx")
	var creat_hits: Array[Dictionary] = []
	for ename: String in lobby_entries:
		var low: String = ename.to_lower()
		if low.begins_with("dlg_creat"):
			var rpath: String = "Lobby/" + ename
			var res: CAImageResource = _load_lobby_dialog_res(rpath)
			if res != null:
				var sz: Vector2 = res.get_frame_size(0)
				if sz.x >= 400.0 and sz.y >= 250.0:
					creat_hits.append({"path": rpath, "res": res, "w": sz.x, "h": sz.y})
	if not creat_hits.is_empty():
		var target_w: float = 740.0 if is_wide else 615.0
		var best: Dictionary = creat_hits[0]
		var best_diff: float = absf(float(best["w"]) - target_w)
		for hit: Dictionary in creat_hits:
			var diff: float = absf(float(hit["w"]) - target_w)
			if diff < best_diff:
				best = hit
				best_diff = diff
		return best["res"] as CAImageResource

	# Fallback to CAUISkinRegistry candidates (also covers older Dlg_LB-NMCreate/MMCreate packs)
	var cands: Array = CAUISkinRegistry.get_dialog_backgrounds("create_room_wide" if is_wide else "create_room")
	var fallback_res: CAImageResource = img_lib.load_sprite_candidates(cands)
	if fallback_res == null or not fallback_res.is_valid():
		fallback_res = img_lib.load_static_bitmap_candidates(cands)
	return fallback_res if (fallback_res != null and fallback_res.is_valid()) else null


func _resolve_create_password_bg(is_wide: bool) -> CAImageResource:
	if img_lib == null:
		return null
	# Discover actual Lobby/Dlg_Password* assets on disk (aLobbyDlgPasswo vs aLobbyDlgPasswo_0):
	#   4-card (sub_616D92, x=376, edit_w=200): wider password box (~206px)
	#   5-card (sub_616F60, x=469, edit_w=162): narrower password box (~168px)
	var lobby_entries: Array[String] = img_lib.list_entries("Lobby", "fx")
	var pwd_hits: Array[Dictionary] = []
	for ename: String in lobby_entries:
		var low: String = ename.to_lower()
		if low.begins_with("dlg_pass"):
			var rpath: String = "Lobby/" + ename
			var res: CAImageResource = _load_lobby_dialog_res(rpath)
			if res != null:
				var sz: Vector2 = res.get_frame_size(0)
				if sz.x > 0.0 and sz.y > 0.0:
					pwd_hits.append({"path": rpath, "res": res, "w": sz.x})
	if not pwd_hits.is_empty():
		var target_w: float = 168.0 if is_wide else 206.0
		var best: Dictionary = pwd_hits[0]
		var best_diff: float = absf(float(best["w"]) - target_w)
		for hit: Dictionary in pwd_hits:
			var diff: float = absf(float(hit["w"]) - target_w)
			if diff < best_diff:
				best = hit
				best_diff = diff
		return best["res"] as CAImageResource

	var cands: Array = CAUISkinRegistry.get_dialog_backgrounds("create_password_mode" if is_wide else "create_password")
	var fallback_res: CAImageResource = img_lib.load_sprite_candidates(cands)
	if fallback_res == null or not fallback_res.is_valid():
		fallback_res = img_lib.load_static_bitmap_candidates(cands)
	return fallback_res if (fallback_res != null and fallback_res.is_valid()) else null


func _layout_create_dialog() -> void:
	# C++ sub_61764D + sub_618A1A + sub_618BB7:
	#   this[4009] == 0 (4-card standard): aLobbyDlgCreatM_0 + sub_616D92
	#   this[4009] == 1 (5-card event):    aLobbyDlgCreatM   + sub_616F60
	_create_is_wide_layout = _has_active_create_event_mode()
	var has_create_bg: bool = false
	if _create_modal_panel != null and img_lib != null:
		var bg_res: CAImageResource = _resolve_create_dialog_bg(_create_is_wide_layout)
		if bg_res != null and bg_res.is_valid():
			_create_modal_panel.set_bg_image(bg_res, true)
			has_create_bg = true
			var csz: Vector2 = bg_res.get_frame_size(0)
			if csz.x > 0.0 and csz.y > 0.0:
				_create_modal_panel.size = csz
				_create_modal_panel.position = Vector2(roundf((800.0 - csz.x) * 0.5), roundf((600.0 - csz.y) * 0.5))
	if _create_title_edit != null:
		_create_title_edit.apply_orig_style(has_create_bg, 10)
	if _create_password_edit != null:
		_create_password_edit.apply_orig_style(has_create_bg, 10)

	# Top row 5100..5109 (sub_618A1A): start at x=35, y=65; save gametype_card_x BEFORE advancing cur_x by (width - 5)
	var cur_x: float = 35.0
	var gametype_card_x: float = 35.0
	for mi: int in range(mini(10, _create_mode_btns.size())):
		var mbtn: CACtrlButton = _create_mode_btns[mi]
		var is_vis: bool = (mi >= 6) or _is_create_event_mode_active(mi)
		mbtn.visible = is_vis
		mbtn.z_index = 10 - mi
		if is_vis:
			gametype_card_x = cur_x
			mbtn.set_orig_pos(cur_x, 65.0)
			var card_w: float = mbtn.size.x if (mbtn.has_orig_sprite and mbtn.size.x > 0.0) else 130.0
			cur_x += maxf(24.0, card_w - 5.0)

	# Right-column sub-mode buttons 5110..5113 (sub_618BB7): placed INSIDE card 5109 at x = card5109.x + 13, y = 116 + 32*ri
	for ri: int in range(4):
		var btn_idx: int = 10 + ri
		if btn_idx >= _create_mode_btns.size():
			break
		var rbtn: CACtrlButton = _create_mode_btns[btn_idx]
		rbtn.visible = true
		rbtn.z_index = 12
		rbtn.set_orig_pos(gametype_card_x + 13.0, 116.0 + 32.0 * float(ri))

	_sync_create_layout_coords(_create_is_wide_layout)
	if _create_back_overlay != null:
		_create_back_overlay.queue_redraw()
	if _create_overlay != null:
		_create_overlay.queue_redraw()


func _sync_create_layout_coords(is_wide: bool) -> void:
	# Exact C++ coordinates: sub_616D92 (4-card) vs sub_616F60 (5-card wide)
	if _create_title_edit != null:
		_create_title_edit.set_orig_rect(235.0 if is_wide else 173.0, 279.0, 400.0, 19.0)
	if _create_rule_toggles.size() >= 3:
		_create_rule_toggles[0].set_orig_pos(233.0 if is_wide else 171.0, 304.0)
		_create_rule_toggles[1].set_orig_pos(403.0 if is_wide else 306.0, 304.0)
		_create_rule_toggles[2].set_orig_pos(538.0 if is_wide else 441.0, 304.0)
	if _create_pwd_toggle != null:
		_create_pwd_toggle.set_orig_pos(233.0 if is_wide else 171.0, 331.0)
	if _create_password_edit != null:
		_create_password_edit.set_orig_rect(474.0 if is_wide else 379.0, 331.0, 162.0 if is_wide else 200.0, 19.0)
	if _create_ok_btn != null:
		_create_ok_btn.set_orig_pos(263.0 if is_wide else 201.0, 378.0)
	if _create_cancel_btn != null:
		_create_cancel_btn.set_orig_pos(378.0 if is_wide else 316.0, 378.0)


func _sync_create_password_visibility(is_priv: bool, focus_if_shown: bool = false) -> void:
	# C++ sub_617DA5 L439951-439978: hide & clear password edit when unchecked; show & focus when checked
	if _create_password_edit != null:
		_create_password_edit.visible = is_priv
		_create_password_edit.editable = is_priv
		if not is_priv:
			_create_password_edit.text = ""
		elif focus_if_shown and _create_modal_backdrop != null and _create_modal_backdrop.visible:
			_create_password_edit.grab_focus()
	if _create_back_overlay != null:
		_create_back_overlay.queue_redraw()
	if _create_overlay != null:
		_create_overlay.queue_redraw()


func _sync_create_ok_enabled() -> void:
	# C++ sub_616ABD L439024-439042: disable OK button when room title is empty
	if _create_ok_btn == null or _create_title_edit == null:
		return
	_create_ok_btn.disabled = _create_title_edit.text.strip_edges().is_empty()


func _update_create_rule_availability() -> void:
	# C++ sub_617593 (ca_part1.c:439494-439526) & sub_975343 (ca_part2.c:252380-252391):
	#   PvE (Monster/MonsterS2/RPG): only 5000 (Manner) enabled; auto-select Manner
	#   Normal: 5000 (Manner), 5001 (Free), 5002 (Random) all enabled
	#   Other PvP (AI Battle, Survival, Hedgehog, Captain, TimeBomb, events): 5000 & 5001 enabled, 5002 disabled
	if _create_rule_toggles.size() < 3:
		return
	var tog_manner: CACtrlToggle = _create_rule_toggles[0]
	var tog_free: CACtrlToggle = _create_rule_toggles[1]
	var tog_random: CACtrlToggle = _create_rule_toggles[2]
	var is_pve: bool = (
		_create_selected_mode == GameplayEnums.EGameMode.MODE_MONSTER
		or _create_selected_mode == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2
		or _create_selected_mode == GameplayEnums.EGameMode.MODE_RPG
	)
	var is_normal: bool = (_create_selected_mode == GameplayEnums.EGameMode.MODE_NORMAL)
	if is_pve:
		tog_manner.set_enabled(true)
		tog_free.set_enabled(false)
		tog_random.set_enabled(false)
		_create_rule_mode = 1
		tog_manner.set_checked(true, false)
	elif is_normal:
		tog_manner.set_enabled(true)
		tog_free.set_enabled(true)
		tog_random.set_enabled(true)
	else:
		tog_manner.set_enabled(true)
		tog_free.set_enabled(true)
		tog_random.set_enabled(false)
		if _create_rule_mode == 2:
			_create_rule_mode = 0
			tog_free.set_checked(true, false)


static func _is_create_gametype_submode(mode_id: int) -> bool:
	return (
		mode_id == GameplayEnums.EGameMode.MODE_SURVIVAL
		or mode_id == GameplayEnums.EGameMode.MODE_HEDGEHOG
		or mode_id == GameplayEnums.EGameMode.MODE_CAPTAIN
		or mode_id == GameplayEnums.EGameMode.MODE_TIME_BOMB
	)


func _is_selectable_in_create_dlg(mode_id: int) -> bool:
	if mode_id == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
		return true
	for mi: int in range(mini(_create_mode_btns.size(), CREATE_MODE_DEFS.size())):
		if not _create_mode_btns[mi].visible:
			continue
		if int(CREATE_MODE_DEFS[mi]["id"]) == mode_id:
			return true
	return false


func _select_create_mode(mode_id: int) -> void:
	_create_selected_mode = mode_id
	var is_sub: bool = _is_create_gametype_submode(mode_id)
	for mi: int in range(mini(_create_mode_btns.size(), CREATE_MODE_DEFS.size())):
		var btn: CACtrlButton = _create_mode_btns[mi]
		var mdef: Dictionary = CREATE_MODE_DEFS[mi]
		var is_sel: bool = false
		if bool(mdef.get("is_gametype_group", false)):
			# C++ sub_617BE3: card 5109 (Gametype_bt01) stays selected whenever any of 5110..5113 is selected
			is_sel = is_sub
		elif int(mdef["ctrl_id"]) == 5107:
			is_sel = (mode_id == GameplayEnums.EGameMode.MODE_MONSTER or mode_id == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2)
		else:
			is_sel = (int(mdef["id"]) == mode_id)
		btn.set_selected(is_sel)
		btn.modulate = Color.WHITE
	_update_create_rule_availability()
	if _create_back_overlay != null:
		_create_back_overlay.queue_redraw()
	if _create_overlay != null:
		_create_overlay.queue_redraw()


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
			return "Tổ đội PvE 4 ô + Bảng Boss & Độ khó"
		PrepareStage.LAYOUT_AI_BATTLE:
			return "Đấu Máy AI 2 phe (Đỏ vs Xanh)"
		PrepareStage.LAYOUT_LADDER:
			return "Đấu Hạng Ladder 3 ô"
		PrepareStage.LAYOUT_PRACTICE:
			return "Phòng Tập Luyện cá nhân + Bot tập"
		PrepareStage.LAYOUT_HIDDEN_CATCH:
			return "Truy Tìm Ẩn Số (Prepare_HC)"
		_:
			return "Đấu PvP 8 ô (2×4) + 8 màu đội gốc"


func _update_create_layout_preview() -> void:
	if _create_overlay != null:
		_create_overlay.queue_redraw()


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
	_server_view.selected_idx = clampi(_server_selected_idx, 0, _server_defs.size() - 1) if _server_selected_idx >= 0 else -1
	_server_view.refresh_assets()


func _refresh_lobby_screen(stage: LobbyStage) -> void:
	if stage == null or ctx == null or _lobby_view == null:
		return

	var ch_id: int = ctx.channel_cache.selected_channel_id
	var ch_info: ChannelInfo = ctx.channel_cache.get_channel(ch_id)
	var ch_name: String = ch_info.channel_name if ch_info != null else "Kênh Tự Do 01"
	var ch_type: int = ch_info.channel_type if ch_info != null else StageEnums.EChannelType.CHANNEL_FREE
	if stage.room_list.is_empty():
		stage.room_list = _get_mock_rooms_for_channel(ch_id)

	var lvl: int = ctx.user_dynamic_info.level if ctx.user_dynamic_info != null else 1
	var cur_exp: int = ctx.user_dynamic_info.exp if ctx.user_dynamic_info != null else 0
	var req_exp: int = ctx.user_dynamic_info.get_required_exp_for_next_level() if ctx.user_dynamic_info != null else 200
	var exp_permille: int = clampi(int(cur_exp * 1000 / maxi(1, req_exp)), 0, 999)
	var equipped_id_deco: int = 0
	var active_ld: Dictionary = ctx.get_active_cosmetic_loadout()
	var id_spec_own: Dictionary = active_ld.get("id_deco", {}) as Dictionary
	if not id_spec_own.is_empty():
		var tpl_own: String = str(id_spec_own.get("resolved_template", id_spec_own.get("template", "")))
		var num_str: String = ""
		for ci_o: int in range(tpl_own.length() - 1, -1, -1):
			var ch_o: String = tpl_own[ci_o]
			if ch_o >= "0" and ch_o <= "9":
				num_str = ch_o + num_str
			elif not num_str.is_empty():
				break
		if not num_str.is_empty():
			equipped_id_deco = int(num_str)
	var own_account: Dictionary = {
		"name": ctx.player_name,
		"level": lvl,
		"exp_permille": exp_permille,
		"id_deco": equipped_id_deco,
		"rank_icon": int(active_ld.get("rank_icon", 1)),
		"two_player": ctx.is_two_player_mode(),
		"p2_name": ctx.player2_name,
		"p2_level": lvl,
		"p2_exp_permille": exp_permille,
	}

	# Channel users: use ONLY real stage.lobby_users (or local logged-in user(s) when solo offline; never dump friends list)
	var all_users: Array[Dictionary] = []
	var guild_users: Array[Dictionary] = []
	var my_guild: String = ctx.active_guild_name.strip_edges()
	if not stage.lobby_users.is_empty():
		for u_raw: Dictionary in stage.lobby_users:
			var u_copy: Dictionary = u_raw.duplicate()
			all_users.append(u_copy)
			var u_guild: String = str(u_copy.get("guild", "")).strip_edges()
			if not my_guild.is_empty() and u_guild == my_guild:
				guild_users.append(u_copy)
	elif not ctx.player_name.strip_edges().is_empty():
		var p1_entry: Dictionary = {
			"name": ctx.player_name,
			"level": lvl,
			"in_room": false,
			"guild": my_guild,
			"id_deco": int(own_account.get("id_deco", 0)),
			"rank_icon": int(own_account.get("rank_icon", 0)),
		}
		all_users.append(p1_entry)
		if not my_guild.is_empty():
			guild_users.append(p1_entry)
		if ctx.is_two_player_mode() and not ctx.player2_name.strip_edges().is_empty():
			all_users.append({
				"name": ctx.player2_name,
				"level": lvl,
				"in_room": false,
				"guild": "",
			})
		for mu: Dictionary in _get_mock_lobby_users():
			if str(mu.get("name", "")) == ctx.player_name:
				continue
			all_users.append(mu)
			var mu_guild: String = str(mu.get("guild", "")).strip_edges()
			if not my_guild.is_empty() and mu_guild == my_guild:
				guild_users.append(mu)

	var notice_txt: String = ""
	if ctx.event_config != null:
		var act_evs: Array[Dictionary] = ctx.event_config.get_active_events()
		if not act_evs.is_empty():
			var ev_names: PackedStringArray = PackedStringArray()
			for ev: Dictionary in act_evs:
				ev_names.append(str(ev.get("title", ev.get("name", ""))))
			notice_txt = ", ".join(ev_names)

	_lobby_view.set_channel_type(ch_type)
	_lobby_view.set_notice_text(notice_txt)
	_lobby_view.set_lobby_data(ch_name, own_account, stage.get_visible_rooms())
	_lobby_view.set_lobby_users(all_users, guild_users)


func _get_mock_rooms_for_channel(channel_id: int) -> Array[Dictionary]:
	if not _mock_rooms_loaded:
		_mock_rooms_loaded = true
		if FileAccess.file_exists("res://data/mock_rooms.json"):
			var f: FileAccess = FileAccess.open("res://data/mock_rooms.json", FileAccess.READ)
			if f != null:
				var parsed: Variant = JSON.parse_string(f.get_as_text())
				if parsed is Dictionary and (parsed as Dictionary).get("channels", null) is Dictionary:
					_mock_rooms_by_channel = (parsed as Dictionary)["channels"]
	var out: Array[Dictionary] = []
	var raw: Variant = _mock_rooms_by_channel.get(str(channel_id), null)
	if raw is Array:
		for item: Variant in (raw as Array):
			if item is Dictionary:
				out.append((item as Dictionary).duplicate(true))
	return out


func _get_mock_lobby_users() -> Array[Dictionary]:
	if not _mock_lobby_users_loaded:
		_mock_lobby_users_loaded = true
		if FileAccess.file_exists("res://data/mock_lobby_users.json"):
			var f: FileAccess = FileAccess.open("res://data/mock_lobby_users.json", FileAccess.READ)
			if f != null:
				var parsed: Variant = JSON.parse_string(f.get_as_text())
				if parsed is Dictionary and (parsed as Dictionary).get("users", null) is Array:
					for item: Variant in ((parsed as Dictionary)["users"] as Array):
						if item is Dictionary:
							_mock_lobby_users.append((item as Dictionary).duplicate(true))
	var out: Array[Dictionary] = []
	for u: Dictionary in _mock_lobby_users:
		out.append(u.duplicate(true))
	return out


func _sync_mode_map_catalog(stage: PrepareStage = null) -> Array[String]:
	var mode_id: int = ctx.selected_game_mode if ctx != null else GameplayEnums.EGameMode.MODE_NORMAL
	var mode_changed: bool = (mode_id != _last_synced_mode_id)
	_last_synced_mode_id = mode_id
	var mode_maps: Array[String] = CAOrigUI.get_maps_for_mode(mode_id, available_maps, true)
	if ctx != null and ctx.map_select_dlg != null:
		ctx.map_select_dlg.load_filtered_catalog(mode_maps, available_maps, mode_id)
	if stage != null and stage.map_select_dialog != null:
		stage.map_select_dialog.load_filtered_catalog(mode_maps, available_maps, mode_id)
	if ctx != null:
		var cur_m: String = ctx.selected_map_name
		var in_avail: bool = _has_map_name_ci(available_maps, cur_m)
		var in_mode: bool = _has_map_name_ci(mode_maps, cur_m)
		if cur_m.is_empty() or (not available_maps.is_empty() and not in_avail) or (mode_changed and not mode_maps.is_empty() and not in_mode):
			var def_m: String = CAOrigUI.get_default_map_for_mode(mode_id, available_maps)
			if not def_m.is_empty():
				ctx.selected_map_name = def_m
	return mode_maps


static func _has_map_name_ci(maps: Array[String], target: String) -> bool:
	if target.is_empty():
		return false
	var low: String = target.to_lower()
	for m: String in maps:
		if m.to_lower() == low:
			return true
	return false


func _sync_ai_levels_from_context() -> void:
	if ctx == null:
		return
	for i_ai: int in range(mini(_ai_slot_levels.size(), ctx.ai_slot_levels.size())):
		_ai_slot_levels[i_ai] = clampi(ctx.ai_slot_levels[i_ai], 1, 5)
	for i_pr: int in range(mini(_practice_bot_levels.size(), ctx.practice_bot_levels.size())):
		_practice_bot_levels[i_pr] = clampi(ctx.practice_bot_levels[i_pr], 1, 5)


func _sync_ai_levels_to_context() -> void:
	if ctx == null:
		return
	for i_ai: int in range(mini(_ai_slot_levels.size(), ctx.ai_slot_levels.size())):
		ctx.ai_slot_levels[i_ai] = clampi(_ai_slot_levels[i_ai], 1, 5)
	for i_pr: int in range(mini(_practice_bot_levels.size(), ctx.practice_bot_levels.size())):
		ctx.practice_bot_levels[i_pr] = clampi(_practice_bot_levels[i_pr], 1, 5)


func _refresh_prepare_screen(stage: PrepareStage) -> void:
	if stage == null or ctx == null:
		return
	_sync_ai_levels_from_context()
	var layout: int = stage.configure_for_mode(ctx.selected_game_mode)
	if not stage.active_bgm.is_empty():
		ctx.request_stage_bgm(stage.active_bgm)
	_sync_mode_map_catalog(stage)
	var is_2p: bool = ctx.is_two_player_mode()
	var human_count: int = 2 if is_2p else 1
	if not is_2p:
		_prepare_char_edit_slot = 0
	stage.selected_map_name = ctx.selected_map_name

	# Reset slot occupancy cleanly according to the active mode layout & 1P/2P count
	var prev_occupied: Array[bool] = []
	for s_i in range(8):
		prev_occupied.append(bool(stage.slots[s_i].get("occupied", false)) if s_i < stage.slots.size() else false)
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
	elif layout == PrepareStage.LAYOUT_HIDDEN_CATCH:
		var hc_max: int = 1 if ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE else 4
		var hc_humans: int = mini(human_count, hc_max)
		ctx.room_bot_count = clampi(ctx.room_bot_count, 0, maxi(0, hc_max - hc_humans))
		stage.occupy_slot(0, 1, GameplayEnums.ETeamColor.TEAM_RED)
		stage.set_slot_ready(0, true)
		if is_2p and hc_max >= 2:
			stage.occupy_slot(1, 2, GameplayEnums.ETeamColor.TEAM_BLUE)
			stage.set_slot_ready(1, true)
		for s_idx in range(hc_humans, hc_max):
			if (s_idx - hc_humans) < ctx.room_bot_count:
				stage.occupy_slot(s_idx, 100 + s_idx, GameplayEnums.ETeamColor.TEAM_BLUE)
				stage.set_slot_ready(s_idx, true)
	elif layout == PrepareStage.LAYOUT_AI_BATTLE:
		ctx.ai_ally_count = clampi(ctx.ai_ally_count, 0, 4 - human_count)
		ctx.sync_ai_enemy_slots_from_count()
		ctx.ai_enemy_count = ctx.get_active_ai_enemy_count()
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
			var enemy_slot_i: int = e_idx - 4
			if enemy_slot_i < ctx.ai_enemy_slot_enabled.size() and ctx.ai_enemy_slot_enabled[enemy_slot_i]:
				stage.occupy_slot(e_idx, 200 + e_idx, GameplayEnums.ETeamColor.TEAM_BLUE)
				stage.set_slot_ready(e_idx, true)
			else:
				stage.slots[e_idx]["closed"] = true
	elif layout == PrepareStage.LAYOUT_LADDER:
		ctx.room_bot_count = clampi(ctx.room_bot_count, 0 if is_2p else 1, 3 - human_count)
		stage.occupy_slot(0, 1, GameplayEnums.ETeamColor.TEAM_RED)
		stage.set_slot_ready(0, true)
		if is_2p:
			stage.occupy_slot(1, 2, GameplayEnums.ETeamColor.TEAM_BLUE)
			stage.set_slot_ready(1, true)
		for s_idx in range(human_count, 3):
			if (s_idx - human_count) < ctx.room_bot_count:
				stage.occupy_slot(s_idx, 100 + s_idx, GameplayEnums.ETeamColor.TEAM_RED)
				stage.set_slot_ready(s_idx, true)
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
	for s_i in range(8):
		if s_i < stage.slots.size() and prev_occupied[s_i] and not bool(stage.slots[s_i].get("occupied", false)):
			stage.slots[s_i]["closed"] = true

	var priv_sum: Dictionary = ctx.get_privilege_summary()
	stage.apply_context_privileges(priv_sum)
	var rtitle: String = stage.room_title if not stage.room_title.is_empty() else "Phòng Boom Cổ Điển"
	var rid: int = stage.room_id if stage.room_id > 0 else 101
	var mode_tag: String = "2P CÙNG MÁY" if is_2p else "1P"
	var vip_tag: String = "  ★VIP" if bool(priv_sum.get("super_chief", false)) or bool(priv_sum.get("premium", false)) else ""
	var header_text: String = "PHÒNG #%d — %s  [%s • %s%s]" % [rid, rtitle, CAOrigUI.get_mode_vn_name(ctx.selected_game_mode), mode_tag, vip_tag]

	# Build slot entries for PrepareStageView / CASlotViewerView
	var slot_entries: Array[Dictionary] = []
	var p1_level: int = ctx.user_dynamic_info.level if ctx.user_dynamic_info != null else 0
	var hc_single: bool = (ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE)
	for slot_i: int in range(8):
		var sd: Dictionary = stage.slots[slot_i]
		var occupied: bool = bool(sd.get("occupied", false))
		var is_p2_slot: bool = is_2p and slot_i == 1 and not (layout == PrepareStage.LAYOUT_HIDDEN_CATCH and hc_single)
		var slot_team: int = int(sd.get("team", GameplayEnums.ETeamColor.TEAM_BLUE))
		var td: Dictionary = _get_team_def(slot_team)
		if layout == PrepareStage.LAYOUT_HIDDEN_CATCH and hc_single and slot_i >= 1:
			slot_entries.append({"occupied": false, "closed": true, "locked": true})
			continue
		if not occupied:
			var is_locked: bool = bool(sd.get("locked", false))
			var is_closed: bool = bool(sd.get("closed", true)) or is_locked
			slot_entries.append({"occupied": false, "closed": is_closed, "locked": is_locked})
			continue
		var entry: Dictionary = {
			"occupied": true,
			"master": (slot_i == 0),
			"is_p2": is_p2_slot,
			"ready": true,
			"team": slot_team,
			"can_toggle": (slot_i > 0 and not is_p2_slot),
		}
		if slot_i == 0:
			entry["name"] = ctx.player_name
			entry["char_id"] = ctx.selected_character_id
			entry["bot"] = false
			entry["is_ai_npc"] = false
			entry["level"] = p1_level
			entry["grade"] = -1 # TODO_VERIFY: no grade field in UserDynamicInfo
			entry["loadout"] = ctx.get_active_cosmetic_loadout()
			entry["badge"] = "★ CHỦ (%s)" % str(td["short"])
			entry["state_text"] = "★ P1 SẴN SÀNG" if is_2p else "★ SẴN SÀNG"
		elif is_p2_slot:
			entry["name"] = ctx.player2_name
			entry["char_id"] = ctx.selected_character_id_p2
			entry["bot"] = false
			entry["is_ai_npc"] = false
			entry["level"] = 0 # TODO_VERIFY: no P2 level field in AppContext
			entry["grade"] = -1 # TODO_VERIFY: no P2 grade field in AppContext
			entry["loadout"] = ctx.get_p2_cosmetic_loadout()
			entry["badge"] = "P2 • %s ↻" % str(td["short"]) if layout == PrepareStage.LAYOUT_PVP_8 else "NGƯỜI CHƠI 2"
			entry["state_text"] = "★ P2 SẴN SÀNG"
		elif layout == PrepareStage.LAYOUT_AI_BATTLE and slot_i >= 4:
			var enemy_idx: int = slot_i - 4
			var cid_ai: int = ctx.get_ai_enemy_char_id(enemy_idx)
			var ai_lv: int = clampi(_ai_slot_levels[slot_i] if slot_i < _ai_slot_levels.size() else ctx.ai_battle_tier, 1, 5)
			var raw_ai_name: String = CAOrigUI.get_char_vn_name(cid_ai).strip_edges()
			if raw_ai_name.contains("·"):
				var name_parts: PackedStringArray = raw_ai_name.split("·")
				raw_ai_name = name_parts[name_parts.size() - 1].strip_edges()
			if raw_ai_name.is_empty():
				raw_ai_name = CharacterCatalog.get_char_code(cid_ai)
			entry["name"] = raw_ai_name
			entry["char_id"] = cid_ai
			entry["bot"] = true
			entry["is_ai_npc"] = true
			entry["ai_level"] = ai_lv
			entry["level"] = 0
			entry["grade"] = -1
			entry["badge"] = "AI ĐỊCH Lv.%d" % ai_lv
			entry["state_text"] = "ĐỘI TRƯỞNG AI" if enemy_idx == 0 else "MÁY AI #%d" % (enemy_idx + 1)
			entry["can_toggle"] = (ctx.get_active_ai_enemy_count() > 1)
		elif layout == PrepareStage.LAYOUT_PRACTICE:
			var base_idx_p: int = maxi(0, CHAR_IDS.find(ctx.selected_character_id))
			var cid_p: int = CHAR_IDS[(base_idx_p + 1) % CHAR_IDS.size()]
			var p_lv: int = clampi(_practice_bot_levels[slot_i] if slot_i < _practice_bot_levels.size() else 1, 1, 5)
			# @c_ref: ca_part1.c sub_6D679F:585627 (aComputerD -> "Computer%d")
			entry["name"] = "Computer%d" % slot_i
			entry["char_id"] = cid_p
			entry["bot"] = true
			entry["is_ai_npc"] = true
			entry["badge"] = "MÁY TẬP"
			entry["practice_level"] = p_lv
			entry["ai_level"] = p_lv
			entry["level"] = 0
			entry["grade"] = -1
		else:
			var base_idx_b: int = maxi(0, CHAR_IDS.find(ctx.selected_character_id))
			var cid_b: int = CHAR_IDS[(base_idx_b + slot_i) % CHAR_IDS.size()]
			var bot_num: int = maxi(1, slot_i - human_count + 1)
			entry["name"] = CAOrigUI.get_char_vn_name(cid_b)
			entry["char_id"] = cid_b
			entry["bot"] = true
			entry["is_ai_npc"] = false
			entry["level"] = 0
			entry["grade"] = -1
			if layout == PrepareStage.LAYOUT_PVE_4:
				entry["badge"] = "ĐỒNG ĐỘI #%d" % bot_num
			elif layout == PrepareStage.LAYOUT_AI_BATTLE:
				entry["badge"] = "ĐỒNG ĐỘI ĐỎ"
			elif layout == PrepareStage.LAYOUT_HIDDEN_CATCH:
				entry["badge"] = "NGƯỜI CHƠI #%d" % (slot_i + 1)
			else:
				entry["badge"] = "BOT %d • %s ↻" % [bot_num, str(td["short"])]
		stage.sync_slot_metadata(slot_i, str(entry.get("name", "")), int(entry.get("char_id", 0)), slot_i == 0, bool(entry.get("is_ai_npc", false)))
		slot_entries.append(entry)

	# Equipped pet & mode status line
	var pet_name: String = "Chưa đeo Pet"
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
		mode_summary = "Tập luyện 2P (P1 vs P2)" if is_2p else ("Tập luyện: %s" % ("Bot bia Lv.%d" % _practice_bot_levels[1] if ctx.practice_dummy_enabled else "Solo tự do"))
	elif layout == PrepareStage.LAYOUT_HIDDEN_CATCH:
		mode_summary = "Tìm điểm khác 1P" if hc_single else ("Tìm điểm khác %d/4" % (mini(human_count, 4) + ctx.room_bot_count))
	else:
		var h_td: Dictionary = _get_team_def(ctx.room_slot_teams[0])
		if is_2p:
			var p2_td: Dictionary = _get_team_def(ctx.room_slot_teams[1])
			mode_summary = "2P: P1(%s) vs P2(%s)  |  Bot: %d" % [str(h_td["short"]), str(p2_td["short"]), ctx.room_bot_count]
		else:
			mode_summary = "Đội: %s  |  Bot: %d" % [str(h_td["name"]), ctx.room_bot_count]
	var priv_tags: Array = priv_sum.get("tags", []) as Array
	var priv_txt: String = ("  |  %s" % ", ".join(priv_tags)) if not priv_tags.is_empty() else ""
	var status_text: String = "Pet: %s  |  Lucci: %d  |  %s%s" % [pet_name, ctx.item_inventory.lucci_balance, mode_summary, priv_txt]

	var active_char_id: int = ctx.selected_character_id_p2 if (is_2p and _prepare_char_edit_slot == 1) else ctx.selected_character_id
	var p2_team_id: int = ctx.room_slot_teams[1] if ctx.room_slot_teams.size() > 1 else GameplayEnums.ETeamColor.TEAM_BLUE
	if _prepare_view != null:
		_prepare_view.apply_mode_state({
			"mode_id": ctx.selected_game_mode,
			"room_id": rid,
			"room_title": rtitle,
			"room_locked": stage.room_private,
			"room_rule_mode": stage.room_rule_mode,
			"is_master": true,
			"header_text": header_text,
			"status_text": status_text,
			"map_name": ctx.selected_map_name,
			"is_2p": is_2p,
			"char_edit_slot": _prepare_char_edit_slot,
			"active_char_id": active_char_id,
			"p1_char_id": ctx.selected_character_id,
			"p2_char_id": ctx.selected_character_id_p2,
			"host_team": ctx.room_slot_teams[0] if not ctx.room_slot_teams.is_empty() else GameplayEnums.ETeamColor.TEAM_RED,
			"p2_team": p2_team_id,
			"ai_battle_tier": ctx.ai_battle_tier,
			"pve_difficulty": ctx.pve_difficulty,
			"practice_dummy_enabled": ctx.practice_dummy_enabled,
			"slots": slot_entries,
		})


func _on_prepare_char_selected(cid: int, edit_slot: int = -1) -> void:
	if ctx == null:
		return
	var is_2p: bool = ctx.is_two_player_mode()
	var target_slot: int = edit_slot if (edit_slot == 0 or edit_slot == 1) else _prepare_char_edit_slot
	if is_2p and target_slot == 1:
		_prepare_char_edit_slot = 1
		ctx.selected_character_id_p2 = cid
	else:
		_prepare_char_edit_slot = 0
		ctx.selected_character_id = cid
		if ctx.avatar_context != null and ctx.avatar_context.avatar_data != null:
			ctx.avatar_context.avatar_data.char_id = cid
		if ctx.user_dynamic_info != null:
			ctx.user_dynamic_info.selected_character_id = cid
	if router != null and router.current_stage is PrepareStage:
		_refresh_prepare_screen(router.current_stage as PrepareStage)


func _on_prepare_char_random(edit_slot: int = -1) -> void:
	if ctx == null or CHAR_IDS.is_empty():
		return
	var seed_i: int = (router.total_ticks if router != null else 0) + Time.get_ticks_msec()
	var pick: int = CHAR_IDS[abs(seed_i) % CHAR_IDS.size()]
	_on_prepare_char_selected(pick, edit_slot)


func _on_prepare_slot_clicked(slot_idx: int) -> void:
	if ctx == null or router == null or not (router.current_stage is PrepareStage):
		return
	var stage: PrepareStage = router.current_stage as PrepareStage
	var layout: int = PrepareStage.get_layout_for_mode(ctx.selected_game_mode)
	var is_2p: bool = ctx.is_two_player_mode()
	var human_count: int = 2 if is_2p else 1
	var occupied: bool = (slot_idx >= 0 and slot_idx < stage.slots.size() and bool(stage.slots[slot_idx].get("occupied", false)))
	if not occupied:
		_on_prepare_slot_toggle(slot_idx)
		return
	if layout == PrepareStage.LAYOUT_PVP_8 and slot_idx >= 1:
		_on_prepare_slot_team_cycle(slot_idx)
	elif layout == PrepareStage.LAYOUT_PRACTICE and slot_idx == 1 and not is_2p:
		ctx.practice_dummy_enabled = not ctx.practice_dummy_enabled
		if not ctx.practice_dummy_enabled and slot_idx < stage.slots.size():
			stage.slots[slot_idx]["closed"] = true
		_refresh_prepare_screen(stage)
	elif slot_idx >= human_count:
		_on_prepare_slot_toggle(slot_idx)


func _on_prepare_ai_npc_selected(slot_idx: int, char_id: int) -> void:
	if ctx == null or slot_idx < 4 or slot_idx >= 8:
		return
	var enemy_idx: int = slot_idx - 4
	if ctx.set_ai_enemy_char_id(enemy_idx, char_id):
		if router != null and router.current_stage is PrepareStage:
			_refresh_prepare_screen(router.current_stage as PrepareStage)


func _on_prepare_slot_toggle(slot_idx: int) -> void:
	if ctx == null or router == null or not (router.current_stage is PrepareStage):
		return
	var stage: PrepareStage = router.current_stage as PrepareStage
	var layout: int = PrepareStage.get_layout_for_mode(ctx.selected_game_mode)
	var is_2p: bool = ctx.is_two_player_mode()
	var human_count: int = 2 if is_2p else 1
	var occupied: bool = (slot_idx >= 0 and slot_idx < stage.slots.size() and bool(stage.slots[slot_idx].get("occupied", false)))

	# C++ CPrepareStrategyAIBattle (sub_6D3571 / sub_6D3C11):
	# Opening a closed AI slot (4..7) automatically spawns an AI opponent in that slot;
	# closing an occupied AI slot removes that AI (preserving at least 1 active enemy AI).
	if layout == PrepareStage.LAYOUT_AI_BATTLE and slot_idx >= 4 and slot_idx < 8:
		var e_idx: int = slot_idx - 4
		if not occupied:
			ctx.set_ai_enemy_slot_enabled(e_idx, true)
		else:
			var removed: bool = ctx.set_ai_enemy_slot_enabled(e_idx, false)
			if removed:
				if _prepare_view != null:
					_prepare_view.close_ai_npc_selector()
			elif _prepare_view != null:
				_prepare_view.append_chat("Hệ thống", "Cần giữ ít nhất 1 đối thủ AI trong phòng!", CACtrlMsgView.EMsgKind.MSG_SYSTEM)
		_refresh_prepare_screen(stage)
		return

	if not occupied:
		if slot_idx >= 0 and slot_idx < stage.slots.size() and not bool(stage.slots[slot_idx].get("locked", false)):
			stage.toggle_slot_closed(slot_idx)
			_refresh_prepare_screen(stage)
		return

	if layout == PrepareStage.LAYOUT_AI_BATTLE:
		if slot_idx >= human_count and slot_idx < 4:
			ctx.ai_ally_count = maxi(slot_idx - human_count, 0)
	elif layout == PrepareStage.LAYOUT_PVE_4:
		if slot_idx >= human_count and slot_idx < 4:
			ctx.room_bot_count = maxi(slot_idx - human_count, 0)
	elif layout == PrepareStage.LAYOUT_HIDDEN_CATCH:
		if ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH and slot_idx >= human_count and slot_idx < 4:
			ctx.room_bot_count = maxi(slot_idx - human_count, 0)
	elif layout == PrepareStage.LAYOUT_LADDER:
		if slot_idx >= human_count and slot_idx < 3:
			ctx.room_bot_count = maxi(slot_idx - human_count, 0 if is_2p else 1)
	elif layout == PrepareStage.LAYOUT_PRACTICE:
		if slot_idx == 1 and not is_2p:
			ctx.practice_dummy_enabled = not ctx.practice_dummy_enabled
	else:
		if slot_idx >= human_count:
			ctx.room_bot_count = maxi(slot_idx - human_count, 0 if is_2p else 1)
	_refresh_prepare_screen(stage)


func _on_prepare_slot_team_cycle(slot_idx: int) -> void:
	if ctx == null or slot_idx < 0 or slot_idx >= ctx.room_slot_teams.size():
		return
	var layout: int = PrepareStage.get_layout_for_mode(ctx.selected_game_mode)
	if layout != PrepareStage.LAYOUT_PVP_8:
		return
	ctx.room_slot_teams[slot_idx] = _next_team_id(ctx.room_slot_teams[slot_idx])
	if router != null and router.current_stage is PrepareStage:
		_refresh_prepare_screen(router.current_stage as PrepareStage)


func _on_prepare_view_chat_sent(_ch: int, _target: String, msg: String) -> void:
	if ctx == null or _prepare_view == null:
		return
	var clean: String = msg.strip_edges()
	if clean.is_empty():
		return
	var parsed: Dictionary = ctx.chat_cmd.parse(clean)
	if int(parsed.get("command", ChatCommand.CMD_NONE)) != ChatCommand.CMD_NONE:
		_prepare_view.append_chat("Lệnh", str(parsed.get("arg", clean)), CACtrlMsgView.EMsgKind.MSG_SYSTEM)
	else:
		_prepare_view.append_chat(ctx.player_name, clean, CACtrlMsgView.EMsgKind.MSG_NORMAL)
		ctx.guild_msg_mgr.push_message(ctx.player_name, clean, router.total_ticks if router != null else 0)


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
	_ensure_map_dlg_bound()
	var cur_mode: int = ctx.selected_game_mode if ctx != null else GameplayEnums.EGameMode.MODE_NORMAL
	if ctx != null:
		ctx.emit_ui_sound("Bt_c_Pop")
	_map_modal_backdrop.visible = true
	if _map_dlg_view != null:
		_map_dlg_view.set_map_catalog(available_maps)
		_map_dlg_view.open_dialog(ctx.selected_map_name if ctx != null else "", cur_mode)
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


func _open_room_info_modal() -> void:
	if _room_info_dlg_view == null or router == null or not (router.current_stage is PrepareStage):
		return
	_ensure_room_info_dlg_bound()
	var stage: PrepareStage = router.current_stage as PrepareStage
	var cur_mode: int = ctx.selected_game_mode if ctx != null else stage.selected_game_mode
	if _prepare_view != null:
		_prepare_view.close_ai_npc_selector()
	if ctx != null:
		ctx.emit_ui_sound("Bt_c_Pop")
	var rtitle: String = stage.room_title if not stage.room_title.is_empty() else "Phòng Boom Cổ Điển"
	_room_info_dlg_view.open_dialog({
		"mode_id": cur_mode,
		"room_title": rtitle,
		"room_password": stage.room_password,
		"room_private": stage.room_private,
		"rule_mode": stage.room_rule_mode,
	})
	if ctx != null and ctx.window_man != null:
		_room_info_uidialog = _room_info_dlg_view.sim_dialog if _room_info_dlg_view.sim_dialog != null else ModifyRoomInfoDlg.new()
		ctx.window_man.push_dialog(_room_info_uidialog)


func _close_room_info_modal() -> void:
	if _room_info_dlg_view != null:
		_room_info_dlg_view.visible = false
	if ctx != null and ctx.window_man != null and _room_info_uidialog != null:
		ctx.window_man.pop_dialog(_room_info_uidialog)
		_room_info_uidialog = null


func _on_room_info_applied(result: Dictionary) -> void:
	if router == null or not (router.current_stage is PrepareStage):
		return
	var stage: PrepareStage = router.current_stage as PrepareStage
	var new_title: String = str(result.get("title", "")).strip_edges()
	var new_pwd: String = str(result.get("password", ""))
	var new_priv: bool = bool(result.get("is_private", not new_pwd.is_empty()))
	var new_rule: int = clampi(int(result.get("rule_mode", stage.room_rule_mode)), 0, 2)
	var new_mode: int = int(result.get("mode_id", ctx.selected_game_mode if ctx != null else stage.selected_game_mode))

	if not new_title.is_empty():
		stage.room_title = new_title
	stage.room_password = new_pwd if new_priv else ""
	stage.room_private = new_priv
	stage.room_rule_mode = new_rule

	if ctx != null and new_mode != ctx.selected_game_mode:
		ctx.selected_game_mode = new_mode
		stage.configure_for_mode(new_mode)
		if not CAOrigUI.is_map_allowed_for_mode(ctx.selected_map_name, new_mode):
			var def_map: String = CAOrigUI.get_default_map_for_mode(new_mode, available_maps)
			if not def_map.is_empty():
				ctx.selected_map_name = def_map
	_refresh_prepare_screen(stage)


func _open_create_modal() -> void:
	if ctx != null and ctx.channel_cache != null and ctx.channel_cache.selected_channel_id >= 901 and _lobby_util_dlg != null:
		_ensure_feature_hub_bound()
		_lobby_util_dlg.open_create_hidden_catch(false)
		return
	if _create_modal_backdrop == null:
		return
	_ensure_create_modal_bound()
	_layout_create_dialog()
	if ctx != null and _create_title_edit != null:
		_create_title_edit.text = "Phòng của %s" % ctx.player_name
	_sync_create_ok_enabled()
	if _create_pwd_toggle != null:
		_create_pwd_toggle.set_checked(false, false)
	_sync_create_password_visibility(false, false)
	var init_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
	if ctx != null and _is_selectable_in_create_dlg(ctx.selected_game_mode):
		init_mode = ctx.selected_game_mode
	_select_create_mode(init_mode)
	_create_modal_backdrop.visible = true
	if _create_uidialog == null or not (_create_uidialog is CreateDlgRenew):
		_create_uidialog = CreateDlgRenew.new()
	_create_uidialog.create({"id": 5002}, true)
	if ctx != null and ctx.window_man != null:
		ctx.window_man.push_dialog(_create_uidialog)


func _close_create_modal() -> void:
	if _create_modal_backdrop != null:
		_create_modal_backdrop.visible = false
	if ctx != null and ctx.window_man != null and _create_uidialog != null:
		ctx.window_man.pop_dialog(_create_uidialog)
	_create_uidialog = null


func _enter_prepare_stage(meta: Dictionary) -> void:
	_pending_prepare_meta = meta
	var st: Stage = router.enter_stage(StageEnums.EStageId.STAGE_PREPARE)
	if not _pending_prepare_meta.is_empty():
		var ps: PrepareStage = st as PrepareStage
		if ps != null:
			if _pending_prepare_meta.has("room_id"):
				ps.room_id = int(_pending_prepare_meta["room_id"])
			if _pending_prepare_meta.has("room_title"):
				ps.room_title = str(_pending_prepare_meta["room_title"])
			if _pending_prepare_meta.has("room_password"):
				ps.room_password = str(_pending_prepare_meta["room_password"])
			if _pending_prepare_meta.has("room_private"):
				ps.room_private = bool(_pending_prepare_meta["room_private"])
			if _pending_prepare_meta.has("room_rule_mode"):
				ps.room_rule_mode = int(_pending_prepare_meta["room_rule_mode"])
		_pending_prepare_meta = {}
		if ps != null:
			_refresh_prepare_screen(ps)


func _confirm_create_room() -> void:
	if router == null or ctx == null:
		return
	var title: String = _create_title_edit.text.strip_edges() if _create_title_edit != null else "Phòng Mới"
	if title.is_empty():
		return
	var pwd: String = _create_password_edit.text if (_create_password_edit != null and _create_pwd_toggle != null and _create_pwd_toggle.checked) else ""
	var chosen_mode: int = _create_selected_mode
	ctx.emit_ui_sound("Bt_c_Success")
	ctx.selected_game_mode = chosen_mode
	var def_map: String = CAOrigUI.get_default_map_for_mode(chosen_mode, available_maps)
	if not def_map.is_empty():
		ctx.selected_map_name = def_map
	if _create_uidialog == null or not (_create_uidialog is CreateDlgRenew):
		_create_uidialog = CreateDlgRenew.new()
	var dlg: CreateDlgRenew = _create_uidialog as CreateDlgRenew
	dlg.configure(title, chosen_mode, -1, pwd)
	var created_meta: Dictionary = dlg.confirm_create()
	_close_create_modal()
	_enter_prepare_stage({
		"room_id": 200,
		"room_title": str(created_meta.get("title", title)),
		"room_password": pwd,
		"room_private": bool(created_meta.get("has_password", not pwd.is_empty())),
		"room_rule_mode": _create_rule_mode,
	})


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


func _join_room_def(room_def: Dictionary) -> void:
	if router == null or ctx == null or room_def.is_empty():
		return
	ctx.selected_game_mode = int(room_def.get("mode", GameplayEnums.EGameMode.MODE_NORMAL))
	var wanted_map: String = str(room_def.get("map", ""))
	if not wanted_map.is_empty() and available_maps.has(wanted_map):
		ctx.selected_map_name = wanted_map
	if room_def.has("bots"):
		ctx.room_bot_count = int(room_def.get("bots", 1))
	_enter_prepare_stage({
		"room_id": int(room_def.get("id", 1)),
		"room_title": str(room_def.get("title", "")),
	})


func _on_practice_pressed() -> void:
	if _lobby_util_dlg != null and not _lobby_util_dlg.should_skip_practice_prompt():
		_lobby_util_dlg.open_practice_dialog()
		return
	_launch_practice_room()


func _launch_practice_room(cfg: Dictionary = {}) -> void:
	if router == null or ctx == null:
		return
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_PRACTICE
	ctx.room_bot_count = maxi(1, int(cfg.get("bot_count", 1)))
	var map_name: String = str(cfg.get("map_name", ""))
	if not map_name.is_empty() and available_maps.has(map_name):
		ctx.selected_map_name = map_name
	_enter_prepare_stage({
		"room_id": 999,
		"room_title": "Phòng Tập Luyện",
	})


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
	var cur_ps: PrepareStage = router.current_stage as PrepareStage if (router != null and router.current_stage is PrepareStage) else null
	_sync_mode_map_catalog(cur_ps)
	var seed_i: int = (router.total_ticks if router != null else 0) + Time.get_ticks_msec()
	var chosen: String = ctx.map_select_dlg.select_random(seed_i)
	if not chosen.is_empty():
		ctx.selected_map_name = chosen
		if cur_ps != null:
			cur_ps.apply_map_selection(chosen)
			_refresh_prepare_screen(cur_ps)
		stage_action_toast.emit("Bản đồ ngẫu nhiên: %s" % chosen)


func _on_mode_selected(index: int) -> void:
	if ctx == null or index < 0 or index >= MODE_OPTIONS.size():
		return
	_on_mode_selected_by_id(int(MODE_OPTIONS[index]["id"]))


func _on_mode_selected_by_id(mode_id: int) -> void:
	if ctx == null:
		return
	ctx.selected_game_mode = mode_id
	var mode_maps: Array[String] = CAOrigUI.get_maps_for_mode(mode_id, available_maps, true)
	if not mode_maps.is_empty() and not mode_maps.has(ctx.selected_map_name):
		ctx.selected_map_name = CAOrigUI.get_default_map_for_mode(mode_id, available_maps)
	if router != null and router.current_stage is PrepareStage:
		_refresh_prepare_screen(router.current_stage as PrepareStage)


func _on_start_match_pressed() -> void:
	if router != null and router.current_stage is PrepareStage:
		var ps: PrepareStage = router.current_stage as PrepareStage
		if not ps.check_all_ready():
			return
		if ps.selected_game_mode == GameplayEnums.EGameMode.MODE_NORMAL:
			var teams: Dictionary = {}
			for s: Dictionary in ps.slots:
				if bool(s.get("occupied", false)) and not bool(s.get("closed", false)):
					var tid: int = int(s.get("team", GameplayEnums.ETeamColor.TEAM_NONE))
					if tid != GameplayEnums.ETeamColor.TEAM_NONE:
						teams[tid] = true
			if teams.size() < 2:
				var msg: String = "Chế độ thường cần ít nhất 2 đội để bắt đầu trận đấu!"
				if window_man_view != null:
					window_man_view.show_notice_box("Không thể bắt đầu", msg)
				elif _fx_overlay != null:
					_fx_overlay.spawn_banner(msg)
				return
		ps.room_state = StageEnums.ERoomState.ROOM_PLAYING
	start_match_requested.emit()


func _on_server_back_to_login() -> void:
	if router != null:
		router.enter_stage(StageEnums.EStageId.STAGE_LOGIN)


func _on_lobby_change_channel_pressed() -> void:
	if router != null:
		router.enter_stage(StageEnums.EStageId.STAGE_SELECT_SERVER)


# @c_ref: sub_4B5AB4 (ca_part1.c:147956)
# HiddenCatch prompts CNoticeDlg only while actively playing (C state == 3).
func _on_hc_back_to_lobby() -> void:
	var do_exit: Callable = func() -> void:
		if _hidden_catch_view != null:
			_hidden_catch_view.is_playing = false
		if router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_LOBBY)
	if _hidden_catch_view != null and _hidden_catch_view.is_playing and window_man_view != null:
		window_man_view.show_confirm_notice_dlg(
			"Bạn có muốn thoát khỏi trận Tìm điểm khác biệt không?",
			do_exit,
			Callable(),
			CANoticeDlg.ENoticeLayout.LAYOUT_YES_NO,
			img_lib
		)
		return
	do_exit.call()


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
	_modal_scrim.z_index = 35
	add_child(_modal_scrim)

	_option_dlg = GameOptionDlgView.new()
	_option_dlg.options_saved.connect(func(settings: Dictionary) -> void:
		if ctx != null and ctx.sound_man != null:
			var muted: bool = bool(settings.get("mute", false))
			var bgm_v: float = 0.0 if muted else float(settings.get("bgm_volume", 0.8))
			var sfx_v: float = 0.0 if muted else float(settings.get("sfx_volume", 0.85))
			ctx.sound_man.muted = muted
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
	_shop_buy_dlg.purchase_completed.connect(func(si: ShopItem, _ui: UserItem) -> void:
		if ctx != null:
			ctx.emit_ui_sound("Bt_c_Buy")
		if _shop_stage_view != null:
			_shop_stage_view.refresh_balances()
		var msg: String = "Đã mua %s" % (si.item_name if si != null else "vật phẩm")
		if window_man_view != null:
			window_man_view.show_confirm_notice_dlg(msg, Callable(), Callable(), CANoticeDlg.ENoticeLayout.LAYOUT_SINGLE_CLOSE, img_lib)
		elif _fx_overlay != null:
			_fx_overlay.spawn_banner(msg)
	)
	_shop_buy_dlg.gift_sent.connect(func(si: ShopItem, recip: String, _msg: String) -> void:
		if _shop_stage_view != null:
			_shop_stage_view.refresh_balances()
		var gmsg: String = "Đã tặng %s cho %s" % [si.item_name if si != null else "vật phẩm", recip]
		if window_man_view != null:
			window_man_view.show_confirm_notice_dlg(gmsg, Callable(), Callable(), CANoticeDlg.ENoticeLayout.LAYOUT_SINGLE_CLOSE, img_lib)
		elif _fx_overlay != null:
			_fx_overlay.spawn_banner(gmsg)
	)
	_shop_buy_dlg.lucci_exchanged.connect(func(spent: int, gained: int) -> void:
		if _shop_stage_view != null:
			_shop_stage_view.refresh_balances()
		var emsg: String = "Đã đổi %d Xu sang %d Vàng" % [spent, gained]
		if window_man_view != null:
			window_man_view.show_confirm_notice_dlg(emsg, Callable(), Callable(), CANoticeDlg.ENoticeLayout.LAYOUT_SINGLE_CLOSE, img_lib)
		elif _fx_overlay != null:
			_fx_overlay.spawn_lucci_or_exp(Vector2(400.0, 260.0), "+%d Vàng" % gained)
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
			refresh_for_stage(router.current_stage, false)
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
		if _prepare_view != null:
			_prepare_view.append_chat("LOA", msg, CACtrlMsgView.EMsgKind.MSG_SYSTEM)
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
			refresh_for_stage(router.current_stage, false)
	)
	_profile_party_dlg.emotion_triggered.connect(func(emote_code: String) -> void:
		var pname: String = ctx.player_name if ctx != null and not ctx.player_name.is_empty() else "Player"
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("%s: %s" % [pname, emote_code])
		if _lobby_view != null:
			_lobby_view.append_chat(pname, emote_code, CACtrlMsgView.EMsgKind.MSG_NORMAL)
		if _prepare_view != null:
			_prepare_view.append_chat(pname, emote_code, CACtrlMsgView.EMsgKind.MSG_NORMAL)
	)
	_profile_party_dlg.auto_match_requested.connect(func(_lbl: String) -> void:
		_close_hub_dialogs()
		quick_play_requested.emit()
	)
	_profile_party_dlg.dialog_closed.connect(func() -> void:
		if ctx != null and ctx.end_p2_account_view():
			if router != null and router.current_stage is PrepareStage:
				_refresh_prepare_screen(router.current_stage as PrepareStage)
		_sync_scrim_visibility()
	)
	_register_hub_dialog(_profile_party_dlg)

	_select_user_dlg = CASelectUserDlg.new(9190)
	_select_user_dlg.z_index = 40
	_select_user_dlg.user_selected.connect(func(slot_idx: int, user_name: String) -> void:
		_selected_ui_user_slot = slot_idx
		_sync_scrim_visibility()
		if _fx_overlay != null and not user_name.is_empty():
			_fx_overlay.spawn_banner("Đang mở cho %dP: %s" % [slot_idx + 1, user_name])
		var cb: Callable = _pending_select_user_cb
		_pending_select_user_cb = Callable()
		if cb.is_valid():
			cb.call(slot_idx)
	)
	_select_user_dlg.selection_canceled.connect(func() -> void:
		_pending_select_user_cb = Callable()
		_sync_scrim_visibility()
	)
	_register_hub_dialog(_select_user_dlg)

	_utility_dlg = UtilityAdminMinigameDlgView.new()
	_utility_dlg.lottery_spun.connect(func(lbl: String, lucci: int) -> void:
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("Quay số: %s (+%d Lucci)" % [lbl, lucci])
	)
	_utility_dlg.dialog_closed.connect(_sync_scrim_visibility)
	_register_hub_dialog(_utility_dlg)

	# Part 1 Lobby Utility Dialogs (transparent overlay over Lobby stage — no ColorRect scrim)
	_lobby_util_dlg = LobbyUtilityDialogs.new()
	_lobby_util_dlg.ignored_users_changed.connect(func(users: Array[String]) -> void:
		if _lobby_view != null:
			_lobby_view.set_ignored_users(users)
	)
	_lobby_util_dlg.user_action_chosen.connect(func(slot_idx: int, _act: String, target_name: String) -> void:
		if slot_idx == 0:
			if _lobby_view != null:
				_lobby_view.start_whisper_to(target_name)
		elif slot_idx == 1:
			if _lobby_util_dlg != null:
				_lobby_util_dlg.open_chat_ignore(target_name)
	)
	_lobby_util_dlg.hidden_catch_confirmed.connect(func(cfg: Dictionary) -> void:
		if ctx != null:
			ctx.selected_game_mode = int(cfg.get("game_mode", GameplayEnums.EGameMode.MODE_HIDDEN_CATCH))
		if router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME)
		if _fx_overlay != null:
			_fx_overlay.spawn_banner("Phòng Tìm Điểm Khác: %s" % str(cfg.get("title", "")))
	)
	_lobby_util_dlg.practice_confirmed.connect(func(cfg: Dictionary) -> void:
		_launch_practice_room(cfg)
	)
	_lobby_util_dlg.present_reward_claimed.connect(func(amount: int, reward_label: String) -> void:
		if _fx_overlay != null:
			_fx_overlay.spawn_lucci_or_exp(Vector2(400.0, 260.0), "+%d EXP (%s)" % [amount, reward_label])
		if router != null and router.current_stage is LobbyStage:
			_refresh_lobby_screen(router.current_stage as LobbyStage)
	)
	_lobby_util_dlg.z_index = 40
	add_child(_lobby_util_dlg)


func _ensure_shop_buy_dlg_bound() -> void:
	if _shop_buy_dlg == null:
		return
	var lib: CAImageLib = img_lib if img_lib != null else (_shop_stage_view.img_lib if _shop_stage_view != null else null)
	if _shop_buy_dlg.img_lib == null or _shop_buy_dlg.ctx == null:
		_shop_buy_dlg.bind_context(ctx, lib)


func _register_hub_dialog(dlg: Control) -> void:
	dlg.visible = false
	dlg.z_index = 40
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
	if _select_user_dlg != null:
		_select_user_dlg.bind_assets(img_lib)


func _open_for_selected_user(prompt: String, on_selected: Callable) -> void:
	if ctx == null or not ctx.is_two_player_mode() or _select_user_dlg == null:
		_selected_ui_user_slot = 0
		if on_selected.is_valid():
			on_selected.call(0)
		return
	var u0: String = ctx.player_name if not ctx.player_name.is_empty() else "1P"
	var u1: String = ctx.player2_name if not ctx.player2_name.is_empty() else "2P"
	_ensure_feature_hub_bound()
	if not _select_user_dlg.has_valid_bg_sprite() and img_lib != null:
		_select_user_dlg.bind_assets(img_lib)
	_close_hub_dialogs()
	_pending_select_user_cb = on_selected
	_select_user_dlg.open_for_users(prompt, u0, u1)
	if _modal_scrim != null:
		_modal_scrim.visible = true
	if _utility_dlg != null:
		_utility_dlg.bind_context(ctx, img_lib)
	if _lobby_util_dlg != null:
		_lobby_util_dlg.bind_context(ctx, img_lib)


class _CreateDlgBackOverlay:
	extends Control

	var _owner: StageFlowUI = null

	func _init(p_owner: StageFlowUI) -> void:
		_owner = p_owner
		position = Vector2.ZERO
		size = Vector2(616.0, 436.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 1

	func _draw() -> void:
		if _owner == null:
			return
		var panel: CAUIPanel = _owner._create_modal_panel
		if panel != null:
			size = panel.size
		var is_priv: bool = (_owner._create_pwd_toggle != null and _owner._create_pwd_toggle.checked)
		if not is_priv:
			return
		# C++ sub_6188EF L440455-440460: Dlg_Password (376, 327) vs Dlg_Password_Mode (469, 327) drawn behind edit 5005
		var is_wide: bool = _owner._create_is_wide_layout
		var pwd_res: CAImageResource = _owner._create_pwd_mode_bg_res if is_wide else _owner._create_pwd_bg_res
		if pwd_res != null and pwd_res.is_valid():
			var ptex: Texture2D = pwd_res.get_frame_texture(0)
			if ptex != null:
				var px: float = 469.0 if is_wide else 376.0
				draw_texture(ptex, Vector2(px, 327.0) + pwd_res.get_frame_offset(0))


class _CreateDlgOverlay:
	extends Control

	var _owner: StageFlowUI = null

	func _init(p_owner: StageFlowUI) -> void:
		_owner = p_owner
		position = Vector2.ZERO
		size = Vector2(616.0, 436.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 15

	func _draw() -> void:
		if _owner == null:
			return
		var panel: CAUIPanel = _owner._create_modal_panel
		if panel != null:
			size = panel.size

		var sel_mode: int = _owner._create_selected_mode
		var is_wide: bool = _owner._create_is_wide_layout
		var is_priv: bool = (_owner._create_pwd_toggle != null and _owner._create_pwd_toggle.checked)

		# 1. AI Battle (5108) corner badge stamp (ca_part1.c: sub_616B0A L439082-439110)
		if _owner._create_mode_btns.size() > 8:
			var bbtn: CACtrlButton = _owner._create_mode_btns[8]
			if bbtn != null and bbtn.visible and bbtn.has_orig_sprite:
				var is_ai_sel: bool = (sel_mode == GameplayEnums.EGameMode.MODE_AI_BATTLE)
				if is_ai_sel:
					var big_res: CAImageResource = _owner._create_badge_big_battle_res
					if big_res != null and big_res.is_valid():
						var btex: Texture2D = big_res.get_frame_texture(0)
						if btex != null:
							var bsz: Vector2 = btex.get_size()
							var bpos := Vector2(bbtn.position.x + bbtn.size.x - bsz.x - 2.0, bbtn.position.y + bbtn.size.y - bsz.y - 1.0)
							draw_texture(btex, bpos + big_res.get_frame_offset(0))
				else:
					var sml_res: CAImageResource = _owner._create_badge_small_battle_res
					if sml_res != null and sml_res.is_valid():
						var stex: Texture2D = sml_res.get_frame_texture(0)
						if stex != null:
							var ssz: Vector2 = stex.get_size()
							var spos := Vector2(bbtn.position.x + bbtn.size.x - ssz.x - 2.0, bbtn.position.y + bbtn.size.y - ssz.y - 1.0)
							if _owner._create_small_shadow_res != null and _owner._create_small_shadow_res.is_valid():
								var gframe: int = 1 if _owner._create_small_shadow_res.get_frame_count() > 1 else 0
								var gtex: Texture2D = _owner._create_small_shadow_res.get_frame_texture(gframe)
								if gtex != null:
									draw_texture(gtex, spos + _owner._create_small_shadow_res.get_frame_offset(gframe), Color(1.0, 1.0, 1.0, 60.0 / 255.0))
							draw_texture(stex, spos + sml_res.get_frame_offset(0))

		var font: Font = ThemeDB.fallback_font

		# 2. Right-column sub-mode buttons 5110..5113 (ca_part1.c: sub_61833F L440284-440358):
		#    Gametype_On glow ONLY on selected 5110..5113 at (rbtn.x-2, rbtn.y-2),
		#    sub-mode icon at (rbtn.x+5, rbtn.y), label at (rbtn.x+33, rbtn.y+9 + ascent 11)
		for ri: int in range(4):
			var btn_idx: int = 10 + ri
			if btn_idx >= _owner._create_mode_btns.size() or btn_idx >= StageFlowUI.CREATE_MODE_DEFS.size():
				continue
			var rbtn: CACtrlButton = _owner._create_mode_btns[btn_idx]
			if rbtn == null or not rbtn.visible:
				continue
			var rdef: Dictionary = StageFlowUI.CREATE_MODE_DEFS[btn_idx]
			var rmode_id: int = int(rdef["id"])
			var is_rsel: bool = (rmode_id == sel_mode)
			var is_rhov: bool = rbtn.is_hovered()
			if is_rsel and _owner._create_gametype_on_res != null and _owner._create_gametype_on_res.is_valid():
				var on_tex: Texture2D = _owner._create_gametype_on_res.get_frame_texture(0)
				if on_tex != null:
					draw_texture(on_tex, rbtn.position - Vector2(2.0, 2.0) + _owner._create_gametype_on_res.get_frame_offset(0))
			var ico_res: CAImageResource = _owner._create_right_icon_res[ri] if ri < _owner._create_right_icon_res.size() else null
			var has_ico: bool = (ico_res != null and ico_res.is_valid())
			if has_ico:
				var fcount: int = ico_res.get_frame_count()
				var ico_frame: int = 0
				if rbtn.disabled:
					ico_frame = mini(2, fcount - 1)
				elif rbtn._is_pressed_down:
					ico_frame = mini(1, fcount - 1)
				elif is_rsel or is_rhov:
					ico_frame = mini(3, fcount - 1)
				var itex: Texture2D = ico_res.get_frame_texture(ico_frame)
				if itex != null:
					draw_texture(itex, Vector2(rbtn.position.x + 5.0, rbtn.position.y) + ico_res.get_frame_offset(ico_frame))
			if font != null and (rbtn.has_orig_sprite or has_ico):
				var c_txt: Color = Color(1.0, 219.0 / 255.0, 0.0) if (is_rsel or is_rhov) else Color(159.0 / 255.0, 246.0 / 255.0, 1.0)
				var c_out: Color = Color(0.0, 48.0 / 255.0, 90.0 / 255.0) if (is_rsel or is_rhov) else Color(0.0, 98.0 / 255.0, 179.0 / 255.0)
				var rlbl: String = str(rdef.get("short", rdef.get("label", "")))
				draw_string_outline(font, Vector2(rbtn.position.x + 33.0, rbtn.position.y + 20.0), rlbl, HORIZONTAL_ALIGNMENT_LEFT, 76.0, 10, 2, c_out)
				draw_string(font, Vector2(rbtn.position.x + 33.0, rbtn.position.y + 20.0), rlbl, HORIZONTAL_ALIGNMENT_LEFT, 76.0, 10, c_txt)

		# 3. LB_Img rule & lock icons (ca_part1.c: sub_616C32, frames [1, 2, 22, 0] at y=301 / y=328)
		var lb_res: CAImageResource = _owner._create_lb_img_res
		if lb_res != null and lb_res.is_valid():
			var icon_xs: Array[float] = [191.0, 324.0, 460.0, 191.0]
			if is_wide:
				icon_xs = [253.0, 424.0, 560.0, 253.0]
			var icon_ys: Array[float] = [301.0, 301.0, 301.0, 328.0]
			var icon_frames: Array[int] = [1, 2, 22, 0]
			for ii: int in range(4):
				var fidx: int = mini(icon_frames[ii], lb_res.get_frame_count() - 1)
				var itex: Texture2D = lb_res.get_frame_texture(fidx)
				if itex != null:
					draw_texture(itex, Vector2(icon_xs[ii], icon_ys[ii]) + lb_res.get_frame_offset(fidx))

		if font == null:
			return

		# 4. Row headers, rule labels, and private room label (ca_part1.c: sub_617F22 L440066-440196)
		var col_main := Color(119.0 / 255.0, 236.0 / 255.0, 1.0)
		var col_dis := Color(14.0 / 255.0, 128.0 / 255.0, 218.0 / 255.0)
		var col_out := Color(0.0, 105.0 / 255.0, 189.0 / 255.0)

		var lbl_x: float = 134.0 if is_wide else 101.0
		draw_string_outline(font, Vector2(lbl_x, 290.0), "Tên phòng", HORIZONTAL_ALIGNMENT_LEFT, 72.0, 11, 2, col_out)
		draw_string(font, Vector2(lbl_x, 290.0), "Tên phòng", HORIZONTAL_ALIGNMENT_LEFT, 72.0, 11, col_main)

		draw_string_outline(font, Vector2(lbl_x, 318.0), "Chế độ", HORIZONTAL_ALIGNMENT_LEFT, 72.0, 11, 2, col_out)
		draw_string(font, Vector2(lbl_x, 318.0), "Chế độ", HORIZONTAL_ALIGNMENT_LEFT, 72.0, 11, col_main)

		draw_string_outline(font, Vector2(lbl_x, 344.0), "Mật khẩu", HORIZONTAL_ALIGNMENT_LEFT, 72.0, 11, 2, col_out)
		draw_string(font, Vector2(lbl_x, 344.0), "Mật khẩu", HORIZONTAL_ALIGNMENT_LEFT, 72.0, 11, col_main if is_priv else col_dis)

		var rule_txt_xs: Array[float] = [212.0, 349.0, 485.0]
		if is_wide:
			rule_txt_xs = [274.0, 446.0, 582.0]
		var rule_names: Array[String] = ["Lịch sự", "Tự do", "Ngẫu nhiên"]
		for ri2: int in range(3):
			var r_en: bool = (ri2 < _owner._create_rule_toggles.size() and _owner._create_rule_toggles[ri2].enabled)
			var r_col: Color = col_main if r_en else col_dis
			draw_string_outline(font, Vector2(rule_txt_xs[ri2], 318.0), rule_names[ri2], HORIZONTAL_ALIGNMENT_LEFT, 90.0, 10, 2, col_out)
			draw_string(font, Vector2(rule_txt_xs[ri2], 318.0), rule_names[ri2], HORIZONTAL_ALIGNMENT_LEFT, 90.0, 10, r_col)

		var lock_tx: float = 274.0 if is_wide else 212.0
		draw_string_outline(font, Vector2(lock_tx, 344.0), "Khóa phòng", HORIZONTAL_ALIGNMENT_LEFT, 100.0, 10, 2, col_out)
		draw_string(font, Vector2(lock_tx, 344.0), "Khóa phòng", HORIZONTAL_ALIGNMENT_LEFT, 100.0, 10, col_main)

