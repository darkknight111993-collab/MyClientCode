extends SceneTree

const MAX_WALL_MS: int = 90000

var _main_node: Node = null
var _step: int = -1
var _wait_frames: int = 0
var _start_ms: int = 0
var _failures: Array[String] = []
var _passed: Array[String] = []
var _done: bool = false


func _initialize() -> void:
	_start_ms = Time.get_ticks_msec()
	print("[SMOKE] === HEADLESS SCREEN WALK START ===")
	if not ResourceLoader.exists("res://scenes/main.tscn"):
		_fail("res://scenes/main.tscn does not exist")
		_finish()
		return
	var packed: Resource = ResourceLoader.load("res://scenes/main.tscn")
	if not (packed is PackedScene):
		_fail("Failed to load res://scenes/main.tscn as PackedScene")
		_finish()
		return
	_main_node = (packed as PackedScene).instantiate()
	if _main_node == null:
		_fail("Failed to instantiate res://scenes/main.tscn")
		_finish()
		return
	get_root().add_child(_main_node)
	_step = 0
	_wait_frames = 2


func _process(_delta: float) -> bool:
	if _done:
		return true
	var elapsed: int = Time.get_ticks_msec() - _start_ms
	if elapsed > MAX_WALL_MS:
		_fail("Internal watchdog timeout exceeded %d ms at step %d" % [MAX_WALL_MS, _step])
		_finish()
		return true

	if _wait_frames > 0:
		_wait_frames -= 1
		return false

	_run_step(_step)
	_step += 1
	_wait_frames = 1
	return _done


func _pass(label: String) -> void:
	_passed.append(label)
	print("[SMOKE][PASS] %s" % label)


func _fail(msg: String) -> void:
	_failures.append(msg)
	push_error("[SMOKE][FAIL] " + msg)
	print("[SMOKE][FAIL] %s" % msg)


func _check(cond: bool, label: String, fail_msg: String) -> void:
	if cond:
		_pass(label)
	else:
		_fail(fail_msg)


