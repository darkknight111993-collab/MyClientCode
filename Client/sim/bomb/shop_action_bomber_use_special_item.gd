# @orig_class: CShopActionBomberUseSpecialItem
# @status: done
class_name ShopActionBomberUseSpecialItem
extends ShopAction

var bomber: GOShopBomber = null
var item_context: RefCounted = null
var item_id: int = AssetEnums.EItemCode.ITEM_SHIELD


# @orig_method: 0x007EF3CB CShopActionBomberUseSpecialItem::CShopActionBomberUseSpecialItem
func _init(p_bomber: GOShopBomber = null, p_context: RefCounted = null, p_item_id: int = AssetEnums.EItemCode.ITEM_SHIELD) -> void:
	super._init()
	bomber = p_bomber
	item_context = p_context
	item_id = p_item_id


# @orig_method: 0x007EF427 CShopActionBomberUseSpecialItem::Execute
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if bomber != null:
		bomber.last_used_special_item_id = item_id
	is_completed = true
	return true
