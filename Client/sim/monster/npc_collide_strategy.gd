# @orig_class: CNpcCollideStrategy
# @c_ref: ca_part2.c:sub_952290..sub_9522DE (base vtable), sub_953086..sub_9532F6 (6 virtual hooks); ca_part1.c:sub_778043 (L725081 tile walkability)
# @status: done
class_name NpcCollideStrategy
extends RefCounted

# Exact C++ CNpcCollideStrategy holds only a pointer to its owning CGONpcObject* (this[1]).
var owner_npc: GONpcObject = null


# @orig_method: 0x00952290 CNpcCollideStrategy::CNpcCollideStrategy
func _init(p_owner: GONpcObject = null) -> void:
	owner_npc = p_owner


# @orig_method: 0x00952297 CNpcCollideStrategy::CanCollideBomberSpecial (vtable+4)
func can_collide_bomber_special(_bomber: GOBomber, _is_npc_side: bool) -> Dictionary:
	return {"allow": false, "handled": false}


# @orig_method: 0x009522A6 CNpcCollideStrategy::OnCollideBomberSpecial (vtable+8)
func on_collide_bomber_special(_bomber: GOBomber, _is_npc_side: bool) -> Dictionary:
	return {"handled": false, "event": {}}


# @orig_method: 0x009522B3 CNpcCollideStrategy::CanCollideUser (vtable+12)
func can_collide_user(_bomber: GOBomber) -> Dictionary:
	return {"allow": false, "handled": false}


# @orig_method: 0x009522C2 CNpcCollideStrategy::OnCollideUser (vtable+16)
func on_collide_user(_bomber: GOBomber) -> Dictionary:
	return {"handled": false, "event": {}}


# @orig_method: 0x009522CF CNpcCollideStrategy::CanCollideSolid (vtable+20)
func can_collide_solid() -> Dictionary:
	return {"allow": false, "handled": false}


# @orig_method: 0x009522DE CNpcCollideStrategy::OnCollideSolid (vtable+24)
func on_collide_solid(_other_npc: GONpcObject) -> Dictionary:
	return {"handled": false, "event": {}}


# @c_ref: ca_part1.c:sub_778043 (L725081-725119) & sub_72C0DF (L660859-660867):
# In C++ & MapScript XML: passType flags are BLOCK masks (1 = blocked by obstacle, 0 = can pass through).
# e.g. SmallMonster passType="box=1,static=1,bomb=1" (blocked by all); MonGhost passType="box=0,static=0,bomb=0" (ghost passes all).
static func can_npc_enter_cell(
	npc: GONpcObject,
	grid: TileGrid,
	col: int,
	row: int,
	has_bomb: bool = false
) -> bool:
	if grid == null or not grid.is_in_bounds(col, row):
		return false
	var block_static: bool = true
	var block_box: bool = true
	var block_bomb: bool = true
	if npc is GONpcBasicMon:
		var bm: GONpcBasicMon = npc as GONpcBasicMon
		block_static = bm.pass_static != 0
		block_box = bm.pass_box != 0
		block_bomb = bm.pass_bomb != 0
	if block_static and grid.is_solid_blocked(col, row):
		return false
	if block_box and grid.is_box_blocked(col, row):
		return false
	if block_bomb and has_bomb:
		return false
	return true


# @c_ref: ca_part1.c:sub_778043 (L725104-725117) — checks GOTilePassable exit mask (sub_5C1027) on source cell and enter mask (sub_5C0EE2) on target cell.
static func can_npc_move_between_cells(
	npc: GONpcObject,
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
	return can_npc_enter_cell(npc, grid, to_col, to_row, has_bomb)


# Instance convenience wrapper delegating to static sub_778043 helper using owner_npc.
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
	return NpcCollideStrategy.can_npc_move_between_cells(
		owner_npc, grid, from_col, from_row, to_col, to_row, move_dir, has_bomb, passable_tiles
	)
