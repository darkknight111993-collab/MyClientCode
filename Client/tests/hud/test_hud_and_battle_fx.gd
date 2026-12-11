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
				grid.set_tile(c, r, TileGrid.TILE_STATIC)
	grid.set_tile(4, 2, TileGrid.TILE_BOX)
	return grid


func _make_bomber(stage: GameStage, grid: TileGrid, col: int, row: int, slot: int) -> GOBomber:
	var b: GOBomber = GOBomber.new(stage)
	b.reset_bomber()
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
	gctx.push_event(GameEvent.new(GameEvent.EV_HURRY_UP, -1, -1, {"rem": 29000}, 1))
	_check(gctx.drain_events().size() == 1, "GameContext drains GameEvent queue", failures)

	var pmap: GamePlayMap = GamePlayMap.new()
	pmap.bind_tile_grid("Village10", grid, "BGM/Village")
	_check(pmap.total_boxes_initial == 1 and pmap.get_pixel_size() == Vector2i(360, 360), "GamePlayMap snapshots grid bounds & boxes", failures)

	var strat: GameStrategy = GameStrategy.new(GameplayEnums.EGameMode.MODE_NORMAL)
	_check(strat.evaluate_outcome(true, 0, 50000) == GameplayEnums.EGameResult.RESULT_WIN, "GameStrategy returns WIN when no enemies left", failures)
	_check(strat.evaluate_outcome(false, 1, 50000) == GameplayEnums.EGameResult.RESULT_LOSE, "GameStrategy returns LOSE when local dead", failures)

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

	var rew_dlg: GameResultRewardDlg = GameResultRewardDlg.new()
	var totals: Dictionary = rew_dlg.show_rewards(GameplayEnums.EGameResult.RESULT_WIN, 2, 1, 1.0)
	_check(int(totals["total_exp"]) == 165 and int(totals["total_lucci"]) == 200, "GameResultRewardDlg calculates EXP and Lucci", failures)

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
	fl.spawn_flame(2, 2, -1, false, true, 2)
	_check(fl.step_flame() and not fl.step_flame(), "GOFlame expires after TTL ticks", failures)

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

	var rew_mult: GameResultRewardDlg = GameResultRewardDlg.new()
	var m_totals: Dictionary = rew_mult.show_rewards(GameplayEnums.EGameResult.RESULT_WIN, 2, 1, 2.0, 2.0)
	_check(int(m_totals["total_exp"]) == 330 and int(m_totals["total_lucci"]) == 400, "GameResultRewardDlg applies 2x multipliers to both base and bonus rewards", failures)

	p1.buff_timers["shield"] = 10
	p1.attach_overhead_icon("Item/ItemClover")
	p1.step_anim()
	var prs: Dictionary = p1.get_render_state(0)
	_check(bool(prs.get("shield_flash", false)) and bool((prs.get("overhead_icon", {}) as Dictionary).get("visible", false)), "GOBomber exposes shield_flash and overhead_icon in render state", failures)

	return failures
