# @orig_class: CAIGoalProvocation
# @status: done
class_name AIGoalProvocation
extends AIGoal

var emote_ticks: int = 15
var emote_id: int = 0


# @orig_method: 0x0078EB5D CAIGoalProvocation::CAIGoalProvocation
func _init(p_owner: AIPlayer = null, p_emote_id: int = 0) -> void:
	super._init(p_owner, GOAL_PROVOCATION)
	emote_id = p_emote_id
	emote_ticks = 15


# @orig_method: 0x0078EB96 CAIGoalProvocation::Process
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	if owner_player.is_cell_threatened(owner_player.get_cell()):
		status = STATUS_FAILED
		return status
	owner_player.desired_dir = -1
	emote_ticks -= 1
	if emote_ticks <= 0:
		status = STATUS_COMPLETED
	return status
