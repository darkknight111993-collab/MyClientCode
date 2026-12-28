# @orig_class: CMainWnd (lifecycle/stage factory split into StageRouter)
# @c_ref: ca_part2.c:sub_8F8C88 (L146805-146835), sub_8F8EEC (L146991-147015, JUMPOUT 0x138E546 # TODO_VERIFY), sub_8F939A (L147018-147048)
class_name MainRuntime
extends Node

const PREFERRED_MAPS: Array[String] = [
	"Patrit01",
	"Village01",
	"Camp01",
	"Forest01",
	"Aqua01",
	"Pirate01",
]

var catalog: CatalogDB = null
var ctx: AppContext = null
var router: StageRouter = null
var input_bridge: InputBridge = null
var audio_bridge: AudioBridge = null
var flag_audio_player: CAFlagAudioPlayer = null
var net_bridge: LanNetBridge = null
var game_view: GameStageView = null
var main_wnd_layer: CanvasLayer = null
var main_wnd: CAMainWnd = null
var window_man_view: CAWindowManagerView = null
var stage_flow_ui: StageFlowUI = null
var meta_overlay: MetaOverlayUI = null

var _available_maps: Array[String] = []
var _current_map_idx: int = 0
var _id_to_name: Dictionary = {}
var _accum_ms: float = 0.0
var _elapsed_total_ms: int = 0
var _quitting: bool = false


func _ready() -> void:
	if get_tree() != null:
		get_tree().set_auto_accept_quit(false)
	catalog = CatalogDB.new()
	catalog.load_all()
	_id_to_name = catalog.get_main_id_to_name()

	ctx = AppContext.new()
	_load_asset_tables()
	_discover_maps()

	router = StageRouter.new(ctx)
	router.set_stage_changed_callback(Callable(self, "_on_stage_changed"))

	input_bridge = InputBridge.new()
	input_bridge.bind_context(ctx)
	add_child(input_bridge)

	audio_bridge = AudioBridge.new()
	audio_bridge.bind_context(ctx)
	add_child(audio_bridge)

	flag_audio_player = CAFlagAudioPlayer.new()
	flag_audio_player.bind_context(ctx)
	flag_audio_player.bind_audio_bridge(audio_bridge)
	add_child(flag_audio_player)

	net_bridge = LanNetBridge.new()
	net_bridge.bind_context(ctx)
	add_child(net_bridge)

	game_view = GameStageView.new()
	add_child(game_view)
	game_view.set_view_active(false)
	game_view.restart_requested.connect(_start_selected_match)
	game_view.return_to_prepare_requested.connect(func() -> void: router.enter_stage(StageEnums.EStageId.STAGE_PREPARE, _elapsed_total_ms))
	game_view.exit_button_pressed.connect(request_exit_match_with_confirm)
	game_view.return_to_lobby_requested.connect(func() -> void: router.enter_stage(StageEnums.EStageId.STAGE_LOBBY, _elapsed_total_ms))
	game_view.open_meta_overlay_requested.connect(func() -> void: meta_overlay.open_tab(0))

	main_wnd = CAMainWnd.new()
	window_man_view = main_wnd.window_man_view
	if window_man_view != null:
		window_man_view.bind_sim_window_man(ctx.window_man)
		if catalog != null:
			window_man_view.bind_dim_sprite(catalog.get_shared_image_lib())

	stage_flow_ui = StageFlowUI.new()
	stage_flow_ui.attach_main_wnd(main_wnd)
	add_child(stage_flow_ui)
	stage_flow_ui.bind_runtime(ctx, router, _available_maps, catalog)
	stage_flow_ui.quick_play_requested.connect(_on_quick_play_requested)
	stage_flow_ui.start_match_requested.connect(_start_selected_match)
	stage_flow_ui.open_meta_tab_requested.connect(func(tab_i: int) -> void: meta_overlay.open_tab(tab_i))

	meta_overlay = MetaOverlayUI.new()
	add_child(meta_overlay)
	meta_overlay.bind_runtime(ctx, net_bridge, catalog)
	meta_overlay.inventory_changed.connect(_on_meta_changed)
	meta_overlay.overlay_closed.connect(_on_meta_changed)

	# Godot-only CanvasLayer plumbing (C uses one backbuffer where CWindowMan draws last, sub_A707F2 / sub_A78EF9).
	# Because game_view._hud_layer (1), stage_flow_ui (5), and meta_overlay (15) are separate CanvasLayers,
	# CAMainWnd must sit one layer above meta_overlay so CWindowMan modals draw on top of every screen.
	var top_layer_idx: int = (meta_overlay.layer + 1) if meta_overlay != null else 16
	main_wnd_layer = CanvasLayer.new()
	main_wnd_layer.layer = top_layer_idx
	add_child(main_wnd_layer)
	if main_wnd != null:
		if main_wnd.get_parent() != main_wnd_layer:
			if main_wnd.get_parent() != null:
				main_wnd.get_parent().remove_child(main_wnd)
			main_wnd_layer.add_child(main_wnd)
		else:
			main_wnd_layer.move_child(main_wnd, main_wnd_layer.get_child_count() - 1)

	# Enter Phase 2 LoginStage by default (with 1-click Quick Play button right on Login screen).
	router.enter_stage(StageEnums.EStageId.STAGE_LOGIN, 0)