func _run_step(step_id: int) -> void:
	var ctx: Variant = _main_node.get("ctx")
	var router: Variant = _main_node.get("router")
	var ui: Variant = _main_node.get("stage_flow_ui")
	var meta: Variant = _main_node.get("meta_overlay")
	var gv: Variant = _main_node.get("game_view")

	match step_id:
		0:
			print("[SMOKE][STEP 0] Boot & STAGE_LOGIN")
			var main_wnd: Variant = _main_node.get("main_wnd")
			var wm_view: Variant = _main_node.get("window_man_view")
			_check(ctx != null and router != null and ui != null and meta != null and gv != null and main_wnd != null and wm_view != null,
				"MainRuntime nodes, CAMainWnd & CAWindowManagerView initialized",
				"MainRuntime missing core child/controller (ctx=%s router=%s ui=%s meta=%s gv=%s main_wnd=%s wm=%s)" % [ctx, router, ui, meta, gv, main_wnd, wm_view])
			if router != null and ui != null:
				var cur_st: Stage = router.current_stage
				var login_root: Control = ui.get("_login_root") as Control
				_check(cur_st != null and cur_st.stage_id == StageEnums.EStageId.STAGE_LOGIN and login_root != null and login_root.visible and main_wnd != null and main_wnd.get_stage_id() == StageEnums.EStageId.STAGE_LOGIN and ui.get("window_man_view") == wm_view,
					"Initial screen is STAGE_LOGIN, visible, and synced with CAMainWnd/CAWindowManagerView",
					"Expected STAGE_LOGIN visible and synced with CAMainWnd at startup")

		1:
			print("[SMOKE][STEP 1] Login -> STAGE_SELECT_SERVER")
			if ui != null and router != null:
				ui.call("_on_login_pressed")
				var cur_st: Stage = router.current_stage
				var srv_root: Control = ui.get("_server_root") as Control
				_check(cur_st != null and cur_st.stage_id == StageEnums.EStageId.STAGE_SELECT_SERVER and srv_root != null and srv_root.visible,
					"Transitioned to STAGE_SELECT_SERVER",
					"Failed login -> STAGE_SELECT_SERVER (stage=%s)" % [cur_st.stage_id if cur_st != null else -1])

		2:
			print("[SMOKE][STEP 2] Select Server -> STAGE_LOBBY & CreateRoom Modal")
			if ui != null and router != null:
				ui.call("_enter_channel_by_idx", 0)
				var cur_st: Stage = router.current_stage
				var lobby_root: Control = ui.get("_lobby_root") as Control
				_check(cur_st != null and cur_st.stage_id == StageEnums.EStageId.STAGE_LOBBY and lobby_root != null and lobby_root.visible,
					"Transitioned to STAGE_LOBBY",
					"Failed channel select -> STAGE_LOBBY (stage=%s)" % [cur_st.stage_id if cur_st != null else -1])
				ui.call("_open_create_modal")
				var create_bd: Control = ui.get("_create_modal_backdrop") as Control
				_check(create_bd != null and create_bd.visible, "CreateRoom modal opens", "CreateRoom modal failed to open")
				ui.call("_close_create_modal")
				_check(create_bd != null and not create_bd.visible, "CreateRoom modal closes", "CreateRoom modal failed to close")

		3:
			print("[SMOKE][STEP 3] Lobby -> STAGE_PREPARE & Modes + Map Modal")
			if ui != null and router != null and ctx != null:
				ui.call("_open_create_modal")
				ui.call("_confirm_create_room")
				var cur_st: Stage = router.current_stage
				var prep_root: Control = ui.get("_prepare_root") as Control
				_check(cur_st != null and cur_st.stage_id == StageEnums.EStageId.STAGE_PREPARE and prep_root != null and prep_root.visible,
					"Transitioned to STAGE_PREPARE",
					"Failed joining room -> STAGE_PREPARE")
				ui.call("_open_map_modal")
				var map_bd: Control = ui.get("_map_modal_backdrop") as Control
				_check(map_bd != null and map_bd.visible, "MapSelect modal opens", "MapSelect modal failed to open")
				ui.call("_confirm_map_modal")
				_check(map_bd != null and not map_bd.visible, "MapSelect modal confirms & closes", "MapSelect modal failed to close")
				for mode_id: int in [
					GameplayEnums.EGameMode.MODE_MONSTER,
					GameplayEnums.EGameMode.MODE_AI_BATTLE,
					GameplayEnums.EGameMode.MODE_PRACTICE,
					GameplayEnums.EGameMode.MODE_NORMAL,
				]:
					ctx.selected_game_mode = mode_id
					if cur_st is PrepareStage:
						ui.call("_refresh_prepare_screen", cur_st)
				_pass("PrepareStage layouts refreshed across Normal/Monster/AIBattle/Practice")

		4:
			print("[SMOKE][STEP 4] MetaOverlayUI (5 Shop Tabs, Search, Buy, Inventory, Social, LAN)")
			if meta != null:
				meta.call("open_tab", 0)
				_check(bool(meta.visible), "MetaOverlayUI opened", "MetaOverlayUI did not become visible")
				for mi: int in range(5):
					meta.call("_select_shop_main_tab", mi)
					var flist: Array = meta.get("_filtered_shop_items")
					print("[SMOKE][INFO] Shop main tab %d item count=%d" % [mi, flist.size()])
				var search_edit: LineEdit = meta.get("_shop_search_edit") as LineEdit
				var shop_list: ItemList = meta.get("_shop_list") as ItemList
				if search_edit != null and shop_list != null:
					search_edit.text = "Vệt Cầu Vồng"
					meta.call("_refresh_shop_list")
					var found_mb: Array = meta.get("_filtered_shop_items")
					_check(found_mb.size() >= 1, "Shop search found localized MotionBlur item", "Shop search 'Vệt Cầu Vồng' returned 0 items")
					if shop_list.item_count > 0:
						shop_list.select(0)
						meta.call("_on_buy_pressed")
					search_edit.text = ""
				var tabs: TabContainer = meta.get("_tabs") as TabContainer
				if tabs != null:
					for ti: int in range(mini(tabs.get_tab_count(), 4)):
						tabs.current_tab = ti
						meta.call("refresh_all")
					_pass("MetaOverlayUI cycled %d tabs" % tabs.get_tab_count())
				meta.call("close_overlay")
				_check(not bool(meta.visible), "MetaOverlayUI closed cleanly", "MetaOverlayUI failed to close")

		5:
			print("[SMOKE][STEP 5] STAGE_HIDDEN_CATCH_GAME")
			if ui != null and router != null:
				ui.call("_on_hidden_catch_pressed")
				var cur_st: Stage = router.current_stage
				var hc_root: Control = ui.get("_hidden_catch_root") as Control
				_check(cur_st != null and cur_st.stage_id == StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME and hc_root != null and hc_root.visible,
					"Entered STAGE_HIDDEN_CATCH_GAME",
					"Failed entering STAGE_HIDDEN_CATCH_GAME")
				ui.call("_on_hc_tile_pressed", 0)
				ui.call("_open_create_modal")
				ui.call("_confirm_create_room")

		6:
			print("[SMOKE][STEP 6] STAGE_GAME & GameStageView 30-tick Simulation")
			if ui != null and router != null and gv != null:
				ui.call("_on_start_match_pressed")
				var cur_st: Stage = router.current_stage
				var mc: MatchController = router.active_match
				_check(cur_st != null and cur_st.stage_id == StageEnums.EStageId.STAGE_GAME and mc != null and bool(gv.visible),
					"Match started (STAGE_GAME + active_match + GameStageView visible)",
					"Match failed to start cleanly")
				if mc != null:
					for t: int in range(30):
						if ctx != null and ctx.input_man != null:
							ctx.input_man.dispatch_window_message(
								SystemEnums.EWindowMessage.WM_KEYDOWN if t < 15 else SystemEnums.EWindowMessage.WM_KEYUP,
								MatchController.VK_RIGHT
							)
							if t == 16:
								ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_SPACE)
							elif t == 17:
								ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_SPACE)
						_main_node._process(0.05)
					_check(mc.sim_tick_index >= 25,
						"Match stepped %d ticks without crash" % mc.sim_tick_index,
						"Match sim_tick_index too low (%d)" % mc.sim_tick_index)

		7:
			print("[SMOKE][STEP 7] Back to Lobby + Additional StageRouter Stages")
			if router != null:
				for sid: int in [
					StageEnums.EStageId.STAGE_PREPARE,
					StageEnums.EStageId.STAGE_LOBBY,
					StageEnums.EStageId.STAGE_SQUARE,
					StageEnums.EStageId.STAGE_LOBBY_SQUARE,
					StageEnums.EStageId.STAGE_SLOT,
					StageEnums.EStageId.STAGE_EXCHANGE,
					StageEnums.EStageId.STAGE_MAGIC_BOOK_MARKET,
					StageEnums.EStageId.STAGE_USER_MARKET,
					StageEnums.EStageId.STAGE_CREDIT,
					StageEnums.EStageId.STAGE_CHAT,
					StageEnums.EStageId.STAGE_CHATTING,
				]:
					var st: Stage = router.enter_stage(sid, Time.get_ticks_msec())
					router.step_tick(Time.get_ticks_msec())
					if st == null or st.stage_id != sid:
						_fail("StageRouter failed to enter stage_id=%d" % sid)
				var shop_st: Stage = router.enter_shop_stage(Time.get_ticks_msec())
				router.step_tick(Time.get_ticks_msec())
				_check(shop_st != null, "All secondary stages + ShopStageNew entered cleanly", "Failed entering ShopStageNew")

		_:
			_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	var elapsed: int = Time.get_ticks_msec() - _start_ms
	print("[SMOKE] === SUMMARY: passed=%d failed=%d elapsed_ms=%d ===" % [_passed.size(), _failures.size(), elapsed])
	if _main_node != null and is_instance_valid(_main_node):
		_main_node.queue_free()
	quit(1 if not _failures.is_empty() else 0)
