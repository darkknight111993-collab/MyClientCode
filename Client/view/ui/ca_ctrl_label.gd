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


func apply_title_style(font_size: int = 13, color: Color = Color(1.0, 0.98, 0.88)) -> void:
	CAOrigUI.style_label_title(self, font_size, color)


func apply_body_style(font_size: int = 12, color: Color = Color(0.10, 0.24, 0.52)) -> void:
	CAOrigUI.style_label_body(self, font_size, color)
