# @orig_class: CNpcCollideStrategy
# @orig_class: CBasicMonCollider
# @orig_class: CAttackMonCollider
# @orig_class: CBlueMonCollider
# @orig_class: CBounceMonCollider
# @orig_class: CIceMonCollider
# @orig_class: CMiniGolemCollider
# @orig_class: CEggMonCollider
# @orig_class: CMonsterComponent
# @orig_class: CComponentAddOnMonster
# @orig_class: CMonSeason2Component
# @orig_class: CMonSeason2GameStrategy
# @orig_class: CPatternHandlerMonChase
# @orig_class: CNpcTrigger
# @orig_class: CGONpcObject
# @orig_class: CGONpcBasicMon
# @orig_class: CGONpcAttackMon
# @orig_class: CGONpcBlueMon
# @orig_class: CGONpcBounceMon
# @orig_class: CGONpcIceMon
# @orig_class: CGONpcGolemMon
# @orig_class: CGONpcMiniGolemMon
# @orig_class: CGONpcMonEgg
# @orig_class: CGONpcRobotMon
# @orig_class: CGONpcTurtleMon
# @orig_class: CGONpcSharkMon
# @orig_class: CGONpcMonSeason2BasicMon
# @orig_class: CGONpcMonSeason2FireMon
# @orig_class: CGONpcMonSeason2SandKing
# @orig_class: CGOAINpcBasicMon
# @orig_class: CMonSeason2HpUI
# @orig_class: CMonSeasonBossHP
# @orig_class: CGOMonS2BossIn
# @orig_class: CGOMonS2ReadyImage
# @orig_class: CGOMonS2FinalReadyImage
# @orig_class: CGOMonS2SkillThrowNuclearEffect
# @orig_class: CMonSeason2NpcMissile
# @orig_class: CMonSeason2PlayerMissile
# @orig_class: CGOMonSeason2PlayerMissile
# @orig_class: CGOGolemStone
# @orig_class: CComponentAddOnSkill
# @orig_class: CSkillCharacter
# @orig_class: CRpgSkill
# @orig_class: CRPGSkillChargeDash
# @orig_class: CRPGSkillConfuse
# @orig_class: CRPGSkillDefenseUp
# @orig_class: CRPGSkillDodge
# @orig_class: CRPGSkillPowerUp
# @orig_class: CRPGSkillBigSnowBall
# @orig_class: CGOSkillContinueEffect
class_name TestMonstersBossesAndSkills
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
	grid.set_cell(4, 2, MapEnums.ETileType.TILE_BOX)
	return grid


