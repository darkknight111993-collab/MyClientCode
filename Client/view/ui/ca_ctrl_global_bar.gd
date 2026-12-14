# @orig_class: CGlobalUI, CGlobalButtonDlg
# @port_phase: P2_UI_CORE
class_name CACtrlGlobalBar
extends Control

# Reusable 800x40 bottom navigation bar mirroring Crazy Arcade's CGlobalUI / CGlobalButtonDlg.
# Renders GlobalUI/GlobalBar and the 8 standard shortcut buttons at exact original X offsets
# (ca_part1.c:399112-399491), with stage-aware enable/disable presets and clean fallback styling.

signal action_triggered(action_key: String)
signal command_triggered(ctrl_id: int)

const ID_OPTION: int = 6000
const ID_BACK: int = 6001
const ID_SHOP: int = 6002
const ID_MARKET: int = 6005
const ID_GUIDE: int = 6009
const ID_MYITEM: int = 6012
const ID_MESSENGER: int = 6013
const ID_EXIT: int = 6014

const BUTTON_SPECS: Array[Dictionary] = [
	{
		"key": "option",
		"id": ID_OPTION,
		"x": 17.0,
		"sprites": ["GlobalUI/BtMenu", "GlobalUI/MenuIcon"],
		"label": "Cài đặt",
		"fallback_size": Vector2(76.0, 28.0),
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"tooltip": "Cài đặt hệ thống",
	},
	{
		"key": "back",
		"id": ID_BACK,
		"x": 101.0,
		"sprites": ["GlobalUI/BtBack"],
		"label": "Quay lại",
		"fallback_size": Vector2(40.0, 28.0),
		"variant": "blue",
		"sound": "Bt_c_Out",
		"tooltip": "Quay lại",
	},
	{
		"key": "shop",
		"id": ID_SHOP,
		"x": 144.0,
		"sprites": ["GlobalUI/BtShop"],
		"label": "Cửa hàng",
		"fallback_size": Vector2(64.0, 28.0),
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"tooltip": "Cửa hàng vật phẩm",
	},
	{
		"key": "market",
		"id": ID_MARKET,
		"x": 212.0,
		"sprites": ["GlobalUI/BtUserMarket"],
		"label": "Chợ",
		"fallback_size": Vector2(64.0, 28.0),
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"tooltip": "Chợ giao dịch",
	},
	{
		"key": "myitem",
		"id": ID_MYITEM,
		"x": 627.0,
		"sprites": ["GlobalUI/BtMyitem"],
		"label": "Túi đồ",
		"fallback_size": Vector2(32.0, 28.0),
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"tooltip": "Túi đồ của tôi",
	},
	{
		"key": "guide",
		"id": ID_GUIDE,
		"x": 662.0,
		"sprites": ["GlobalUI/Bt_IconHelp"],
		"label": "Hướng dẫn",
		"fallback_size": Vector2(40.0, 28.0),
		"variant": "green",
		"sound": "Bt_c_Pop",
		"tooltip": "Hướng dẫn chơi",
	},
	{
		"key": "messenger",
		"id": ID_MESSENGER,
		"x": 706.0,
		"sprites": ["GlobalUI/BtMessenger"],
		"label": "Bạn bè",
		"fallback_size": Vector2(40.0, 28.0),
		"variant": "blue",
		"sound": "Bt_c_Pop",
		"tooltip": "Bạn bè / Tin nhắn",
	},
	{
		"key": "exit",
		"id": ID_EXIT,
		"x": 749.0,
		"sprites": ["GlobalUI/BtExit", "GlobalUI/BtBack"],
		"label": "Thoát",
		"fallback_size": Vector2(44.0, 28.0),
		"variant": "red",
		"sound": "Bt_c_Out",
		"tooltip": "Thoát",
	},
]

var stage_key: String = "lobby"
var img_lib: CAImageLib = null
var _spr_global_bar: CAImageResource = null
var _bar_height: float = 40.0
var _buttons: Dictionary = {} # key -> CACtrlButton
var _disabled_keys: Dictionary = {} # key -> bool
var _hidden_keys: Dictionary = {} # key -> bool
var _hide_disabled_when_no_sprite: bool = false


func _init(p_stage_key: String = "lobby") -> void:
	stage_key = p_stage_key
	position = Vector2(0.0, 560.0)
	size = Vector2(800.0, 40.0)
	mouse_filter = Control.MOUSE_FILTER_PASS
	_build_buttons()
	configure_for_stage(stage_key)


func _build_buttons() -> void:
	for spec: Dictionary in BUTTON_SPECS:
		var key: String = str(spec["key"])
		var cid: int = int(spec["id"])
		var bx: float = float(spec["x"])
		var btn := CACtrlButton.new(cid, Vector2(bx, 6.0))
		btn.click_sound_wave = str(spec["sound"])
		btn.tooltip_text = str(spec["tooltip"])
		var fsize: Vector2 = spec["fallback_size"] as Vector2
		btn.bind_sprite(
			null,
			[],
			Vector2(bx, 6.0),
			str(spec["label"]),
			fsize,
			str(spec["variant"]),
			true
		)
		var key_cap: String = key
		var id_cap: int = cid
		btn.pressed.connect(func() -> void:
			action_triggered.emit(key_cap)
			command_triggered.emit(id_cap)
		)
		add_child(btn)
		_buttons[key] = btn


