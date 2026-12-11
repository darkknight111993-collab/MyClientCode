# @orig_class: CZombieState
# @orig_class: CSeedZombieState
# @orig_class: CZombieBoosterGaugeUI
# @orig_class: CGOSeedZombieEffect
# @orig_class: CGOZombieDisplay
# @orig_class: CZombieComponent
# @orig_class: CIamBossState
# @orig_class: CHumanStateIamBoss
# @orig_class: CInfecteeStateIamBoss
# @orig_class: CSeedIamBossState
# @orig_class: CGOIamBossDisplay
# @orig_class: CIamBossComponent
# @orig_class: CGOSnowBallBigSnowEffect
# @orig_class: CGOSnowBallCollisionEffect
# @orig_class: CGOSnowBallFastCastEffect
# @orig_class: CGOSnowballFightDisplay
# @orig_class: CGOSnowballBonusDisplay
# @orig_class: CSnowBallFightComponent
# @orig_class: CSnowBallBonusComponent
# @orig_class: CGOCaptainDisplay
# @orig_class: CCaptainComponent
# @orig_class: CNpcCaptainComponent
# @orig_class: CGOGoldFlagDisplay
# @orig_class: CGoldFlagComponent
# @orig_class: CGOSurvivalHeadcount
# @orig_class: CGOSurvivalDisplay
# @orig_class: CSurvivalComponent
# @orig_class: CGOHedgehogDisplay
# @orig_class: CHedgehogComponent
# @orig_class: CBulaContext
# @orig_class: CGOBula
# @orig_class: CGOBulaDisplay
# @orig_class: CBulaComponent
# @orig_class: CGOCloverDisplay
# @orig_class: CCloverComponent
# @orig_class: CGOKartDisplay
# @orig_class: CKartComponent
# @orig_class: CRabbitCollider
# @orig_class: CGORabbit
# @orig_class: CGORabbitCatchDisplay
# @orig_class: CGORabbitCatchHeadcount
# @orig_class: CRabbitCatchCounter
# @orig_class: CRabbitCatchComponent
# @orig_class: CWriggleCollider
# @orig_class: CGOWriggleMon
# @orig_class: CGOWriggleDisplay
# @orig_class: CWriggleComponent
# @orig_class: CGOConfusedFight10PointUp
# @orig_class: CGOConfusedFightWinLoseGlyph
# @orig_class: CConfusedFightGameStrategy
# @orig_class: CConfusedFightManager
# @orig_class: CConfusedFightComponent
class_name TestSpecialGameModes
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func _make_grid() -> TileGrid:
	var grid: TileGrid = TileGrid.new(11, 9)
	for r in range(9):
		for c in range(11):
			if r == 0 or r == 8 or c == 0 or c == 10:
				grid.set_cell(c, r, MapEnums.ETileType.TILE_STATIC)
	return grid


func _make_bomber(stage: GameStage, grid: TileGrid, col: int, row: int, slot: int, team: int = GameplayEnums.ETeamColor.TEAM_RED) -> GOBomber:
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


