# @orig_class: CAIBattleUtil
# @status: done
class_name AIBattleUtil
extends RefCounted


# @orig_method: 0x00970241 CAIBattleUtil::ManhattanDist
static func manhattan_dist(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


# @orig_method: 0x0156A641 CAIBattleUtil::DirectionBetween
static func direction_between(from_cell: Vector2i, to_cell: Vector2i) -> int:
	var dx: int = to_cell.x - from_cell.x
	var dy: int = to_cell.y - from_cell.y
	if dx == 0 and dy == 0:
		return -1
	if absi(dx) >= absi(dy):
		return GOBomberBase.DIR_LEFT if dx < 0 else GOBomberBase.DIR_RIGHT
	return GOBomberBase.DIR_UP if dy < 0 else GOBomberBase.DIR_DOWN


static func is_in_blast_line(cell: Vector2i, bomb_cell: Vector2i, power: int, grid: TileGrid = null) -> bool:
	if cell == bomb_cell:
		return true
	if cell.x != bomb_cell.x and cell.y != bomb_cell.y:
		return false
	var dist: int = manhattan_dist(cell, bomb_cell)
	if dist > maxi(power, 1):
		return false
	if grid == null:
		return true
	var step_x: int = signi(cell.x - bomb_cell.x)
	var step_y: int = signi(cell.y - bomb_cell.y)
	for s in range(1, dist):
		var cx: int = bomb_cell.x + step_x * s
		var cy: int = bomb_cell.y + step_y * s
		if grid.is_static_blocked(cx, cy) or grid.is_box_blocked(cx, cy):
			return false
	return true


static func build_threat_set(bombs: Array[GOBomb], blasts: Array[Dictionary], grid: TileGrid) -> Dictionary:
	var threatened: Dictionary = {}
	for bl: Dictionary in blasts:
		threatened[Vector2i(int(bl.get("col", -1)), int(bl.get("row", -1)))] = true
	for bomb: GOBomb in bombs:
		if not bomb.is_valid:
			continue
		var bc: Vector2i = Vector2i(bomb.grid_col, bomb.grid_row)
		threatened[bc] = true
		var reach: int = maxi(bomb.power, 1)
		for d in range(4):
			var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
			for s in range(1, reach + 1):
				var nc: int = bc.x + delta.x * s
				var nr: int = bc.y + delta.y * s
				if grid != null and not grid.is_in_bounds(nc, nr):
					break
				if grid != null and grid.is_static_blocked(nc, nr):
					break
				threatened[Vector2i(nc, nr)] = true
				if grid != null and grid.is_box_blocked(nc, nr):
					break
	return threatened
