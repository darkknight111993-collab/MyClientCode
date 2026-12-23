# @orig_class: CQuestAttachWnd
# @c_ref: sub_4EE062, sub_4EDF96, sub_4EDF7A, sub_4EDFC7
# @port_phase: P2_UI_CORE
class_name CAQuestAttachWnd
extends CAWndView

# Direct view port of CQuestAttachWnd (ca_part1.c:195072-195228).
# Abstract reusable side-attached panel base over CAttachWnd (reused by CAutoMatchingWnd,
# COlympicDecoLineWnd, COlympicGroupRankWnd, COlympicRankQuestWnd).
# Verified C fields (sub_4EE062 / sub_4EDFC7):
#   - Initializes 2 fixed 48-byte attach-slot structs (loop i = 1 down to 0, sub_4EDF7A).
#   - sub_4EDFC7 clamps slot_index > 1 (or < 0) to slot 0.
#   - Base class defines no hardcoded backdrop or offset; concrete subclasses supply geometry.
# Pairs with Client/sim/meta/quest/quest_attach_wnd.gd (QuestAttachWnd).

signal attach_slot_changed(slot_index: int, quest_id: int)
signal host_window_bound(host_wnd: Control)

const ATTACH_SLOT_COUNT: int = 2

var sim_wnd: QuestAttachWnd = null
var host_wnd: Control = null
var attach_offset: Vector2 = Vector2.ZERO
var attach_slots: Array[Dictionary] = []


# @c_ref: sub_4EE062 (ca_part1.c:195128-195143)
func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO, p_size: Vector2 = Vector2.ZERO) -> void:
	super._init(p_id, p_pos, p_size)
	_init_attach_slots()


func _init_attach_slots() -> void:
	attach_slots.clear()
	for i: int in range(ATTACH_SLOT_COUNT):
		attach_slots.append({
			"slot_index": i,
			"quest_id": -1,
			"active": false,
			"payload": null,
		})


func bind_sim_wnd(p_sim: QuestAttachWnd) -> void:
	sim_wnd = p_sim
	if sim_wnd != null and sim_wnd.attached_quest_id >= 0:
		set_attach_slot(0, sim_wnd.attached_quest_id, null)


func attach_to_host(p_host: Control, p_offset: Vector2 = Vector2.ZERO) -> void:
	host_wnd = p_host
	attach_offset = p_offset
	sync_to_host()
	host_window_bound.emit(host_wnd)


func sync_to_host() -> void:
	if host_wnd == null:
		return
	var target: Vector2 = host_wnd.position + attach_offset
	set_orig_pos(target.x, target.y)


# @c_ref: sub_4EDFC7 (ca_part1.c:195175-195190: slot_index > 1 clamps to 0)
func resolve_slot_index(slot_index: int) -> int:
	if slot_index < 0 or slot_index >= attach_slots.size():
		return 0
	return slot_index


func set_attach_slot(slot_index: int, quest_id: int, payload: Variant = null) -> bool:
	if slot_index < 0 or slot_index >= attach_slots.size():
		return false
	attach_slots[slot_index]["quest_id"] = quest_id
	attach_slots[slot_index]["active"] = quest_id >= 0
	attach_slots[slot_index]["payload"] = payload
	if slot_index == 0 and sim_wnd != null:
		sim_wnd.attach_quest(quest_id)
	attach_slot_changed.emit(slot_index, quest_id)
	return true


func clear_attach_slot(slot_index: int) -> void:
	set_attach_slot(slot_index, -1, null)


# @c_ref: sub_4EDFC7 (ca_part1.c:195175-195190)
func get_attach_slot(slot_index: int) -> Dictionary:
	if attach_slots.is_empty():
		return {}
	return attach_slots[resolve_slot_index(slot_index)]
