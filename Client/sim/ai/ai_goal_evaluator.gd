# @orig_class: CAIGoalEvaluator
# @status: done
class_name AIGoalEvaluator
extends RefCounted

# shortcut: legacy shim, remove after task 024
var character_bias: float = 1.0

# C++ fields (CAIGoalEvaluator)
var goal_id: int = AIGoal.GOAL_NONE
var grid_man: GridMan = null
var ability: AIBattleAbility = null
var cached_path: Array[Vector2i] = []


# @orig_method: 0x0078CBD1 CAIGoalEvaluator::CAIGoalEvaluator
func _init(p_bias: float = 1.0, p_goal_id: int = AIGoal.GOAL_NONE) -> void:
	character_bias = maxf(p_bias, 0.0)
	goal_id = p_goal_id
	grid_man = null
	ability = null
	cached_path = []


func init_c(p_grid: GridMan, p_ability: AIBattleAbility, p_goal_id: int = goal_id) -> void:
	grid_man = p_grid
	ability = p_ability
	goal_id = p_goal_id


# @orig_method: 0x0078CC22 CAIGoalEvaluator::~CAIGoalEvaluator
func dispose() -> void:
	clear_cached_path()
	grid_man = null
	ability = null


func get_goal_id() -> int:
	return goal_id


func get_cached_path() -> Array[Vector2i]:
	return cached_path


func clear_cached_path() -> void:
	cached_path.clear()


# @orig_method: 0x0078D448 CAIGoalEvaluator::CopyCachedPath
func copy_cached_path() -> Array[Vector2i]:
	return cached_path.duplicate()


# @orig_method: 0x0078BB75 CAIGoalUtil::RandRange
static func rand_range_c(min_val: int, max_val: int, raw_rand: int) -> int:
	if min_val < max_val:
		return min_val + (raw_rand % (max_val - min_val))
	return min_val


# @orig_method: 0x0078883B CAIGoalUtil::RemainingBombSlots
static func remaining_bomb_slots(bomb_limit: int, active_bombs: int) -> int:
	return bomb_limit - active_bombs


func calculate_desirability_c(_ctx: Dictionary) -> int:
	return 0


# shortcut: legacy shim, remove after task 024
func calculate_desirability(_player: AIPlayer) -> float:
	return 0.0


# shortcut: legacy shim, remove after task 024
func set_goal(_player: AIPlayer) -> void:
	pass
