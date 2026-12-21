# @orig_class: CAIGoal
# @status: done
class_name AIGoal
extends RefCounted

# Verified by sub_7889D2 (==2), sub_7889DC (==3), sub_789CE3, sub_78B43B, sub_78EBF3, sub_79176A
const STATUS_INACTIVE: int = 0
const STATUS_ACTIVE: int = 1
const STATUS_FAILED: int = 2
const STATUS_COMPLETED: int = 3

# Verified across all 15 constructors (ID 15 absent in ca_unpacked.exe)
const GOAL_NONE: int = 0
const GOAL_THINK: int = 1
const GOAL_FIGHT: int = 2
const GOAL_GET_ITEM: int = 3
const GOAL_BLOCK_BREAK: int = 4
const GOAL_ESCAPE: int = 5
const GOAL_SAVE: int = 6
const GOAL_MOVE_ASIDE: int = 7
const GOAL_PUSH_BLOCK: int = 8
const GOAL_STUPID: int = 9
const GOAL_AVOID_STALKER: int = 10
const GOAL_MOVE_ONE_DIR: int = 11
const GOAL_MOVE: int = 12
const GOAL_WAIT: int = 13
const GOAL_BOMB: int = 14
const GOAL_PROVOCATION: int = 16

var _owner_player_ref: WeakRef = null
var owner_player: AIPlayer:
	get:
		if _owner_player_ref == null:
			return null
		return _owner_player_ref.get_ref() as AIPlayer
	set(v):
		_owner_player_ref = weakref(v) if v != null else null
var goal_type: int = GOAL_NONE
var status: int = STATUS_INACTIVE
var target_cell: Vector2i = Vector2i(-1, -1)


# @orig_method: 0x007888EE CAIGoal::CAIGoal
func _init(p_owner: AIPlayer = null, p_type: int = GOAL_NONE) -> void:
	owner_player = p_owner
	goal_type = p_type
	status = STATUS_INACTIVE
	target_cell = Vector2i(-1, -1)


# @orig_method: 0x00788914 CAIGoal::~CAIGoal
func dispose() -> void:
	pass


# @orig_method: 0x0078891B CAIGoal::Activate
func activate() -> void:
	status = STATUS_ACTIVE


# shortcut: legacy shim, remove after tasks 022..024
func process() -> int:
	activate_if_inactive()
	return status


# @orig_method: 0x0078891B CAIGoal::Process (base hook for C++ action_state flow)
func process_c(_action_state: Dictionary, _cur_tick: int = 0) -> int:
	activate_if_inactive()
	return status


func terminate() -> void:
	pass


func handle_message(_event_id: int, _param: Variant = null) -> bool:
	return false


func reset() -> void:
	status = STATUS_INACTIVE


# @orig_method: 0x00788A3C CAIGoal::ActivateIfInactive
func activate_if_inactive() -> void:
	if status == STATUS_INACTIVE:
		activate()


func reactivate_if_failed() -> void:
	if status == STATUS_FAILED:
		status = STATUS_INACTIVE


func is_active() -> bool:
	return status == STATUS_ACTIVE


func is_inactive() -> bool:
	return status == STATUS_INACTIVE


# @orig_method: 0x007889D2 CAIGoal::IsFailed
func is_failed() -> bool:
	return status == STATUS_FAILED


# @orig_method: 0x007889DC CAIGoal::IsCompleted
func is_completed() -> bool:
	return status == STATUS_COMPLETED


# @orig_method: 0x007889AE CAIGoal::GetGoalType
func get_goal_type() -> int:
	return goal_type
