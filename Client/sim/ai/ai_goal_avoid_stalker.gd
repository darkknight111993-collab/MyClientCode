# @orig_class: CAIGoalAvoidStalker
# @status: done
class_name AIGoalAvoidStalker
extends AIGoalComposite

var flee_ticks: int = 0


# @orig_method: 0x0078AC5C CAIGoalAvoidStalker::CAIGoalAvoidStalker
func _init(p_owner: AIPlayer = null) -> void:
	super._init(p_owner, GOAL_AVOID_STALKER)
	flee_ticks = 0


func activate() -> void:
	super.activate()
	remove_all_subgoals()
	flee_ticks = 0
	if owner_player == null or owner_player.stalker_cells.is_empty():
		status = STATUS_FAILED
		return
	var cur: Vector2i = owner_player.get_cell()
	var best_cell := Vector2i(-1, -1)
	var best_dist: int = -1
	for d in range(4):
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		var nc: int = cur.x + delta.x
		var nr: int = cur.y + delta.y
		var cand := Vector2i(nc, nr)
		if not owner_player.collider.is_walkable(nc, nr, cur):
			continue
		if owner_player.is_cell_threatened(cand):
			continue
		var min_s_dist: int = _min_dist_to_stalkers(cand)
		if min_s_dist > best_dist:
			best_dist = min_s_dist
			best_cell = cand
	if best_cell.x < 0:
		status = STATUS_FAILED
		return
	target_cell = best_cell
	add_subgoal(AIGoalMove.new(owner_player, best_cell, true))


# @orig_method: 0x0078B0B9 CAIGoalAvoidStalker::Process
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	flee_ticks += 1
	if _min_dist_to_stalkers(owner_player.get_cell()) >= 4 or flee_ticks > 20:
		status = STATUS_COMPLETED
		return status
	status = process_subgoals()
	return status


func _min_dist_to_stalkers(cell: Vector2i) -> int:
	var best: int = 999999
	for sc: Vector2i in owner_player.stalker_cells:
		var d: int = AIBattleUtil.manhattan_dist(cell, sc)
		if d < best:
			best = d
	return best
