# @orig_class: CCtrlButton, CCtrlButton2, CCtrlButtonWithImage, CCtrlButtonWithText, CUIButton
# @port_phase: P2_UI_CORE
class_name CACtrlButton
extends Button

# Original 4-state Crazy Arcade sprite button (BTN_NORMAL=0, BTN_HOVER=1, BTN_PRESSED=2, BTN_DISABLED=3).
# Mirrors sub_A7BFDD / sub_A7BEF1 / sub_A213E0 (SetPos) / sub_A7195B (EnableWindow).

signal command_triggered(ctrl_id: int)

var control_id: int = 0
var orig_pos: Vector2 = Vector2.ZERO
var sprite_res: CAImageResource = null
var has_orig_sprite: bool = false
var _frame0_offset: Vector2 = Vector2.ZERO
var click_sound_wave: String = "Bt_p_Default"
var fallback_variant: String = "blue"
var fallback_label: String = ""


func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO) -> void:
	control_id = p_id
	orig_pos = p_pos
	position = p_pos
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pressed.connect(_on_self_pressed)


func _on_self_pressed() -> void:
	if AppContext.active_instance != null and not click_sound_wave.is_empty():
		AppContext.active_instance.emit_ui_sound(click_sound_wave)
	if control_id != 0:
		command_triggered.emit(control_id)


func set_orig_pos(x: float, y: float) -> void:
	orig_pos = Vector2(x, y)
	position = orig_pos + (_frame0_offset if has_orig_sprite else Vector2.ZERO)


func enable_btn(enabled: bool) -> void:
	disabled = not enabled


func bind_sprite(
	img_lib: CAImageLib,
	candidates: Array,
	p_orig_pos: Vector2,
	fallback_text: String,
	fallback_size: Vector2 = Vector2(98.0, 30.0),
	p_fallback_variant: String = "blue",
	apply_pos: bool = true
) -> bool:
	orig_pos = p_orig_pos
	fallback_variant = p_fallback_variant
	if not fallback_text.is_empty():
		fallback_label = fallback_text
	sprite_res = img_lib.load_sprite_candidates(candidates) if img_lib != null else null
	if sprite_res != null and sprite_res.is_valid():
		has_orig_sprite = true
		var tex0: Texture2D = sprite_res.get_frame_texture(StageEnums.EUIButtonState.BTN_NORMAL)
		var tex1: Texture2D = sprite_res.get_frame_texture(StageEnums.EUIButtonState.BTN_HOVER) if sprite_res.get_frame_count() > 1 else tex0
		var tex2: Texture2D = sprite_res.get_frame_texture(StageEnums.EUIButtonState.BTN_PRESSED) if sprite_res.get_frame_count() > 2 else tex1
		var tex3: Texture2D = sprite_res.get_frame_texture(StageEnums.EUIButtonState.BTN_DISABLED) if sprite_res.get_frame_count() > 3 else tex2
		_frame0_offset = sprite_res.get_frame_offset(0)

		text = ""
		if tooltip_text.is_empty() and not fallback_label.is_empty():
			tooltip_text = fallback_label
		flat = false
		add_theme_stylebox_override("normal", _make_tex_sb(tex0))
		add_theme_stylebox_override("hover", _make_tex_sb(tex1))
		add_theme_stylebox_override("pressed", _make_tex_sb(tex2))
		add_theme_stylebox_override("hover_pressed", _make_tex_sb(tex2))
		add_theme_stylebox_override("disabled", _make_tex_sb(tex3))
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())

		var sz: Vector2 = tex0.get_size()
		custom_minimum_size = sz
		size = sz
		if apply_pos:
			position = orig_pos + _frame0_offset
		return true

	has_orig_sprite = false
	_frame0_offset = Vector2.ZERO
	text = fallback_label if fallback_text.is_empty() else fallback_text
	custom_minimum_size = fallback_size
	size = fallback_size
	CAOrigUI.style_button(self, p_fallback_variant)
	if apply_pos:
		position = orig_pos
	return false


static func _make_tex_sb(tex: Texture2D) -> StyleBoxTexture:
	var sbt := StyleBoxTexture.new()
	sbt.texture = tex
	sbt.content_margin_left = 0.0
	sbt.content_margin_right = 0.0
	sbt.content_margin_top = 0.0
	sbt.content_margin_bottom = 0.0
	return sbt
