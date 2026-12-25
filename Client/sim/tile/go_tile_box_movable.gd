# @note: Godot-only synthetic intermediate class (no CGOTileBoxMovable RTTI in ca.exe; CGOTileMoveAbleBox extends CGOTileFixed).
# @status: done
class_name GOTileBoxMovable
extends GOTileBox

var box_id: int = -1
var target_row: int = -1
var target_col: int = -1
var is_turn_box: bool = false


func _init() -> void:
	super._init()
	box_movability = MapEnums.EBoxMovability.BOX_MOVABLE
	box_id = -1
	target_row = -1
	target_col = -1
	is_turn_box = false


func get_target_pixel_pos() -> Vector2i:
	return Vector2i(TILE_PIXEL_SIZE * target_col, TILE_PIXEL_SIZE * target_row + TILE_ANCHOR_Y_OFFSET)
