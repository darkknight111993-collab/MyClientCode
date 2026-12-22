# @orig_class: CGlobalUI, CGlobalButtonDlg, CGlobalButtonMenuDlg, CBasketSelectDlg
# @port_phase: P2_UI_CORE
# @c_ref: sub_5E4572, sub_5E568C, sub_5E50CD, sub_5DE773, sub_5E3BD9, sub_5E1755, sub_5E01AA, sub_5DF8BA, sub_5DF916, sub_5DE026, sub_5DFCBB, sub_5E0EB5, sub_4AD886, sub_4ADE07, sub_4AD28E, sub_4AD4E5, sub_4AD651
class_name CACtrlGlobalBar
extends Control

# Shared 800x34 bottom navigation bar mirroring Crazy Arcade's CGlobalButtonDlg
# (dword_E30CD8 = (0, 566, 800, 34)) and its conditional popup CGlobalButtonMenuDlg
# (117 px wide; 246/271/295 px tall depending on UserMarket v21 and MyGuild v2).
#
# Ground-truth VN parity (sub_40176C() == 0):
#   - Background: LobbySquare/GlobalButtonDlg_Img_BG (GlobalUI/Dlg_Back only when sub_40176C() != 0).
#   - Separator this[52]: GlobalUI/GlobalBar (2x14) drawn at (x_6006 - 11, y_6006) when 6006 is visible.
#   - 6003 (BtSquare) & 6004 (BtLobby) are dead code (`!sub_40176C() && sub_40176C()` -> false).
#   - 9 always-visible edge buttons:
#       6035 ToggleUI (2,4) [silent], 6000 BtMenu (17,6) [Bt_c_Pop], 6001 BtBack (101,6) [silent],
#       6002 BtShop (144,6) [silent], 6005 BtUserMarket (212,6) [silent],
#       6011 BtQuest (551,6) [Bt_c_Pop], 6012 BtMyitem (627,6) [Bt_c_Pop, GlobalUI/BtMyitem],
#       6013 BtMessenger (706,6) [Bt_c_Pop, BtMessenger / BtMessengerArrv],
#       6014 BtExit (749,6) [silent, GlobalUI/BtExit].
#   - Hover sound on all 9 bar buttons is -1 (""). Popup menu items use Bt_r_List hover sound.
#   - Configurable middle/event buttons are driven by EventConfigManager (data/global_bar_events.json);
#     U1-U4 verified from assembly (VN v5 = 43); stripped/dead U3 slots (pos == null) stay hidden.

signal action_triggered(action_key: String)
signal command_triggered(ctrl_id: int)

const BAR_POS: Vector2 = Vector2(0.0, 566.0)
const BAR_SIZE: Vector2 = Vector2(800.0, 34.0)

const ID_MENU: int = 6000
const ID_BACK: int = 6001
const ID_SHOP: int = 6002
const ID_MARKET: int = 6005
const ID_COUPON_SHOP: int = 6006
const ID_PROMO_BASKET: int = 6007
const ID_PROMO_MMARBLE: int = 6008
const ID_PROMO_MARBLE_COIN: int = 6009
const ID_GACHAPON: int = 6010
const ID_QUEST: int = 6011
const ID_MYITEM: int = 6012
const ID_MESSENGER: int = 6013
const ID_EXIT: int = 6014
const ID_TOURNAMENT: int = 6016
const ID_MAGIC_BOX: int = 6017
const ID_MAGIC_MARKET: int = 6018
const ID_PLANT_TREE: int = 6019
const ID_CONFUSED_FIGHT: int = 6020
const ID_SNOWY_CHAMP: int = 6022
const ID_IAM_BOSS: int = 6023
const ID_PROMO_BIG_LUCK_BOX: int = 6024
const ID_PROMO_TL_SHOP: int = 6025
const ID_SPECIAL_LOGIN: int = 6027
const ID_ATTEND_KING: int = 6028
const ID_BIG_EVENT: int = 6029
const ID_QUEST_MARBLE: int = 6031
const ID_CA_HERO: int = 6032
const ID_LEVEL_BAR: int = 6033
const ID_CAPOINT_BAR: int = 6034
const ID_TOGGLE_UI: int = 6035
const ID_FOLLOW_ME: int = 6037
const ID_LEVEL_JUMPING: int = 6038
const ID_REDEEM_NOVICE: int = 6039
const ID_HI_LOBBY_SQUARE: int = 6040
const ID_CA_QUIZ: int = 6041

# Distinct popup menu IDs (never colliding with bar 6000 BtMenu, 6009 BtMarbleCoin, or 6012 BtMyitem)
const ID_MENU_MYITEM: int = 6101
const ID_MENU_MYINFO: int = 6102
const ID_MENU_MYGUILD: int = 6103
const ID_MENU_OPTION: int = 6107
const ID_MENU_GUIDE: int = 6108

const CORE_BUTTON_COUNT: int = 9
const MENU_POPUP_WIDTH: float = 117.0
const MENU_GAP_BEFORE_BACK: float = 3.0
const DYNAMIC_EVENT_ANCHOR_X: float = 470.0

const STAGE_KEY_TO_CPP_ID: Dictionary = {
	"server": 10,
	"lobby": 11,
	"prepare": 12,
	"shop": 14,
	"user_market": 19,
	"lobby_square": 20,
	"magic_market": 21,
	"square": 22,
}

const PROMO_GROUP_IDS: Array[String] = [
	"promo_basket",
	"promo_mmarble",
	"promo_marble_coin",
	"promo_big_luck_box",
	"promo_tl_shop",
]

const DYNAMIC_FLOW_IDS: Array[String] = [
	"follow_me",
	"level_jumping",
	"redeem_novice",
	"hi_lobby_square",
	"ca_quiz",
]

# Exact 9 always-visible buttons from sub_5E50CD -> sub_5E316B / sub_5E1C29 / sub_5E2E93 / sub_5E229A
const BUTTON_SPECS: Array[Dictionary] = [
	{
		"key": "toggle_ui",
		"id": ID_TOGGLE_UI,
		"x": 2.0,
		"y": 4.0,
		"sprites": ["LobbySquare/GlobalButtonDlg_Bt_ToggleUI"],
		"label": "",
		"fallback_size": Vector2(14.0, 26.0),
		"variant": "blue",
		"sound": "",
		"hover_sound": "",
		"tooltip": "Bật/tắt giao diện Quảng trường",
	},
	{
		"key": "option",
		"id": ID_MENU,
		"x": 17.0,
		"y": 6.0,
		"sprites": ["GlobalUI/BtMenu"],
		"label": "Menu",
		"fallback_size": Vector2(72.0, 24.0),
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"hover_sound": "",
		"tooltip": "Menu hệ thống",
	},
	{
		"key": "back",
		"id": ID_BACK,
		"x": 101.0,
		"y": 6.0,
		"sprites": ["GlobalUI/BtBack"],
		"label": "",
		"fallback_size": Vector2(31.0, 24.0),
		"variant": "blue",
		"sound": "",
		"hover_sound": "",
		"tooltip": "Quay lại",
	},
	{
		"key": "shop",
		"id": ID_SHOP,
		"x": 144.0,
		"y": 6.0,
		"sprites": ["GlobalUI/BtShop"],
		"label": "Cửa hàng",
		"fallback_size": Vector2(66.0, 24.0),
		"variant": "blue",
		"sound": "",
		"hover_sound": "",
		"tooltip": "Cửa hàng vật phẩm",
	},
	{
		"key": "market",
		"id": ID_MARKET,
		"x": 212.0,
		"y": 6.0,
		"sprites": ["GlobalUI/BtUserMarket"],
		"label": "Chợ",
		"fallback_size": Vector2(38.0, 24.0),
		"variant": "blue",
		"sound": "",
		"hover_sound": "",
		"tooltip": "Chợ giao dịch",
	},
	{
		"key": "quest",
		"id": ID_QUEST,
		"x": 551.0,
		"y": 6.0,
		"sprites": ["GlobalUI/BtQuest"],
		"label": "Nhiệm vụ",
		"fallback_size": Vector2(66.0, 24.0),
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"hover_sound": "",
		"tooltip": "Nhiệm vụ",
	},
	{
		"key": "myitem",
		"id": ID_MYITEM,
		"x": 627.0,
		"y": 6.0,
		"sprites": ["GlobalUI/BtMyitem"],
		"label": "Đồ của tôi",
		"fallback_size": Vector2(67.0, 24.0),
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"hover_sound": "",
		"tooltip": "Đồ của tôi",
	},
	{
		"key": "messenger",
		"id": ID_MESSENGER,
		"x": 706.0,
		"y": 6.0,
		"sprites": ["GlobalUI/BtMessenger"],
		"unread_sprites": ["GlobalUI/BtMessengerArrv", "GlobalUI/BtMessenger"],
		"label": "Bạn",
		"fallback_size": Vector2(31.0, 24.0),
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"hover_sound": "",
		"tooltip": "Bạn bè / Tin nhắn",
	},
	{
		"key": "exit",
		"id": ID_EXIT,
		"x": 749.0,
		"y": 6.0,
		"sprites": ["GlobalUI/BtExit"],
		"label": "",
		"fallback_size": Vector2(31.0, 24.0),
		"variant": "red",
		"sound": "",
		"hover_sound": "",
		"tooltip": "Thoát",
	},
]