func _load_asset_tables() -> void:
	var tile_xml_path: String = "res://Assets/fx/TileInfo/TileInfoList/data.xml"
	if FileAccess.file_exists(tile_xml_path):
		ctx.load_tile_info_xml(FileAccess.get_file_as_string(tile_xml_path))

	ctx.register_default_sound_table()
	var sound_json_path: String = "res://Assets/fx/SoundTable/sound_table.json"
	if FileAccess.file_exists(sound_json_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(sound_json_path))
		if parsed is Dictionary:
			ctx.load_sound_table_dict(parsed as Dictionary)

	var mock_json_path: String = "res://data/mock_accounts.json"
	if FileAccess.file_exists(mock_json_path):
		var parsed_mock: Variant = JSON.parse_string(FileAccess.get_file_as_string(mock_json_path))
		if parsed_mock is Dictionary:
			ctx.load_mock_accounts_with_persistence(parsed_mock as Dictionary)

	ctx.ensure_shop_catalog_loaded()
	ctx.ensure_manifest_and_events_loaded()
	ctx.hydrate_manifest_catalog()
	ActiveItemMan.ensure_item_attr_loaded()
	if catalog != null and ctx.manifest_indexer != null:
		catalog.bind_manifest_indexer(ctx.manifest_indexer)
	if ctx.event_config != null and not ctx.event_config.events_changed.is_connected(_on_events_config_changed):
		ctx.event_config.events_changed.connect(_on_events_config_changed)


func _discover_maps() -> void:
	_available_maps.clear()
	CAOrigUI.ensure_locale_loaded()
	for pref: String in PREFERRED_MAPS:
		if FileAccess.file_exists("res://Assets/fx/Map/%s/map.json" % pref):
			_available_maps.append(pref)

	var dir := DirAccess.open("res://Assets/fx/Map")
	if dir != null:
		var subs: PackedStringArray = dir.get_directories()
		subs.sort()
		for sub: String in subs:
			if not _available_maps.has(sub) and FileAccess.file_exists("res://Assets/fx/Map/%s/map.json" % sub):
				_available_maps.append(sub)

	# Include maps_vi.json catalog entries so mode filtering works even when only partial Map/* folders exist
	for cat_map: String in CAOrigUI.get_all_catalog_maps():
		if not _available_maps.has(cat_map):
			_available_maps.append(cat_map)

	if _available_maps.is_empty():
		_available_maps.append("FallbackArena")
	_current_map_idx = 0
	ctx.selected_map_name = CAOrigUI.get_default_map_for_mode(ctx.selected_game_mode, _available_maps)


func _resolve_map_dir(map_name: String) -> String:
	if map_name.is_empty():
		return ""
	var exact: String = "res://Assets/fx/Map/%s" % map_name
	if DirAccess.dir_exists_absolute(exact):
		return exact
	var target_low: String = map_name.to_lower()
	var dir := DirAccess.open("res://Assets/fx/Map")
	if dir != null:
		for sub: String in dir.get_directories():
			if sub.to_lower() == target_low:
				return "res://Assets/fx/Map/%s" % sub
	return ""


func _load_map_dict(map_name: String) -> Dictionary:
	var map_dir: String = _resolve_map_dir(map_name)
	if not map_dir.is_empty():
		var path: String = "%s/map.json" % map_dir
		if FileAccess.file_exists(path):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path).replace("\\u0000", ""))
			if parsed is Dictionary:
				return parsed as Dictionary
	if map_name != "FallbackArena":
		push_warning("[Main] Map '%s' missing or invalid map.json; using FallbackArena" % map_name)
	return _build_fallback_arena()


