# @orig_class: CShopPlayMap
# @status: done
class_name ShopPlayMap
extends RefCounted

var width: int = 7
var height: int = 7
var preview_tiles: Dictionary = {}


# @orig_method: 0x007F1ABD CShopPlayMap::CShopPlayMap
func _init(p_width: int = 7, p_height: int = 7) -> void:
	width = maxi(p_width, 1)
	height = maxi(p_height, 1)
	preview_tiles = {}


# @orig_method: 0x007F1B05 CShopPlayMap::~CShopPlayMap
func dispose() -> void:
	preview_tiles.clear()


func insert_preview_tile(tile_pos: Vector2i, tile_id: int, layer: int = 0, template: String = "") -> void:
	preview_tiles[tile_pos] = {"tile_id": tile_id, "layer": layer, "template": template}


func remove_preview_tile(tile_pos: Vector2i) -> void:
	preview_tiles.erase(tile_pos)


func has_preview_tile(tile_pos: Vector2i) -> bool:
	return preview_tiles.has(tile_pos)
