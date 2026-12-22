# @orig_class: CAIGoalGetItemEvaluator
# @status: done
class_name AIGoalGetItemEvaluator
extends AIGoalEvaluator

const BLACKLIST_ITEM_IDS: Array[int] = [7, 8, 11]


# @orig_method: 0x0078D45B CAIGoalGetItemEvaluator::CAIGoalGetItemEvaluator
func _init(p_bias: float = 0.95) -> void:
	super._init(p_bias, AIGoal.GOAL_GET_ITEM)


# @orig_method: 0x0078D1D8 CAIGoalGetItemEvaluator::~CAIGoalGetItemEvaluator
func dispose() -> void:
	super.dispose()


# @orig_method: 0x0078BBB2 CAIGoalGetItemEvaluator::ItemPriorityCmp
static func item_priority_cmp(a_id: int, a_w: int, b_id: int, b_w: int) -> bool:
	if a_w == b_w:
		return a_id > b_id
	return a_w > b_w


# @orig_method: 0x0078D51A CAIGoalGetItemEvaluator::BuildItemPriorityList
static func build_item_priority_list(
	cur_speed: int,
	max_speed: int,
	cur_power: int,
	max_power: int,
	bomb_limit: int,
	max_bombs: int
) -> Array[int]:
	var spd_def: int = max_speed - cur_speed
	var pwr_def: int = max_power - cur_power
	var bmb_def: int = max_bombs - bomb_limit
	var candidates: Array[Dictionary] = [
		{"id": 112, "w": spd_def + 1},
		{"id": 2, "w": spd_def},
		{"id": 5, "w": pwr_def + 1},
		{"id": 1, "w": pwr_def},
		{"id": 0, "w": bmb_def},
		{"id": 117, "w": 10},
		{"id": 123, "w": 10},
	]
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return AIGoalGetItemEvaluator.item_priority_cmp(int(a["id"]), int(a["w"]), int(b["id"]), int(b["w"]))
	)
	var out: Array[int] = [10]
	for cand: Dictionary in candidates:
		if int(cand["w"]) > 0:
			out.append(int(cand["id"]))
	return out


func _set_cached_path_from(item: Dictionary) -> void:
	clear_cached_path()
	var path_in: Array = item.get("path", []) as Array
	for pv in path_in:
		cached_path.append(pv as Vector2i)


# @orig_method: 0x0078D754 CAIGoalGetItemEvaluator::CalculateDesirability
func calculate_desirability_c(ctx: Dictionary) -> int:
	clear_cached_path()
	if bool(ctx.get("pickup_disabled", false)):
		return 0
	var items: Array = ctx.get("items", []) as Array
	if items.is_empty():
		return 0
	var ab: AIBattleAbility = ctx.get("ability", ability) as AIBattleAbility
	var raw_rand: int = int(ctx.get("raw_rand", 0))
	var allowed: Array = ctx.get("allowed_item_ids", []) as Array
	var prio: Array[int] = build_item_priority_list(
		int(ctx.get("cur_speed", 0)),
		int(ctx.get("max_speed", 0)),
		int(ctx.get("cur_power", 0)),
		int(ctx.get("max_power", 0)),
		int(ctx.get("bomb_limit", 0)),
		int(ctx.get("max_bombs", 0))
	)
	if (ab == null or not ab.has_ability(2)) and not prio.is_empty():
		for pid: int in prio:
			if not allowed.is_empty() and not allowed.has(pid):
				continue
			for item_v in items:
				var item: Dictionary = item_v as Dictionary
				if int(item.get("item_id", -1)) == pid:
					_set_cached_path_from(item)
					return rand_range_c(30, 50, raw_rand)
	for item_v in items:
		var item: Dictionary = item_v as Dictionary
		var iid: int = int(item.get("item_id", -1))
		if not allowed.is_empty() and not allowed.has(iid):
			continue
		if BLACKLIST_ITEM_IDS.has(iid):
			continue
		_set_cached_path_from(item)
		return rand_range_c(20, 40, raw_rand)
	return 0


# shortcut: legacy shim, remove after task 024
func calculate_desirability(player: AIPlayer) -> float:
	if player == null:
		return 0.0
	var item_cell: Vector2i = player.find_nearest_safe_item()
	if item_cell.x < 0:
		return 0.0
	var path: Array[Vector2i] = player.find_path_bfs(item_cell, true, 48)
	if path.is_empty():
		return 0.0
	var dist: int = maxi(path.size() - 1, 0)
	var base: float = 0.92 / float(1 + dist)
	if dist <= 2:
		base = 0.9
	return clampf(base * character_bias, 0.0, 1.0)


# shortcut: legacy shim, remove after task 024
func set_goal(player: AIPlayer) -> void:
	if player != null and player.brain != null:
		player.brain.add_goal_if_not_present(AIGoalGetItem.new(player))
