# @orig_class: CGridMan
# @status: done
class_name GridMan
extends RefCounted

# Direction table (sub_794B11, dword_EA573C..dword_EA5758)
const DIR_LEFT: int = 0
const DIR_UP: int = 1
const DIR_RIGHT: int = 2
const DIR_DOWN: int = 3
const DIR_DELTAS: Array[Vector2i] = [
	Vector2i(-1, 0),
	Vector2i(0, -1),
	Vector2i(1, 0),
	Vector2i(0, 1),
]

# Verified tick / geometry / search constants (CGridMan)
const ACTIVE_FLAME_TICKS: int = 26
const DANGER_LEAVE_TICKS: int = 40
const DANGER_REMAIN_TICKS: int = 70
const HAZARD_PENALTY: int = 1000
const FLAME_PENALTY_MULT: int = 5
const SAFE_BOMB_BFS_LIMIT: int = 20
const REACHABLE_BFS_LIMIT: int = 40
const SURROUND_RADIUS: int = 2

var cols: int = 15
var rows: int = 13
var tile_size_px: int = 40
var occupancy: Dictionary = {}

# Flat CGridNode / global arrays indexed by (x + cols * y)
var block_kind: Array[int] = []       # 0=ground, 1=static, 2=box, 3=multi_hp_box, 4=obstacle
var tile_sub_flag: Array[int] = []    # 2=hazard_tile, 4=no_bomb_tile
var box_hp: Array[int] = []           # -1=indestructible
var last_blast_tick: Array[int] = []
var danger_tick: Array[int] = []
var bomb_at: Array[int] = []          # 0=none, else 1-based index into active_bombs
var item_id: Array[int] = []          # -1=none
var cell_pass_flags: Array[int] = []  # sub_793999: bit (0x100 << dir) allows blast crossing

var active_bombs: Array[Dictionary] = [] # {x, y, owner_id, bomb_id, explode_tick, power}
var linked_cells: Dictionary = {}        # Vector2i -> bool
var danger_revision: int = 0


# @orig_method: 0x00799BB2 CGridMan::CGridMan
func _init(p_cols: int = 15, p_rows: int = 13, p_tile_px: int = 40) -> void:
	tile_size_px = maxi(p_tile_px, 1)
	reset_grid(p_cols, p_rows)


# @orig_method: 0x00799C10 CGridMan::~CGridMan
func dispose() -> void:
	occupancy.clear()
	active_bombs.clear()
	linked_cells.clear()
	block_kind.clear()
	tile_sub_flag.clear()
	box_hp.clear()
	last_blast_tick.clear()
	danger_tick.clear()
	bomb_at.clear()
	item_id.clear()
	cell_pass_flags.clear()
	danger_revision = 0


func reset_grid(p_cols: int = cols, p_rows: int = rows) -> void:
	cols = maxi(p_cols, 1)
	rows = maxi(p_rows, 1)
	var total: int = cols * rows
	occupancy = {}
	active_bombs = []
	linked_cells = {}
	danger_revision = 0
	block_kind.resize(total)
	tile_sub_flag.resize(total)
	box_hp.resize(total)
	last_blast_tick.resize(total)
	danger_tick.resize(total)
	bomb_at.resize(total)
	item_id.resize(total)
	cell_pass_flags.resize(total)
	block_kind.fill(0)
	tile_sub_flag.fill(0)
	box_hp.fill(0)
	last_blast_tick.fill(0)
	danger_tick.fill(0)
	bomb_at.fill(0)
	item_id.fill(-1)
	cell_pass_flags.fill(0x0F00)


func cell_index(x: int, y: int) -> int:
	return x + cols * y


