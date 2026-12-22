# @orig_class: CAIGoal
# @orig_class: CAIGoalComposite
# @orig_class: CAIGoalEvaluator
# @orig_class: CAIBattleUtil
# @orig_class: CAIBattleAbility
# @orig_class: CAIBasicCollider
# @orig_class: CAIPlayer
# @orig_class: CAIGoalMove
# @orig_class: CAIGoalMoveOneDir
# @orig_class: CAIGoalMoveAside
# @orig_class: CAIGoalWait
# @orig_class: CAIGoalProvocation
# @orig_class: CAIGoalStupid
# @orig_class: CAIGoalEscape
# @orig_class: CAIGoalBlockBreak
# @orig_class: CAIGoalFight
# @orig_class: CAIGoalGetItem
# @orig_class: CAIGoalPushBlock
# @orig_class: CAIGoalSave
# @orig_class: CAIGoalAvoidStalker
# @orig_class: CAIGoalThink
# @orig_class: CAIGoalBlockBreakEvaluator
# @orig_class: CAIGoalFightEvaluator
# @orig_class: CAIGoalGetItemEvaluator
# @orig_class: CAIGoalMoveAsideEvaluator
# @orig_class: CAIGoalPushBlockEvaluator
# @orig_class: CAIBattlePlayer
# @orig_class: CAIBattleBalancer
# @orig_class: CAIBattleComponent
# @orig_class: CAIBattleNpcSelector
# @orig_class: CAIBattleClientUtil
# @orig_class: CAIMonsterAdapter
# @orig_class: CGOAIBattleDisplay
# @orig_class: CGOAIBattleHurrahBoy
# @orig_class: CGOAIBattleHurrahGirl
# @orig_class: CGOAIBattleStartBoy
# @orig_class: CGOAIBattleStartGirl
# @orig_class: CGOAIBattleStartStalker
# @orig_class: CDlgAIBattleResult
# @orig_class: CMapSelectAIBattleStrategy
# @orig_class: CPrepareStrategyAIBattle
# @orig_class: CCmdStageAIBattleSeason2LevelUp
class_name TestAIGoalsAndBattle
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func _make_grid() -> TileGrid:
	var grid: TileGrid = TileGrid.new(9, 9)
	for r in range(9):
		for c in range(9):
			if r == 0 or r == 8 or c == 0 or c == 8:
				grid.set_cell(c, r, MapEnums.ETileType.TILE_STATIC)
	return grid


func _make_bomber(stage: GameStage, grid: TileGrid, col: int, row: int, slot: int, team: int) -> GOBomber:
	var b: GOBomber = GOBomber.new(stage)
	b.reset_attrs()
	b.player_slot = slot
	b.team_color = team
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	b.clamp_pos_and_set_bound(anchor.x, anchor.y, grid.rows)
	b.sync_last_update_pos()
	b.set_valid(true)
	b.set_map_grid(grid)
	return b


