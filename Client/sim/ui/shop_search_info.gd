# @orig_class: CShopSearchInfo
# @status: done
class_name ShopSearchInfo
extends RefCounted

var keyword: String = ""
var category_id: int = -1
var min_price: int = 0
var max_price: int = 0x7FFFFFFF
var sort_mode: int = 0


# @orig_method: 0x008FA3A7 CShopSearchInfo::CShopSearchInfo
func _init() -> void:
	reset()


# @orig_method: 0x008FA436 CShopSearchInfo::Reset
func reset() -> void:
	keyword = ""
	category_id = -1
	min_price = 0
	max_price = 0x7FFFFFFF
	sort_mode = 0


func matches(entry: Dictionary) -> bool:
	var price: int = int(entry.get("price", 0))
	if price < min_price or price > max_price:
		return false
	if category_id >= 0 and int(entry.get("category", -1)) != category_id:
		return false
	if not keyword.is_empty():
		return String(entry.get("name", "")).to_lower().contains(keyword.to_lower())
	return true
