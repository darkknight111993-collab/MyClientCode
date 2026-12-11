# @orig_class: CAIGoalMove
# @status: done
class_name AIGoalMove
extends AIGoal

var path_cells: Array[Vector2i] = []
var avoid_threat: bool = true
var stall_ticks: int = 0
var last_cell: Vector2i = Vector2i(-1, -1)


# @orig_method: 0x0078E6CD CAIGoalMove::CAIGoalMove
func _init(p_owner: AIPlayer = null, p_target: Vector2i = Vector2i(-1, -1), p_avoid_threat: bool = true) -> void:
	super._init(p_owner, GOAL_MOVE)
	target_cell = p_target
	avoid_threat = p_avoid_threat
	path_cells = []
	stall_ticks = 0
	last_cell = Vector2i(-1, -1)


func activate() -> void:
	super.activate()
	stall_ticks = 0
	last_cell = owner_player.get_cell() if owner_player != null else Vector2i(-1, -1)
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
	if cur == target_cell:
		status = STATUS_COMPLETED
		return status

	if cur == last_cell:
		stall_ticks += 1
		if stall_ticks > 16:
			status = STATUS_FAILED
			return status
	else:
		last_cell = cur
		stall_ticks = 0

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
	owner_player.desired_dir = AIBattleUtil.direction_between(cur, next_cell)
	return status
