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
		"items": [{"name": "Item/ItemFluid", "weight": 32768}],
		"item_drop_rate": 0,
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

	# Verify non-AI-Battle bots use Vietnamese character names instead of "BOT1".
	_check(match_ctrl.get_slot_display_name(1) == CharacterCatalog.get_char_name_vn(bot.char_id), "MatchController uses CharacterCatalog Vietnamese name for non-AI-Battle bots", failures)

	# Verify movable box pushing into TILE_GROUND and TILE_PASSABLE (preserving bush underneath) + off-axis push without corner-sliding.
	var push_rows: Array = []
	for r_p: int in range(7):
		var p_row: Array = []
		for c_p: int in range(7):
			var oid_p: int = -1
			if r_p == 0 or r_p == 6 or c_p == 0 or c_p == 6:
				oid_p = 10
			elif c_p == 2 and r_p == 2:
				oid_p = 21 # Movable box
			elif c_p == 4 and r_p == 2:
				oid_p = 30 # Bush (TILE_PASSABLE)
			p_row.append({"ground": 1, "object": oid_p})
		push_rows.append(p_row)
	var push_map: Dictionary = {"cols": 7, "rows": 7, "spawns": [[1, 2], [5, 5]], "grid": push_rows, "items": [], "item_drop_rate": 0}
	var push_id_map: Dictionary = {
		1: "Tile00_Ground/Grass00",
		10: "Tile00_Static/HouseBlue",
		21: "Tile00_Box/BoxMove",
		30: "Tile00_Passable/Bush",
	}
	var push_ctx := AppContext.new()
	var push_tile_xml: String = "<TileInfoList>\n" \
		+ "\t<Tile Name=\"Tile00_Ground/Grass00\" Data=\"" + "00000000" + "00".repeat(48) + "\" />\n" \
		+ "\t<Tile Name=\"Tile00_Static/HouseBlue\" Data=\"" + "01000000" + "00".repeat(48) + "\" />\n" \
		+ "\t<Tile Name=\"Tile00_Box/BoxMove\" Data=\"" + "020000000100000001000000" + "00".repeat(40) + "\" />\n" \
		+ "\t<Tile Name=\"Tile00_Passable/Bush\" Data=\"" + "03000000010101010101010101010101000000000000000001000000" + "00".repeat(24) + "\" />\n" \
		+ "</TileInfoList>"
	push_ctx.load_tile_info_xml(push_tile_xml)
	var push_router := StageRouter.new(push_ctx)
	var mc_push: MatchController = push_router.start_quick_match(push_map, push_id_map, "PushArena", 1, 100, 9)
	var pusher: GOBomber = mc_push.get_local_bomber()
	# Position slightly off-axis (+8px down from lane 2 anchor y=119 -> y=127, within +-10px) at right edge - 3px
	pusher.set_pos(TileGrid.TILE_SIZE * 1, TileGrid.grid_to_pixel_anchor(1, 2).y + 8)
	pusher.sync_last_update_pos()
	push_ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_RIGHT)
	for _tk in range(MatchController.PUSH_BOX_HOLD_TICKS):
		push_router.step_tick(200 + _tk * GameObject.TICK_MS)
	_check(pusher.get_grid_cell() == Vector2i(1, 2) and mc_push.tile_grid.is_box_movable(3, 2), "Off-axis (+8px) press pushes movable box onto TILE_GROUND in 6 ticks without corner-sliding away", failures)
	# Let the pushed movable box finish its 4px/tick slide into (3,2) before starting the next push
	push_ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_RIGHT)
	var mbox_mid: GOTileMoveAbleBox = mc_push.movable_boxes.get(Vector2i(3, 2), null) as GOTileMoveAbleBox
	for _sw in range(12):
		if mbox_mid == null or mbox_mid.get_pos() == mbox_mid.get_target_pixel_pos():
			break
		push_router.step_tick(300 + _sw * GameObject.TICK_MS)
	# Step onto (2,2), align and push settled box from (3,2) into bush at (4,2) (TILE_PASSABLE)
	pusher.set_pos(TileGrid.TILE_SIZE * 2, TileGrid.grid_to_pixel_anchor(2, 2).y)
	pusher.sync_last_update_pos()
	push_ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_RIGHT)
	for _tk2 in range(MatchController.PUSH_BOX_HOLD_TICKS):
		push_router.step_tick(500 + _tk2 * GameObject.TICK_MS)
	push_ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_RIGHT)
	var mbox_in_bush: GOTileMoveAbleBox = mc_push.movable_boxes.get(Vector2i(4, 2), null) as GOTileMoveAbleBox
	_check(
		mc_push.tile_grid.is_box_movable(4, 2)
		and mc_push.passable_tiles.has(Vector2i(4, 2))
		and mbox_in_bush != null
		and mbox_in_bush.is_occluded_by_passable(),
		"Movable box can be pushed into TILE_PASSABLE while keeping bush underneath and occluding box",
		failures
	)
	_check(mc_push.tile_grid.destroy_box(4, 2) and mc_push.tile_grid.get_tile_type(4, 2) == MapEnums.ETileType.TILE_PASSABLE, "Destroying movable box on TILE_PASSABLE restores bush tile type underneath", failures)

	return failures
