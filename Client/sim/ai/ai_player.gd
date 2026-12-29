# @orig_class: CAIPlayer
# @status: done
class_name AIPlayer
extends RefCounted

const GRID_TICK_OFFSET: int = 1000

var slot: int = -1
var bomber: GOBomber = null
var collider: AIBasicCollider = null
var grid_man: GridMan = null
var ability: AIBattleAbility = null
var brain: AIGoalThink = null

var threat_cells: Dictionary = {}
var fire_end_ticks: Dictionary = {}
var explode_ticks: Dictionary = {}
var current_tick: int = 0
var grid_tick: int = 1000
var field_items: Array[Dictionary] = []
var enemies: Array[GOBomber] = []
var allies: Array[GOBomber] = []
var stalker_cells: Array[Vector2i] = []

var desired_dir: int = -1
var want_place_bomb: bool = false
var want_use_item: bool = false
var want_use_shield: bool = false # sub_790CB5 (ca.exe.c:748154)
var trapped_remaining_ticks: int = -1 # optional caller hint for sub_790D50; <0 disables low-timer branch
var bomb_power: int = 1
var can_place_bomb: bool = true
var cur_speed: int = 5
var max_speed: int = 9
var cur_power: int = 1
var max_power: int = 7
var bomb_limit: int = 1
var max_bombs_cap: int = 6
var active_bombs: int = 0
var elapsed_match_ticks: int = 0
var pickup_disabled: bool = false
var rng_state: int = 7919
var reaction_cooldown: int = 0
var _last_reaction_goal_type: int = 0
var smart_mode: bool = false
var smart_tier: int = 2


# @orig_method: 0x007923CA CAIPlayer::CAIPlayer
func _init(p_slot: int = -1, p_bomber: GOBomber = null, p_grid: TileGrid = null, p_level: int = 2) -> void:
	slot = p_slot
	bomber = p_bomber
	collider = AIBasicCollider.new(p_grid)
	grid_man = null
	ability = AIBattleAbility.new(p_level)
	brain = AIGoalThink.new(self)
	threat_cells = {}
	fire_end_ticks = {}
	explode_ticks = {}
	current_tick = 0
	grid_tick = GRID_TICK_OFFSET
	field_items = []
	enemies = []
	allies = []
	stalker_cells = []
	desired_dir = -1
	want_place_bomb = false
	want_use_item = false
	bomb_power = 1
	can_place_bomb = true
	cur_speed = bomber.base_speed if bomber != null else 5
	max_speed = bomber.speed_cap if bomber != null else 9
	cur_power = 1
	max_power = 7
	bomb_limit = 1
	max_bombs_cap = 6
	active_bombs = 0
	elapsed_match_ticks = 0
	pickup_disabled = false
	rng_state = 7919 + maxi(p_slot, 0) * 97


func set_grid_man(p_grid_man: GridMan) -> void:
	grid_man = p_grid_man
	if brain != null:
		brain._rebuild_evaluators()


func sync_bomber_stats(
	p_cur_speed: int,
	p_max_speed: int,
	p_cur_power: int,
	p_max_power: int,
	p_bomb_limit: int,
	p_max_bombs_cap: int,
	p_active_bombs: int,
	p_elapsed_ticks: int
) -> void:
	cur_speed = maxi(p_cur_speed, 1)
	max_speed = maxi(p_max_speed, cur_speed)
	cur_power = maxi(p_cur_power, 1)
	max_power = maxi(p_max_power, cur_power)
	bomb_limit = maxi(p_bomb_limit, 1)
	max_bombs_cap = maxi(p_max_bombs_cap, bomb_limit)
	active_bombs = maxi(p_active_bombs, 0)
	elapsed_match_ticks = maxi(p_elapsed_ticks, 0)


func next_raw_rand() -> int:
	rng_state = (rng_state * 1103515245 + 12345) & 0x7FFFFFFF
	return rng_state


func next_rand(modulus: int) -> int:
	if modulus <= 1:
		return 0
	return next_raw_rand() % modulus


