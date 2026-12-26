# @orig_class: CShopActionMapInsert
# @status: done
class_name ShopActionMapInsert
extends ShopAction

var target_map: RefCounted = null
var tile_pos: Vector2i = Vector2i.ZERO
var tile_id: int = 0
var layer_flag: int = 0
var tile_template: String = ""


# @orig_method: 0x007EF6DE CShopActionMapInsert::CShopActionMapInsert
func _init(p_map: RefCounted = null, p_tile_pos: Vector2i = Vector2i.ZERO, p_tile_id: int = 0, p_layer: int = 0, p_template: String = "") -> void:
	super._init()
	target_map = p_map
	tile_pos = p_tile_pos
	tile_id = p_tile_id
	layer_flag = p_layer
	tile_template = p_template


# @orig_method: 0x007EF173 CShopActionMapInsert::Execute
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if target_map != null and target_map.has_method("insert_preview_tile"):
		target_map.call("insert_preview_tile", tile_pos, tile_id, layer_flag, tile_template)
	is_completed = true
	return true