# Exact 11 CGlobalButtonMenuDlg popup entries (sub_4AD886, sub_4ADE07, sub_4AD28E, sub_4AD4E5, sub_4AD651)
const MENU_ITEM_SPECS: Array[Dictionary] = [
	{
		"key": "shop",
		"id": ID_SHOP,
		"label": "Cửa hàng",
		"sprite": "GlobalUI/MenuDlg_Back_2",
		"height": 36.0,
		"icon_frame": -1,
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"hover_sound": "Bt_r_List",
	},
	{
		"key": "myitem",
		"id": ID_MENU_MYITEM,
		"label": "Đồ của tôi",
		"sprite": "GlobalUI/MenuDlg_Back_3",
		"height": 25.0,
		"icon_frame": -1,
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"hover_sound": "Bt_r_List",
	},
	{
		"key": "profile",
		"id": ID_MENU_MYINFO,
		"label": "Hồ sơ",
		"sprite": "GlobalUI/MenuDlg_Back_3",
		"height": 25.0,
		"icon_frame": -1,
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"hover_sound": "Bt_r_List",
	},
	{
		"key": "guild",
		"id": ID_MENU_MYGUILD,
		"label": "Bang hội",
		"sprite": "GlobalUI/MenuDlg_Back_3",
		"height": 25.0,
		"icon_frame": -1,
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"hover_sound": "Bt_r_List",
	},
	{
		"key": "quest",
		"id": ID_QUEST,
		"label": "Nhiệm vụ",
		"sprite": "GlobalUI/MenuDlg_Back_3",
		"height": 25.0,
		"icon_frame": -1,
		"variant": "blue",
		"sound": "",
		"hover_sound": "Bt_r_List",
	},
	{
		"key": "market",
		"id": ID_MARKET,
		"label": "Chợ giao dịch",
		"sprite": "GlobalUI/MenuDlg_Back_4",
		"height": 25.0,
		"icon_frame": 0,
		"variant": "blue",
		"sound": "",
		"hover_sound": "Bt_r_List",
	},
	{
		"key": "messenger",
		"id": ID_MESSENGER,
		"label": "Bạn bè",
		"sprite": "GlobalUI/MenuDlg_Back_4",
		"height": 25.0,
		"icon_frame": 1,
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"hover_sound": "Bt_r_List",
	},
	{
		"key": "option",
		"id": ID_MENU_OPTION,
		"label": "Cài đặt",
		"sprite": "GlobalUI/MenuDlg_Back_4",
		"height": 25.0,
		"icon_frame": 2,
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"hover_sound": "Bt_r_List",
	},
	{
		"key": "guide",
		"id": ID_MENU_GUIDE,
		"label": "Hướng dẫn",
		"sprite": "GlobalUI/MenuDlg_Back_4",
		"height": 25.0,
		"icon_frame": 3,
		"variant": "green",
		"sound": "Bt_c_Pop",
		"hover_sound": "Bt_r_List",
	},
	{
		"key": "back",
		"id": ID_BACK,
		"label": "Quay lại",
		"sprite": "GlobalUI/MenuDlg_Back_4",
		"height": 25.0,
		"icon_frame": 4,
		"variant": "blue",
		"sound": "",
		"hover_sound": "Bt_r_List",
	},
	{
		"key": "exit",
		"id": ID_EXIT,
		"label": "Thoát",
		"sprite": "GlobalUI/MenuDlg_Back_4",
		"height": 25.0,
		"icon_frame": 5,
		"variant": "red",
		"sound": "",
		"hover_sound": "Bt_r_List",
	},
]

# Event button fallback bounds for known-position CGlobalButtonDlg middle slots
const EVENT_FALLBACK_METADATA: Dictionary = {
	"coupon_shop": {"label": "Coupon", "size": Vector2(64.0, 24.0), "tooltip": "Cửa hàng Coupon"},
	"promo_basket": {"label": "Giỏ quà", "size": Vector2(68.0, 22.0), "tooltip": "Giỏ quà may mắn"},
	"promo_mmarble": {"label": "Cờ tỷ phú", "size": Vector2(68.0, 22.0), "tooltip": "Cờ tỷ phú"},
	"promo_marble_coin": {"label": "Xu Marble", "size": Vector2(68.0, 22.0), "tooltip": "Xu Marble"},
	"promo_big_luck_box": {"label": "Hộp May Mắn", "size": Vector2(68.0, 22.0), "tooltip": "Hộp May Mắn Lớn"},
	"promo_tl_shop": {"label": "TL Shop", "size": Vector2(68.0, 22.0), "tooltip": "Cửa hàng TL"},
	"gachapon": {"label": "Gachapon", "size": Vector2(68.0, 22.0), "tooltip": "Quay Gachapon"},
	"tournament": {"label": "Giải đấu", "size": Vector2(68.0, 22.0), "tooltip": "Giải đấu"},
	"magic_box": {"label": "Hộp Phép", "size": Vector2(58.0, 24.0), "tooltip": "Hộp Phép Thuật"},
	"magic_market": {"label": "Chợ Phép", "size": Vector2(58.0, 24.0), "tooltip": "Chợ Sách Phép"},
	"confused_fight": {"label": "Loạn đấu", "size": Vector2(52.0, 22.0), "tooltip": "Đại chiến Loạn Đấu"},
	"snowy_champ": {"label": "Tuyết", "size": Vector2(78.0, 28.0), "tooltip": "Chiến binh Tuyết"},
	"special_login": {"label": "Điểm danh", "size": Vector2(48.0, 26.0), "tooltip": "Đăng nhập đặc biệt"},
	"attend_king": {"label": "Chăm chỉ", "size": Vector2(48.0, 26.0), "tooltip": "Vua điểm danh"},
	"ca_hero": {"label": "Anh hùng", "size": Vector2(48.0, 28.0), "tooltip": "CA Hero"},
	"follow_me": {"label": "Theo tôi", "size": Vector2(46.0, 28.0), "tooltip": "Theo tôi"},
	"level_jumping": {"label": "Nhảy cấp", "size": Vector2(46.0, 26.0), "tooltip": "Tăng cấp nhanh"},
	"redeem_novice": {"label": "Tân thủ", "size": Vector2(46.0, 26.0), "tooltip": "Quà Tân Thủ"},
	"hi_lobby_square": {"label": "Quảng trường", "size": Vector2(46.0, 26.0), "tooltip": "Xin chào Quảng trường"},
	"ca_quiz": {"label": "Đố vui", "size": Vector2(46.0, 28.0), "tooltip": "Đố vui CA"},
}