func run() -> Array[String]:
	var failures: Array[String] = []

	var stage: GameStage = GameStage.new()
	var grid: TileGrid = _make_grid()
	grid.set_cell(3, 2, MapEnums.ETileType.TILE_BOX)
	grid.set_cell(2, 4, MapEnums.ETileType.TILE_BOX)
	grid.box_movable[4 * grid.cols + 2] = 1

	var bot_bomber: GOBomber = _make_bomber(stage, grid, 2, 2, 1, GameplayEnums.ETeamColor.TEAM_BLUE)
	var enemy_bomber: GOBomber = _make_bomber(stage, grid, 6, 6, 0, GameplayEnums.ETeamColor.TEAM_RED)
	var ally_bomber: GOBomber = _make_bomber(stage, grid, 4, 2, 2, GameplayEnums.ETeamColor.TEAM_BLUE)

	var ai: AIBattlePlayer = AIBattlePlayer.new(1, bot_bomber, grid, 4)
	ai.ability.stupid_chance_pct = 0
	_check(ai.ability.difficulty_level == 4, "AIBattleAbility configures level 4", failures)
	_check(AIBattleUtil.manhattan_dist(Vector2i(1, 1), Vector2i(4, 5)) == 7, "AIBattleUtil manhattan_dist", failures)
	_check(AIBattleUtil.direction_between(Vector2i(2, 2), Vector2i(3, 2)) == GOBomberBase.DIR_RIGHT, "AIBattleUtil direction_between", failures)
	_check(ai.collider.has_adjacent_box(Vector2i(2, 2)), "AIBasicCollider detects adjacent box", failures)
	_check(ai.collider.is_box_movable_at(2, 4), "AIBasicCollider detects movable box", failures)

	# 1. Escape priority when threatened by a bomb.
	var bomb: GOBomb = GOBomb.new()
	bomb.set_stage(stage)
	bomb.spawn_init({"owner_slot": 0, "power": 2, "col": 2, "row": 2}, grid, null)
	var bombs: Array[GOBomb] = [bomb]
	var blasts: Array[Dictionary] = []
	var items: Array[Dictionary] = []
	var all_bombers: Array[GOBomber] = [enemy_bomber, bot_bomber, ally_bomber]
	ai.update_perception(grid, bombs, blasts, items, all_bombers, 2, true)
	_check(ai.is_cell_threatened(Vector2i(2, 2)), "Threat map marks bomb cell", failures)
	ai.update_ai()
	_check(ai.brain.last_chosen_goal_type == AIGoal.GOAL_ESCAPE, "AIGoalThink prioritizes AIGoalEscape when threatened", failures)
	_check(ai.desired_dir >= 0, "AIGoalEscape emits movement direction out of blast", failures)

	# 2. Save trapped ally override (tier 5 / cpp level 4 guarantees ability 10 = 100%).
	bombs.clear()
	ally_bomber.trap_bubble_state = 0
	var prev_tier: int = ai.ai_tier
	ai.set_difficulty_tier(5)
	ai.update_perception(grid, bombs, blasts, items, all_bombers, 2, true)
	ai.update_ai()
	_check(ai.brain.last_chosen_goal_type == AIGoal.GOAL_SAVE, "AIGoalThink prioritizes AIGoalSave for trapped ally", failures)
	ai.set_difficulty_tier(prev_tier)
	ai.ability.stupid_chance_pct = 0
	ally_bomber.trap_bubble_state = -1

	# 3. Avoid stalker override.
	ai.stalker_cells = [Vector2i(2, 3)]
	ai.update_perception(grid, bombs, blasts, items, all_bombers, 2, true)
	ai.update_ai()
	_check(ai.brain.last_chosen_goal_type == AIGoal.GOAL_AVOID_STALKER, "AIGoalThink prioritizes AIGoalAvoidStalker", failures)
	ai.stalker_cells.clear()

	# 4. Safe item pickup via AIGoalGetItemEvaluator.
	items = [{"col": 2, "row": 3, "item_code": AssetEnums.EItemCode.ITEM_FIRE}]
	ai.update_perception(grid, bombs, blasts, items, all_bombers, 2, true)
	var item_eval: AIGoalGetItemEvaluator = AIGoalGetItemEvaluator.new(1.0)
	_check(item_eval.calculate_desirability(ai) > 0.5, "AIGoalGetItemEvaluator scores reachable safe item", failures)
	var get_item_goal: AIGoalGetItem = AIGoalGetItem.new(ai)
	_check(get_item_goal.process() == AIGoal.STATUS_ACTIVE, "AIGoalGetItem activates toward safe item", failures)
	_check(ai.desired_dir == GOBomberBase.DIR_DOWN, "AIGoalGetItem steers toward item cell", failures)

	# 5. Block break evaluator + goal.
	items.clear()
	ai.update_perception(grid, bombs, blasts, items, all_bombers, 2, true)
	var break_eval: AIGoalBlockBreakEvaluator = AIGoalBlockBreakEvaluator.new(1.0)
	_check(break_eval.calculate_desirability(ai) > 0.5, "AIGoalBlockBreakEvaluator scores adjacent box", failures)
	var break_goal: AIGoalBlockBreak = AIGoalBlockBreak.new(ai)
	break_goal.process()
	_check(ai.want_place_bomb, "AIGoalBlockBreak requests bomb placement next to box", failures)

	# 6. Fight evaluator + goal (close enemy).
	var enemy_anchor: Vector2i = TileGrid.grid_to_pixel_anchor(2, 3)
	enemy_bomber.clamp_pos_and_set_bound(enemy_anchor.x, enemy_anchor.y, grid.rows)
	ai.want_place_bomb = false
	ai.update_perception(grid, bombs, blasts, items, all_bombers, 2, true)
	var fight_eval: AIGoalFightEvaluator = AIGoalFightEvaluator.new(1.0)
	_check(fight_eval.calculate_desirability(ai) >= 0.8, "AIGoalFightEvaluator scores nearby enemy high", failures)
	var fight_goal: AIGoalFight = AIGoalFight.new(ai)
	fight_goal.process()
	_check(ai.want_place_bomb, "AIGoalFight places bomb when enemy in blast line", failures)

	# 7. PushBlock evaluator + goal.
	var push_anchor: Vector2i = TileGrid.grid_to_pixel_anchor(2, 3)
	bot_bomber.clamp_pos_and_set_bound(push_anchor.x, push_anchor.y, grid.rows)
	ai.update_perception(grid, bombs, blasts, items, all_bombers, 2, true)
	var push_eval: AIGoalPushBlockEvaluator = AIGoalPushBlockEvaluator.new(1.0)
	_check(push_eval.calculate_desirability(ai) > 0.0, "AIGoalPushBlockEvaluator detects movable box", failures)
	var push_goal: AIGoalPushBlock = AIGoalPushBlock.new(ai)
	_check(push_goal.process() == AIGoal.STATUS_ACTIVE, "AIGoalPushBlock pushes movable box", failures)
	_check(ai.desired_dir == GOBomberBase.DIR_DOWN, "AIGoalPushBlock moves into movable box", failures)

	# 8. MoveAside, MoveOneDir, Wait, Stupid, Provocation atomic goals.
	var aside_eval: AIGoalMoveAsideEvaluator = AIGoalMoveAsideEvaluator.new(1.0)
	_check(aside_eval.calculate_desirability(ai) > 0.0, "AIGoalMoveAsideEvaluator scores open neighbor", failures)
	var aside_goal: AIGoalMoveAside = AIGoalMoveAside.new(ai)
	_check(aside_goal.process() == AIGoal.STATUS_ACTIVE, "AIGoalMoveAside activates", failures)
	var one_dir: AIGoalMoveOneDir = AIGoalMoveOneDir.new(ai, GOBomberBase.DIR_RIGHT, 2)
	_check(one_dir.process() == AIGoal.STATUS_ACTIVE, "AIGoalMoveOneDir steps", failures)
	_check(one_dir.process() == AIGoal.STATUS_COMPLETED, "AIGoalMoveOneDir completes", failures)
	var wait_g: AIGoalWait = AIGoalWait.new(ai, 1)
	_check(wait_g.process() == AIGoal.STATUS_COMPLETED, "AIGoalWait completes", failures)
	var stupid_g: AIGoalStupid = AIGoalStupid.new(ai)
	_check(stupid_g.process() == AIGoal.STATUS_ACTIVE, "AIGoalStupid wanders", failures)
	var prov_g: AIGoalProvocation = AIGoalProvocation.new(ai, 2)
	_check(prov_g.process() == AIGoal.STATUS_ACTIVE, "AIGoalProvocation activates", failures)
	ai.on_kill_enemy()
	_check(ai.kills == 1, "AIBattlePlayer records kill", failures)

	# 9. AIBattleBalancer, AIBattleComponent, NpcSelector, ClientUtil, MonsterAdapter.
	var comp: AIBattleComponent = AIBattleComponent.new()
	comp.init_battle(2, 2)
	comp.register_ai_player(ai)
	comp.on_round_finished(true)
	var lvl_after: int = comp.on_round_finished(true)
	_check(lvl_after == 3, "AIBattleBalancer promotes tier after 2 consecutive wins", failures)
	_check(AIBattleClientUtil.is_ai_battle_mode(GameplayEnums.EGameMode.MODE_AI_BATTLE), "AIBattleClientUtil detects MODE_AI_BATTLE", failures)
	_check(AIBattleClientUtil.calc_season2_reward_lucci(3, true, 2) == 230, "AIBattleClientUtil calculates season 2 lucci", failures)

	var prep: PrepareStrategyAIBattle = PrepareStrategyAIBattle.new(7)
	var setup: Dictionary = prep.prepare(0, "Village10", 3, 3)
	_check(str(setup["map_name"]) == "Village10" and int(setup["bot_count"]) == 3, "PrepareStrategyAIBattle builds valid setup", failures)
	for npc_v in (setup["npcs"] as Array):
		var npc_cid: int = int((npc_v as Dictionary).get("char_id", -1))
		_check(AIBattleUtil.is_selectable_ai_battle_npc(npc_cid), "AIBattleNpcSelector picks authentic selectable NPC IDs", failures)
	_check(AIBattleUtil.get_season_unlock_lineup(AIBattleUtil.SEASON_GIRL_IDOL, 730) == [28, 29, 30, 31], "Season 2 Girl Idols lineup matches sub_96F4AE", failures)
	_check(AIBattleUtil.get_season_unlock_lineup(AIBattleUtil.SEASON_BOY_IDOL, 2000) == [32, 33, 34, 35], "Season 3 Boy Idols lineup matches sub_96F4AE", failures)
	_check(AIBattleUtil.is_special_entrance_event_npc(24) and AIBattleUtil.is_special_entrance_event_npc(25), "N05/N06 match sub_970EBC Event NPC check", failures)
	_check(not AIBattleUtil.is_selectable_ai_battle_npc(24) and not AIBattleUtil.is_selectable_ai_battle_npc(36), "Event NPCs N05 and FatStalker are not selectable AI Battle bots", failures)
	_check(AIBattleUtil.is_season2_stalker_or_santa(36) and AIBattleUtil.is_season2_stalker_or_santa(39), "N17 FatStalker and C15 Santa match Season 2 surprise Event NPCs", failures)
	var n05_stats: Dictionary = AIBattleUtil.get_ai_battle_level_stats(24, 2)
	_check(int(n05_stats.get("speed_max", 0)) == 9 and int(n05_stats.get("power_max", 0)) == 7 and int(n05_stats.get("bombs_max", 0)) == 9, "N05 stat table matches sub_96D11F (9/7/9)", failures)
	var n07_stats: Dictionary = AIBattleUtil.get_ai_battle_level_stats(26, 2)
	_check(int(n07_stats.get("speed_max", 0)) == 10 and int(n07_stats.get("power_max", 0)) == 10 and int(n07_stats.get("bombs_max", 0)) == 10, "N07 DarkHero stat table matches sub_96D11F (10/10/10)", failures)

	grid.set_cell(2, 4, MapEnums.ETileType.TILE_GROUND)
	var monster_ai: AIMonsterAdapter = AIMonsterAdapter.new(99, 8)
	var m_dir: int = monster_ai.update_target(Vector2i(2, 5), [enemy_bomber], grid)
	_check(m_dir == GOBomberBase.DIR_UP, "AIMonsterAdapter steers toward nearest bomber", failures)

	# 10. AIBattle GameObjects, Dialog, Command.
	var disp: GOAIBattleDisplay = GOAIBattleDisplay.new(2, 2)
	var lvl_cmd: CmdStageAIBattleSeason2LevelUp = CmdStageAIBattleSeason2LevelUp.new(3, 4)
	_check(lvl_cmd.execute(comp, disp), "CmdStageAIBattleSeason2LevelUp promotes component and updates display", failures)
	_check(comp.stage_level == 4 and disp.stage_level == 4, "LevelUp command syncs tier to component and banner", failures)

	var h_boy: GOAIBattleHurrahBoy = GOAIBattleHurrahBoy.new()
	var h_girl: GOAIBattleHurrahGirl = GOAIBattleHurrahGirl.new()
	var s_boy: GOAIBattleStartBoy = GOAIBattleStartBoy.new()
	var s_girl: GOAIBattleStartGirl = GOAIBattleStartGirl.new()
	var s_stalker: GOAIBattleStartStalker = GOAIBattleStartStalker.new(1)
	h_boy.start_hurrah(100, 100, 2)
	h_girl.start_hurrah(120, 100, 2)
	s_boy.play_intro(100, 100, 2)
	s_girl.play_intro(120, 100, 2)
	s_stalker.play_intro(140, 100, 2)
	_check(h_boy.step_hurrah() and h_girl.step_hurrah(), "GOAIBattleHurrah Boy/Girl animate", failures)
	_check(s_boy.step_intro() and s_girl.step_intro() and s_stalker.step_intro(), "GOAIBattleStart Boy/Girl/Stalker animate", failures)

	var res_dlg: DlgAIBattleResult = DlgAIBattleResult.new()
	res_dlg.show_result(GameplayEnums.EGameResult.RESULT_WIN, 4, 2, true)
	var summary: Dictionary = res_dlg.get_summary()
	_check(bool(summary["is_open"]) and int(summary["reward_lucci"]) == 290, "DlgAIBattleResult computes reward and opens modal", failures)

	# 11. In-match AI Battle regression: GOAIBomber.ai_controller attachment, Lv1 vs Lv5 ability scaling, corner-pocket safety, and non-static movement.
	var lv1_ab := AIBattleAbility.new(1)
	var lv5_ab := AIBattleAbility.new(5)
	_check(
		lv1_ab.bomb_cooldown_ticks > lv5_ab.bomb_cooldown_ticks
		and lv1_ab.think_interval_ticks > lv5_ab.think_interval_ticks
		and not lv1_ab.can_use_needle
		and lv5_ab.can_use_needle,
		"AIBattleAbility differentiates Lv1 vs Lv5 bomb_cooldown, think_interval, and needle usage",
		failures
	)

	var pocket_grid: TileGrid = _make_grid()
	# Trap pocket at (1, 1): adjacent box at (2, 1), wall at (1, 2) -> bombing at (1, 1) has NO safe escape cell.
	pocket_grid.set_cell(2, 1, MapEnums.ETileType.TILE_BOX)
	pocket_grid.set_cell(1, 2, MapEnums.ETileType.TILE_STATIC)
	var pocket_bomber: GOBomber = _make_bomber(stage, pocket_grid, 1, 1, 4, GameplayEnums.ETeamColor.TEAM_BLUE)
	var pocket_ai: AIBattlePlayer = AIBattlePlayer.new(4, pocket_bomber, pocket_grid, 4)
	pocket_ai.update_perception(pocket_grid, [], [], [], [pocket_bomber], 2, true)
	_check(
		pocket_ai.find_nearest_box_spot(32).x < 0,
		"find_nearest_box_spot skips inescapable pocket spots to avoid 0-move bomb deadlock",
		failures
	)

	var mc_rows: Array = []
	for mr: int in range(9):
		var m_row: Array = []
		for mc_c: int in range(9):
			var obj_id: int = 1 if (mr == 0 or mr == 8 or mc_c == 0 or mc_c == 8) else -1
			m_row.append({"ground": 0, "object": obj_id})
		mc_rows.append(m_row)
	# Place destructible box at (6, 1) next to enemy spawn (7, 1) while leaving (7, 2) -> (6, 2) open for escape
	mc_rows[1][6]["object"] = 2
	var mc_map: Dictionary = {"cols": 9, "rows": 9, "spawns": [[1, 1], [7, 1], [1, 7], [7, 7]], "grid": mc_rows, "items": [], "item_drop_rate": 0}
	var mc_ctx := AppContext.new()
	var mc_router := StageRouter.new(mc_ctx)
	mc_ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_AI_BATTLE
	mc_ctx.ai_battle_tier = 3
	mc_ctx.ai_ally_count = 0
	mc_ctx.ai_enemy_count = 2
	mc_ctx.ai_slot_levels = [1, 1, 1, 1, 5, 1, 2, 2]
	var mc_live: MatchController = mc_router.start_match_from_context(mc_map, {1: "Tile00_Static/Pillar", 2: "Tile00_Box/Crate"}, 0, 77)
	var enemy_b: GOBomber = mc_live.bombers[1]
	var enemy_ai: AIBattlePlayer = mc_live.ai_players[0]
	_check(
		enemy_b is GOAIBattleBomber
		and (enemy_b as GOAIBattleBomber).ai_controller == enemy_ai
		and enemy_ai.npc_id == enemy_b.char_id
		and enemy_ai.ability.difficulty_level == 5,
		"MatchController binds GOAIBattleBomber.ai_controller, npc_id, and Lv5 difficulty tier in AI Battle",
		failures
	)
	var start_px := Vector2i(enemy_b.pos_x, enemy_b.pos_y)
	var max_disp: float = 0.0
	for _t: int in range(45):
		mc_live.step_tick()
		var cur_px := Vector2i(enemy_b.pos_x, enemy_b.pos_y)
		max_disp = maxf(max_disp, Vector2(cur_px - start_px).length())
	_check(
		max_disp > 4.0,
		"AI Battle enemy actively moves from spawn across match ticks instead of standing still",
		failures
	)

	# 12. Default AppContext AI Battle spawn regression (1P + 1 Red AI ally + 2 Blue AI enemies = 4 bombers, 3 active AI players).
	var def_ctx := AppContext.new()
	var def_router := StageRouter.new(def_ctx)
	def_ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_AI_BATTLE
	var mc_def: MatchController = def_router.start_match_from_context(mc_map, {1: "Tile00_Static/Pillar", 2: "Tile00_Box/Crate"}, 0, 88)
	_check(
		def_ctx.ai_battle_season == AIBattleUtil.SEASON_GIRL_IDOL
		and mc_def.bombers.size() == 4
		and mc_def.ai_players.size() == 3,
		"Default AI Battle spawns P1 + ally AI + 2 enemy AIs (4 bombers, 3 AI players) without crashing on ai_battle_season",
		failures
	)
	for ai_slot_i: int in range(1, mc_def.bombers.size()):
		var ai_b: GOBomber = mc_def.bombers[ai_slot_i]
		_check(
			ai_b is GOAIBattleBomber and (ai_b as GOAIBattleBomber).ai_controller != null,
			"Default AI Battle slot %d spawns GOAIBattleBomber with bound ai_controller" % ai_slot_i,
			failures
		)
	mc_def.step_tick()

	# 13. AI bomb evasion regression: pixel-edge overlap, DangerMove, chained short fuses, and dynamic escape re-pathing.
	var ev_grid: TileGrid = _make_grid()
	var ev_bomb := GOBomb.new()
	ev_bomb.set_stage(stage)
	ev_bomb.spawn_init({"owner_slot": 0, "power": 1, "col": 2, "row": 2}, ev_grid, null)
	var ev_bomber: GOBomber = _make_bomber(stage, ev_grid, 4, 2, 1, GameplayEnums.ETeamColor.TEAM_BLUE)
	# Power-1 bomb at (2, 2) threatens col 3 ((3, 2), x=120..160), leaving col 4 ((4, 2), x=160..200) safe.
	# C sub_798E02 checks 2/3 of 32x15 feet hitbox (= 320 px^2).
	# At pos_x = 134 (ev_anchor_4_2.x - 26), feet hitbox x=[138..170) overlaps col 3 by 22*15 = 330 px^2 >= 320 -> danger.
	var ev_anchor_4_2: Vector2i = TileGrid.grid_to_pixel_anchor(4, 2)
	ev_bomber.clamp_pos_and_set_bound(ev_anchor_4_2.x - 26, ev_anchor_4_2.y, ev_grid.rows)
	var ev_ai: AIBattlePlayer = AIBattlePlayer.new(1, ev_bomber, ev_grid, 4)
	ev_ai.ability.stupid_chance_pct = 0
	ev_ai.update_perception(ev_grid, [ev_bomb], [], [], [ev_bomber], 2, true, 100, [80])
	_check(ev_ai.is_bomber_in_danger(), "is_bomber_in_danger detects >=320 px^2 (2/3 of 32x15) overlap into col 3", failures)
	ev_ai.update_ai()
	_check(ev_ai.brain.last_chosen_goal_type == AIGoal.GOAL_ESCAPE and (ev_ai.desired_dir == GOBomberBase.DIR_RIGHT or ev_ai.desired_dir == GOBomberBase.DIR_UP or ev_ai.desired_dir == GOBomberBase.DIR_DOWN), "AIGoalEscape pushes bomber out of >=320 px^2 feet overlap", failures)

	# Just below 320 px^2 threshold at pos_x = 138 (feet x=[142..174) -> 18*15 = 270 < 320) -> safe;
	# stepping LEFT enters >=320 px^2 active fire -> blocked by DangerMove.
	ev_bomber.clamp_pos_and_set_bound(ev_anchor_4_2.x - 22, ev_anchor_4_2.y, ev_grid.rows)
	ev_ai.update_perception(ev_grid, [ev_bomb], [{"col": 3, "row": 2, "ttl": 10}], [], [ev_bomber], 2, true, 101, [79])
	_check(not ev_ai.is_bomber_in_danger(), "Overlap 270 px^2 < 320 with active fire at col 3 is safe", failures)
	_check(ev_ai.would_move_enter_danger(GOBomberBase.DIR_LEFT), "DangerMove blocks walking LEFT into >=320 px^2 active fire", failures)

	# sub_78FC94 early exits: ability 6 timeout & IsManyBombs (ability 5).
	var dm_grid_man := GridMan.new(ev_grid.cols, ev_grid.rows, TileGrid.TILE_SIZE)
	dm_grid_man.load_from_tile_grid(ev_grid)
	dm_grid_man.add_bomb(0, 1, Vector2i(2, 2), 1, 100)
	ev_ai.set_grid_man(dm_grid_man)
	ev_ai.ability.set_ability(5, 1, 1, 1) # threshold <= 1 bomb
	_check(not ev_ai.would_move_enter_danger(GOBomberBase.DIR_LEFT), "DangerMove early-exits false on IsManyBombs (ability 5)", failures)
	ev_ai.ability.abilities.erase(5)
	ev_ai.ability.set_ability(6, 5, 7, 1) # sub_79AABD: enemy <=5/7 tiles & timeout 1s <= 30*101ms
	var ab6_enemy: GOBomber = _make_bomber(stage, ev_grid, 4, 2, 0, GameplayEnums.ETeamColor.TEAM_RED)
	ev_ai.update_perception(ev_grid, [ev_bomb], [{"col": 3, "row": 2, "ttl": 10}], [], [ev_bomber, ab6_enemy], 2, true, 101, [79])
	_check(not ev_ai.would_move_enter_danger(GOBomberBase.DIR_LEFT), "DangerMove early-exits false on ability 6 (sub_79AABD) timeout", failures)
	ev_ai.ability.abilities.erase(6)
	ev_ai.set_grid_man(null)

	# sub_790CB5 (auto-Shield in danger) & sub_790D50 (auto-Needle when trapped + enemy<=3 or low timer).
	ev_ai.ability.set_ability(4, -1, -1, -1)
	var sh_anchor: Vector2i = TileGrid.grid_to_pixel_anchor(2, 2)
	ev_bomber.clamp_pos_and_set_bound(sh_anchor.x, sh_anchor.y, ev_grid.rows)
	ev_ai.update_perception(ev_grid, [ev_bomb], [], [], [ev_bomber], 2, true, 102, [78])
	ev_ai.update_ai()
	_check(ev_ai.want_use_shield, "sub_790CB5 requests Shield when ability 4 and in danger", failures)
	var far_enemy: GOBomber = _make_bomber(stage, ev_grid, 6, 4, 0, GameplayEnums.ETeamColor.TEAM_RED)
	ev_bomber.trap_bubble_state = 0
	ev_ai.trapped_remaining_ticks = 120
	ev_ai.update_perception(ev_grid, [], [], [], [ev_bomber, far_enemy], 2, true, 103, [])
	ev_ai.update_ai()
	_check(not ev_ai.want_use_item, "sub_790D50 holds Needle when enemy >3 tiles away and timer not low", failures)
	ev_ai.trapped_remaining_ticks = 20
	ev_ai.update_ai()
	_check(ev_ai.want_use_item, "sub_790D50 uses Needle when trapped timer is low", failures)
	var near_enemy: GOBomber = _make_bomber(stage, ev_grid, 3, 2, 0, GameplayEnums.ETeamColor.TEAM_RED)
	ev_ai.trapped_remaining_ticks = 120
	ev_ai.update_perception(ev_grid, [], [], [], [ev_bomber, near_enemy], 2, true, 104, [])
	ev_ai.update_ai()
	_check(ev_ai.want_use_item, "sub_790D50 uses Needle when trapped and enemy <=3 tiles", failures)
	ev_bomber.trap_bubble_state = -1
	ev_ai.trapped_remaining_ticks = -1

	# Chained short-fuse bomb detection & suicide-bomb prevention from a safe cell.
	var b_short := GOBomb.new()
	b_short.set_stage(stage)
	b_short.spawn_init({"owner_slot": 0, "power": 1, "col": 2, "row": 2}, ev_grid, null)
	var b_chain := GOBomb.new()
	b_chain.set_stage(stage)
	b_chain.spawn_init({"owner_slot": 0, "power": 1, "col": 2, "row": 3}, ev_grid, null)
	var chain_anchor: Vector2i = TileGrid.grid_to_pixel_anchor(2, 5)
	ev_bomber.clamp_pos_and_set_bound(chain_anchor.x, chain_anchor.y, ev_grid.rows)
	ev_ai.update_perception(ev_grid, [b_short, b_chain], [], [], [ev_bomber], 2, true, 200, [10, 90])
	_check(int(ev_ai.explode_ticks.get(Vector2i(2, 3), 999999)) == 210, "build_danger_map propagates chained bomb fuse (200+10)", failures)
	_check(not ev_ai.is_cell_threatened(Vector2i(2, 5)), "Cell (2,5) is safe from power-1 bomb at (2,3)", failures)
	_check(not ev_ai.can_escape_from_bomb_here(), "can_escape_from_bomb_here rejects suicide bomb chaining into 10-tick bomb", failures)

	# Escape dynamic re-pathing when initial safe target becomes threatened by a second bomb.
	var rep_b1 := GOBomb.new()
	rep_b1.set_stage(stage)
	rep_b1.spawn_init({"owner_slot": 0, "power": 1, "col": 4, "row": 4}, ev_grid, null)
	var rep_anchor: Vector2i = TileGrid.grid_to_pixel_anchor(4, 4)
	ev_bomber.clamp_pos_and_set_bound(rep_anchor.x, rep_anchor.y, ev_grid.rows)
	ev_ai.update_perception(ev_grid, [rep_b1], [], [], [ev_bomber], 1, true, 300, [80])
	ev_ai.update_ai()
	var esc_goal: AIGoal = ev_ai.brain.get_front_subgoal()
	_check(esc_goal != null and esc_goal.goal_type == AIGoal.GOAL_ESCAPE, "AIGoalEscape starts on first bomb", failures)
	var first_target: Vector2i = esc_goal.target_cell if esc_goal != null else Vector2i(-1, -1)
	if first_target.x >= 0:
		var rep_b2 := GOBomb.new()
		rep_b2.set_stage(stage)
		rep_b2.spawn_init({"owner_slot": 0, "power": 1, "col": first_target.x, "row": first_target.y}, ev_grid, null)
		ev_ai.update_perception(ev_grid, [rep_b1, rep_b2], [], [], [ev_bomber], 1, true, 301, [79, 85])
		ev_ai.update_ai()
		_check(
			esc_goal.target_cell != first_target and not ev_ai.is_cell_threatened(esc_goal.target_cell),
			"AIGoalEscape dynamically re-targets when first safe cell becomes threatened",
			failures
		)

	return failures


