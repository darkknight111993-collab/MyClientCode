# @orig_class: CShopPlayItemMan
# @status: done
class_name ShopPlayItemMan
extends ItemMan

var preview_item_ids: Array[int] = []


# @orig_method: 0x008B2C45 CShopPlayItemMan::CShopPlayItemMan
func _init() -> void:
	super._init()
	preview_item_ids = []


# @orig_method: 0x008B2C7D CShopPlayItemMan::~CShopPlayItemMan
func dispose() -> void:
	preview_item_ids.clear()
	super.dispose()


func add_preview_item(item_id: int, data: Dictionary) -> void:
	register_item(item_id, data)
	if not preview_item_ids.has(item_id):
		preview_item_ids.append(item_id)