static func _build_fallback_arena() -> Dictionary:
	var rows: Array = []
	for r in range(13):
		var row: Array = []
		for c in range(15):
			var is_pillar: bool = (r % 2 == 1 and c % 2 == 1)
			row.append({
				"ground": 0,
				"object": 1 if is_pillar else -1,
			})
		rows.append(row)
	return {
		"cols": 15,
		"rows": 13,
		"spawns": [[1, 1], [13, 11], [13, 1], [1, 11]],
		"grid": rows,
		"items": [],
		"item_drop_rate": 100,
	}


func _on_stage_changed(new_stage: Stage) -> void:
	var in_game: bool = (new_stage != null and new_stage.stage_id == StageEnums.EStageId.STAGE_GAME)
	if game_view != null:
		game_view.set_view_active(in_game)
	if stage_flow_ui != null:
		stage_flow_ui.refresh_for_stage(new_stage)
	elif main_wnd != null:
		main_wnd.sync_external_stage(new_stage.stage_id if new_stage != null else CAMainWnd.STAGE_ID_NONE, null)
	if new_stage != null and ctx != null:
		_sync_bgm_for_stage(new_stage)


func _sync_bgm_for_stage(stage: Stage) -> void:
	if stage == null or ctx == null:
		return
	var sid: int = stage.stage_id
	if sid == StageEnums.EStageId.STAGE_GAME:
		return
	var stage_key: String = _stage_key_for_event_override(stage)
	if ctx.event_config != null and not stage_key.is_empty():
		var ev_bgm: String = ctx.event_config.get_active_bgm_override(stage_key)
		if not ev_bgm.is_empty():
			ctx.request_stage_bgm(ev_bgm)
			return
	if stage is ShopStageNew:
		ctx.request_stage_bgm("MP3/LobbySquare")
		return
	match sid:
		StageEnums.EStageId.STAGE_LOGIN:
			ctx.request_stage_bgm("Mp3/StageLogin")
		StageEnums.EStageId.STAGE_SELECT_SERVER:
			ctx.request_stage_bgm("Mp3/StageChannel")
		StageEnums.EStageId.STAGE_LOBBY:
			ctx.request_stage_bgm("MP3/LobbySquare")
		StageEnums.EStageId.STAGE_LOBBY_SQUARE, StageEnums.EStageId.STAGE_SQUARE:
			ctx.request_stage_bgm("MP3/StageSquare")
		StageEnums.EStageId.STAGE_PREPARE:
			var prep_bgm: String = stage.get_bgm_name()
			if prep_bgm.is_empty():
				prep_bgm = stage.active_bgm if not stage.active_bgm.is_empty() else "Mp3/Prepare"
			ctx.request_stage_bgm(prep_bgm)
		StageEnums.EStageId.STAGE_HIDDEN_CATCH_PREPARE, StageEnums.EStageId.STAGE_HIDDEN_CATCH_SINGLE_PREPARE:
			ctx.request_stage_bgm("Mp3/hiddencatch_prepare")
		StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME:
			ctx.request_stage_bgm("MP3/hiddencatch_Normalmode")
		StageEnums.EStageId.STAGE_EXCHANGE, StageEnums.EStageId.STAGE_MAGIC_BOOK_MARKET, StageEnums.EStageId.STAGE_USER_MARKET:
			ctx.request_stage_bgm("MP3/LobbySquare")
		StageEnums.EStageId.STAGE_CREDIT, StageEnums.EStageId.STAGE_SLOT:
			ctx.request_stage_bgm("MP3/BreakTime")
		_:
			ctx.request_stage_bgm("MP3/LobbySquare")


static func _stage_key_for_event_override(stage: Stage) -> String:
	if stage == null:
		return ""
	if stage is ShopStageNew:
		return "shop"
	match stage.stage_id:
		StageEnums.EStageId.STAGE_LOGIN:
			return "login"
		StageEnums.EStageId.STAGE_SELECT_SERVER:
			return "server"
		StageEnums.EStageId.STAGE_LOBBY:
			return "lobby"
		StageEnums.EStageId.STAGE_LOBBY_SQUARE, StageEnums.EStageId.STAGE_SQUARE:
			return "lobby_square"
		StageEnums.EStageId.STAGE_PREPARE:
			return "prepare"
		_:
			return ""


func _on_events_config_changed() -> void:
	if router != null and router.current_stage != null:
		_sync_bgm_for_stage(router.current_stage)
	if stage_flow_ui != null and router != null:
		stage_flow_ui.refresh_event_visuals()


