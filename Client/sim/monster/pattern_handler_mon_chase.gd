# @orig_class: CPatternHandlerMonChase
# @status: done
class_name PatternHandlerMonChase
extends RefCounted

var aggro_range: int = 7
var repath_interval: int = 8
var cooldown_ticks: int = 0
var last_dir: int = -1


# @orig_method: 0x007790CD CPatternHandlerMonChase::CPatternHandlerMonChase
func _init(p_aggro_range: int = 7, p_repath_interval: int = 8) -> void:
	aggro_range = maxi(p_aggro_range, 1)
	repath_interval = maxi(p_repath_interval, 1)
	cooldown_ticks = 0
	last_dir = -1


# @orig_method: 0x007790FD CPatternHandlerMonChase::ChooseDirection
# @c_ref: 0x0095E8C8 (ca_part2.c:234669..234671)
func choose_direction(
	mon_cell: Vector2i,
	bombers: Array[GOBomber],
	grid: TileGrid,
	strategy: NpcCollideStrategy,
	passable_tiles: Dictionary = {}
) -> int:
	if cooldown_ticks > 0:
		cooldown_ticks -= 1
		if last_dir >= 0:
			var prev_d: Vector2i = GOBomb.BOMB_DIR_DELTAS[last_dir]
			if strategy == null or strategy.can_move_between_cells(grid, mon_cell.x, mon_cell.y, mon_cell.x + prev_d.x, mon_cell.y + prev_d.y, last_dir, false, passable_tiles):
				return last_dir

	cooldown_ticks = repath_interval
	var best_cell := Vector2i(-1, -1)
	var best_dist: int = aggro_range + 1
	for b: GOBomber in bombers:
		if b == null or b.is_dead:
			continue
		var bc: Vector2i = b.get_grid_cell()
		var d: int = AIBattleUtil.manhattan_dist(mon_cell, bc)
		if d < best_dist:
			best_dist = d
			best_cell = bc

	if best_cell.x >= 0:
		var pref_dir: int = AIBattleUtil.direction_between(mon_cell, best_cell)
		if pref_dir >= 0:
			var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[pref_dir]
			if strategy == null or strategy.can_move_between_cells(grid, mon_cell.x, mon_cell.y, mon_cell.x + delta.x, mon_cell.y + delta.y, pref_dir, false, passable_tiles):
				last_dir = pref_dir
				return last_dir

	for d in range(4):
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		if strategy == null or strategy.can_move_between_cells(grid, mon_cell.x, mon_cell.y, mon_cell.x + delta.x, mon_cell.y + delta.y, d, false, passable_tiles):
			last_dir = d
			return last_dir
	last_dir = -1
	return -1
