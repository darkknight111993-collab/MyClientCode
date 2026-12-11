# @orig_class: CShopItemMan
# @status: done
class_name ShopItemMan
extends RefCounted

var catalog: Dictionary = {}
var featured_ids: Array[int] = []


# @orig_method: 0x008B1D42 CShopItemMan::CShopItemMan
func _init() -> void:
	catalog = {}
	featured_ids = []


# @orig_method: 0x008B2AD6 CShopItemMan::~CShopItemMan
func dispose() -> void:
	catalog.clear()
	featured_ids.clear()


func register_shop_item(shop_item_id: int, entry: Dictionary) -> void:
	catalog[shop_item_id] = entry.duplicate(true)


func get_shop_item(shop_item_id: int) -> Dictionary:
	return catalog.get(shop_item_id, {})


func search_by_category(category_id: int) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	for key: int in catalog.keys():
		var item: Dictionary = catalog[key]
		if int(item.get("category", -1)) == category_id:
			results.append(item)
	return results