var stage_key: String = "lobby"
var img_lib: CAImageLib = null
var event_config: EventConfigManager = null
var is_two_player: bool = false
var messenger_unread: bool = false
var no_fallback_draw: bool = false

var _bg_sprite_res: CAImageResource = null
var _separator_res: CAImageResource = null
var _buttons: Dictionary = {} # key -> CACtrlButton
var _menu_popup: _MenuPopupControl = null
var _menu_buttons: Dictionary = {} # key -> CACtrlButton
var _menu_labels: Dictionary = {} # key -> Label
var _menu_icons: Dictionary = {} # key -> _MenuItemIconOverlay
var _basket_popup: _BasketPopupControl = null
var _event_buttons: Dictionary = {} # event_id -> CACtrlButton
var _event_anims: Dictionary = {} # event_id -> CACtrlImage
var _event_specs_order: Array[String] = []
var _disabled_keys: Dictionary = {} # key -> bool
var _hidden_keys: Dictionary = {} # key -> bool


func _init(p_stage_key: String = "lobby") -> void:
	stage_key = p_stage_key
	position = BAR_POS
	size = BAR_SIZE
	clip_contents = false
	mouse_filter = Control.MOUSE_FILTER_PASS
	_build_buttons()
	_build_menu_popup()
	_build_basket_popup()
	configure_for_stage(stage_key)


func bind_event_config(p_event_config: EventConfigManager) -> void:
	if event_config == p_event_config:
		_sync_event_buttons()
		_layout_menu_popup()
		return
	if event_config != null and event_config.events_changed.is_connected(_on_events_config_changed):
		event_config.events_changed.disconnect(_on_events_config_changed)
	event_config = p_event_config
	if event_config != null and not event_config.events_changed.is_connected(_on_events_config_changed):
		event_config.events_changed.connect(_on_events_config_changed)
	configure_for_stage(stage_key)


func _on_events_config_changed() -> void:
	configure_for_stage(stage_key)


func set_two_player_mode(p_is_2p: bool) -> void:
	if is_two_player == p_is_2p:
		return
	is_two_player = p_is_2p
	configure_for_stage(stage_key)


# @c_ref: sub_5DFCBB (switch BtMessenger / BtMessengerArrv on unread state)
func set_messenger_unread(p_unread: bool) -> void:
	messenger_unread = p_unread
	var btn: CACtrlButton = _buttons.get("messenger", null) as CACtrlButton
	if btn == null:
		return
	for spec: Dictionary in BUTTON_SPECS:
		if str(spec["key"]) == "messenger":
			_bind_single_button_spec(spec, btn)
			break


func set_no_fallback_draw(flag: bool) -> void:
	no_fallback_draw = flag
	for spec: Dictionary in BUTTON_SPECS:
		var key: String = str(spec["key"])
		var btn: CACtrlButton = _buttons.get(key, null) as CACtrlButton
		if btn != null:
			btn.no_fallback_draw = flag
			if not btn.has_orig_sprite:
				_bind_single_button_spec(spec, btn)
	for mspec: Dictionary in MENU_ITEM_SPECS:
		var mkey: String = str(mspec["key"])
		var mbtn: CACtrlButton = _menu_buttons.get(mkey, null) as CACtrlButton
		if mbtn != null:
			mbtn.no_fallback_draw = flag
			if not mbtn.has_orig_sprite:
				_bind_single_menu_button_spec(mspec, mbtn)
	if _menu_popup != null:
		_menu_popup.no_fallback_draw = flag
		_menu_popup.queue_redraw()
	if _basket_popup != null:
		_basket_popup.no_fallback_draw = flag
		_basket_popup.queue_redraw()
	for ev_id: String in _event_buttons.keys():
		var ebtn: CACtrlButton = _event_buttons[ev_id] as CACtrlButton
		if ebtn != null:
			ebtn.no_fallback_draw = flag
			ebtn.queue_redraw()
	queue_redraw()


func _build_buttons() -> void:
	for spec: Dictionary in BUTTON_SPECS:
		var key: String = str(spec["key"])
		var cid: int = int(spec["id"])
		var bpos := Vector2(float(spec["x"]), float(spec["y"]))
		var btn := CACtrlButton.new(cid, bpos)
		btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
		btn.click_sound_wave = str(spec["sound"])
		btn.hover_sound_wave = str(spec["hover_sound"])
		btn.tooltip_text = str(spec["tooltip"])
		var fsize: Vector2 = spec["fallback_size"] as Vector2
		btn.bind_sprite(
			null,
			[],
			bpos,
			str(spec["label"]),
			fsize,
			str(spec["variant"]),
			true
		)
		btn.add_theme_font_size_override("font_size", 10)
		_clamp_button_rect(btn)
		var key_cap: String = key
		btn.pressed.connect(func() -> void:
			if key_cap == "option":
				toggle_menu()
				return
			hide_menu()
			hide_basket_popup()
			var active_id: int = btn.control_id
			action_triggered.emit(key_cap)
			command_triggered.emit(active_id)
		)
		add_child(btn)
		_buttons[key] = btn


func _build_menu_popup() -> void:
	_menu_popup = _MenuPopupControl.new(self)
	_menu_popup.visible = false
	_menu_popup.z_index = 40
	add_child(_menu_popup)

	for mspec: Dictionary in MENU_ITEM_SPECS:
		var mkey: String = str(mspec["key"])
		var mid: int = int(mspec["id"])
		var mh: float = float(mspec["height"])
		var icon_frame: int = int(mspec["icon_frame"])
		var mbtn := CACtrlButton.new(mid, Vector2.ZERO)
		mbtn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
		mbtn.click_sound_wave = str(mspec["sound"])
		mbtn.hover_sound_wave = str(mspec["hover_sound"])
		mbtn.fixed_hitbox_size = Vector2(MENU_POPUP_WIDTH, mh)
		mbtn.bind_sprite(
			null,
			[],
			Vector2.ZERO,
			str(mspec["label"]),
			Vector2(MENU_POPUP_WIDTH, mh),
			str(mspec["variant"]),
			false
		)
		mbtn.add_theme_font_size_override("font_size", 10)

		var lbl := Label.new()
		lbl.text = str(mspec["label"])
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if icon_frame >= 0:
			lbl.position = Vector2(44.0, 0.0)
			lbl.size = Vector2(MENU_POPUP_WIDTH - 46.0, mh)
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		else:
			lbl.position = Vector2(4.0, 0.0)
			lbl.size = Vector2(MENU_POPUP_WIDTH - 8.0, mh)
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.visible = false
		mbtn.add_child(lbl)
		_menu_labels[mkey] = lbl

		if icon_frame >= 0:
			var icon_ov := _MenuItemIconOverlay.new(icon_frame)
			icon_ov.position = Vector2(19.0, 6.0)
			icon_ov.size = Vector2(16.0, 14.0)
			icon_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mbtn.add_child(icon_ov)
			_menu_icons[mkey] = icon_ov

		var key_cap: String = mkey
		var id_cap: int = mid
		mbtn.mouse_entered.connect(func() -> void: _update_menu_item_visual(key_cap, true))
		mbtn.mouse_exited.connect(func() -> void: _update_menu_item_visual(key_cap, false))
		mbtn.pressed.connect(func() -> void:
			hide_menu()
			action_triggered.emit(key_cap)
			command_triggered.emit(id_cap)
		)
		_menu_popup.add_child(mbtn)
		_menu_buttons[mkey] = mbtn

	_layout_menu_popup()


func _build_basket_popup() -> void:
	_basket_popup = _BasketPopupControl.new()
	_basket_popup.visible = false
	_basket_popup.z_index = 39
	add_child(_basket_popup)


func _is_global_version() -> bool:
	return _get_flag("is_global_version_sub_40176C", false)


func _get_flag(flag_key: String, default_val: bool = false) -> bool:
	if event_config != null:
		return event_config.get_server_channel_flag(flag_key, default_val)
	return default_val


