# @orig_class: CGameContext
# @orig_class: CGameEvent
# @orig_class: CGamePlayMap
# @orig_class: CGameSessionSlot
# @orig_class: CGameSlot
# @orig_class: CGameSlotAutoEmotion
# @orig_class: CGameSlotFanfare
# @orig_class: CGameWnd
# @orig_class: CGameMiniMapWnd
# @orig_class: CMiniMapUI
# @orig_class: CGameObjectTemplateLib
# @orig_class: CGameStrategy
# @orig_class: CGameOptionDlg
# @orig_class: CGameResultRewardDlg
# @orig_class: CGODisplay
# @orig_class: CGODisplayItem
# @orig_class: CGOStartGlyph
# @orig_class: CGOHurryUpGlyph
# @orig_class: CGOLoseGlyph
# @orig_class: CGODrawGlyph
# @orig_class: CGOPerfectGlyph
# @orig_class: CGOStageStartGlyph
# @orig_class: CGOStageClearGlyph
# @orig_class: CGOStageChangeGlyph
# @orig_class: CGOComboGlyphEffect
# @orig_class: CGOKillGlyphEffect
# @orig_class: CGOGameId
# @orig_class: CGOIdTag
# @orig_class: CGOGuildTag
# @orig_class: CGOUserTitleTag
# @orig_class: CGOBubble
# @orig_class: CGOBubbleObject
# @orig_class: CGOIceBubble
# @orig_class: CGODart
# @orig_class: CGOFlame
# @orig_class: CGOObstacleGum
# @orig_class: CGOObstacleTrap
# @orig_class: CGOObstacleTrapV
# @orig_class: CGOObstacleLaser
# @orig_class: CGOObstacleLaser1
# @orig_class: CGOObstacleLaser2
# @orig_class: CGOBodyEffect
# @orig_class: CGOBodyEffectImpl
# @orig_class: CGODamageEffect
# @orig_class: CGODust
# @orig_class: CGOFootprint
# @orig_class: CGOKickedObjectEffect
# @orig_class: CGOSimpleShowEffect
class_name TestHudAndBattleFx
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
	b.team_color = GameplayEnums.ETeamColor.TEAM_RED if slot == 0 else GameplayEnums.ETeamColor.TEAM_BLUE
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
	var p2: GOBomber = _make_bomber(stage, grid, 5, 5, 1)

	# 1. GameContext, GameEvent, GamePlayMap, GameSessionSlot, GameStrategy, TemplateLib.
	var gctx: GameContext = GameContext.new()
	gctx.reset(GameplayEnums.EGameMode.MODE_NORMAL, "Village10", 35000)
	var s0: GameSessionSlot = GameSessionSlot.new(0, "P1", p1.team_color, 0, false)
	gctx.register_slot(s0)
	s0.record_kill()
	s0.record_rescue()
	_check(s0.score == 150 and gctx.get_slot(0) == s0, "GameSessionSlot records kills/rescues/score", failures)
	_check(gctx.step_clock(6000), "GameContext triggers hurry-up under 30s remaining", failures)
	gctx.push_event({"type": "hurry_up", "actor_slot": -1, "target_slot": -1, "payload": {"rem": 29000}, "tick": 1})
	_check(gctx.drain_events().size() == 1, "GameContext drains local-server event queue", failures)
	var gev: GameEvent = GameEvent.new()
	_check(gev.event_type == -1 and gev.get_event_type() == -1 and gev.target_name == "", "GameEvent matches sub_9B9C97/sub_9B9C93 defaults", failures)
	gev.dispose()

	var pmap: GamePlayMap = GamePlayMap.new()
	pmap.bind_tile_grid("Village10", grid, "BGM/Village")
	_check(pmap.total_boxes_initial == 1 and pmap.get_pixel_size() == Vector2i(360, 360), "GamePlayMap snapshots grid bounds & boxes", failures)

	var strat: GameStrategy = GameStrategy.new()
	strat.dispose()
	var nstrat: NormalGameStrategy = NormalGameStrategy.new(0, 1)
	_check(nstrat.super_fighter_variant == 0 and nstrat.portrait_slots.size() == 12, "NormalGameStrategy initializes variant and 12 portrait slots (sub_7E9613)", failures)
	var cf_strat: ConfusedFightGameStrategy = ConfusedFightGameStrategy.new(1)
	_check(cf_strat is NormalGameStrategy and cf_strat.portrait_coords.size() == 12 and cf_strat.portrait_coords[0] == Vector2i(661, 41), "ConfusedFightGameStrategy inherits NormalGameStrategy with 12-slot coords (sub_7E68DF)", failures)
	_check(cf_strat.get_exit_alert_key() == "ConfusedFight_ExitAlert", "ConfusedFightGameStrategy returns exit alert key (sub_7E6C02)", failures)

	var tlib: GameObjectTemplateLib = GameObjectTemplateLib.new()
	tlib.register_template("Character/C00_A", 10, [])
	_check(tlib.has_template("Character/C00_A") and tlib.count() == 1, "GameObjectTemplateLib registers templates", failures)

	# 2. GameWnd, GameSlot, AutoEmotion, Fanfare, MiniMapWnd, MiniMapUI, Displays & Glyphs.
	var gwnd: GameWnd = GameWnd.new()
	gwnd.init_for_match(2, grid.cols, grid.rows, 60000)
	p1.trap_bubble_state = 0
	gwnd.step_hud([p1, p2], [{"max_bombs": 2, "bomb_power": 3, "needles": 1}, {}], [], [{"col": 3, "row": 3, "item_code": AssetEnums.EItemCode.ITEM_FIRE}], 55000)
	_check(gwnd.slots[0].auto_emotion.current_emotion == GameSlotAutoEmotion.EMO_PANIC, "GameSlot triggers PANIC emotion on trap", failures)
	_check(gwnd.active_item_display.quantity == 1, "GODisplayItem reflects needle quantity", failures)
	_check(gwnd.minimap_wnd.markers.size() == 3, "GameMiniMapWnd projects bombers and items", failures)
	gwnd.on_hurry_up()
	_check(gwnd.hurry_up_glyph.is_valid, "GOHurryUpGlyph activates on hurry-up", failures)
	gwnd.on_kill(0, 2)
	_check(gwnd.kill_glyph.is_valid and gwnd.combo_glyph.combo_count == 2, "Kill and Combo glyphs activate", failures)
	gwnd.on_match_result(GameplayEnums.EGameResult.RESULT_WIN, true)
	_check(gwnd.perfect_glyph.is_valid and gwnd.slots[0].fanfare.active, "PerfectGlyph and SlotFanfare trigger on flawless win", failures)

	var disp: GODisplay = GODisplay.new("SCORE", true)
	disp.set_value(500)
	_check(disp.numeric_value == 500 and disp.step_display(), "GODisplay updates numeric value", failures)

	var st_start: GOStageStartGlyph = GOStageStartGlyph.new()
	var st_clear: GOStageClearGlyph = GOStageClearGlyph.new()
	var st_chg: GOStageChangeGlyph = GOStageChangeGlyph.new()
	st_start.play_stage_start(1, 2)
	st_clear.play_stage_clear(1, 2)
	st_chg.play_transition(1, 2, 2)
	_check(st_start.step_glyph() and st_clear.step_glyph() and st_chg.step_glyph(), "Stage start/clear/change glyphs animate", failures)

	# Boss / StageClear transition & start-ready parity (sub_586F9B, sub_5870B0, sub_587987, sub_756621, sub_7560FB, sub_44891D, sub_4494D0)
	_check(GOStageChangeGlyph.resolve_sprite_for_map(248) == "Effect/StageChangeMonSeal" and GOStageChangeGlyph.resolve_sprite_for_map(249) == "Effect/StageChangeMonBig" and GOStageChangeGlyph.resolve_sprite_for_map(999) == "Effect/StageChangeMonster", "CGOStageChangeGlyph map sprite table (sub_586F9B)", failures)
	var chg_249 := GOStageChangeGlyph.new()
	chg_249.init_for_map(249)
	_check(chg_249.draw_x == 146 and chg_249.draw_y == 99 and chg_249.glyph_state == 2, "CGOStageChangeGlyph map 249 starts at (146,99) state 2", failures)
	chg_249.step_glyph() # state 2 -> 3, SFX 126
	_check(chg_249.sound_played and chg_249.glyph_state == 3, "CGOStageChangeGlyph state 2 triggers SFX 126 -> state 3", failures)
	for _t: int in range(61):
		chg_249.step_glyph()
	_check(chg_249.child_x == 96, "CGOStageChangeGlyph slides child_x -= 50 at tick 61", failures)
	for _t: int in range(30):
		chg_249.step_glyph()
	_check(not chg_249.is_valid, "CGOStageChangeGlyph invalid after tick 90", failures)

	var all_clear := GOAllClearGlyph.new()
	all_clear.play_all_clear()
	_check(all_clear.child_slots.size() == 13 and all_clear.child_slots[0]["sprite"] == "Effect/All" and all_clear.child_slots[5]["sprite"] == "Effect/ClearAll", "CGOAllClearGlyph 13-slot layout (sub_587987/sub_587AF8)", failures)
	all_clear.step_glyph()
	_check(all_clear.sound_played, "CGOAllClearGlyph plays SFX 173 on first tick", failures)

	var sc_boss := StageClearComponent.new()
	sc_boss.init_stage_clear(108, false, 0, false)
	var g108: Array[GameObject] = sc_boss.spawn_stage_start_glyphs(108)
	_check(g108.size() == 2 and g108[0] is GOStageStartGlyph and g108[1] is StageClearGolemGuide, "CStageClearComponent map 108 stage 0 spawns StageStart + GolemGuide", failures)
	_check(sc_boss.spawn_stage_clear_glyph() is GOStageClearGlyph, "CStageClearComponent non-final spawns GOStageClearGlyph", failures)
	var sc_chg: GOStageChangeGlyph = sc_boss.spawn_stage_change_glyph(108, 1, true)
	_check(sc_chg.sprite_key == "Effect/StageChangeMonGolem" and sc_boss.is_final_stage, "CStageClearComponent::sub_755898 spawns GOStageChangeGlyph", failures)
	_check(sc_boss.spawn_stage_clear_glyph() is GOAllClearGlyph, "CStageClearComponent final spawns GOAllClearGlyph", failures)

	var sc_s0 := StageClearComponent.new()
	sc_s0.init_stage_clear(116, false, 0, false)
	_check(sc_s0.spawn_stage_start_glyphs(116)[0] is StartReadySnowyChampImage, "SnowyChamp map spawns StartReadySnowyChampImage", failures)
	_check(sc_s0.spawn_stage_start_glyphs(124)[0] is StartReadySeaChampImage, "SeaChamp map spawns StartReadySeaChampImage", failures)
	_check(sc_s0.spawn_stage_start_glyphs(133)[0] is StartReadyBnbOlympicImage, "BnbOlympic map spawns StartReadyBnbOlympicImage", failures)
	var r247: StartReadyImage = sc_s0.spawn_stage_start_glyphs(247)[0] as StartReadyImage
	_check(r247 != null and r247.draw_x == 129 and r247.draw_y == 134 and r247.sound_id == 311, "Map 247 spawns StartReadyImage (129,134,sfx=311)", failures)
	for _t: int in range(134):
		r247.step_ready()
	_check(not r247.is_valid, "StartReadyImage invalid after >133 ticks", failures)

	var sb := SnowBearComponent.new()
	var sb_start: Array[GameObject] = sb.spawn_stage_start_glyphs(2)
	_check(sb_start.size() == 2 and sb_start[0] is GOStageStartGlyph and sb_start[1] is StartReadySnowBearImage and (sb_start[1] as StartReadySnowBearImage).sprite_key == "StageClear/StageChangeMonSnow_02", "CSnowBearComponent::sub_44891D spawns StageStart + SnowBearImage", failures)
	sb.is_final_stage = true
	_check(sb.spawn_stage_clear_glyph() is GOAllClearGlyph, "CSnowBearComponent::sub_4494D0 final spawns GOAllClearGlyph", failures)

	var gid: GOGameId = GOGameId.new(0, "P1")
	var idtag: GOIdTag = GOIdTag.new("Hero", 1)
	var gtag: GOGuildTag = GOGuildTag.new("CAPro", 3)
	var utag: GOUserTitleTag = GOUserTitleTag.new(5, "Champion")
	gid.follow_bomber(p1)
	idtag.bind_to_bomber(p1)
	gtag.follow_pos(p1.pos_x, p1.pos_y)
	utag.follow_pos(p1.pos_x, p1.pos_y)
	_check(gid.is_valid and idtag.is_valid and gtag.is_valid and utag.is_valid, "Overhead ID/Guild/Title tags follow bomber", failures)

	# 3. Dialogs: GameOptionDlg & GameResultRewardDlg.
	var opt_dlg: GameOptionDlg = GameOptionDlg.new()
	opt_dlg.open_options()
	opt_dlg.bgm_volume = 50
	var sm: SoundManRenew = SoundManRenew.new()
	opt_dlg.apply_to_audio(sm)
	_check(opt_dlg.is_open and absf(sm.bgm_volume - 0.5) < 0.01, "GameOptionDlg applies volume to SoundManRenew", failures)

	var rew_dlg: GameResultRewardDlg = GameResultRewardDlg.new(0, {
		"result_code": 0,
		"result_sub_code": 0,
		"player_count": 2,
		"server_rewards": [{"exp": 165, "lucci": 200}, {"exp": 50, "lucci": 60}],
	})
	_check(rew_dlg.open_reward_dialog() and rew_dlg.display_timer_ms == 9000 and rew_dlg.is_open, "GameResultRewardDlg opens with 9000ms timer (sub_6FC976)", failures)
	_check(rew_dlg.slot_display_modes == [1, 1] and rew_dlg.slot_offsets == [0, 4], "GameResultRewardDlg maps result_code=0 and 2-player offsets (sub_6FEB99)", failures)
	_check(int(rew_dlg.server_rewards[0].get("lucci", 0)) == 200, "GameResultRewardDlg copies server reward entry verbatim", failures)

	# 4. Combat objects: GOBubble, GOIceBubble, GOBubbleObject, GODart, GOFlame.
	var bub: GOBubble = GOBubble.new(0, 3)
	bub.attach_to_bomber(p1, 3)
	_check(bub.step_bubble(p1) == 1, "GOBubble steps while trapped", failures)
	bub.rescue()
	_check(bub.is_rescued and not bub.is_valid, "GOBubble rescues cleanly", failures)

	var ice_bub: GOIceBubble = GOIceBubble.new(1, 5)
	ice_bub.attach_to_bomber(p2, 5)
	ice_bub.shatter()
	_check(ice_bub.is_popped and ice_bub.frost_level == 0, "GOIceBubble shatters", failures)

	var bobj: GOBubbleObject = GOBubbleObject.new()
	bobj.spawn_at_cell(3, 3, AssetEnums.EItemCode.ITEM_SHIELD, 20)
	_check(bobj.take_hit() == AssetEnums.EItemCode.ITEM_SHIELD, "GOBubbleObject drops contained item on pop", failures)

	var dart: GODart = GODart.new()
	dart.launch(0, 2, 2, GOBomberBase.DIR_RIGHT, 5)
	var hit_box: bool = false
	for _i in range(12):
		var dc: Vector2i = dart.step_dart(grid)
		if dc == Vector2i(4, 2) and not dart.is_valid:
			hit_box = true
			break
	_check(hit_box, "GODart travels and stops on TILE_BOX at (4,2)", failures)

	var fl: GOFlame = GOFlame.new()
	fl.spawn_flame(2, 2, -1, false, true, 1, 0, 0, -1)
	var center_alive: int = 0
	while fl.step_flame():
		center_alive += 1
	_check(center_alive == 8, "GOFlame center FireC01 finishes in 9 ticks (8 active steps)", failures)

	var fl_wave: GOFlame = GOFlame.new()
	fl_wave.grid_col = 3
	fl_wave.grid_row = 2
	fl_wave.add_flame(15, -2, 0, 12, 2, 0, 0)
	_check(int(fl_wave.get_active_layer()["state"]) == -1 and not fl_wave.prepare_render(true, true), "GOFlame hides negative start_frame wave layer until frame >= 0", failures)
	fl_wave.step_flame()
	_check(int(fl_wave.get_active_layer()["state"]) == -1, "GOFlame still hidden after 1st tick of -2 delay", failures)
	fl_wave.step_flame()
	_check(fl_wave.prepare_render(true, true) and fl_wave.template_name == "Flame/FlameRPGMon" and fl_wave.anim_index == 0, "GOFlame reveals wave layer at frame 0 and switches RPG monster template", failures)
	var fl_char: GOFlame = GOFlame.new()
	fl_char.add_flame(15, 0, 0, 5, 1, 0, 0)
	_check(fl_char.prepare_render(true, true) and fl_char.template_name == "Flame/FlameRPGChar", "GOFlame switches to Flame/FlameRPGChar for team <= 11", failures)
	for _l in range(20):
		fl_wave.add_flame(30, 0, 0, 0, 1, 1, _l)
	_check(fl_wave.layer_count == GOFlame.MAX_LAYERS, "GOFlame caps stack at 15 layers cleanly", failures)
	_check(fl_wave.get_state_frame_count(75) == 20, "GOFlame state 75 FireTimebomb fallback is 20 frames", failures)

	# 4b. Sub_73057B blast shapes (param_82 = 1 single-dir, 2 ring, 4 shaped 1..5) + wave dedup (sub_72AB7A).
	var shape_mc := MatchController.new(AppContext.new())
	shape_mc.tile_grid = TileGrid.new(11, 11)
	var _run_shape := func(p82: int, p85: int, p88: int, p91: int, pwr: int) -> Dictionary:
		shape_mc.flames.clear()
		shape_mc.blasts.clear()
		shape_mc.bombs.clear()
		shape_mc.bomb_fuses.clear()
		shape_mc._active_blast_wave_state.clear()
		shape_mc._active_blast_hole_visited.clear()
		var b := GOBomb.new()
		b.grid_col = 5
		b.grid_row = 5
		b.power = pwr
		b.param_82 = p82
		b.param_85 = p85
		b.param_88 = p88
		b.param_91 = p91
		b.set_valid(true)
		shape_mc.bombs.append(b)
		shape_mc.bomb_fuses.append(0)
		var q: Array[int] = []
		shape_mc._detonate_bomb(0, q, false)
		var cells: Dictionary = {}
		for fl_s: GOFlame in shape_mc.flames:
			cells[Vector2i(fl_s.grid_col, fl_s.grid_row)] = fl_s.layer_count
		return cells
	var sq: Dictionary = _run_shape.call(4, 1, -1, 0, 1)
	_check(sq.size() == 9 and int(sq.get(Vector2i(4, 4), 0)) == 1, "sub_73057B case 1 square power=1 produces 9 cells without dup", failures)
	var dm: Dictionary = _run_shape.call(4, 2, -1, 0, 1)
	_check(dm.size() == 5 and not dm.has(Vector2i(4, 4)), "sub_73057B case 2 diamond<=reach power=1 produces 5 cells", failures)
	var dm2: Dictionary = _run_shape.call(4, 3, -1, 0, 1)
	_check(dm2.size() == 9 and dm2.has(Vector2i(4, 4)), "sub_73057B case 3 diamond<=reach+1 power=1 produces 9 cells", failures)
	var sline: Dictionary = _run_shape.call(4, 4, 2, 0, 2)
	_check(sline.size() == 2 and sline.has(Vector2i(6, 5)) and sline.has(Vector2i(7, 5)) and not sline.has(Vector2i(5, 5)), "sub_73057B case 4 single-dir line right power=2 produces (6,5),(7,5)", failures)
	var crs: Dictionary = _run_shape.call(4, 5, -1, 0, 1)
	_check(crs.size() == 4 and not crs.has(Vector2i(5, 5)), "sub_73057B case 5 cross power=1 produces 4 arms without center", failures)
	var ring: Dictionary = _run_shape.call(2, 0, -1, 1, 1)
	_check(ring.size() == 8 and not ring.has(Vector2i(5, 5)), "sub_73057B param_82=2 ring rad=1 power=1 produces 8 perimeter cells", failures)
	var sray: Dictionary = _run_shape.call(1, 0, 2, 0, 2)
	_check(sray.size() == 3 and sray.has(Vector2i(5, 5)) and sray.has(Vector2i(6, 5)) and sray.has(Vector2i(7, 5)), "sub_73057B param_82=1 single-dir ray right power=2 produces center + 2 cells", failures)

	# 5. Map obstacles: Gum, Trap, TrapV, Laser, Laser1, Laser2.
	p1.trap_bubble_state = -1
	var gum: GOObstacleGum = GOObstacleGum.new()
	gum.place_at(2, 2, 2)
	_check(gum.trigger_on_bomber(p1) and int(p1.buff_timers.get("gum_slow", 0)) > 0, "GOObstacleGum applies gum_slow buff", failures)

	var trap: GOObstacleTrap = GOObstacleTrap.new()
	trap.place_at(2, 2)
	_check(trap.check_trigger(p1) and not trap.armed, "GOObstacleTrap triggers on overlap", failures)
	var trap_v: GOObstacleTrapV = GOObstacleTrapV.new()
	trap_v.place_at(5, 5)
	_check(trap_v.orientation_vertical and trap_v.check_trigger(p2), "GOObstacleTrapV triggers vertically", failures)

	var l1: GOObstacleLaser1 = GOObstacleLaser1.new()
	l1.configure(1, 2, GOBomberBase.DIR_RIGHT, 5, 20, 10)
	_check(l1.step_laser() and l1.get_beam_cells(grid).size() == 3, "GOObstacleLaser1 beam stops at box (4,2)", failures)
	var l2: GOObstacleLaser2 = GOObstacleLaser2.new()
	l2.configure(5, 1, GOBomberBase.DIR_DOWN, 4, 20, 10)
	_check(l2.step_laser() and l2.get_beam_cells(grid).size() == 4, "GOObstacleLaser2 projects vertical beam", failures)

	# 6. Combat visual FX: BodyEffect, BodyEffectImpl, DamageEffect, Dust, Footprint, KickedObjectEffect, SimpleShowEffect.
	var body_fx: GOBodyEffectImpl = GOBodyEffectImpl.new("Shield", 1)
	body_fx.attach(p1, 5)
	_check(body_fx.sync_follow(p1), "GOBodyEffectImpl follows bomber", failures)

	var dmg_fx: GODamageEffect = GODamageEffect.new()
	dmg_fx.spawn(100, 100, 35, true, 3)
	_check(dmg_fx.step_damage() and dmg_fx.pos_y == 99, "GODamageEffect rises each tick", failures)

	var dust: GODust = GODust.new()
	dust.spawn_dust(80, 80, 2)
	var fp: GOFootprint = GOFootprint.new()
	fp.stamp(80, 80, GOBomberBase.DIR_DOWN, 4)
	var kick: GOKickedObjectEffect = GOKickedObjectEffect.new()
	kick.trigger_kick(80, 80, GOBomberBase.DIR_RIGHT, 2)
	var sfx: GOSimpleShowEffect = GOSimpleShowEffect.new("Effect/EatItem")
	sfx.play_at(80, 80, "", 2)
	_check(dust.step_dust() and fp.step_footprint() and fp.get_alpha() < 1.0, "GODust and GOFootprint step & fade", failures)
	_check(kick.step_effect() and sfx.step_effect(), "GOKickedObjectEffect and GOSimpleShowEffect animate", failures)

	var rew_mult_totals: Dictionary = MatchController._compute_local_server_rewards(GameplayEnums.EGameResult.RESULT_WIN, 2, 1, 2.0, 2.0)
	_check(int(rew_mult_totals["total_exp"]) == 330 and int(rew_mult_totals["total_lucci"]) == 400, "MatchController local-server reward helper applies 2x multipliers", failures)

	p1.buff_timers["shield"] = 10
	p1.attach_overhead_icon("Item/ItemClover")
	p1.step_anim()
	var prs: Dictionary = p1.get_render_state(0)
	_check(bool(prs.get("shield_flash", false)) and bool((prs.get("overhead_icon", {}) as Dictionary).get("visible", false)), "GOBomber exposes shield_flash and overhead_icon in render state", failures)

	_test_coins_lucci_tiles_and_moving_fx(failures)
	_test_bomb_trap_interactions(failures)
	_test_item_pickup_and_lucci_fx(failures)
	return failures


