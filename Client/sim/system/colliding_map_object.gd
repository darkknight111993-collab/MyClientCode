# @orig_class: CCollidingMapObject
# @status: done
class_name CollidingMapObject
extends RefCounted

var object_id: int = -1
var tile_pos: Vector2i = Vector2i.ZERO
var collision_rect: Rect2i = Rect2i()
var blocks_movement: bool = true
var blocks_blast: bool = false


# @orig_method: 0x0057D05E CCollidingMapObject::CCollidingMapObject
func _init(p_id: int = -1, p_tile: Vector2i = Vector2i.ZERO) -> void:
	object_id = p_id
	tile_pos = p_tile
	collision_rect = Rect2i(p_tile, Vector2i.ONE)


# @orig_method: 0x0057D18F CCollidingMapObject::~CCollidingMapObject
func dispose() -> void:
	blocks_movement = false
	blocks_blast = false


func occupies_tile(tile: Vector2i) -> bool:
	return collision_rect.has_point(tile)
