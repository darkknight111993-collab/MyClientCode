# @orig_class: CShopActionBomberUseSpecialItem
# @c_ref: code_0410.c sub_7EF3CB, sub_7EF427 -> sub_89BDEA
# @status: done
class_name ShopActionBomberUseSpecialItem
extends ShopAction

var bomber: GOShopBomber = null            # this[1]
var item_context: RefCounted = null        # this[2]
var item_id: int = AssetEnums.EItemCode.ITEM_SHIELD # this[3]
var dispatch_special_item_cb: Callable = Callable() # hook for sub_89BDEA(ctx, item_id, bomber+1536, 1, 0)


# @orig_method: 0x007EF3CB CShopActionBomberUseSpecialItem::CShopActionBomberUseSpecialItem
func _init(p_bomber: GOShopBomber = null, p_context: RefCounted = null, p_item_id: int = AssetEnums.EItemCode.ITEM_SHIELD) -> void:
	super._init()
	bomber = p_bomber
	item_context = p_context
	item_id = p_item_id


# @orig_method: 0x007EF427 CShopActionBomberUseSpecialItem::Execute
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if dispatch_special_item_cb.is_valid():
		dispatch_special_item_cb.call(item_context, item_id, bomber, 1, 0)
	if bomber != null:
		bomber.last_used_special_item_id = item_id
	is_completed = true
	return true