func _on_meta_changed() -> void:
	if stage_flow_ui != null and router != null:
		stage_flow_ui.refresh_for_stage(router.current_stage)


func _on_quick_play_requested() -> void:
	if ctx.active_account_id.is_empty():
		ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_NORMAL
		if not _available_maps.is_empty():
			ctx.selected_map_name = _available_maps[_current_map_idx]
	elif not _available_maps.is_empty() and not _available_maps.has(ctx.selected_map_name):
		ctx.selected_map_name = _available_maps[_current_map_idx]
	_start_selected_match()


func _start_selected_match(is_stage_advance: bool = false) -> void:
	var mname: String = ctx.selected_map_name
	if mname.is_empty() and not _available_maps.is_empty():
		mname = _available_maps[0]
		ctx.selected_map_name = mname
	# Boss/monster matches always start from stage 1 of the selected map's sequence.
	if not is_stage_advance and ctx != null and (
		ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_MONSTER
		or ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2
	):
		var dyn_db: DynMapInfoDB = DynMapInfoDB.get_shared()
		if dyn_db != null:
			var sinfo: Dictionary = dyn_db.get_stage_info(mname)
			var seq: Array = sinfo.get("sequence", []) as Array
			if not seq.is_empty() and int(sinfo.get("stage_idx", 0)) > 0:
				var first_map: String = str(seq[0])
				if not first_map.is_empty() and not _resolve_map_dir(first_map).is_empty():
					mname = first_map
					ctx.selected_map_name = mname
	var found_idx: int = _available_maps.find(mname)
	if found_idx >= 0:
		_current_map_idx = found_idx
	var map_dict: Dictionary = _load_map_dict(mname)
	var id_map: Dictionary = _id_to_name
	if mname == "FallbackArena":
		id_map = {1: "Tile00_Static/Pillar"}
	var match_seed: int = (int(Time.get_ticks_usec()) ^ (1337 + _current_map_idx * 97)) & 0x7FFFFFFF
	if match_seed == 0:
		match_seed = 1337 + _current_map_idx * 97
	var mc: MatchController = router.start_match_from_context(
		map_dict,
		id_map,
		_elapsed_total_ms,
		match_seed
	)
	_load_stage_clear_script_if_needed(mc, mname)
	if mc != null:
		if not mc.boss_stage_clear_received.is_connected(_on_boss_stage_clear_received):
			mc.boss_stage_clear_received.connect(_on_boss_stage_clear_received)
		if not mc.boss_stage_change_received.is_connected(_on_boss_stage_change_received):
			mc.boss_stage_change_received.connect(_on_boss_stage_change_received)
		if not mc.boss_stage_load_ready.is_connected(_on_boss_stage_load_ready):
			mc.boss_stage_load_ready.connect(_on_boss_stage_load_ready)
	if game_view != null:
		game_view.bind_game_stage(router.current_stage as GameStage, catalog)
		game_view.set_view_active(true)
	_accum_ms = 0.0


# Driven by MockBossServer (or real server packets):
#   1. boss_stage_clear_received -> CStageClearComponent::sub_7560FB (GOStageClearGlyph / GOAllClearGlyph)
#   2. boss_stage_change_received (after Packet 571 + Client Ack 140(1)) -> CStageClearComponent::sub_755898 (GOStageChangeGlyph)
#   3. boss_stage_load_ready -> _start_selected_match() -> CStageClearComponent::sub_756621 (GOStageStartGlyph / StartReady*)
func _on_boss_stage_clear_received(stage_idx: int, is_final: bool) -> void:
	if game_view == null:
		return
	var mc: MatchController = router.active_match if router != null else null
	if mc != null and mc.stage_clear_component != null:
		mc.stage_clear_component.stage_idx = maxi(stage_idx, 0)
		mc.stage_clear_component.is_final_stage = is_final
		game_view.play_stage_glyphs([mc.stage_clear_component.spawn_stage_clear_glyph()])
	else:
		game_view.show_stage_clear_banner(true, stage_idx + 1)
	if not is_final:
		game_view.show_stage_clear_result_board()


func _on_boss_stage_change_received(_map_theme_id: int, _next_stage_idx: int, _next_is_final: bool) -> void:
	if game_view != null:
		game_view.close_result_dlg_if_open()


