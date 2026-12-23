# @orig_class: CSlotWndViewer
# @c_ref: sub_94416B, sub_944204, sub_944245
# @port_phase: P2_UI_CORE
class_name CASlotWndViewer
extends CAWndView

# Direct view port of CSlotWndViewer (ca_part2.c:212894-212968).
# Reusable slot-grid view base inheriting CViewWnd (reused by CInvenItemView, etc.).
# Pairs with Client/sim/meta/avatar/slot_wnd_viewer.gd (SlotWndViewer).
# Verified C behavior (sub_944245): base class has no hardcoded cell size or backdrop;
# callers register per-slot 4-int rects into vector this[67..68] via set_slot_rect().

signal slot_selected(slot_index: int, slot_data: Dictionary)
signal slot_hovered(slot_index: int)

var sim_viewer: SlotWndViewer = null
var view_rect: Rect2 = Rect2()
var selected_slot_index: int = -1
var hover_slot_index: int = -1
var page_index: int = 0
var slots_per_page: int = 0
var slot_widgets: Array[Control] = []
var slot_rects: Array[Rect2i] = []


# @c_ref: sub_94416B (ca_part2.c:212894-212913)
func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO, p_size: Vector2 = Vector2.ZERO) -> void:
	super._init(p_id, p_pos, p_size)
	view_rect = Rect2(p_pos, p_size)
	selected_slot_index = -1
	hover_slot_index = -1


func bind_sim_viewer(p_sim: SlotWndViewer) -> void:
	sim_viewer = p_sim
	if sim_viewer != null:
		selected_slot_index = sim_viewer.selected_slot_index


# @c_ref: sub_944245 (ca_part2.c:212935-212968)
func set_slot_rect(slot_idx: int, rect: Rect2i) -> void:
	if slot_idx < 0:
		return
	while slot_rects.size() <= slot_idx:
		slot_rects.append(Rect2i())
	slot_rects[slot_idx] = rect


func get_slot_rect(slot_idx: int) -> Rect2i:
	if slot_idx < 0 or slot_idx >= slot_rects.size():
		return Rect2i()
	return slot_rects[slot_idx]


func register_slot_widget(slot_idx: int, ctrl: Control) -> void:
	if ctrl == null or slot_idx < 0:
		return
	while slot_widgets.size() <= slot_idx:
		slot_widgets.append(null)
	slot_widgets[slot_idx] = ctrl
	if ctrl.get_parent() != self:
		add_child(ctrl)


func select_slot(slot_idx: int) -> Dictionary:
	selected_slot_index = slot_idx
	var data: Dictionary = {}
	if sim_viewer != null:
		data = sim_viewer.select_slot(slot_idx)
	slot_selected.emit(slot_idx, data)
	return data


func set_hover_slot(slot_idx: int) -> void:
	if hover_slot_index != slot_idx:
		hover_slot_index = slot_idx
		slot_hovered.emit(slot_idx)


func clear_selection() -> void:
	selected_slot_index = -1
	if sim_viewer != null:
		sim_viewer.selected_slot_index = -1
