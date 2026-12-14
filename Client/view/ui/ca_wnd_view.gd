# @orig_class: CWnd, CCtrlWnd, CUIDialog, CDialogWnd, CViewWnd
# @port_phase: P2_UI_CORE
class_name CAWndView
extends Control

# Base Crazy Arcade window/dialog container mirroring CWnd / CDialogWnd / CUIDialog.
# Provides native control-ID registry, OnCommand(ctrl_id) dispatch, SetPos (sub_A213E0),
# ShowWindow (sub_A71989), and EnableWindow (sub_A7195B).

signal command_received(ctrl_id: int)

var control_id: int = 0
var orig_pos: Vector2 = Vector2.ZERO
var orig_size: Vector2 = Vector2(800.0, 600.0)
var bg_image: CAImageResource = null
var _controls_by_id: Dictionary = {}


func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO, p_size: Vector2 = Vector2(800.0, 600.0)) -> void:
	control_id = p_id
	orig_pos = p_pos
	orig_size = p_size
	position = p_pos
	size = p_size


func set_orig_pos(x: float, y: float) -> void:
	orig_pos = Vector2(x, y)
	position = orig_pos


func set_orig_rect(x: float, y: float, w: float, h: float) -> void:
	orig_pos = Vector2(x, y)
	orig_size = Vector2(w, h)
	position = orig_pos
	size = orig_size


func show_wnd(show: bool) -> void:
	visible = show


func set_bg_image(img: CAImageResource, resize_to_image: bool = false) -> void:
	bg_image = img
	if resize_to_image and img != null and img.is_valid():
		var sz: Vector2 = img.get_frame_size(0)
		if sz.x > 0.0 and sz.y > 0.0:
			orig_size = sz
			size = sz
	queue_redraw()


func has_valid_bg_sprite() -> bool:
	return bg_image != null and bg_image.is_valid()


func register_ctrl(cid: int, ctrl: Control) -> void:
	if ctrl == null:
		return
	if cid != 0:
		_controls_by_id[cid] = ctrl
	if ctrl.get_parent() != self:
		add_child(ctrl)
	if ctrl.has_signal("command_triggered"):
		var cb := Callable(self, "_on_child_command")
		if not ctrl.is_connected("command_triggered", cb):
			ctrl.connect("command_triggered", cb)


func get_ctrl(cid: int) -> Control:
	return _controls_by_id.get(cid, null) as Control


func _on_child_command(cid: int) -> void:
	command_received.emit(cid)


func _draw() -> void:
	if bg_image != null and bg_image.is_valid():
		var tex: Texture2D = bg_image.get_frame_texture(0)
		if tex != null:
			var draw_size: Vector2 = size if (size.x > 0.0 and size.y > 0.0) else tex.get_size()
			draw_texture_rect(tex, Rect2(Vector2.ZERO, draw_size), false)