func _on_boss_stage_load_ready(next_map_code: String, _next_map_id: int) -> void:
	if next_map_code.is_empty() or ctx == null:
		return
	if game_view != null:
		game_view.close_result_dlg_if_open()
	ctx.selected_map_name = next_map_code
	_start_selected_match(true)


func _load_stage_clear_script_if_needed(mc: MatchController, map_name: String) -> void:
	if mc == null or ctx == null or map_name.is_empty():
		return
	var mode: int = ctx.selected_game_mode
	if mode != GameplayEnums.EGameMode.MODE_MONSTER \
		and mode != GameplayEnums.EGameMode.MODE_MONSTER_SEASON2 \
		and mode != GameplayEnums.EGameMode.MODE_RPG:
		return
	var map_dir: String = _resolve_map_dir(map_name)
	var script_path: String = "%s/script.xml" % map_dir if not map_dir.is_empty() else "res://Assets/fx/Map/%s/script.xml" % map_name
	if not FileAccess.file_exists(script_path):
		push_warning("[Main] Missing script.xml for PvE map '%s' (mode=%d)" % [map_name, mode])
		return
	var script_xml: String = StageClearScriptParser.read_xml_file_with_bom(script_path)
	if script_xml.strip_edges().is_empty():
		push_warning("[Main] Empty script.xml for PvE map '%s'" % map_name)
		return
	var diff_zero_based: int = maxi(ctx.pve_difficulty - 1, 0)
	var tried_diffs: Array[int] = [diff_zero_based]
	var sc: MapScriptStageClear = mc.load_stage_clear_script_xml(
		script_xml,
		1,
		diff_zero_based,
		"res://Assets"
	)
	var has_script_defs: bool = sc != null and (not sc.script_objects.is_empty() or not sc.script_object_infos.is_empty())
	if not has_script_defs and not tried_diffs.has(ctx.pve_difficulty):
		tried_diffs.append(ctx.pve_difficulty)
		sc = mc.load_stage_clear_script_xml(
			script_xml,
			1,
			ctx.pve_difficulty,
			"res://Assets"
		)
		has_script_defs = sc != null and (not sc.script_objects.is_empty() or not sc.script_object_infos.is_empty())
	if not has_script_defs and not tried_diffs.has(0):
		tried_diffs.append(0)
		sc = mc.load_stage_clear_script_xml(
			script_xml,
			1,
			0,
			"res://Assets"
		)
		has_script_defs = sc != null and (not sc.script_objects.is_empty() or not sc.script_object_infos.is_empty())
	if not has_script_defs:
		push_warning("[Main] PvE map '%s' loaded 0 monsters from script.xml (tried diffs=%s)" % [map_name, str(tried_diffs)])


func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var kev: InputEventKey = event as InputEventKey
	if not kev.pressed or kev.echo:
		return

	if kev.keycode == KEY_F10:
		if stage_flow_ui != null:
			stage_flow_ui.open_feature_dialog("option")
		return

	if kev.keycode == KEY_ESCAPE:
		if main_wnd != null and main_wnd.dispatch_escape():
			return
		if meta_overlay != null and meta_overlay.visible:
			meta_overlay.close_overlay()
		elif stage_flow_ui != null and stage_flow_ui.has_open_modal():
			stage_flow_ui.close_active_modal()
		elif router != null and router.current_stage != null and router.current_stage.stage_id == StageEnums.EStageId.STAGE_GAME:
			request_exit_match_with_confirm()
		return

	if meta_overlay != null and meta_overlay.visible:
		return
	if router == null or router.current_stage == null or router.current_stage.stage_id != StageEnums.EStageId.STAGE_GAME:
		return

	var is_2p: bool = ctx != null and ctx.is_two_player_mode()
	match kev.keycode:
		KEY_F5:
			_start_selected_match()
		KEY_F6:
			_current_map_idx = (_current_map_idx + 1) % _available_maps.size()
			ctx.selected_map_name = _available_maps[_current_map_idx]
			_start_selected_match()
		KEY_R:
			if not is_2p:
				_start_selected_match()
		KEY_M:
			if not is_2p:
				_current_map_idx = (_current_map_idx + 1) % _available_maps.size()
				ctx.selected_map_name = _available_maps[_current_map_idx]
				_start_selected_match()
		KEY_B:
			if not is_2p:
				ctx.room_bot_count = (ctx.room_bot_count % 3) + 1
				_start_selected_match()