func _make_bomber(stage: GameStage, grid: TileGrid, col: int, row: int, slot: int) -> GOBomber:
	var b: GOBomber = GOBomber.new(stage)
	b.reset_attrs()
	b.player_slot = slot
	b.team_color = GameplayEnums.ETeamColor.TEAM_RED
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
	var p1: GOBomber = _make_bomber(stage, grid, 2, 2, 0)
	var p2: GOBomber = _make_bomber(stage, grid, 6, 6, 1)

	# 1. Collide strategies & Trigger.
	var basic_col: BasicMonCollider = BasicMonCollider.new()
	var atk_col: AttackMonCollider = AttackMonCollider.new()
	var blue_col: BlueMonCollider = BlueMonCollider.new()
	var bounce_col: BounceMonCollider = BounceMonCollider.new()
	var ice_col: IceMonCollider = IceMonCollider.new()
	var mg_col: MiniGolemCollider = MiniGolemCollider.new()
	var egg_col: EggMonCollider = EggMonCollider.new()
	_check(not basic_col.can_enter_cell(grid, 4, 2) and blue_col.can_enter_cell(grid, 4, 2), "BlueMonCollider phases through boxes unlike BasicMonCollider", failures)
	_check(atk_col.resolve_bomber_contact(p1) == NpcCollideStrategy.ACT_KILL_PLAYER, "AttackMonCollider kills on contact", failures)
	_check(ice_col.resolve_bomber_contact(p1) == NpcCollideStrategy.ACT_FREEZE_PLAYER, "IceMonCollider freezes on contact", failures)
	_check(bounce_col.ignore_bombs and mg_col.ignore_boxes and egg_col.contact_action == NpcCollideStrategy.ACT_NONE, "Bounce/MiniGolem/Egg colliders configured", failures)

	var trig: NpcTrigger = NpcTrigger.new(1, Vector2i(3, 2), 2, 2)
	_check(trig.check_proximity(p1) and not trig.check_proximity(p1), "NpcTrigger fires once on proximity", failures)

	# 2. Monster roster & boss mechanics.
	var basic_m: GONpcBasicMon = GONpcBasicMon.new(1)
	basic_m.spawn_at_cell(5, 2)
	basic_m.step_basic(grid, [p1])
	_check(basic_m.is_valid, "GONpcBasicMon steps cleanly", failures)

	var atk_m: GONpcAttackMon = GONpcAttackMon.new(2)
	atk_m.spawn_at_cell(5, 3)
	var spd_before: float = atk_m.move_speed
	atk_m.trigger_charge()
	_check(atk_m.move_speed > spd_before, "GONpcAttackMon charge boosts speed", failures)

	var blue_m: GONpcBlueMon = GONpcBlueMon.new(3)
	_check(blue_m.can_phase_box(), "GONpcBlueMon phases boxes", failures)

	var bounce_m: GONpcBounceMon = GONpcBounceMon.new(4)
	bounce_m.move_dir = GOBomberBase.DIR_LEFT
	_check(bounce_m.bounce_reverse() == GOBomberBase.DIR_RIGHT, "GONpcBounceMon reverses direction", failures)

	var ice_m: GONpcIceMon = GONpcIceMon.new(5)
	var ib: GOIceBubble = ice_m.freeze_bomber(p2)
	_check(ib != null and ib.is_valid, "GONpcIceMon creates GOIceBubble", failures)

	var golem: GONpcGolemMon = GONpcGolemMon.new(10)
	golem.spawn_at_cell(6, 2)
	# First 2 hits absorbed by shield_hits = 2.
	_check(not golem.take_damage(1), "Golem shield absorbs hit 1", failures)
	golem.invuln_ticks = 0
	_check(not golem.take_damage(1), "Golem shield absorbs hit 2", failures)
	golem.invuln_ticks = 0
	golem.take_damage(1)
	_check(golem.hp == 11, "Golem takes HP damage after shield breaks", failures)
	var stone: GOGolemStone = golem.throw_golem_stone(2, 2)
	_check(stone != null and stone.is_valid, "GONpcGolemMon throws GOGolemStone", failures)

	var mini_g: GONpcMiniGolemMon = GONpcMiniGolemMon.new(11)
	_check(mini_g.smash_box(grid, 4, 2) and not grid.is_box_blocked(4, 2), "GONpcMiniGolemMon smashes box tile", failures)

	var egg: GONpcMonEgg = GONpcMonEgg.new(12, 1)
	egg.spawn_at_cell(3, 3)
	var hatched_mon: GONpcBasicMon = egg.step_hatch()
	_check(hatched_mon != null and egg.hatched, "GONpcMonEgg hatches GONpcBasicMon", failures)

	var robot: GONpcRobotMon = GONpcRobotMon.new(13)
	robot.spawn_at_cell(4, 4)
	var r_mis: MonSeason2NpcMissile = robot.fire_missile(GOBomberBase.DIR_LEFT)
	_check(r_mis != null and r_mis.step_missile(grid), "GONpcRobotMon fires MonSeason2NpcMissile", failures)

	var turtle: GONpcTurtleMon = GONpcTurtleMon.new(14)
	turtle.toggle_shell(true)
	_check(turtle.shell_active and turtle.addon.shield_hits == 1, "GONpcTurtleMon activates shell guard", failures)

	var shark: GONpcSharkMon = GONpcSharkMon.new(15)
	shark.activate_fin_dash()
	_check(shark.move_speed == shark.dash_speed, "GONpcSharkMon activates fin dash", failures)

	var s2_basic: GONpcMonSeason2BasicMon = GONpcMonSeason2BasicMon.new(20)
	_check(s2_basic.get_wave_score() == 150, "GONpcMonSeason2BasicMon wave score", failures)

	var s2_fire: GONpcMonSeason2FireMon = GONpcMonSeason2FireMon.new(21)
	s2_fire.spawn_at_cell(3, 5)
	_check(s2_fire.cast_fire_line(GOBomberBase.DIR_RIGHT).size() == 3, "GONpcMonSeason2FireMon casts 3-tile fire line", failures)

	var sand_king: GONpcMonSeason2SandKing = GONpcMonSeason2SandKing.new(30)
	sand_king.spawn_at_cell(6, 5)
	var nuke: GOMonS2SkillThrowNuclearEffect = sand_king.cast_sand_nuclear(2, 2)
	_check(nuke != null and nuke.is_valid, "GONpcMonSeason2SandKing casts nuclear AoE", failures)
	nuke.impact_countdown = 1
	_check(nuke.step_nuclear().size() == 13 and nuke.detonated, "GOMonS2SkillThrowNuclearEffect detonates diamond AoE", failures)

	var ai_mon: GOAINpcBasicMon = GOAINpcBasicMon.new(40)
	ai_mon.spawn_at_cell(2, 5)
	_check(ai_mon.step_with_adapter(grid, [p1]) == GOBomberBase.DIR_UP, "GOAINpcBasicMon steers toward player via AIMonsterAdapter", failures)

	# 3. MonsterComponent, MonSeason2Component, BossHP, HpUI, Strategy & PlayerMissile.
	var s2_comp: MonSeason2Component = MonSeason2Component.new()
	s2_comp.start_wave(3)
	_check(s2_comp.is_boss_wave() and s2_comp.boss_in_banner.is_valid and s2_comp.final_ready_banner.is_valid, "MonSeason2Component triggers final boss banners", failures)
	s2_comp.monster_comp.spawn_monster(sand_king)
	_check(s2_comp.monster_comp.boss_hp_bar.visible and s2_comp.monster_comp.boss_hp_bar.max_hp == 20, "MonSeasonBossHP binds SandKing HP", failures)
	s2_comp.hp_ui.set_hp(2, 3)
	_check(absf(s2_comp.hp_ui.get_ratio() - (2.0 / 3.0)) < 0.01, "MonSeason2HpUI tracks party HP ratio", failures)
	s2_comp.step_banners()

	var s2_strat: MonSeason2GameStrategy = MonSeason2GameStrategy.new()
	_check(s2_strat.evaluate_pve_outcome(1, 0, true, 50000) == GameplayEnums.EGameResult.RESULT_WIN, "MonSeason2GameStrategy returns WIN on final boss clear", failures)

	var p_mis: GOMonSeason2PlayerMissile = GOMonSeason2PlayerMissile.new()
	p_mis.launch(0, 2, 5, GOBomberBase.DIR_RIGHT, 2, 6)
	_check(p_mis.step_with_trail(grid) and p_mis.trail_ticks == 1, "GOMonSeason2PlayerMissile flies with trail", failures)

	# 4. Skills: SkillCharacter, ComponentAddOnSkill & all 6 RPG skills + ContinueEffect.
	var sk_char: SkillCharacter = SkillCharacter.new(0, 0)
	sk_char.skill_addon.equip_skill(RPGSkillChargeDash.new())
	sk_char.skill_addon.equip_skill(RPGSkillConfuse.new())
	sk_char.skill_addon.equip_skill(RPGSkillDefenseUp.new())
	sk_char.skill_addon.equip_skill(RPGSkillDodge.new())
	sk_char.skill_addon.equip_skill(RPGSkillPowerUp.new())
	var snow_sk: RPGSkillBigSnowBall = RPGSkillBigSnowBall.new()
	sk_char.skill_addon.equip_skill(snow_sk)

	_check(sk_char.use_skill_with_sp(0, 15, p1) and int(p1.buff_timers.get("charge_dash", 0)) > 0, "RPGSkillChargeDash activates", failures)
	_check(sk_char.use_skill_with_sp(1, 15, p1, p2) and int(p2.buff_timers.get("reverse_curse", 0)) > 0, "RPGSkillConfuse debuffs target", failures)
	_check(sk_char.use_skill_with_sp(2, 15, p1) and int(p1.buff_timers.get("shield", 0)) > 0, "RPGSkillDefenseUp grants shield", failures)
	_check(sk_char.use_skill_with_sp(3, 15, p1) and p1.invuln_timer > 0, "RPGSkillDodge grants invulnerability", failures)
	_check(sk_char.use_skill_with_sp(4, 15, p1) and int(p1.buff_timers.get("power_up", 0)) > 0, "RPGSkillPowerUp grants power_up", failures)
	_check(sk_char.use_skill_with_sp(5, 15, p1) and snow_sk.last_missile != null, "RPGSkillBigSnowBall launches missile", failures)
	_check(sk_char.sp_current == 10 and sk_char.skill_addon.active_aura.is_valid, "SkillCharacter spends SP and activates GOSkillContinueEffect", failures)
	sk_char.skill_addon.step_all(p1)
	sk_char.regen_sp(5)
	_check(sk_char.sp_current == 15, "SkillCharacter regenerates SP", failures)

	return failures