func handle_event(event_id: int, param: Variant = null) -> bool:
	if brain == null:
		return false
	return brain.handle_message(event_id, param)


func handle_event_c(event_id: int, param: Variant = null) -> bool:
	if brain == null:
		return false
	return brain.handle_message_c(event_id, param)


func get_cell() -> Vector2i:
	if bomber == null:
		return Vector2i(-1, -1)
	return bomber.get_grid_cell()


func get_ticks_per_tile() -> int:
	var spd: int = maxi(bomber.get_effective_speed(false) if bomber != null else 5, 1)
	return maxi(int(ceil(float(TileGrid.TILE_SIZE) / float(spd))), 1)


func update_perception(
	p_grid: TileGrid,
	bombs: Array[GOBomb],
	blasts: Array[Dictionary],
	p_items: Array[Dictionary],
	all_bombers: Array[GOBomber],
	p_bomb_power: int = 1,
	p_can_place_bomb: bool = true,
	p_cur_tick: int = -1,
	p_bomb_fuses: Array = [],
	p_grid_tick: int = -1,
	p_cached_danger_map: Dictionary = {}
) -> void:
	if p_cur_tick >= 0:
		current_tick = p_cur_tick
	else:
		current_tick += 1
	grid_tick = p_grid_tick if p_grid_tick >= 0 else (maxi(current_tick, 0) + GRID_TICK_OFFSET)
	collider.tile_grid = p_grid
	collider.update_bombs(bombs)
	var dmap: Dictionary = (
		p_cached_danger_map
		if not p_cached_danger_map.is_empty()
		else AIBattleUtil.build_danger_map(bombs, blasts, p_grid, current_tick, p_bomb_fuses)
	)
	threat_cells = dmap.get("threatened", {}) as Dictionary
	fire_end_ticks = dmap.get("fire_end_tick", {}) as Dictionary
	explode_ticks = dmap.get("explode_tick", {}) as Dictionary
	field_items = p_items
	bomb_power = maxi(p_bomb_power, 1)
	cur_power = bomb_power
	can_place_bomb = p_can_place_bomb
	if bomber != null:
		cur_speed = maxi(bomber.base_speed, 1)
		max_speed = maxi(bomber.speed_cap, cur_speed)

	enemies.clear()
	allies.clear()
	for other: GOBomber in all_bombers:
		if other == null or other == bomber or other.is_dead:
			continue
		if bomber != null and bomber.team_color != GameplayEnums.ETeamColor.TEAM_NONE and other.team_color == bomber.team_color:
			allies.append(other)
		else:
			enemies.append(other)