# @c_ref: sub_4AD886, sub_4ADE07
func get_menu_bg_candidates() -> Array[String]:
	var is_glob: bool = _is_global_version()
	var is_ch130: bool = _get_flag("is_battle_channel_130_sub_8DAF28", false)
	var has_guild: bool = _get_flag("has_guild_sub_99AF0F", true)
	var v21: bool = (not is_glob) or is_ch130
	var v2: bool = (not is_glob) and has_guild and (not is_ch130)
	if not v21 and not v2:
		return ["GlobalUI/MenuDlg_Back02"]
	if v21 != v2:
		if v21:
			return ["GlobalUI/MenuDlg_Back00", "GlobalUI/MenuDlg_Back01"]
		return ["GlobalUI/MenuDlg_Back01", "GlobalUI/MenuDlg_Back00"]
	return ["GlobalUI/MenuDlg_Back"]


func get_menu_popup_rect() -> Rect2:
	if _menu_popup == null:
		return Rect2()
	return Rect2(_menu_popup.position, _menu_popup.size)


# @c_ref: sub_4AD886 (ca_part1.c:141577-141700)
func _layout_menu_popup() -> void:
	if _menu_popup == null:
		return
	var is_glob: bool = _is_global_version()
	var is_ch130: bool = _get_flag("is_battle_channel_130_sub_8DAF28", false)
	var has_guild: bool = _get_flag("has_guild_sub_99AF0F", true)
	var v21: bool = (not is_glob) or is_ch130
	var v2: bool = (not is_glob) and has_guild and (not is_ch130)

	var menu_h: float = 295.0
	if not v21 and not v2:
		menu_h = 246.0
	elif v21 != v2:
		menu_h = 271.0

	_menu_popup.position = Vector2(0.0, -menu_h)
	_menu_popup.size = Vector2(MENU_POPUP_WIDTH, menu_h)
	var bg_cands: Array[String] = get_menu_bg_candidates()
	_menu_popup.bg_res = img_lib.load_sprite_candidates(bg_cands) if img_lib != null else null
	_menu_popup.icon_res = img_lib.load_sprite_candidates(["GlobalUI/MenuIcon"]) if img_lib != null else null
	_menu_popup.icon_dis_res = img_lib.load_sprite_candidates(["GlobalUI/MenuIconDisable"]) if img_lib != null else null
	_menu_popup.no_fallback_draw = no_fallback_draw
	_menu_popup.queue_redraw()

	# Exact C++ item y placement (dword_E60E58..dword_E60EF8)
	_place_menu_btn("shop", 0.0, true)
	_place_menu_btn("myitem", 38.0, true)
	_place_menu_btn("profile", 63.0, true)
	_place_menu_btn("guild", 88.0, v2)

	var v19: float = 113.0 if v2 else 88.0
	_place_menu_btn("quest", v19, true)

	var v20: float = v19 + 27.0
	_place_menu_btn("market", v20, v21)
	if v21:
		v20 += 25.0

	_place_menu_btn("messenger", v20, true)
	_place_menu_btn("option", v20 + 25.0, true)
	_place_menu_btn("guide", v20 + 50.0, true)
	_place_menu_btn("back", v20 + 78.0, true) # +3 px gap before Back
	_place_menu_btn("exit", v20 + 103.0, true)


func _place_menu_btn(mkey: String, y_pos: float, vis: bool) -> void:
	var mbtn: CACtrlButton = _menu_buttons.get(mkey, null) as CACtrlButton
	if mbtn == null:
		return
	mbtn.visible = vis
	mbtn.set_orig_pos(0.0, y_pos)


func _input(event: InputEvent) -> void:
	if _menu_popup == null or not _menu_popup.visible:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var gpos: Vector2 = mb.position
			var in_popup: bool = _menu_popup.get_global_rect().has_point(gpos)
			var menu_btn: CACtrlButton = _buttons.get("option", null) as CACtrlButton
			var in_toggle: bool = menu_btn != null and menu_btn.get_global_rect().has_point(gpos)
			if not in_popup and not in_toggle:
				hide_menu()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		if not visible or (is_inside_tree() and not is_visible_in_tree()):
			hide_menu()
			hide_basket_popup()


func bind_assets(p_img_lib: CAImageLib) -> void:
	img_lib = p_img_lib
	position = BAR_POS
	size = BAR_SIZE

	# sub_5E4572 (ca_part1.c:401091-401093): VN (!sub_40176C()) loads LobbySquare/GlobalButtonDlg_Img_BG
	var bg_cands: Array = ["GlobalUI/Dlg_Back"] if _is_global_version() else ["LobbySquare/GlobalButtonDlg_Img_BG"]
	_bg_sprite_res = img_lib.load_sprite_candidates(bg_cands) if img_lib != null else null
	_separator_res = img_lib.load_sprite_candidates(["GlobalUI/GlobalBar"]) if img_lib != null else null

	for spec: Dictionary in BUTTON_SPECS:
		var key: String = str(spec["key"])
		var btn: CACtrlButton = _buttons.get(key, null) as CACtrlButton
		if btn != null:
			_bind_single_button_spec(spec, btn)

	for mspec: Dictionary in MENU_ITEM_SPECS:
		var mkey: String = str(mspec["key"])
		var mbtn: CACtrlButton = _menu_buttons.get(mkey, null) as CACtrlButton
		if mbtn != null:
			_bind_single_menu_button_spec(mspec, mbtn)

	if _basket_popup != null:
		_basket_popup.bg_res = img_lib.load_sprite_candidates(["GlobalUI/MenuDlg_MMarbleBack"]) if img_lib != null else null
		_basket_popup.queue_redraw()

	_layout_menu_popup()
	_sync_event_buttons()
	_apply_button_states()
	queue_redraw()


func _bind_single_button_spec(spec: Dictionary, btn: CACtrlButton) -> void:
	var key: String = str(spec["key"])
	var bpos := Vector2(float(spec["x"]), float(spec["y"]))
	var fsize: Vector2 = spec["fallback_size"] as Vector2
	var sprites: Array = spec["sprites"] as Array
	if key == "messenger" and messenger_unread and spec.has("unread_sprites"):
		sprites = spec["unread_sprites"] as Array
	var lbl: String = str(spec["label"])
	var tip: String = str(spec["tooltip"])
	var cid: int = int(spec["id"])

	btn.control_id = cid
	btn.no_fallback_draw = no_fallback_draw
	btn.click_sound_wave = str(spec["sound"])
	btn.hover_sound_wave = str(spec["hover_sound"])
	btn.bind_sprite(
		img_lib,
		sprites,
		bpos,
		lbl,
		fsize,
		str(spec["variant"]),
		true
	)
	if not btn.has_orig_sprite:
		btn.add_theme_font_size_override("font_size", 10)
	if btn.tooltip_text.is_empty():
		btn.tooltip_text = tip
	_clamp_button_rect(btn)


func _bind_single_menu_button_spec(mspec: Dictionary, mbtn: CACtrlButton) -> void:
	var mkey: String = str(mspec["key"])
	var mh: float = float(mspec["height"])
	var sp_name: String = str(mspec["sprite"])
	mbtn.control_id = int(mspec["id"])
	mbtn.no_fallback_draw = no_fallback_draw
	mbtn.click_sound_wave = str(mspec["sound"])
	mbtn.hover_sound_wave = str(mspec["hover_sound"])
	mbtn.fixed_hitbox_size = Vector2(MENU_POPUP_WIDTH, mh)
	mbtn.bind_sprite(
		img_lib,
		[sp_name],
		mbtn.orig_pos,
		str(mspec["label"]),
		Vector2(MENU_POPUP_WIDTH, mh),
		str(mspec["variant"]),
		false
	)
	if not mbtn.has_orig_sprite:
		mbtn.add_theme_font_size_override("font_size", 10)
	_update_menu_item_visual(mkey, false)


