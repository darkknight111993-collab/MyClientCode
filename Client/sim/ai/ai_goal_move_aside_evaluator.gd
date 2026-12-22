# @orig_class: CAIGoalMoveAsideEvaluator
# @status: done
class_name AIGoalMoveAsideEvaluator
extends AIGoalEvaluator


# @orig_method: 0x0078CDF7 CAIGoalMoveAsideEvaluator::CAIGoalMoveAsideEvaluator
func _init(p_bias: float = 0.35) -> void:
	super._init(p_bias, AIGoal.GOAL_MOVE_ASIDE)


# @orig_method: 0x0078CE25 CAIGoalMoveAsideEvaluator::~CAIGoalMoveAsideEvaluator
func dispose() -> void:
	super.dispose()


# @orig_method: 0x0078CE49 CAIGoalMoveAsideEvaluator::CalculateDesirability
func calculate_desirability_c(ctx: Dictionary) -> int:
	clear_cached_path()
	var path_in: Array = ctx.get("path", []) as Array
	var has_path: bool = bool(ctx.get("has_path", not path_in.is_empty()))
	if not has_path:
		return 0
	for pv in path_in:
		cached_path.append(pv as Vector2i)
	var raw_rand: int = int(ctx.get("raw_rand", 0))
	var ab: AIBattleAbility = ctx.get("ability", ability) as AIBattleAbility
	if ab != null and ab.has_ability(1):
		return rand_range_c(5, 30, raw_rand)
	return rand_range_c(5, 15, raw_rand)


# shortcut: legacy shim, remove after task 024
func calculate_desirability(player: AIPlayer) -> float:
	if player == null:
		return 0.0
	var cur: Vector2i = player.get_cell()
	var open_safe: int = 0
	for d in range(4):
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		var nc: int = cur.x + delta.x
		var nr: int = cur.y + delta.y
		if player.collider.is_walkable(nc, nr, cur) and not player.is_cell_threatened(Vector2i(nc, nr)):
			open_safe += 1
	if open_safe == 0:
		return 0.0
	return clampf(0.18 * character_bias, 0.0, 0.45)


# shortcut: legacy shim, remove after task 024
func set_goal(player: AIPlayer) -> void:
	if player != null and player.brain != null:
		player.brain.add_goal_if_not_present(AIGoalMoveAside.new(player))
