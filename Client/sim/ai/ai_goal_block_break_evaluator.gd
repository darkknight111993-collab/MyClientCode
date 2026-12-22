# @orig_class: CAIGoalBlockBreakEvaluator
# @status: done
class_name AIGoalBlockBreakEvaluator
extends AIGoalEvaluator


# @orig_method: 0x0078CC67 CAIGoalBlockBreakEvaluator::CAIGoalBlockBreakEvaluator
func _init(p_bias: float = 0.8) -> void:
	super._init(p_bias, AIGoal.GOAL_BLOCK_BREAK)


# @orig_method: 0x0078CC95 CAIGoalBlockBreakEvaluator::~CAIGoalBlockBreakEvaluator
func dispose() -> void:
	super.dispose()


# @orig_method: 0x0078CCB9 CAIGoalBlockBreakEvaluator::CalculateDesirability
func calculate_desirability_c(ctx: Dictionary) -> int:
	var bomb_limit: int = int(ctx.get("bomb_limit", 0))
	var active_bombs: int = int(ctx.get("active_bombs", 0))
	if active_bombs == bomb_limit:
		clear_cached_path()
		return 0
	clear_cached_path()
	var path_in: Array = ctx.get("path", []) as Array
	var has_path: bool = bool(ctx.get("has_path", not path_in.is_empty()))
	if not has_path:
		return 0
	for pv in path_in:
		cached_path.append(pv as Vector2i)
	var path_size: int = int(ctx.get("path_size", cached_path.size()))
	var raw_rand: int = int(ctx.get("raw_rand", 0))
	if path_size <= 5:
		return rand_range_c(20, 40, raw_rand)
	return rand_range_c(10, 30, raw_rand)


# shortcut: legacy shim, remove after task 024
func calculate_desirability(player: AIPlayer) -> float:
	if player == null or not player.can_place_bomb:
		return 0.0
	var spot: Vector2i = player.find_nearest_box_spot(48)
	if spot.x < 0:
		return 0.0
	var dist: int = AIBattleUtil.manhattan_dist(player.get_cell(), spot)
	var base: float = 0.65 / float(1 + dist)
	if dist == 0:
		base = 0.72
	return clampf(base * character_bias, 0.0, 1.0)


# shortcut: legacy shim, remove after task 024
func set_goal(player: AIPlayer) -> void:
	if player != null and player.brain != null:
		player.brain.add_goal_if_not_present(AIGoalBlockBreak.new(player))
