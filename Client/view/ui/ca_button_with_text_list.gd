# @orig_class: CButtonWithTextList
# @c_ref: sub_907848, sub_907670, sub_907101, sub_907140, sub_9073C2, sub_907430, sub_907472
# @port_phase: P2_UI_CORE
class_name CAButtonWithTextList
extends RefCounted

# Direct port of CButtonWithTextList (ca_part2.c:160181-160705).
# Manages an ID-keyed map of text-labeled buttons (CCtrlButtonWithText) with shared
# font metadata, show/enable toggles, and command forwarding.

signal button_clicked(ctrl_id: int)

var parent_wnd: Node = null
var event_handler: Callable = Callable()
var font_name: String = ""
var initialized: bool = false
var visible_all: bool = true
var enabled_all: bool = true
var _buttons_by_id: Dictionary = {}  # int -> CACtrlButton
var _labels_by_id: Dictionary = {}   # int -> String
var _button_order: Array[int] = []


# @c_ref: sub_9073C2 (ca_part2.c:160367-160398)
func init_list(
	p_parent: Node,
	p_handler: Callable = Callable(),
	p_font_name: String = "",
	p_enable: bool = true,
	p_show: bool = true
) -> void:
	parent_wnd = p_parent
	event_handler = p_handler
	font_name = p_font_name
	initialized = true
	show_all(p_show)
	enable_all(p_enable)


func add_text_button(
	ctrl_id: int,
	pos: Vector2,
	label_text: String,
	sprite_path: String = "",
	img_lib: CAImageLib = null,
	click_wave: String = "",
	hover_wave: String = ""
) -> CACtrlButton:
	var btn := CACtrlButton.new(ctrl_id, pos)
	btn.no_fallback_draw = true
	btn.text = label_text
	if not click_wave.is_empty():
		btn.click_sound_wave = click_wave
	if not hover_wave.is_empty():
		btn.hover_sound_wave = hover_wave
	if img_lib != null and not sprite_path.is_empty():
		btn.bind_sprite(img_lib, [sprite_path], pos, label_text, Vector2.ZERO, "blue", true)
	return register_button(ctrl_id, btn, label_text)


func register_button(ctrl_id: int, btn: CACtrlButton, label_text: String = "") -> CACtrlButton:
	if btn == null:
		return null
	btn.control_id = ctrl_id
	if not label_text.is_empty():
		btn.text = label_text
	_buttons_by_id[ctrl_id] = btn
	_labels_by_id[ctrl_id] = btn.text
	if not _button_order.has(ctrl_id):
		_button_order.append(ctrl_id)
	btn.visible = visible_all
	btn.enable_btn(enabled_all)
	if parent_wnd != null and btn.get_parent() != parent_wnd:
		if parent_wnd is CAWndView:
			(parent_wnd as CAWndView).register_ctrl(ctrl_id, btn)
		else:
			parent_wnd.add_child(btn)
	var cb := Callable(self, "_on_btn_triggered").bind(ctrl_id)
	if not btn.pressed.is_connected(cb):
		btn.pressed.connect(cb)
	return btn


# @c_ref: sub_907472 (ca_part2.c:160420-160430)
func get_button(ctrl_id: int) -> CACtrlButton:
	return _buttons_by_id.get(ctrl_id, null) as CACtrlButton


func get_button_text(ctrl_id: int) -> String:
	return str(_labels_by_id.get(ctrl_id, ""))


func get_button_ids() -> Array[int]:
	return _button_order.duplicate()


# @c_ref: sub_907430, sub_9076D0 (ca_part2.c:160401-160417, 160565-160568)
func is_button_enabled(ctrl_id: int) -> bool:
	if not _buttons_by_id.has(ctrl_id):
		return false
	var btn: CACtrlButton = _buttons_by_id[ctrl_id] as CACtrlButton
	if btn == null:
		return true
	return not btn.disabled


# @c_ref: sub_907101 (ca_part2.c:160181-160203)
func show_all(show: bool) -> void:
	visible_all = show
	for cid: int in _button_order:
		var btn: CACtrlButton = _buttons_by_id.get(cid, null) as CACtrlButton
		if btn != null:
			btn.visible = show


# @c_ref: sub_907140 (ca_part2.c:160206-160228)
func enable_all(enable: bool) -> void:
	enabled_all = enable
	for cid: int in _button_order:
		var btn: CACtrlButton = _buttons_by_id.get(cid, null) as CACtrlButton
		if btn != null:
			btn.enable_btn(enable)


func clear(free_nodes: bool = false) -> void:
	if free_nodes:
		for cid: int in _button_order:
			var btn: CACtrlButton = _buttons_by_id.get(cid, null) as CACtrlButton
			if btn != null and is_instance_valid(btn):
				btn.queue_free()
	_buttons_by_id.clear()
	_labels_by_id.clear()
	_button_order.clear()


func _on_btn_triggered(ctrl_id: int) -> void:
	button_clicked.emit(ctrl_id)
	if event_handler.is_valid():
		event_handler.call(ctrl_id)
