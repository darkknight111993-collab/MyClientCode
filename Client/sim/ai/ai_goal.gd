# @orig_class: CAIGoal
# @status: done
class_name AIGoal
extends RefCounted

const STATUS_INACTIVE: int = 0
const STATUS_ACTIVE: int = 1
const STATUS_COMPLETED: int = 2
const STATUS_FAILED: int = 3

const GOAL_NONE: int = 0
const GOAL_THINK: int = 1
const GOAL_ESCAPE: int = 2
const GOAL_FIGHT: int = 3
const GOAL_BLOCK_BREAK: int = 4
const GOAL_GET_ITEM: int = 5
const GOAL_MOVE: int = 6
const GOAL_MOVE_ASIDE: int = 7
const GOAL_MOVE_ONE_DIR: int = 8
const GOAL_PUSH_BLOCK: int = 9
const GOAL_SAVE: int = 10
const GOAL_AVOID_STALKER: int = 11
const GOAL_PROVOCATION: int = 12
const GOAL_STUPID: int = 13
const GOAL_WAIT: int = 14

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


# @orig_method: 0x00788914 CAIGoal::Activate
func activate() -> void:
	status = STATUS_ACTIVE


func process() -> int:
	activate_if_inactive()
	return status


func terminate() -> void:
	pass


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


func is_completed() -> bool:
	return status == STATUS_COMPLETED


func is_failed() -> bool:
	return status == STATUS_FAILED


func get_goal_type() -> int:
	return goal_type
