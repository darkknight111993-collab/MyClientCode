# @orig_class: CAIGoalComposite
# @status: done
class_name AIGoalComposite
extends AIGoal

var subgoals: Array[AIGoal] = []
var continue_on_fail: bool = false # this[12] (+0x30)


# @orig_method: 0x00789C68 CAIGoalComposite::CAIGoalComposite
func _init(p_owner: AIPlayer = null, p_type: int = GOAL_NONE) -> void:
	super._init(p_owner, p_type)
	subgoals = []
	continue_on_fail = false


# @orig_method: 0x00789E9E CAIGoalComposite::~CAIGoalComposite
func dispose() -> void:
	remove_all_subgoals()
	super.dispose()


# @orig_method: 0x00789CE3 CAIGoalComposite::ProcessSubgoals
func process_subgoals() -> int:
	while not subgoals.is_empty():
		var front: AIGoal = subgoals[0]
		if front == null:
			subgoals.remove_at(0)
			continue
		if not front.is_completed():
			if not front.is_failed():
				break
			if not continue_on_fail:
				remove_all_subgoals()
				return STATUS_FAILED
		front.terminate()
		subgoals.remove_at(0)

	if subgoals.is_empty():
		return STATUS_COMPLETED

	var front_goal: AIGoal = subgoals[0]
	var sub_status: int = front_goal.process()
	if sub_status == STATUS_COMPLETED and subgoals.size() > 1:
		return STATUS_ACTIVE
	return sub_status


# @orig_method: 0x00789CE3 CAIGoalComposite::ProcessSubgoals (C++ action_state flow)
func process_subgoals_c(action_state: Dictionary, cur_tick: int = 0) -> int:
	while not subgoals.is_empty():
		var front: AIGoal = subgoals[0]
		if front == null:
			subgoals.remove_at(0)
			continue
		if not front.is_completed():
			if not front.is_failed():
				break
			if not continue_on_fail:
				remove_all_subgoals()
				return STATUS_FAILED
		front.terminate()
		subgoals.remove_at(0)

	if subgoals.is_empty():
		return STATUS_COMPLETED

	var front_goal: AIGoal = subgoals[0]
	var sub_status: int = front_goal.process_c(action_state, cur_tick)
	if sub_status == STATUS_COMPLETED and subgoals.size() > 1:
		return STATUS_ACTIVE
	return sub_status


func add_subgoal(g: AIGoal) -> void:
	if g != null:
		subgoals.push_front(g)


func append_subgoal(g: AIGoal) -> void:
	if g != null:
		subgoals.append(g)


# @orig_method: 0x00789CAC CAIGoalComposite::RemoveAllSubgoals
func remove_all_subgoals() -> void:
	for g: AIGoal in subgoals:
		if g != null:
			g.terminate()
	subgoals.clear()


# @orig_method: 0x00789EDE CAIGoalComposite::RemoveSubgoalByType
func remove_subgoal_by_type(p_type: int) -> bool:
	for i: int in range(subgoals.size()):
		var g: AIGoal = subgoals[i]
		if g != null and g.get_goal_type() == p_type:
			g.terminate()
			subgoals.remove_at(i)
			return true
	return false


func get_front_subgoal() -> AIGoal:
	return subgoals[0] if not subgoals.is_empty() else null


func is_front_goal_type(p_type: int) -> bool:
	return not subgoals.is_empty() and subgoals[0].goal_type == p_type


func terminate() -> void:
	remove_all_subgoals()
