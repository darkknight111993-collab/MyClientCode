# @orig_class: CAIGoalThink
# @c_ref: sub_791166, sub_7901E4, sub_790E77, sub_790C15, sub_7903CB, sub_790A19, sub_78F322, sub_78F3D1, sub_790829
# @status: in_progress
class_name AIGoalThink
extends AIGoalComposite

# Legacy GDScript event IDs (kept for ai_battle_component.gd / existing tests).
const EVENT_BOMB_PLACED: int = 0
const EVENT_PLAYER_TRAPPED: int = 1
const EVENT_ITEM_SPAWNED: int = 2
const EVENT_BOX_DESTROYED: int = 3
const EVENT_MANY_BOMBS: int = 4
const EVENT_STALKER_ALERT: int = 5
const EVENT_ALL_HUMANS_DEAD: int = 6
const EVENT_FORCE_ESCAPE: int = 7
const EVENT_PROVOCATION: int = 8

# Authentic C++ sub_790C15 (0x00790C15) event IDs (switch 1..8).
const CPP_EVENT_DANGER: int = 1             # sub_78F854 OnEventDanger
const CPP_EVENT_SAVE_ALLY: int = 2          # sub_78F322 (ability 10)
const CPP_EVENT_BOMBER_DEAD_END: int = 3    # sub_790733 OnEventBomberDeadEnd
const CPP_EVENT_MANY_BOMBS: int = 4         # sub_7907AF (ability 5)
const CPP_EVENT_PROVOCATION: int = 5        # sub_78F3D1 (ability 12)
const CPP_EVENT_ALL_HUMANS_DEAD: int = 6    # sub_790829 (reset + 7 handicap tuples)
const CPP_EVENT_AVOID_STALKER: int = 7      # sub_790932
const CPP_EVENT_MOVE_ASIDE: int = 8         # sub_7909AC

# dword_E54644 @ 0x00E54644 used by sub_96EF69 / sub_96EFBA
const RANK_TABLE_E54644: Array[int] = [3, 10, 52, 109, 163, 226, 43]

var evaluators: Array[AIGoalEvaluator] = []
var arbitrate_cooldown: int = 0
var last_chosen_goal_type: int = GOAL_NONE
var last_eval_score: int = 0
var disable_get_item: bool = false
var _save_roll_cooldown: int = 0
var move_aside_count: int = 0         # this[27] (+0x6C)
var move_aside_wait_limit: int = 6    # this[28] (+0x70)
var think_count: int = 0              # this[21] (+0x54)


# @orig_method: 0x0096EF69 / 0x0096EFBA (this[28] = !sub_96EFBA(v29, 1) ? 3 : 6)
static func calc_move_aside_wait_limit(rank_id: int) -> int:
	var r0: int = RANK_TABLE_E54644[rank_id] if rank_id >= 0 and rank_id <= 6 else -1
	var r1: int = RANK_TABLE_E54644[1]
	return 6 if r0 <= r1 else 3


# @orig_method: 0x00791166 CAIGoalThink::CAIGoalThink (dtor is 0x007901E4)
func _init(p_owner: AIPlayer = null, p_disable_get_item: bool = false) -> void:
	super._init(p_owner, GOAL_THINK)
	evaluators = []
	arbitrate_cooldown = 0
	last_chosen_goal_type = GOAL_NONE
	last_eval_score = 0
	disable_get_item = p_disable_get_item
	_save_roll_cooldown = 0
	move_aside_count = 0
	move_aside_wait_limit = 6
	think_count = 0
	_rebuild_evaluators()


func set_disable_get_item(p_disabled: bool) -> void:
	disable_get_item = p_disabled
	_rebuild_evaluators()


