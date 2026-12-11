# @orig_class: CAIMonsterAdapter
# @status: done
class_name AIMonsterAdapter
extends RefCounted

var monster_id: int = 0
var grid_cell: Vector2i = Vector2i.ZERO
var target_cell: Vector2i = Vector2i.ZERO
var move_dir: int = -1
var aggro_range: int = 6
var active: bool = true


# @orig_method: 0x00757552 CAIMonsterAdapter::CAIMonsterAdapter
func _init(p_monster_id: int = 0, p_aggro_range: int = 6) -> void:
	monster_id = p_monster_id
	grid_cell = Vector2i.ZERO
	target_cell = Vector2i.ZERO
	move_dir = -1
	aggro_range = maxi(p_aggro_range, 1)
	active = true


# @orig_method: 0x00757590 CAIMonsterAdapter::UpdateTarget
func update_target(current_cell: Vector2i, bombers: Array[GOBomber], grid: TileGrid) -> int:
	grid_cell = current_cell
	move_dir = -1
	if not active:
		return -1
	var nearest_cell := Vector2i(-1, -1)
	var nearest_dist: int = aggro_range + 1
	for b: GOBomber in bombers:
		if b == null or b.is_dead:
			continue
		var bc: Vector2i = b.get_grid_cell()
		var d: int = AIBattleUtil.manhattan_dist(current_cell, bc)
		if d < nearest_dist:
			nearest_dist = d
			nearest_cell = bc
	if nearest_cell.x < 0:
		return -1
	target_cell = nearest_cell
	var dir: int = AIBattleUtil.direction_between(current_cell, nearest_cell)
	if dir >= 0 and grid != null:
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
		var nc: int = current_cell.x + delta.x
		var nr: int = current_cell.y + delta.y
		if grid.is_in_bounds(nc, nr) and not grid.is_static_blocked(nc, nr) and not grid.is_box_blocked(nc, nr):
			move_dir = dir
			return move_dir
	return -1
