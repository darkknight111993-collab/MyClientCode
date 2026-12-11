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
	for d in range(4):
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		var nc: int = cur.x + delta.x
		var nr: int = cur.y + delta.y
		if owner_player.collider.is_walkable(nc, nr, cur) and not owner_player.is_cell_threatened(Vector2i(nc, nr)):
			aside_dir = d
			return
	status = STATUS_FAILED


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
