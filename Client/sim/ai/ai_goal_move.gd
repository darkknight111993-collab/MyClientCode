# @orig_class: CAIGoalMove
# @status: done
class_name AIGoalMove
extends AIGoal

var path_cells: Array[Vector2i] = []
var avoid_threat: bool = true
var stall_ticks: int = 0
var last_cell: Vector2i = Vector2i(-1, -1)
var last_px_pos: Vector2i = Vector2i(-99999, -99999)
var arrive_ticks: int = 0


# @orig_method: 0x0078E6CD CAIGoalMove::CAIGoalMove
func _init(p_owner: AIPlayer = null, p_target: Vector2i = Vector2i(-1, -1), p_avoid_threat: bool = true) -> void:
	super._init(p_owner, GOAL_MOVE)
	target_cell = p_target
	avoid_threat = p_avoid_threat
	path_cells = []
	stall_ticks = 0
	last_cell = Vector2i(-1, -1)
	last_px_pos = Vector2i(-99999, -99999)
	arrive_ticks = 0


func activate() -> void:
	super.activate()
	stall_ticks = 0
	arrive_ticks = 0
	last_cell = owner_player.get_cell() if owner_player != null else Vector2i(-1, -1)
	if owner_player != null and owner_player.bomber != null:
		last_px_pos = Vector2i(owner_player.bomber.pos_x, owner_player.bomber.pos_y)
	else:
		last_px_pos = Vector2i(-99999, -99999)
	if owner_player != null and target_cell.x >= 0:
		path_cells = owner_player.find_path_bfs(target_cell, avoid_threat)
		if path_cells.is_empty():
			status = STATUS_FAILED
	else:
		status = STATUS_FAILED


func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status

	var cur: Vector2i = owner_player.get_cell()
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(cur.x, cur.y)
	var b: GOBomber = owner_player.bomber
	if cur == target_cell:
		if b != null:
			var dx_arr: int = anchor.x - b.pos_x
			var dy_arr: int = anchor.y - b.pos_y
			var fast_escape: bool = (not avoid_threat and owner_player.smart_mode and owner_player.smart_tier >= 3)
			var tol: int = 6 if fast_escape else (2 if (not avoid_threat and owner_player.is_bomber_in_danger()) else (4 if not avoid_threat else 8))
			var max_arr_ticks: int = 4 if fast_escape else (24 if not avoid_threat else 8)
			if (absi(dx_arr) > tol or absi(dy_arr) > tol) and arrive_ticks < max_arr_ticks:
				arrive_ticks += 1
				if absi(dx_arr) >= absi(dy_arr) and absi(dx_arr) > tol:
					owner_player.desired_dir = GOBomberBase.DIR_RIGHT if dx_arr > 0 else GOBomberBase.DIR_LEFT
				elif absi(dy_arr) > tol:
					owner_player.desired_dir = GOBomberBase.DIR_DOWN if dy_arr > 0 else GOBomberBase.DIR_UP
				return status
		status = STATUS_COMPLETED
		return status

	var cur_px := Vector2i(b.pos_x, b.pos_y) if b != null else cur
	if cur == last_cell and cur_px == last_px_pos:
		stall_ticks += 1
		if stall_ticks > 16:
			status = STATUS_FAILED
			return status
	elif cur == last_cell:
		stall_ticks += 1
		if stall_ticks > 36:
			status = STATUS_FAILED
			return status
	else:
		last_cell = cur
		stall_ticks = 0
	last_px_pos = cur_px

	while path_cells.size() > 1 and path_cells[0] == cur:
		path_cells.remove_at(0)
	if path_cells.is_empty():
		path_cells = owner_player.find_path_bfs(target_cell, avoid_threat)
		if path_cells.size() < 2:
			status = STATUS_FAILED
			return status

	var next_cell: Vector2i = path_cells[0] if path_cells[0] != cur else (path_cells[1] if path_cells.size() > 1 else target_cell)
	if avoid_threat and owner_player.is_cell_threatened(next_cell):
		status = STATUS_FAILED
		return status
	var next_dir: int = AIBattleUtil.direction_between(cur, next_cell)
	if b != null and next_dir >= 0:
		var cand_dir: int = next_dir
		if next_dir == GOBomberBase.DIR_LEFT or next_dir == GOBomberBase.DIR_RIGHT:
			var dy: int = anchor.y - b.pos_y
			if absi(dy) > 4:
				cand_dir = GOBomberBase.DIR_DOWN if dy > 0 else GOBomberBase.DIR_UP
		elif next_dir == GOBomberBase.DIR_UP or next_dir == GOBomberBase.DIR_DOWN:
			var dx: int = anchor.x - b.pos_x
			if absi(dx) > 4:
				cand_dir = GOBomberBase.DIR_RIGHT if dx > 0 else GOBomberBase.DIR_LEFT
		# Never let tile-centering nudge an escaping bomber toward a threatened cell / bomb.
		if cand_dir != next_dir:
			var dvec: Vector2i = GOBomb.BOMB_DIR_DELTAS[cand_dir]
			if avoid_threat or not owner_player.is_cell_threatened(cur + dvec):
				next_dir = cand_dir
	if avoid_threat and next_dir >= 0 and owner_player.would_move_enter_danger(next_dir):
		status = STATUS_FAILED
		return status
	owner_player.desired_dir = next_dir
	return status