func _update_menu_item_visual(mkey: String, hovered: bool) -> void:
	var mbtn: CACtrlButton = _menu_buttons.get(mkey, null) as CACtrlButton
	var lbl: Label = _menu_labels.get(mkey, null) as Label
	var icon_ov: _MenuItemIconOverlay = _menu_icons.get(mkey, null) as _MenuItemIconOverlay
	var is_dis: bool = mbtn != null and mbtn.disabled
	if lbl != null:
		lbl.visible = mbtn != null and mbtn.has_orig_sprite
		if is_dis:
			lbl.add_theme_color_override("font_color", Color8(120, 132, 148))
		elif hovered:
			lbl.add_theme_color_override("font_color", Color8(36, 105, 197))
		else:
			lbl.add_theme_color_override("font_color", Color8(0, 33, 75))
	if icon_ov != null and _menu_popup != null:
		icon_ov.icon_res = _menu_popup.icon_dis_res if is_dis else _menu_popup.icon_res
		icon_ov.visible = mbtn != null and mbtn.has_orig_sprite
		icon_ov.queue_redraw()


func _clamp_button_rect(btn: CACtrlButton) -> void:
	var max_x: float = maxf(0.0, BAR_SIZE.x - btn.size.x)
	var max_y: float = maxf(0.0, BAR_SIZE.y - btn.size.y)
	btn.position = Vector2(
		clampf(btn.position.x, 0.0, max_x),
		clampf(btn.position.y, 0.0, max_y)
	)


func configure_for_stage(p_stage_key: String) -> void:
	stage_key = p_stage_key
	hide_menu()
	hide_basket_popup()
	_disabled_keys.clear()
	_hidden_keys.clear()

	for spec: Dictionary in BUTTON_SPECS:
		var key: String = str(spec["key"])
		var btn: CACtrlButton = _buttons.get(key, null) as CACtrlButton
		if btn != null:
			btn.tooltip_text = str(spec["tooltip"])

	var ch_82: bool = _get_flag("is_channel_type_82_sub_8DADA3", false)
	var ch_130: bool = _get_flag("is_battle_channel_130_sub_8DAF28", false)
	var ch_200: bool = _get_flag("is_hidden_catch_channel_200_sub_8DAF47", false)
	var hc_lobby: bool = _get_flag("is_hidden_catch_lobby_strategy", false)
	var market_open: bool = _get_flag("is_user_market_open_sub_8E770D", true)
	var is_glob: bool = _is_global_version()

	# sub_5E01AA: 6035 ToggleUI is ONLY enabled on stage == 11 (lobby) when not 2P
	var toggle_allowed: bool = (stage_key == "lobby") and (not is_two_player)
	set_action_enabled(
		"toggle_ui",
		toggle_allowed,
		"Bật/tắt giao diện Quảng trường" if toggle_allowed else "Chuyển giao diện Quảng trường (Chỉ mở ở Sảnh Chờ 1P)"
	)

	# sub_5DE026: 6002 Shop disabled at stage 14 (shop), 10 (server), or channel 82 — ENABLED at prepare (12)
	var shop_allowed: bool = stage_key != "server" and stage_key != "shop" and (not ch_82)
	var shop_tip: String = "Cửa hàng vật phẩm"
	if stage_key == "server":
		shop_tip = "Cửa hàng (Vào kênh để mở)"
	elif stage_key == "shop":
		shop_tip = "Đang ở trong Cửa hàng"
	set_action_enabled("shop", shop_allowed, shop_tip)

	# sub_5DF916 / sub_4AD651: 6005 UserMarket disabled at stage 10, 19, 21, !sub_8E770D(), ch130, or ch82 — ENABLED at prepare (12)
	var market_allowed: bool = (
		stage_key != "server"
		and stage_key != "user_market"
		and stage_key != "magic_market"
		and market_open
		and (not ch_130)
		and (not ch_82)
	)
	var market_tip: String = "Chợ giao dịch"
	if stage_key == "server":
		market_tip = "Chợ giao dịch (Vào kênh để mở)"
	elif stage_key == "user_market" or stage_key == "magic_market":
		market_tip = "Đang ở trong Chợ giao dịch"
	set_action_enabled("market", market_allowed, market_tip)

	# sub_5DF8BA: 6011 Quest, 6012 MyItem, Menu MyInfo, Menu MyGuild, Menu MyQuest disabled at stage 10 or channel 82
	var personal_allowed: bool = (stage_key != "server") and (not ch_82)
	set_action_enabled("quest", personal_allowed, "Nhiệm vụ" if personal_allowed else "Nhiệm vụ (Vào kênh để mở)")
	set_action_enabled("myitem", personal_allowed, "Đồ của tôi" if personal_allowed else "Đồ của tôi (Vào kênh để mở)")
	set_action_enabled("profile", personal_allowed)
	set_action_enabled("guild", personal_allowed)

	# sub_5DF8BA / sub_5DE04F: Messenger not disabled at stage 10 in VN (!sub_40176C())
	set_action_enabled("messenger", not is_glob, "Bạn bè / Tin nhắn")

	# sub_5E3BD9:0x5e4044..0x5e4057 -> sub_4AD22E(0) menu index 8 (Help / guide)
	set_action_enabled("guide", not (ch_200 or hc_lobby))

	match stage_key:
		"server":
			set_action_enabled("back", true, "Quay lại màn hình đăng nhập")
		"lobby":
			set_action_enabled("back", true, "Đổi kênh / Chọn lại máy chủ")
		"lobby_square":
			set_action_enabled("back", true, "Quay lại Sảnh Chờ")
		"prepare":
			set_action_enabled("back", true, "Rời phòng chờ")
		"shop", "user_market", "magic_market":
			set_action_enabled("back", true, "Quay lại Sảnh Chờ")
		_:
			set_action_enabled("back", true, "Quay lại")
	set_action_enabled("exit", true, "Thoát trò chơi")

	_layout_menu_popup()
	_sync_event_buttons()
	_apply_button_states()
	queue_redraw()


func _get_cpp_stage_id() -> int:
	return int(STAGE_KEY_TO_CPP_ID.get(stage_key, -1))


func _ensure_event_button(gev: Dictionary) -> CACtrlButton:
	var gid: String = str(gev.get("id", ""))
	if _event_buttons.has(gid):
		return _event_buttons[gid] as CACtrlButton
	var raw_cid: Variant = gev.get("ctrl_id", 0)
	var ctrl_id: int = int(raw_cid) if raw_cid != null else 0
	var meta: Dictionary = EVENT_FALLBACK_METADATA.get(gid, {}) as Dictionary
	var lbl: String = str(meta.get("label", str(gev.get("c_name", gid))))
	var fsize: Vector2 = meta.get("size", Vector2(48.0, 26.0)) as Vector2
	var tip: String = str(meta.get("tooltip", str(gev.get("c_name", gid))))
	var raw_snd: Variant = gev.get("click_sound_id", -1)
	var snd_id: int = int(raw_snd) if raw_snd != null else -1
	var click_snd: String = "Bt_c_Pop" if snd_id == 23 else ""
	var raw_sprites: Variant = gev.get("sprites", [])
	var spr_cands: Array = raw_sprites as Array if raw_sprites is Array else []

	var ebtn := CACtrlButton.new(ctrl_id, Vector2.ZERO)
	ebtn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	ebtn.no_fallback_draw = no_fallback_draw
	ebtn.click_sound_wave = click_snd
	ebtn.hover_sound_wave = ""
	ebtn.tooltip_text = tip
	ebtn.visible = false
	ebtn.bind_sprite(
		img_lib,
		spr_cands,
		Vector2.ZERO,
		lbl,
		fsize,
		"blue",
		true
	)
	ebtn.add_theme_font_size_override("font_size", 9)

	var id_cap: String = gid
	ebtn.pressed.connect(func() -> void:
		hide_menu()
		hide_basket_popup()
		action_triggered.emit(id_cap)
		command_triggered.emit(ebtn.control_id)
	)
	if PROMO_GROUP_IDS.has(gid):
		ebtn.mouse_entered.connect(func() -> void:
			if not ebtn.disabled:
				_show_basket_popup_for(ebtn)
		)
		ebtn.mouse_exited.connect(func() -> void:
			hide_basket_popup()
		)
	add_child(ebtn)
	_event_buttons[gid] = ebtn

	var raw_anims: Variant = gev.get("anim_sprites", [])
	var anims: Array = raw_anims as Array if raw_anims is Array else []
	if not anims.is_empty():
		var anim_img := CACtrlImage.new(0, Vector2.ZERO)
		anim_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		anim_img.visible = false
		ebtn.add_child(anim_img)
		_event_anims[gid] = anim_img

	return ebtn