# C++ sub_791166 evaluator order: MoveAside, [!v13] Fight, BlockBreak, [a6 != 15] GetItem, PushBlock
func _rebuild_evaluators() -> void:
	evaluators.clear()
	var ab: AIBattleAbility = owner_player.ability if owner_player != null and owner_player.ability != null else AIBattleAbility.new(2)
	var gm: GridMan = owner_player.grid_man if owner_player != null else null
	var aside_ev := AIGoalMoveAsideEvaluator.new(ab.move_aside_bias)
	aside_ev.init_c(gm, ab, GOAL_MOVE_ASIDE)
	evaluators.append(aside_ev)
	var fight_ev := AIGoalFightEvaluator.new(ab.fight_bias)
	fight_ev.init_c(gm, ab, GOAL_FIGHT)
	evaluators.append(fight_ev)
	var break_ev := AIGoalBlockBreakEvaluator.new(ab.block_break_bias)
	break_ev.init_c(gm, ab, GOAL_BLOCK_BREAK)
	evaluators.append(break_ev)
	if not disable_get_item:
		var item_ev := AIGoalGetItemEvaluator.new(ab.item_bias)
		item_ev.init_c(gm, ab, GOAL_GET_ITEM)
		evaluators.append(item_ev)
	var push_ev := AIGoalPushBlockEvaluator.new(ab.push_block_bias)
	push_ev.init_c(gm, ab, GOAL_PUSH_BLOCK)
	evaluators.append(push_ev)


func activate() -> void:
	super.activate()
	arbitrate()


# @orig_method: 0x00790C15 CAIGoalThink::HandleMessage (exact C++ event IDs 1..8, no fabricated cooldowns)
func handle_message_c(event_id: int, param: Variant = null) -> bool:
	if owner_player == null:
		return false
	match event_id:
		CPP_EVENT_DANGER:
			# sub_78F854: remove GOAL_ESCAPE (5), push_front new escape
			remove_subgoal_by_type(GOAL_ESCAPE)
			add_subgoal(AIGoalEscape.new(owner_player))
			last_chosen_goal_type = GOAL_ESCAPE
			return true
		CPP_EVENT_SAVE_ALLY:
			# sub_78F322: check ability 10, rand % 100 < ab10.x (no cooldown)
			var ab: AIBattleAbility = owner_player.ability
			if ab != null and ab.has_ability(10):
				var save_pct: int = ab.get_ability(10).x
				if owner_player.next_rand(100) < save_pct:
					add_subgoal(AIGoalSave.new(owner_player))
					last_chosen_goal_type = GOAL_SAVE
			return true
		CPP_EVENT_BOMBER_DEAD_END:
			# sub_790733: push_front AIGoalMoveAside
			add_subgoal(AIGoalMoveAside.new(owner_player))
			last_chosen_goal_type = GOAL_MOVE_ASIDE
			return true
		CPP_EVENT_MANY_BOMBS:
			# sub_7907AF: ability 5 && !HasGoal(GOAL_STUPID)
			var ab: AIBattleAbility = owner_player.ability
			if ab != null and ab.has_ability(5) and not is_front_goal_type(GOAL_STUPID):
				remove_all_subgoals()
				add_subgoal(AIGoalStupid.new(owner_player))
				last_chosen_goal_type = GOAL_STUPID
			return true
		CPP_EVENT_PROVOCATION:
			# sub_78F3D1: ability 12, !HasGoal(GOAL_PROVOCATION), not in danger, duration = ab12.z / 30
			var ab: AIBattleAbility = owner_player.ability
			if ab != null and ab.has_ability(12) and not is_front_goal_type(GOAL_PROVOCATION) and not owner_player.is_bomber_in_danger():
				var ab12: Vector3i = ab.get_ability(12)
				if owner_player.next_rand(100) < ab12.x:
					var dur_ticks: int = int(ab12.z / 30)
					add_subgoal(AIGoalProvocation.new(owner_player, maxi(dur_ticks, 1)))
					last_chosen_goal_type = GOAL_PROVOCATION
			return true
		CPP_EVENT_ALL_HUMANS_DEAD:
			# sub_790829: reset + 7 handicap tuples + add AIGoalStupid
			if owner_player.ability != null:
				owner_player.ability.apply_all_humans_dead_handicap()
				_rebuild_evaluators()
			add_subgoal(AIGoalStupid.new(owner_player))
			last_chosen_goal_type = GOAL_STUPID
			return true
		CPP_EVENT_AVOID_STALKER:
			# sub_790932: RemoveAllSubgoals + add AIGoalAvoidStalker
			remove_all_subgoals()
			add_subgoal(AIGoalAvoidStalker.new(owner_player))
			last_chosen_goal_type = GOAL_AVOID_STALKER
			return true
		CPP_EVENT_MOVE_ASIDE:
			# sub_7909AC: RemoveAllSubgoals + add AIGoalMoveAside
			remove_all_subgoals()
			add_subgoal(AIGoalMoveAside.new(owner_player))
			last_chosen_goal_type = GOAL_MOVE_ASIDE
			return true
		_:
			return false


