# @orig_class: CNpcCollideStrategy
# @orig_class: CBasicMonCollider
# @orig_class: CAttackMonCollider
# @orig_class: CBlueMonCollider
# @orig_class: CBounceMonCollider
# @orig_class: CIceMonCollider
# @orig_class: CMiniGolemCollider
# @orig_class: CEggMonCollider
# @orig_class: CMapScriptStageClear
# @orig_class: CScriptObject
# @orig_class: CStageClearComponent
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

	# 1. Real CNpcCollisionChecker + CNpcCollideStrategy stack & Trigger (ca_part2.c:sub_954148, ca_part1.c:sub_73FA78/sub_73EFFB/sub_73F08F/sub_73FB58/sub_73FBAC).
	var bm_col_test: GONpcBasicMon = GONpcBasicMon.new(900)
	bm_col_test.max_hp = 2
	bm_col_test.hp = 2
	bm_col_test.collision_user = 1
	bm_col_test.collision_size = Vector2i(32, 32)
	bm_col_test.collision_base = Vector2i(4, 4)
	bm_col_test.spawn_at_cell(2, 2) # same tile as p1 -> pixel AABB overlap
	var bm_hits: Array[Dictionary] = bm_col_test.collision_checker.update([p1])
	_check(bm_hits.size() == 1 and str(bm_hits[0].get("kind", "")) == "bomber_collide_npc", "CNpcCollisionChecker + CBasicMonCollider emits bomber_collide_npc on pixel AABB overlap", failures)

	var atk_col_test: GONpcAttackMon = GONpcAttackMon.new(901)
	atk_col_test.max_hp = 2
	atk_col_test.hp = 2
	atk_col_test.collision_user = 1
	atk_col_test.collision_size = Vector2i(32, 32)
	atk_col_test.collision_base = Vector2i(4, 4)
	atk_col_test.spawn_at_cell(2, 2)
	atk_col_test.set_state(32)
	var atk_hits: Array[Dictionary] = atk_col_test.collision_checker.update([p1])
	_check(atk_hits.size() == 1 and str(atk_hits[0].get("kind", "")) == "attack_mon_hit", "CAttackMonCollider intercepts state 32 ahead of CBasicMonCollider", failures)

	var blue_col_test: GONpcBlueMon = GONpcBlueMon.new(902)
	blue_col_test.collision_user = 1
	blue_col_test.spawn_at_cell(2, 2)
	blue_col_test.set_state(15)
	_check(blue_col_test.collision_checker.update([p1]).is_empty(), "CBlueMonCollider skips user collision in phase state 15..16 (sub_73F08F)", failures)
	_check(not NpcCollideStrategy.can_npc_enter_cell(bm_col_test, grid, 4, 2) and NpcCollideStrategy.can_npc_enter_cell(blue_col_test, grid, 4, 2), "BlueMon pass_box=1 phases through boxes unlike BasicMon", failures)

	var ice_col_test: GONpcIceMon = GONpcIceMon.new(903)
	ice_col_test.collision_user = 1
	ice_col_test.spawn_at_cell(2, 2)
	ice_col_test.set_state(19)
	_check(ice_col_test.collision_checker.update([p1]).is_empty(), "CIceMonCollider blocks user collision in state 19 (sub_73FB58)", failures)
	ice_col_test.set_state(20)
	var ice_hits: Array[Dictionary] = ice_col_test.collision_checker.update([p1])
	_check(ice_hits.size() == 1 and str(ice_hits[0].get("kind", "")) == "ice_mon_special", "CIceMonCollider handles state 20..21 special hit (sub_73FBAC)", failures)

	var egg_col_test: GONpcMonEgg = GONpcMonEgg.new(904, 10)
	egg_col_test.collision_user = 1
	egg_col_test.spawn_at_cell(2, 2)
	egg_col_test.set_state(11)
	_check(egg_col_test.collision_checker.update([p1]).is_empty(), "CEggMonCollider blocks user collision in state 11 (sub_73F2AA)", failures)

	var trig: NpcTrigger = NpcTrigger.new(1, Vector2i(3, 2), 2, 2)
	_check(trig.check_proximity(p1) and not trig.check_proximity(p1), "NpcTrigger fires once on proximity", failures)

	# 2. CPlayMap::sub_72BD92 + StageClearScriptParser + fx/MapScriptTemplate (MonInfo_* + MonAction_*) flow.
	var templates: Dictionary = {
		"fx/MapScriptTemplate/MonInfo_00_MonGolem_00/data.xml":
			"<MonInfo><InitInfo type=\"NpcGolemMon\" image=\"Game/MonGolem\" boss=\"1\" life=\"Max=2000,Anger=400,gageBar=1\" damage=\"1\" damageInterval=\"300\" defaultSpeed=\"2\" firePos=\"Left=1,Top=2,Right=3,Bottom=4\"/><MonLevel value=\"1\"><Difficulty value=\"0\"><InitInfo life=\"Max=1000,Anger=350,gageBar=1\"/></Difficulty><Difficulty value=\"1\"><InitInfo life=\"Max=2000,Anger=790,gageBar=1\"/></Difficulty></MonLevel></MonInfo>",
		"fx/MapScriptTemplate/MonAction_00_MonGolem_00/data.xml":
			"<MonAction><Triggers timeRelative=\"1\"><Time until=\"-1\"><Trigger type=\"default\" actionList=\"100\"/><Trigger type=\"bossDamaged\" actionList=\"600\"/><Trigger type=\"bossAnger\" actionList=\"601\"/></Time></Triggers><ActionLists><ActionList name=\"100\"><Action name=\"wait\"/></ActionList><ActionList name=\"600\" next=\"100\"><Action name=\"chase\"/></ActionList><ActionList name=\"601\" next=\"100\"><Action name=\"playAnim\"/></ActionList></ActionLists></MonAction>",
	}
	var stage_xml: String = "<MapScript><StageClearScript><CustomTriggerTable><CustomTrigger triggerType=\"golemSpecial\" eventCode=\"2\"/></CustomTriggerTable><ScriptObjectTemplates difficulty=\"0,1\"><ScriptObjectTemplate monInfo=\"MonInfo_00_MonGolem_00\" monAction=\"MonAction_00_MonGolem_00\"><InitInfo pos=\"6,2\" fromStart=\"1\"/></ScriptObjectTemplate></ScriptObjectTemplates></StageClearScript></MapScript>"
	var sc_map := MapScriptStageClear.new()
	sc_map.parser.file_reader = func(p: String) -> String: return str(templates.get(p, ""))
	var spawned: int = sc_map.load_from_xml(stage_xml, null, 1, 1, "", 10)
	_check(spawned == 1, "MapScriptStageClear spawns 1 boss from ScriptObjectTemplates", failures)
	_check(sc_map.parser.resolve_trigger_type_id("bossAnger") == 9, "StageClearScriptParser resolves built-in bossAnger == 9 (sub_497A42)", failures)
	_check(sc_map.parser.resolve_trigger_type_id("golemSpecial") == 31, "StageClearScriptParser maps custom trigger eventCode 2 -> 29 + 2 == 31", failures)

	var golem: GONpcGolemMon = sc_map.find_boss_script_object() as GONpcGolemMon
	_check(golem != null and golem is GONpcAttackMon and golem is GONpcBasicMon, "CMapScriptStageClear::sub_753AC9 finds GONpcGolemMon extending GONpcAttackMon -> GONpcBasicMon", failures)
	if golem != null:
		_check(golem.max_hp == 2000 and golem.anger_hp == 790, "MonInfo <MonLevel=1><Difficulty=1> overrides boss Max=2000 Anger=790", failures)
		_check(golem.pos_x == 240 and golem.pos_y == 119, "InitInfo pos=(6,2) computes pixel pos (40*6, 40*2+39) per sub_49A760", failures)
		_check(golem.damage_interval_ticks == 10, "damageInterval=300ms converts to 300/30 == 10 ticks per sub_75EF83", failures)
		_check(golem.gage_bar_width == 82 and golem.fire_pos == Vector4i(1, 2, 3, 4), "CGONpcAttackMon::sub_75BD63 sets gageBar width 82 & firePos", failures)
		_check(golem.script_obj.time_relative_base_ms == 300, "CScriptObject::sub_7E09E4 records timeRelative base = 30 * tick", failures)
		golem.take_damage(1211) # hp -> 789 (< 790 anger_hp)
		_check(golem.hp == 789 and golem.script_obj.active_action_list_name == "601", "Taking damage below anger_hp dispatches bossAnger -> ActionList 601", failures)
		var stone: GOGolemStone = golem.spawn_golem_stone(2, 2)
		_check(stone != null and stone.is_valid and golem.peek_pending_stone() == stone, "GONpcGolemMon spawns & queues GOGolemStone", failures)

	# 3. Monster roster & authentic CGONpcMonSeason2SandKing methods.
	var basic_m: GONpcBasicMon = GONpcBasicMon.new(1)
	basic_m.max_hp = 2
	basic_m.hp = 2
	basic_m.spawn_at_cell(5, 2)
	basic_m.step_basic(grid, [p1])
	_check(basic_m.is_valid, "GONpcBasicMon steps cleanly", failures)

	var atk_m: GONpcAttackMon = GONpcAttackMon.new(2)
	_check(atk_m is GONpcBasicMon, "GONpcAttackMon inherits GONpcBasicMon per sub_75AD93", failures)

	var blue_m: GONpcBlueMon = GONpcBlueMon.new(3)
	_check(blue_m.can_phase_box(), "GONpcBlueMon phases boxes", failures)

	var bounce_m: GONpcBounceMon = GONpcBounceMon.new(4)
	bounce_m.move_dir = GOBomberBase.DIR_LEFT
	_check(bounce_m.bounce_reverse() == GOBomberBase.DIR_RIGHT, "GONpcBounceMon reverses direction", failures)

	var ice_m: GONpcIceMon = GONpcIceMon.new(5)
	var ib: GOIceBubble = ice_m.freeze_bomber(p2)
	_check(ib != null and ib.is_valid, "GONpcIceMon creates GOIceBubble", failures)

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
	_check(turtle.shell_active and turtle.move_speed == 0.0, "GONpcTurtleMon activates shell stop", failures)

	var shark: GONpcSharkMon = GONpcSharkMon.new(15)
	shark.activate_fin_dash()
	_check(shark.move_speed == shark.dash_speed, "GONpcSharkMon activates fin dash", failures)

	var s2_basic: GONpcMonSeason2BasicMon = GONpcMonSeason2BasicMon.new(20)
	_check(s2_basic.get_wave_score() == 150, "GONpcMonSeason2BasicMon wave score", failures)

	var s2_fire: GONpcMonSeason2FireMon = GONpcMonSeason2FireMon.new(21)
	s2_fire.spawn_at_cell(3, 5)
	_check(s2_fire.cast_fire_line(GOBomberBase.DIR_RIGHT).size() == 3, "GONpcMonSeason2FireMon casts 3-tile fire line", failures)

	var sand_king: GONpcMonSeason2SandKing = GONpcMonSeason2SandKing.new(30)
	sand_king.max_hp = 500
	sand_king.hp = 500
	sand_king.anger_hp = 150
	sand_king.spawn_at_cell(6, 5)
	_check(sand_king.handle_action_case(25) and not sand_king.handle_action_case(99), "CGONpcMonSeason2SandKing::sub_7DA13E dispatches cases 25/26/37/38", failures)
	var cd_roll: int = sand_king.roll_random_cooldown(100, 12)
	_check(cd_roll == 7, "CGONpcMonSeason2SandKing::sub_7DA193 computes rand%5+5 (12%5+5==7)", failures)
	sand_king.on_sand_king_state_change(43)
	_check(sand_king.state_43_timer_ticks == 333, "CGONpcMonSeason2SandKing::sub_7DA3EA sets timer=333 for state 43", failures)
	var nuke: GOMonS2SkillThrowNuclearEffect = sand_king.spawn_nuclear_effect(2, 2)
	_check(nuke != null and nuke.is_valid, "GONpcMonSeason2SandKing spawns nuclear AoE", failures)
	nuke.impact_countdown = 1
	_check(nuke.step_nuclear().size() == 13 and nuke.detonated, "GOMonS2SkillThrowNuclearEffect detonates diamond AoE", failures)

	var ai_mon: GOAINpcBasicMon = GOAINpcBasicMon.new(40)
	ai_mon.spawn_at_cell(2, 5)
	_check(ai_mon.step_with_adapter(grid, [p1]) == GOBomberBase.DIR_UP, "GOAINpcBasicMon steers toward player via AIMonsterAdapter", failures)

	# 4. CStageClearComponent, CMonSeason2Component, CComponentAddOnMonster, CMonSeasonBossHP, Banners & Strategy.
	var sc_comp := StageClearComponent.new()
	_check(sc_comp is MonsterComponent and sc_comp is GameComponent, "StageClearComponent inherits MonsterComponent -> GameComponent", failures)
	_check(StageClearComponent.compute_time_limit_ms(0) == 120000 and StageClearComponent.compute_time_limit_ms(244) == 600000 and StageClearComponent.compute_time_limit_ms(247) == 330000, "CStageClearComponent::sub_7563FC exact map type time limits", failures)

	var pmap := PlayMap.new()
	var s2_script := MapScriptStageClear.new()
	s2_script.register_script_object(sand_king)
	pmap.map_scripts.append(s2_script)

	var s2_comp := MonSeason2Component.new(MonSeason2Component.STAGE_TYPE_113)
	_check(s2_comp is MonsterComponent and s2_comp.mode_id == 22, "MonSeason2Component (case 22) inherits MonsterComponent", failures)
	s2_comp.bind_map_script_and_boss_hp(pmap, null)
	s2_comp.init_mon_season2(true, MonSeason2Component.STAGE_TYPE_113, false, 3)
	_check(s2_comp.is_boss_stage() and s2_comp.boss_in_banner.is_valid and s2_comp.final_ready_banner.is_valid, "MonSeason2Component spawns BossIn + FinalReady banners on final stage", failures)
	_check(s2_comp.boss_in_banner.last_sfx_id == 344 and s2_comp.boss_in_banner.pos_x == 900 and s2_comp.boss_in_banner.pos_y == 350, "CGOMonS2BossIn::sub_7DC98A stage 113 pos (900,350) & SFX 344", failures)
	_check(s2_comp.boss_hp_bar != null and s2_comp.boss_hp_bar.visible and s2_comp.boss_hp_bar.max_hp == 500, "CMonSeason2Component::sub_7DB4ED binds CMonSeasonBossHP via CMapScriptStageClear::sub_753AC9", failures)
	_check(s2_comp.boss_hp_bar.boss_icon_key == MonSeasonBossHP.SPRITE_ICON_SANDKING, "CMonSeasonBossHP selects SandKing icon for type 43", failures)
	_check(s2_comp.boss_hp_bar.bar_thresholds == [30, 50, 75, 100], "CMonSeasonBossHP computes 4 bar thresholds [anger*100/max, 50, 75, 100]", failures)
	_check(s2_comp.monster_addon.dispatch_to_npcs(7, 9) == 1 and sand_king.last_addon_event == Vector2i(7, 9), "CComponentAddOnMonster::sub_7BF26E dispatches to live CGONpcObject in CMapScriptStageClear", failures)
	var combo_ev: Dictionary = s2_comp.spawn_combo_glyph(200, 300)
	_check(int(combo_ev["x"]) == 143 and int(combo_ev["y"]) == 230 and int(combo_ev["sfx_id"]) == 229, "CMonsterComponent::sub_7B6090 offsets combo glyph (-57, -70) & SFX 229", failures)

	s2_comp.hp_ui.set_hp(2, 3)
	_check(absf(s2_comp.hp_ui.get_ratio() - (2.0 / 3.0)) < 0.01, "MonSeason2HpUI tracks party HP ratio", failures)
	s2_comp.step_banners()

	var ready_img := GOMonS2ReadyImage.new(113)
	_check(ready_img.draw_pos == Vector2i(229, 89) and ready_img.is_valid, "CGOMonS2ReadyImage::sub_7DCA10 stage 113 pos (229, 89)", failures)

	var s2_strat: MonSeason2GameStrategy = MonSeason2GameStrategy.new()
	_check(s2_strat.time_limit_ms == 300000, "MonSeason2GameStrategy time_limit_ms == 300000 ms (sub_7DB74D)", failures)
	_check(s2_strat.evaluate_pve_outcome(1, 0, true, 50000) == GameplayEnums.EGameResult.RESULT_WIN, "MonSeason2GameStrategy returns WIN on final boss clear", failures)

	var p_mis: GOMonSeason2PlayerMissile = GOMonSeason2PlayerMissile.new()
	p_mis.launch(0, 2, 5, GOBomberBase.DIR_RIGHT, 2, 6)
	_check(p_mis.step_with_trail(grid) and p_mis.trail_ticks == 1, "GOMonSeason2PlayerMissile flies with trail", failures)

	# 5. Skills: SkillCharacter, ComponentAddOnSkill & all 6 RPG skills + ContinueEffect.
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
