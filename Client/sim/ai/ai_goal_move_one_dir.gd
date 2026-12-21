# @orig_class: CAIGoalMoveOneDir
# @status: done
class_name AIGoalMoveOneDir
extends AIGoalComposite

var move_dir: int = GOBomberBase.DIR_DOWN # this[13]
var remaining_ticks: int = 8 # shortcut: legacy shim, remove after tasks 022..024


# @orig_method: 0x0078EA44 CAIGoalMoveOneDir::CAIGoalMoveOneDir
func _init(p_owner: AIPlayer = null, p_dir: int = GOBomberBase.DIR_DOWN, p_ticks: int = 8) -> void:
	super._init(p_owner, GOAL_MOVE_ONE_DIR)
	move_dir = clampi(p_dir, 0, 3)
	remaining_ticks = maxi(p_ticks, 1)


# @orig_method: 0x0078EA7D CAIGoalMoveOneDir::~CAIGoalMoveOneDir
func dispose() -> void:
	super.dispose()


# shortcut: legacy shim, remove after tasks 022..024
func process() -> int:
	activate_if_inactive()
	if status != STATUS_ACTIVE or owner_player == null:
		return status
	owner_player.desired_dir = move_dir
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		status = STATUS_COMPLETED
	return status


# @orig_method: 0x0078EAA9 CAIGoalMoveOneDir::Process
func process_c(action_state: Dictionary, _cur_tick: int = 0) -> int:
	activate_if_inactive()
	action_state["mask"] = int(action_state.get("mask", 0)) | ((move_dir + 1) | IAIAbleObject.ACTION_FLAG_LOCK)
	return status
