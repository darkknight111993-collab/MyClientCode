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
var net_bridge: LanNetBridge = null
var game_view: GameStageView = null
var stage_flow_ui: StageFlowUI = null
var meta_overlay: MetaOverlayUI = null

var _available_maps: Array[String] = []
var _current_map_idx: int = 0
var _id_to_name: Dictionary = {}
var _accum_ms: float = 0.0
var _elapsed_total_ms: int = 0


func _ready() -> void:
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

	net_bridge = LanNetBridge.new()
	net_bridge.bind_context(ctx)
	add_child(net_bridge)

	game_view = GameStageView.new()
	add_child(game_view)
	game_view.set_view_active(false)
	game_view.restart_requested.connect(_start_selected_match)
	game_view.return_to_prepare_requested.connect(func() -> void: router.enter_stage(StageEnums.EStageId.STAGE_PREPARE, _elapsed_total_ms))
	game_view.return_to_lobby_requested.connect(func() -> void: router.enter_stage(StageEnums.EStageId.STAGE_LOBBY, _elapsed_total_ms))
	game_view.open_meta_overlay_requested.connect(func() -> void: meta_overlay.open_tab(0))

	stage_flow_ui = StageFlowUI.new()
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

	# Enter Phase 2 LoginStage by default (with 1-click Quick Play button right on Login screen).
	router.enter_stage(StageEnums.EStageId.STAGE_LOGIN, 0)


func _load_asset_tables() -> void:
	var tile_xml_path: String = "res://Assets/fx/TileInfo/TileInfoList/data.xml"
	if FileAccess.file_exists(tile_xml_path):
		ctx.load_tile_info_xml(FileAccess.get_file_as_string(tile_xml_path))

	var sound_json_path: String = "res://Assets/fx/SoundTable/sound_table.json"
	if FileAccess.file_exists(sound_json_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(sound_json_path))
		if parsed is Dictionary:
			ctx.load_sound_table_dict(parsed as Dictionary)

	var mock_json_path: String = "res://data/mock_accounts.json"
	if FileAccess.file_exists(mock_json_path):
		var parsed_mock: Variant = JSON.parse_string(FileAccess.get_file_as_string(mock_json_path))
		if parsed_mock is Dictionary:
			ctx.load_mock_accounts_dict(parsed_mock as Dictionary)

	ctx.ensure_shop_catalog_loaded()


func _discover_maps() -> void:
	_available_maps.clear()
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
				if _available_maps.size() >= 64:
					break

	if _available_maps.is_empty():
		_available_maps.append("FallbackArena")
	_current_map_idx = 0
	ctx.selected_map_name = _available_maps[0]


func _load_map_dict(map_name: String) -> Dictionary:
	var path: String = "res://Assets/fx/Map/%s/map.json" % map_name
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			return parsed as Dictionary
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
		"item_drop_rate": 40,
	}


func _on_stage_changed(new_stage: Stage) -> void:
	var in_game: bool = (new_stage != null and new_stage.stage_id == StageEnums.EStageId.STAGE_GAME)
	if game_view != null:
		game_view.set_view_active(in_game)
	if stage_flow_ui != null:
		stage_flow_ui.refresh_for_stage(new_stage)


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


func _start_selected_match() -> void:
	var mname: String = ctx.selected_map_name
	if mname.is_empty() and not _available_maps.is_empty():
		mname = _available_maps[0]
		ctx.selected_map_name = mname
	var found_idx: int = _available_maps.find(mname)
	if found_idx >= 0:
		_current_map_idx = found_idx
	var map_dict: Dictionary = _load_map_dict(mname)
	var id_map: Dictionary = _id_to_name
	if mname == "FallbackArena":
		id_map = {1: "Tile00_Static/Pillar"}
	var match_ctrl: MatchController = router.start_match_from_context(
		map_dict,
		id_map,
		_elapsed_total_ms,
		1337 + _current_map_idx * 97
	)
	if game_view != null:
		game_view.bind_match(match_ctrl, catalog)
		game_view.set_view_active(true)
	_accum_ms = 0.0


func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var kev: InputEventKey = event as InputEventKey
	if not kev.pressed or kev.echo:
		return

	if kev.keycode == KEY_ESCAPE:
		if meta_overlay != null and meta_overlay.visible:
			meta_overlay.close_overlay()
		elif stage_flow_ui != null and stage_flow_ui.has_open_modal():
			stage_flow_ui.close_active_modal()
		elif router != null and router.current_stage != null and router.current_stage.stage_id == StageEnums.EStageId.STAGE_GAME:
			router.enter_stage(StageEnums.EStageId.STAGE_PREPARE, _elapsed_total_ms)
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
	var delta_ms: float = minf(delta * 1000.0, 100.0)
	_accum_ms += delta_ms
	_elapsed_total_ms += int(delta_ms)

	var step_ms: float = float(GameObject.TICK_MS)
	while _accum_ms >= step_ms:
		_accum_ms -= step_ms
		router.step_tick(_elapsed_total_ms)
		if ctx != null and ctx.lucci_display != null:
			ctx.lucci_display.step_roll(50)
		if net_bridge != null:
			net_bridge.step_network(router.active_match, _elapsed_total_ms)

	if game_view != null and game_view.visible:
		game_view.sync_from_sim(int(_accum_ms))
	if audio_bridge != null:
		audio_bridge.sync_audio()