func _test_zombie_mode(failures: Array[String]) -> void:
	var stage: GameStage = GameStage.new()
	var grid: TileGrid = _make_grid()
	var p0: GOBomber = _make_bomber(stage, grid, 2, 2, 0, GameplayEnums.ETeamColor.TEAM_RED)
	var p1: GOBomber = _make_bomber(stage, grid, 4, 2, 1, GameplayEnums.ETeamColor.TEAM_BLUE)
	var bombers: Array[GOBomber] = [p0, p1]

	var comp: ZombieComponent = ZombieComponent.new()
	comp.init_mode(bombers, 1)
	_check(comp.enabled, "ZombieComponent should be enabled", failures)
	_check(comp.is_zombie(1) and not comp.is_zombie(0), "Seed zombie slot should be slot 1 only", failures)
	_check(comp.display.human_count == 1 and comp.display.zombie_count == 1, "Zombie display counts should be 1 vs 1", failures)
	_check(comp.seed_fx.is_valid, "Seed zombie FX should trigger on host", failures)

	for _i in range(60):
		comp.booster_ui.step_charge(2)
	_check(comp.booster_ui.get_ratio() >= 0.99, "Booster gauge should charge to full", failures)
	_check(comp.booster_ui.activate_boost(30), "Booster should activate when full", failures)

	# Overlap zombie with human to trigger contact infection
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(2, 2)
	p1.clamp_pos_and_set_bound(anchor.x, anchor.y, grid.rows)
	var res: int = comp.step_mode(bombers)
	_check(comp.is_zombie(0), "Contact with zombie should infect slot 0", failures)
	_check(res == GameplayEnums.EGameResult.RESULT_WIN, "All humans infected returns end result", failures)

	var zs: ZombieState = ZombieState.new(2, ZombieState.ROLE_ZOMBIE)
	var szs: SeedZombieState = SeedZombieState.new(3)
	_check(zs.role == ZombieState.ROLE_ZOMBIE and szs.role == ZombieState.ROLE_HOST_ZOMBIE, "Zombie state roles must match", failures)


func _test_iam_boss_mode(failures: Array[String]) -> void:
	var stage: GameStage = GameStage.new()
	var grid: TileGrid = _make_grid()
	var p0: GOBomber = _make_bomber(stage, grid, 2, 2, 0, GameplayEnums.ETeamColor.TEAM_RED)
	var p1: GOBomber = _make_bomber(stage, grid, 5, 2, 1, GameplayEnums.ETeamColor.TEAM_BLUE)
	var p2: GOBomber = _make_bomber(stage, grid, 7, 2, 2, GameplayEnums.ETeamColor.TEAM_RED)
	var bombers: Array[GOBomber] = [p0, p1, p2]

	var comp: IamBossComponent = IamBossComponent.new()
	comp.init_mode(bombers, 1, 5)
	_check(comp.display.boss_hp == 5 and comp.display.survivors_left == 2, "IamBoss HUD should show 5 HP and 2 survivors", failures)
	comp.convert_human_to_infectee(p2)
	_check(comp.display.survivors_left == 1, "Converting human to infectee should reduce survivors to 1", failures)
	_check(not comp.damage_boss(3), "Boss should survive 3 damage", failures)
	_check(comp.damage_boss(2), "Boss should die after taking remaining 2 damage", failures)

	var hs: HumanStateIamBoss = HumanStateIamBoss.new(0)
	var inf: InfecteeStateIamBoss = InfecteeStateIamBoss.new(2)
	var sb: SeedIamBossState = SeedIamBossState.new(1, 8)
	var base_st: IamBossState = IamBossState.new(0, IamBossState.KIND_HUMAN, 1)
	_check(hs.is_survivor() and inf.kind == IamBossState.KIND_INFECTEE and sb.max_hp == 8 and base_st.hp == 1, "IamBoss state subclasses must initialize properly", failures)


func _test_snowball_modes(failures: Array[String]) -> void:
	var fight: SnowBallFightComponent = SnowBallFightComponent.new(3)
	_check(fight.record_hit(GameplayEnums.ETeamColor.TEAM_RED, 40, 40, 2) == -1, "Snowball 2/3 should continue", failures)
	_check(fight.record_hit(GameplayEnums.ETeamColor.TEAM_RED, 80, 40, 1) == GameplayEnums.EGameResult.RESULT_WIN, "Snowball 3/3 should win for red", failures)
	_check(fight.display.red_score == 3, "Snowball display red score should be 3", failures)
	fight.step_effects()

	var bonus: SnowBallBonusComponent = SnowBallBonusComponent.new()
	bonus.collect_target(100, 100, 75, true)
	bonus.collect_target(120, 100, 50, false)
	_check(bonus.display.bonus_collected == 125 and bonus.lucci_earned == 125, "Snowball bonus should accumulate points", failures)

	var big_fx: GOSnowBallBigSnowEffect = GOSnowBallBigSnowEffect.new()
	big_fx.play_at(10, 10, 2)
	_check(big_fx.step_effect() and not big_fx.step_effect(), "Big snow FX should expire after 2 ticks", failures)
	var cast_fx: GOSnowBallFastCastEffect = GOSnowBallFastCastEffect.new()
	cast_fx.trigger_cast(20, 20, 2)
	_check(cast_fx.step_effect() and not cast_fx.step_effect(), "Fast cast FX should expire after 2 ticks", failures)


