# @orig_class: CGamePlayMap
# @status: done
class_name GamePlayMap
extends RefCounted

var map_name: String = ""
var cols: int = 15
var rows: int = 13
var tile_size: int = TileGrid.TILE_SIZE
var bgm_path: String = ""
var total_boxes_initial: int = 0
var remaining_boxes: int = 0
var spawns: Array[Vector2i] = []


# @orig_method: 0x006F55A5 CGamePlayMap::CGamePlayMap
func _init() -> void:
	map_name = ""
	cols = 15
	rows = 13
	tile_size = TileGrid.TILE_SIZE
	bgm_path = ""
	total_boxes_initial = 0
	remaining_boxes = 0
	spawns = []


# @orig_method: 0x006F55E4 CGamePlayMap::BindTileGrid
func bind_tile_grid(p_name: String, grid: TileGrid, p_bgm: String = "") -> void:
	map_name = p_name
	bgm_path = p_bgm
	if grid == null:
		return
	cols = grid.cols
	rows = grid.rows
	spawns = grid.spawns.duplicate()
	total_boxes_initial = _count_boxes(grid)
	remaining_boxes = total_boxes_initial


func refresh_box_count(grid: TileGrid) -> int:
	if grid == null:
		return remaining_boxes
	remaining_boxes = _count_boxes(grid)
	return remaining_boxes


func get_pixel_size() -> Vector2i:
	return Vector2i(cols * tile_size, rows * tile_size)


static func _count_boxes(grid: TileGrid) -> int:
	var count: int = 0
	for r in range(grid.rows):
		for c in range(grid.cols):
			if grid.is_box_blocked(c, r):
				count += 1
	return count