func _process(delta: float) -> void:
	if _quitting or router == null:
		return
	var delta_ms: float = minf(delta * 1000.0, 100.0)
	_accum_ms += delta_ms
	_elapsed_total_ms += int(delta_ms)

	var step_ms: float = float(GameObject.TICK_MS)
	while _accum_ms >= step_ms:
		_accum_ms -= step_ms
		if _quitting or router == null:
			return
		router.step_tick(_elapsed_total_ms)
		if ctx != null and ctx.lucci_display != null:
			ctx.lucci_display.step_roll(50)
		if net_bridge != null and router != null:
			net_bridge.step_network(router.active_match, _elapsed_total_ms)

	if stage_flow_ui != null and router != null:
		stage_flow_ui.step_loading_overlays(_elapsed_total_ms, router.total_ticks)
	if game_view != null and game_view.visible:
		game_view.sync_from_sim(int(_accum_ms))
	if audio_bridge != null:
		audio_bridge.sync_audio()
	if flag_audio_player != null:
		flag_audio_player.sync_audio()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		request_quit_game()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN and window_man_view != null:
		window_man_view.set_app_active(true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and window_man_view != null:
		window_man_view.set_app_active(false)


# @c_ref: sub_7E9BE0 (ca_part1.c:828964), sub_7E84EF (ca_part1.c:827829), sub_7E6C02 (ca_part1.c:826261)
func request_exit_match_with_confirm() -> void:
	if router == null or router.current_stage == null or router.current_stage.stage_id != StageEnums.EStageId.STAGE_GAME:
		return
	var do_exit: Callable = func() -> void:
		if router != null and router.current_stage is GameStage:
			(router.current_stage as GameStage).request_exit_stage(false)
		elif router != null:
			router.enter_stage(StageEnums.EStageId.STAGE_PREPARE, _elapsed_total_ms)
	var mode_id: int = ctx.selected_game_mode if ctx != null else GameplayEnums.EGameMode.MODE_NORMAL
	var is_bonus_key: bool = false
	if router.current_stage is GameStage:
		mode_id = (router.current_stage as GameStage).game_mode
	var msg: String = GameStage.get_exit_confirm_message(mode_id, is_bonus_key)
	if msg.is_empty() or window_man_view == null:
		do_exit.call()
		return
	var img_lib: CAImageLib = catalog.get_shared_image_lib() if catalog != null else null
	window_man_view.show_confirm_notice_dlg(
		msg,
		do_exit,
		Callable(),
		CANoticeDlg.ENoticeLayout.LAYOUT_YES_NO,
		img_lib
	)


func request_quit_game() -> void:
	if _quitting:
		return
	_quitting = true
	set_process(false)
	set_process_input(false)
	if net_bridge != null:
		net_bridge.stop_network()
	if audio_bridge != null:
		audio_bridge.stop_bgm()
		if audio_bridge._bgm_player != null:
			audio_bridge._bgm_player.stream = null
		for p: AudioStreamPlayer in audio_bridge._sfx_players:
			if p != null:
				if p.playing:
					p.stop()
				p.stream = null
		audio_bridge._stream_cache.clear()
	if ctx != null:
		ctx.sync_active_account_snapshot()
	if router != null:
		router.dispose()
		router = null
	if catalog != null:
		catalog.clear_caches()
	GOBomberView.clear_shared_materials()
	if get_tree() != null:
		get_tree().quit()


func _exit_tree() -> void:
	var was_quitting: bool = _quitting
	_quitting = true
	set_process(false)
	set_process_input(false)
	if not was_quitting and ctx != null:
		ctx.sync_active_account_snapshot()
	if net_bridge != null:
		net_bridge.stop_network()
	if audio_bridge != null:
		audio_bridge.stop_bgm()
		if audio_bridge._bgm_player != null:
			audio_bridge._bgm_player.stream = null
		for p: AudioStreamPlayer in audio_bridge._sfx_players:
			if p != null:
				if p.playing:
					p.stop()
				p.stream = null
		audio_bridge._stream_cache.clear()
	if router != null:
		router.dispose()
		router = null
	if catalog != null:
		catalog.clear_caches()
		catalog = null
	GOBomberView.clear_shared_materials()
	_clear_static_singletons()
	if AppContext.active_instance == ctx:
		AppContext.active_instance = null


func _clear_static_singletons() -> void:
	ItemResourceMan._singleton = null
	DynMapInfoDB._shared_instance = null
	ElecDisplayColorMgr._instance = null
	RPGGameResultDlg.active_instance = null
	StageMap.instance = null
	UserItemLockDlg._instance = null
	CAMainWnd.active_instance = null
	ctx = null