func _test_coins_lucci_tiles_and_moving_fx(failures: Array[String]) -> void:
	# A. Verify coin / money-bag / treasure name-to-code and template mappings.
	var c_bronze: int = MatchController._item_name_to_code("LucciBronze")
	var c_silver: int = MatchController._item_name_to_code("LucciSilver")
	var c_gold: int = MatchController._item_name_to_code("LucciGold")
	var p_bronze: int = MatchController._item_name_to_code("LucciPocketBronze")
	var p_silver: int = MatchController._item_name_to_code("LucciPocketSilver")
	var p_gold: int = MatchController._item_name_to_code("LucciPocketGold")
	var t_bronze: int = MatchController._item_name_to_code("Item/TreasureBronze")
	var t_pgold: int = MatchController._item_name_to_code("Item/TreasurePocketGold")
	var cp_pocket: int = MatchController._item_name_to_code("ItemCpPocket")
	_check(c_bronze == AssetEnums.EItemCode.ITEM_COIN_BRONZE and c_silver == AssetEnums.EItemCode.ITEM_COIN_SILVER and c_gold == AssetEnums.EItemCode.ITEM_COIN_GOLD, "MatchController resolves LucciBronze/Silver/Gold codes", failures)
	_check(p_bronze == AssetEnums.EItemCode.ITEM_COIN_POCKET_BRONZE and p_silver == AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER and p_gold == AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD, "MatchController resolves LucciPocketBronze/Silver/Gold codes", failures)
	_check(t_bronze == AssetEnums.EItemCode.ITEM_COIN_BRONZE_TreasureBronze and t_pgold == AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_TreasurePocketGold and cp_pocket == AssetEnums.EItemCode.ITEM_CAPOINT_POCKET, "MatchController resolves Treasure and ItemCpPocket codes", failures)
	_check(MatchController._resolve_item_template_name(c_silver, "LucciSilver") == "Item/Lucci" and MatchController._resolve_item_template_name(p_gold, "LucciPocketGold") == "Item/CoinPocketGold", "Coin and pocket templates resolve distinctly", failures)

	# B. Verify Silver/Gold GOItem preserves default_idle_state after arc landing & loop.
	var coin_s := GOItem.new()
	var lucci_states: Array = [
		{"frames": [{"index": 0, "delay": 1}, {"index": 1, "delay": 1}]},
		{"frames": [{"index": 0, "delay": 1}, {"index": 1, "delay": 1}]},
		{"frames": [{"index": 0, "delay": 1}, {"index": 1, "delay": 1}]},
	]
	coin_s.default_idle_state = 1
	coin_s.spawn_item(null, 0, c_silver, 0, 80, 119, -1, 120, 119, "Item/Lucci", lucci_states, true, -1)
	coin_s.default_idle_state = 1
	for _t in range(15):
		coin_s.step_anim()
	_check(coin_s.state == 1, "GOItem Silver coin lands into default_idle_state == 1", failures)
	for _t2 in range(4):
		coin_s.step_anim()
	_check(coin_s.state == 1, "GOItem Silver coin stays on state 1 across loops", failures)

	# C. Verify TileGrid decodes Lucci fountain hex and MatchController wires GOTileStaticLucci + GOMovingLucciEffect.
	var lucci_hex: String = "01000000010000000100000000000000000000000000000001cccccc500000000f00000005000000000000000000000000000000"
	var decoded_l: Dictionary = TileGrid.decode_tile_info_hex(lucci_hex)
	_check(bool(decoded_l.get("has_lucci_drop", false)) and int(decoded_l.get("bronze_cnt", 0)) == 80 and int(decoded_l.get("silver_cnt", 0)) == 15 and int(decoded_l.get("gold_cnt", 0)) == 5, "TileGrid decodes Lucci pillar drop weights (80/15/5)", failures)

	var app_ctx := AppContext.new()
	var mc := MatchController.new(app_ctx)
	var rows_arr: Array = []
	for rr in range(7):
		var row_cells: Array = []
		for cc in range(7):
			var obj_id: int = 1881 if (cc == 3 and rr == 3) else -1
			row_cells.append({"ground": 1, "object": obj_id})
		rows_arr.append(row_cells)
	var mock_id_map: Dictionary = {
		1: "Tile01_Ground/Ground00",
		1881: "Tile17_Static/Lucci00",
	}
	app_ctx.tile_info_by_name["Tile17_Static/Lucci00"] = decoded_l
	mc.load_map({
		"cols": 7,
		"rows": 7,
		"spawns": [[1, 1], [5, 5]],
		"grid": rows_arr,
	}, mock_id_map, "Bonus01", 1, 777)
	_check(mc.lucci_tiles.has(Vector2i(3, 3)), "MatchController instantiates GOTileStaticLucci for Lucci00 static tiles", failures)
	var lt_obj: GOTileStaticLucci = mc.lucci_tiles.get(Vector2i(3, 3), null) as GOTileStaticLucci
	_check(lt_obj != null and lt_obj.state == 1 and lt_obj.has_lucci_drop, "GOTileStaticLucci starts in ready On state (state == 1)", failures)

	# Simulate a blast cell at (3, 2) adjacent to Lucci pillar (3, 3).
	var chain_q: Array[int] = []
	mc._spawn_blast_cell(3, 2, -1, false, true, chain_q, false, 0)
	_check(lt_obj != null and lt_obj.state == 2 and mc.field_items.size() == 1, "Blast adjacent to GOTileStaticLucci triggers Pang animation and spawns coin arc drop", failures)
	for _k in range(25):
		mc._step_lucci_tiles()
		mc._step_battle_effects()
	_check(lt_obj != null and lt_obj.state == 1, "GOTileStaticLucci cycles back to On state (state == 1)", failures)

	# Walk P1 onto dropped coin cell and verify Lucci balance + GOMovingLucciEffect.
	if not mc.field_items.is_empty():
		var dropped_it: Dictionary = mc.field_items[0]
		var d_anc: Vector2i = TileGrid.grid_to_pixel_anchor(int(dropped_it["col"]), int(dropped_it["row"]))
		var lucci_before: int = app_ctx.item_inventory.lucci_balance
		mc.bombers[0].set_pos(d_anc.x, d_anc.y)
		mc._check_item_pickup_for_bomber(0)
		_check(app_ctx.item_inventory.lucci_balance > lucci_before and mc.moving_lucci_effects.size() == 1, "Picking up dropped coin awards Lucci and launches GOMovingLucciEffect", failures)


