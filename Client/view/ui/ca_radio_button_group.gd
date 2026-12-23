# @orig_class: CRadioButton, CRadioButtonGroup
# @c_ref: sub_A73078, sub_A76B66, sub_A760A8, sub_A760E9, sub_A76333, sub_A765A2
# @port_phase: P2_UI_CORE
class_name CARadioButtonGroup
extends RefCounted

# Direct port of CRadioButtonGroup (ca_part2.c:471702-472572).
# Manages exclusive selection across a group of CRadioButton controls
# (supports both view CACtrlToggle in MODE_RADIO and sim UIRadioButton).
# Actual caller in VN binary: CHiddenCatchPrepareStage.

signal selection_changed(selected_id: int)

var group_id: int = 0
var selected_id: int = -1
var _view_buttons: Dictionary = {}  # int -> CACtrlToggle
var _sim_buttons: Dictionary = {}   # int -> UIRadioButton
var _order: Array[int] = []


# @c_ref: sub_A76B66 (ca_part2.c:472295-472312)
func _init(p_group_id: int = 0) -> void:
	group_id = p_group_id


func add_view_radio(ctrl_id: int, toggle: CACtrlToggle) -> void:
	if toggle == null:
		return
	toggle.control_id = ctrl_id
	_view_buttons[ctrl_id] = toggle
	if not _order.has(ctrl_id):
		_order.append(ctrl_id)
	var peers: Array = []
	for cid: int in _order:
		var peer: Variant = _view_buttons.get(cid, null)
		if peer != null:
			peers.append(peer)
	for peer_v in peers:
		if peer_v is CACtrlToggle:
			(peer_v as CACtrlToggle).set_radio_peers(peers)
	var cb := Callable(self, "_on_toggle_changed").bind(ctrl_id)
	if toggle.has_signal("toggled_changed") and not toggle.is_connected("toggled_changed", cb):
		toggle.connect("toggled_changed", cb)


func add_sim_radio(ctrl_id: int, radio: UIRadioButton) -> void:
	if radio == null:
		return
	radio.group_id = group_id
	_sim_buttons[ctrl_id] = radio
	if not _order.has(ctrl_id):
		_order.append(ctrl_id)


func remove_radio(ctrl_id: int) -> void:
	_view_buttons.erase(ctrl_id)
	_sim_buttons.erase(ctrl_id)
	_order.erase(ctrl_id)
	if selected_id == ctrl_id:
		selected_id = -1


func select_id(ctrl_id: int, emit_sig: bool = true) -> bool:
	if not _order.has(ctrl_id):
		return false
	selected_id = ctrl_id
	for cid: int in _order:
		var is_sel: bool = (cid == ctrl_id)
		var vbtn: CACtrlToggle = _view_buttons.get(cid, null) as CACtrlToggle
		if vbtn != null:
			vbtn.set_checked(is_sel, false)
		var sbtn: UIRadioButton = _sim_buttons.get(cid, null) as UIRadioButton
		if sbtn != null:
			sbtn.selected = is_sel
	if emit_sig:
		selection_changed.emit(selected_id)
	return true


func get_selected_id() -> int:
	return selected_id


func get_button_ids() -> Array[int]:
	return _order.duplicate()


func enable_all(enable: bool) -> void:
	for cid: int in _order:
		var vbtn: CACtrlToggle = _view_buttons.get(cid, null) as CACtrlToggle
		if vbtn != null:
			vbtn.set_enabled(enable)


func show_all(show: bool) -> void:
	for cid: int in _order:
		var vbtn: CACtrlToggle = _view_buttons.get(cid, null) as CACtrlToggle
		if vbtn != null:
			vbtn.visible = show


func clear() -> void:
	_view_buttons.clear()
	_sim_buttons.clear()
	_order.clear()
	selected_id = -1


func _on_toggle_changed(checked: bool, ctrl_id: int) -> void:
	if checked:
		select_id(ctrl_id, true)