# @orig_method: 0x0079267E CAIPlayer::Update
func update_ai() -> void:
	desired_dir = -1
	want_place_bomb = false
	want_use_item = false
	want_use_shield = false
	if bomber == null or bomber.is_dead:
		return
	if bomber.is_trapped:
		# sub_790D50 (ca.exe.c:748195): use Needle when ability 4 & (enemy within 3 tiles OR trap timer low).
		if ability == null or (ability.has_ability(4) and ability.can_use_needle):
			var my_cell: Vector2i = get_cell()
			var enemy_near: bool = false
			for en: GOBomber in enemies:
				if en != null and not en.is_dead and AIBattleUtil.manhattan_dist(my_cell, en.get_grid_cell()) <= 3:
					enemy_near = true
					break
			var timer_low: bool = (trapped_remaining_ticks >= 0 and trapped_remaining_ticks <= 30)
			want_use_item = enemy_near or timer_low
		return
	# sub_790CB5 (ca.exe.c:748154): when not trapped, request Shield if ability 4 and in danger.
	if ability != null and ability.has_ability(4) and is_bomber_in_danger():
		want_use_shield = true
	brain.process()
	var cur_goal: int = brain.last_chosen_goal_type if brain != null else 0
	if cur_goal != _last_reaction_goal_type:
		_last_reaction_goal_type = cur_goal
		if cur_goal != AIGoal.GOAL_ESCAPE and cur_goal != AIGoal.GOAL_MOVE_ASIDE and ability != null:
			var delay_ticks: int = ability.reaction_delay_ticks
			if smart_mode:
				const SMART_REACTION_DELAY: Array[int] = [3, 2, 1, 0, 0]
				delay_ticks = SMART_REACTION_DELAY[clampi(smart_tier - 1, 0, 4)]
			var apply_penalty_abilities: bool = (not smart_mode) or smart_tier < 3
			if apply_penalty_abilities and grid_man != null:
				var cur_cell: Vector2i = get_cell()
				var surr: Dictionary = grid_man.count_surrounding_danger(cur_cell, grid_tick)
				var danger_cnt: int = int(surr.get("danger_count", 0))
				if ability.has_ability(7):
					var ab7: Vector3i = ability.get_ability(7)
					if danger_cnt >= ab7.y and ab7.z > 0:
						delay_ticks = maxi(delay_ticks, clampi(int(ab7.z / 30), 1, 20))
				if ability.has_ability(8):
					var ab8: Vector3i = ability.get_ability(8)
					if danger_cnt >= 2 and ab8.x > 0 and ab8.z > 0 and next_rand(100) < ab8.x:
						delay_ticks = maxi(delay_ticks, clampi(int(ab8.z / 30), 1, 20))
			reaction_cooldown = delay_ticks
	if reaction_cooldown > 0:
		reaction_cooldown -= 1
		if cur_goal != AIGoal.GOAL_ESCAPE:
			desired_dir = -1
			want_place_bomb = false
	if desired_dir >= 0 and would_move_enter_danger(desired_dir):
		# Matches C++ sub_790E77 (ca.exe.c:748289): `*a2 &= 0xFFFFFFF0` (STOP).
		desired_dir = -1


func is_cell_threatened(cell: Vector2i) -> bool:
	return threat_cells.has(cell)


func is_cell_in_active_fire(cell: Vector2i, at_tick: int = -1) -> bool:
	var t: int = current_tick if at_tick < 0 else at_tick
	return int(fire_end_ticks.get(cell, -1)) > t


func is_cell_safe_to_traverse(cell: Vector2i, enter_tick: int, clear_tick: int, safety_margin: int = 8) -> bool:
	if is_cell_in_active_fire(cell, enter_tick):
		return false
	if explode_ticks.has(cell) and int(explode_ticks[cell]) <= clear_tick + safety_margin:
		return false
	return true


# @orig_method: 0x00798E02 CGridMan::IsRectInDanger
func is_rect_threatened(rect: Rect2i, at_tick: int = -1, min_area: int = -1, fire_only: bool = false) -> bool:
	var t: int = current_tick if at_tick < 0 else at_tick
	var req_area: int = min_area
	if req_area < 0:
		req_area = int((GOBomber.AI_FLAME_OVERLAP_NUM * rect.size.x * rect.size.y) / GOBomber.AI_FLAME_OVERLAP_DEN)
	var x0: int = clampi(int(floor(float(rect.position.x) / float(TileGrid.TILE_SIZE))), 0, 64)
	var x1: int = clampi(int(floor(float(rect.position.x + rect.size.x - 1) / float(TileGrid.TILE_SIZE))), 0, 64)
	var y0: int = clampi(int(floor(float(rect.position.y) / float(TileGrid.TILE_SIZE))), 0, 64)
	var y1: int = clampi(int(floor(float(rect.position.y + rect.size.y - 1) / float(TileGrid.TILE_SIZE))), 0, 64)
	var danger_area: int = 0
	for r in range(y0, y1 + 1):
		for c in range(x0, x1 + 1):
			var cell := Vector2i(c, r)
			var is_fire: bool = is_cell_in_active_fire(cell, t)
			var in_danger: bool = is_fire if fire_only else (is_fire or threat_cells.has(cell))
			if not in_danger:
				continue
			var tile_r := Rect2i(c * TileGrid.TILE_SIZE, r * TileGrid.TILE_SIZE, TileGrid.TILE_SIZE, TileGrid.TILE_SIZE)
			var inter: Rect2i = rect.intersection(tile_r)
			if inter.size.x > 0 and inter.size.y > 0:
				danger_area += inter.size.x * inter.size.y
	return danger_area >= req_area


