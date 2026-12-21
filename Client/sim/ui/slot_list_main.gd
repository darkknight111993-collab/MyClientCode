# @orig_class: CSlotListMain
# @c_ref: game_slot_matrix.md (CSlotListMain)
# @status: done
class_name SlotListMain
extends SlotList

var page_index: int = 0
var items_per_page: int = 8


# @c_ref: CSlotListMain::CSlotListMain
func _init(p_items_per_page: int = 8) -> void:
	super._init(p_items_per_page)
	items_per_page = maxi(1, p_items_per_page)
	page_index = 0


func set_page(p_page: int) -> void:
	page_index = maxi(0, p_page)
