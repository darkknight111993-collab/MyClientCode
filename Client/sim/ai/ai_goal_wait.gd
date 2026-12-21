# @orig_class: CAIGoalWait
# @status: done
class_name AIGoalWait
extends AIGoal

var wait_ticks: int = 12 # shortcut: legacy shim, remove after tasks 022..024
var duration_ticks: int = 12 # this[6]
var start_tick: int = 0 # this[7]


# @orig_method: 0x007916D4 CAIGoalWait::CAIGoalWait
func _init(p_owner: AIPlayer = null, p_ticks: int = 12) -> void:
	super._init(p_owner, GOAL_WAIT)
	wait_ticks = maxi(p_ticks, 1)
	duration_ticks = p_ticks
	start_tick = 0


# @orig_method: 0x0079170D CAIGoalWait::~CAIGoalWait
func dispose() -> void:
	super.dispose()


# @orig_method: 0x00791750 CAIGoalWait::Activate
func activate_at(cur_tick: int) -> void:
	start_tick = cur_tick
	status = STATUS_ACTIVE


# shortcut: legacy shim, remove after tasks 022..024
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	if owner_player.is_bomber_in_danger():
		status = STATUS_FAILED
		return status
	owner_player.desired_dir = -1
	wait_ticks -= 1
	if wait_ticks <= 0:
		status = STATUS_COMPLETED
	return status


# @orig_method: 0x0079176A CAIGoalWait::Process
func process_c(_action_state: Dictionary, cur_tick: int = 0) -> int:
	if status == STATUS_INACTIVE:
		activate_at(cur_tick)
	if cur_tick > start_tick + duration_ticks:
		status = STATUS_COMPLETED
	return status
