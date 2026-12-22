# @orig_class: CStockContainerView
# @c_ref: shop_charte_matrix.md (CStockContainerView)
# @status: done
class_name StockContainerView
extends UIDialog

const BTN_ID_SEARCH_ITEM: int = 3559
const SPRITE_BT_SEARCH_ITEM: String = "MyInfo/MP_BtSearchItem"

var stock_entries: Array[Dictionary] = []
var scroll_offset: int = 0


# @c_ref: CStockContainerView::CStockContainerView
func _init() -> void:
	super._init()
	stock_entries = []
	scroll_offset = 0


func set_entries(entries: Array[Dictionary]) -> void:
	stock_entries = entries.duplicate(true)
	scroll_offset = 0


func get_entry_count() -> int:
	return stock_entries.size()