func _test_captain_flag_survival_hedgehog(failures: Array[String]) -> void:
	var stage: GameStage = GameStage.new()
	var grid: TileGrid = _make_grid()
	var p0: GOBomber = _make_bomber(stage, grid, 3, 3, 0, GameplayEnums.ETeamColor.TEAM_RED)
	var p1: GOBomber = _make_bomber(stage, grid, 6, 3, 1, GameplayEnums.ETeamColor.TEAM_BLUE)
	var bombers: Array[GOBomber] = [p0, p1]

	# Captain & NPC Captain
	var cap: CaptainComponent = CaptainComponent.new()
	cap.assign_captains(0, 1)
	_check(cap.evaluate_captains(bombers) == -1, "Both captains alive should continue", failures)
	p1.is_dead = true
	_check(cap.evaluate_captains(bombers) == GameplayEnums.EGameResult.RESULT_WIN, "Blue captain dead should win for red", failures)
	p1.is_dead = false

	var npc_cap: NpcCaptainComponent = NpcCaptainComponent.new()
	npc_cap.init_npc_captain(99, 3)
	_check(not npc_cap.damage_captain(2) and npc_cap.damage_captain(1), "NPC captain should die at 0 HP", failures)

	# Gold Flag
	var gf: GoldFlagComponent = GoldFlagComponent.new(10)
	gf.init_flag(Vector2i(3, 3))
	var gf_res: int = -1
	for _t in range(10):
		gf_res = gf.step_flag(bombers)
	_check(gf.holder_slot == 0 and gf_res == GameplayEnums.EGameResult.RESULT_WIN, "Holding Gold Flag for target ticks should win", failures)

	# Survival
	var surv: SurvivalComponent = SurvivalComponent.new()
	_check(surv.update_survival(bombers) == -1, "Survival with 2 alive should continue", failures)
	p1.is_dead = true
	_check(surv.update_survival(bombers) == GameplayEnums.EGameResult.RESULT_WIN, "Survival last player slot 0 should win", failures)
	_check(surv.headcount.alive_players == 1 and surv.display.rank_position == 1, "Survival headcount/display should reflect 1 alive", failures)
	p1.is_dead = false

	# Hedgehog
	var hh: HedgehogComponent = HedgehogComponent.new()
	var stats: Array[Dictionary] = [{"needles": 0}, {"needles": 0}]
	hh.init_mode(stats)
	hh.record_pop(GameplayEnums.ETeamColor.TEAM_RED)
	_check(int(stats[0]["needles"]) == 99 and hh.display.pop_score_red == 1, "Hedgehog should grant 99 needles and track pops", failures)


