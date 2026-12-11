# @orig_class: CAIGoalWait
# @status: done
class_name AIGoalWait
extends AIGoal

var wait_ticks: int = 12


# @orig_method: 0x007916D4 CAIGoalWait::CAIGoalWait
func _init(p_owner: AIPlayer = null, p_ticks: int = 12) -> void:
	super._init(p_owner, GOAL_WAIT)
	wait_ticks = maxi(p_ticks, 1)


# @orig_method: 0x0079170D CAIGoalWait::Process
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	if owner_player.is_cell_threatened(owner_player.get_cell()):
		status = STATUS_FAILED
		return status
	owner_player.desired_dir = -1
	wait_ticks -= 1
	if wait_ticks <= 0:
		status = STATUS_COMPLETED
	return status
