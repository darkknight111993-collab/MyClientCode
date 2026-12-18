# @orig_class: CAIGoalMoveAside
# @status: done
class_name AIGoalMoveAside
extends AIGoal

var aside_dir: int = -1
var step_budget: int = 10


# @orig_method: 0x0078E8E3 CAIGoalMoveAside::CAIGoalMoveAside
func _init(p_owner: AIPlayer = null) -> void:
	super._init(p_owner, GOAL_MOVE_ASIDE)
	aside_dir = -1
	step_budget = 10


func activate() -> void:
	super.activate()
	step_budget = 10
	aside_dir = -1
	if owner_player == null:
		status = STATUS_FAILED
		return
	var cur: Vector2i = owner_player.get_cell()
	var safe_dirs: Array[int] = []
	for d in range(4):
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		var nc: int = cur.x + delta.x
		var nr: int = cur.y + delta.y
		if owner_player.collider.is_walkable(nc, nr, cur) and not owner_player.is_cell_threatened(Vector2i(nc, nr)):
			safe_dirs.append(d)
	if safe_dirs.is_empty():
		status = STATUS_FAILED
		return
	var enemy: GOBomber = owner_player.find_nearest_enemy()
	if enemy != null and not enemy.is_dead and safe_dirs.size() > 1:
		var ecell: Vector2i = enemy.get_grid_cell()
		var best_d: int = safe_dirs[0]
		var best_dist: int = 999999
		for d: int in safe_dirs:
			var ncell: Vector2i = cur + GOBomb.BOMB_DIR_DELTAS[d]
			var md: int = AIBattleUtil.manhattan_dist(ncell, ecell)
			if md < best_dist:
				best_dist = md
				best_d = d
		aside_dir = best_d
		return
	aside_dir = safe_dirs[owner_player.next_rand(safe_dirs.size())]


# @orig_method: 0x0078E993 CAIGoalMoveAside::Process
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	owner_player.desired_dir = aside_dir
	step_budget -= 1
	if step_budget <= 0:
		status = STATUS_COMPLETED
	return status
