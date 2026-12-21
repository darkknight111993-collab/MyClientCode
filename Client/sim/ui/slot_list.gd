# @orig_class: CSlotList
# @c_ref: game_slot_matrix.md, shop_charte_matrix.md (CSlotList)
# @status: done
class_name SlotList
extends UIDialog

var slots: Array[GameSlot] = []
var selected_index: int = -1
var max_slots: int = 8


# @c_ref: CSlotList::CSlotList
func _init(p_max_slots: int = 8) -> void:
	super._init()
	max_slots = maxi(1, p_max_slots)
	slots = []
	for i in range(max_slots):
		slots.append(GameSlot.new(i))
	selected_index = -1


func get_slot(idx: int) -> GameSlot:
	if idx < 0 or idx >= slots.size():
		return null
	return slots[idx]


func select_slot(idx: int) -> GameSlot:
	if idx < 0 or idx >= slots.size():
		selected_index = -1
		return null
	selected_index = idx
	return slots[idx]
