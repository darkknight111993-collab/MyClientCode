# @orig_class: CAIGoalFightEvaluator
# @status: done
class_name AIGoalFightEvaluator
extends AIGoalEvaluator


# @orig_method: 0x0078CD2B CAIGoalFightEvaluator::CAIGoalFightEvaluator
func _init(p_bias: float = 1.0) -> void:
	super._init(p_bias, AIGoal.GOAL_FIGHT)


# @orig_method: 0x0078CD59 CAIGoalFightEvaluator::~CAIGoalFightEvaluator
func dispose() -> void:
	super.dispose()


# @orig_method: 0x0078CD7D CAIGoalFightEvaluator::CalculateDesirability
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
	var raw_rand: int = int(ctx.get("raw_rand", 0))
	var ab: AIBattleAbility = ctx.get("ability", ability) as AIBattleAbility
	if ab != null and ab.has_ability(0):
		return rand_range_c(25, 45, raw_rand)
	return rand_range_c(35, 55, raw_rand)


# shortcut: legacy shim, remove after task 024
func calculate_desirability(player: AIPlayer) -> float:
	if player == null:
		return 0.0
	var enemy: GOBomber = player.find_nearest_enemy()
	if enemy == null or enemy.is_dead:
		return 0.0
	var cur: Vector2i = player.get_cell()
	var ecell: Vector2i = enemy.get_grid_cell()
	var dist: int = AIBattleUtil.manhattan_dist(cur, ecell)
	if enemy.is_trapped and dist <= 6:
		return clampf(0.95 * character_bias, 0.0, 1.0)
	if dist <= 3 and player.can_place_bomb:
		return clampf(0.85 * character_bias, 0.0, 1.0)
	var path: Array[Vector2i] = player.find_path_bfs(ecell, true, 160)
	if path.is_empty():
		return 0.0
	var base: float = clampf(0.75 / float(1 + maxi(dist - 1, 0)), 0.1, 0.8)
	return clampf(base * character_bias, 0.0, 1.0)


# shortcut: legacy shim, remove after task 024
func set_goal(player: AIPlayer) -> void:
	if player != null and player.brain != null:
		player.brain.add_goal_if_not_present(AIGoalFight.new(player))
