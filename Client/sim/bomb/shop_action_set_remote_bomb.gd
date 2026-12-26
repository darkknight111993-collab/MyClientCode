# @orig_class: CShopActionSetRemoteBomb
# @status: done
class_name ShopActionSetRemoteBomb
extends ShopAction

var bomber: GOShopBomber = null
var tile_pos: Vector2i = Vector2i.ZERO


# @orig_method: 0x007EEFCD CShopActionSetRemoteBomb::CShopActionSetRemoteBomb
func _init(p_bomber: GOShopBomber = null, p_tile_pos: Vector2i = Vector2i.ZERO) -> void:
	super._init()
	bomber = p_bomber
	tile_pos = p_tile_pos


# @orig_method: 0x007EF531 CShopActionSetRemoteBomb::Execute (sub_7F210C, returns 1)
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if bomber != null:
		bomber.place_preview_bomb(tile_pos, 1, true)
	is_completed = true
	return true
