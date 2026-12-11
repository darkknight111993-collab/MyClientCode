# @orig_class: CShopActionBomberRelease
# @status: done
class_name ShopActionBomberRelease
extends ShopAction

var bomber: GOShopBomber = null


# @orig_method: 0x007EF096 CShopActionBomberRelease::CShopActionBomberRelease
func _init(p_bomber: GOShopBomber = null) -> void:
	super._init()
	bomber = p_bomber


# @orig_method: 0x007EF0E6 CShopActionBomberRelease::Execute
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if bomber != null:
		bomber.release_from_bubble()
	is_completed = true
	return true