func _sync_event_buttons() -> void:
	for ev_id_v in _event_buttons.keys():
		var eb: CACtrlButton = _event_buttons[ev_id_v] as CACtrlButton
		if eb != null:
			eb.visible = false
			var anim: CACtrlImage = _event_anims.get(ev_id_v, null) as CACtrlImage
			if anim != null:
				anim.visible = false
				anim.set_playing(false)
	_event_specs_order.clear()

	if event_config == null:
		return
	var cpp_stage: int = _get_cpp_stage_id()
	if cpp_stage < 0:
		return

	var is_glob: bool = _is_global_version()
	var ch_80: bool = _get_flag("is_channel_type_80_sub_8DAD87", false)
	var ch_81: bool = _get_flag("is_channel_type_81_sub_8DAD95", false)
	var ch_82: bool = _get_flag("is_channel_type_82_sub_8DADA3", false)
	var ch_120: bool = _get_flag("is_ladder_channel_120_sub_8DAD22", false)
	var ch_130: bool = _get_flag("is_battle_channel_130_sub_8DAF28", false)
	var shop_magic_11: bool = _get_flag("shop_magic_sub_stage_11", false)
	# U1 (sub_5E1C29 @ 0x005E228B): v5 = 43 (0x2B) in VN or ch130, 0 in Global non-ch130
	var v5: float = 0.0 if (is_glob and not ch_130) else 43.0
	var hide_promo_by_ch: bool = ch_82 or ((ch_80 or ch_81) and cpp_stage != 10)
	var v2: float = -76.0 if not is_glob else 0.0

	# U2 (sub_5E3BD9:0x5e3cd9..0x5e3d65): 6017 BtMagic & 6018 BtMagicMarket
	var magic_gate: bool = (not is_glob) and (not ch_80) and (not ch_81) and (not ch_82) and (not ch_120)
	var magic_stage_14: bool = (cpp_stage == 14) and shop_magic_11
	var magic_6017_vis: bool = magic_gate and event_config.is_global_bar_event_enabled("magic_box") and (cpp_stage == 11 or magic_stage_14 or cpp_stage == 21)
	var magic_market_6018_vis: bool = magic_gate and event_config.is_global_bar_event_enabled("magic_market") and (cpp_stage == 11 or magic_stage_14)

	# 1. Promo Group this[765] (6007..6009, 6024, 6025) — mutually exclusive single slot at (v2 + 545, 8)
	var promo_active_id: String = ""
	for pid: String in PROMO_GROUP_IDS:
		if event_config.is_global_bar_event_enabled(pid):
			promo_active_id = pid
			break
	if not promo_active_id.is_empty() and not is_glob:
		var p_gev: Dictionary = event_config.get_global_bar_event(promo_active_id)
		var p_vis: bool = (not hide_promo_by_ch) and _stage_in_list(cpp_stage, p_gev.get("visible_stages", []))
		if p_vis and not p_gev.is_empty():
			var p_dis: bool = _stage_in_list(cpp_stage, p_gev.get("disabled_stages", []))
			_activate_event_button(p_gev, Vector2(v2 + 545.0, 8.0), not p_dis, not p_dis)
		v2 -= 76.0

	# 2. 6010 Gachapon at (v2 + 545, 8)
	if event_config.is_global_bar_event_enabled("gachapon") and not is_glob:
		var g_gev: Dictionary = event_config.get_global_bar_event("gachapon")
		if not g_gev.is_empty() and _stage_in_list(cpp_stage, g_gev.get("visible_stages", [])):
			var g_dis: bool = _stage_in_list(cpp_stage, g_gev.get("disabled_stages", []))
			_activate_event_button(g_gev, Vector2(v2 + 545.0, 8.0), not g_dis, not g_dis)
		v2 -= 76.0

	# 3. 6028 AttendKing at (v2 + 578, 5) — stage 11 only, suppressed when 6017 BtMagic is visible
	if event_config.is_global_bar_event_enabled("attend_king") and not magic_6017_vis and cpp_stage == 11:
		var ak_gev: Dictionary = event_config.get_global_bar_event("attend_king")
		if not ak_gev.is_empty():
			_activate_event_button(ak_gev, Vector2(v2 + 578.0, 5.0), true, true)

	# 4. v18 group: 6022 SnowyChamp & 6016 Tournament (sub_5E50CD:401469-401509, sub_5E3BD9:0x5e3dae..0x5e3e2e)
	var v18: float = v2 - 43.0
	if not is_glob:
		if event_config.is_global_bar_event_enabled("snowy_champ") and not magic_6017_vis:
			var sc_gev: Dictionary = event_config.get_global_bar_event("snowy_champ")
			if not sc_gev.is_empty() and cpp_stage != 10 and _stage_in_list(cpp_stage, sc_gev.get("visible_stages", [])):
				_activate_event_button(sc_gev, Vector2(v18 + 528.0, 3.0), true, true)
		v18 -= 93.0
		var tourn_vis: bool = false
		if (ch_80 or ch_81) and cpp_stage != 10:
			tourn_vis = ch_80 and event_config.is_global_bar_event_enabled("tournament")
		else:
			tourn_vis = (cpp_stage == 11) and event_config.is_global_bar_event_enabled("tournament")
		if tourn_vis:
			var t_gev: Dictionary = event_config.get_global_bar_event("tournament")
			if not t_gev.is_empty():
				_activate_event_button(t_gev, Vector2(v18 + 545.0, 8.0), true, true)
		v18 -= 76.0

	# 5. Fixed-position verified events: 6027 SpecialLogin (426,5), 6032 CAHero (380,3), 6020 ConfusedFight (367,7)
	if event_config.is_global_bar_event_enabled("special_login") and not is_glob:
		var sl_gev: Dictionary = event_config.get_global_bar_event("special_login")
		if not sl_gev.is_empty() and cpp_stage != 10 and _stage_in_list(cpp_stage, sl_gev.get("visible_stages", [])):
			var sl_enabled: bool = (cpp_stage == 11)
			_activate_event_button(sl_gev, Vector2(426.0, 5.0), sl_enabled, sl_enabled)

	if event_config.is_global_bar_event_enabled("ca_hero") and cpp_stage == 11:
		var ch_gev: Dictionary = event_config.get_global_bar_event("ca_hero")
		if not ch_gev.is_empty():
			_activate_event_button(ch_gev, Vector2(380.0, 3.0), true, true)

	if event_config.is_global_bar_event_enabled("confused_fight"):
		var cf_gev: Dictionary = event_config.get_global_bar_event("confused_fight")
		if not cf_gev.is_empty() and cpp_stage != 10 and _stage_in_list(cpp_stage, cf_gev.get("visible_stages", [])):
			_activate_event_button(cf_gev, Vector2(367.0, 7.0), true, true)

	# 5b. Resolved U1/U2 middle slots anchored on v5 (43 VN / 0 Global non-ch130)
	if magic_6017_vis:
		var magic_gev: Dictionary = event_config.get_global_bar_event("magic_box")
		if not magic_gev.is_empty():
			_activate_event_button(magic_gev, Vector2(v5 + 216.0, 6.0), true, true)
	if magic_market_6018_vis:
		var mm_gev: Dictionary = event_config.get_global_bar_event("magic_market")
		if not mm_gev.is_empty():
			_activate_event_button(mm_gev, Vector2(v5 + 280.0, 6.0), true, true)

	# 6006 CouponShop at (v5 + 219, 6); hidden when 6018 BtMagicMarket visible or ch80/81/82/130
	if (
		not is_glob
		and event_config.is_global_bar_event_enabled("coupon_shop")
		and not magic_market_6018_vis
		and not (ch_80 or ch_81 or ch_82 or ch_130)
		and cpp_stage in [11, 14, 19, 20, 21]
	):
		var c_gev: Dictionary = event_config.get_global_bar_event("coupon_shop")
		if not c_gev.is_empty():
			_activate_event_button(c_gev, Vector2(v5 + 219.0, 6.0), true, true)

	if cpp_stage == 11:
		if event_config.is_global_bar_event_enabled("plant_tree"):
			var pt_gev: Dictionary = event_config.get_global_bar_event("plant_tree")
			if not pt_gev.is_empty():
				_activate_event_button(pt_gev, Vector2(v5 + 212.0, 4.0), true, true)
		if event_config.is_global_bar_event_enabled("iam_boss") and not magic_6017_vis:
			var ib_gev: Dictionary = event_config.get_global_bar_event("iam_boss")
			if not ib_gev.is_empty():
				_activate_event_button(ib_gev, Vector2(v5 + 212.0, 0.0), true, true)
		# sub_5DF7C6: 6029 BigEvent requires both big_event and dynamic_img_ctx
		if event_config.is_global_bar_event_enabled("big_event") and event_config.is_global_bar_event_enabled("dynamic_img_ctx"):
			var be_gev: Dictionary = event_config.get_global_bar_event("big_event")
			if not be_gev.is_empty():
				_activate_event_button(be_gev, Vector2(v5 + 212.0, 3.0), true, true)
		if event_config.is_global_bar_event_enabled("quest_marble"):
			var qm_gev: Dictionary = event_config.get_global_bar_event("quest_marble")
			if not qm_gev.is_empty():
				_activate_event_button(qm_gev, Vector2(v5 + 212.0, 4.0), true, true)
		if event_config.is_global_bar_event_enabled("level_bar"):
			var lv_gev: Dictionary = event_config.get_global_bar_event("level_bar")
			if not lv_gev.is_empty():
				_activate_event_button(lv_gev, Vector2(v5 + 212.0, 3.0), true, true)
		if event_config.is_global_bar_event_enabled("capoint_bar"):
			var ca_gev: Dictionary = event_config.get_global_bar_event("capoint_bar")
			if not ca_gev.is_empty():
				_activate_event_button(ca_gev, Vector2(v5 + 212.0, 3.0), true, true)

	# 6. Dynamic left-flowing vector 6037..6041 anchored at x = 470 (sub_5E0EB5, stage 11 only)
	if cpp_stage == 11:
		var flow_x: float = DYNAMIC_EVENT_ANCHOR_X
		for did: String in DYNAMIC_FLOW_IDS:
			if not event_config.is_global_bar_event_enabled(did):
				continue
			var d_gev: Dictionary = event_config.get_global_bar_event(did)
			if d_gev.is_empty():
				continue
			var dbtn: CACtrlButton = _ensure_event_button(d_gev)
			var dw: float = dbtn.size.x
			if dbtn.has_orig_sprite and dbtn.sprite_res != null and dbtn.sprite_res.is_valid():
				dw = dbtn.sprite_res.get_frame_size(0).x
			var def_pos_v: Variant = d_gev.get("pos", [0, 3])
			var def_pos: Array = def_pos_v as Array if def_pos_v is Array else []
			var dy: float = float(def_pos[1]) if def_pos.size() >= 2 else 3.0
			var dx: float = flow_x - dw
			_activate_event_button(d_gev, Vector2(dx, dy), true, true)
			flow_x = flow_x - dw - 2.0

	# 7. Any explicit pos override provided in JSON for U3 slots (never guessed when pos == null)
	for gev: Dictionary in event_config.get_active_global_bar_events(cpp_stage):
		var gid: String = str(gev.get("id", ""))
		if _event_specs_order.has(gid) or PROMO_GROUP_IDS.has(gid) or DYNAMIC_FLOW_IDS.has(gid):
			continue
		if gid in [
			"gachapon", "attend_king", "snowy_champ", "tournament",
			"special_login", "ca_hero", "confused_fight",
			"coupon_shop", "magic_box", "magic_market", "plant_tree",
			"iam_boss", "big_event", "quest_marble", "level_bar",
			"capoint_bar", "dynamic_img_ctx",
		]:
			continue
		var pos_v: Variant = gev.get("pos", null)
		if not (pos_v is Array) or (pos_v as Array).size() < 2:
			continue
		if _is_event_blocked_by_channel(gev):
			continue
		var arr_pos: Array = pos_v as Array
		var en_v: Variant = gev.get("enabled_stages", [])
		var dis_v: Variant = gev.get("disabled_stages", [])
		var en_stages: Array = en_v as Array if en_v is Array else []
		var dis_stages: Array = dis_v as Array if dis_v is Array else []
		var is_en: bool = true
		if not en_stages.is_empty():
			is_en = _stage_in_list(cpp_stage, en_stages)
		elif _stage_in_list(cpp_stage, dis_stages):
			is_en = false
		_activate_event_button(gev, Vector2(float(arr_pos[0]), float(arr_pos[1])), is_en, is_en)


