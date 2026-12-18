# @orig_class: CAIPlayer
# @status: done
class_name AIPlayer
extends RefCounted

var slot: int = -1
var bomber: GOBomber = null
var collider: AIBasicCollider = null
var ability: AIBattleAbility = null
var brain: AIGoalThink = null

var threat_cells: Dictionary = {}
var field_items: Array[Dictionary] = []
var enemies: Array[GOBomber] = []
var allies: Array[GOBomber] = []
var stalker_cells: Array[Vector2i] = []

var desired_dir: int = -1
var want_place_bomb: bool = false
var want_use_item: bool = false
var bomb_power: int = 1
var can_place_bomb: bool = true
var rng_state: int = 7919
var reaction_cooldown: int = 0
var _last_reaction_goal_type: int = 0


# @orig_method: 0x007923CA CAIPlayer::CAIPlayer
func _init(p_slot: int = -1, p_bomber: GOBomber = null, p_grid: TileGrid = null, p_level: int = 2) -> void:
	slot = p_slot
	bomber = p_bomber
	collider = AIBasicCollider.new(p_grid)
	ability = AIBattleAbility.new(p_level)
	brain = AIGoalThink.new(self)
	threat_cells = {}
	field_items = []
	enemies = []
	allies = []
	stalker_cells = []
	desired_dir = -1
	want_place_bomb = false
	want_use_item = false
	bomb_power = 1
	can_place_bomb = true
	rng_state = 7919 + maxi(p_slot, 0) * 97


func next_rand(modulus: int) -> int:
	if modulus <= 1:
		return 0
	rng_state = (rng_state * 1103515245 + 12345) & 0x7FFFFFFF
	return rng_state % modulus


func get_cell() -> Vector2i:
	if bomber == null:
		return Vector2i(-1, -1)
	return bomber.get_grid_cell()


func update_perception(
	p_grid: TileGrid,
	bombs: Array[GOBomb],
	blasts: Array[Dictionary],
	p_items: Array[Dictionary],
	all_bombers: Array[GOBomber],
	p_bomb_power: int = 1,
	p_can_place_bomb: bool = true
) -> void:
	collider.tile_grid = p_grid
	collider.update_bombs(bombs)
	threat_cells = AIBattleUtil.build_threat_set(bombs, blasts, p_grid)
	field_items = p_items
	bomb_power = maxi(p_bomb_power, 1)
	can_place_bomb = p_can_place_bomb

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
	if bomber == null or bomber.is_dead:
		return
	if bomber.is_trapped:
		want_use_item = ability == null or ability.can_use_needle
		return
	brain.process()
	var cur_goal: int = brain.last_chosen_goal_type if brain != null else 0
	if cur_goal != _last_reaction_goal_type:
		_last_reaction_goal_type = cur_goal
		if cur_goal != AIGoal.GOAL_ESCAPE and cur_goal != AIGoal.GOAL_MOVE_ASIDE and ability != null:
			reaction_cooldown = ability.reaction_delay_ticks
	if reaction_cooldown > 0:
		reaction_cooldown -= 1
		if cur_goal != AIGoal.GOAL_ESCAPE:
			desired_dir = -1
			want_place_bomb = false


func is_cell_threatened(cell: Vector2i) -> bool:
	return threat_cells.has(cell)


func find_path_bfs(target: Vector2i, avoid_threat: bool = true, max_nodes: int = 64) -> Array[Vector2i]:
	var start: Vector2i = get_cell()
	if start == target:
		return [start]
	if collider.tile_grid == null or not collider.tile_grid.is_in_bounds(start.x, start.y):
		return []

	var queue: Array[Vector2i] = [start]
	var parent: Dictionary = {start: start}
	var visited_count: int = 0

	while not queue.is_empty() and visited_count < max_nodes:
		var cur: Vector2i = queue.pop_front()
		visited_count += 1
		if cur == target:
			return _reconstruct_path(parent, start, target)
		for d in range(4):
			var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
			var nxt := Vector2i(cur.x + delta.x, cur.y + delta.y)
			if parent.has(nxt):
				continue
			if not collider.is_walkable(nxt.x, nxt.y, start):
				continue
			if avoid_threat and threat_cells.has(nxt) and nxt != start:
				continue
			parent[nxt] = cur
			queue.append(nxt)
	return []


func find_nearest_safe_cell_from(start: Vector2i, extra_bomb_cell: Vector2i = Vector2i(-1, -1), max_nodes: int = 80) -> Vector2i:
	if collider.tile_grid == null or not collider.tile_grid.is_in_bounds(start.x, start.y):
		return Vector2i(-1, -1)

	var queue: Array[Vector2i] = [start]
	var visited: Dictionary = {start: true}
	var visited_count: int = 0

	while not queue.is_empty() and visited_count < max_nodes:
		var cur: Vector2i = queue.pop_front()
		visited_count += 1
		var extra_hit: bool = (
			extra_bomb_cell.x >= 0
			and AIBattleUtil.is_in_blast_line(cur, extra_bomb_cell, bomb_power, collider.tile_grid)
		)
		if not threat_cells.has(cur) and not extra_hit:
			return cur
		for d in range(4):
			var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
			var nxt := Vector2i(cur.x + delta.x, cur.y + delta.y)
			if visited.has(nxt):
				continue
			if nxt == extra_bomb_cell:
				continue
			if not collider.is_walkable(nxt.x, nxt.y, start):
				continue
			visited[nxt] = true
			queue.append(nxt)
	return Vector2i(-1, -1)


func find_nearest_safe_cell(extra_bomb_cell: Vector2i = Vector2i(-1, -1), max_nodes: int = 80) -> Vector2i:
	return find_nearest_safe_cell_from(get_cell(), extra_bomb_cell, max_nodes)


func can_escape_from_bomb_here() -> bool:
	var here: Vector2i = get_cell()
	return find_nearest_safe_cell_from(here, here, 48).x >= 0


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