# shortcut: legacy event shim kept for ai_battle_component.gd and existing tests
func handle_message(event_id: int, param: Variant = null) -> bool:
	if owner_player == null:
		return false
	match event_id:
		EVENT_BOMB_PLACED:
			arbitrate_cooldown = 0
			if owner_player.is_bomber_in_danger() and not is_front_goal_type(GOAL_ESCAPE):
				remove_all_subgoals()
				add_subgoal(AIGoalEscape.new(owner_player))
				last_chosen_goal_type = GOAL_ESCAPE
			return true
		EVENT_PLAYER_TRAPPED:
			_save_roll_cooldown = 0
			return true
		EVENT_ITEM_SPAWNED, EVENT_BOX_DESTROYED:
			arbitrate_cooldown = mini(arbitrate_cooldown, 2)
			return true
		EVENT_MANY_BOMBS:
			if not is_front_goal_type(GOAL_ESCAPE) and not is_front_goal_type(GOAL_STUPID):
				remove_all_subgoals()
				add_subgoal(AIGoalStupid.new(owner_player))
				last_chosen_goal_type = GOAL_STUPID
				arbitrate_cooldown = 6
			return true
		EVENT_STALKER_ALERT:
			if not is_front_goal_type(GOAL_ESCAPE) and not is_front_goal_type(GOAL_AVOID_STALKER):
				remove_all_subgoals()
				add_subgoal(AIGoalAvoidStalker.new(owner_player))
				last_chosen_goal_type = GOAL_AVOID_STALKER
				arbitrate_cooldown = 4
			return true
		EVENT_ALL_HUMANS_DEAD:
			if owner_player.ability != null:
				owner_player.ability.apply_all_humans_dead_handicap()
				_rebuild_evaluators()
			if not is_front_goal_type(GOAL_ESCAPE):
				remove_all_subgoals()
				add_subgoal(AIGoalStupid.new(owner_player))
				last_chosen_goal_type = GOAL_STUPID
				arbitrate_cooldown = 8
			return true
		EVENT_FORCE_ESCAPE:
			if not is_front_goal_type(GOAL_ESCAPE):
				remove_all_subgoals()
				add_subgoal(AIGoalEscape.new(owner_player))
				last_chosen_goal_type = GOAL_ESCAPE
			arbitrate_cooldown = 0
			return true
		EVENT_PROVOCATION:
			if not owner_player.is_bomber_in_danger() and not is_front_goal_type(GOAL_PROVOCATION):
				var ticks: int = int(param) if param != null else 26
				remove_all_subgoals()
				add_subgoal(AIGoalProvocation.new(owner_player, maxi(ticks, 1)))
				last_chosen_goal_type = GOAL_PROVOCATION
				if owner_player is AIBattlePlayer:
					(owner_player as AIBattlePlayer).provocation_cooldown = maxi(ticks * 3, 60)
			return true
		_:
			return false


