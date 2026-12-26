# @orig_class: CItemSearchDlg
# @status: done
class_name ItemSearchDlg
extends UIDialog

var query_text: String = ""
var category_filter: int = -1
var matched_items: Array[ShopItem] = []


# @orig_method: 0x004ECB3F CItemSearchDlg::CItemSearchDlg
# @c_ref: code_0092.c sub_4EC95E is ~CItemSearchDlg (dtor); dialog "Shop/S_DlgSearch" ("Shop Present Dialog")
func _init() -> void:
	super._init()
	query_text = ""
	category_filter = -1
	matched_items = []


func search_catalog(catalog: Array[ShopItem], query: String, cat_filter: int = -1) -> Array[ShopItem]:
	query_text = query.strip_edges().to_lower()
	category_filter = cat_filter
	matched_items.clear()
	for it: ShopItem in catalog:
		if it == null:
			continue
		if category_filter >= 0 and it.category != category_filter:
			continue
		if query_text.is_empty() or query_text in it.item_name.to_lower():
			matched_items.append(it)
	return matched_items
