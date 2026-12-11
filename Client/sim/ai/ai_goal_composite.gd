# @orig_class: CAIGoalComposite
# @status: done
class_name AIGoalComposite
extends AIGoal

var subgoals: Array[AIGoal] = []


# @orig_method: 0x00789C68 CAIGoalComposite::CAIGoalComposite
func _init(p_owner: AIPlayer = null, p_type: int = GOAL_NONE) -> void:
	super._init(p_owner, p_type)
	subgoals = []


# @orig_method: 0x00789E9E CAIGoalComposite::ProcessSubgoals
func process_subgoals() -> int:
	while not subgoals.is_empty():
		var front: AIGoal = subgoals[0]
		if front == null or front.is_completed() or front.is_failed():
			if front != null:
				front.terminate()
			subgoals.remove_at(0)
		else:
			break

	if subgoals.is_empty():
		return STATUS_COMPLETED

	var front_goal: AIGoal = subgoals[0]
	var sub_status: int = front_goal.process()
	if sub_status == STATUS_COMPLETED and subgoals.size() > 1:
		return STATUS_ACTIVE
	return sub_status


func add_subgoal(g: AIGoal) -> void:
	if g != null:
		subgoals.push_front(g)


func append_subgoal(g: AIGoal) -> void:
	if g != null:
		subgoals.append(g)


func remove_all_subgoals() -> void:
	for g: AIGoal in subgoals:
		if g != null:
			g.terminate()
	subgoals.clear()


func get_front_subgoal() -> AIGoal:
	return subgoals[0] if not subgoals.is_empty() else null


func is_front_goal_type(p_type: int) -> bool:
	return not subgoals.is_empty() and subgoals[0].goal_type == p_type


func terminate() -> void:
	remove_all_subgoals()
