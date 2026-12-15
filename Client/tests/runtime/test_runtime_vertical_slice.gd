class_name TestRuntimeVerticalSlice
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func _build_test_map() -> Dictionary:
	var rows: Array = []
	for r in range(7):
		var row: Array = []
		for c in range(7):
			var obj_id: int = -1
			if r == 0 or r == 6 or c == 0 or c == 6:
				obj_id = 10 # Static wall
			elif c == 2 and r == 1:
				obj_id = 20 # Destructible box right next to P1 spawn (1, 1)
			row.append({"ground": 1, "object": obj_id})
		rows.append(row)
	return {
		"cols": 7,
		"rows": 7,
		"spawns": [[1, 1], [5, 5]],
		"grid": rows,
		"items": [{"name": "Item/ItemFluid", "weight": 500}],
		"item_drop_rate": 100,
	}


func run() -> Array[String]:
	var failures: Array[String] = []

	var ctx: AppContext = AppContext.new()
	var sample_xml: String = '<TileInfo><Tile Name="Tile00_Box/BoxGray" Data="02000000000000000100000000000000000000000000000000000000000000000000000000000000000000000000000000000000" /></TileInfo>'
	_check(ctx.load_tile_info_xml(sample_xml) == 1, "AppContext parses TileInfo XML", failures)
	_check(ctx.load_sound_table_dict({"24": {"path": "Wave/BombSet"}}) == 1, "AppContext loads SoundTable", failures)
	_check(ctx.sound_man.get_wave_path(24) == "Wave/BombSet", "AppContext registers wave path in SoundManRenew", failures)

	var router: StageRouter = StageRouter.new(ctx)
	var login_st: Stage = router.enter_stage(StageEnums.EStageId.STAGE_LOGIN, 100)
	_check(login_st is LoginStage and login_st.is_active, "StageRouter enters LoginStage", failures)
	(login_st as LoginStage).begin_login("tester")
	(login_st as LoginStage).complete_login(true)
	router.step_tick(130)
	_check(router.current_stage is SelectServerStage, "StageRouter auto-transitions Login -> SelectServer", failures)

	var id_to_name: Dictionary = {
		1: "Tile00_Ground/Grass00",
		10: "Tile00_Static/HouseBlue",
		20: "Tile00_Box/BoxGray",
	}
	var match_ctrl: MatchController = router.start_quick_match(_build_test_map(), id_to_name, "UnitArena", 1, 200, 42)
	_check(match_ctrl.bombers.size() == 2, "MatchController spawns local player + 1 bot", failures)
	_check(match_ctrl.tile_grid.is_box_blocked(2, 1), "MatchController marks box tile as TILE_BOX", failures)
	_check(match_ctrl.tile_grid.is_static_blocked(0, 0), "MatchController marks wall tile as TILE_STATIC", failures)
	var start_sounds: Array[int] = ctx.drain_sounds()
	var has_start_sfx: bool = false
	for sfx_id: int in [425, 426, 427, 428]:
		if start_sounds.has(sfx_id):
			has_start_sfx = true
			break
	_check(has_start_sfx, "Match start emits Ntc_GameStart1..4 (425..428)", failures)

	# Place bomb at (1,1) via Win32 WM_KEYDOWN VK_SPACE, then walk down out of danger.
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_SPACE)
	router.step_tick(230)
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_SPACE)
	_check(match_ctrl.bombs.size() == 1, "Space key places GOBomb at player tile", failures)
	_check(ctx.drain_sounds().has(9), "Placing bomb emits Wave/Cha_BombIgnite (9)", failures)

	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_DOWN)
	for t in range(18):
		router.step_tick(260 + t * GameObject.TICK_MS)
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_DOWN)
	var p1: GOBomber = match_ctrl.get_local_bomber()
	_check(p1.get_grid_cell().y >= 2, "Player moves south off own bomb via InputMan", failures)

	# Wait for bomb fuse to expire and destroy box at (2, 1).
	for t in range(MatchController.DEFAULT_FUSE_TICKS):
		router.step_tick(800 + t * GameObject.TICK_MS)
	_check(not match_ctrl.tile_grid.is_box_blocked(2, 1), "Bomb blast destroys adjacent TILE_BOX", failures)
	var det_sounds: Array[int] = ctx.drain_sounds()
	_check(det_sounds.has(7) or det_sounds.has(8), "Bomb detonation emits Cha_BombExplode (7) or Cha_BombExplodeMulti (8)", failures)
	_check(match_ctrl.field_items.size() >= 1, "Destroyed box spawns field pickup item", failures)

	# Simulate trapping bot and overlapping it to pop and win the match.
	var bot: GOBomber = match_ctrl.bombers[1]
	if not bot.is_dead:
		bot.trap_bubble_state = 0
		match_ctrl.bomber_stats[1]["trap_timer"] = 50
		p1.set_pos(bot.pos_x, bot.pos_y)
		router.step_tick(5000)
	_check(bot.is_dead, "Overlapping trapped enemy pops bot", failures)
	_check(match_ctrl.game_stage.round_state == StageEnums.EGameRoundState.ROUND_RESULT, "Match enters ROUND_RESULT", failures)
	_check(match_ctrl.game_stage.game_result == GameplayEnums.EGameResult.RESULT_WIN, "Defeating last enemy sets RESULT_WIN", failures)

	return failures