func _test_bula_clover_kart_rabbit_wriggle(failures: Array[String]) -> void:
	var stage: GameStage = GameStage.new()
	var grid: TileGrid = _make_grid()
	var p0: GOBomber = _make_bomber(stage, grid, 4, 4, 0, GameplayEnums.ETeamColor.TEAM_RED)
	var bombers: Array[GOBomber] = [p0]

	# Bula
	var bula: BulaComponent = BulaComponent.new()
	bula.init_mode(5, 5, 3)
	_check(bula.bula.teleport_to_cell(4, 4), "GOBula teleport should succeed", failures)
	_check(not bula.hit_bula(2) and bula.hit_bula(1), "Bula should be defeated after 3 damage", failures)
	_check(bula.context.bula_hp == 0 and bula.display.boss_hp == 0, "Bula context & display HP should reach 0", failures)

	# Clover
	var clover: CloverComponent = CloverComponent.new(3)
	_check(clover.collect_clover(GameplayEnums.ETeamColor.TEAM_RED, 2) == -1, "Clover 2/3 continues", failures)
	_check(clover.collect_clover(GameplayEnums.ETeamColor.TEAM_RED, 1) == GameplayEnums.EGameResult.RESULT_WIN, "Clover 3/3 wins", failures)
	_check(clover.display.red_clovers == 3, "Clover display should show 3", failures)

	# Kart
	var kart: KartComponent = KartComponent.new(2)
	_check(kart.complete_lap(0) == -1 and kart.complete_lap(0) == GameplayEnums.EGameResult.RESULT_WIN, "Kart completing 2 laps should win", failures)
	_check(kart.display.current_lap == 2, "Kart display should show lap 2", failures)

	# Rabbit Catch
	var rc: RabbitCatchComponent = RabbitCatchComponent.new(1)
	rc.spawn_rabbits([Vector2i(4, 4)])
	var rc_res: int = rc.step_rabbits(bombers)
	_check(rc_res == GameplayEnums.EGameResult.RESULT_WIN and rc.counter.get_slot_count(0) == 1, "Capturing target rabbit should win", failures)
	_check(rc.headcount.remaining_rabbits == 0 and rc.display.captured_total == 1, "Rabbit HUD should reflect capture", failures)
	var rcol: RabbitCollider = RabbitCollider.new()
	_check(rcol != null, "RabbitCollider should instantiate", failures)

	# Wriggle
	var wc: WriggleComponent = WriggleComponent.new(1)
	var wm: GOWriggleMon = wc.spawn_wriggle(2, 2, true)
	wm.burrow_to(4, 4)
	_check(wc.hit_at_cell(4, 4, 2) == GameplayEnums.EGameResult.RESULT_WIN, "Defeating target wriggle should win", failures)
	_check(wc.display.defeated_wriggles == 1, "Wriggle display should show 1 defeated", failures)
	var wcol: WriggleCollider = WriggleCollider.new()
	_check(wcol != null, "WriggleCollider should instantiate", failures)


func _test_confused_fight_and_match_controller(failures: Array[String]) -> void:
	var cf: ConfusedFightComponent = ConfusedFightComponent.new(30)
	cf.add_points(1, 10, 40, 40, "BOT1")
	cf.add_points(0, 30, 80, 80, "P1")
	_check(cf.manager.get_leader_slot() == 0, "ConfusedFightManager leader should be slot 0", failures)
	var res: int = cf.evaluate_outcome(60000)
	_check(res == GameplayEnums.EGameResult.RESULT_WIN and cf.win_lose_glyph.is_valid, "ConfusedFight reaching 30 points should trigger WIN glyph", failures)
	cf.step_effects()

	# Integration with MatchController
	var ctx: AppContext = AppContext.new()
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_HEDGEHOG
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map({"cols": 11, "rows": 9, "tiles": [], "spawns": [[1, 1], [9, 7]]}, {}, "test_hedgehog", 1, 42)
	_check(mc.hedgehog_component.enabled and int(mc.bomber_stats[0]["needles"]) == 99, "MatchController should initialize Hedgehog mode", failures)
	mc.step_tick()

	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_ZOMBIE
	mc.load_map({"cols": 11, "rows": 9, "tiles": [], "spawns": [[1, 1], [9, 7]]}, {}, "test_zombie", 1, 42)
	_check(mc.zombie_component.enabled and mc.zombie_component.is_zombie(1), "MatchController should initialize Zombie mode", failures)
	mc.step_tick()


func run() -> Array[String]:
	var failures: Array[String] = []
	_test_zombie_mode(failures)
	_test_iam_boss_mode(failures)
	_test_snowball_modes(failures)
	_test_captain_flag_survival_hedgehog(failures)
	_test_bula_clover_kart_rabbit_wriggle(failures)
	_test_confused_fight_and_match_controller(failures)
	return failures
