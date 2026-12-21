# @orig_class: CSlotViewer
# @c_ref: shop_myinfo_character_emote_matrix.md (CSlotViewer, table 5/10/11, strategy dispatch)
# @status: done
class_name SlotViewer
extends RefCounted

const DEFAULT_PAGE_SIZE: int = 12 # 4x3 grid in CharDecoWnd

var strategy: RefCounted = null
var table_id: int = UserInventoryMan.TABLE_AVATAR
var current_page: int = 0
var page_size: int = DEFAULT_PAGE_SIZE
var visible_slots: Array[Dictionary] = []


# @c_ref: CSlotViewer::CSlotViewer
func _init(p_strategy: RefCounted = null, p_table_id: int = UserInventoryMan.TABLE_AVATAR, p_page_size: int = DEFAULT_PAGE_SIZE) -> void:
	strategy = p_strategy
	table_id = p_table_id
	page_size = maxi(1, p_page_size)
	current_page = 0
	visible_slots = []


# @c_ref: CSlotViewer::RefreshFromInventory
func refresh(items: Array, current_char_id: int) -> Array[Dictionary]:
	visible_slots.clear()
	var start_idx: int = current_page * page_size
	var end_idx: int = mini(items.size(), start_idx + page_size)
	for i in range(start_idx, end_idx):
		var it: Variant = items[i]
		var entry: Dictionary = {
			"index": i,
			"item": it,
			"alpha": 255,
			"locked": false,
			"multi_slot_highlight": false,
			"compatible": true,
		}
		if strategy != null and strategy.has_method("evaluate_item"):
			var eval_res: Dictionary = strategy.call("evaluate_item", it, current_char_id)
			entry.merge(eval_res, true)
		visible_slots.append(entry)
	return visible_slots


func set_page(page: int) -> void:
	current_page = maxi(0, page)
