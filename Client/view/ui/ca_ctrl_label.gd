# @orig_class: CCtrlStaticText, CUILabel, CUITextBox
# @port_phase: P2_UI_CORE
class_name CACtrlLabel
extends Label

# Original CCtrlStaticText / CUILabel static text control with Crazy Arcade pixel/outline styling.

var control_id: int = 0
var orig_pos: Vector2 = Vector2.ZERO


func _init(p_id: int = 0, p_text: String = "", p_pos: Vector2 = Vector2.ZERO) -> void:
	control_id = p_id
	text = p_text
	orig_pos = p_pos
	position = p_pos
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_orig_pos(x: float, y: float) -> void:
	orig_pos = Vector2(x, y)
	position = orig_pos


func set_orig_rect(x: float, y: float, w: float, h: float) -> void:
	orig_pos = Vector2(x, y)
	position = orig_pos
	size = Vector2(w, h)


func set_text_color(color: Color) -> void:
	add_theme_color_override("font_color", color)


func apply_title_style(font_size: int = 13, color: Color = Color(1.0, 0.98, 0.88), h_align: int = -1) -> void:
	CAOrigUI.style_label_title(self, font_size, color)
	if h_align >= 0:
		horizontal_alignment = h_align as HorizontalAlignment


func apply_body_style(font_size: int = 12, color: Color = Color(0.10, 0.24, 0.52), autowrap: bool = false) -> void:
	CAOrigUI.style_label_body(self, font_size, color)
	if autowrap:
		autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func apply_outline_style(
	font_size: int = 11,
	color: Color = Color.WHITE,
	outline_color: Color = Color(0.03, 0.12, 0.32),
	outline_px: int = 2,
	h_align: int = HORIZONTAL_ALIGNMENT_LEFT,
	v_align: int = VERTICAL_ALIGNMENT_CENTER
) -> void:
	add_theme_font_size_override("font_size", font_size)
	add_theme_color_override("font_color", color)
	add_theme_color_override("font_outline_color", outline_color)
	add_theme_constant_override("outline_size", outline_px)
	horizontal_alignment = h_align as HorizontalAlignment
	vertical_alignment = v_align as VerticalAlignment
