# @orig_class: CAIGoalPushBlockEvaluator
# @status: done
class_name AIGoalPushBlockEvaluator
extends AIGoalEvaluator


# @orig_method: 0x0078CE86 CAIGoalPushBlockEvaluator::CAIGoalPushBlockEvaluator
func _init(p_bias: float = 0.45) -> void:
	super._init(p_bias, AIGoal.GOAL_PUSH_BLOCK)


# @orig_method: 0x0078CEB4 CAIGoalPushBlockEvaluator::~CAIGoalPushBlockEvaluator
func dispose() -> void:
	super.dispose()


# @orig_method: 0x0078CED8 CAIGoalPushBlockEvaluator::CalculateDesirability
func calculate_desirability_c(ctx: Dictionary) -> int:
	clear_cached_path()
	var path_in: Array = ctx.get("path", []) as Array
	var has_path: bool = bool(ctx.get("has_path", not path_in.is_empty()))
	if not has_path:
		return 0
	for pv in path_in:
		cached_path.append(pv as Vector2i)
	var raw_rand: int = int(ctx.get("raw_rand", 0))
	return rand_range_c(1, 10, raw_rand)


# shortcut: legacy shim, remove after task 024
func calculate_desirability(player: AIPlayer) -> float:
	if player == null or player.collider.tile_grid == null:
		return 0.0
	var cur: Vector2i = player.get_cell()
	for d in range(4):
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		var box_c: int = cur.x + delta.x
		var box_r: int = cur.y + delta.y
		var beyond_c: int = box_c + delta.x
		var beyond_r: int = box_r + delta.y
		if player.collider.is_box_movable_at(box_c, box_r) and player.collider.is_walkable(beyond_c, beyond_r, cur):
			return clampf(0.52 * character_bias, 0.0, 1.0)
	return 0.0


# shortcut: legacy shim, remove after task 024
func set_goal(player: AIPlayer) -> void:
	if player != null and player.brain != null:
		player.brain.add_goal_if_not_present(AIGoalPushBlock.new(player))
