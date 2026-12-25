# @orig_class: CShopActionBomberUseNormalItem
# @c_ref: code_0410.c sub_7EF31C, sub_7EF378 -> sub_89CAC8
# @status: done
class_name ShopActionBomberUseNormalItem
extends ShopAction

var bomber: GOShopBomber = null            # this[1]
var item_context: RefCounted = null        # this[2]
var item_id: int = AssetEnums.EItemCode.ITEM_BOMB # this[3]
var dispatch_normal_item_cb: Callable = Callable() # hook for sub_89CAC8(ctx, item_id, bomber+1528, x, y, v11, 0)


# @orig_method: 0x007EF31C CShopActionBomberUseNormalItem::CShopActionBomberUseNormalItem
func _init(p_bomber: GOShopBomber = null, p_context: RefCounted = null, p_item_id: int = AssetEnums.EItemCode.ITEM_BOMB) -> void:
	super._init()
	bomber = p_bomber
	item_context = p_context
	item_id = p_item_id


# @orig_method: 0x007EF378 CShopActionBomberUseNormalItem::Execute
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	var bx: int = bomber.pos_x if bomber != null else 0
	var by: int = bomber.pos_y if bomber != null else 0
	if dispatch_normal_item_cb.is_valid():
		dispatch_normal_item_cb.call(item_context, item_id, bomber, bx, by, 0)
	if bomber != null:
		bomber.last_used_normal_item_id = item_id
	is_completed = true
	return true
