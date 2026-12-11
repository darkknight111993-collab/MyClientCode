# @orig_class: CAIGoalStupid
# @status: done
class_name AIGoalStupid
extends AIGoal

var wander_dir: int = -1
var wander_ticks: int = 10


# @orig_method: 0x0078F17E CAIGoalStupid::CAIGoalStupid
func _init(p_owner: AIPlayer = null) -> void:
	super._init(p_owner, GOAL_STUPID)
	wander_dir = -1
	wander_ticks = 10


func activate() -> void:
	super.activate()
	wander_ticks = 10
	wander_dir = owner_player.next_rand(4) if owner_player != null else 0


# @orig_method: 0x0078F22E CAIGoalStupid::Process
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	if owner_player.is_cell_threatened(owner_player.get_cell()):
		status = STATUS_FAILED
		return status
	owner_player.desired_dir = wander_dir
	wander_ticks -= 1
	if wander_ticks <= 0:
		status = STATUS_COMPLETED
	return status
