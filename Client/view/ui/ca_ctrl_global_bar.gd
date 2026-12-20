# @orig_class: CGlobalUI, CGlobalButtonDlg, CGlobalButtonMenuDlg
# @port_phase: P2_UI_CORE
class_name CACtrlGlobalBar
extends Control

# Shared 800x34 bottom navigation bar mirroring Crazy Arcade's CGlobalButtonDlg
# (dword_E30CD8 = (0, 566, 800, 34), sub_5E4572, sub_5E568C, sub_5E50CD, sub_5E1C29,
# sub_5E229A, sub_5E2E93, sub_5E316B, sub_5E3BD9, sub_5DE0D8) and its 11-entry popup menu
# CGlobalButtonMenuDlg (sub_4AD886, sub_4ADE07, sub_4AD651).
#
# Verified VN binary ground truth (sub_40176C() == 0):
#   - 6003 (BtSquare) / 6004 (BtLobby) are dead code (`!sub_40176C() && sub_40176C()` -> false),
#     so v53 stays 0 and 6005 (BtUserMarket) is placed at (212, 6).
#   - Exactly 9 fixed core buttons are always created & visible on the bar:
#     6035 ToggleUI (2,4), 6000 BtMenu (17,6), 6001 BtBack (101,6), 6002 BtShop (144,6),
#     6005 BtUserMarket (212,6), 6011 BtQuest (551,6), 6012 BtMyitem (627,6),
#     6013 BtMessenger (706,6), 6014 BtExit (749,6).

signal action_triggered(action_key: String)
signal command_triggered(ctrl_id: int)

const BAR_POS: Vector2 = Vector2(0.0, 566.0)
const BAR_SIZE: Vector2 = Vector2(800.0, 34.0)

const ID_OPTION: int = 6000
const ID_BACK: int = 6001
const ID_SHOP: int = 6002
const ID_MARKET: int = 6005
const ID_GUIDE: int = 6009
const ID_QUEST: int = 6011
const ID_MYITEM: int = 6012
const ID_MESSENGER: int = 6013
const ID_EXIT: int = 6014
const ID_TOGGLE_UI: int = 6035
const ID_MENU_MYINFO: int = 6102
const ID_MENU_MYGUILD: int = 6103

const CORE_BUTTON_COUNT: int = 9

# Exact 9 always-visible buttons from sub_5E50CD -> sub_5E316B / sub_5E1C29 / sub_5E2E93 / sub_5E229A
const BUTTON_SPECS: Array[Dictionary] = [
	{
		"key": "toggle_ui",
		"id": ID_TOGGLE_UI,
		"x": 2.0,
		"y": 4.0,
		"sprites": ["LobbySquare/GlobalButtonDlg_Bt_ToggleUI"],
		"label": "▲",
		"fallback_size": Vector2(14.0, 26.0),
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"tooltip": "Bật/tắt giao diện Quảng trường",
	},
	{
		"key": "option",
		"id": ID_OPTION,
		"x": 17.0,
		"y": 6.0,
		"sprites": ["GlobalUI/BtMenu", "GlobalUI/MenuIcon"],
		"label": "Menu",
		"fallback_size": Vector2(72.0, 24.0),
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"tooltip": "Menu hệ thống",
	},
	{
		"key": "back",
		"id": ID_BACK,
		"x": 101.0,
		"y": 6.0,
		"sprites": ["GlobalUI/BtBack"],
		"label": "Lùi",
		"fallback_size": Vector2(31.0, 24.0),
		"variant": "blue",
		"sound": "Bt_c_Out",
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
		"sound": "Bt_c_Pop",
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
		"sound": "Bt_c_Pop",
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
		"tooltip": "Nhiệm vụ",
	},
	{
		"key": "myitem",
		"id": ID_MYITEM,
		"x": 627.0,
		"y": 6.0,
		"sprites": ["GlobalUI/BtMyInfo", "GlobalUI/BtMyitem"],
		"label": "Cá nhân",
		"fallback_size": Vector2(67.0, 24.0),
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"tooltip": "Cá nhân",
	},
	{
		"key": "messenger",
		"id": ID_MESSENGER,
		"x": 706.0,
		"y": 6.0,
		"sprites": ["GlobalUI/BtMessenger"],
		"label": "Bạn",
		"fallback_size": Vector2(31.0, 24.0),
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"tooltip": "Bạn bè / Tin nhắn",
	},
	{
		"key": "exit",
		"id": ID_EXIT,
		"x": 749.0,
		"y": 6.0,
		"sprites": ["GlobalUI/BtExit", "GlobalUI/BtBack"],
		"label": "X",
		"fallback_size": Vector2(31.0, 24.0),
		"variant": "red",
		"sound": "Bt_c_Out",
		"tooltip": "Thoát",
	},
]