func is_bomber_in_danger(at_tick: int = -1) -> bool:
	if bomber == null:
		return false
	var hb: Rect2i = bomber.get_flame_hitbox()
	var req_area: int = int((GOBomber.AI_FLAME_OVERLAP_NUM * hb.size.x * hb.size.y) / GOBomber.AI_FLAME_OVERLAP_DEN)
	return is_rect_threatened(hb, at_tick, req_area, false)


# @orig_method: 0x0078FC94 CAIGoalThink::DangerMove / 0x0078B6AD CAIGoalEscape::DangerMove
func would_move_enter_danger(dir: int) -> bool:
	if bomber == null or dir < 0 or dir > 3:
		return false
	# C++ sub_78FC94 early exits (0x78FCAD..0x78FD4E): ability 6 (sub_79AABD: enemy within ab6.x/ab6.y + timeout) & IsManyBombs (ability 5).
	var skip_suicide_bypass: bool = smart_mode and smart_tier >= 3
	if not skip_suicide_bypass and ability != null and grid_man != null:
		if ability.has_ability(6):
			var ab6: Vector3i = ability.get_ability(6)
			if ab6.z >= 0 and (1000 * ab6.z) <= (30 * maxi(current_tick, 0)):
				var my_cell: Vector2i = get_cell()
				var enemy_close: bool = false
				for en: GOBomber in enemies:
					if en == null or en.is_dead:
						continue
					var e_cell: Vector2i = en.get_grid_cell()
					var d: int = AIBattleUtil.manhattan_dist(my_cell, e_cell)
					if (ab6.x >= 0 and d <= ab6.x) or (ab6.y >= 0 and d <= ab6.y):
						# sub_796401 -> sub_79573E & sub_79AA0D -> sub_79A866: verify BFS reachability within radius.
						var path: Array[Vector2i] = find_path_bfs(e_cell, false, 64)
						if not path.is_empty():
							var steps: int = path.size() - 1
							if (ab6.x >= 0 and steps <= ab6.x) or (ab6.y >= 0 and steps < ab6.y):
								enemy_close = true
								break
				if enemy_close:
					return false
		if ability.has_ability(5) and ability.is_many_bombs(maxi(current_tick, 0), grid_man.active_bombs.size()):
			return false
	var cur_rect: Rect2i = bomber.get_flame_hitbox()
	var req_area: int = int((GOBomber.AI_FLAME_OVERLAP_NUM * cur_rect.size.x * cur_rect.size.y) / GOBomber.AI_FLAME_OVERLAP_DEN)
	var spd: int = maxi(bomber.get_effective_speed(false), 1)
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
	var next_rect := Rect2i(cur_rect.position.x + delta.x * spd, cur_rect.position.y + delta.y * spd, cur_rect.size.x, cur_rect.size.y)
	if collider.tile_grid != null:
		var max_x: int = collider.tile_grid.cols * TileGrid.TILE_SIZE - cur_rect.size.x
		var max_y: int = collider.tile_grid.rows * TileGrid.TILE_SIZE - cur_rect.size.y
		next_rect.position.x = clampi(next_rect.position.x, 0, maxi(max_x, 0))
		next_rect.position.y = clampi(next_rect.position.y, 0, maxi(max_y, 0))
	# Not currently in danger: forbid stepping into any threatened cell / active flame.
	if not is_rect_threatened(cur_rect, current_tick, req_area, false):
		return is_rect_threatened(next_rect, current_tick + 1, req_area, false)
	# Currently in danger (escaping): forbid walking from a non-flame spot straight into an active flame.
	if not is_rect_threatened(cur_rect, current_tick, req_area, true):
		return is_rect_threatened(next_rect, current_tick + 1, req_area, true)
	return false


