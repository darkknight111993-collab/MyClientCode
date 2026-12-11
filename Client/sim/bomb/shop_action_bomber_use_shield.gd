# @orig_class: CShopActionBomberUseShield
# @status: done
class_name ShopActionBomberUseShield
extends ShopAction

var bomber: GOShopBomber = null


# @orig_method: 0x007EF105 CShopActionBomberUseShield::CShopActionBomberUseShield
func _init(p_bomber: GOShopBomber = null) -> void:
	super._init()
	bomber = p_bomber


# @orig_method: 0x007EF155 CShopActionBomberUseShield::Execute
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if bomber != null:
		bomber.activate_shield()
	is_completed = true
	return true
