# @orig_class: CCtrlEdit, CCtrlEditORG, CCtrlEditIME, CUIEdit
# @port_phase: P2_UI_CORE
class_name CACtrlEdit
extends LineEdit

# Original CCtrlEdit / CUIEdit text input mirroring sub_8E1818 (84x12 transparent box over sprite slots)
# with UP/DOWN focus chain support matching CLoginStage::OnKeyDown (sub_8517E0).

signal nav_prev_requested(source: CACtrlEdit)
signal nav_next_requested(source: CACtrlEdit)

var control_id: int = 0
var orig_pos: Vector2 = Vector2.ZERO
var orig_size: Vector2 = Vector2(84.0, 12.0)
var visual_pad_offset: Vector2 = Vector2(-2.0, -3.0)
var visual_pad_size: Vector2 = Vector2(4.0, 6.0)


func _init(p_id: int = 0, p_max_len: int = 24, p_secret: bool = false) -> void:
	control_id = p_id
	max_length = p_max_len
	secret = p_secret
	gui_input.connect(_on_self_gui_input)


func set_orig_rect(x: float, y: float, w: float = 84.0, h: float = 12.0) -> void:
	orig_pos = Vector2(x, y)
	orig_size = Vector2(w, h)
	position = orig_pos + visual_pad_offset
	size = orig_size + visual_pad_size


func set_orig_pos(x: float, y: float) -> void:
	orig_pos = Vector2(x, y)
	position = orig_pos + visual_pad_offset


func apply_orig_style(transparent_over_sprite: bool = true, font_size: int = 12) -> void:
	CAOrigUI.style_orig_transparent_edit(self, transparent_over_sprite, font_size)


func _on_self_gui_input(ev: InputEvent) -> void:
	if not (ev is InputEventKey):
		return
	var kev: InputEventKey = ev as InputEventKey
	if not kev.pressed or kev.echo:
		return
	if kev.keycode == KEY_DOWN:
		nav_next_requested.emit(self)
		get_viewport().set_input_as_handled()
	elif kev.keycode == KEY_UP:
		nav_prev_requested.emit(self)
		get_viewport().set_input_as_handled()