func find_path_bfs(target: Vector2i, avoid_threat: bool = true, max_nodes: int = 64) -> Array[Vector2i]:
	var start: Vector2i = get_cell()
	if start == target:
		return [start]
	if collider.tile_grid == null or not collider.tile_grid.is_in_bounds(start.x, start.y):
		return []

	var queue: Array[Vector2i] = [start]
	var parent: Dictionary = {start: start}
	var dists: Dictionary = {start: 0}
	var visited_count: int = 0
	var tpt: int = get_ticks_per_tile()

	while not queue.is_empty() and visited_count < max_nodes:
		var cur: Vector2i = queue.pop_front()
		visited_count += 1
		if cur == target:
			return _reconstruct_path(parent, start, target)
		var cur_d: int = int(dists[cur])
		for d in range(4):
			var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
			var nxt := Vector2i(cur.x + delta.x, cur.y + delta.y)
			if parent.has(nxt):
				continue
			if not collider.is_walkable(nxt.x, nxt.y, start):
				continue
			if avoid_threat and threat_cells.has(nxt) and nxt != start:
				continue
			if not avoid_threat and nxt != start:
				var enter_t: int = current_tick + cur_d * tpt + 1
				var clear_t: int = current_tick + (cur_d + 2) * tpt
				if not is_cell_safe_to_traverse(nxt, enter_t, clear_t, 6):
					continue
			parent[nxt] = cur
			dists[nxt] = cur_d + 1
			queue.append(nxt)
	return []


func find_nearest_safe_cell_timed(
	start: Vector2i,
	extra_bomb_cell: Vector2i = Vector2i(-1, -1),
	max_nodes: int = 80,
	extra_fuse_ticks: int = 90
) -> Dictionary:
	if collider.tile_grid == null or not collider.tile_grid.is_in_bounds(start.x, start.y):
		return {"cell": Vector2i(-1, -1), "steps": 999999}

	var tpt: int = get_ticks_per_tile()
	var eff_extra_det: int = current_tick + maxi(extra_fuse_ticks, 1)
	if extra_bomb_cell.x >= 0:
		for c_ex in AIBattleUtil._collect_bomb_blast_cells(extra_bomb_cell, bomb_power, collider.tile_grid):
			if explode_ticks.has(c_ex):
				eff_extra_det = mini(eff_extra_det, int(explode_ticks[c_ex]))

	for strict_pass in [true, false]:
		var queue: Array[Vector2i] = [start]
		var dists: Dictionary = {start: 0}
		var visited_count: int = 0
		var best_cell := Vector2i(-1, -1)
		var best_steps: int = 999999

		while not queue.is_empty() and visited_count < max_nodes:
			var cur: Vector2i = queue.pop_front()
			visited_count += 1
			var cur_d: int = int(dists[cur])
			if cur_d > best_steps:
				break
			var extra_hit: bool = (
				extra_bomb_cell.x >= 0
				and AIBattleUtil.is_in_blast_line(cur, extra_bomb_cell, bomb_power, collider.tile_grid)
			)
			var enter_cur: int = current_tick + cur_d * tpt
			if not threat_cells.has(cur) and not extra_hit and not is_cell_in_active_fire(cur, enter_cur):
				best_cell = cur
				best_steps = cur_d
				break
			for d in range(4):
				var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
				var nxt := Vector2i(cur.x + delta.x, cur.y + delta.y)
				if dists.has(nxt):
					continue
				if nxt == extra_bomb_cell:
					continue
				if not collider.is_walkable(nxt.x, nxt.y, start):
					continue
				var enter_t: int = current_tick + cur_d * tpt + 1
				if is_cell_in_active_fire(nxt, enter_t):
					continue
				if strict_pass:
					var clear_t: int = current_tick + (cur_d + 2) * tpt
					if explode_ticks.has(nxt) and int(explode_ticks[nxt]) <= clear_t + 8:
						continue
					if extra_bomb_cell.x >= 0 and AIBattleUtil.is_in_blast_line(nxt, extra_bomb_cell, bomb_power, collider.tile_grid):
						if eff_extra_det <= clear_t + 8:
							continue
				dists[nxt] = cur_d + 1
				queue.append(nxt)
		if best_cell.x >= 0:
			return {"cell": best_cell, "steps": best_steps}
	return {"cell": Vector2i(-1, -1), "steps": 999999}