func _test_bomb_trap_interactions(failures: Array[String]) -> void:
	var app_ctx := AppContext.new()
	var mc := MatchController.new(app_ctx)
	var rows_arr: Array = []
	for _rr in range(7):
		var row_cells: Array = []
		for _cc in range(7):
			row_cells.append({"ground": 1, "object": -1})
		rows_arr.append(row_cells)
	mc.load_map({
		"cols": 7,
		"rows": 7,
		"spawns": [[1, 1], [5, 5]],
		"grid": rows_arr,
	}, {1: "Tile01_Ground/Ground00"}, "Village01", 1, 888)

	var p1: GOBomber = mc.bombers[0]
	var p2: GOBomber = mc.bombers[1]
	var s_bond: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_BOND, 2)
	var s_trap: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_TRAP, 1)
	var s_ban: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_BANANA00, 1)
	var s_pin: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_PUSHPIN, 1)

	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 2).x, TileGrid.grid_to_pixel_anchor(2, 2).y)
	_check(not mc.use_belt_slot(0, s_trap), "TrapGround (p4=1) rejects open-ground placement without corridor walls (sub_59AA2B)", failures)
	_check(mc.use_belt_slot(0, s_bond) and not mc.use_belt_slot(0, s_bond), "BondGround deploys once and blocks duplicate trap on same tile", failures)
	mc.tile_grid.set_cell(1, 3, MapEnums.ETileType.TILE_STATIC, 0, 0, false)
	mc.tile_grid.set_cell(3, 3, MapEnums.ETileType.TILE_STATIC, 0, 0, false)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 3).x, TileGrid.grid_to_pixel_anchor(2, 3).y)
	_check(mc.use_belt_slot(0, s_trap), "TrapGround deploys at corridor cell (2,3) between walls (1,3) and (3,3)", failures)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 4).x, TileGrid.grid_to_pixel_anchor(2, 4).y)
	_check(mc.use_belt_slot(0, s_ban), "BananaGround deploys at (2,4)", failures)
	p1.set_pos(TileGrid.grid_to_pixel_anchor(2, 5).x, TileGrid.grid_to_pixel_anchor(2, 5).y)
	_check(mc.use_belt_slot(0, s_pin), "PushpinGround deploys at (2,5)", failures)
	_check(mc.active_traps.size() == 4, "All 4 trap types deployed", failures)
	if mc.active_traps.size() == 4:
		_check((mc.active_traps[0]["obj"] as GOObstacleTrap).template_name == "Item/BondGround", "Bond trap uses Item/BondGround template", failures)
		_check((mc.active_traps[1]["obj"] as GOObstacleTrap).template_name == "Item/TrapGround", "Clamp trap uses Item/TrapGround template", failures)
		_check((mc.active_traps[2]["obj"] as GOObstacleTrap).template_name == "Item/BananaGround", "Banana trap uses Item/BananaGround template", failures)
		_check((mc.active_traps[3]["obj"] as GOObstacleTrap).template_name == "Item/PushpinGround", "Pushpin trap uses Item/PushpinGround template", failures)

	# Move bombers clear of blast cells, then blast BondGround (2,2), BananaGround (2,4), PushpinGround (2,5).
	p1.set_pos(TileGrid.grid_to_pixel_anchor(1, 1).x, TileGrid.grid_to_pixel_anchor(1, 1).y)
	p2.set_pos(TileGrid.grid_to_pixel_anchor(5, 5).x, TileGrid.grid_to_pixel_anchor(5, 5).y)
	var cq: Array[int] = []
	mc._spawn_blast_cell(2, 2, -1, false, true, cq, false, 0)
	mc._spawn_blast_cell(2, 4, -1, false, true, cq, false, 0)
	mc._spawn_blast_cell(2, 5, -1, false, true, cq, false, 0)
	mc._step_active_items()
	_check(mc.active_traps.size() == 1 and int(mc.active_traps[0]["row"]) == 3, "Bomb blast destroys BondGround, BananaGround, and PushpinGround traps", failures)

	# Blast TrapGround (2,3): enters Blowup animation (state 2, disarmed) and finishes after 13 ticks.
	mc._spawn_blast_cell(2, 3, -1, false, true, cq, false, 0)
	var trap_obj: GOObstacleTrap = mc.active_traps[0]["obj"] as GOObstacleTrap if not mc.active_traps.is_empty() else null
	_check(trap_obj != null and trap_obj.state == 2 and not trap_obj.armed and trap_obj.destroying_ticks == 13, "Bomb blast triggers TrapGround Blowup state (2) and disarms it", failures)
	p2.set_pos(TileGrid.grid_to_pixel_anchor(2, 3).x, TileGrid.grid_to_pixel_anchor(2, 3).y)
	mc._step_active_items()
	_check(not p2.is_trapped, "Blowing-up TrapGround does not trap passing bomber", failures)
	for _t in range(14):
		mc._step_active_items()
	_check(mc.active_traps.is_empty(), "TrapGround is removed from active_traps once Blowup animation finishes", failures)