# Exact 11 CGlobalButtonMenuDlg vertical popup entries (sub_4ADE07 / sub_4AD4E5, items 0..10)
const MENU_ITEM_SPECS: Array[Dictionary] = [
	{"key": "shop", "id": ID_SHOP, "label": "Cửa hàng", "variant": "blue", "sound": "Bt_c_Pop"},
	{"key": "myitem", "id": ID_MYITEM, "label": "Cá nhân", "variant": "blue", "sound": "Bt_c_Pop"},
	{"key": "profile", "id": ID_MENU_MYINFO, "label": "Hồ sơ", "variant": "blue", "sound": "Bt_c_Pop"},
	{"key": "guild", "id": ID_MENU_MYGUILD, "label": "Bang hội", "variant": "blue", "sound": "Bt_c_Pop"},
	{"key": "quest", "id": ID_QUEST, "label": "Nhiệm vụ", "variant": "blue", "sound": "Bt_c_Pop"},
	{"key": "market", "id": ID_MARKET, "label": "Chợ giao dịch", "variant": "blue", "sound": "Bt_c_Pop"},
	{"key": "messenger", "id": ID_MESSENGER, "label": "Bạn bè", "variant": "blue", "sound": "Bt_c_Pop"},
	{"key": "option", "id": ID_OPTION, "label": "Cài đặt", "variant": "blue", "sound": "Bt_c_Pop"},
	{"key": "guide", "id": ID_GUIDE, "label": "Hướng dẫn", "variant": "green", "sound": "Bt_c_Pop"},
	{"key": "back", "id": ID_BACK, "label": "Quay lại", "variant": "blue", "sound": "Bt_c_Out"},
	{"key": "exit", "id": ID_EXIT, "label": "Thoát", "variant": "red", "sound": "Bt_c_Out"},
]

var stage_key: String = "lobby"
var img_lib: CAImageLib = null
var _bg_sprite_res: CAImageResource = null
var _buttons: Dictionary = {} # key -> CACtrlButton
var _menu_popup: PanelContainer = null
var _menu_buttons: Dictionary = {} # key -> CACtrlButton
var _disabled_keys: Dictionary = {} # key -> bool
var _hidden_keys: Dictionary = {} # key -> bool
var no_fallback_draw: bool = false


func _init(p_stage_key: String = "lobby") -> void:
	stage_key = p_stage_key
	position = BAR_POS
	size = BAR_SIZE
	clip_contents = false
	mouse_filter = Control.MOUSE_FILTER_PASS
	_build_buttons()
	_build_menu_popup()
	configure_for_stage(stage_key)


func set_no_fallback_draw(flag: bool) -> void:
	no_fallback_draw = flag
	for spec: Dictionary in BUTTON_SPECS:
		var key: String = str(spec["key"])
		var btn: CACtrlButton = _buttons.get(key, null) as CACtrlButton
		if btn != null:
			btn.no_fallback_draw = flag
			if not btn.has_orig_sprite:
				btn.bind_sprite(
					img_lib,
					spec["sprites"] as Array,
					Vector2(float(spec["x"]), float(spec["y"])),
					str(spec["label"]),
					spec["fallback_size"] as Vector2,
					str(spec["variant"]),
					true
				)
				btn.add_theme_font_size_override("font_size", 10)
				_clamp_button_rect(btn)
	for mspec: Dictionary in MENU_ITEM_SPECS:
		var mkey: String = str(mspec["key"])
		var mbtn: CACtrlButton = _menu_buttons.get(mkey, null) as CACtrlButton
		if mbtn != null:
			mbtn.no_fallback_draw = flag
			if not mbtn.has_orig_sprite:
				mbtn.bind_sprite(null, [], Vector2.ZERO, str(mspec["label"]), Vector2(106.0, 21.0), str(mspec["variant"]), false)
				mbtn.add_theme_font_size_override("font_size", 10)
	if _menu_popup != null:
		if flag:
			_menu_popup.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		else:
			CAOrigUI.style_dialog_panel(_menu_popup)
	queue_redraw()