func in_bounds(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.x < cols and tile.y >= 0 and tile.y < rows


func pixel_to_tile(pixel_pos: Vector2i) -> Vector2i:
	return Vector2i(int(floor(float(pixel_pos.x) / float(tile_size_px))), int(floor(float(pixel_pos.y) / float(tile_size_px))))


func set_occupant(tile: Vector2i, entity_id: int) -> void:
	if in_bounds(tile):
		occupancy[tile] = entity_id


func get_occupant(tile: Vector2i) -> int:
	return int(occupancy.get(tile, -1))


func set_cell_block(pos: Vector2i, kind: int, hp: int = 0) -> void:
	if not in_bounds(pos):
		return
	var idx: int = cell_index(pos.x, pos.y)
	block_kind[idx] = kind
	box_hp[idx] = hp


func set_cell_sub_flag(pos: Vector2i, flag: int) -> void:
	if not in_bounds(pos):
		return
	tile_sub_flag[cell_index(pos.x, pos.y)] = flag


func set_cell_item(pos: Vector2i, p_item_id: int) -> void:
	if not in_bounds(pos):
		return
	item_id[cell_index(pos.x, pos.y)] = p_item_id


func set_cell_last_blast_tick(pos: Vector2i, tick: int) -> void:
	if not in_bounds(pos):
		return
	last_blast_tick[cell_index(pos.x, pos.y)] = tick


func set_cell_danger_tick(pos: Vector2i, tick: int) -> void:
	if not in_bounds(pos):
		return
	danger_tick[cell_index(pos.x, pos.y)] = tick


func set_cell_bomb_at(pos: Vector2i, val: int) -> void:
	if not in_bounds(pos):
		return
	bomb_at[cell_index(pos.x, pos.y)] = val


func set_linked_cell(pos: Vector2i, enabled: bool = true) -> void:
	if not in_bounds(pos):
		return
	if enabled:
		linked_cells[pos] = true
	else:
		linked_cells.erase(pos)


func load_from_tile_grid(tile_grid: TileGrid) -> void:
	if tile_grid == null:
		return
	reset_grid(tile_grid.cols, tile_grid.rows)
	for y: int in range(rows):
		for x: int in range(cols):
			var t: int = tile_grid.get_tile_type(x, y)
			var idx: int = cell_index(x, y)
			if t == MapEnums.ETileType.TILE_STATIC:
				block_kind[idx] = 1
			elif t == MapEnums.ETileType.TILE_BOX:
				block_kind[idx] = 2
			elif t == MapEnums.ETileType.TILE_GROUND and tile_grid.is_solid_blocked(x, y):
				block_kind[idx] = 1
			else:
				# TILE_GROUND (walkable), TILE_PASSABLE (bush/roof), TILE_DECORATOR are walkable
				block_kind[idx] = 0


# @orig_method: 0x00793D20 CGridMan::OppositeDir
static func opposite_dir(dir: int) -> int:
	return (dir + 2) % 4


# @orig_method: 0x00793DC7 CGridMan::GetCellDangerRemainTicks
func get_cell_danger_remain_ticks(pos: Vector2i, cur_tick: int) -> int:
	if not in_bounds(pos):
		return 0
	var idx: int = cell_index(pos.x, pos.y)
	if cur_tick < last_blast_tick[idx] + ACTIVE_FLAME_TICKS:
		return 0
	var dt: int = danger_tick[idx]
	if cur_tick > dt + DANGER_REMAIN_TICKS:
		return 0
	return dt - cur_tick + DANGER_REMAIN_TICKS


# @orig_method: 0x00793E62 CGridMan::IsCellSafeInWindow
func is_cell_safe_in_window(pos: Vector2i, enter_tick: int, leave_tick: int) -> Dictionary:
	if not in_bounds(pos):
		return {"safe": false, "penalty": HAZARD_PENALTY}
	var idx: int = cell_index(pos.x, pos.y)
	var lb: int = last_blast_tick[idx]
	var dt: int = danger_tick[idx]
	var sf: int = tile_sub_flag[idx]
	if lb != 0 and enter_tick < lb + ACTIVE_FLAME_TICKS:
		return {"safe": false, "penalty": FLAME_PENALTY_MULT * (lb - enter_tick + ACTIVE_FLAME_TICKS)}
	if dt != 0 and leave_tick > dt + DANGER_LEAVE_TICKS:
		return {"safe": false, "penalty": leave_tick - dt - DANGER_LEAVE_TICKS}
	if sf == 2:
		return {"safe": false, "penalty": HAZARD_PENALTY}
	return {"safe": true, "penalty": 0}


# @orig_method: 0x00793F27 CGridMan::IsCellInActiveFlame
func is_cell_in_active_flame(pos: Vector2i, cur_tick: int) -> bool:
	if not in_bounds(pos):
		return false
	return cur_tick < last_blast_tick[cell_index(pos.x, pos.y)] + ACTIVE_FLAME_TICKS


# @orig_method: 0x00793D34 CGridMan::IsCellBlocked
func is_cell_blocked(x: int, y: int, block_on_bomb: bool, block_on_box: bool) -> bool:
	if not in_bounds(Vector2i(x, y)):
		return true
	var idx: int = cell_index(x, y)
	var bk: int = block_kind[idx]
	if bk == 1 or bk == 4:
		return true
	if bk == 2 or bk == 3:
		if block_on_box:
			return true
		return block_on_bomb and bomb_at[idx] != 0
	return block_on_bomb and bomb_at[idx] != 0


# @orig_method: 0x00793999 CGridMan::CanPassDir
func can_pass_dir(pos: Vector2i, dir: int) -> bool:
	if not in_bounds(pos):
		return false
	return (cell_pass_flags[cell_index(pos.x, pos.y)] & (256 << dir)) != 0


# @orig_method: 0x0079739E CGridMan::ExplodeBombChain
func explode_bomb_chain(cell_pos: Vector2i, blast_tag: int, out_set: Dictionary) -> void:
	if not in_bounds(cell_pos):
		return
	var idx: int = cell_index(cell_pos.x, cell_pos.y)
	var b_slot: int = bomb_at[idx]
	if b_slot == 0:
		return
	var b_idx: int = b_slot - 1
	var bomb_id: int = int(active_bombs[b_idx]["bomb_id"])
	var power: int = int(active_bombs[b_idx]["power"])
	var in_special: bool = linked_cells.has(cell_pos)
	on_cell_blasted(cell_pos, blast_tag)
	# sub_793677: remove matching bomb from active_bombs and re-index bomb_at
	for i: int in range(active_bombs.size() - 1, -1, -1):
		if int(active_bombs[i]["bomb_id"]) == bomb_id:
			active_bombs.remove_at(i)
	bomb_at.fill(0)
	for i: int in range(active_bombs.size()):
		var b: Dictionary = active_bombs[i]
		var bp := Vector2i(int(b["x"]), int(b["y"]))
		if in_bounds(bp):
			bomb_at[cell_index(bp.x, bp.y)] = i + 1
	for d: int in range(4):
		var next_pos: Vector2i = cell_pos + DIR_DELTAS[d]
		if in_bounds(next_pos) and can_pass_dir(cell_pos, d) and can_pass_dir(next_pos, opposite_dir(d)):
			propagate_blast_ray(next_pos, power - 1, d, blast_tag, out_set)
	if in_special:
		for lc_v in linked_cells.keys():
			var lc: Vector2i = lc_v as Vector2i
			if in_bounds(lc) and block_kind[cell_index(lc.x, lc.y)] == 0:
				on_cell_blasted(lc, blast_tag)
				for i: int in range(4):
					var np: Vector2i = lc + DIR_DELTAS[i]
					if in_bounds(np) and can_pass_dir(lc, i) and can_pass_dir(np, opposite_dir(i)):
						propagate_blast_ray(np, 0, i, blast_tag, out_set)


# @orig_method: 0x00797F6A CGridMan::PropagateBlastRay
func propagate_blast_ray(start_pos: Vector2i, remain_steps: int, dir: int, blast_tag: int, out_set: Dictionary) -> void:
	if not in_bounds(start_pos):
		return
	var cur: Vector2i = start_pos
	var remain: int = remain_steps
	while true:
		var idx: int = cell_index(cur.x, cur.y)
		var bk: int = block_kind[idx]
		if bk == 2 or bk == 3:
			out_set[cur] = true
			return
		if is_cell_blocked(cur.x, cur.y, false, true):
			return
		if bomb_at[idx] != 0:
			explode_bomb_chain(cur, blast_tag, out_set)
		else:
			on_cell_blasted(cur, blast_tag)
		if remain == 0:
			return
		var next_pos: Vector2i = cur + DIR_DELTAS[dir]
		if not in_bounds(next_pos):
			return
		if not (can_pass_dir(cur, dir) and can_pass_dir(next_pos, opposite_dir(dir))):
			return
		remain -= 1
		cur = next_pos


# @orig_method: 0x00793B89 CGridMan::OnCellBlasted
func on_cell_blasted(pos: Vector2i, cur_tick: int) -> void:
	if not in_bounds(pos):
		return
	var idx: int = cell_index(pos.x, pos.y)
	bomb_at[idx] = 0
	danger_tick[idx] = 0
	last_blast_tick[idx] = cur_tick
	var bk: int = block_kind[idx]
	if bk == 0:
		item_id[idx] = -1
		if tile_sub_flag[idx] != 2:
			tile_sub_flag[idx] = 0
	elif bk == 2:
		block_kind[idx] = 0
	elif bk == 3:
		if box_hp[idx] != -1:
			box_hp[idx] -= 1
			if box_hp[idx] == 0:
				block_kind[idx] = 0


# @orig_method: 0x0079A241 CGridMan::AddBomb
func add_bomb(owner_id: int, bomb_id: int, pos: Vector2i, power: int, explode_tick: int) -> Array[Vector2i]:
	var newly_danger: Array[Vector2i] = []
	if not in_bounds(pos):
		return newly_danger
	var idx: int = cell_index(pos.x, pos.y)
	var had_bomb: bool = bomb_at[idx] != 0
	if owner_id != -1:
		for i: int in range(active_bombs.size() - 1, -1, -1):
			if int(active_bombs[i]["bomb_id"]) == bomb_id:
				active_bombs.remove_at(i)
	active_bombs.append({
		"x": pos.x,
		"y": pos.y,
		"owner_id": owner_id,
		"bomb_id": bomb_id,
		"explode_tick": explode_tick,
		"power": power,
	})
	var prev_danger: Array[int] = danger_tick.duplicate()
	recompute_danger_map()
	for y: int in range(rows):
		for x: int in range(cols):
			var ci: int = cell_index(x, y)
			if prev_danger[ci] == 0 and danger_tick[ci] != 0:
				newly_danger.append(Vector2i(x, y))
	danger_revision += 1
	if had_bomb:
		on_bomb_explode(owner_id, pos, explode_tick)
	return newly_danger


# @orig_method: 0x00799C96 CGridMan::RecomputeDangerMap (also 0x00798D25, 0x00797E56)
func recompute_danger_map() -> void:
	danger_tick.fill(0)
	bomb_at.fill(0)
	for i: int in range(active_bombs.size()):
		var b: Dictionary = active_bombs[i]
		var bp := Vector2i(int(b["x"]), int(b["y"]))
		if in_bounds(bp):
			bomb_at[cell_index(bp.x, bp.y)] = i + 1

	var visited_best: Dictionary = {}
	var danger_set: Dictionary = {}
	var linked_ticks: Array[int] = []
	for b: Dictionary in active_bombs:
		var bp := Vector2i(int(b["x"]), int(b["y"]))
		if not in_bounds(bp):
			continue
		var tick: int = int(b["explode_tick"])
		var power: int = int(b["power"])
		_propagate_bomb(bp, power, tick, visited_best, danger_set)
		if linked_cells.has(bp):
			linked_ticks.append(tick)

	if not linked_ticks.is_empty():
		var min_linked_tick: int = linked_ticks[0]
		for t: int in linked_ticks:
			if t < min_linked_tick:
				min_linked_tick = t
		for lc_v in linked_cells.keys():
			var lc: Vector2i = lc_v as Vector2i
			if in_bounds(lc) and block_kind[cell_index(lc.x, lc.y)] == 0:
				_propagate_bomb(lc, 1, min_linked_tick, visited_best, danger_set)


# @orig_method: 0x00798D25 CGridMan::PropagateBombDanger
func _propagate_bomb(origin: Vector2i, power: int, tick: int, visited_best: Dictionary, danger_set: Dictionary) -> void:
	if not in_bounds(origin):
		return
	if visited_best.has(origin) and tick >= int(visited_best[origin]):
		return
	visited_best[origin] = tick
	danger_set[origin] = true
	var idx: int = cell_index(origin.x, origin.y)
	if danger_tick[idx] == 0 or tick < danger_tick[idx]:
		danger_tick[idx] = tick
	for d: int in range(4):
		var next_cell: Vector2i = origin + DIR_DELTAS[d]
		if in_bounds(next_cell):
			_propagate_ray(next_cell, tick, power - 1, d, visited_best, danger_set)


# @orig_method: 0x00797E56 CGridMan::PropagateRayDanger
func _propagate_ray(cell: Vector2i, tick: int, remain: int, dir: int, visited_best: Dictionary, danger_set: Dictionary) -> void:
	if not in_bounds(cell):
		return
	if is_cell_blocked(cell.x, cell.y, false, true):
		return
	var idx: int = cell_index(cell.x, cell.y)
	if danger_tick[idx] == 0 or tick < danger_tick[idx]:
		danger_tick[idx] = tick
	danger_set[cell] = true
	if bomb_at[idx] != 0:
		for b: Dictionary in active_bombs:
			if int(b["x"]) == cell.x and int(b["y"]) == cell.y:
				_propagate_bomb(cell, int(b["power"]), tick, visited_best, danger_set)
	if remain > 0:
		var next_cell: Vector2i = cell + DIR_DELTAS[dir]
		if in_bounds(next_cell):
			_propagate_ray(next_cell, tick, remain - 1, dir, visited_best, danger_set)


# @orig_method: 0x00799E3A CGridMan::OnBombExplode
func on_bomb_explode(owner_id: int, pos: Vector2i, cur_tick: int, spawned_items: Dictionary = {}) -> void:
	if not in_bounds(pos):
		return
	var found_idx: int = -1
	for i: int in range(active_bombs.size()):
		if int(active_bombs[i]["x"]) == pos.x and int(active_bombs[i]["y"]) == pos.y:
			found_idx = i
			break
	if found_idx == -1:
		return
	var removed: Dictionary = active_bombs[found_idx]
	active_bombs.remove_at(found_idx)
	if int(removed["owner_id"]) != owner_id:
		return
	var power: int = int(removed["power"])
	var blasted: Array[Vector2i] = [pos]
	var seen: Dictionary = {pos: true}
	for d: int in range(4):
		var cur: Vector2i = pos
		for _s: int in range(maxi(power, 0)):
			cur += DIR_DELTAS[d]
			if not in_bounds(cur):
				break
			var bk: int = block_kind[cell_index(cur.x, cur.y)]
			if bk == 1 or bk == 4:
				break
			if not seen.has(cur):
				seen[cur] = true
				blasted.append(cur)
			if bk == 2 or bk == 3:
				break
	for c: Vector2i in blasted:
		on_cell_blasted(c, cur_tick)
		if spawned_items.has(c):
			set_cell_item(c, int(spawned_items[c]))
	recompute_danger_map()
	danger_revision += 1


# @orig_method: 0x00798E02 CGridMan::GetHitboxDangerTicks
func get_hitbox_danger_ticks(rect: Rect2i, cur_tick: int) -> Dictionary:
	var result: Dictionary = {
		"in_danger": false,
		"remain_ticks": 0,
		"danger_area": 0,
	}
	if rect.position.x < 0 or rect.position.y < 0 or rect.end.x > cols * tile_size_px or rect.end.y > rows * tile_size_px:
		return result

	var x0: int = int(rect.position.x / tile_size_px)
	var x1: int = int(rect.end.x / tile_size_px)
	var y0: int = int(rect.position.y / tile_size_px)
	var y1: int = int(rect.end.y / tile_size_px)
	var corners: Array[Vector2i] = [Vector2i(x0, y0)]
	if y0 != y1:
		corners.append(Vector2i(x0, y1))
	if x0 != x1:
		corners.append(Vector2i(x1, y0))
		if y0 != y1:
			corners.append(Vector2i(x1, y1))

	var danger_area: int = 0
	var remain_list: Array[int] = []
	for cell: Vector2i in corners:
		if not in_bounds(cell):
			continue
		var safe_info: Dictionary = is_cell_safe_in_window(cell, cur_tick, cur_tick)
		if not bool(safe_info["safe"]):
			var cell_rect := Rect2i(cell.x * tile_size_px, cell.y * tile_size_px, tile_size_px, tile_size_px)
			var inter: Rect2i = cell_rect.intersection(rect)
			var area: int = inter.get_area()
			if area > 0:
				danger_area += area
				remain_list.append(get_cell_danger_remain_ticks(cell, cur_tick))

	result["danger_area"] = danger_area
	var threshold: int = int(2 * rect.size.x * rect.size.y / 3)
	if danger_area >= threshold:
		result["in_danger"] = true
		if not remain_list.is_empty():
			var min_remain: int = remain_list[0]
			for r: int in remain_list:
				if r < min_remain:
					min_remain = r
			result["remain_ticks"] = min_remain
	return result


# @orig_method: 0x00794BB7 CGridMan::IsInBombBlastLine
func is_in_bomb_blast_line(bomb_pos: Vector2i, target_pos: Vector2i, power: int) -> bool:
	if bomb_pos == target_pos:
		return true
	var dir: int = -1
	if bomb_pos.x == target_pos.x:
		dir = DIR_DOWN if target_pos.y > bomb_pos.y else DIR_UP
	elif bomb_pos.y == target_pos.y:
		dir = DIR_RIGHT if target_pos.x > bomb_pos.x else DIR_LEFT
	else:
		return false

	var cur: Vector2i = bomb_pos
	for _step: int in range(maxi(power, 0)):
		cur += DIR_DELTAS[dir]
		if not in_bounds(cur):
			return false
		if cur == target_pos:
			return true
		if is_cell_blocked(cur.x, cur.y, false, true):
			return false
	return false


# @orig_method: 0x00796297 CGridMan::CountSurroundingDanger
func count_surrounding_danger(center: Vector2i, cur_tick: int) -> Dictionary:
	var safe_count: int = 0
	var danger_count: int = 0
	var bomb_count: int = 0
	for x: int in range(center.x - SURROUND_RADIUS, center.x + SURROUND_RADIUS + 1):
		for y: int in range(center.y - SURROUND_RADIUS, center.y + SURROUND_RADIUS + 1):
			var p := Vector2i(x, y)
			if not in_bounds(p) or is_cell_blocked(x, y, false, true):
				continue
			var idx: int = cell_index(x, y)
			if danger_tick[idx] != 0 or cur_tick <= last_blast_tick[idx] + ACTIVE_FLAME_TICKS:
				danger_count += 1
			else:
				safe_count += 1
			if bomb_at[idx] != 0:
				bomb_count += 1
	return {
		"safe_count": safe_count,
		"danger_count": danger_count,
		"bomb_count": bomb_count,
	}


# @orig_method: 0x00794C6B CGridMan::CountOpenNeighbors
func count_open_neighbors(pos: Vector2i) -> int:
	var count: int = 0
	for d: int in range(4):
		var np: Vector2i = pos + DIR_DELTAS[d]
		if in_bounds(np) and not is_cell_blocked(np.x, np.y, true, true):
			count += 1
	return count


# @orig_method: 0x00799014 CGridMan::CanSafelyPlaceBombAt (also 0x0079942D, 0x0079820A)
func can_safely_place_bomb_at(pos: Vector2i, cur_tick: int, bomb_power: int) -> bool:
	if not in_bounds(pos):
		return false
	var idx: int = cell_index(pos.x, pos.y)
	if is_cell_blocked(pos.x, pos.y, true, true) or danger_tick[idx] != 0 or tile_sub_flag[idx] == 4:
		return false
	var queue: Array[Vector2i] = _bfs_safe_cells(pos, cur_tick, SAFE_BOMB_BFS_LIMIT)
	for c: Vector2i in queue:
		if not is_in_bomb_blast_line(pos, c, bomb_power):
			return true
	return false


# @orig_method: 0x00799565 CGridMan::HasEnoughSafeSpace
func has_enough_safe_space(pos: Vector2i, cur_tick: int, min_cells: int) -> bool:
	if not in_bounds(pos):
		return false
	var idx: int = cell_index(pos.x, pos.y)
	if is_cell_blocked(pos.x, pos.y, true, true) or danger_tick[idx] != 0:
		return false
	var queue: Array[Vector2i] = _bfs_safe_cells(pos, cur_tick, min_cells)
	return queue.size() > min_cells


# @orig_method: 0x0079820A CGridMan::ExpandSafeNeighbors
func _bfs_safe_cells(start: Vector2i, cur_tick: int, limit: int) -> Array[Vector2i]:
	var visited: Dictionary = {start: true}
	var queue: Array[Vector2i] = [start]
	var qi: int = 0
	while qi < queue.size():
		var c: Vector2i = queue[qi]
		qi += 1
		for d: int in range(4):
			var n: Vector2i = c + DIR_DELTAS[d]
			if not in_bounds(n) or visited.has(n):
				continue
			if is_cell_blocked(n.x, n.y, true, true):
				continue
			var ni: int = cell_index(n.x, n.y)
			if danger_tick[ni] != 0:
				continue
			if cur_tick < last_blast_tick[ni] + ACTIVE_FLAME_TICKS:
				continue
			visited[n] = true
			queue.append(n)
		if queue.size() > limit:
			break
	return queue


# @orig_method: 0x00794D06 CGridMan::CanSpringJumpDir
func can_spring_jump_dir(pos: Vector2i, cur_tick: int, dir: int, max_dist: int) -> bool:
	if not in_bounds(pos) or dir < 0 or dir > 3 or max_dist <= 1:
		return false
	var step1: Vector2i = pos + DIR_DELTAS[dir]
	if not in_bounds(step1) or not is_cell_blocked(step1.x, step1.y, true, true):
		return false
	var cur: Vector2i = step1
	for _i: int in range(max_dist - 1):
		cur += DIR_DELTAS[dir]
		if not in_bounds(cur):
			break
		if not is_cell_blocked(cur.x, cur.y, true, true) \
				and (count_open_neighbors(cur) > 0 or danger_tick[cell_index(cur.x, cur.y)] == 0) \
				and not is_cell_in_active_flame(cur, cur_tick):
			return true
	return false


# @orig_method: 0x0079A866 CGridMan::IsReachableWithinSteps
func is_reachable_within_steps(start: Vector2i, target: Vector2i, max_steps: int) -> bool:
	if not in_bounds(start) or not in_bounds(target):
		return false
	var visited: Dictionary = {start: true}
	var open: Array[Dictionary] = [{
		"cell": start,
		"steps": 0,
		"h": absi(start.x - target.x) + absi(start.y - target.y),
	}]
	while not open.is_empty():
		var best_i: int = 0
		var best_h: int = int(open[0]["h"])
		for i: int in range(1, open.size()):
			var h: int = int(open[i]["h"])
			if h < best_h:
				best_h = h
				best_i = i
		var node: Dictionary = open[best_i]
		open.remove_at(best_i)
		var cell: Vector2i = node["cell"] as Vector2i
		var steps: int = int(node["steps"])
		if cell == target and steps < max_steps:
			return true
		for d: int in range(4):
			var n: Vector2i = cell + DIR_DELTAS[d]
			if not in_bounds(n) or visited.has(n) or is_cell_blocked(n.x, n.y, true, true):
				continue
			visited[n] = true
			open.append({
				"cell": n,
				"steps": steps + 1,
				"h": absi(n.x - target.x) + absi(n.y - target.y),
			})
		if visited.size() > REACHABLE_BFS_LIMIT:
			return false
	return false


# @orig_method: 0x0079AA0D CGridMan::IsAnyTargetReachable
func is_any_target_reachable(pos: Vector2i, max_dist: int, target_cells: Array[Vector2i]) -> bool:
	for t: Vector2i in target_cells:
		if absi(pos.x - t.x) + absi(pos.y - t.y) <= max_dist and is_reachable_within_steps(pos, t, max_dist):
			return true
	return false


# @orig_method: 0x0079ABC2 CGridMan::IsEnclosedOrCornered (also 0x0079AC4A)
func is_enclosed_or_cornered(pos: Vector2i, target_cells: Array[Vector2i]) -> bool:
	if not in_bounds(pos):
		return false
	var n: int = count_open_neighbors(pos)
	return n == 0 or (n <= 1 and is_any_target_reachable(pos, 4, target_cells))


const MAX_ITEM_BFS_NODES: int = 100 # 0x64 (sub_79AEEC)


# @orig_method: 0x00793DF6 CGridMan::ItemCandidateLess
static func item_candidate_less(a: Dictionary, b: Dictionary) -> bool:
	var ca: int = int(a.get("cost", 0))
	var cb: int = int(b.get("cost", 0))
	if ca == cb:
		return int(a.get("steps", 0)) < int(b.get("steps", 0))
	return ca < cb


# @orig_method: 0x0079AEEC CGridMan::FindReachableItems (also 0x007980A2)
func find_reachable_items(
	start: Vector2i,
	cur_tick: int,
	ticks_per_tile: int,
	avoid_cells: Array[Vector2i] = [],
	pickup_disabled: bool = false
) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	if not in_bounds(start) or is_cell_in_active_flame(start, cur_tick):
		return results

	var visited: Dictionary = {start: true}
	var queue: Array[Dictionary] = [{
		"cell": start,
		"parent": -1,
		"steps": 0,
		"cost": 0,
	}]
	var candidates: Array[Dictionary] = []
	var qi: int = 0
	while qi < queue.size():
		var cur_node: Dictionary = queue[qi]
		var cur_cell: Vector2i = cur_node["cell"] as Vector2i
		var cur_steps: int = int(cur_node["steps"])
		var cur_cost: int = int(cur_node["cost"])
		# sub_7980A2: expand 4 orthogonal neighbors
		for d: int in range(4):
			var next_cell: Vector2i = cur_cell + DIR_DELTAS[d]
			if not in_bounds(next_cell) or visited.has(next_cell):
				continue
			if is_cell_blocked(next_cell.x, next_cell.y, true, not pickup_disabled):
				continue
			var next_steps: int = cur_steps + 1
			var leave_tick: int = cur_tick + int(next_steps * ticks_per_tile / 30)
			var safe_info: Dictionary = is_cell_safe_in_window(next_cell, cur_tick, leave_tick)
			if not bool(safe_info["safe"]):
				continue
			var next_idx: int = queue.size()
			var next_cost: int = cur_cost + 1
			visited[next_cell] = true
			queue.append({
				"cell": next_cell,
				"parent": qi,
				"steps": next_steps,
				"cost": next_cost,
			})
			var ci: int = cell_index(next_cell.x, next_cell.y)
			if item_id[ci] != -1 and danger_tick[ci] == 0:
				candidates.append({
					"cell": next_cell,
					"item_id": item_id[ci],
					"node_idx": next_idx,
					"steps": next_steps,
					"cost": next_cost,
				})
		if queue.size() >= MAX_ITEM_BFS_NODES:
			break
		qi += 1

	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return GridMan.item_candidate_less(a, b)
	)

	for cand: Dictionary in candidates:
		var target_cell: Vector2i = cand["cell"] as Vector2i
		if is_enclosed_or_cornered(target_cell, avoid_cells):
			continue
		var rev_path: Array[Vector2i] = []
		var ni: int = int(cand["node_idx"])
		while ni >= 0:
			rev_path.append(queue[ni]["cell"] as Vector2i)
			ni = int(queue[ni]["parent"])
		rev_path.reverse()
		results.append({
			"cell": target_cell,
			"item_id": int(cand["item_id"]),
			"path": rev_path,
			"steps": int(cand["steps"]),
			"cost": int(cand["cost"]),
		})
	return results