func _test_item_pickup_and_lucci_fx(failures: Array[String]) -> void:
	# 1. Exact C parabola (sub_57F121) & Game/CoinEffImg digit layout (sub_589E96)
	var single_fx := GOMovingLucciEffect.new()
	single_fx.launch(120, 159, 120, 92, 50, GOMovingLucciEffect.SINGLE_COIN_DURATION_TICKS, GOMovingLucciEffect.COIN_TIER_GOLD, 1)
	var c0: Array[Dictionary] = single_fx.get_active_coins()
	_check(c0.size() == 1 and int(c0[0]["y"]) == 159 + 2 * 16 - 67 and int(c0[0]["state"]) == 2, "CGOCoinEffect tick 0 starts at y0 + 2*(4-0)^2 - 67 with gold tier 2", failures)
	_check(GOMovingLucciEffect.compute_coin_y(159, 8) == 159 - 67, "CGOCoinEffect parabola peaks at y0 - 67 at age 8 (sub_57F121)", failures)
	var nspec: Dictionary = single_fx.get_number_draw_spec()
	_check(int(nspec.get("digits_start_x", -1)) == 120 + 22 - 14 and int(nspec.get("y", -1)) == 159 - 50, "Game/CoinEffImg 2-digit number centers on x0+22 and starts at y0-50 (sub_589E96)", failures)

	# 2. 3-coin pocket stagger (sub_57F5AE) & 7-coin fan (CGOCoinEffect5 sub_57F78C)
	var pocket3 := GOMovingLucciEffect.new()
	pocket3.launch(200, 199, 200, 132, 200, 25, GOMovingLucciEffect.COIN_TIER_SILVER, 3)
	_check(pocket3.coin_count == 3 and pocket3.stagger_ticks == 5 and pocket3.get_active_coins().size() == 1, "3-coin pocket spawns 1st coin at tick 0 with 5-tick stagger", failures)
	for _k3 in range(10):
		pocket3.step_effect()
	_check(pocket3.get_active_coins().size() == 3, "3-coin pocket has all 3 coins active at tick 10 (stagger 0/5/10)", failures)

	var pocket7 := GOMovingLucciEffect.new()
	pocket7.launch(200, 199, 200, 132, 1000, 25, GOMovingLucciEffect.COIN_TIER_BRONZE, 7)
	_check(pocket7.coin_count == 7 and pocket7.coin_tier == GOMovingLucciEffect.COIN_TIER_GOLD and pocket7.fan_horizontal, "CGOCoinEffect5 forces 7 gold fanning coins (sub_57F723)", failures)
	for _k7 in range(18):
		pocket7.step_effect()
	var c7: Array[Dictionary] = pocket7.get_active_coins()
	_check(c7.size() == 7 and int(c7[1]["x"]) < 200 and int(c7[2]["x"]) > 200, "CGOCoinEffect5 fans odd coins left and even coins right (sub_57F78C)", failures)

	# 3. MatchController item pickup integration: bronze coin, mounted Y-25 shift, sound 151, Bomb spark, QuestionMark, GOItemEffect
	var app_ctx := AppContext.new()
	var mc := MatchController.new(app_ctx)
	var rows_arr: Array = []
	for _rr in range(7):
		var row_cells: Array = []
		for _cc in range(7):
			row_cells.append({"ground": 1, "object": -1})
		rows_arr.append(row_cells)
	mc.load_map({
		"cols": 7,
		"rows": 7,
		"spawns": [[1, 1], [5, 5]],
		"grid": rows_arr,
	}, {1: "Tile01_Ground/Ground00"}, "Village01", 1, 999)

	var p1: GOBomber = mc.bombers[0]
	p1.is_mounted_ship = true
	var anc_coin: Vector2i = TileGrid.grid_to_pixel_anchor(2, 2)
	var go_coin := GOItem.new()
	go_coin.spawn_item(mc.game_stage, 0, AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER, 0, -1, -1, 0, anc_coin.x, anc_coin.y, "Item/CoinPocketSilver", [], false, -1)
	go_coin.state = 0
	mc.field_item_objs.append(go_coin)
	mc.field_items.append({"col": 2, "row": 2, "item_code": AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER, "obj": go_coin})
	p1.set_pos(anc_coin.x, anc_coin.y)
	mc.active_effects.clear()
	mc._check_item_pickup_for_bomber(0)
	_check(mc.moving_lucci_effects.size() == 1 and mc.moving_lucci_effects[0].coin_count == 3 and mc.moving_lucci_effects[0].coin_tier == GOMovingLucciEffect.COIN_TIER_SILVER, "Silver coin pocket spawns 3-coin silver GOMovingLucciEffect", failures)
	_check(mc.moving_lucci_effects.size() == 1 and mc.moving_lucci_effects[0].start_y == anc_coin.y - 25, "Mounted bomber coin pickup shifts Y upward by 25px (sub_599D02)", failures)
	_check(mc.active_effects.is_empty(), "Coin pickup does not stack duplicate Item/BlueSpark over coin effect", failures)
	_check(mc.item_effects.size() == 1 and mc.item_effects[0].template_name == "Item/BattleRewardEffect", "GOItem with drop_param=0 spawns CGOItemEffect (sub_59C7F0)", failures)

	# Bomb stat item spawns Item/BlueSpark (no synthetic text popup) and increments max_bombs
	p1.is_mounted_ship = false
	var bombs_before: int = int(mc.bomber_stats[0]["max_bombs"])
	var anc_bomb: Vector2i = TileGrid.grid_to_pixel_anchor(3, 2)
	var go_bomb := GOItem.new()
	go_bomb.spawn_item(mc.game_stage, 0, AssetEnums.EItemCode.ITEM_BOMB, 0, -1, -1, -1, anc_bomb.x, anc_bomb.y, "Item/Bomb", [], false, -1)
	go_bomb.state = 0
	mc.field_item_objs.append(go_bomb)
	mc.field_items.append({"col": 3, "row": 2, "item_code": AssetEnums.EItemCode.ITEM_BOMB, "obj": go_bomb})
	p1.set_pos(anc_bomb.x, anc_bomb.y)
	mc._check_item_pickup_for_bomber(0)
	_check(int(mc.bomber_stats[0]["max_bombs"]) == bombs_before + 1 and mc.active_effects.size() == 1 and mc.active_effects[0].effect_name == "Item/BlueSpark", "ITEM_BOMB increments max_bombs and spawns Item/BlueSpark", failures)

	# QuestionMark item spawns Item/QuestionMark at (pos_x + 20, pos_y + 40) (sub_89C202 case 21 / sub_580367)
	mc.active_effects.clear()
	var anc_q: Vector2i = TileGrid.grid_to_pixel_anchor(4, 2)
	var go_q := GOItem.new()
	go_q.spawn_item(mc.game_stage, 0, AssetEnums.EItemCode.ITEM_QUESTION_MARK, 0, -1, -1, -1, anc_q.x, anc_q.y, "Item/QuestionMark", [], false, -1)
	go_q.state = 0
	mc.field_item_objs.append(go_q)
	mc.field_items.append({"col": 4, "row": 2, "item_code": AssetEnums.EItemCode.ITEM_QUESTION_MARK, "obj": go_q})
	p1.set_pos(anc_q.x, anc_q.y)
	mc._check_item_pickup_for_bomber(0)
	var has_qm_fx: bool = false
	for qfx: GOSimpleShowEffect in mc.active_effects:
		if qfx.effect_name == "Item/QuestionMark" and qfx.pos_x == anc_q.x + 20 and qfx.pos_y == anc_q.y + 40:
			has_qm_fx = true
	_check(has_qm_fx, "ITEM_QUESTION_MARK spawns CGOEatQuestionMarkEffect at (pos_x+20, pos_y+40)", failures)



