# @orig_class: CCtrlMultiEdit, CCtrlMultiEditJ, CCtrlMultiEditORG, CCtrlMultiEditIME
# @port_phase: P2_UI_CORE
class_name CACtrlMultiEdit
extends TextEdit

# Multi-line Crazy Arcade text editor mirroring CCtrlMultiEdit / ORG / J / IME.
# Used in memo/mail composition, guild notice editing, and multi-line dialogs.

signal submit_requested(full_text: String)

var control_id: int = 0
var orig_pos: Vector2 = Vector2.ZERO
var orig_size: Vector2 = Vector2(260.0, 96.0)
var max_chars: int = 400
var submit_on_ctrl_enter: bool = true


func _init(p_id: int = 0, p_max_chars: int = 400) -> void:
	control_id = p_id
	max_chars = maxi(1, p_max_chars)
	wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	scroll_smooth = true
	text_changed.connect(_on_text_changed_limit)
	gui_input.connect(_on_self_gui_input)
	apply_orig_style(false, 12)


func set_orig_rect(x: float, y: float, w: float, h: float) -> void:
	orig_pos = Vector2(x, y)
	orig_size = Vector2(w, h)
	position = orig_pos
	size = orig_size
	custom_minimum_size = orig_size


func apply_orig_style(transparent_over_sprite: bool = false, font_size: int = 12) -> void:
	add_theme_font_size_override("font_size", font_size)
	if transparent_over_sprite:
		add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		add_theme_color_override("font_color", Color(0.06, 0.14, 0.30))
	else:
		add_theme_stylebox_override("normal", CAOrigUI.make_box(Color(0.96, 0.99, 1.0, 0.96), Color(0.24, 0.56, 0.90), 6, 2, 6, 4, 0))
		add_theme_stylebox_override("focus", CAOrigUI.make_box(Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 0.78, 0.18), 6, 2, 6, 4, 0))
		add_theme_color_override("font_color", Color(0.06, 0.16, 0.34))
	add_theme_color_override("caret_color", Color(0.08, 0.24, 0.58))


func _on_text_changed_limit() -> void:
	if text.length() > max_chars:
		text = text.substr(0, max_chars)
		set_caret_line(get_line_count() - 1)
		set_caret_column(get_line(get_line_count() - 1).length())


func _on_self_gui_input(ev: InputEvent) -> void:
	if not submit_on_ctrl_enter or not (ev is InputEventKey):
		return
	var kev: InputEventKey = ev as InputEventKey
	if kev.pressed and not kev.echo and (kev.keycode == KEY_ENTER or kev.keycode == KEY_KP_ENTER) and kev.ctrl_pressed:
		submit_requested.emit(text)
		accept_event()