# @orig_method: 0x00790E77 CAIGoalThink::Process (C++ action_state flow)
func process_c(action_state: Dictionary, cur_tick: int = 0) -> int:
	if owner_player == null:
		status = STATUS_FAILED
		return status
	if subgoals.is_empty():
		arbitrate()
		think_count += 1
	var prev_front: AIGoal = get_front_subgoal()
	var sub_status: int = process_subgoals_c(action_state, cur_tick)
	var flags: int = int(action_state.get("flags", 0))
	if (flags & 0x2000) != 0:
		# sub_78F64A: map nibble 1..4 -> 0..3 else -1
		var d_nib: int = flags & 0xF
		action_state["push_dir"] = (d_nib - 1) if (d_nib >= 1 and d_nib <= 4) else -1
		return STATUS_ACTIVE

	# sub_78FC94: clear low nibble if moving from safe cell into imminent danger
	var ab: AIBattleAbility = owner_player.ability
	var d_low: int = flags & 0xF
	if d_low >= 1 and d_low <= 4 and owner_player.grid_man != null:
		var cur: Vector2i = owner_player.get_cell()
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d_low - 1]
		var nxt: Vector2i = cur + delta
		var cur_safe: bool = owner_player.grid_man.is_cell_safe_in_window(cur, cur_tick, cur_tick).get("safe", true)
		var nxt_safe: bool = owner_player.grid_man.is_cell_safe_in_window(nxt, cur_tick + 1, cur_tick + 1).get("safe", true)
		if cur_safe and not nxt_safe:
			flags &= ~0xF
			action_state["flags"] = flags

	# sub_790CB5 / sub_790D50: ability 4 auto Shield / ItemNiddle hooks
	if ab != null and ab.has_ability(4):
		if owner_player.is_bomber_in_danger():
			action_state["try_use_shield"] = true
		if owner_player.bomber != null and owner_player.bomber.is_trapped:
			action_state["try_use_needle"] = true

	# sub_78F3A5: front goal == GOAL_PUSH_BLOCK (8)
	var front: AIGoal = get_front_subgoal()
	if front != null and front.get_goal_type() == GOAL_PUSH_BLOCK:
		action_state["push_block_hook"] = true

	# sub_790A19: Escape (5) FAILED (2) -> queue 6 AIGoalStupid if ability 3 present
	var esc_front: AIGoal = front if front != null else prev_front
	if esc_front != null and esc_front.get_goal_type() == GOAL_ESCAPE and sub_status == STATUS_FAILED and ab != null and ab.has_ability(3):
		remove_all_subgoals()
		for _i: int in range(6):
			add_subgoal(AIGoalStupid.new(owner_player))
		last_chosen_goal_type = GOAL_STUPID
	return STATUS_ACTIVE


# @orig_method: 0x00790E77 CAIGoalThink::Process (legacy shim loop; sub_790A19 queues 6 AIGoalStupid)
func process() -> int:
	activate_if_inactive()
	if owner_player == null:
		status = STATUS_FAILED
		return status

	var cur: Vector2i = owner_player.get_cell()
	var ab: AIBattleAbility = owner_player.ability
	if _save_roll_cooldown > 0:
		_save_roll_cooldown -= 1

	# 1. Highest-priority emergency overrides: escape blast, many-bombs panic (ab 5), save trapped ally (ab 10), avoid stalker, event provocation (ab 12).
	if owner_player.is_bomber_in_danger():
		if not is_front_goal_type(GOAL_ESCAPE):
			remove_all_subgoals()
			add_subgoal(AIGoalEscape.new(owner_player))
			last_chosen_goal_type = GOAL_ESCAPE
		arbitrate_cooldown = 0
	elif _should_trigger_many_bombs(cur, ab):
		handle_message(EVENT_MANY_BOMBS, null)
	elif _should_save_trapped_ally(ab):
		remove_all_subgoals()
		add_subgoal(AIGoalSave.new(owner_player))
		last_chosen_goal_type = GOAL_SAVE
		arbitrate_cooldown = 4
	elif _has_close_stalker(cur) and not is_front_goal_type(GOAL_AVOID_STALKER):
		remove_all_subgoals()
		add_subgoal(AIGoalAvoidStalker.new(owner_player))
		last_chosen_goal_type = GOAL_AVOID_STALKER
		arbitrate_cooldown = 4
	elif _should_trigger_event_provocation(ab):
		var ab12: Vector3i = ab.get_ability(12)
		var prov_ticks: int = maxi(int(ab12.z / 30), 1)
		handle_message(EVENT_PROVOCATION, prov_ticks)
	else:
		if arbitrate_cooldown > 0:
			arbitrate_cooldown -= 1
		if subgoals.is_empty() or arbitrate_cooldown <= 0:
			arbitrate()

	var sub_status: int = process_subgoals()
	var allow_stupid_on_escape_fail: bool = (not owner_player.smart_mode) or owner_player.smart_tier < 3
	if sub_status == STATUS_FAILED and last_chosen_goal_type == GOAL_ESCAPE and ab != null and ab.has_ability(3) and allow_stupid_on_escape_fail:
		# @c_ref: sub_790A19 — ability 3 queues 6 AIGoalStupid when escape fails.
		remove_all_subgoals()
		for _i: int in range(6):
			add_subgoal(AIGoalStupid.new(owner_player))
		last_chosen_goal_type = GOAL_STUPID
		arbitrate_cooldown = 4
		status = STATUS_ACTIVE
	elif sub_status == STATUS_COMPLETED or sub_status == STATUS_FAILED:
		arbitrate_cooldown = 0
		status = STATUS_ACTIVE
	return status


