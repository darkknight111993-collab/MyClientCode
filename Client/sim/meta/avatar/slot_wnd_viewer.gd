# @orig_class: CSlotWndViewer
# @c_ref: shop_myinfo_character_emote_matrix.md (CSlotWndViewer)
# @status: done
class_name SlotWndViewer
extends SlotViewer

var owner_wnd: RefCounted = null
var selected_slot_index: int = -1


# @c_ref: CSlotWndViewer::CSlotWndViewer
func _init(p_owner_wnd: RefCounted = null, p_strategy: RefCounted = null, p_table_id: int = UserInventoryMan.TABLE_AVATAR) -> void:
	super._init(p_strategy, p_table_id)
	owner_wnd = p_owner_wnd
	selected_slot_index = -1


func select_slot(slot_idx: int) -> Dictionary:
	selected_slot_index = slot_idx
	if slot_idx >= 0 and slot_idx < visible_slots.size():
		return visible_slots[slot_idx]
	return {}
