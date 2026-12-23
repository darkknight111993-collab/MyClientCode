# @orig_class: CButtonList
# @c_ref: sub_907796, sub_907536, sub_906E89, sub_9072D5, sub_907305, sub_90734C, sub_9078FA
# @port_phase: P2_UI_CORE
class_name CAButtonList
extends RefCounted

# Direct port of CButtonList (ca_part2.c:159997-160773).
# Manages an ID-keyed map of CACtrlButton controls attached to a parent CAWndView
# with shared visibility/enable batch operations and command forwarding.

signal button_clicked(ctrl_id: int)

var parent_wnd: Node = null
var event_handler: Callable = Callable()
var initialized: bool = false
var visible_all: bool = true
var enabled_all: bool = true
var _buttons_by_id: Dictionary = {}  # int -> CACtrlButton
var _button_order: Array[int] = []
var _style_flags: Dictionary = {}    # int -> int (C style bitmask, e.g. 0x40 toggle)


# @c_ref: sub_9072D5 (ca_part2.c:160311-160322)
func init_list(p_parent: Node, p_handler: Callable = Callable(), p_enable: bool = true, p_show: bool = true) -> void:
	parent_wnd = p_parent
	event_handler = p_handler
	initialized = true
	show_all(p_show)
	enable_all(p_enable)


# @c_ref: sub_9078FA, sub_907A1A (ca_part2.c:160709-160773)
func add_button(
	ctrl_id: int,
	pos: Vector2,
	sprite_path: String,
	img_lib: CAImageLib = null,
	style_flag: int = 0,
	click_wave: String = "",
	hover_wave: String = ""
) -> CACtrlButton:
	var btn := CACtrlButton.new(ctrl_id, pos)
	btn.no_fallback_draw = true
	if not click_wave.is_empty():
		btn.click_sound_wave = click_wave
	if not hover_wave.is_empty():
		btn.hover_sound_wave = hover_wave
	if img_lib != null and not sprite_path.is_empty():
		btn.bind_sprite(img_lib, [sprite_path], pos, "", Vector2.ZERO, "blue", true)
	return register_button(ctrl_id, btn, style_flag)


func register_button(ctrl_id: int, btn: CACtrlButton, style_flag: int = 0) -> CACtrlButton:
	if btn == null:
		return null
	btn.control_id = ctrl_id
	_buttons_by_id[ctrl_id] = btn
	_style_flags[ctrl_id] = style_flag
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


# @c_ref: sub_90734C (ca_part2.c:160344-160354)
func get_button(ctrl_id: int) -> CACtrlButton:
	return _buttons_by_id.get(ctrl_id, null) as CACtrlButton


func get_button_ids() -> Array[int]:
	return _button_order.duplicate()


func get_style_flag(ctrl_id: int) -> int:
	return int(_style_flags.get(ctrl_id, 0))


# @c_ref: sub_907305, sub_907571 (ca_part2.c:160325-160341, 160499-160502)
func is_button_enabled(ctrl_id: int, force_allow: bool = false) -> bool:
	if not _buttons_by_id.has(ctrl_id):
		return false
	var btn: CACtrlButton = _buttons_by_id[ctrl_id] as CACtrlButton
	if btn == null:
		return true
	return (not btn.disabled) or force_allow


# @c_ref: sub_906E89 (ca_part2.c:159997-160020)
func show_all(show: bool) -> void:
	visible_all = show
	for cid: int in _button_order:
		var btn: CACtrlButton = _buttons_by_id.get(cid, null) as CACtrlButton
		if btn != null:
			btn.visible = show


# @c_ref: sub_906E4A / sub_906E0B (called from sub_9072D5)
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
	_button_order.clear()
	_style_flags.clear()


func _on_btn_triggered(ctrl_id: int) -> void:
	button_clicked.emit(ctrl_id)
	if event_handler.is_valid():
		event_handler.call(ctrl_id)