# @orig_method: 0x007903CB CAIGoalThink::AddNextSubgoal
func arbitrate() -> void:
	if owner_player == null:
		return
	var ab: AIBattleAbility = owner_player.ability
	if owner_player.smart_mode:
		const SMART_THINK_INTERVAL: Array[int] = [8, 6, 4, 2, 1]
		arbitrate_cooldown = SMART_THINK_INTERVAL[clampi(owner_player.smart_tier - 1, 0, 4)]
	else:
		arbitrate_cooldown = ab.think_interval_ticks if ab != null else 8

	# Ability 3 / low-tier occasional sub-optimal wander.
	var stupid_pct: int = ab.stupid_chance_pct if ab != null else 0
	if owner_player.smart_mode:
		const SMART_STUPID_PCT: Array[int] = [8, 4, 0, 0, 0]
		stupid_pct = SMART_STUPID_PCT[clampi(owner_player.smart_tier - 1, 0, 4)]
	if ab != null and ab.has_ability(3) and stupid_pct > 0 and owner_player.next_rand(100) < stupid_pct:
		if not is_front_goal_type(GOAL_STUPID):
			remove_all_subgoals()
			add_subgoal(AIGoalStupid.new(owner_player))
			last_chosen_goal_type = GOAL_STUPID
		last_eval_score = 0
		return

	var best_score: int = 0
	var best_eval: AIGoalEvaluator = null
	var cur: Vector2i = owner_player.get_cell()
	var enemy_cells: Array[Vector2i] = []
	for e: GOBomber in owner_player.enemies:
		if e != null and not e.is_dead:
			enemy_cells.append(e.get_grid_cell())

	for ev: AIGoalEvaluator in evaluators:
		if ev == null:
			continue
		var eval_ctx: Dictionary = _build_evaluator_ctx(ev, cur, enemy_cells, ab)
		var score: int = ev.calculate_desirability_c(eval_ctx)
		if score > best_score:
			best_score = score
			best_eval = ev

	last_eval_score = best_score
	if best_eval != null and best_score > 0:
		if best_eval.get_goal_id() == GOAL_MOVE_ASIDE:
			# @c_ref: sub_7903CB case 7 — counter vs this[28] + sub_799565 (has_enough_safe_space > 5)
			if move_aside_count >= move_aside_wait_limit:
				var has_space: bool = (
					owner_player.grid_man != null
					and owner_player.grid_man.has_enough_safe_space(cur, owner_player.grid_tick, 5)
				)
				if has_space:
					move_aside_count = 0
					var wait_ticks: int = maxi(int((owner_player.next_rand(800) + 100) / 30), 1)
					remove_all_subgoals()
					add_subgoal(AIGoalWait.new(owner_player, wait_ticks))
					last_chosen_goal_type = GOAL_WAIT
					return
				move_aside_count += 1
				return
			move_aside_count += 1
		else:
			move_aside_count = 0
		_apply_evaluator_goal(best_eval)
		var front: AIGoal = get_front_subgoal()
		last_chosen_goal_type = front.goal_type if front != null else GOAL_NONE
	else:
		if not is_front_goal_type(GOAL_WAIT):
			remove_all_subgoals()
			add_subgoal(AIGoalWait.new(owner_player, 8))
			last_chosen_goal_type = GOAL_WAIT


