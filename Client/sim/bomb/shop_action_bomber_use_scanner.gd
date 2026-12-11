# @orig_class: CShopActionBomberUseScanner
# @status: done
class_name ShopActionBomberUseScanner
extends ShopAction

var bomber: GOShopBomber = null


# @orig_method: 0x007EF2AE CShopActionBomberUseScanner::CShopActionBomberUseScanner
func _init(p_bomber: GOShopBomber = null) -> void:
	super._init()
	bomber = p_bomber


# @orig_method: 0x007EF2FE CShopActionBomberUseScanner::Execute
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if bomber != null:
		bomber.activate_scanner()
	is_completed = true
	return true
