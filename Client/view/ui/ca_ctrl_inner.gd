# @orig_class: CCtrlInner
# @c_ref: sub_A8E99E, sub_A8E9F0, sub_A8EB16, sub_A8EBB9, sub_A8EC53
# @port_phase: P2_UI_CORE
class_name CACtrlInner
extends CAWndView

# Direct port of CCtrlInner (ca_part2.c:494404-494905).
# Control container combining CCtrlWnd + ICtrlEventHandler that hosts child controls
# and routes child commands upward (direct base of CCtrlTab / CCtrlTabExt in C).

signal inner_command(owner_id: int, child_ctrl_id: int)

var parent_handler: Callable = Callable()
var child_order: Array[int] = []


# @c_ref: sub_A8E99E (ca_part2.c:494404-494420)
func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO, p_size: Vector2 = Vector2.ZERO) -> void:
	super._init(p_id, p_pos, p_size)


func set_parent_handler(p_handler: Callable) -> void:
	parent_handler = p_handler


# @c_ref: sub_A8E9F0 (ca_part2.c:494423-494482)
func add_inner_ctrl(cid: int, ctrl: Control) -> void:
	if ctrl == null:
		return
	register_ctrl(cid, ctrl)
	if cid != 0 and not child_order.has(cid):
		child_order.append(cid)


func remove_inner_ctrl(cid: int, free_node: bool = false) -> bool:
	var ctrl: Control = get_ctrl(cid)
	if ctrl == null:
		return false
	_controls_by_id.erase(cid)
	child_order.erase(cid)
	if ctrl.get_parent() == self:
		remove_child(ctrl)
	if free_node and is_instance_valid(ctrl):
		ctrl.queue_free()
	return true


func show_all_children(show: bool) -> void:
	for cid: int in child_order:
		var ctrl: Control = get_ctrl(cid)
		if ctrl != null:
			ctrl.visible = show


func enable_all_children(enable: bool) -> void:
	for cid: int in child_order:
		var ctrl: Control = get_ctrl(cid)
		if ctrl is CACtrlButton:
			(ctrl as CACtrlButton).enable_btn(enable)
		elif ctrl is BaseButton:
			(ctrl as BaseButton).disabled = not enable


func _on_child_command(cid: int) -> void:
	super._on_child_command(cid)
	inner_command.emit(control_id, cid)
	if parent_handler.is_valid():
		parent_handler.call(cid)
