# @orig_class: CNpcCollideStrategy
# @status: done
class_name NpcCollideStrategy
extends RefCounted

const ACT_NONE: int = 0
const ACT_TRAP_PLAYER: int = 1
const ACT_KILL_PLAYER: int = 2
const ACT_DAMAGE_MONSTER: int = 3
const ACT_FREEZE_PLAYER: int = 4
const ACT_BOUNCE_REVERSE: int = 5

var ignore_boxes: bool = false
var ignore_bombs: bool = false
var contact_action: int = ACT_TRAP_PLAYER


# @orig_method: 0x0073EFC4 CNpcCollideStrategy::CNpcCollideStrategy
func _init(p_contact_action: int = ACT_TRAP_PLAYER, p_ignore_boxes: bool = false, p_ignore_bombs: bool = false) -> void:
	contact_action = p_contact_action
	ignore_boxes = p_ignore_boxes
	ignore_bombs = p_ignore_bombs


# @orig_method: 0x0073EFCD CNpcCollideStrategy::CanEnterCell
func can_enter_cell(grid: TileGrid, col: int, row: int, has_bomb: bool = false) -> bool:
	if grid == null or not grid.is_in_bounds(col, row):
		return false
	if grid.is_solid_blocked(col, row):
		return false
	if not ignore_boxes and grid.is_box_blocked(col, row):
		return false
	if not ignore_bombs and has_bomb:
		return false
	return true


# @c_ref: 0x0095E8C8 (ca_part2.c:234669..234671) — NPCs check TILE_PASSABLE exit/enter walk masks
func can_move_between_cells(
	grid: TileGrid,
	from_col: int,
	from_row: int,
	to_col: int,
	to_row: int,
	move_dir: int,
	has_bomb: bool = false,
	passable_tiles: Dictionary = {}
) -> bool:
	if not passable_tiles.is_empty() and move_dir >= 0 and move_dir <= 3:
		var src_pt: GOTilePassable = passable_tiles.get(Vector2i(from_col, from_row), null) as GOTilePassable
		if src_pt != null and not src_pt.can_walk_exit_dir(move_dir):
			return false
		var dst_pt: GOTilePassable = passable_tiles.get(Vector2i(to_col, to_row), null) as GOTilePassable
		if dst_pt != null and not dst_pt.can_walk_enter_dir(move_dir):
			return false
	return can_enter_cell(grid, to_col, to_row, has_bomb)


func resolve_bomber_contact(bomber: GOBomber) -> int:
	if bomber == null or bomber.is_dead or bomber.invuln_timer > 0:
		return ACT_NONE
	if int(bomber.buff_timers.get("shield", 0)) > 0:
		return ACT_NONE
	return contact_action
