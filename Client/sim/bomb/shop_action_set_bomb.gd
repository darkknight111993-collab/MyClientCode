# @orig_class: CShopActionSetBomb
# @status: done
class_name ShopActionSetBomb
extends ShopAction

var bomber: GOShopBomber = null
var tile_pos: Vector2i = Vector2i.ZERO
var bomb_length: int = 1
var fuse_ms: int = GOShopBomber.PREVIEW_BOMB_FUSE_MS


# @orig_method: 0x007EEF69 CShopActionSetBomb::CShopActionSetBomb
func _init(p_bomber: GOShopBomber = null, p_tile_pos: Vector2i = Vector2i.ZERO, p_bomb_length: int = 1, p_fuse_ms: int = GOShopBomber.PREVIEW_BOMB_FUSE_MS) -> void:
	super._init()
	bomber = p_bomber
	tile_pos = p_tile_pos
	bomb_length = maxi(p_bomb_length, 1)
	fuse_ms = maxi(p_fuse_ms, 1)


# @orig_method: 0x007EF4D8 CShopActionSetBomb::Execute (sub_7F20D8, returns 1)
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if bomber != null:
		bomber.place_preview_bomb(tile_pos, bomb_length, false, fuse_ms)
	is_completed = true
	return true
