# @orig_class: CShopActionMapRemove
# @status: done
class_name ShopActionMapRemove
extends ShopAction

var target_map: RefCounted = null
var tile_pos: Vector2i = Vector2i.ZERO


# @orig_method: 0x007EF1AD CShopActionMapRemove::CShopActionMapRemove
func _init(p_map: RefCounted = null, p_tile_pos: Vector2i = Vector2i.ZERO) -> void:
	super._init()
	target_map = p_map
	tile_pos = p_tile_pos


# @orig_method: 0x007EF20B CShopActionMapRemove::Execute
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if target_map != null and target_map.has_method("remove_preview_tile"):
		target_map.call("remove_preview_tile", tile_pos)
	is_completed = true
	return true