func _build_buttons() -> void:
	for spec: Dictionary in BUTTON_SPECS:
		var key: String = str(spec["key"])
		var cid: int = int(spec["id"])
		var bpos := Vector2(float(spec["x"]), float(spec["y"]))
		var btn := CACtrlButton.new(cid, bpos)
		btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
		btn.click_sound_wave = str(spec["sound"])
		btn.hover_sound_wave = "Bt_r_Default"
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
			var active_id: int = btn.control_id
			action_triggered.emit(key_cap)
			command_triggered.emit(active_id)
		)
		add_child(btn)
		_buttons[key] = btn


func _build_menu_popup() -> void:
	_menu_popup = PanelContainer.new()
	var menu_w: float = 122.0
	var menu_h: float = float(MENU_ITEM_SPECS.size()) * 24.0 + 16.0
	_menu_popup.position = Vector2(4.0, -menu_h - 2.0)
	_menu_popup.size = Vector2(menu_w, menu_h)
	_menu_popup.visible = false
	_menu_popup.z_index = 40
	CAOrigUI.style_dialog_panel(_menu_popup)
	add_child(_menu_popup)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	_menu_popup.add_child(vb)

	for mspec: Dictionary in MENU_ITEM_SPECS:
		var mkey: String = str(mspec["key"])
		var mid: int = int(mspec["id"])
		var mbtn := CACtrlButton.new(mid, Vector2.ZERO)
		mbtn.click_sound_wave = str(mspec["sound"])
		mbtn.bind_sprite(
			null,
			[],
			Vector2.ZERO,
			str(mspec["label"]),
			Vector2(106.0, 21.0),
			str(mspec["variant"]),
			false
		)
		mbtn.add_theme_font_size_override("font_size", 10)
		var key_cap: String = mkey
		var id_cap: int = mid
		mbtn.pressed.connect(func() -> void:
			hide_menu()
			action_triggered.emit(key_cap)
			command_triggered.emit(id_cap)
		)
		vb.add_child(mbtn)
		_menu_buttons[mkey] = mbtn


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


func bind_assets(p_img_lib: CAImageLib) -> void:
	img_lib = p_img_lib
	# CGlobalButtonDlg dialog rect is fixed at (0, 566, 800, 34) (dword_E30CD8).
	# GlobalUI/GlobalBar is a 2x14 separator next to BtCouponShop, never the bar height/background.
	position = BAR_POS
	size = BAR_SIZE
	# sub_5E4572 (ca_part1.c:401091-401093): loads LobbySquare/GlobalButtonDlg_Img_BG (fallback GlobalUI/Dlg_Back)
	_bg_sprite_res = (
		img_lib.load_sprite_candidates(["LobbySquare/GlobalButtonDlg_Img_BG", "GlobalUI/Dlg_Back"])
		if img_lib != null
		else null
	)

	for spec: Dictionary in BUTTON_SPECS:
		var key: String = str(spec["key"])
		var btn: CACtrlButton = _buttons.get(key, null) as CACtrlButton
		if btn == null:
			continue
		_bind_single_button_spec(spec, btn)

	_apply_button_states()
	queue_redraw()