func find_nearest_safe_cell_from(start: Vector2i, extra_bomb_cell: Vector2i = Vector2i(-1, -1), max_nodes: int = 80) -> Vector2i:
	return find_nearest_safe_cell_timed(start, extra_bomb_cell, max_nodes)["cell"] as Vector2i


func find_nearest_safe_cell(extra_bomb_cell: Vector2i = Vector2i(-1, -1), max_nodes: int = 80) -> Vector2i:
	return find_nearest_safe_cell_from(get_cell(), extra_bomb_cell, max_nodes)


func can_escape_from_bomb_here() -> bool:
	var here: Vector2i = get_cell()
	var eff_fuse: int = MatchController.DEFAULT_FUSE_TICKS
	if collider.tile_grid != null:
		for c_ex in AIBattleUtil._collect_bomb_blast_cells(here, bomb_power, collider.tile_grid):
			if explode_ticks.has(c_ex):
				eff_fuse = mini(eff_fuse, maxi(int(explode_ticks[c_ex]) - current_tick, 0))
	if eff_fuse <= 16:
		return false
	var res: Dictionary = find_nearest_safe_cell_timed(here, here, 48, eff_fuse)
	var dest: Vector2i = res["cell"] as Vector2i
	if dest.x < 0:
		return false
	var travel_ticks: int = int(res["steps"]) * get_ticks_per_tile() + 10
	return travel_ticks < eff_fuse


func find_nearest_enemy() -> GOBomber:
	var here: Vector2i = get_cell()
	var best: GOBomber = null
	var best_d: int = 999999
	for e: GOBomber in enemies:
		if e == null or e.is_dead:
			continue
		var d: int = AIBattleUtil.manhattan_dist(here, e.get_grid_cell())
		if d < best_d:
			best_d = d
			best = e
	return best


func find_trapped_ally() -> GOBomber:
	var here: Vector2i = get_cell()
	var best: GOBomber = null
	var best_d: int = 999999
	for a: GOBomber in allies:
		if a == null or a.is_dead or not a.is_trapped:
			continue
		var d: int = AIBattleUtil.manhattan_dist(here, a.get_grid_cell())
		if d < best_d:
			best_d = d
			best = a
	return best


func find_nearest_safe_item() -> Vector2i:
	var here: Vector2i = get_cell()
	var best := Vector2i(-1, -1)
	var best_d: int = 999999
	for it: Dictionary in field_items:
		var cell := Vector2i(int(it.get("col", -1)), int(it.get("row", -1)))
		if cell.x < 0 or threat_cells.has(cell):
			continue
		var d: int = AIBattleUtil.manhattan_dist(here, cell)
		if d < best_d:
			best_d = d
			best = cell
	return best


func find_nearest_box_spot(max_nodes: int = 64) -> Vector2i:
	var start: Vector2i = get_cell()
	if collider.tile_grid == null or not collider.tile_grid.is_in_bounds(start.x, start.y):
		return Vector2i(-1, -1)

	var queue: Array[Vector2i] = [start]
	var visited: Dictionary = {start: true}
	var count: int = 0
	while not queue.is_empty() and count < max_nodes:
		var cur: Vector2i = queue.pop_front()
		count += 1
		if not threat_cells.has(cur) and collider.has_adjacent_box(cur):
			if find_nearest_safe_cell_from(cur, cur, 32).x >= 0:
				return cur
		for d in range(4):
			var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
			var nxt := Vector2i(cur.x + delta.x, cur.y + delta.y)
			if visited.has(nxt):
				continue
			if not collider.is_walkable(nxt.x, nxt.y, start) or threat_cells.has(nxt):
				continue
			visited[nxt] = true
			queue.append(nxt)
	return Vector2i(-1, -1)


static func _reconstruct_path(parent: Dictionary, start: Vector2i, goal: Vector2i) -> Array[Vector2i]:
	var rev: Array[Vector2i] = []
	var cur: Vector2i = goal
	while cur != start:
		rev.append(cur)
		cur = parent[cur]
	rev.append(start)
	rev.reverse()
	return rev
