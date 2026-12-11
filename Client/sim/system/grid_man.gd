# @orig_class: CGridMan
# @status: done
class_name GridMan
extends RefCounted

var cols: int = 15
var rows: int = 13
var tile_size_px: int = 40
var occupancy: Dictionary = {}


# @orig_method: 0x00799BB2 CGridMan::CGridMan
func _init(p_cols: int = 15, p_rows: int = 13, p_tile_px: int = 40) -> void:
	cols = maxi(p_cols, 1)
	rows = maxi(p_rows, 1)
	tile_size_px = maxi(p_tile_px, 1)
	occupancy = {}


# @orig_method: 0x00799C10 CGridMan::~CGridMan
func dispose() -> void:
	occupancy.clear()


func in_bounds(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.x < cols and tile.y >= 0 and tile.y < rows


func pixel_to_tile(pixel_pos: Vector2i) -> Vector2i:
	return Vector2i(int(floor(float(pixel_pos.x) / float(tile_size_px))), int(floor(float(pixel_pos.y) / float(tile_size_px))))


func set_occupant(tile: Vector2i, entity_id: int) -> void:
	if in_bounds(tile):
		occupancy[tile] = entity_id


func get_occupant(tile: Vector2i) -> int:
	return int(occupancy.get(tile, -1))