func _bind_single_button_spec(spec: Dictionary, btn: CACtrlButton) -> void:
	var bpos := Vector2(float(spec["x"]), float(spec["y"]))
	var fsize: Vector2 = spec["fallback_size"] as Vector2
	var sprites: Array = spec["sprites"] as Array
	var lbl: String = str(spec["label"])
	var tip: String = str(spec["tooltip"])
	var cid: int = int(spec["id"])

	btn.control_id = cid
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
	_disabled_keys.clear()
	_hidden_keys.clear()

	# Reset default tooltips; all 9 core buttons remain visible across all stages
	for spec: Dictionary in BUTTON_SPECS:
		var key: String = str(spec["key"])
		var btn: CACtrlButton = _buttons.get(key, null) as CACtrlButton
		if btn != null:
			btn.tooltip_text = str(spec["tooltip"])

	# Stage permissions matching CGlobalButtonDlg::UpdateStageState (sub_5E3BD9),
	# sub_5E01AA (6035 ToggleUI), sub_5DF8BA (6011 Quest + 6012 MyItem + Menu MyInfo/MyQuest),
	# sub_5DF916 (6005 Market), sub_5DE026 (6002 Shop), and CGlobalButtonMenuDlg::Show (sub_4AD651)
	match stage_key:
		"server":
			set_action_enabled("toggle_ui", false, "Chuyển giao diện Quảng trường (Chỉ mở ở Sảnh Chờ)")
			set_action_enabled("shop", false, "Cửa hàng (Vào kênh để mở)")
			set_action_enabled("market", false, "Chợ giao dịch (Vào kênh để mở)")
			set_action_enabled("quest", false, "Nhiệm vụ (Vào kênh để mở)")
			set_action_enabled("myitem", false, "Cá nhân (Vào kênh để mở)")
			set_action_enabled("profile", false)
			set_action_enabled("guild", false)
			set_action_enabled("messenger", true, "Bạn bè / Tin nhắn")
			set_action_enabled("back", true, "Quay lại màn hình đăng nhập")
			set_action_enabled("exit", true, "Thoát trò chơi")
		"lobby":
			set_action_enabled("toggle_ui", true, "Bật/tắt giao diện Quảng trường")
			set_action_enabled("back", true, "Đổi kênh / Chọn lại máy chủ")
			set_action_enabled("exit", true, "Thoát trò chơi")
		"lobby_square":
			set_action_enabled("toggle_ui", true, "Quay lại giao diện Sảnh Chờ")
			set_action_enabled("back", true, "Quay lại Sảnh Chờ")
			set_action_enabled("exit", true, "Thoát trò chơi")
		"prepare":
			set_action_enabled("toggle_ui", false, "Chuyển giao diện Quảng trường (Chỉ mở ở Sảnh Chờ)")
			set_action_enabled("back", true, "Rời phòng chờ")
			set_action_enabled("shop", false, "Cửa hàng (Rời phòng để mở)")
			set_action_enabled("market", false, "Chợ giao dịch (Rời phòng để mở)")
			set_action_enabled("exit", true, "Thoát trò chơi")
		"shop":
			set_action_enabled("toggle_ui", false, "Chuyển giao diện Quảng trường (Chỉ mở ở Sảnh Chờ)")
			set_action_enabled("back", true, "Quay lại Sảnh Chờ")
			set_action_enabled("shop", false, "Đang ở trong Cửa hàng")
			set_action_enabled("exit", true, "Thoát trò chơi")
		_:
			pass

	_apply_button_states()
	queue_redraw()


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


func get_visible_bar_buttons() -> Array[CACtrlButton]:
	var out: Array[CACtrlButton] = []
	for spec: Dictionary in BUTTON_SPECS:
		var key: String = str(spec["key"])
		var btn: CACtrlButton = _buttons.get(key, null) as CACtrlButton
		if btn != null and btn.visible:
			out.append(btn)
	return out


func toggle_menu() -> void:
	if _menu_popup == null:
		return
	_menu_popup.visible = not _menu_popup.visible
	if _menu_popup.visible:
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
	# CGlobalButtonDlg (sub_5E4572 / CUIDialog::OnDraw) draws LobbySquare/GlobalButtonDlg_Img_BG
	# (or GlobalUI/Dlg_Back) as its 800x34 bar backdrop at (0, 566).
	if _bg_sprite_res != null and _bg_sprite_res.is_valid():
		var bg_tex: Texture2D = _bg_sprite_res.get_frame_texture(0)
		if bg_tex != null:
			draw_texture_rect(bg_tex, Rect2(Vector2.ZERO, BAR_SIZE), false)
			return
	if _has_stage_background() or no_fallback_draw:
		return
	draw_rect(Rect2(Vector2.ZERO, BAR_SIZE), Color(0.06, 0.22, 0.46, 0.96), true)
	draw_line(Vector2(0.0, 0.0), Vector2(BAR_SIZE.x, 0.0), Color(0.45, 0.78, 1.0, 0.95), 2.0)
	draw_line(Vector2(0.0, 2.0), Vector2(BAR_SIZE.x, 2.0), Color(0.14, 0.40, 0.76, 0.9), 1.0)
