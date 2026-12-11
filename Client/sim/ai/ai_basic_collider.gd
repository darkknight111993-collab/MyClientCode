# @orig_class: CAIBasicCollider
# @status: done
class_name AIBasicCollider
extends RefCounted

var tile_grid: TileGrid = null
var occupied_bomb_cells: Dictionary = {}


# @orig_method: 0x0073F1C7 CAIBasicCollider::CAIBasicCollider
func _init(p_grid: TileGrid = null) -> void:
	tile_grid = p_grid
	occupied_bomb_cells = {}


func update_bombs(bombs: Array[GOBomb]) -> void:
	occupied_bomb_cells.clear()
	for b: GOBomb in bombs:
		if b != null and b.is_valid:
			occupied_bomb_cells[Vector2i(b.grid_col, b.grid_row)] = true


func is_walkable(col: int, row: int, ignore_cell: Vector2i = Vector2i(-1, -1)) -> bool:
	if tile_grid == null or not tile_grid.is_in_bounds(col, row):
		return false
	var cell := Vector2i(col, row)
	var has_bomb: bool = occupied_bomb_cells.has(cell) and cell != ignore_cell
	return not tile_grid.is_blocked(col, row, true, false, false, false, has_bomb)


func has_adjacent_box(cell: Vector2i) -> bool:
	if tile_grid == null:
		return false
	for d in range(4):
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		if tile_grid.is_box_blocked(cell.x + delta.x, cell.y + delta.y):
			return true
	return false


func is_box_movable_at(col: int, row: int) -> bool:
	if tile_grid == null or not tile_grid.is_box_blocked(col, row):
		return false
	var idx: int = row * tile_grid.cols + col
	return idx >= 0 and idx < tile_grid.box_movable.size() and tile_grid.box_movable[idx] != 0
