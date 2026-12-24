# @orig_class: CMapShortcutWidget
# @c_ref: ca_part1.c:sub_6D5B3A (L584894-585113), CPrepareStrategyStageClear
# Exact layout: mounted at (465, 255) on Prepare stage:
#   - Golem themes (131, 134, 247): BG Prepare/EventGolem_Prepare_Dlg, Count Prepare/EventGolem_Prepare_Count at (98, 33),
#     Button Prepare/EventGolem_Prepare_Bt at (179, 26), command 3900.
#   - Antarctic theme (244): BG Antarctic/Antarctic_Prepare_Dlg_01, Count Antarctic/Result_Time_Number at (88, 33),
#     Button Antarctic/Antarctic_Prepare_Bt at (156, 21), command 3901.
#   - Other themes: hidden (sub_6C18C9).
class_name MapShortcutWidgetView
extends Control

signal shortcut_command_triggered(cmd_id: int)

const ORIG_POS: Vector2 = Vector2(465.0, 255.0)
const CMD_GOLEM_SHORTCUT: int = 3900
const CMD_ANTARCTIC_SHORTCUT: int = 3901

const GOLEM_THEMES: Array[int] = [131, 134, 247]
const ANTARCTIC_THEME: int = 244

const GOLEM_BG_KEY: String = "Prepare/EventGolem_Prepare_Dlg"
const GOLEM_COUNT_KEY: String = "Prepare/EventGolem_Prepare_Count"
const GOLEM_BTN_KEY: String = "Prepare/EventGolem_Prepare_Bt"
const GOLEM_COUNT_POS: Vector2 = Vector2(98.0, 33.0)
const GOLEM_BTN_POS: Vector2 = Vector2(179.0, 26.0)

const ANTARCTIC_BG_KEY: String = "Antarctic/Antarctic_Prepare_Dlg_01"
const ANTARCTIC_COUNT_KEY: String = "Antarctic/Result_Time_Number"
const ANTARCTIC_BTN_KEY: String = "Antarctic/Antarctic_Prepare_Bt"
const ANTARCTIC_COUNT_POS: Vector2 = Vector2(88.0, 33.0)
const ANTARCTIC_BTN_POS: Vector2 = Vector2(156.0, 21.0)

var img_lib: CAImageLib = null
var active_theme_id: int = -1
var active_cmd_id: int = -1
var remaining_count: int = 0

var _bg_tex: Texture2D = null
var _count_res: CAImageResource = null
var _btn_shortcut: CACtrlButton = null
var _fallback_count_lbl: Label = null


func _init() -> void:
	position = ORIG_POS
	size = Vector2(260.0, 84.0)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_PASS


func _ready() -> void:
	_build_controls()


func _build_controls() -> void:
	if _btn_shortcut != null:
		return
	_btn_shortcut = CACtrlButton.new(CMD_GOLEM_SHORTCUT, GOLEM_BTN_POS)
	_btn_shortcut.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_shortcut.click_sound_wave = "Bt_c_Default"
	_btn_shortcut.hover_sound_wave = "Bt_r_Default"
	_btn_shortcut.pressed.connect(func() -> void:
		if active_cmd_id > 0:
			shortcut_command_triggered.emit(active_cmd_id)
	)
	add_child(_btn_shortcut)

	_fallback_count_lbl = Label.new()
	_fallback_count_lbl.position = GOLEM_COUNT_POS
	_fallback_count_lbl.size = Vector2(64.0, 20.0)
	_fallback_count_lbl.add_theme_font_size_override("font_size", 12)
	_fallback_count_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.72, 1.0))
	_fallback_count_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fallback_count_lbl)


func bind_image_lib(p_lib: CAImageLib) -> void:
	img_lib = p_lib
	_refresh_sprites()


# @c_ref: ca_part1.c:sub_6D5B3A (L584894-585113)
func configure_for_theme(theme_id: int, count_value: int = 0) -> bool:
	active_theme_id = theme_id
	remaining_count = maxi(0, count_value)
	_build_controls()

	if GOLEM_THEMES.has(theme_id):
		active_cmd_id = CMD_GOLEM_SHORTCUT
		visible = true
		_btn_shortcut.ctrl_id = CMD_GOLEM_SHORTCUT
		_btn_shortcut.set_orig_pos(GOLEM_BTN_POS.x, GOLEM_BTN_POS.y)
		_fallback_count_lbl.position = GOLEM_COUNT_POS
		_refresh_sprites()
		queue_redraw()
		return true

	if theme_id == ANTARCTIC_THEME:
		active_cmd_id = CMD_ANTARCTIC_SHORTCUT
		visible = true
		_btn_shortcut.ctrl_id = CMD_ANTARCTIC_SHORTCUT
		_btn_shortcut.set_orig_pos(ANTARCTIC_BTN_POS.x, ANTARCTIC_BTN_POS.y)
		_fallback_count_lbl.position = ANTARCTIC_COUNT_POS
		_refresh_sprites()
		queue_redraw()
		return true

	active_cmd_id = -1
	visible = false
	_bg_tex = null
	_count_res = null
	queue_redraw()
	return false


func _refresh_sprites() -> void:
	_bg_tex = null
	_count_res = null
	if not visible or img_lib == null:
		return
	var is_golem: bool = GOLEM_THEMES.has(active_theme_id)
	var bg_key: String = GOLEM_BG_KEY if is_golem else ANTARCTIC_BG_KEY
	var cnt_key: String = GOLEM_COUNT_KEY if is_golem else ANTARCTIC_COUNT_KEY
	var btn_key: String = GOLEM_BTN_KEY if is_golem else ANTARCTIC_BTN_KEY
	var btn_pos: Vector2 = GOLEM_BTN_POS if is_golem else ANTARCTIC_BTN_POS

	var bg_res: CAImageResource = img_lib.load_sprite_candidates([bg_key])
	if bg_res != null and bg_res.is_valid():
		_bg_tex = bg_res.get_frame_texture(0)
		if _bg_tex != null:
			size = _bg_tex.get_size()
	_count_res = img_lib.load_sprite_candidates([cnt_key])
	if _btn_shortcut != null:
		var ok_btn: bool = _btn_shortcut.bind_sprite(
			img_lib,
			[btn_key],
			btn_pos,
			"Golem" if is_golem else "Antarctic",
			Vector2(68.0, 28.0),
			"blue",
			true
		)
		_btn_shortcut.no_fallback_draw = ok_btn
	if _fallback_count_lbl != null:
		_fallback_count_lbl.visible = (_count_res == null or not _count_res.is_valid())
		_fallback_count_lbl.text = str(remaining_count)
	queue_redraw()


func _draw() -> void:
	if not visible:
		return
	if _bg_tex != null:
		draw_texture(_bg_tex, Vector2.ZERO)
	else:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.14, 0.28, 0.88), true)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.55, 0.80, 1.0, 0.9), false, 1.5)
	if _count_res != null and _count_res.is_valid():
		var cpos: Vector2 = GOLEM_COUNT_POS if GOLEM_THEMES.has(active_theme_id) else ANTARCTIC_COUNT_POS
		var digits: String = str(remaining_count)
		var dx: float = cpos.x
		for i: int in range(digits.length()):
			var d: int = clampi(int(digits.unicode_at(i)) - 48, 0, 9)
			var ftex: Texture2D = _count_res.get_frame_texture(d)
			if ftex != null:
				draw_texture(ftex, Vector2(dx, cpos.y))
				dx += ftex.get_size().x
