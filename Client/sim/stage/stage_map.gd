# @orig_class: CStageMap
# @c_ref: game_screen_matrix.md (CStageMap base map representation)
# @status: done
class_name StageMap
extends RefCounted

const DEFAULT_TILE_SIZE: int = 40
const BOARD_ORIGIN_X: int = 20
const BOARD_ORIGIN_Y: int = 40

var map_id: int = 0
var map_name: String = ""
var cols: int = 15
var rows: int = 13
var tile_size: int = DEFAULT_TILE_SIZE


# @c_ref: CStageMap::CStageMap
func _init(p_cols: int = 15, p_rows: int = 13) -> void:
	cols = clampi(p_cols, 1, 101)
	rows = clampi(p_rows, 1, 101)
	tile_size = DEFAULT_TILE_SIZE


func get_pixel_width() -> int:
	return cols * tile_size


func get_pixel_height() -> int:
	return rows * tile_size