func _activate_event_button(gev: Dictionary, pos_v: Vector2, enabled: bool, play_anim: bool) -> void:
	var gid: String = str(gev.get("id", ""))
	var meta: Dictionary = EVENT_FALLBACK_METADATA.get(gid, {}) as Dictionary
	var lbl: String = str(meta.get("label", str(gev.get("c_name", gid))))
	var fsize: Vector2 = meta.get("size", Vector2(48.0, 26.0)) as Vector2
	var ebtn: CACtrlButton = _ensure_event_button(gev)
	ebtn.no_fallback_draw = no_fallback_draw
	var raw_act_sprites: Variant = gev.get("sprites", [])
	var act_sprites: Array = raw_act_sprites as Array if raw_act_sprites is Array else []
	ebtn.bind_sprite(
		img_lib,
		act_sprites,
		pos_v,
		lbl,
		fsize,
		"blue",
		true
	)
	_clamp_button_rect(ebtn)
	ebtn.visible = true
	ebtn.enable_btn(enabled)
	if not _event_specs_order.has(gid):
		_event_specs_order.append(gid)

	var anim_img: CACtrlImage = _event_anims.get(gid, null) as CACtrlImage
	if anim_img != null:
		var raw_anim_cands: Variant = gev.get("anim_sprites", [])
		var anim_cands: Array = raw_anim_cands as Array if raw_anim_cands is Array else []
		if play_anim and img_lib != null and not anim_cands.is_empty():
			var ok: bool = anim_img.bind_sprite(img_lib, anim_cands, Vector2.ZERO, true, Vector2.ZERO, true, true)
			anim_img.visible = ok
			anim_img.set_playing(ok, true)
		else:
			anim_img.visible = false
			anim_img.set_playing(false)


func _is_event_blocked_by_channel(gev: Dictionary) -> bool:
	var blocked_v: Variant = gev.get("blocked_by_channel_flags", [])
	if blocked_v is Array:
		for f_var in (blocked_v as Array):
			if _get_flag(str(f_var), false):
				return true
	return false


func _stage_in_list(cpp_stage: int, list_v: Variant) -> bool:
	if not (list_v is Array):
		return false
	for item_v in (list_v as Array):
		if int(item_v) == cpp_stage:
			return true
	return false


