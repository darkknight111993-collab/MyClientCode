# @orig_class: CSlotListMain
# @c_ref: game_slot_matrix.md §5.1 (CSlotListMain — 10 catalog slots via dword_E44F18/1C: 6 small + 4 large)
# @status: done
class_name SlotListMain
extends SlotList

const SMALL_SLOT_COUNT: int = 6
const LARGE_SLOT_COUNT: int = 4
const TOTAL_CATALOG_SLOTS: int = 10

var page_index: int = 0
var items_per_page: int = TOTAL_CATALOG_SLOTS


# @c_ref: CSlotListMain::CSlotListMain
func _init(p_items_per_page: int = TOTAL_CATALOG_SLOTS) -> void:
	super._init(p_items_per_page)
	items_per_page = maxi(1, p_items_per_page)
	page_index = 0


func set_page(p_page: int) -> void:
	page_index = maxi(0, p_page)


# @c_ref: dword_E44F18/1C (game_slot_matrix.md §5.1)
func get_catalog_slot_layout(slot_idx: int) -> Dictionary:
	return ShopStageNew.get_catalog_slot_layout(slot_idx)
