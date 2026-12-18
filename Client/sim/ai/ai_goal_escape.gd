# @orig_class: CAIGoalEscape
# @status: done
class_name AIGoalEscape
extends AIGoalComposite


# @orig_method: 0x0078B5C3 CAIGoalEscape::CAIGoalEscape
func _init(p_owner: AIPlayer = null) -> void:
	super._init(p_owner, GOAL_ESCAPE)


func activate() -> void:
	super.activate()
	remove_all_subgoals()
	if owner_player == null:
		status = STATUS_FAILED
		return
	var safe_cell: Vector2i = owner_player.find_nearest_safe_cell(Vector2i(-1, -1), 80)
	if safe_cell.x < 0:
		status = STATUS_FAILED
		return
	target_cell = safe_cell
	if safe_cell == owner_player.get_cell() and not owner_player.is_bomber_in_danger():
		status = STATUS_COMPLETED
		return
	add_subgoal(AIGoalMove.new(owner_player, safe_cell, false))


# @orig_method: 0x0078B642 CAIGoalEscape::Process
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	if not owner_player.is_bomber_in_danger():
		status = STATUS_COMPLETED
		return status
	if target_cell.x < 0 or owner_player.is_cell_threatened(target_cell) or subgoals.is_empty():
		var new_safe: Vector2i = owner_player.find_nearest_safe_cell(Vector2i(-1, -1), 80)
		if new_safe.x < 0:
			status = STATUS_FAILED
			return status
		target_cell = new_safe
		remove_all_subgoals()
		add_subgoal(AIGoalMove.new(owner_player, new_safe, false))
	status = process_subgoals()
	if (status == STATUS_COMPLETED or status == STATUS_FAILED) and owner_player.is_bomber_in_danger():
		var retry_safe: Vector2i = owner_player.find_nearest_safe_cell(Vector2i(-1, -1), 80)
		if retry_safe.x >= 0:
			target_cell = retry_safe
			remove_all_subgoals()
			add_subgoal(AIGoalMove.new(owner_player, retry_safe, false))
			status = STATUS_ACTIVE
		else:
			status = STATUS_INACTIVE
	return status