func _show_basket_popup_for(btn: CACtrlButton) -> void:
	if _basket_popup == null or btn == null:
		return
	var pop_sz: Vector2 = _basket_popup.get_popup_size()
	var px: float = clampf(btn.position.x + (btn.size.x - pop_sz.x) * 0.5, 0.0, BAR_SIZE.x - pop_sz.x)
	_basket_popup.position = Vector2(px, -pop_sz.y)
	_basket_popup.size = pop_sz
	_basket_popup.visible = true
	_basket_popup.queue_redraw()


func hide_basket_popup() -> void:
	if _basket_popup != null:
		_basket_popup.visible = false


func set_action_enabled(action_key: String, enabled: bool, tip: String = "") -> void:
	if enabled:
		_disabled_keys.erase(action_key)
	else:
		_disabled_keys[action_key] = true
	var btn: CACtrlButton = _buttons.get(action_key, null) as CACtrlButton
	if btn != null:
		if not tip.is_empty():
			btn.tooltip_text = tip
		_apply_single_state(action_key, btn)
	var mbtn: CACtrlButton = _menu_buttons.get(action_key, null) as CACtrlButton
	if mbtn != null:
		mbtn.enable_btn(enabled)
		_update_menu_item_visual(action_key, false)


func set_action_visible(action_key: String, vis: bool) -> void:
	if vis:
		_hidden_keys.erase(action_key)
	else:
		_hidden_keys[action_key] = true
	var btn: CACtrlButton = _buttons.get(action_key, null) as CACtrlButton
	if btn != null:
		_apply_single_state(action_key, btn)


func get_button(action_key: String) -> CACtrlButton:
	return _buttons.get(action_key, null) as CACtrlButton


func get_menu_button(action_key: String) -> CACtrlButton:
	return _menu_buttons.get(action_key, null) as CACtrlButton


func get_event_button(event_id: String) -> CACtrlButton:
	return _event_buttons.get(event_id, null) as CACtrlButton


func get_visible_bar_buttons() -> Array[CACtrlButton]:
	var out: Array[CACtrlButton] = []
	for spec: Dictionary in BUTTON_SPECS:
		var key: String = str(spec["key"])
		var btn: CACtrlButton = _buttons.get(key, null) as CACtrlButton
		if btn != null and btn.visible:
			out.append(btn)
	return out


func get_visible_event_buttons() -> Array[CACtrlButton]:
	var out: Array[CACtrlButton] = []
	for gid: String in _event_specs_order:
		var ebtn: CACtrlButton = _event_buttons.get(gid, null) as CACtrlButton
		if ebtn != null and ebtn.visible:
			out.append(ebtn)
	return out


func toggle_menu() -> void:
	if _menu_popup == null:
		return
	hide_basket_popup()
	_menu_popup.visible = not _menu_popup.visible
	if _menu_popup.visible:
		_layout_menu_popup()
		_sync_menu_states()


func hide_menu() -> void:
	if _menu_popup != null:
		_menu_popup.visible = false


func is_menu_open() -> bool:
	return _menu_popup != null and _menu_popup.visible


func get_bar_y() -> float:
	return position.y


func _apply_button_states() -> void:
	for key_var in _buttons.keys():
		var key: String = str(key_var)
		var btn: CACtrlButton = _buttons[key] as CACtrlButton
		if btn != null:
			_apply_single_state(key, btn)
	_sync_menu_states()


func _sync_menu_states() -> void:
	for mkey_var in _menu_buttons.keys():
		var mkey: String = str(mkey_var)
		var mbtn: CACtrlButton = _menu_buttons[mkey] as CACtrlButton
		if mbtn != null:
			var is_dis: bool = bool(_disabled_keys.get(mkey, false))
			mbtn.enable_btn(not is_dis)
			_update_menu_item_visual(mkey, false)


func _apply_single_state(key: String, btn: CACtrlButton) -> void:
	var is_dis: bool = bool(_disabled_keys.get(key, false))
	var is_hid: bool = bool(_hidden_keys.get(key, false))
	btn.enable_btn(not is_dis)
	btn.visible = not is_hid


func _has_stage_background() -> bool:
	var p: Node = get_parent()
	if p is CAStageBaseView:
		var sv := p as CAStageBaseView
		return sv.has_stage_bg or sv.has_bg_sprite
	return false


func _draw() -> void:
	var drew_bg: bool = false
	if _bg_sprite_res != null and _bg_sprite_res.is_valid():
		var bg_tex: Texture2D = _bg_sprite_res.get_frame_texture(0)
		if bg_tex != null:
			draw_texture_rect(bg_tex, Rect2(Vector2.ZERO, BAR_SIZE), false)
			drew_bg = true

	if not drew_bg and not _has_stage_background() and not no_fallback_draw:
		draw_rect(Rect2(Vector2.ZERO, BAR_SIZE), Color(0.06, 0.22, 0.46, 0.96), true)
		draw_line(Vector2(0.0, 0.0), Vector2(BAR_SIZE.x, 0.0), Color(0.45, 0.78, 1.0, 0.95), 2.0)
		draw_line(Vector2(0.0, 2.0), Vector2(BAR_SIZE.x, 2.0), Color(0.14, 0.40, 0.76, 0.9), 1.0)

	# sub_5DE773 (ca_part1.c:396948-396956): draw GlobalUI/GlobalBar (this[52]) at (x_6006 - 11, y_6006)
	var btn_coupon: CACtrlButton = _buttons.get("coupon_shop", _event_buttons.get("coupon_shop", null)) as CACtrlButton
	if not _is_global_version() and btn_coupon != null and btn_coupon.visible and _separator_res != null and _separator_res.is_valid():
		var sep_tex: Texture2D = _separator_res.get_frame_texture(0)
		if sep_tex != null:
			var sep_pos: Vector2 = Vector2(btn_coupon.orig_pos.x - 11.0, btn_coupon.orig_pos.y) + _separator_res.get_frame_offset(0)
			draw_texture(sep_tex, sep_pos)


class _MenuPopupControl:
	extends Control

	var owner_bar: CACtrlGlobalBar = null
	var bg_res: CAImageResource = null
	var icon_res: CAImageResource = null
	var icon_dis_res: CAImageResource = null
	var no_fallback_draw: bool = false

	func _init(p_owner: CACtrlGlobalBar = null) -> void:
		owner_bar = p_owner
		mouse_filter = Control.MOUSE_FILTER_PASS

	func _draw() -> void:
		if bg_res != null and bg_res.is_valid():
			var tex: Texture2D = bg_res.get_frame_texture(0)
			if tex != null:
				draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)
				return
		if not no_fallback_draw:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.90, 0.95, 1.0, 0.96), true)
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.22, 0.52, 0.88, 0.95), false, 1.5)


class _MenuItemIconOverlay:
	extends Control

	var frame_index: int = 0
	var icon_res: CAImageResource = null

	func _init(p_frame: int = 0) -> void:
		frame_index = p_frame
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if icon_res == null or not icon_res.is_valid():
			return
		var fcnt: int = icon_res.get_frame_count()
		if fcnt <= 0:
			return
		var idx: int = clampi(frame_index, 0, fcnt - 1)
		var tex: Texture2D = icon_res.get_frame_texture(idx)
		if tex != null:
			draw_texture(tex, icon_res.get_frame_offset(idx))


class _BasketPopupControl:
	extends Control

	const DEFAULT_SIZE: Vector2 = Vector2(86.0, 72.0)

	var bg_res: CAImageResource = null
	var no_fallback_draw: bool = false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = DEFAULT_SIZE

	func get_popup_size() -> Vector2:
		if bg_res != null and bg_res.is_valid():
			var fsz: Vector2 = bg_res.get_frame_size(0)
			if fsz.x > 0.0 and fsz.y > 0.0:
				return Vector2(86.0, fsz.y)
		return DEFAULT_SIZE

	func _draw() -> void:
		if bg_res != null and bg_res.is_valid():
			var tex: Texture2D = bg_res.get_frame_texture(0)
			if tex != null:
				draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)
				return
		if not no_fallback_draw:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.92, 0.96, 1.0, 0.95), true)
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.24, 0.56, 0.88, 0.95), false, 1.5)
