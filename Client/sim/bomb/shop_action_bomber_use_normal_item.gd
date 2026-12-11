# @orig_class: CShopActionBomberUseNormalItem
# @status: done
class_name ShopActionBomberUseNormalItem
extends ShopAction

var bomber: GOShopBomber = null
var item_context: RefCounted = null
var item_id: int = AssetEnums.EItemCode.ITEM_BOMB


# @orig_method: 0x007EF31C CShopActionBomberUseNormalItem::CShopActionBomberUseNormalItem
func _init(p_bomber: GOShopBomber = null, p_context: RefCounted = null, p_item_id: int = AssetEnums.EItemCode.ITEM_BOMB) -> void:
	super._init()
	bomber = p_bomber
	item_context = p_context
	item_id = p_item_id


# @orig_method: 0x007EF378 CShopActionBomberUseNormalItem::Execute
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if bomber != null:
		bomber.last_used_normal_item_id = item_id
	is_completed = true
	return true