func _build_evaluator_ctx(ev: AIGoalEvaluator, cur: Vector2i, enemy_cells: Array[Vector2i], ab: AIBattleAbility) -> Dictionary:
	var raw_r: int = owner_player.next_raw_rand()
	var eff_limit: int = maxi(owner_player.bomb_limit, 1)
	var eff_active: int = owner_player.active_bombs
	if not owner_player.can_place_bomb:
		eff_active = eff_limit
	elif eff_active >= eff_limit:
		eff_active = eff_limit - 1

	if ev is AIGoalFightEvaluator:
		var enemy: GOBomber = owner_player.find_nearest_enemy()
		var fight_path: Array[Vector2i] = []
		var fight_limit: int = eff_limit
		var fight_active: int = eff_active
		if enemy != null and not enemy.is_dead:
			var ecell: Vector2i = enemy.get_grid_cell()
			var dist: int = AIBattleUtil.manhattan_dist(cur, ecell)
			if enemy.is_trapped and dist <= 6:
				fight_active = mini(fight_active, fight_limit - 1)
			fight_path = owner_player.find_path_bfs(ecell, true, 160)
			if fight_path.is_empty() and dist <= 2:
				fight_path = [cur]
		return {
			"bomb_limit": fight_limit,
			"active_bombs": fight_active,
			"path": fight_path,
			"has_path": not fight_path.is_empty(),
			"raw_rand": raw_r,
			"ability": ab,
		}

	if ev is AIGoalGetItemEvaluator:
		var items_in: Array = []
		if owner_player.grid_man != null:
			var ms_per_tile: int = owner_player.get_ticks_per_tile() * GameObject.TICK_MS
			items_in = owner_player.grid_man.find_reachable_items(
				cur,
				owner_player.grid_tick,
				ms_per_tile,
				enemy_cells,
				owner_player.pickup_disabled
			)
		else:
			for it: Dictionary in owner_player.field_items:
				var cell := Vector2i(int(it.get("col", -1)), int(it.get("row", -1)))
				if cell.x < 0 or owner_player.is_cell_threatened(cell):
					continue
				var ipath: Array[Vector2i] = owner_player.find_path_bfs(cell, true, 48)
				if ipath.is_empty():
					continue
				items_in.append({
					"cell": cell,
					"item_id": int(it.get("item_code", it.get("item_id", -1))),
					"path": ipath,
					"steps": maxi(ipath.size() - 1, 0),
					"cost": maxi(ipath.size() - 1, 0),
				})
		return {
			"pickup_disabled": owner_player.pickup_disabled,
			"items": items_in,
			"cur_speed": owner_player.cur_speed,
			"max_speed": owner_player.max_speed,
			"cur_power": owner_player.cur_power,
			"max_power": owner_player.max_power,
			"bomb_limit": owner_player.bomb_limit,
			"max_bombs": owner_player.max_bombs_cap,
			"raw_rand": raw_r,
			"ability": ab,
		}

	if ev is AIGoalBlockBreakEvaluator:
		var spot: Vector2i = owner_player.find_nearest_box_spot(48)
		var bpath: Array[Vector2i] = []
		if spot.x >= 0:
			if spot == cur:
				bpath = [cur]
			else:
				bpath = owner_player.find_path_bfs(spot, true, 64)
		return {
			"bomb_limit": eff_limit,
			"active_bombs": eff_active,
			"path": bpath,
			"has_path": not bpath.is_empty(),
			"path_size": bpath.size(),
			"raw_rand": raw_r,
		}

	if ev is AIGoalMoveAsideEvaluator:
		var apath: Array[Vector2i] = []
		for d: int in range(4):
			var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
			var nxt := Vector2i(cur.x + delta.x, cur.y + delta.y)
			if owner_player.collider.is_walkable(nxt.x, nxt.y, cur) and not owner_player.is_cell_threatened(nxt):
				apath = [cur, nxt]
				break
		return {
			"path": apath,
			"has_path": not apath.is_empty(),
			"raw_rand": raw_r,
			"ability": ab,
		}

	if ev is AIGoalPushBlockEvaluator:
		var ppath: Array[Vector2i] = []
		if owner_player.collider.tile_grid != null:
			for d: int in range(4):
				var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
				var box_c: int = cur.x + delta.x
				var box_r: int = cur.y + delta.y
				var beyond_c: int = box_c + delta.x
				var beyond_r: int = box_r + delta.y
				if owner_player.collider.is_box_movable_at(box_c, box_r) and owner_player.collider.is_walkable(beyond_c, beyond_r, cur):
					ppath = [cur, Vector2i(box_c, box_r)]
					break
		return {
			"path": ppath,
			"has_path": not ppath.is_empty(),
			"raw_rand": raw_r,
		}

	return {"raw_rand": raw_r, "ability": ab}


