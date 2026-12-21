# @orig_class: CAIGoalProvocation
# @status: done
class_name AIGoalProvocation
extends AIGoal

var emote_ticks: int = 15 # shortcut: legacy shim, remove after tasks 022..024
var emote_id: int = 0 # shortcut: legacy shim, remove after tasks 022..024
var duration_ticks: int = 26 # this[6]
var start_tick: int = 0 # this[7]


# @orig_method: 0x0078EB5D CAIGoalProvocation::CAIGoalProvocation
func _init(p_owner: AIPlayer = null, p_emote_id: int = 0, p_duration_ticks: int = 26) -> void:
	super._init(p_owner, GOAL_PROVOCATION)
	emote_id = p_emote_id
	emote_ticks = 15
	duration_ticks = p_duration_ticks
	start_tick = 0


# @orig_method: 0x0078EB96 CAIGoalProvocation::~CAIGoalProvocation
func dispose() -> void:
	super.dispose()


# @orig_method: 0x0078EBD9 CAIGoalProvocation::Activate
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
	emote_ticks -= 1
	if emote_ticks <= 0:
		status = STATUS_COMPLETED
	return status


# @orig_method: 0x0078EBF3 CAIGoalProvocation::Process
func process_c(action_state: Dictionary, cur_tick: int = 0) -> int:
	if status == STATUS_INACTIVE:
		activate_at(cur_tick)
	if cur_tick > start_tick + duration_ticks:
		status = STATUS_COMPLETED
	else:
		# Exact C++ semantics (mov [eax], 1000h): assign, do not OR
		action_state["mask"] = IAIAbleObject.ACTION_FLAG_VTABLE_16
	return status