func bind_assets(p_img_lib: CAImageLib) -> void:
	img_lib = p_img_lib
	_spr_global_bar = img_lib.load_sprite_candidates(["GlobalUI/GlobalBar"]) if img_lib != null else null
	_bar_height = 40.0
	if _spr_global_bar != null and _spr_global_bar.is_valid():
		var tex: Texture2D = _spr_global_bar.get_frame_texture(0)
		if tex != null and tex.get_height() > 0:
			_bar_height = float(tex.get_height())
	position = Vector2(0.0, 600.0 - _bar_height)
	size = Vector2(800.0, _bar_height)

	for spec: Dictionary in BUTTON_SPECS:
		var key: String = str(spec["key"])
		var btn: CACtrlButton = _buttons.get(key, null) as CACtrlButton
		if btn == null:
			continue
		var bx: float = float(spec["x"])
		var fsize: Vector2 = spec["fallback_size"] as Vector2
		btn.bind_sprite(
			img_lib,
			spec["sprites"] as Array,
			Vector2(bx, 6.0),
			str(spec["label"]),
			fsize,
			str(spec["variant"]),
			true
		)
	_apply_button_states()
	queue_redraw()


func configure_for_stage(p_stage_key: String) -> void:
	stage_key = p_stage_key
	_disabled_keys.clear()
	_hidden_keys.clear()
	_hide_disabled_when_no_sprite = false

	# Reset default tooltips first
	for spec: Dictionary in BUTTON_SPECS:
		var key: String = str(spec["key"])
		var btn: CACtrlButton = _buttons.get(key, null) as CACtrlButton
		if btn != null:
			btn.tooltip_text = str(spec["tooltip"])

	match stage_key:
		"server":
			_hide_disabled_when_no_sprite = true
			set_action_enabled("shop", false, "Cửa hàng (Vào kênh để mở)")
			set_action_enabled("market", false, "Chợ giao dịch (Vào kênh để mở)")
			set_action_enabled("myitem", false, "Túi đồ của tôi (Vào kênh để mở)")
			set_action_enabled("messenger", false, "Bạn bè / Tin nhắn (Vào kênh để mở)")
			set_action_enabled("back", true, "Quay lại màn hình đăng nhập")
			set_action_enabled("exit", true, "Đăng xuất")
		"lobby":
			set_action_enabled("back", true, "Đổi kênh / Chọn lại máy chủ")
			set_action_enabled("exit", true, "Đăng xuất")
		"lobby_square":
			set_action_enabled("back", true, "Quay lại Sảnh Chờ")
			set_action_enabled("exit", true, "Đổi kênh")
		"prepare":
			set_action_enabled("back", true, "Rời phòng chờ")
			set_action_enabled("shop", false, "Cửa hàng (Rời phòng để mở)")
			set_action_enabled("market", false, "Chợ giao dịch (Rời phòng để mở)")
			set_action_enabled("exit", true, "Rời phòng chờ")
		"shop":
			set_action_enabled("back", true, "Quay lại Sảnh Chờ")
			set_action_enabled("shop", false, "Đang ở trong Cửa hàng")
			set_action_enabled("exit", true, "Quay lại Sảnh Chờ")
		_:
			pass
	_apply_button_states()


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


func get_bar_y() -> float:
	return position.y


func _apply_button_states() -> void:
	for key_var in _buttons.keys():
		var key: String = str(key_var)
		var btn: CACtrlButton = _buttons[key] as CACtrlButton
		if btn != null:
			_apply_single_state(key, btn)


func _apply_single_state(key: String, btn: CACtrlButton) -> void:
	var is_dis: bool = bool(_disabled_keys.get(key, false))
	var is_hid: bool = bool(_hidden_keys.get(key, false))
	btn.enable_btn(not is_dis)
	if is_hid:
		btn.visible = false
	elif _hide_disabled_when_no_sprite and is_dis:
		btn.visible = btn.has_orig_sprite
	else:
		btn.visible = true


func _draw() -> void:
	if _spr_global_bar != null and _spr_global_bar.is_valid():
		var tex: Texture2D = _spr_global_bar.get_frame_texture(0)
		if tex != null:
			var off: Vector2 = _spr_global_bar.get_frame_offset(0)
			draw_texture(tex, off)
			return
	draw_rect(Rect2(Vector2.ZERO, Vector2(800.0, _bar_height)), Color(0.06, 0.22, 0.46, 0.96), true)
	draw_line(Vector2(0.0, 0.0), Vector2(800.0, 0.0), Color(0.45, 0.78, 1.0, 0.95), 2.0)
	draw_line(Vector2(0.0, 2.0), Vector2(800.0, 2.0), Color(0.14, 0.40, 0.76, 0.9), 1.0)
