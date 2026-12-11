# @orig_class: CAIGoalSave
# @status: done
class_name AIGoalSave
extends AIGoalComposite

var ally_target: GOBomber = null


# @orig_method: 0x0078EE20 CAIGoalSave::CAIGoalSave
func _init(p_owner: AIPlayer = null) -> void:
	super._init(p_owner, GOAL_SAVE)
	ally_target = null


func activate() -> void:
	super.activate()
	remove_all_subgoals()
	if owner_player == null:
		status = STATUS_FAILED
		return
	ally_target = owner_player.find_trapped_ally()
	if ally_target == null or ally_target.is_dead or not ally_target.is_trapped:
		status = STATUS_FAILED
		return
	target_cell = ally_target.get_grid_cell()
	if target_cell == owner_player.get_cell():
		status = STATUS_COMPLETED
		return
	add_subgoal(AIGoalMove.new(owner_player, target_cell, true))


# @orig_method: 0x0078EE59 CAIGoalSave::Process
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	if owner_player.is_cell_threatened(owner_player.get_cell()):
		status = STATUS_FAILED
		return status
	if ally_target == null or ally_target.is_dead or not ally_target.is_trapped:
		status = STATUS_COMPLETED
		return status
	status = process_subgoals()
	return status