func _apply_evaluator_goal(best_eval: AIGoalEvaluator) -> void:
	if best_eval is AIGoalGetItemEvaluator:
		var cached: Array[Vector2i] = best_eval.get_cached_path()
		var item_target: Vector2i = cached[cached.size() - 1] if not cached.is_empty() else Vector2i(-1, -1)
		add_goal_if_not_present(AIGoalGetItem.new(owner_player, item_target))
		return
	best_eval.set_goal(owner_player)


func _should_trigger_many_bombs(cur: Vector2i, ab: AIBattleAbility) -> bool:
	if ab == null or not ab.has_ability(5) or owner_player.grid_man == null:
		return false
	if is_front_goal_type(GOAL_STUPID):
		return false
	var surr: Dictionary = owner_player.grid_man.count_surrounding_danger(cur, owner_player.grid_tick)
	var bcnt: int = int(surr.get("bomb_count", 0))
	return ab.is_many_bombs(owner_player.elapsed_match_ticks, bcnt)


# @orig_method: 0x0078F322 CAIGoalThink::CheckSaveTrappedAlly (Ability 10)
func _should_save_trapped_ally(ab: AIBattleAbility) -> bool:
	if is_front_goal_type(GOAL_SAVE):
		return false
	if owner_player.find_trapped_ally() == null:
		return false
	if ab == null:
		return true
	if not ab.has_ability(10):
		return false
	if _save_roll_cooldown > 0:
		return false
	var save_pct: int = ab.get_ability(10).x
	if save_pct >= 100:
		return true
	if save_pct > 0 and owner_player.next_rand(100) < save_pct:
		return true
	_save_roll_cooldown = 15
	return false


# @orig_method: 0x0078F3D1 CAIGoalThink::CheckEventNpcProvocation (Ability 12)
func _should_trigger_event_provocation(ab: AIBattleAbility) -> bool:
	if ab == null or not ab.has_ability(12):
		return false
	if is_front_goal_type(GOAL_PROVOCATION):
		return false
	if owner_player is AIBattlePlayer and (owner_player as AIBattlePlayer).provocation_cooldown > 0:
		return false
	var ab12: Vector3i = ab.get_ability(12)
	return ab12.x > 0 and owner_player.next_rand(100) < ab12.x


func add_goal_if_not_present(goal: AIGoal) -> void:
	if goal == null:
		return
	if is_front_goal_type(goal.goal_type):
		return
	remove_all_subgoals()
	add_subgoal(goal)
	last_chosen_goal_type = goal.goal_type


func _has_close_stalker(cell: Vector2i) -> bool:
	for sc: Vector2i in owner_player.stalker_cells:
		if AIBattleUtil.manhattan_dist(cell, sc) <= 2:
			return true
	return false
