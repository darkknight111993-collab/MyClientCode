# @orig_class: CAIGoalMoveOneDir
# @status: done
class_name AIGoalMoveOneDir
extends AIGoal

var move_dir: int = GOBomberBase.DIR_DOWN
var remaining_ticks: int = 8


# @orig_method: 0x0078EA44 CAIGoalMoveOneDir::CAIGoalMoveOneDir
func _init(p_owner: AIPlayer = null, p_dir: int = GOBomberBase.DIR_DOWN, p_ticks: int = 8) -> void:
	super._init(p_owner, GOAL_MOVE_ONE_DIR)
	move_dir = clampi(p_dir, 0, 3)
	remaining_ticks = maxi(p_ticks, 1)


# @orig_method: 0x0078EA7D CAIGoalMoveOneDir::Process
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	owner_player.desired_dir = move_dir
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		status = STATUS_COMPLETED
	return status
