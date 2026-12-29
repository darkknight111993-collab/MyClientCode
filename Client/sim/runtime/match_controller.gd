# @orig_class: MatchController (INVENTED_CLASS — Godot synthetic in-match orchestrator & local-server emulator; no RTTI in ca.exe)
# @c_ref: Orchestrates verified C mechanics ported inline (sub_72C5BC, sub_72EE99, sub_58F9A6, sub_72D669, sub_731176, sub_89CAC8, sub_71ADEC, sub_709D5E); collision/interaction delegated to CollidingObjectMan (GameContext::sub_6E21DB) & CollisionDetect (sub_6DAF1E).
class_name MatchController
extends RefCounted

signal stage_advance_requested(next_map_code: String, next_map_id: int, effect_sprite: String)
signal horde_challenge_prompt_requested(stage_no: int, next_map_code: String)
signal boss_stage_clear_received(stage_idx: int, is_final: bool)
signal boss_stage_change_received(map_theme_id: int, next_stage_idx: int, next_is_final: bool)
signal boss_stage_load_ready(next_map_code: String, next_map_id: int)

const DEFAULT_FUSE_TICKS: int = 90
const BLAST_DURATION_TICKS: int = 20
const TRAP_DURATION_TICKS: int = 150
const DEFAULT_MAX_BOMBS: int = 1
const DEFAULT_BOMB_POWER: int = 1
const MAX_BOMB_LIMIT: int = 8
const MAX_POWER_LIMIT: int = 7
const PUSH_BOX_HOLD_TICKS: int = 6
const WILD_GINSENG_TICKS: int = 333
const MYRIAD_GINSENG_TICKS: int = 600
const REMOTE_BOMB_FUSE_TICKS: int = 900

# Standard Win32 / ASCII virtual key codes dispatched into InputMan
const VK_RETURN: int = 13
const VK_SHIFT: int = 16
const VK_CTRL: int = 17
const VK_MENU: int = 18
const VK_ESCAPE: int = 27
const VK_SPACE: int = 32
const VK_LEFT: int = 37
const VK_UP: int = 38
const VK_RIGHT: int = 39
const VK_DOWN: int = 40
const VK_0: int = 48
const VK_1: int = 49
const VK_2: int = 50
const VK_3: int = 51
const VK_4: int = 52
const VK_5: int = 53
const VK_6: int = 54
const VK_7: int = 55
const VK_8: int = 56
const VK_9: int = 57
const VK_A: int = 65
const VK_D: int = 68
const VK_E: int = 69
const VK_F: int = 70
const VK_G: int = 71
const VK_Q: int = 81
const VK_R: int = 82
const VK_S: int = 83
const VK_W: int = 87
const VK_Z: int = 90
const VK_KP_0: int = 96
const VK_KP_1: int = 97
const VK_KP_2: int = 98
const VK_KP_3: int = 99
const VK_KP_4: int = 100
const VK_KP_5: int = 101
const VK_KP_6: int = 102
const VK_KP_ENTER: int = 108
const VK_LSHIFT: int = 160
const VK_RSHIFT: int = 161
const VK_LCONTROL: int = 162
const VK_RCONTROL: int = 163
const VK_LMENU: int = 164
const VK_RMENU: int = 165
const VK_EQUAL: int = 187
const VK_MINUS: int = 189
const VK_SLASH: int = 191

const CHAR_TEMPLATES: Array[String] = [
	"Character/C00_A",
	"Character/C01_A",
	"Character/C03_A",
	"Character/C05_A",
	"Character/C04_A",
	"Character/C06_A",
	"Character/C02_A",
	"Character/C07_A",
]

# Fallback per-character starting and maximum stats matching Assets/fx/Attr/BomberAttr/bomber_attr.json (0..7 C++ order)
const CHAR_BASE_STATS: Array[Dictionary] = [
	{"speed_init": 5, "speed_max": 7, "bombs_init": 1, "bombs_max": 10, "power_init": 1, "power_max": 7}, # 0: C00 (Dao)
	{"speed_init": 4, "speed_max": 8, "bombs_init": 2, "bombs_max": 7, "power_init": 1, "power_max": 9},  # 1: C01 (Dizni)
	{"speed_init": 5, "speed_max": 8, "bombs_init": 1, "bombs_max": 8, "power_init": 1, "power_max": 5},  # 2: C03 (Mos)
	{"speed_init": 4, "speed_max": 8, "bombs_init": 1, "bombs_max": 10, "power_init": 1, "power_max": 8}, # 3: C05 (Ethi)
	{"speed_init": 4, "speed_max": 8, "bombs_init": 2, "bombs_max": 9, "power_init": 1, "power_max": 6},  # 4: C04 (Marid)
	{"speed_init": 5, "speed_max": 9, "bombs_init": 1, "bombs_max": 6, "power_init": 1, "power_max": 7},  # 5: C06 (Bazzi)
	{"speed_init": 5, "speed_max": 8, "bombs_init": 1, "bombs_max": 6, "power_init": 2, "power_max": 7},  # 6: C02 (Uni)
	{"speed_init": 4, "speed_max": 8, "bombs_init": 1, "bombs_max": 9, "power_init": 2, "power_max": 8},  # 7: C07 (Kephi)
]

const BOMBER_ATTR_REL_DIR: String = "fx/Attr/BomberAttr"
const BOMBER_ATTR_DIR: String = "res://Assets/fx/Attr/BomberAttr"
const BOMBER_ATTR_PATH: String = "res://Assets/fx/Attr/BomberAttr/bomber_attr.json"
static var _bomber_attr_by_name: Dictionary = {}
static var _bomber_attr_loaded: bool = false


static func _resolve_bomber_attr_dir() -> String:
	var env_root: String = OS.get_environment("CA_ASSETS_ROOT").strip_edges()
	if not env_root.is_empty():
		var env_dir: String = env_root.path_join(BOMBER_ATTR_REL_DIR)
		if DirAccess.dir_exists_absolute(env_dir):
			return env_dir
	if not OS.has_feature("editor"):
		var exe_dir: String = OS.get_executable_path().get_base_dir().path_join("Assets").path_join(BOMBER_ATTR_REL_DIR)
		if DirAccess.dir_exists_absolute(exe_dir):
			return exe_dir
	return BOMBER_ATTR_DIR


static func _parse_bomber_attr_file(path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	var raw_txt: String = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(raw_txt)
	if not (parsed is Dictionary):
		return
	var chars_v: Variant = (parsed as Dictionary).get("characters", [])
	if not (chars_v is Array):
		return
	for raw_c in (chars_v as Array):
		if not (raw_c is Dictionary):
			continue
		var cd: Dictionary = raw_c as Dictionary
		var cname: String = str(cd.get("name", ""))
		var cid_val: int = int(cd.get("id", -1))
		var stat_entry: Dictionary = {
			"speed_init": int(cd.get("speed_start", cd.get("speed_init", 5))),
			"speed_max": int(cd.get("speed_max", 8)),
			"bombs_init": int(cd.get("bomb_start", cd.get("bombs_init", 1))),
			"bombs_max": int(cd.get("bomb_max", cd.get("bombs_max", 8))),
			"power_init": int(cd.get("power_start", cd.get("power_init", 1))),
			"power_max": int(cd.get("power_max", 7)),
		}
		if cid_val >= 0:
			_bomber_attr_by_name["#id:%d" % cid_val] = stat_entry
		if not cname.is_empty() and (cid_val < 20 or not _bomber_attr_by_name.has(cname)):
			_bomber_attr_by_name[cname] = stat_entry


static func _get_char_base_stats(char_id: int) -> Dictionary:
	if not _bomber_attr_loaded:
		_bomber_attr_loaded = true
		var resolved_dir: String = _resolve_bomber_attr_dir()
		var primary_path: String = resolved_dir.path_join("bomber_attr.json")
		_parse_bomber_attr_file(primary_path)
		var attr_dir: DirAccess = DirAccess.open(resolved_dir)
		if attr_dir != null:
			var json_files: Array[String] = []
			attr_dir.list_dir_begin()
			var fname: String = attr_dir.get_next()
			while not fname.is_empty():
				if not attr_dir.current_is_dir() and fname.to_lower().ends_with(".json"):
					json_files.append(fname)
				fname = attr_dir.get_next()
			attr_dir.list_dir_end()
			json_files.sort()
			for jf: String in json_files:
				var jpath: String = resolved_dir.path_join(jf)
				if jpath != primary_path:
					_parse_bomber_attr_file(jpath)
	var id_key: String = "#id:%d" % char_id
	if _bomber_attr_by_name.has(id_key):
		return _bomber_attr_by_name[id_key] as Dictionary
	var key: String = CharacterCatalog.get_bomber_attr_key(char_id)
	if _bomber_attr_by_name.has(key):
		return _bomber_attr_by_name[key] as Dictionary
	var fallback_idx: int = clampi(char_id, 0, CHAR_BASE_STATS.size() - 1)
	return CHAR_BASE_STATS[fallback_idx]

var ctx: AppContext = null
var game_stage: GameStage = null
var tile_grid: TileGrid = null

var bombers: Array[GOBomber] = []
var bomber_stats: Array[Dictionary] = []
var ai_players: Array[AIBattlePlayer] = []
var ai_battle_component: AIBattleComponent = AIBattleComponent.new()
var monster_component: MonsterComponent = MonsterComponent.new()
var stage_clear_component: StageClearComponent = StageClearComponent.new()
var mon_s2_component: MonSeason2Component = MonSeason2Component.new()
var mock_boss_server: MockBossServer = MockBossServer.new()
var use_mock_boss_server: bool = true
var stage_play_map: PlayMap = PlayMap.new()
var zombie_component: ZombieComponent = ZombieComponent.new()
var iam_boss_component: IamBossComponent = IamBossComponent.new()
var snowball_component: SnowBallFightComponent = SnowBallFightComponent.new()
var captain_component: CaptainComponent = CaptainComponent.new()
var gold_flag_component: GoldFlagComponent = GoldFlagComponent.new()
var _last_gold_flag_holder_slots: Dictionary = {}
var survival_component: SurvivalComponent = SurvivalComponent.new()
var hedgehog_component: HedgehogComponent = HedgehogComponent.new()
var confused_fight_component: ConfusedFightComponent = ConfusedFightComponent.new()
var timebomb_component: TimebombComponent = TimebombComponent.new()
var _timebomb_active: bool = false
var local_skill_char: SkillCharacter = SkillCharacter.new(0, 0)
var local_pet: GOPet = null
var local_pet_ai: PetAIFollowOwner = null
var local_pet_helper: PetHelper = PetHelper.new(1)
var local_pet_save_fx: PetSaveEffectOnOwner = PetSaveEffectOnOwner.new()
var local_avatar_decos: GOCharDecoratorSet = GOCharDecoratorSet.new()
var avatar_decos_by_slot: Dictionary = {} # slot -> GOCharDecoratorSet
var game_context: GameContext = GameContext.new()
var play_map: GamePlayMap = GamePlayMap.new()
var game_wnd: GameWnd = GameWnd.new()
var game_strategy: GameStrategy = GameStrategy.new()
var result_reward_dlg: GameResultRewardDlg = null
var ai_battle_result_dlg: DlgAIBattleResult = null
var mon_s2_result_dlg: MonSeason2ResultDlg = null
var antarctic_result_dlg: DlgAntarcticResult = null
var antarctic_daily_record_dlg: DlgAntarcticDailyRecord = null
var dyn_map_db: DynMapInfoDB = null
var current_stage_info: Dictionary = {}
var current_stage_idx: int = 0
var is_final_stage: bool = true
var stage_fail_flag: bool = false
var stage_fail_reason_a: int = 0
var stage_fail_reason_b: int = 0
var horde_challenge_pending: bool = false
var pending_next_stage_map_code: String = ""
var pending_stage_change_effect: String = ""
var outbound_boss_packets: Array[Dictionary] = []
var match_end_reason: String = ""
var match_winner_slot: int = -1
var match_winner_label: String = ""
var last_reward_summary: Dictionary = {}
var bombs: Array[GOBomb] = []
var bomb_fuses: Array[int] = []
var blasts: Array[Dictionary] = []
var flames: Array[GOFlame] = []
var bomb_explosion_effects: Array[GOBombExplosionEffect] = []
var bubbles: Dictionary = {}
var active_effects: Array[GOSimpleShowEffect] = []
var id_tags: Array[GOIdTag] = []
var field_items: Array[Dictionary] = []
var field_item_objs: Array[GOItem] = []
var item_belts: Array[ActiveItemMan] = []
var active_darts: Array[Dictionary] = []
var active_traps: Array[Dictionary] = []
var clone_bombers: Array[GOCloneBomber] = []
var monster_stop_ticks: int = 0
var scanner_ticks: int = 0
var _box_move_events: Array[Dictionary] = []
var fixed_boxes: Dictionary = {} # Vector2i -> GOTileBoxFixed
var movable_boxes: Dictionary = {} # Vector2i -> GOTileMoveAbleBox
var breaking_boxes: Array[GOTileBox] = [] # Boxes playing state 0 break animation
var ground_tiles: Dictionary = {} # Vector2i -> GOTileGround
var gbb_tiles: Dictionary = {} # pad_index: int -> GOTileGBB
var entrance_tiles: Array[GOTileEntrance] = []
var lap_tiles: Array[GOTileLap] = []
var max_lap_checkpoint_id: int = 0
var min_lap_checkpoint_id: int = 0
var static_tiles: Dictionary = {} # Vector2i -> GOTileStatic
var decorator_tiles: Array[GOTileDecorator] = []
var passable_tiles: Dictionary = {} # Vector2i -> GOTilePassable
var lucci_tiles: Dictionary = {} # Vector2i -> GOTileStaticLucci
var moving_lucci_effects: Array[GOMovingLucciEffect] = []
var item_effects: Array[GOItemEffect] = []
var kicked_object_effects: Array[GOKickedObjectEffect] = []
var spike_hazards: Array[Dictionary] = []
var hole_cells: Array[Vector2i] = []
var hole_group_cells: Dictionary = {} # ground_name -> Array[Vector2i]
var teleport_links: Dictionary = {} # Vector2i -> Vector2i
var _active_blast_hole_visited: Dictionary = {}
var _active_blast_wave_state: Dictionary = {} # Vector2i -> 1 (flame lit) | 2 (blocked by box), @c_ref: 0x0072AB7A

const RANDOM_ITEM_TABLE_SIZE: int = 32768 # 0x8000 slots (sub_8C287F / sub_89B521)
const ZOMBIE_ROLLER_PLAYER_SCALE: Array[int] = [13, 25, 38, 50, 63, 75, 88, 100] # sub_8C23C1

var map_name: String = ""
var map_bgm_path: String = ""
var match_map_theme_id: int = -1
var match_map_sub_type: int = 0
var match_is_bonus: bool = false
var match_ai_sub_mode: int = 0
var item_drop_rate: int = 100
var weighted_drops: Array[Dictionary] = []
var weighted_drops_total: int = 0
var cell_item_map: Dictionary = {}
var _broken_preassigned_cells: Dictionary = {}
var rng_state: int = 1337
var sim_tick_index: int = 0
var _prev_bomb_pressed: bool = false
var _prev_item_pressed: bool = false
var _prev_skill_pressed: bool = false
var _prev_ctrl_pressed: bool = false
var _prev_belt_keys: Array[bool] = [false, false, false, false, false, false]
var _prev_p2_bomb_pressed: bool = false
var _prev_p2_item_pressed: bool = false
var _prev_p2_ctrl_pressed: bool = false
var _prev_p2_belt_keys: Array[bool] = [false, false, false, false, false, false]
# Floating Etc/ItemBox state per local player (sub_5B8997 / sub_5B7676 / sub_5B8A8B)
# Cross layout cells on 110x110 Etc/ItemBox: (2,2) center + 8 arms; belt slots map to arms.
# Exact 24-slot 5x5 layout from dword_E2FFD8 (0xe2ffd8): 0..7 cross (+), 8..23 four 2x2 corner blocks
const ITEM_BOX_BELT_CELLS: Array[Vector2i] = [
	Vector2i(2, 1), Vector2i(1, 2), Vector2i(2, 3), Vector2i(3, 2), # 0..3 inner cross
	Vector2i(2, 0), Vector2i(0, 2), Vector2i(2, 4), Vector2i(4, 2), # 4..7 outer cross
	Vector2i(1, 1), Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, 0), # 8..11 block 1 (top-left 2x2)
	Vector2i(3, 1), Vector2i(4, 1), Vector2i(3, 0), Vector2i(4, 0), # 12..15 block 2 (top-right 2x2)
	Vector2i(1, 3), Vector2i(0, 3), Vector2i(1, 4), Vector2i(0, 4), # 16..19 block 3 (bottom-left 2x2)
	Vector2i(3, 3), Vector2i(4, 3), Vector2i(3, 4), Vector2i(4, 4), # 20..23 block 4 (bottom-right 2x2)
]
var item_box_open: Array[bool] = [false, false]
var item_box_cursor_idx: Array[int] = [0, 0]
var _prev_alt_pressed: Array[bool] = [false, false]
var _prev_box_dir: Array[int] = [-1, -1]
var _prev_esc_pressed: bool = false
var remote_controlled_slots: Dictionary = {} # slot -> true
var remote_slot_inputs: Dictionary = {} # slot -> {dir, place_bomb, use_needle}
var is_network_client: bool = false


func _init(p_ctx: AppContext, p_stage: GameStage = null) -> void:
	ctx = p_ctx
	game_stage = p_stage if p_stage != null else GameStage.new()
	game_stage.bind_match_controller(self)
	game_context = game_stage.ensure_game_context()
	tile_grid = TileGrid.new(15, 13)


func _next_rand(modulus: int) -> int:
	if modulus <= 1:
		return 0
	rng_state = (rng_state * 1103515245 + 12345) & 0x7FFFFFFF
	var hi15: int = (rng_state >> 16) & 0x7FFF
	if modulus <= RANDOM_ITEM_TABLE_SIZE:
		return hi15 % modulus
	return rng_state % modulus


func _clear_callback_cycles() -> void:
	if game_stage != null:
		game_stage.set_match_end_callback(Callable())
		game_stage.set_sub_tick_callback(Callable())
		game_stage.set_result_tick_callback(Callable())
		game_stage.bind_match_controller(null)
	for b: GOBomber in bombers:
		if b != null:
			b.set_bomb_blocked_callback(Callable())
			b.set_tile_passable_callback(Callable())
			b.set_tile_move_check_callback(Callable())
	for cb: GOCloneBomber in clone_bombers:
		if cb != null:
			cb.set_bomb_blocked_callback(Callable())
			cb.set_tile_move_check_callback(Callable())
	for bomb: GOBomb in bombs:
		if bomb != null:
			bomb.set_cell_callbacks(Callable(), Callable())
	for mb_v in movable_boxes.values():
		if mb_v is GOTileMoveAbleBox:
			(mb_v as GOTileMoveAbleBox).set_passable_lookup(Callable())
	for bb: GOTileBox in breaking_boxes:
		if bb is GOTileMoveAbleBox:
			(bb as GOTileMoveAbleBox).set_passable_lookup(Callable())
	for pt_v in passable_tiles.values():
		if pt_v is GOTilePassable:
			(pt_v as GOTilePassable).set_overlap_check_callback(Callable())


func dispose() -> void:
	_clear_callback_cycles()
	if game_context != null:
		game_context.clear_bombers()
	bombers = []
	clone_bombers.clear()
	bombs.clear()
	ai_players.clear()
	movable_boxes.clear()
	fixed_boxes.clear()
	breaking_boxes.clear()
	passable_tiles.clear()
	ground_tiles.clear()
	gbb_tiles.clear()
	entrance_tiles.clear()
	lap_tiles.clear()
	max_lap_checkpoint_id = 0
	min_lap_checkpoint_id = 0
	static_tiles.clear()
	decorator_tiles.clear()
	lucci_tiles.clear()
	flames.clear()
	bomb_explosion_effects.clear()
	bubbles.clear()
	active_effects.clear()
	id_tags.clear()
	field_item_objs.clear()
	item_belts.clear()
	moving_lucci_effects.clear()
	item_effects.clear()
	kicked_object_effects.clear()
	avatar_decos_by_slot.clear()
	game_stage = null
	tile_grid = null
	ctx = null


func load_map(map_data: Dictionary, id_to_name: Dictionary = {}, p_map_name: String = "", bot_count: int = 1, p_seed: int = 1337) -> void:
	_clear_callback_cycles()
	map_name = p_map_name if not p_map_name.is_empty() else ctx.selected_map_name
	map_bgm_path = str(map_data.get("bgm", ""))
	rng_state = p_seed
	sim_tick_index = 0
	_prev_bomb_pressed = false
	_prev_item_pressed = false
	_prev_skill_pressed = false
	_prev_ctrl_pressed = false
	_prev_belt_keys = [false, false, false, false, false, false]
	_prev_p2_bomb_pressed = false
	_prev_p2_item_pressed = false
	_prev_p2_ctrl_pressed = false
	_prev_p2_belt_keys = [false, false, false, false, false, false]
	item_box_open = [false, false]
	item_box_cursor_idx = [0, 0]
	_prev_alt_pressed = [false, false]
	_prev_box_dir = [-1, -1]
	_prev_esc_pressed = false
	match_winner_slot = -1
	match_winner_label = ""
	remote_controlled_slots.clear()
	remote_slot_inputs.clear()

	bombers = []
	bomber_stats.clear()
	item_belts.clear()
	ai_players.clear()
	ai_battle_component.clear_ai_players()
	monster_component.init_stage(1)
	monster_component.enabled = false
	stage_clear_component = StageClearComponent.new()
	mon_s2_component = MonSeason2Component.new()
	stage_play_map = PlayMap.new()
	zombie_component = ZombieComponent.new()
	iam_boss_component = IamBossComponent.new()
	snowball_component = SnowBallFightComponent.new()
	captain_component = CaptainComponent.new()
	gold_flag_component = GoldFlagComponent.new()
	_last_gold_flag_holder_slots.clear()
	survival_component = SurvivalComponent.new()
	hedgehog_component = HedgehogComponent.new()
	confused_fight_component = ConfusedFightComponent.new()
	timebomb_component = TimebombComponent.new()
	_timebomb_active = false
	local_skill_char = SkillCharacter.new(ctx.selected_character_id, 0)
	local_skill_char.skill_addon.equip_skill(RPGSkillDodge.new())
	local_skill_char.skill_addon.equip_skill(RPGSkillDefenseUp.new())
	local_pet = null
	local_pet_ai = null
	local_pet_helper = PetHelper.new(1)
	local_pet_save_fx = PetSaveEffectOnOwner.new()
	local_avatar_decos = GOCharDecoratorSet.new()
	avatar_decos_by_slot = {0: local_avatar_decos}
	game_context.reset(ctx.selected_game_mode, map_name, 180000)
	game_strategy = GameStrategy.new()
	result_reward_dlg = null
	ai_battle_result_dlg = null
	mon_s2_result_dlg = null
	antarctic_result_dlg = null
	antarctic_daily_record_dlg = null
	stage_fail_flag = false
	stage_fail_reason_a = 0
	stage_fail_reason_b = 0
	horde_challenge_pending = false
	pending_next_stage_map_code = ""
	pending_stage_change_effect = ""
	outbound_boss_packets.clear()
	if mock_boss_server != null:
		mock_boss_server.reset()
	match_end_reason = ""
	last_reward_summary = {}
	bombs.clear()
	bomb_fuses.clear()
	blasts.clear()
	flames.clear()
	bomb_explosion_effects.clear()
	kicked_object_effects.clear()
	bubbles.clear()
	active_effects.clear()
	id_tags.clear()
	field_items.clear()
	field_item_objs.clear()
	active_darts.clear()
	active_traps.clear()
	clone_bombers.clear()
	monster_stop_ticks = 0
	scanner_ticks = 0
	_box_move_events.clear()
	fixed_boxes.clear()
	movable_boxes.clear()
	breaking_boxes.clear()
	ground_tiles.clear()
	gbb_tiles.clear()
	entrance_tiles.clear()
	lap_tiles.clear()
	max_lap_checkpoint_id = 0
	min_lap_checkpoint_id = 0
	static_tiles.clear()
	decorator_tiles.clear()
	passable_tiles.clear()
	lucci_tiles.clear()
	moving_lucci_effects.clear()
	item_effects.clear()
	spike_hazards.clear()
	hole_cells.clear()
	hole_group_cells.clear()
	teleport_links.clear()
	_active_blast_hole_visited.clear()
	_active_blast_wave_state.clear()
	weighted_drops.clear()
	weighted_drops_total = 0
	cell_item_map.clear()
	_broken_preassigned_cells.clear()

	var tile_info_by_id: Dictionary = ctx.build_tile_info_by_id(id_to_name)
	tile_grid.load_from_map_dict(map_data, tile_info_by_id)
	ctx.grid_man.tile_size_px = TileGrid.TILE_SIZE
	ctx.grid_man.load_from_tile_grid(tile_grid)
	_init_special_tiles_from_grid(map_data)
	dyn_map_db = DynMapInfoDB.get_shared()
	current_stage_info = dyn_map_db.get_stage_info(map_name) if dyn_map_db != null else {}
	current_stage_idx = int(current_stage_info.get("stage_idx", 0))
	is_final_stage = bool(current_stage_info.get("is_final_stage", true))
	match_map_theme_id = int(map_data.get("theme_id", map_data.get("map_theme_id", -1)))
	match_map_sub_type = int(map_data.get("sub_type", map_data.get("map_sub_type", 0)))
	match_is_bonus = (ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_BONUS) or bool(map_data.get("is_bonus", false))
	match_ai_sub_mode = int(map_data.get("ai_sub_mode", 0))
	if match_map_theme_id < 0:
		var lower_mname: String = map_name.to_lower()
		if ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT:
			match_map_theme_id = 114
		elif ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_OLYMPIC:
			match_map_theme_id = 132
		elif "antarctic" in lower_mname:
			match_map_theme_id = StageClearComponent.LONG_TIME_MAP_TYPE
		elif "golemrun" in lower_mname:
			match_map_theme_id = 247
		elif int(current_stage_info.get("group_id", -1)) > 0 and str(current_stage_info.get("theme_name", "")) != "Monster":
			match_map_theme_id = int(current_stage_info.get("group_id", -1))
	var match_time_limit_ms: int = _resolve_match_time_limit_ms(ctx.selected_game_mode, match_map_theme_id, match_is_bonus)
	game_context.time_limit_ms = match_time_limit_ms
	game_stage.init_stage_for_match(
		ctx.selected_game_mode,
		map_name,
		tile_grid.cols,
		tile_grid.rows,
		tile_grid.spawns,
		match_map_theme_id,
		match_is_bonus,
		2 if ctx.is_two_player_mode() else 1,
		match_time_limit_ms
	)
	game_strategy = game_stage.game_strategy
	# Reuse the component created by GameStage.init_stage_for_match so both point to the same instance.
	for comp: GameComponent in game_stage.active_components:
		if comp is AIBattleComponent:
			ai_battle_component = comp as AIBattleComponent
		elif comp is StageClearComponent:
			stage_clear_component = comp as StageClearComponent
			monster_component = stage_clear_component
		elif comp is MonSeason2Component:
			mon_s2_component = comp as MonSeason2Component
			monster_component = mon_s2_component
		elif comp is ZombieComponent:
			zombie_component = comp as ZombieComponent
		elif comp is IamBossComponent:
			iam_boss_component = comp as IamBossComponent
		elif comp is SnowBallFightComponent:
			snowball_component = comp as SnowBallFightComponent
		elif comp is CaptainComponent:
			captain_component = comp as CaptainComponent
		elif comp is GoldFlagComponent:
			gold_flag_component = comp as GoldFlagComponent
		elif comp is SurvivalComponent:
			survival_component = comp as SurvivalComponent
		elif comp is HedgehogComponent:
			hedgehog_component = comp as HedgehogComponent
		elif comp is ConfusedFightComponent:
			confused_fight_component = comp as ConfusedFightComponent
		elif comp is TimebombComponent:
			timebomb_component = comp as TimebombComponent
	if ai_battle_component == null:
		ai_battle_component = AIBattleComponent.new()
	ai_battle_component.init_battle(clampi(ctx.ai_battle_tier, 1, 5), clampi(ctx.ai_battle_season, 1, 3) if ctx != null else 2)
	ai_battle_component.bind_grid_man(ctx.grid_man)

	# Exact CItemMan::Init (sub_89D56E + sub_8C23C1 + sub_8C20A1 + sub_8C287F):
	# RandomItemArray has 32768 (0x8000) slots initialized to empty (-1).
	# For each item i in ItemAttr:
	#   effective_weight = int(ItemAttr[i].values[0] * item_drop_rate / 100)
	#   if map.items overrides item i (including weight == 0 to disable), effective_weight = override
	# Remaining slots up to 32768 produce no item drop.
	ActiveItemMan.ensure_item_attr_loaded()
	item_drop_rate = maxi(int(map_data.get("item_drop_rate", 100)), 0)
	var map_overrides: Dictionary = {} # code -> {weight: int, name: String}
	var raw_items: Variant = map_data.get("items", [])
	if raw_items is Array:
		for raw_it in (raw_items as Array):
			if raw_it is Dictionary:
				var it: Dictionary = raw_it as Dictionary
				var raw_item_name: String = str(it.get("name", "")).strip_edges()
				var code: int = _item_name_to_code(raw_item_name)
				if code >= 0:
					map_overrides[code] = {
						"weight": maxi(int(it.get("weight", 0)), 0),
						"name": raw_item_name,
					}

	# sub_8C23C1 (ca_part2.c:100864-100906): Zombie maps scale overridden Roller (code 2) weight by player count.
	var is_zombie_map: bool = (ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_ZOMBIE) or map_name.to_lower().begins_with("zombie")
	if is_zombie_map and map_overrides.has(AssetEnums.EItemCode.ITEM_ROLLER):
		var roller_ov: Dictionary = map_overrides[AssetEnums.EItemCode.ITEM_ROLLER] as Dictionary
		var roller_w: int = int(roller_ov.get("weight", 0))
		if roller_w > 0:
			var pcount: int = clampi(1 + clampi(bot_count, 0, 7), 1, 8)
			roller_ov["weight"] = int((roller_w * ZOMBIE_ROLLER_PLAYER_SCALE[pcount - 1]) / 100)
			map_overrides[AssetEnums.EItemCode.ITEM_ROLLER] = roller_ov

	var base_weights: Dictionary = ActiveItemMan.get_base_drop_weights()
	var candidate_codes_map: Dictionary = {}
	for bk in base_weights.keys():
		candidate_codes_map[int(bk)] = true
	for ok in map_overrides.keys():
		candidate_codes_map[int(ok)] = true
	var candidate_codes: Array = candidate_codes_map.keys()
	candidate_codes.sort()

	for code_v in candidate_codes:
		var code: int = int(code_v)
		# sub_8C11D1(map_theme_id, code, 0) (ca.exe.c:1000435)
		if match_map_theme_id == 1 and (code == 7 or code == 8 or code == 11 or code == 34 or code == 36 or code == 38):
			continue
		if match_map_theme_id == 130 and (code == 7 or code == 8 or code == 11 or (code >= 34 and code <= 46) or code == 112):
			continue
		var base_w: int = int(base_weights.get(code, 0))
		var eff_w: int = int((base_w * item_drop_rate) / 100)
		var raw_nm: String = ""
		if map_overrides.has(code):
			var ov: Dictionary = map_overrides[code] as Dictionary
			eff_w = int(ov.get("weight", 0))
			raw_nm = str(ov.get("name", ""))
		if eff_w <= 0:
			continue
		# sub_8C287F (ca.exe.c:1001478): if a3 + total >= 0x8000, return 0 and break without partial fill.
		if weighted_drops_total + eff_w >= RANDOM_ITEM_TABLE_SIZE:
			break
		var tpl_name: String = _resolve_item_template_name(code, raw_nm)
		weighted_drops.append({
			"code": code,
			"name": tpl_name,
			"weight": eff_w,
		})
		weighted_drops_total += eff_w

	var raw_cell_items: Variant = map_data.get("cell_items", [])
	if raw_cell_items is Array:
		for raw_ci in (raw_cell_items as Array):
			if raw_ci is Dictionary:
				var ci: Dictionary = raw_ci as Dictionary
				var cx: int = int(ci.get("x", -1))
				var cy: int = int(ci.get("y", -1))
				var ci_raw_name: String = str(ci.get("name", "")).strip_edges()
				var code: int = _item_name_to_code(ci_raw_name)
				if cx >= 0 and cy >= 0 and code >= 0:
					var ci_name: String = _resolve_item_template_name(code, ci_raw_name)
					var ci_chance: int = clampi(int(ci.get("chance", 100)), 0, 100)
					var ci_pt: GOTilePassable = passable_tiles.get(Vector2i(cx, cy), null) as GOTilePassable
					var ci_pass_blocked: bool = ci_pt != null and not ci_pt.can_entity_rest_on_tile()
					if not tile_grid.is_box_blocked(cx, cy) and not tile_grid.is_static_blocked(cx, cy):
						if not tile_grid.is_ground_blocked(cx, cy) and not ci_pass_blocked:
							if ci_chance >= 100 or _next_rand(100) < ci_chance:
								field_items.append({
									"col": cx,
									"row": cy,
									"item_code": code,
									"name": ci_name,
									"obj": _create_field_item_obj(cx, cy, code, ci_name),
								})
					else:
						cell_item_map[Vector2i(cx, cy)] = {
							"code": code,
							"name": ci_name,
							"chance": ci_chance,
						}

	_preassign_hidden_box_items()

	_spawn_bombers(clampi(bot_count, 0, 7))
	_init_local_pet_and_cosmetics()
	_init_special_mode()
	play_map.bind_tile_grid(map_name, tile_grid, map_bgm_path)
	game_wnd.init_for_match(bombers.size(), tile_grid.cols, tile_grid.rows, game_stage.time_limit_ms)
	game_context.push_event(_make_match_event("match_start", 0, -1, {"map": map_name}, 0))
	game_stage.game_mode = ctx.selected_game_mode
	game_stage.bind_match_controller(self)
	game_stage.set_sub_tick_callback(Callable(self, "_on_stage_sub_tick"))
	game_stage.set_result_tick_callback(Callable(self, "_on_stage_result_tick"))
	game_stage.set_match_end_callback(Callable(self, "_on_stage_timeout"))
	game_stage.start_match(game_stage.time_limit_ms, 0)
	ctx.emit_sound(425 + (_next_rand(4) % 4)) # Wave/Ntc_GameStart1..4
	var banner_sfx: int = StageClearComponent.get_start_banner_sound_id(match_map_theme_id) if monster_component == stage_clear_component else -1
	if banner_sfx >= 0:
		ctx.emit_sound(banner_sfx)
	var match_bgm: String = _resolve_match_bgm()
	if not match_bgm.is_empty():
		game_stage.active_bgm = match_bgm
		ctx.request_stage_bgm(match_bgm)


static func _resolve_match_time_limit_ms(e_game_mode: int, map_theme_id: int, is_bonus: bool) -> int:
	# @c_ref: sub_7563FC (ca_part1.c:696305-696373 / code_0346.c), sub_7DB74D (ca_part1.c:816557-816610 / code_0402.c)
	var comp_case: int = GameStage.resolve_cpp_component_case(e_game_mode, map_theme_id, is_bonus)
	if comp_case == StageClearComponent.MODE_CASE_ID:
		return StageClearComponent.compute_time_limit_ms(map_theme_id)
	if comp_case == MonSeason2Component.MODE_CASE_ID:
		return MonSeason2Component.TIME_LIMIT_MS
	return 180000


func _resolve_match_bgm() -> String:
	match ctx.selected_game_mode:
		GameplayEnums.EGameMode.MODE_ZOMBIE:
			return "Mp3/Zombie"
		GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT:
			return "Mp3/SnowBallFight"
		GameplayEnums.EGameMode.MODE_IAM_BOSS:
			return "Mp3/IamBoss"
		GameplayEnums.EGameMode.MODE_MONSTER:
			# @c_ref: sub_754AC5 (ca_part1.c:695159) prefers map/<Bgm>; Mp3/boss exists in sub_BFE1A4 (0xC4ED18).
			return map_bgm_path if not map_bgm_path.is_empty() else "Mp3/boss"
		GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
			# @c_ref: sub_754AC5 prefers map/<Bgm>; Mp3/M2_Sand_Normal exists in sub_BFE1A4 (0xC4E6D4).
			return map_bgm_path if not map_bgm_path.is_empty() else "Mp3/M2_Sand_Normal"
		GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT:
			return "Mp3/ConfusedFight_Normal"
		_:
			if not map_bgm_path.is_empty():
				return map_bgm_path
			return "Mp3/Patrit"


static func _detect_map_symmetry_axis(grid: TileGrid, spawn_list: Array[Vector2i]) -> int:
	# Returns: 0 = center/both, 1 = horizontal (left<->right), 2 = vertical (top<->bottom)
	if grid == null or grid.cols <= 1 or grid.rows <= 1:
		return 0
	var cols: int = grid.cols
	var rows: int = grid.rows
	var h_score: float = 0.0
	var v_score: float = 0.0
	var c_score: float = 0.0
	var total: float = 0.0
	for y in range(rows):
		for x in range(cols):
			var cls: int = 2 if grid.is_solid_blocked(x, y) else (1 if grid.is_box_blocked(x, y) else 0)
			var w: float = 2.0 if cls == 2 else 1.0
			total += w
			var mx: int = cols - 1 - x
			var my: int = rows - 1 - y
			var h_cls: int = 2 if grid.is_solid_blocked(mx, y) else (1 if grid.is_box_blocked(mx, y) else 0)
			var v_cls: int = 2 if grid.is_solid_blocked(x, my) else (1 if grid.is_box_blocked(x, my) else 0)
			var c_cls: int = 2 if grid.is_solid_blocked(mx, my) else (1 if grid.is_box_blocked(mx, my) else 0)
			if h_cls == cls:
				h_score += w
			if v_cls == cls:
				v_score += w
			if c_cls == cls:
				c_score += w
	var sp_set: Dictionary = {}
	for sp: Vector2i in spawn_list:
		sp_set[sp] = true
	for sp: Vector2i in spawn_list:
		total += 3.0
		var mx: int = cols - 1 - sp.x
		var my: int = rows - 1 - sp.y
		if sp_set.has(Vector2i(mx, sp.y)):
			h_score += 3.0
		if sp_set.has(Vector2i(sp.x, my)):
			v_score += 3.0
		if sp_set.has(Vector2i(mx, my)):
			c_score += 3.0
	if total <= 0.0:
		return 0
	var hr: float = h_score / total
	var vr: float = v_score / total
	var cr: float = c_score / total
	if hr >= 0.85 and hr > vr + 0.05 and hr > cr + 0.02:
		return 1
	if vr >= 0.85 and vr > hr + 0.05 and vr > cr + 0.02:
		return 2
	return 0


static func _assign_symmetric_team_spawns(
	spawn_list: Array[Vector2i],
	slot_teams: Array[int],
	cols: int,
	rows: int,
	sym_axis: int = 0
) -> Array[Vector2i]:
	var count: int = mini(slot_teams.size(), spawn_list.size())
	var out: Array[Vector2i] = []
	out.resize(count)
	if count <= 1:
		for i in range(count):
			out[i] = spawn_list[i]
		return out

	# Group slot indices by team in first-seen order (slot 0's team leads).
	var team_order: Array[int] = []
	var team_slots: Dictionary = {}
	for s in range(count):
		var t: int = slot_teams[s]
		if not team_slots.has(t):
			team_order.append(t)
			team_slots[t] = []
		(team_slots[t] as Array).append(s)

	if team_order.size() < 2:
		for i in range(count):
			out[i] = spawn_list[i]
		return out

	var remaining: Array[Vector2i] = spawn_list.duplicate()

	var anchors: Array[Vector2i] = []
	var first_anchor: Vector2i = remaining[0]
	var max_x: int = maxi(cols - 1, 0)
	var max_y: int = maxi(rows - 1, 0)
	var mirror_target: Vector2i
	if sym_axis == 1:
		mirror_target = Vector2i(max_x - first_anchor.x, first_anchor.y)
	elif sym_axis == 2:
		mirror_target = Vector2i(first_anchor.x, max_y - first_anchor.y)
	else:
		mirror_target = Vector2i(max_x - first_anchor.x, max_y - first_anchor.y)
	var mid_x: float = float(max_x) * 0.5
	var mid_y: float = float(max_y) * 0.5

	for ti in range(team_order.size()):
		var t: int = team_order[ti]
		var members: Array = team_slots[t] as Array
		if remaining.is_empty():
			break

		var anchor_idx: int = 0
		if ti == 1:
			# Second team prefers the spawn closest to the mirror of the first team's anchor.
			var best_mirror_dist: int = 999999
			for ri in range(remaining.size()):
				var md: int = absi(remaining[ri].x - mirror_target.x) + absi(remaining[ri].y - mirror_target.y)
				if md < best_mirror_dist:
					best_mirror_dist = md
					anchor_idx = ri
		elif ti > 1:
			# Additional teams maximize minimum Manhattan distance to existing team anchors.
			var best_min_d: int = -1
			for ri in range(remaining.size()):
				var min_d: int = 999999
				for a: Vector2i in anchors:
					var d: int = absi(remaining[ri].x - a.x) + absi(remaining[ri].y - a.y)
					if d < min_d:
						min_d = d
				if min_d > best_min_d:
					best_min_d = min_d
					anchor_idx = ri

		var team_anchor: Vector2i = remaining[anchor_idx]
		remaining.remove_at(anchor_idx)
		anchors.append(team_anchor)
		out[int(members[0])] = team_anchor

		# Cluster teammates on the remaining spawns closest to their team anchor (prefer same half on H/V maps).
		for mi in range(1, members.size()):
			if remaining.is_empty():
				break
			var best_ri: int = 0
			var best_d: int = 999999
			for ri in range(remaining.size()):
				var cand: Vector2i = remaining[ri]
				var d: int = absi(cand.x - team_anchor.x) + absi(cand.y - team_anchor.y)
				if sym_axis == 1 and team_order.size() == 2:
					if (cand.x < mid_x) != (team_anchor.x < mid_x):
						d += 1000
				elif sym_axis == 2 and team_order.size() == 2:
					if (cand.y < mid_y) != (team_anchor.y < mid_y):
						d += 1000
				if d < best_d:
					best_d = d
					best_ri = ri
			out[int(members[mi])] = remaining[best_ri]
			remaining.remove_at(best_ri)
	return out


func _spawn_bombers(bot_count: int) -> void:
	var spawn_list: Array[Vector2i] = []
	for sp: Vector2i in tile_grid.spawns:
		if tile_grid.is_in_bounds(sp.x, sp.y):
			spawn_list.append(sp)
	if spawn_list.is_empty():
		spawn_list = [
			Vector2i(1, 1),
			Vector2i(maxi(tile_grid.cols - 2, 1), maxi(tile_grid.rows - 2, 1)),
			Vector2i(maxi(tile_grid.cols - 2, 1), 1),
			Vector2i(1, maxi(tile_grid.rows - 2, 1)),
		]

	var layout: int = PrepareStage.get_layout_for_mode(ctx.selected_game_mode)
	var is_2p: bool = ctx.is_two_player_mode()
	var human_count: int = 2 if is_2p else 1
	var active_ai_enemies: Array[int] = []
	var effective_bots: int = bot_count
	if layout == PrepareStage.LAYOUT_PVE_4:
		effective_bots = clampi(bot_count, 0, maxi(4 - human_count, 0))
	elif layout == PrepareStage.LAYOUT_AI_BATTLE:
		ctx.sync_ai_enemy_slots_from_count()
		active_ai_enemies = ctx.get_active_ai_enemy_indices()
		effective_bots = clampi(ctx.ai_ally_count + active_ai_enemies.size(), 1, maxi(8 - human_count, 1))
	elif layout == PrepareStage.LAYOUT_PRACTICE:
		effective_bots = 0 if is_2p else (1 if ctx.practice_dummy_enabled else 0)
	else:
		effective_bots = clampi(bot_count, 0, maxi(8 - human_count, 0))

	var requested_players: int = human_count + effective_bots
	if spawn_list.size() < requested_players:
		for r in range(1, maxi(tile_grid.rows - 1, 2)):
			for c in range(1, maxi(tile_grid.cols - 1, 2)):
				if spawn_list.size() >= requested_players:
					break
				var cand := Vector2i(c, r)
				if spawn_list.has(cand):
					continue
				if not tile_grid.is_solid_blocked(c, r):
					spawn_list.append(cand)
			if spawn_list.size() >= requested_players:
				break
	var total_players: int = mini(requested_players, spawn_list.size())
	var is_ai_mode: bool = (ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_AI_BATTLE)
	var spawned_bombers: Array[GOBomber] = game_stage.spawn_match_bombers(
		total_players,
		match_map_theme_id,
		match_map_sub_type,
		is_ai_mode,
		match_ai_sub_mode
	)
	bombers = spawned_bombers
	var slot_teams: Array[int] = []
	for slot_t in range(spawned_bombers.size()):
		if layout == PrepareStage.LAYOUT_PVE_4:
			slot_teams.append(GameplayEnums.ETeamColor.TEAM_RED)
		elif layout == PrepareStage.LAYOUT_AI_BATTLE:
			slot_teams.append(GameplayEnums.ETeamColor.TEAM_RED if slot_t < (human_count + ctx.ai_ally_count) else GameplayEnums.ETeamColor.TEAM_BLUE)
		elif slot_t < ctx.room_slot_teams.size():
			slot_teams.append(ctx.room_slot_teams[slot_t])
		else:
			slot_teams.append(GameplayEnums.ETeamColor.TEAM_RED if slot_t == 0 else (GameplayEnums.ETeamColor.TEAM_BLUE + slot_t - 1))
	var sym_axis: int = _detect_map_symmetry_axis(tile_grid, spawn_list)
	var assigned_spawns: Array[Vector2i] = _assign_symmetric_team_spawns(spawn_list, slot_teams, tile_grid.cols, tile_grid.rows, sym_axis)
	var ai_battle_enemy_idx: int = 0
	for slot in range(spawned_bombers.size()):
		var sp: Vector2i = assigned_spawns[slot]
		# Ensure spawn tile itself is clear so the bomber never spawns inside a wall/box.
		_remove_box_for_spawn(sp.x, sp.y)

		var is_local_p2: bool = is_2p and slot == 1
		var is_ai_slot: bool = (slot > 0) and (not is_local_p2)

		var b: GOBomber = spawned_bombers[slot]
		b.reset_attrs()
		b.player_slot = slot
		b.team_color = slot_teams[slot]
		var is_ai_battle_enemy: bool = (
			is_ai_slot
			and ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_AI_BATTLE
			and b.team_color == GameplayEnums.ETeamColor.TEAM_BLUE
		)
		var cur_ai_enemy_slot: int = ai_battle_enemy_idx
		if is_ai_battle_enemy and ai_battle_enemy_idx < active_ai_enemies.size():
			cur_ai_enemy_slot = active_ai_enemies[ai_battle_enemy_idx]
		if slot == 0:
			b.set_char_id_and_avatar(CharacterCatalog.normalize_char_id(ctx.selected_character_id), b.team_color)
		elif is_local_p2:
			b.set_char_id_and_avatar(CharacterCatalog.normalize_char_id(ctx.selected_character_id_p2), b.team_color)
		elif is_ai_battle_enemy:
			b.set_char_id_and_avatar(ctx.get_ai_enemy_char_id(cur_ai_enemy_slot), b.team_color)
			ai_battle_enemy_idx += 1
		else:
			b.set_char_id_and_avatar((ctx.selected_character_id + slot) % CHAR_TEMPLATES.size(), b.team_color)
		var slot_ai_lv: int = ai_battle_component.stage_level
		if is_ai_slot and ctx != null:
			if ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_AI_BATTLE:
				slot_ai_lv = clampi(ctx.ai_battle_tier, 1, 5)
				if is_ai_battle_enemy:
					var prep_slot: int = 4 + cur_ai_enemy_slot
					if prep_slot >= 0 and prep_slot < ctx.ai_slot_levels.size():
						slot_ai_lv = clampi(ctx.ai_slot_levels[prep_slot], 1, 5)
					elif slot >= 0 and slot < ctx.ai_slot_levels.size():
						slot_ai_lv = clampi(ctx.ai_slot_levels[slot], 1, 5)
				elif slot >= 0 and slot < ctx.ai_slot_levels.size():
					slot_ai_lv = clampi(ctx.ai_slot_levels[slot], 1, 5)
			elif ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_PRACTICE:
				if slot >= 0 and slot < ctx.practice_bot_levels.size():
					slot_ai_lv = clampi(ctx.practice_bot_levels[slot], 1, 5)
		b.bind_template(CharacterCatalog.get_template_name(b.char_id), -1, [])
		if b is GOGameBomber:
			var gb_ind: GOGameBomber = b as GOGameBomber
			if is_2p and (slot == 0 or slot == 1):
				if gb_ind.overhead_indicator != null:
					gb_ind.overhead_indicator.bind_template("Game/SelfIndicator00" if slot == 0 else "Game/SelfIndicator01", -1, [])
				gb_ind.set_overhead_indicator_state(0 if slot == 0 else 1, false)
			elif not is_2p and slot == 0:
				if gb_ind.overhead_indicator != null:
					gb_ind.overhead_indicator.bind_template("Game/SelfIndicator", -1, [])
				gb_ind.set_overhead_indicator_state(0, false)
		var cstats: Dictionary = _get_char_base_stats(b.char_id)
		if is_ai_battle_enemy and b.char_id >= CharacterCatalog.CHAR_N01 and b.char_id <= CharacterCatalog.CHAR_C15_EVENT:
			cstats = AIBattleUtil.apply_ai_battle_stat_override(cstats, b.char_id, clampi(slot_ai_lv - 1, 0, 6))
		var init_speed: int = int(cstats["speed_init"])
		var max_speed: int = int(cstats["speed_max"])
		var init_bombs: int = int(cstats["bombs_init"])
		var max_bombs_cap: int = int(cstats["bombs_max"])
		var init_power: int = int(cstats["power_init"])
		var max_power_cap: int = int(cstats["power_max"])
		b.base_speed = init_speed
		b.speed_cap = max_speed
		var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(sp.x, sp.y)
		b.clamp_pos_and_set_bound(anchor.x, anchor.y, tile_grid.rows)
		b.set_valid(true)
		b.sync_last_update_pos()
		b.move_dir = GOBomberBase.DIR_DOWN
		var intro_ticks: int = 75 if AIBattleUtil.is_special_entrance_event_npc(b.char_id) else 78
		b.play_action_state(GOBomber.STATE_START, intro_ticks) # 24 = Match Start / Event NPC 75-tick intro
		b.set_map_grid(tile_grid)
		b.set_bomb_blocked_callback(Callable(self, "_is_bomb_blocking_for_bomber").bind(slot))
		b.set_tile_passable_callback(Callable(self, "_on_bomber_crossed_cell").bind(slot))
		b.set_tile_move_check_callback(Callable(self, "_can_bomber_cross_tile").bind(slot))
		var new_belt := ActiveItemMan.new()
		if ctx != null and (slot == 0 or is_local_p2):
			new_belt.unlocked_blocks = ctx.get_item_box_unlocked_blocks(1 if is_local_p2 else 0)
		item_belts.append(new_belt)
		var label_name: String = ctx.player_name if slot == 0 else (
			ctx.player2_name if is_local_p2 else CharacterCatalog.get_char_name_vn(b.char_id)
		)
		var base_lv: int = maxi(ctx.user_dynamic_info.level, 1) if (ctx != null and ctx.user_dynamic_info != null) else 1
		var is_practice_bot: bool = is_ai_slot and ctx != null and ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_PRACTICE
		var is_ai_battle_bot: bool = is_ai_slot and ctx != null and ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_AI_BATTLE
		var slot_lv: int = base_lv if (slot == 0 or is_local_p2) else (
			AIBattleUtil.get_ai_level_badge_value(slot_ai_lv) if (is_ai_battle_bot or is_practice_bot) else maxi(1, base_lv + slot * 3)
		)
		bomber_stats.append({
			"is_ai": is_ai_slot,
			"is_human": not is_ai_slot,
			"display_name": label_name,
			"level": slot_lv,
			"ai_level": slot_ai_lv if is_ai_slot else 0,
			"init_bombs": init_bombs,
			"max_bombs_cap": max_bombs_cap,
			"max_bombs": init_bombs,
			"init_power": init_power,
			"max_power_cap": max_power_cap,
			"bomb_power": init_power,
			"init_speed": init_speed,
			"needles": 0,
			"can_kick": false,
			"can_punch": false,
			"ship_id": 0,
			"ship_fire_cd": 0,
			"shark_eaten_bombs": 0,
			"ginseng_ticks": 0,
			"ginseng_saved_bombs": init_bombs,
			"ginseng_saved_power": init_power,
			"ginseng_saved_speed": init_speed,
			"fast_cast_ticks": 0,
			"push_dir": -1,
			"push_target": Vector2i(-1, -1),
			"push_ticks": 0,
			"trap_timer": 0,
			"ai_dir": -1,
			"ai_think_timer": 0,
			"bomb_cooldown": 0,
			"ice_last_dir": -1,
			"teleport_cooldown": 0,
		})
		if is_ai_slot:
			var ai_p: AIBattlePlayer = AIBattlePlayer.new(slot, b, tile_grid, slot_ai_lv)
			ai_p.smart_mode = true
			ai_p.bind_npc_profile(b.char_id, ctx.ai_battle_season if ctx != null else 2)
			ai_p.set_grid_man(ai_battle_component.grid_man)
			ai_p.set_difficulty_tier(slot_ai_lv)
			if b is GOAIBattleBomber:
				(b as GOAIBattleBomber).ai_controller = ai_p
			ai_battle_component.register_ai_player(ai_p, true)
			ai_players.append(ai_p)
		game_context.register_slot(GameSessionSlot.new(slot, label_name, b.team_color, b.char_id, is_ai_slot))
		var tag: GOIdTag = GOIdTag.new(label_name, slot)
		tag.bind_to_bomber(b)
		id_tags.append(tag)


func set_slot_remote_controlled(slot: int, enabled: bool) -> void:
	if enabled:
		remote_controlled_slots[slot] = true
		if slot >= 0 and slot < bomber_stats.size():
			bomber_stats[slot]["is_ai"] = false
	else:
		remote_controlled_slots.erase(slot)
		if slot > 0 and slot < bomber_stats.size():
			var is_local_p2: bool = ctx != null and ctx.is_two_player_mode() and slot == 1
			bomber_stats[slot]["is_ai"] = not is_local_p2


func apply_remote_input(slot: int, move_dir: int, place_bomb: bool = false, use_needle: bool = false) -> void:
	remote_slot_inputs[slot] = {
		"dir": move_dir,
		"place_bomb": place_bomb,
		"use_needle": use_needle,
	}


func export_net_snapshot() -> Dictionary:
	var b_arr: Array = []
	for i in range(bombers.size()):
		var b: GOBomber = bombers[i]
		b_arr.append({
			"slot": i,
			"x": b.pos_x,
			"y": b.pos_y,
			"dir": b.move_dir,
			"state": b.state,
			"trapped": b.is_trapped,
			"dead": b.is_dead,
		})
	var bomb_arr: Array = []
	for i in range(bombs.size()):
		var bm: GOBomb = bombs[i]
		if bm.is_valid:
			bomb_arr.append({
				"col": bm.grid_col,
				"row": bm.grid_row,
				"owner": bm.owner_slot,
				"power": bm.power,
				"fuse": bomb_fuses[i] if i < bomb_fuses.size() else 0,
			})
	return {
		"tick": sim_tick_index,
		"map": map_name,
		"mode": ctx.selected_game_mode,
		"round_state": game_stage.round_state,
		"game_result": game_stage.game_result,
		"bombers": b_arr,
		"bombs": bomb_arr,
	}


func apply_net_snapshot(snap: Dictionary) -> void:
	var b_arr: Variant = snap.get("bombers", [])
	if b_arr is Array:
		for raw_b in (b_arr as Array):
			if not (raw_b is Dictionary):
				continue
			var bd: Dictionary = raw_b as Dictionary
			var slot: int = int(bd.get("slot", -1))
			if slot < 0 or slot >= bombers.size():
				continue
			var b: GOBomber = bombers[slot]
			b.clamp_pos_and_set_bound(int(bd.get("x", b.pos_x)), int(bd.get("y", b.pos_y)), tile_grid.rows)
			b.move_dir = int(bd.get("dir", b.move_dir))
			b.trap_bubble_state = 0 if bool(bd.get("trapped", false)) else -1
			if bool(bd.get("dead", false)) and not b.is_dead:
				b.is_dead = true
				b.is_popped = true
			if b.is_trapped and not b.is_dead:
				b.idle_ticks = 0
				b.action_state_ticks = 0
				b.custom_state_name = ""
				if b.state != GOBomber.STATE_LOCKED_IN:
					b.set_state_and_reset(GOBomber.STATE_LOCKED_IN)
	var rs: int = int(snap.get("round_state", game_stage.round_state))
	if rs == StageEnums.EGameRoundState.ROUND_RESULT and game_stage.round_state != StageEnums.EGameRoundState.ROUND_RESULT:
		game_stage.finish_match(int(snap.get("game_result", GameplayEnums.EGameResult.RESULT_DRAW)))


func _is_bomb_blocking_for_bomber(col: int, row: int, slot: int) -> bool:
	var bomb_idx: int = find_bomb_at_cell(col, row)
	if bomb_idx < 0:
		return false
	if slot >= 0 and slot < bombers.size():
		var b: GOBomber = bombers[slot]
		var hb: Rect2i = b.get_bomb_core_hitbox()
		var bomb_rect: Rect2i = Rect2i(col * TileGrid.TILE_SIZE, row * TileGrid.TILE_SIZE, TileGrid.TILE_SIZE, TileGrid.TILE_SIZE)
		# Classic Crazy Arcade rule (sub_59DA6F): 10x10 inner core allows walking off an overlapped bomb,
		# while blocking re-entry once the core leaves the bomb tile.
		if hb.intersects(bomb_rect):
			return false
	return true


func find_bomb_at_cell(col: int, row: int) -> int:
	for i in range(bombs.size()):
		if bombs[i].is_valid and bombs[i].grid_col == col and bombs[i].grid_row == row:
			return i
	return -1


func _is_cell_occupied_by_actor(col: int, row: int, ignore_slot: int = -1, ignore_flying: bool = false) -> bool:
	for i in range(bombers.size()):
		if i == ignore_slot:
			continue
		var b: GOBomber = bombers[i]
		if b.is_dead or not b.is_valid:
			continue
		if ignore_flying and b.is_flying_mount():
			continue
		var c: Vector2i = b.get_grid_cell()
		if c.x == col and c.y == row:
			return true
	if monster_component.enabled:
		for mon: GONpcObject in monster_component.monsters:
			if mon == null or not mon.is_valid or mon.hp <= 0:
				continue
			var mc: Vector2i = TileGrid.pixel_to_grid(mon.pos_x + 20, mon.pos_y - 19)
			if mc.x == col and mc.y == row:
				return true
	return false


# @c_ref: 0x0072C5BC / 0x0072EE99 (ca_part1.c:661121..661179, 663224..663266)
func _can_kick_bomb_into_cell(
	from_col: int,
	from_row: int,
	to_col: int,
	to_row: int,
	kick_dir: int,
	self_bomb: GOBomb,
	ignore_slot: int = -1
) -> bool:
	if kick_dir < 0 or kick_dir >= 4:
		return false
	if tile_grid.has_cell_pin_dir(from_col, from_row, -1):
		return false
	var src_pt: GOTilePassable = passable_tiles.get(Vector2i(from_col, from_row), null) as GOTilePassable
	if src_pt != null and not src_pt.can_bomb_exit_dir(kick_dir):
		return false
	if not tile_grid.is_in_bounds(to_col, to_row):
		return false
	if tile_grid.is_solid_blocked(to_col, to_row) or tile_grid.is_box_blocked(to_col, to_row):
		return false
	for b: GOBomb in bombs:
		if b.is_valid and b != self_bomb and b.grid_col == to_col and b.grid_row == to_row:
			return false
	var dst_has_center_pin: bool = tile_grid.has_cell_pin_dir(to_col, to_row, -1)
	if not dst_has_center_pin and _is_cell_occupied_by_actor(to_col, to_row, ignore_slot, true):
		return false
	var dst_pt: GOTilePassable = passable_tiles.get(Vector2i(to_col, to_row), null) as GOTilePassable
	if dst_pt != null:
		if not dst_pt.can_bomb_enter_dir(kick_dir):
			return false
		# If tile cannot be rested on / walked into (e.g. Line01 b4=[0,0,0,0], b8=[1,0,1,0]),
		# C peeks 1 cell beyond so the kicked bomb passes straight through and never rests on Line01.
		if not dst_pt.can_walk_enter_dir(kick_dir) and not dst_has_center_pin:
			if not dst_pt.can_bomb_exit_dir(kick_dir):
				return false
			var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[kick_dir]
			var beyond_col: int = to_col + delta.x
			var beyond_row: int = to_row + delta.y
			if not tile_grid.is_in_bounds(beyond_col, beyond_row):
				return false
			if tile_grid.is_solid_blocked(beyond_col, beyond_row) or tile_grid.is_box_blocked(beyond_col, beyond_row):
				return false
			for b2: GOBomb in bombs:
				if b2.is_valid and b2 != self_bomb and b2.grid_col == beyond_col and b2.grid_row == beyond_row:
					return false
			var beyond_has_center_pin: bool = tile_grid.has_cell_pin_dir(beyond_col, beyond_row, -1)
			if not beyond_has_center_pin and _is_cell_occupied_by_actor(beyond_col, beyond_row, ignore_slot, true):
				return false
			var beyond_pt: GOTilePassable = passable_tiles.get(Vector2i(beyond_col, beyond_row), null) as GOTilePassable
			if beyond_pt != null and not beyond_pt.can_bomb_enter_dir(kick_dir):
				return false
	return true


# @orig_method: 0x0072EE99 CMap::CalcSlideDest (ca_part1.c:663224..663266)
func _calc_kick_slide_dest(
	from_col: int,
	from_row: int,
	kick_dir: int,
	self_bomb: GOBomb,
	ignore_slot: int = -1
) -> Vector2i:
	var dir_idx: int = clampi(kick_dir, 0, 3)
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir_idx]
	var cur_c: int = from_col
	var cur_r: int = from_row
	var best_c: int = from_col
	var best_r: int = from_row
	var max_steps: int = tile_grid.cols + tile_grid.rows
	for _s in range(max_steps):
		var nc: int = cur_c + delta.x
		var nr: int = cur_r + delta.y
		if not _can_kick_bomb_into_cell(cur_c, cur_r, nc, nr, dir_idx, self_bomb, ignore_slot):
			break
		cur_c = nc
		cur_r = nr
		var dst_has_pin: bool = tile_grid.has_cell_pin_dir(nc, nr, -1)
		var dst_pt: GOTilePassable = passable_tiles.get(Vector2i(nc, nr), null) as GOTilePassable
		if dst_pt == null or dst_pt.can_entity_rest_on_tile() or dst_has_pin:
			best_c = nc
			best_r = nr
		if dst_has_pin:
			break
	return Vector2i(best_c, best_r)


# @orig_method: 0x0058F9A6 CGOBomb::CanLandAtCell (ca_part1.c:331573..331586)
func _can_bomb_land_at_cell(col: int, row: int, dir: int, self_bomb: GOBomb) -> bool:
	if not tile_grid.is_in_bounds(col, row):
		return false
	if tile_grid.is_solid_blocked(col, row) or tile_grid.is_box_blocked(col, row):
		return false
	var dst_pt: GOTilePassable = passable_tiles.get(Vector2i(col, row), null) as GOTilePassable
	if dst_pt != null and not dst_pt.can_bomb_land_dir(dir):
		return false
	for b: GOBomb in bombs:
		if b.is_valid and b != self_bomb and b.grid_col == col and b.grid_row == row:
			return false
	return true


func _is_cell_blocked_for_sliding_bomb(col: int, row: int, self_bomb: GOBomb) -> bool:
	if self_bomb != null and self_bomb.slide_state == GOBomb.SLIDE_KICK:
		return not _can_kick_bomb_into_cell(self_bomb.grid_col, self_bomb.grid_row, col, row, self_bomb.kick_dir, self_bomb)
	if self_bomb != null and (self_bomb.slide_state == GOBomb.SLIDE_THROW_NORMAL or self_bomb.slide_state == GOBomb.SLIDE_THROW_FAR):
		return not _can_bomb_land_at_cell(col, row, self_bomb.throw_dir, self_bomb)
	for b: GOBomb in bombs:
		if b.is_valid and b != self_bomb and b.grid_col == col and b.grid_row == row:
			return true
	return _is_cell_occupied_by_actor(col, row, -1, true)


func _has_blast_at_cell(col: int, row: int) -> bool:
	for bl: Dictionary in blasts:
		if int(bl["col"]) == col and int(bl["row"]) == row and int(bl.get("delay_ticks", 0)) <= 0:
			return true
	return false


func drain_box_move_events() -> Array[Dictionary]:
	var copy: Array[Dictionary] = _box_move_events.duplicate()
	_box_move_events.clear()
	return copy


func count_active_bombs_for_slot(slot: int) -> int:
	var count: int = 0
	for b: GOBomb in bombs:
		if b.is_valid and b.owner_slot == slot:
			count += 1
	return count


func is_two_player_match() -> bool:
	return ctx != null and ctx.is_two_player_mode() and bombers.size() >= 2 and bomber_stats.size() >= 2 and not bool(bomber_stats[1].get("is_ai", true))


func get_local_bomber() -> GOBomber:
	return bombers[0] if not bombers.is_empty() else null


func get_local_stats() -> Dictionary:
	return bomber_stats[0] if not bomber_stats.is_empty() else {}


func get_p2_bomber() -> GOBomber:
	return bombers[1] if is_two_player_match() else null


func get_p2_stats() -> Dictionary:
	return bomber_stats[1] if is_two_player_match() else {}


func get_slot_display_name(slot: int) -> String:
	if slot >= 0 and slot < bomber_stats.size():
		var dn: String = str(bomber_stats[slot].get("display_name", ""))
		if not dn.is_empty():
			return dn
	if slot == 0 and ctx != null:
		return ctx.player_name
	if slot == 1 and is_two_player_match() and ctx != null:
		return ctx.player2_name
	return "BOT%d" % slot


func get_alive_count() -> int:
	var alive: int = 0
	for b: GOBomber in bombers:
		if b.is_valid and not b.is_dead:
			alive += 1
	return alive


func step_tick() -> void:
	sim_tick_index += 1
	if use_mock_boss_server and mock_boss_server != null:
		mock_boss_server.step(self)
	if game_stage == null:
		return
	# Sync interpolation baseline BEFORE advancing sim positions.
	for b: GOBomber in bombers:
		b.sync_last_update_pos()
		if b.is_mounted_ship and b.ship != null and b.ship.is_valid:
			b.ship.sync_last_update_pos()
			if b.ship.ship_effect != null and b.ship.ship_effect.is_valid:
				b.ship.ship_effect.sync_last_update_pos()
	for bomb: GOBomb in bombs:
		bomb.sync_last_update_pos()
	for d_rec: Dictionary in active_darts:
		var dobj: GODart = d_rec.get("obj", null) as GODart
		if dobj != null and dobj.is_valid:
			dobj.sync_last_update_pos()
	if local_pet != null and local_pet.is_valid:
		local_pet.sync_last_update_pos()
	for slot_key in bubbles.keys():
		var bub: GOBubble = bubbles[slot_key] as GOBubble
		if bub != null:
			bub.sync_last_update_pos()
	if monster_component.enabled:
		for mon: GONpcObject in monster_component.monsters:
			if mon != null and mon.is_valid:
				mon.sync_last_update_pos()
	for fl: GOFlame in flames:
		if fl != null and fl.is_valid:
			fl.sync_last_update_pos()
	for bex: GOBombExplosionEffect in bomb_explosion_effects:
		if bex != null and bex.is_valid:
			bex.sync_last_update_pos()
	for fx: GOSimpleShowEffect in active_effects:
		if fx != null and fx.is_valid:
			fx.sync_last_update_pos()
	for item_obj: GOItem in field_item_objs:
		if item_obj != null and item_obj.is_valid:
			item_obj.sync_last_update_pos()
	for mlfx: GOMovingLucciEffect in moving_lucci_effects:
		if mlfx != null and mlfx.is_valid:
			mlfx.sync_last_update_pos()
	for ie: GOItemEffect in item_effects:
		if ie != null and ie.is_valid:
			ie.sync_last_update_pos()
	for kfx: GOKickedObjectEffect in kicked_object_effects:
		if kfx != null and kfx.is_valid:
			kfx.sync_last_update_pos()
	for fb_v in fixed_boxes.values():
		var fb: GOTileBoxFixed = fb_v as GOTileBoxFixed
		if fb != null and fb.is_valid:
			fb.sync_last_update_pos()
	for mb_v in movable_boxes.values():
		var mb: GOTileMoveAbleBox = mb_v as GOTileMoveAbleBox
		if mb != null and mb.is_valid:
			mb.sync_last_update_pos()
	for bb: GOTileBox in breaking_boxes:
		if bb != null and bb.is_valid:
			bb.sync_last_update_pos()
	for cb: GOCloneBomber in clone_bombers:
		if cb != null and cb.is_valid:
			cb.sync_last_update_pos()
	for t_rec: Dictionary in active_traps:
		var tobj: GOObstacleTrap = t_rec.get("obj", null) as GOObstacleTrap
		if tobj != null and tobj.is_valid:
			tobj.sync_last_update_pos()
	for dt: GOTileDecorator in decorator_tiles:
		if dt != null and dt.is_valid:
			dt.sync_last_update_pos()

	if game_stage.round_state == StageEnums.EGameRoundState.ROUND_RESULT:
		if game_stage.game_result < 0:
			_on_stage_timeout()
		for i in range(bombers.size()):
			var b: GOBomber = bombers[i]
			b.move_input_dir = -1
			if b.is_dead:
				if b.is_valid:
					if b.state != GOBomber.STATE_DIE:
						b.set_state_and_reset(GOBomber.STATE_DIE)
					b.do_not_repeat_flag = 1
					var die_res: int = b.step_anim()
					if i < bomber_stats.size():
						var st: Dictionary = bomber_stats[i]
						var die_ticks: int = int(st.get("dead_ticks", 0)) + 1
						st["dead_ticks"] = die_ticks
						if die_res == GameObject.ANIM_FINISHED or (b._template_states.is_empty() and die_ticks >= 36):
							b.set_valid(false)
			else:
				b.step_anim()
		return

	_handle_local_input()
	_apply_remote_slot_inputs()
	_step_ai_bombers()

	for i in range(bombers.size()):
		var b: GOBomber = bombers[i]
		var st: Dictionary = bomber_stats[i]
		if int(st["bomb_cooldown"]) > 0:
			st["bomb_cooldown"] = int(st["bomb_cooldown"]) - 1
		if int(st.get("ship_fire_cd", 0)) > 0:
			st["ship_fire_cd"] = int(st["ship_fire_cd"]) - 1
		if int(st.get("teleport_cooldown", 0)) > 0:
			st["teleport_cooldown"] = int(st["teleport_cooldown"]) - 1

		if b.is_dead:
			b.is_ice_sliding = false
			st["ice_last_dir"] = -1
			b.move_input_dir = -1
			if b.is_valid:
				if b.state != GOBomber.STATE_DIE:
					b.set_state_and_reset(GOBomber.STATE_DIE)
				b.do_not_repeat_flag = 1
				var die_res: int = b.step_anim()
				var die_ticks: int = int(st.get("dead_ticks", 0)) + 1
				st["dead_ticks"] = die_ticks
				if die_res == GameObject.ANIM_FINISHED or (b._template_states.is_empty() and die_ticks >= 36):
					b.set_valid(false)
			continue

		if b.is_trapped:
			b.is_ice_sliding = false
			st["ice_last_dir"] = -1
			var trap_move_dir: int = b.move_input_dir
			b.move_input_dir = -1
			var rem: int = int(st["trap_timer"]) - 1
			st["trap_timer"] = rem
			if rem <= 0:
				_kill_bomber(i)
			else:
				b.idle_ticks = 0
				b.action_state_ticks = 0
				b.custom_state_name = ""
				if b.state != GOBomber.STATE_LOCKED_IN:
					b.set_state_and_reset(GOBomber.STATE_LOCKED_IN)
				b.step_anim()
				# Authentic Crazy Arcade trapped slow crawl in water bubble (1px every 2 ticks)
				if trap_move_dir >= 0 and (sim_tick_index % 2 == 0):
					b.move_in_direction(trap_move_dir, 1)
				_flush_bomber_sounds(b)
			continue

		_prepare_special_floor_movement(i)
		_step_kart_fuel(i)
		b.step_anim()
		if b.is_mounted_ship and b.ship != null and b.ship.is_valid:
			if b.ship_ride_counter > 0:
				b.ship.set_pos(b.ship_ride_target_x, b.ship_ride_target_y)
			elif b.ship_ride_counter == 0:
				b.ship.set_pos(b.pos_x, b.pos_y)
		_try_kick_or_push_for_bomber(i)
		_check_teleport_for_bomber(i)
		_update_bomber_visual_state(b)
		_flush_bomber_sounds(b)
		_process_bomber_events(i)
		_check_item_pickup_for_bomber(i)

	_step_box_and_tile_objects()
	_step_passable_tiles()
	_step_lucci_tiles()
	_step_spike_hazards()
	_update_bomber_cover_visibility()
	if ctx != null and ctx.dynamic_map_man != null and ctx.dynamic_map_man.running:
		ctx.dynamic_map_man.step(GameObject.TICK_MS)

	_step_active_items()
	_check_trap_overlaps()
	_step_blasts()
	_step_battle_effects()
	_step_bombs()
	_step_monsters()
	if not bombers.is_empty():
		local_skill_char.skill_addon.step_all(bombers[0])
		if sim_tick_index % 15 == 0:
			local_skill_char.regen_sp(1)
		_step_local_pet_and_cosmetics()
	_step_special_modes()
	_check_match_result()
	if game_context.step_clock(GameObject.TICK_MS):
		game_wnd.on_hurry_up()
		ctx.emit_sound(64) # Wave/Ntc_HurryUp (sub_BF8CAF 0x40)
		if stage_play_map != null and not stage_play_map.map_scripts.is_empty():
			var h_sc: MapScriptStageClear = stage_play_map.map_scripts[0] as MapScriptStageClear
			if h_sc != null and h_sc.bgm_schedule.size() >= 2:
				var warn_bgm: String = str(h_sc.bgm_schedule[1].get("name", ""))
				if not warn_bgm.is_empty():
					ctx.request_stage_bgm(warn_bgm)
		game_context.push_event(_make_match_event("hurry_up", -1, -1, {}, sim_tick_index))
	if game_stage.round_state != StageEnums.EGameRoundState.ROUND_RESULT:
		if game_context.get_remaining_ms() <= 0 or (game_stage.match_clock.is_clock_active() and game_stage.get_remaining_match_ms() <= 0):
			_on_stage_timeout()
	for i in range(bombers.size()):
		var sess: GameSessionSlot = game_context.get_slot(i)
		if sess != null:
			sess.sync_from_bomber(bombers[i])
		if i < id_tags.size():
			id_tags[i].bind_to_bomber(bombers[i])
	game_wnd.step_hud(bombers, bomber_stats, bombs, field_items, game_context.get_remaining_ms())


func _on_stage_sub_tick(_tick_id: int) -> void:
	if game_stage != null and game_stage.round_state != StageEnums.EGameRoundState.ROUND_RESULT:
		step_tick()


func _on_stage_result_tick() -> void:
	if game_stage != null and game_stage.round_state == StageEnums.EGameRoundState.ROUND_RESULT:
		step_tick()


func _trigger_needle_or_remote(slot: int) -> void:
	if slot < 0 or slot >= bombers.size() or slot >= bomber_stats.size():
		return
	var b: GOBomber = bombers[slot]
	var st: Dictionary = bomber_stats[slot]
	if b.is_trapped and not b.is_dead:
		var nslot: int = item_belts[slot].find_needle_slot() if slot < item_belts.size() else -1
		if nslot >= 0:
			use_belt_slot(slot, nslot)
		elif int(st["needles"]) > 0:
			st["needles"] = int(st["needles"]) - 1
			_escape_bubble_for_bomber(slot)
	elif not b.is_dead and _has_active_remote_bombs(slot):
		detonate_remote_bombs(slot)


func _find_item_box_slot_at_cell(cell: Vector2i, max_slots: int) -> int:
	for i: int in range(mini(max_slots, ITEM_BOX_BELT_CELLS.size())):
		if ITEM_BOX_BELT_CELLS[i] == cell:
			return i
	return -1


func _step_item_box_cursor(slot: int, dir: int) -> void:
	if slot >= item_belts.size():
		return
	var max_slots: int = item_belts[slot].get_max_slots()
	var cur_idx: int = clampi(item_box_cursor_idx[slot], 0, mini(max_slots, ITEM_BOX_BELT_CELLS.size()) - 1)
	var cur_cell: Vector2i = ITEM_BOX_BELT_CELLS[cur_idx]
	var delta := Vector2i.ZERO
	match dir:
		GOBomberBase.DIR_LEFT:
			delta = Vector2i(-1, 0)
		GOBomberBase.DIR_RIGHT:
			delta = Vector2i(1, 0)
		GOBomberBase.DIR_UP:
			delta = Vector2i(0, -1)
		GOBomberBase.DIR_DOWN:
			delta = Vector2i(0, 1)
		_:
			return
	var probe: Vector2i = cur_cell
	for _s: int in range(4):
		probe += delta
		if probe.x < 0 or probe.x > 4 or probe.y < 0 or probe.y > 4:
			break
		if probe == Vector2i(2, 2):
			continue
		var found: int = _find_item_box_slot_at_cell(probe, max_slots)
		if found >= 0:
			item_box_cursor_idx[slot] = found
			return


func _commit_item_box_focus(slot: int) -> void:
	if slot < item_belts.size():
		var belt: ActiveItemMan = item_belts[slot]
		var sel: int = clampi(item_box_cursor_idx[slot], 0, belt.get_max_slots() - 1)
		var sl: Dictionary = belt.get_slot(sel)
		if not sl.is_empty() and int(sl.get("charges", 0)) > 0:
			belt.selected_slot = sel
			# Focus quick-use slot without overwriting belt.picked_item
			belt.display_suggested = true
	item_box_open[slot] = false


func _handle_item_box_input(slot: int, dir: int, alt_down: bool, confirm_down: bool) -> bool:
	var was_alt: bool = _prev_alt_pressed[slot]
	_prev_alt_pressed[slot] = alt_down
	if alt_down and not was_alt:
		item_box_open[slot] = true
		if slot < item_belts.size():
			item_box_cursor_idx[slot] = clampi(item_belts[slot].selected_slot, 0, item_belts[slot].get_max_slots() - 1)
		_prev_box_dir[slot] = -1
	elif not alt_down and was_alt and item_box_open[slot]:
		# Release Alt: focus hovered slot in quick-use bar and close box
		_commit_item_box_focus(slot)
		_prev_box_dir[slot] = -1
		return false
	if not item_box_open[slot]:
		_prev_box_dir[slot] = -1
		return false
	if dir >= 0 and dir != _prev_box_dir[slot]:
		_step_item_box_cursor(slot, dir)
	_prev_box_dir[slot] = dir
	if confirm_down:
		_commit_item_box_focus(slot)
	return true


func toggle_item_box(slot: int) -> bool:
	if slot < 0 or slot > 1:
		return false
	item_box_open[slot] = not item_box_open[slot]
	if item_box_open[slot] and slot < item_belts.size():
		item_box_cursor_idx[slot] = clampi(item_belts[slot].selected_slot, 0, item_belts[slot].get_max_slots() - 1)
	return item_box_open[slot]


func _trigger_selected_belt_or_remote(slot: int) -> void:
	if slot < 0 or slot >= bombers.size():
		return
	if not _has_active_remote_bombs(slot) or not detonate_remote_bombs(slot):
		if slot < item_belts.size():
			var belt_t: ActiveItemMan = item_belts[slot]
			if not belt_t.display_suggested and not belt_t.picked_item.is_empty() and int(belt_t.picked_item.get("charges", 0)) > 0:
				use_belt_slot(slot, ActiveItemMan.PICKED_SLOT_IDX)
				return
			var sel: int = belt_t.selected_slot
			if belt_t.get_slot(sel).is_empty():
				for bi in range(ActiveItemMan.MAX_BELT_SLOTS):
					if not belt_t.get_slot(bi).is_empty():
						sel = bi
						break
			use_belt_slot(slot, sel)


func _handle_local_input() -> void:
	if bombers.is_empty():
		return
	var player: GOBomber = bombers[0]
	var im: InputMan = ctx.input_man
	var is_2p: bool = is_two_player_match()

	# --- P1 Movement & Actions ---
	var dir: int = -1
	if is_2p:
		# 2P Mode: P1 uses R/D/F/G (Game/UserGuide2P, sub_58268E); arrows belong exclusively to P2.
		if im.is_key_down(VK_D):
			dir = GOBomberBase.DIR_LEFT
		elif im.is_key_down(VK_G):
			dir = GOBomberBase.DIR_RIGHT
		elif im.is_key_down(VK_R):
			dir = GOBomberBase.DIR_UP
		elif im.is_key_down(VK_F):
			dir = GOBomberBase.DIR_DOWN
	else:
		# 1P Mode: P1 accepts both Arrow keys and WASD.
		if im.is_key_down(VK_LEFT) or im.is_key_down(VK_A):
			dir = GOBomberBase.DIR_LEFT
		elif im.is_key_down(VK_RIGHT) or im.is_key_down(VK_D):
			dir = GOBomberBase.DIR_RIGHT
		elif im.is_key_down(VK_UP) or im.is_key_down(VK_W):
			dir = GOBomberBase.DIR_UP
		elif im.is_key_down(VK_DOWN) or im.is_key_down(VK_S):
			dir = GOBomberBase.DIR_DOWN
	var esc_down: bool = im.is_key_down(VK_ESCAPE)
	if esc_down and not _prev_esc_pressed:
		item_box_open[0] = false
		item_box_open[1] = false
	_prev_esc_pressed = esc_down

	var bomb_down: bool = (im.is_key_down(VK_SPACE) or im.is_key_down(VK_LSHIFT)) if is_2p else im.is_key_down(VK_SPACE)
	var p1_alt_down: bool = (im.is_key_down(VK_LMENU) or im.is_key_down(VK_Z)) if is_2p else im.is_key_down(VK_MENU)
	if _handle_item_box_input(0, dir, p1_alt_down, bomb_down and not _prev_bomb_pressed):
		player.move_input_dir = -1
		_prev_bomb_pressed = bomb_down
	else:
		player.move_input_dir = dir
		var on_tank: bool = (
			player.is_mounted_ship
			and player.ship != null
			and player.ship.is_valid
			and int(ActiveItemMan.get_ship_spec(player.ship.ship_id).get("special_type", 0)) == 5
		)
		if (bomb_down and not _prev_bomb_pressed) or (on_tank and bomb_down):
			if not player.is_dead and player.is_normal_alive():
				player.trigger_bomb_or_action()
		_prev_bomb_pressed = bomb_down

	var item_down: bool = im.is_key_down(VK_E) if is_2p else (im.is_key_down(VK_E) or im.is_key_down(VK_SHIFT))
	if item_down and not _prev_item_pressed:
		_trigger_needle_or_remote(0)
	_prev_item_pressed = item_down

	# P1 Belt slots 1..6.
	var belt_vks: Array[int] = [VK_1, VK_2, VK_3, VK_4, VK_5, VK_6]
	for bi in range(ActiveItemMan.MAX_BELT_SLOTS):
		var down_i: bool = im.is_key_down(belt_vks[bi])
		if down_i and not _prev_belt_keys[bi]:
			use_belt_slot(0, bi)
		_prev_belt_keys[bi] = down_i

	# P1 Selected belt / remote detonate: Left Ctrl in 2P, either Ctrl in 1P.
	var ctrl_down: bool = im.is_key_down(VK_LCONTROL) if is_2p else im.is_key_down(VK_CTRL)
	if ctrl_down and not _prev_ctrl_pressed:
		_trigger_selected_belt_or_remote(0)
	_prev_ctrl_pressed = ctrl_down

	var skill_down: bool = im.is_key_down(VK_Q)
	if skill_down and not _prev_skill_pressed:
		if not player.is_dead and local_skill_char.use_skill_with_sp(0, 30, player):
			player.invuln_timer = maxi(player.invuln_timer, 45)
			_spawn_simple_fx(player.pos_x, player.pos_y, "RPG/ContinueSkillEffect", 20) # @c_ref: ca_part1.c:778160 (sub_7B1328, strings.txt 0xC63DDC); MISSING_ASSET in assets_compact.txt (manifest has fx/RPG/RPG_SkillContinueEffect/ [MS])
			ctx.emit_sound(150) # Wave/Itm_SuperMan_Start
	_prev_skill_pressed = skill_down

	# --- P2 Movement & Actions (2P local same-keyboard mode only) ---
	if not is_2p:
		return
	var p2: GOBomber = bombers[1]
	var dir2: int = -1
	if im.is_key_down(VK_LEFT):
		dir2 = GOBomberBase.DIR_LEFT
	elif im.is_key_down(VK_RIGHT):
		dir2 = GOBomberBase.DIR_RIGHT
	elif im.is_key_down(VK_UP):
		dir2 = GOBomberBase.DIR_UP
	elif im.is_key_down(VK_DOWN):
		dir2 = GOBomberBase.DIR_DOWN
	var p2_bomb_down: bool = im.is_key_down(VK_RETURN) or im.is_key_down(VK_RSHIFT) or im.is_key_down(VK_KP_0)
	var p2_alt_down: bool = im.is_key_down(VK_RMENU) or im.is_key_down(VK_SLASH)
	if _handle_item_box_input(1, dir2, p2_alt_down, p2_bomb_down and not _prev_p2_bomb_pressed):
		p2.move_input_dir = -1
		_prev_p2_bomb_pressed = p2_bomb_down
	else:
		p2.move_input_dir = dir2
		var p2_on_tank: bool = (
			p2.is_mounted_ship
			and p2.ship != null
			and p2.ship.is_valid
			and int(ActiveItemMan.get_ship_spec(p2.ship.ship_id).get("special_type", 0)) == 5
		)
		if (p2_bomb_down and not _prev_p2_bomb_pressed) or (p2_on_tank and p2_bomb_down):
			if not p2.is_dead and p2.is_normal_alive():
				p2.trigger_bomb_or_action()
		_prev_p2_bomb_pressed = p2_bomb_down

	var p2_item_down: bool = im.is_key_down(VK_SLASH) or im.is_key_down(VK_KP_ENTER)
	if p2_item_down and not _prev_p2_item_pressed:
		_trigger_needle_or_remote(1)
	_prev_p2_item_pressed = p2_item_down

	# P2 Belt slots: top-row 7, 8, 9, 0, -, = OR Numpad 1..6.
	var p2_belt_vks: Array[int] = [VK_7, VK_8, VK_9, VK_0, VK_MINUS, VK_EQUAL]
	var p2_kp_vks: Array[int] = [VK_KP_1, VK_KP_2, VK_KP_3, VK_KP_4, VK_KP_5, VK_KP_6]
	for bi in range(ActiveItemMan.MAX_BELT_SLOTS):
		var down2_i: bool = im.is_key_down(p2_belt_vks[bi]) or im.is_key_down(p2_kp_vks[bi])
		if down2_i and not _prev_p2_belt_keys[bi]:
			use_belt_slot(1, bi)
		_prev_p2_belt_keys[bi] = down2_i

	var p2_ctrl_down: bool = im.is_key_down(VK_RCONTROL)
	if p2_ctrl_down and not _prev_p2_ctrl_pressed:
		_trigger_selected_belt_or_remote(1)
	_prev_p2_ctrl_pressed = p2_ctrl_down


func _apply_remote_slot_inputs() -> void:
	for slot_key in remote_controlled_slots.keys():
		var slot: int = int(slot_key)
		if slot < 0 or slot >= bombers.size():
			continue
		var b: GOBomber = bombers[slot]
		if b.is_dead:
			continue
		var inp: Variant = remote_slot_inputs.get(slot, null)
		if not (inp is Dictionary):
			continue
		var d: Dictionary = inp as Dictionary
		b.move_input_dir = int(d.get("dir", -1))
		if bool(d.get("place_bomb", false)) and b.is_normal_alive():
			b.trigger_bomb_or_action()
			d["place_bomb"] = false
		if bool(d.get("use_needle", false)) and b.is_trapped and int(bomber_stats[slot]["needles"]) > 0:
			bomber_stats[slot]["needles"] = int(bomber_stats[slot]["needles"]) - 1
			_escape_bubble_for_bomber(slot)
			d["use_needle"] = false


func _step_ai_bombers() -> void:
	if ai_battle_component == null or ai_battle_component.ai_players.is_empty():
		return
	var gtick: int = ai_battle_component.sync_grid_from_match(tile_grid, bombs, bomb_fuses, blasts, field_items, sim_tick_index)
	ai_battle_component.check_all_humans_dead(bombers, bomber_stats)
	var cached_dmap: Dictionary = AIBattleUtil.build_danger_map(bombs, blasts, tile_grid, sim_tick_index, bomb_fuses)

	for ai_p: AIBattlePlayer in ai_battle_component.ai_players:
		var slot: int = ai_p.slot
		if slot < 0 or slot >= bombers.size():
			continue
		if remote_controlled_slots.has(slot):
			continue
		var b: GOBomber = bombers[slot]
		var st: Dictionary = bomber_stats[slot]
		if b.is_dead:
			b.move_input_dir = -1
			continue

		ai_p.step_battle_timers()
		var active_b: int = count_active_bombs_for_slot(slot)
		ai_p.sync_bomber_stats(
			b.base_speed,
			b.speed_cap,
			int(st["bomb_power"]),
			int(st["max_power_cap"]),
			int(st["max_bombs"]),
			int(st["max_bombs_cap"]),
			active_b,
			sim_tick_index
		)
		var can_drop: bool = (
			int(st["bomb_cooldown"]) <= 0
			and active_b < int(st["max_bombs"])
			and b.is_normal_alive()
		)
		ai_p.trapped_remaining_ticks = int(st["trap_timer"]) if b.is_trapped else -1
		ai_p.update_perception(tile_grid, bombs, blasts, field_items, bombers, int(st["bomb_power"]), can_drop, sim_tick_index, bomb_fuses, gtick, cached_dmap)
		ai_p.update_ai()

		# @c_ref: sub_790CB5 (Item/Shield) — reuse AIPlayer.want_use_shield computed under ability 4
		if ai_p.want_use_shield and not b.is_trapped and int(b.buff_timers.get("shield", 0)) <= 0 and slot < item_belts.size():
			var sh_slot: int = item_belts[slot].find_auto_shield_slot()
			if sh_slot >= 0:
				var sh_entry: Dictionary = item_belts[slot].get_slot(sh_slot)
				var dur_ticks: int = maxi(int(int(sh_entry.get("p3", 2000)) / 30), 1)
				var flash_ticks: int = maxi(int(int(sh_entry.get("p4", 1000)) / 30), 0)
				item_belts[slot].consume_slot(sh_slot, 1)
				_sync_belt_to_bomber(slot)
				b.buff_timers["shield"] = dur_ticks
				b.shield_flash_ticks = flash_ticks
				_spawn_simple_fx(b.pos_x, b.pos_y, "Item/ShieldOn", 18)
				ctx.emit_sound(134)

		if b.is_trapped:
			if ai_p.want_use_item and int(st["needles"]) > 0:
				st["needles"] = int(st["needles"]) - 1
				_escape_bubble_for_bomber(slot)
			b.move_input_dir = -1
			continue

		if ai_p.want_place_bomb and can_drop:
			if try_place_bomb(slot):
				var cd_ticks: int = ai_p.ability.bomb_cooldown_ticks if ai_p.ability != null else 45
				st["bomb_cooldown"] = cd_ticks
				ai_p.sync_bomber_stats(
					b.base_speed,
					b.speed_cap,
					int(st["bomb_power"]),
					int(st["max_power_cap"]),
					int(st["max_bombs"]),
					int(st["max_bombs_cap"]),
					count_active_bombs_for_slot(slot),
					sim_tick_index
				)
				cached_dmap = AIBattleUtil.build_danger_map(bombs, blasts, tile_grid, sim_tick_index, bomb_fuses)
				ai_p.update_perception(tile_grid, bombs, blasts, field_items, bombers, int(st["bomb_power"]), false, sim_tick_index, bomb_fuses, gtick, cached_dmap)
				ai_p.update_ai()

		st["ai_dir"] = ai_p.desired_dir
		b.move_input_dir = ai_p.desired_dir


func _update_bomber_visual_state(b: GOBomber) -> void:
	if b.is_dead:
		if b.state != GOBomber.STATE_DIE:
			b.set_state_and_reset(GOBomber.STATE_DIE)
		return
	if b.is_trapped:
		b.idle_ticks = 0
		b.action_state_ticks = 0
		b.custom_state_name = ""
		if b.state != GOBomber.STATE_LOCKED_IN:
			b.set_state_and_reset(GOBomber.STATE_LOCKED_IN)
		return

	var facing: int = clampi(b.get_mount_dir(), 0, 3)
	if int(b.buff_timers.get("moonwalk", 0)) > 0:
		facing = (facing + 2) % 4

	# 1. Active Spring Jump (states 31..34: Jump Left/Up/Right/Down).
	if b.jump_duration > 0 and b.jump_step < b.jump_duration:
		var jstate: int = GOBomber.STATE_JUMP_BASE + clampi(b.jump_dir, 0, 3)
		if b.state != jstate:
			b.set_state_and_reset(jstate)
		return

	# 1b. Active ship mount / dismount transition (m_nShipRideCounter != 0).
	if b.ship_ride_counter != 0:
		b.idle_ticks = 0
		if b.state < GOBomber.STATE_RIDE_BASE or b.state > GOBomber.STATE_STOP_RIDE_BASE + 3:
			b.set_state_and_reset(GOBomber.STATE_STOP_RIDE_BASE + facing)
		if b.ship != null and b.ship.is_valid:
			if not b.ship.is_mount_anim() and not b.ship.is_shark_eat_anim() and not b.ship.is_special_mount_anim():
				if b.ship.state != facing:
					b.ship.set_state_and_reset(facing)
		return

	# 2. Locked transient action state (Start, Release, Drill, Throw, Slide/SlideRide, Faint, MountHop, Hurrah).
	if b.state == GOBomber.STATE_START:
		if b.move_input_dir >= 0:
			# Allow player movement to smoothly cancel the Start intro early.
			b.action_state_ticks = 0
		elif not b._template_states.is_empty():
			# Authentic C++ case 24 (ca_part1.c:345950): ends on ANIM_FINISHED inside GOBomber.step_anim().
			return
		elif b.action_state_ticks > 0:
			return
	elif b.action_state_ticks > 0:
		return

	# 2b. Passive Ice Floor sliding pose. (sub_597134: ghost_cloak only fades alpha 128 in sub_5A700B, never changes sprite state.)
	if b.is_ice_sliding:
		b.idle_ticks = 0
		var slide_state: int = (GOBomber.STATE_SLIDE_RIDE_BASE + facing) if b.is_mounted_ship else (GOBomber.STATE_SLIDE_BASE + facing)
		if b.state != slide_state:
			b.set_state_and_reset(slide_state)
		return

	# 3. Mounted on Rideable Ship (states 4..7 Ride, 8..11 Stop Ride) — drives GOShip direction & animation every tick.
	if b.is_mounted_ship:
		b.idle_ticks = 0
		var rstate: int = (GOBomber.STATE_RIDE_BASE + facing) if b.move_input_dir >= 0 else (GOBomber.STATE_STOP_RIDE_BASE + facing)
		if b.state != rstate:
			b.set_state_and_reset(rstate)
		if b.ship != null and b.ship.is_valid:
			if not b.ship.is_mount_anim() and not b.ship.is_shark_eat_anim() and not b.ship.is_special_mount_anim():
				if b.ship.state != facing:
					b.ship.set_state_and_reset(facing)
		return

	# 4. On-foot Walk (20..23), Stop (12..15), or Idle Blink (0) after standing facing Down.
	if b.move_input_dir >= 0:
		b.idle_ticks = 0
		var wstate: int = GOBomber.STATE_WALK_BASE + facing
		if b.state != wstate:
			b.set_state_and_reset(wstate)
	else:
		b.idle_ticks += 1
		if not b._template_states.is_empty():
			# Authentic C++ case 12..15 (ca_part1.c:345898): StopDown -> Blink on ANIM_FINISHED in GOBomber.step_anim().
			if facing == GOBomberBase.DIR_DOWN and b.state == GOBomber.STATE_BLINK:
				return
			var sstate_tpl: int = GOBomber.STATE_STOP_BASE + facing
			if b.state != sstate_tpl:
				b.set_state_and_reset(sstate_tpl)
		else:
			# Fallback for headless unit tests without loaded ObjectTable states.
			var sstate: int = GOBomber.STATE_BLINK if (facing == GOBomberBase.DIR_DOWN and b.idle_ticks >= 90) else (GOBomber.STATE_STOP_BASE + facing)
			if b.state != sstate:
				b.set_state_and_reset(sstate)


func _flush_bomber_sounds(b: GOBomber) -> void:
	if b.emitted_sounds.is_empty():
		return
	for sid: int in b.emitted_sounds:
		ctx.emit_sound(sid)
	b.emitted_sounds.clear()


func _process_bomber_events(slot: int) -> void:
	var b: GOBomber = bombers[slot]
	if b.emitted_events.is_empty():
		return
	var events: Array[Dictionary] = b.emitted_events.duplicate()
	b.emitted_events.clear()
	var can_punch: bool = slot >= 0 and slot < bomber_stats.size() and bool(bomber_stats[slot].get("can_punch", false))
	for ev: Dictionary in events:
		var ev_type: String = str(ev.get("type", ""))
		if ev_type == "bomb_place":
			if b.is_ship_transitioning():
				continue
			var is_special_ship: bool = false
			if b.is_mounted_ship and b.ship != null and b.ship.is_valid:
				var stype: int = int(ActiveItemMan.get_ship_spec(b.ship.ship_id).get("special_type", 0))
				is_special_ship = (stype == 5 or stype == 6)
			if can_punch and not is_special_ship:
				if try_punch_throw_bomb(slot):
					continue
			try_place_bomb(slot)
		elif ev_type == "superstar_power_down":
			if not b.is_dead:
				_spawn_simple_fx(b.pos_x, b.pos_y, "Item/SuperStarEffect", 22, 1)
				ctx.emit_sound(445) # Wave/Item_SuperStarPowerDown (sub_5751B9 L307860)
		elif ev_type == "superman_end":
			if not b.is_dead:
				ctx.emit_sound(149) # Wave/Itm_SuperMan_End (sub_599A24 L340152)


func _find_throwable_bomb_at_cell(col: int, row: int) -> int:
	for i in range(bombs.size()):
		var bomb: GOBomb = bombs[i]
		if (
			bomb.is_valid
			and bomb.grid_col == col
			and bomb.grid_row == row
			and not bomb.is_sliding_or_thrown()
			and (bomb.slide_state == GOBomb.SLIDE_IDLE or bomb.slide_state == GOBomb.SLIDE_LANDED)
		):
			return i
	return -1


# @c_ref: sub_59DA6F (10x10 inner core corners [pos_x+15..pos_x+24, pos_y-24..pos_y-15] across direction boundary)
func _get_adjacent_core_cells(b: GOBomber, eff_dir: int) -> Array[Vector2i]:
	var cands: Array[Vector2i] = []
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[clampi(eff_dir, 0, 3)]
	var center_cell: Vector2i = b.get_grid_cell()
	cands.append(center_cell + delta)
	var ts: int = TileGrid.TILE_SIZE
	var inset: int = GOBomber.BOMB_CORE_INSET
	var max_off: int = ts - 1
	var lc: int = int((b.pos_x + inset) / ts)
	var rc: int = int((b.pos_x + max_off - inset) / ts)
	var tr: int = int((b.pos_y - max_off + inset) / ts)
	var br: int = int((b.pos_y - inset) / ts)
	if eff_dir == GOBomberBase.DIR_LEFT:
		var next_c: int = int((b.pos_x + inset - 1) / ts)
		if next_c != lc:
			for r in [tr, br]:
				var t := Vector2i(next_c, r)
				if not cands.has(t):
					cands.append(t)
	elif eff_dir == GOBomberBase.DIR_RIGHT:
		var next_c: int = int((b.pos_x + max_off - inset + 1) / ts)
		if next_c != rc:
			for r in [tr, br]:
				var t := Vector2i(next_c, r)
				if not cands.has(t):
					cands.append(t)
	elif eff_dir == GOBomberBase.DIR_UP:
		var next_r: int = int((b.pos_y - max_off + inset - 1) / ts)
		if next_r != tr:
			for c in [lc, rc]:
				var t := Vector2i(c, next_r)
				if not cands.has(t):
					cands.append(t)
	elif eff_dir == GOBomberBase.DIR_DOWN:
		var next_r: int = int((b.pos_y - inset + 1) / ts)
		if next_r != br:
			for c in [lc, rc]:
				var t := Vector2i(c, next_r)
				if not cands.has(t):
					cands.append(t)
	return cands


# @orig_method: 0x005B1D7B / 0x0059187C CGOGameBomber::TryThrowBombUnderFoot (ca_part1.c:359420..359435, 333032..333192)
func try_punch_throw_bomb(slot: int, far: bool = false) -> bool:
	if slot < 0 or slot >= bombers.size():
		return false
	var b: GOBomber = bombers[slot]
	var st: Dictionary = bomber_stats[slot]
	if b.is_dead or not b.is_normal_alive() or not bool(st.get("can_punch", false)):
		return false
	var facing: int = clampi(b.get_mount_dir(), 0, 3)
	if b.move_input_dir >= 0 and b.move_input_dir <= 3:
		facing = (b.move_input_dir + 2) % 4 if b.is_reverse_control_curse() else b.move_input_dir
	var cell: Vector2i = b.get_grid_cell()
	# C sub_5B1D7B (ca_part1.c:359420..359435): Punch throw ONLY triggers on the bomb at the bomber's own tile.
	var target_idx: int = _find_throwable_bomb_at_cell(cell.x, cell.y)
	if target_idx < 0:
		return false
	var bomb: GOBomb = bombs[target_idx]
	var tgt: Dictionary = bomb.calc_throw_target(facing, Callable(self, "_can_bomb_land_at_cell"))
	var extra_ticks: int = int(ceil(float(int(tgt.get("extra_ms", 0))) / 33.0))
	if target_idx < bomb_fuses.size():
		bomb_fuses[target_idx] = bomb_fuses[target_idx] + extra_ticks
	bomb.start_throw(facing, far, int(tgt["col"]), int(tgt["row"]), true)
	bomb.set_draw_z_bias(40)
	b.play_action_state(GOBomber.STATE_THROW_BASE + facing, 10)
	ctx.emit_sound(159) # Wave/Cha_ThrowBomb
	return true


func _get_default_bomb_fuse(bm: GOBomb) -> int:
	if bm != null and (bm.bomb_flags & GOBomb.FLAG_REMOTE) != 0:
		return REMOTE_BOMB_FUSE_TICKS
	if confused_fight_component.enabled:
		return int(DEFAULT_FUSE_TICKS / 2)
	return DEFAULT_FUSE_TICKS


func _spawn_bomb_object_at(
	slot: int,
	cell: Vector2i,
	extra_flags: int = 0,
	bomb_type: int = 0,
	power_override: int = -1,
	fuse_override: int = -1
) -> GOBomb:
	var b: GOBomber = bombers[slot]
	var st: Dictionary = bomber_stats[slot]
	var eff_power: int = power_override if power_override > 0 else int(st["bomb_power"])
	if power_override <= 0 and int(b.buff_timers.get("min_power_curse", 0)) > 0:
		eff_power = 1
	var eff_fuse: int = fuse_override
	if eff_fuse < 0:
		if (extra_flags & (GOBomb.FLAG_REMOTE | GOBomb.FLAG_EXTRA_32)) != 0:
			eff_fuse = REMOTE_BOMB_FUSE_TICKS
		elif int(st.get("fast_cast_ticks", 0)) > 0:
			eff_fuse = int(DEFAULT_FUSE_TICKS / 2)
		else:
			eff_fuse = DEFAULT_FUSE_TICKS

	var bomb: GOBomb = GOBomb.new()
	bomb.set_stage(game_stage)
	bomb.set_cell_callbacks(
		Callable(self, "_is_cell_blocked_for_sliding_bomb"),
		Callable(),
		Callable(tile_grid, "is_box_blocked")
	)
	bomb.spawn_init({
		"owner_slot": slot,
		"power": eff_power,
		"col": cell.x,
		"row": cell.y,
		"bomb_type": bomb_type,
		"deco_id": b.bomb_deco_id,
		"exp_deco_id": b.exp_deco_id,
		"flags": extra_flags,
	}, tile_grid, ctx.bomb_deco_man)
	if int(b.buff_timers.get("snow_bomb", 0)) > 0:
		bomb.set_snow_flag(1)
	bomb.sync_last_update_pos()
	bombs.append(bomb)
	bomb_fuses.append(eff_fuse)
	if ai_battle_component != null and not ai_battle_component.ai_players.is_empty():
		ai_battle_component.on_bomb_placed_event(slot, cell, eff_power, sim_tick_index, eff_fuse)
	return bomb


# @orig_method: 0x005B0053 / 0x005B19B3 CGOGameBomber::FireTankOrEmptySharkBomb (ca_part1.c:357793..357948, 359253..359272)
# @orig_method: 0x005B0053 CGOBomber::FireTankBomb (ca.exe.c:357793)
# Note: sub_5B0053 has NO cooldown (only Shark caller sub_5B19B3 @0x005B19D2 enforces 0x1A=26 ticks).
func _try_fire_ship_slide_bomb(
	slot: int,
	cell: Vector2i,
	facing: int,
	extra_flags: int,
	bomb_type: int,
	power_override: int,
	fuse_override: int,
	is_shark_single: bool = false
) -> bool:
	var b: GOBomber = bombers[slot]
	var st: Dictionary = bomber_stats[slot]
	if is_shark_single and int(st.get("ship_fire_cd", 0)) > 0:
		return false
	if int(b.buff_timers.get("no_bomb_curse", 0)) > 0:
		return false
	if count_active_bombs_for_slot(slot) >= int(st["max_bombs"]):
		return false
	if not tile_grid.is_in_bounds(cell.x, cell.y):
		return false
	var cell_pt: GOTilePassable = passable_tiles.get(cell, null) as GOTilePassable
	if cell_pt != null and not cell_pt.can_bomb_exit_dir(facing):
		return false

	# sub_5B0053: sub_72EE99 ground slide raycast; move_type=2, fuse=2000ms (2000 / 30 = 66 ticks), sound=152 (Itm_TankFire).
	var slide_fuse: int = fuse_override if fuse_override >= 0 else int(2000 / GameObject.TICK_MS)
	var dest: Vector2i = _calc_kick_slide_dest(cell.x, cell.y, facing, null, slot)
	if dest != cell:
		var slide_bomb: GOBomb = _spawn_bomb_object_at(slot, cell, extra_flags, bomb_type, power_override, slide_fuse)
		slide_bomb.start_kick_slide(facing, dest.x, dest.y, 2)
		b.ship.set_state_and_reset(8 + facing)
		if is_shark_single:
			st["ship_fire_cd"] = 26
		ctx.emit_sound(152) # Wave/Itm_TankFire (0x5b0290)
		if is_shark_single:
			ctx.emit_sound(155) # Wave/Itm_SharkFire (0x5b1d6d)
		return true

	# sub_5B0053 v50 check (0x5b011d..0x5b018e): ahead cell must be blocked by solid/box/bomb AND have directional pin.
	var ahead: Vector2i = cell + GOBomb.BOMB_DIR_DELTAS[facing]
	var ahead_blocked: bool = (
		tile_grid.is_in_bounds(ahead.x, ahead.y)
		and (
			tile_grid.is_solid_blocked(ahead.x, ahead.y)
			or tile_grid.is_box_blocked(ahead.x, ahead.y)
			or find_bomb_at_cell(ahead.x, ahead.y) >= 0
		)
	)
	if ahead_blocked and tile_grid.has_cell_pin_dir(ahead.x, ahead.y, facing):
		var pin_bomb: GOBomb = _spawn_bomb_object_at(slot, cell, extra_flags, bomb_type, power_override, slide_fuse)
		pin_bomb.detonation_pending = true
		b.ship.set_state_and_reset(8 + facing)
		if is_shark_single:
			st["ship_fire_cd"] = 26
		ctx.emit_sound(152) # Wave/Itm_TankFire (0x5b0290)
		if is_shark_single:
			ctx.emit_sound(155) # Wave/Itm_SharkFire (0x5b1d6d)
		return true

	# sub_5B0053 fallback (0x5b0345..0x5b03ab): place stationary bomb under vehicle via sub_6EFD24.
	if (
		(cell_pt == null or cell_pt.can_entity_rest_on_tile())
		and find_bomb_at_cell(cell.x, cell.y) < 0
	):
		_spawn_bomb_object_at(slot, cell, extra_flags, bomb_type, power_override, fuse_override)
		b.ship.set_state_and_reset(8 + facing)
		if is_shark_single:
			st["ship_fire_cd"] = 26
		ctx.emit_sound(152) # Wave/Itm_TankFire (0x5b0290)
		if is_shark_single:
			ctx.emit_sound(155) # Wave/Itm_SharkFire (0x5b1d6d)
		return true
	return false


func try_place_bomb(
	slot: int,
	extra_flags: int = 0,
	bomb_type: int = 0,
	power_override: int = -1,
	fuse_override: int = -1,
	ignore_limit: bool = false
) -> bool:
	if slot < 0 or slot >= bombers.size():
		return false
	var b: GOBomber = bombers[slot]
	var st: Dictionary = bomber_stats[slot]
	if b.is_dead or not b.is_normal_alive():
		return false
	if (b.jump_duration > 0 and b.jump_step < b.jump_duration) or b.is_ship_transitioning():
		return false

	var cell: Vector2i = b.get_grid_cell()
	var facing: int = clampi(b.get_mount_dir(), 0, 3)

	# Tank firing (special_type == 5) & Shark firing/spitting (special_type == 6) per sub_5B19B3 (26-tick cooldown = 0x1A).
	if extra_flags == 0 and bomb_type == 0 and not ignore_limit and b.is_mounted_ship and b.ship != null and b.ship.is_valid:
		var sspec: Dictionary = ActiveItemMan.get_ship_spec(b.ship.ship_id)
		var special_type: int = int(sspec.get("special_type", 0))
		if special_type == 5:
			return _try_fire_ship_slide_bomb(slot, cell, facing, extra_flags, bomb_type, power_override, fuse_override)
		elif special_type == 6:
			if int(st.get("ship_fire_cd", 0)) > 0:
				return false
			var eaten: int = int(st.get("shark_eaten_bombs", 0))
			if eaten <= 0:
				# C sub_5B19B3 (0x5b1d4d..0x5b1d6d): Shark with 0 eaten bombs fires a single sliding bomb (152 + 155, cd=26).
				return _try_fire_ship_slide_bomb(slot, cell, facing, extra_flags, bomb_type, power_override, fuse_override, true)
			if not tile_grid.is_in_bounds(cell.x, cell.y):
				return false
			var shark_pt: GOTilePassable = passable_tiles.get(cell, null) as GOTilePassable
			if shark_pt != null and not shark_pt.can_bomb_exit_dir(facing):
				return false
			# C sub_5B19B3 (ca_part1.c:359284..359360) + sub_591E1D:
			# spit_cap = min(2 * eaten, 10 - active_bombs), each scanning dist 10..1 for distinct landing cells.
			var active_cnt: int = count_active_bombs_for_slot(slot)
			var spit_cap: int = mini(2 * eaten, maxi(0, 10 - active_cnt))
			if spit_cap <= 0:
				return false
			var occupied_targets: Dictionary = {}
			var fired_cnt: int = 0
			var probe: GOBomb = GOBomb.new()
			probe.set_map_grid(tile_grid)
			probe.grid_col = cell.x
			probe.grid_row = cell.y
			for _ti in range(spit_cap):
				var res: Dictionary = probe.calc_shark_spit_target(facing, occupied_targets, Callable(self, "_can_bomb_land_at_cell"))
				if not bool(res.get("ok", false)):
					break
				var tc: int = int(res["col"])
				var tr: int = int(res["row"])
				var flight_ticks: int = int(ceil(float(int(res["flight_ms"])) / 33.0))
				var spit_fuse: int = fuse_override if fuse_override >= 0 else (DEFAULT_FUSE_TICKS + flight_ticks)
				var shark_bomb: GOBomb = _spawn_bomb_object_at(slot, cell, extra_flags, bomb_type, power_override, spit_fuse)
				shark_bomb.start_throw(facing, true, tc, tr, true)
				shark_bomb.set_draw_z_bias(40)
				occupied_targets[Vector2i(tc, tr)] = true
				fired_cnt += 1
			if fired_cnt > 0:
				st["shark_eaten_bombs"] = 0
				b.ship.set_shark_eaten_tier(0, true)
				b.ship.set_state_and_reset(8 + facing)
				st["ship_fire_cd"] = 26
				ctx.emit_sound(157) # Wave/Itm_SharkThrowBomb
				return true
			return false

	if not ignore_limit and int(b.buff_timers.get("no_bomb_curse", 0)) > 0:
		return false
	if not ignore_limit and count_active_bombs_for_slot(slot) >= int(st["max_bombs"]):
		return false
	if not tile_grid.is_in_bounds(cell.x, cell.y):
		return false
	if tile_grid.is_solid_blocked(cell.x, cell.y) or tile_grid.is_box_blocked(cell.x, cell.y):
		return false
	var cell_pt: GOTilePassable = passable_tiles.get(cell, null) as GOTilePassable
	if cell_pt != null and not cell_pt.can_entity_rest_on_tile():
		return false
	if find_bomb_at_cell(cell.x, cell.y) >= 0:
		return false

	var bomb: GOBomb = _spawn_bomb_object_at(slot, cell, extra_flags, bomb_type, power_override, fuse_override)
	if snowball_component.enabled or bomb.snow_flag != 0:
		ctx.emit_ui_sound("Cha_BombIgnite_SnowBall")
	else:
		ctx.emit_sound(9) # Wave/Cha_BombIgnite
	return true


func _is_bomber_touching_cell_edge(b: GOBomber, cell: Vector2i, dir: int) -> bool:
	var left_edge: int = cell.x * TileGrid.TILE_SIZE
	var right_edge: int = (cell.x + 1) * TileGrid.TILE_SIZE - 1
	var top_edge: int = cell.y * TileGrid.TILE_SIZE
	var bottom_edge: int = (cell.y + 1) * TileGrid.TILE_SIZE - 1
	match dir:
		GOBomberBase.DIR_LEFT:
			return b.pos_x <= left_edge + 4
		GOBomberBase.DIR_RIGHT:
			return b.pos_x + TileGrid.TILE_SIZE - 1 >= right_edge - 4
		GOBomberBase.DIR_UP:
			return b.pos_y - (TileGrid.TILE_SIZE - 1) <= top_edge + 4
		GOBomberBase.DIR_DOWN:
			return b.pos_y >= bottom_edge - 4
	return false


func _reset_push_state(st: Dictionary) -> void:
	st["push_dir"] = -1
	st["push_target"] = Vector2i(-1, -1)
	st["push_ticks"] = 0


func _spawn_kicked_object_effect(x: int, y: int, dir: int) -> void:
	var kfx := GOKickedObjectEffect.new()
	kfx.trigger_kick(x, y, dir, 10)
	kicked_object_effects.append(kfx)


func _try_kick_or_push_for_bomber(slot: int) -> void:
	var b: GOBomber = bombers[slot]
	var st: Dictionary = bomber_stats[slot]
	if b.is_dead or b.is_trapped or b.is_ship_transitioning() or b.move_input_dir < 0 or b.move_input_dir > 3:
		_reset_push_state(st)
		return
	var eff_dir: int = (b.move_input_dir + 2) % 4 if b.is_reverse_control_curse() else b.move_input_dir
	var cell: Vector2i = b.get_grid_cell()
	if not _is_bomber_touching_cell_edge(b, cell, eff_dir):
		_reset_push_state(st)
		return
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[eff_dir]
	var adj: Vector2i = cell + delta
	var dest: Vector2i = adj + delta

	# 0. Shark eat bomb on walk contact (ca_part1.c:626679..626688 -> sub_702FCA, capped at eaten < 3).
	if (
		b.is_mounted_ship
		and b.ship != null
		and b.ship.is_valid
		and b.ship.ship_id == AssetEnums.EShipId.SHIP_SHARK
		and int(st.get("shark_eaten_bombs", 0)) < 3
	):
		for cand_cell: Vector2i in _get_adjacent_core_cells(b, eff_dir):
			var eat_idx: int = _find_throwable_bomb_at_cell(cand_cell.x, cand_cell.y)
			if eat_idx >= 0:
				var eat_bomb: GOBomb = bombs[eat_idx]
				eat_bomb.set_valid(false)
				bombs.remove_at(eat_idx)
				if eat_idx < bomb_fuses.size():
					bomb_fuses.remove_at(eat_idx)
				var new_eaten: int = mini(int(st.get("shark_eaten_bombs", 0)) + 1, 3)
				st["shark_eaten_bombs"] = new_eaten
				b.ship.set_shark_eaten_tier(new_eaten, true)
				b.ship.set_state_and_reset(12 + eff_dir)
				b.ship.trigger_shark_eat_effect([])
				ctx.emit_sound(156) # Wave/Itm_SharkEatBomb
				_reset_push_state(st)
				return

	# 1. Kick adjacent stationary bomb when equipped with Shoe (ITEM_SHOE) — sub_702F55 / sub_702DE4.
	# Flying mounts fly over ground bombs and do not kick them (sub_59DA6F vtable+392).
	if bool(st.get("can_kick", false)) and not b.is_flying_mount():
		for cand_cell: Vector2i in _get_adjacent_core_cells(b, eff_dir):
			var b_idx: int = _find_throwable_bomb_at_cell(cand_cell.x, cand_cell.y)
			if b_idx >= 0:
				var bomb: GOBomb = bombs[b_idx]
				var slide_dest: Vector2i = _calc_kick_slide_dest(cand_cell.x, cand_cell.y, eff_dir, bomb, slot)
				if slide_dest != cand_cell:
					_spawn_kicked_object_effect(bomb.pos_x, bomb.pos_y, eff_dir)
					bomb.start_kick_slide(eff_dir, slide_dest.x, slide_dest.y, 1)
					if b_idx < bomb_fuses.size():
						bomb_fuses[b_idx] = _get_default_bomb_fuse(bomb)
					ctx.emit_sound(76) # Wave/Cha_KickBomb
					_reset_push_state(st)
					return
				# @c_ref: ca_part1.c:625162..625178 (sub_702DE4) — kicking directly into an adjacent directional pin detonates it.
				var kick_dest: Vector2i = cand_cell + delta
				if (
					not tile_grid.has_cell_pin_dir(cand_cell.x, cand_cell.y, -1)
					and tile_grid.is_in_bounds(kick_dest.x, kick_dest.y)
					and (tile_grid.is_solid_blocked(kick_dest.x, kick_dest.y) or tile_grid.is_box_blocked(kick_dest.x, kick_dest.y))
					and tile_grid.has_cell_pin_dir(kick_dest.x, kick_dest.y, eff_dir)
				):
					_spawn_kicked_object_effect(bomb.pos_x, bomb.pos_y, eff_dir)
					bomb.detonation_pending = true
					ctx.emit_sound(76) # Wave/Cha_KickBomb
					_reset_push_state(st)
					return

	# 2. Push adjacent movable box into free ground / passable / decorator tile after sustained press.
	if tile_grid.is_box_movable(adj.x, adj.y):
		var mbox: GOTileMoveAbleBox = movable_boxes.get(adj, null) as GOTileMoveAbleBox
		var box_mid_slide: bool = mbox != null and (mbox.get_pos() != mbox.get_target_pixel_pos())
		var dest_ttype: int = tile_grid.get_tile_type(dest.x, dest.y) if tile_grid.is_in_bounds(dest.x, dest.y) else -1
		var dest_type_ok: bool = (
			(dest_ttype == MapEnums.ETileType.TILE_GROUND
			or dest_ttype == MapEnums.ETileType.TILE_PASSABLE
			or dest_ttype == MapEnums.ETileType.TILE_DECORATOR)
			and not tile_grid.is_ground_blocked(dest.x, dest.y)
		)
		var dest_pt_check: GOTilePassable = passable_tiles.get(dest, null) as GOTilePassable
		var adj_pt_check: GOTilePassable = passable_tiles.get(adj, null) as GOTilePassable
		# @c_ref: 0x0072C2B2 / 0x0072C421 (ca_part1.c:660940..661019) — box push uses b4 walk mask for both exit and enter.
		var pass_ok: bool = (
			(adj_pt_check == null or adj_pt_check.can_walk_exit_dir(eff_dir))
			and (dest_pt_check == null or dest_pt_check.can_walk_enter_dir(eff_dir))
		)
		var dest_free: bool = (
			not box_mid_slide
			and dest_type_ok
			and pass_ok
			and find_bomb_at_cell(dest.x, dest.y) < 0
			and not _is_cell_occupied_by_actor(dest.x, dest.y, -1)
		)
		if dest_free:
			if int(st["push_dir"]) == eff_dir and st["push_target"] == adj:
				st["push_ticks"] = int(st["push_ticks"]) + 1
			else:
				st["push_dir"] = eff_dir
				st["push_target"] = adj
				st["push_ticks"] = 1
			if int(st["push_ticks"]) >= PUSH_BOX_HOLD_TICKS:
				var oid: int = tile_grid.get_object_id(adj.x, adj.y)
				_clear_item_at_cell(dest.x, dest.y)
				_destroy_traps_at_cell(dest.x, dest.y, false)
				if tile_grid.move_box(adj.x, adj.y, dest.x, dest.y):
					if mbox != null:
						movable_boxes.erase(adj)
						movable_boxes[dest] = mbox
						mbox.grid_col = GOTile.s32(dest.x)
						mbox.grid_row = GOTile.s32(dest.y)
						mbox.target_col = GOTile.s32(dest.x)
						mbox.target_row = GOTile.s32(dest.y)
					if passable_tiles.has(dest):
						var dest_pt: GOTilePassable = passable_tiles[dest] as GOTilePassable
						if dest_pt != null:
							# @c_ref: 0x005C0C2E / ca.exe.c:665773 — dw6==0 passables break on blast, not box push.
							dest_pt.set_pass_state(2 if (eff_dir == GOBomberBase.DIR_LEFT or eff_dir == GOBomberBase.DIR_RIGHT) else 1, true)
							for sid: int in dest_pt.emitted_sounds:
								ctx.emit_sound(sid)
							dest_pt.emitted_sounds.clear()
					_box_move_events.append({
						"from": adj,
						"to": dest,
						"obj_id": oid,
					})
				_reset_push_state(st)
			return

	_reset_push_state(st)


func _step_bombs() -> void:
	var to_detonate: Array[int] = []
	for i in range(bombs.size()):
		if not bombs[i].is_valid:
			continue
		var bm: GOBomb = bombs[i]
		var prev_cell: Vector2i = bm.get_current_grid_cell()
		var prev_slide: int = bm.slide_state
		if not bm.detonation_pending:
			bm.step_anim()
		var cur_cell: Vector2i = bm.get_current_grid_cell()
		if (
			(bm.slide_state == GOBomb.SLIDE_KICK and cur_cell != prev_cell)
			or (prev_slide != GOBomb.SLIDE_LANDED and bm.slide_state == GOBomb.SLIDE_LANDED)
		):
			var pt: GOTilePassable = passable_tiles.get(cur_cell, null) as GOTilePassable
			if pt != null and pt.tile_attr_32 != 100:
				var dir: int = bm.kick_dir if (bm.slide_state == GOBomb.SLIDE_KICK or prev_slide == GOBomb.SLIDE_KICK) else bm.throw_dir
				# @c_ref: ca_part2.c:224306 — sub_5C1175(2 - (dir % 2 != 0), 1)
				var shake_state: int = 2 if (dir == GOBomberBase.DIR_LEFT or dir == GOBomberBase.DIR_RIGHT) else 1
				pt.set_pass_state(shake_state, true)
				for sid: int in pt.emitted_sounds:
					ctx.emit_sound(sid)
				pt.emitted_sounds.clear()
		var is_airborne_throw: bool = (
			bm.slide_state == GOBomb.SLIDE_THROW_NORMAL
			or bm.slide_state == GOBomb.SLIDE_THROW_FAR
			or bm.is_thrown_arc != 0
		)
		var was_airborne_throw: bool = (
			prev_slide == GOBomb.SLIDE_THROW_NORMAL
			or prev_slide == GOBomb.SLIDE_THROW_FAR
		)
		if was_airborne_throw and bm.slide_state == GOBomb.SLIDE_LANDED and i < bomb_fuses.size():
			bomb_fuses[i] = _get_default_bomb_fuse(bm)
		# Note: sub_59164B -> sub_58F806 does NOT check CGOFlame stream for sliding bombs (only pins/hazards).
		if (bm.slide_state == GOBomb.SLIDE_KICK or prev_slide == GOBomb.SLIDE_KICK) and monster_component.enabled:
			var kick_rect := Rect2i(bm.pos_x, bm.pos_y - 39, 40, 40)
			for bm_boss: GONpcObject in monster_component.monsters:
				if bm_boss != null and bm_boss.is_valid and bm_boss.is_boss and bm_boss.hp > 0:
					if kick_rect.intersects(bm_boss.get_collision_rect()):
						bm.snap_to_grid(cur_cell.x, cur_cell.y)
						bm.detonation_pending = true
						break
		if not is_airborne_throw:
			_trigger_bomb_if_on_center_pin(bm)
		# Proximity Sensor Mine (FLAG_EXTRA_32): arms after 25 ticks and detonates when an enemy approaches within 1 tile.
		if (bm.bomb_flags & GOBomb.FLAG_EXTRA_32) != 0 and (REMOTE_BOMB_FUSE_TICKS - bomb_fuses[i]) >= 25:
			for s_idx in range(bombers.size()):
				var tgt: GOBomber = bombers[s_idx]
				if tgt.is_dead or tgt.is_trapped or s_idx == bm.owner_slot:
					continue
				if bm.owner_slot >= 0 and bm.owner_slot < bombers.size() and tgt.team_color == bombers[bm.owner_slot].team_color:
					continue
				var tc: Vector2i = tgt.get_grid_cell()
				if absi(tc.x - bm.grid_col) + absi(tc.y - bm.grid_row) <= 1:
					bm.detonation_pending = true
					break
		bomb_fuses[i] = bomb_fuses[i] - 1
		if (not is_airborne_throw and bomb_fuses[i] <= 0) or bm.detonation_pending:
			to_detonate.append(i)

	if not to_detonate.is_empty():
		_active_blast_hole_visited.clear()
		_active_blast_wave_state.clear()
		var queue: Array[int] = to_detonate.duplicate()
		var initial_count: int = to_detonate.size()
		var exploded: Dictionary = {}
		var det_order: int = 0
		while not queue.is_empty():
			var idx: int = queue.pop_front()
			if exploded.has(idx) or idx < 0 or idx >= bombs.size() or not bombs[idx].is_valid:
				continue
			exploded[idx] = true
			var is_chain: bool = det_order >= initial_count or initial_count > 1
			_detonate_bomb(idx, queue, is_chain)
			det_order += 1

		var next_bombs: Array[GOBomb] = []
		var next_fuses: Array[int] = []
		for i in range(bombs.size()):
			if bombs[i].is_valid and not exploded.has(i):
				next_bombs.append(bombs[i])
				next_fuses.append(bomb_fuses[i])
		bombs = next_bombs
		bomb_fuses = next_fuses
		_check_flames_against_bombers()
		_check_flames_against_monsters()


# @c_ref: 0x0072AB7A — per-wave cell state check/mark (0=empty, 1=lit, 2=box-blocked).
func _mark_blast_wave_cell(col: int, row: int) -> Dictionary:
	var key := Vector2i(col, row)
	var cur: int = int(_active_blast_wave_state.get(key, 0))
	if cur == 2:
		return {"ok": false, "spawn": false}
	if tile_grid.is_box_blocked(col, row):
		_active_blast_wave_state[key] = 2
		if _hit_box_at_cell(col, row):
			_maybe_spawn_item_at(col, row)
		return {"ok": false, "spawn": false}
	if cur == 1:
		return {"ok": true, "spawn": false}
	_active_blast_wave_state[key] = 1
	return {"ok": true, "spawn": true}


func _trigger_solid_blast_reaction(col: int, row: int) -> void:
	var st_anc: Vector2i = tile_grid.get_static_anchor(col, row)
	var st_obj: GOTileStatic = static_tiles.get(st_anc, null) as GOTileStatic
	if st_obj != null:
		var attr16: int = st_obj.get_attr_16()
		if attr16 >= 10101 and attr16 <= 10199:
			st_obj.template_name = "Tile15_Static/Aft%02d" % (attr16 - 10100)
			st_obj.set_state_and_reset(0)
	var reactive_st: Variant = static_tiles.get(st_anc, null)
	if reactive_st is GOTileStaticReactive:
		(reactive_st as GOTileStaticReactive).set_state_and_reset(3)


# @c_ref: 0x0072DB49 — area flame cell (state 75, start_frame = -dist).
func _spawn_area_blast_cell(
	nc: int,
	nr: int,
	origin_col: int,
	origin_row: int,
	reach: int,
	chain_queue: Array[int],
	is_snow: bool,
	b_deco: int,
	owner_slot: int,
	owner_team: int,
	b_time64: int
) -> void:
	if not tile_grid.is_in_bounds(nc, nr):
		return
	if tile_grid.is_solid_blocked(nc, nr):
		_trigger_solid_blast_reaction(nc, nr)
		return
	var mark: Dictionary = _mark_blast_wave_cell(nc, nr)
	if not bool(mark["ok"]) or not bool(mark["spawn"]):
		return
	var dx: int = absi(nc - origin_col)
	var dy: int = absi(nr - origin_row)
	var dist: int = maxi(dx, dy)
	if dist == reach and dx == dy:
		dist += 1
	_spawn_blast_cell(nc, nr, -1, false, false, chain_queue, is_snow, b_deco, 75, -dist, owner_slot, owner_team, reach, b_time64)


# @c_ref: 0x0072D9B1 — single-direction ray expansion (step0 = 0..reach-1).
func _expand_blast_ray(
	col: int,
	row: int,
	d: int,
	reach: int,
	chain_queue: Array[int],
	is_snow: bool,
	b_deco: int,
	owner_slot: int,
	owner_team: int,
	b_time64: int
) -> void:
	if d < 0 or d > 3 or reach <= 0:
		return
	var center_pt: GOTilePassable = passable_tiles.get(Vector2i(col, row), null) as GOTilePassable
	if center_pt != null and not center_pt.can_blast_exit_dir(d):
		return
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
	for step0 in range(reach):
		var nc: int = col + delta.x * (step0 + 1)
		var nr: int = row + delta.y * (step0 + 1)
		if not tile_grid.is_in_bounds(nc, nr):
			break
		if tile_grid.is_solid_blocked(nc, nr):
			_trigger_solid_blast_reaction(nc, nr)
			break
		var next_pt: GOTilePassable = passable_tiles.get(Vector2i(nc, nr), null) as GOTilePassable
		if next_pt != null and not next_pt.can_blast_enter_dir(d):
			break
		var mark: Dictionary = _mark_blast_wave_cell(nc, nr)
		if not bool(mark["ok"]):
			break
		if bool(mark["spawn"]):
			var arm_state: int = 15 * (d + 1) + clampi(reach - 1 - step0, 0, 14)
			var arm_start_frame: int = -step0
			var is_arm_end: bool = (step0 == reach - 1)
			_spawn_blast_cell(nc, nr, d, is_arm_end, false, chain_queue, is_snow, b_deco, arm_state, arm_start_frame, owner_slot, owner_team, reach, b_time64)
		if next_pt != null and not next_pt.can_blast_exit_dir(d):
			break


func _detonate_bomb(idx: int, chain_queue: Array[int], is_chain: bool = false) -> void:
	var bomb: GOBomb = bombs[idx]
	bomb.set_valid(false)
	var col: int = bomb.grid_col
	var row: int = bomb.grid_row
	var reach: int = maxi(bomb.power, 1)
	var owner_slot: int = bomb.owner_slot
	var owner_team: int = -1
	if owner_slot >= 0 and owner_slot < bombers.size():
		owner_team = bombers[owner_slot].team_color
	var b_time64: int = (bomb.spawn_time_hi << 32) | (bomb.spawn_time_lo & 0xFFFFFFFF)

	game_stage.shake_ticks = 10 if bomb.bomb_type == 9 else 6
	game_stage.shake_amplitude = 4 if bomb.bomb_type == 9 else 2

	var is_snow: bool = snowball_component.enabled or bomb.snow_flag != 0
	var b_deco: int = bomb.deco_id
	var b_exp_deco: int = bomb.get_exp_deco_id()
	var exp_anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)

	# CGameStage::DetonateBomb (0x00731176):
	# Only bomb_type 1 or 6 with explicit exp_deco_id > 0 (sub_5910B4) spawn CGOBombExplosionEffect.
	var spawned_exp_deco: int = 0
	if is_snow:
		_spawn_simple_fx(exp_anchor.x, exp_anchor.y, "Bomb/SnowBallEx1", BLAST_DURATION_TICKS, 0)
	elif bomb.bomb_type == 9:
		spawned_exp_deco = b_exp_deco if b_exp_deco > 0 else 4
		var nbex := GOBombExplosionEffect.new(spawned_exp_deco)
		nbex.activate_at(exp_anchor.x, exp_anchor.y)
		bomb_explosion_effects.append(nbex)
	elif (bomb.bomb_type == 1 or bomb.bomb_type == 6) and b_exp_deco > 0:
		spawned_exp_deco = b_exp_deco
		var bex := GOBombExplosionEffect.new(spawned_exp_deco)
		bex.activate_at(exp_anchor.x, exp_anchor.y)
		bomb_explosion_effects.append(bex)

	_emit_bomb_explosion_sound(bomb, is_snow, spawned_exp_deco, is_chain)

	var max_col: int = maxi(tile_grid.cols - 1, 0)
	var max_row: int = maxi(tile_grid.rows - 1, 0)
	var center_key := Vector2i(col, row)

	# @c_ref: 0x0073057B — dispatch bomb blast shape (param_82: 4=shaped, 2=ring, 1=single-dir, else=normal 4-ray).
	if bomb.param_82 == 4:
		var shape: int = bomb.param_85
		match shape:
			1: # Square
				for c1 in range(maxi(0, col - reach), mini(max_col, col + reach) + 1):
					for r1 in range(maxi(0, row - reach), mini(max_row, row + reach) + 1):
						_spawn_area_blast_cell(c1, r1, col, row, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)
			2: # Diamond (manhattan <= reach)
				for c2 in range(maxi(0, col - reach), mini(max_col, col + reach) + 1):
					for r2 in range(maxi(0, row - reach), mini(max_row, row + reach) + 1):
						if absi(col - c2) + absi(row - r2) <= reach:
							_spawn_area_blast_cell(c2, r2, col, row, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)
			3: # Diamond (manhattan <= reach + 1)
				for c3 in range(maxi(0, col - reach), mini(max_col, col + reach) + 1):
					for r3 in range(maxi(0, row - reach), mini(max_row, row + reach) + 1):
						if absi(col - c3) + absi(row - r3) <= reach + 1:
							_spawn_area_blast_cell(c3, r3, col, row, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)
			4: # Single-direction line (excluding center)
				var sdir: int = bomb.param_88
				if sdir == 0:
					for c4l in range(maxi(0, col - reach), col):
						_spawn_area_blast_cell(c4l, row, col, row, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)
				elif sdir == 2:
					for c4r in range(col + 1, mini(max_col, col + reach) + 1):
						_spawn_area_blast_cell(c4r, row, col, row, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)
				elif sdir == 1:
					for r4u in range(maxi(0, row - reach), row):
						_spawn_area_blast_cell(col, r4u, col, row, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)
				elif sdir == 3:
					for r4d in range(row + 1, mini(max_row, row + reach) + 1):
						_spawn_area_blast_cell(col, r4d, col, row, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)
			5: # Cross (excluding center)
				for c5 in range(maxi(0, col - reach), mini(max_col, col + reach) + 1):
					if c5 != col:
						_spawn_area_blast_cell(c5, row, col, row, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)
				for r5 in range(maxi(0, row - reach), mini(max_row, row + reach) + 1):
					if r5 != row:
						_spawn_area_blast_cell(col, r5, col, row, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)
	elif bomb.param_82 == 2:
		if bomb.param_91 > 0 and reach > 0:
			for k in range(reach):
				var rad: int = k + bomb.param_91
				var x0: int = col - rad if col - rad >= 0 else -1
				var y0: int = row - rad if row - rad >= 0 else -1
				var x1: int = col + rad if col + rad <= max_col else -1
				var y1: int = row + rad if row + rad <= max_row else -1
				var edges: Array[int] = [x0, y0, x1, y1]
				for ei in range(4):
					var edge: int = edges[ei]
					if edge == -1:
						continue
					if ei % 2 == 1:
						var start_c: int = x0 if x0 != -1 else 0
						var end_c: int = x1 if x1 != -1 else max_col
						for rc in range(start_c, end_c + 1):
							_spawn_area_blast_cell(rc, edge, col, row, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)
					else:
						var start_r: int = y0 if y0 != -1 else 0
						var end_r: int = y1 if y1 != -1 else max_row
						for rr in range(start_r, end_r + 1):
							_spawn_area_blast_cell(edge, rr, col, row, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)
	elif bomb.param_82 == 1:
		if int(_active_blast_wave_state.get(center_key, 0)) == 0:
			if bomb.power > 0:
				_active_blast_wave_state[center_key] = 1
				_spawn_blast_cell(col, row, -1, false, true, chain_queue, is_snow, b_deco, clampi(reach - 1, 0, 14), 0, owner_slot, owner_team, reach, b_time64)
			else:
				_spawn_area_blast_cell(col, row, col, row, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)
		_expand_blast_ray(col, row, bomb.param_88, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)
	else:
		# Center cell (0x00730E9A..0x00730EB6): state = clampi(power - 1, 0, 14), start_frame = 0.
		if int(_active_blast_wave_state.get(center_key, 0)) == 0:
			_active_blast_wave_state[center_key] = 1
			var center_state: int = clampi(reach - 1, 0, 14)
			_spawn_blast_cell(col, row, -1, false, true, chain_queue, is_snow, b_deco, center_state, 0, owner_slot, owner_team, reach, b_time64)

		# Nuclear Skill Bomb (bomb_type == 9, 0x0072DC13): 3x3 area flame cells use state = 75, start_frame = -dist.
		var center_pt: GOTilePassable = passable_tiles.get(center_key, null) as GOTilePassable
		if bomb.bomb_type == 9:
			for dr in range(-1, 2):
				for dc in range(-1, 2):
					if dc == 0 and dr == 0:
						continue
					var nc0: int = col + dc
					var nr0: int = row + dr
					if not tile_grid.is_in_bounds(nc0, nr0):
						continue
					var dir_out: int = -1
					if dc == 0 and dr == -1:
						dir_out = GOBomberBase.DIR_UP
					elif dc == 0 and dr == 1:
						dir_out = GOBomberBase.DIR_DOWN
					elif dc == -1 and dr == 0:
						dir_out = GOBomberBase.DIR_LEFT
					elif dc == 1 and dr == 0:
						dir_out = GOBomberBase.DIR_RIGHT
					if dir_out >= 0:
						if center_pt != null and not center_pt.can_blast_exit_dir(dir_out):
							continue
						var next_pt0: GOTilePassable = passable_tiles.get(Vector2i(nc0, nr0), null) as GOTilePassable
						if next_pt0 != null and not next_pt0.can_blast_enter_dir(dir_out):
							continue
					elif center_pt != null and not center_pt.can_blast_exit_dir(0) and not center_pt.can_blast_exit_dir(1) and not center_pt.can_blast_exit_dir(2) and not center_pt.can_blast_exit_dir(3):
						continue
					_spawn_area_blast_cell(nc0, nr0, col, row, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)

		# 4 rays (0x0072DAA2..0x0072DAED + 0x0072AB7A).
		for d in range(4):
			_expand_blast_ray(col, row, d, reach, chain_queue, is_snow, b_deco, owner_slot, owner_team, b_time64)

	# @c_ref: 0x005BFDF7 / 0x0072D669 (ca_part1.c:664674, 666560..666609)
	# Triggered ONLY when a bomb detonates on a Hole ground tile:
	# queues all bombs on any Hole cell and erupts 1-tile crosses on EVERY unblocked Hole cell on the map.
	if tile_grid.is_hole_ground_tile(col, row):
		_trigger_hole_chain_explosion(col, row, chain_queue, is_snow, b_deco, owner_slot, owner_team, reach, b_time64)

	_check_flames_against_bombers()
	_check_flames_against_monsters()


# @c_ref: 0x0072D669 / ca_part1.c:662057..662144, 666560..666609
func _trigger_hole_chain_explosion(
	src_col: int,
	src_row: int,
	chain_queue: Array[int],
	is_snow: bool,
	bomb_deco_id: int,
	owner_slot: int,
	owner_team: int,
	reach: int,
	time64: int
) -> void:
	var src_pos := Vector2i(src_col, src_row)
	if _active_blast_hole_visited.has(src_pos):
		return
	_active_blast_hole_visited[src_pos] = true
	# 1. Immediately queue every other active unexploded bomb sitting on ANY Hole ground cell (ca_part1.c:666577).
	for bi in range(bombs.size()):
		var ob: GOBomb = bombs[bi]
		if ob == null or not ob.can_chain_detonate():
			continue
		if tile_grid.is_hole_ground_tile(ob.grid_col, ob.grid_row):
			ob.detonation_pending = true
			if not chain_queue.has(bi):
				chain_queue.append(bi)
	# 2. Scan ALL Hole ground cells on the entire map and emit center + 1-tile cross on each unblocked Hole (sub_72D669).
	for linked: Vector2i in hole_cells:
		if _active_blast_hole_visited.has(linked):
			continue
		_active_blast_hole_visited[linked] = true
		if tile_grid.is_solid_blocked(linked.x, linked.y) or tile_grid.is_box_blocked(linked.x, linked.y):
			continue
		_spawn_blast_cell(linked.x, linked.y, -1, false, true, chain_queue, is_snow, bomb_deco_id, 0, 0, owner_slot, owner_team, reach, time64)
		var hole_center_pt: GOTilePassable = passable_tiles.get(linked, null) as GOTilePassable
		for ld in range(4):
			if hole_center_pt != null and not hole_center_pt.can_blast_exit_dir(ld):
				continue
			var ldelta: Vector2i = GOBomb.BOMB_DIR_DELTAS[ld]
			var lnc: int = linked.x + ldelta.x
			var lnr: int = linked.y + ldelta.y
			if not tile_grid.is_in_bounds(lnc, lnr):
				continue
			if tile_grid.is_solid_blocked(lnc, lnr):
				var st_anc_l: Vector2i = tile_grid.get_static_anchor(lnc, lnr)
				var st_l: GOTileStatic = static_tiles.get(st_anc_l, null) as GOTileStatic
				if st_l != null:
					var attr16_l: int = st_l.get_attr_16()
					if attr16_l >= 10101 and attr16_l <= 10199:
						st_l.template_name = "Tile15_Static/Aft%02d" % (attr16_l - 10100)
						st_l.set_state_and_reset(0)
				var reactive_stl: Variant = static_tiles.get(st_anc_l, null)
				if reactive_stl is GOTileStaticReactive:
					(reactive_stl as GOTileStaticReactive).set_state_and_reset(3)
				continue
			var hole_next_pt: GOTilePassable = passable_tiles.get(Vector2i(lnc, lnr), null) as GOTilePassable
			if hole_next_pt != null and not hole_next_pt.can_blast_enter_dir(ld):
				continue
			if tile_grid.is_box_blocked(lnc, lnr):
				if _hit_box_at_cell(lnc, lnr):
					_maybe_spawn_item_at(lnc, lnr)
			else:
				_spawn_blast_cell(lnc, lnr, ld, true, false, chain_queue, is_snow, bomb_deco_id, 15 * (ld + 1), 0, owner_slot, owner_team, reach, time64)


func _emit_bomb_explosion_sound(bomb: GOBomb, is_snow: bool, exp_deco_id: int, is_chain: bool) -> void:
	if bomb.bomb_type == 9:
		ctx.emit_ui_sound("Wave/IamBossNuclearBomb")
	elif is_snow:
		ctx.emit_ui_sound("Wave/Cha_BombExplode_SnowBall")
	elif is_chain:
		ctx.emit_sound(8) # Wave/Cha_BombExplodeMulti
	else:
		ctx.emit_sound(7) # Wave/Cha_BombExplode (SoundManRenew Case 7 -> 7 single or 8 multi within 200ms)
	if bomb.bomb_type != 9 and not is_snow and exp_deco_id > 1 and ctx.sound_man != null and ctx.sound_man.find_wave_id_by_name("Wave/BombExplosion%03d" % exp_deco_id) > 0:
		ctx.emit_ui_sound("Wave/BombExplosion%03d" % exp_deco_id)


func _get_or_create_flame_at_cell(col: int, row: int, is_snow: bool, bomb_deco_id: int) -> GOFlame:
	for existing: GOFlame in flames:
		if existing != null and existing.is_valid and existing.grid_col == col and existing.grid_row == row:
			if is_snow or snowball_component.enabled:
				existing.template_name = "Flame/FlameSnow"
			return existing
	var fl := GOFlame.new()
	fl.grid_col = col
	fl.grid_row = row
	fl.bomb_deco_id = bomb_deco_id
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	fl.set_pos(anchor.x, anchor.y)
	fl.sync_last_update_pos()
	if is_snow or snowball_component.enabled:
		fl.template_name = "Flame/FlameSnow"
	flames.append(fl)
	return fl


func _spawn_blast_cell(
	col: int,
	row: int,
	dir: int,
	is_end: bool,
	is_center: bool,
	chain_queue: Array[int],
	is_snow: bool = false,
	bomb_deco_id: int = 0,
	flame_state_override: int = -1,
	start_frame: int = 0,
	owner_slot: int = -1,
	team_color: int = -1,
	power: int = 1,
	time64: int = 0,
	from_boss: bool = false
) -> void:
	var fl: GOFlame = _get_or_create_flame_at_cell(col, row, is_snow, bomb_deco_id)
	var eff_power: int = maxi(power, 1)
	var eff_state: int = flame_state_override
	if eff_state < 0:
		if is_center:
			eff_state = clampi(eff_power - 1, 0, 14)
		else:
			var base_state: int = 15 * (1 + clampi(dir, 0, 3))
			eff_state = base_state if is_end else (base_state + clampi(eff_power - 1, 1, 14))
	fl.add_flame(eff_state, start_frame, owner_slot, team_color, eff_power, dir, time64)

	var delay_ticks: int = maxi(-start_frame, 0)
	var state_dur: int = fl.get_state_frame_count(eff_state)
	blasts.append({
		"col": col,
		"row": row,
		"dir": dir,
		"is_end": is_end,
		"is_center": is_center,
		"is_snow": is_snow,
		"delay_ticks": delay_ticks,
		"remaining_ticks": state_dur,
		"bomb_deco_id": bomb_deco_id,
		"flame_state": eff_state,
		"from_boss": from_boss,
	})
	# Chain-react only settled, active, chain-eligible bombs (sub_72D090 / sub_72D134 / sub_72D21B).
	for bi_c in range(bombs.size()):
		var cb: GOBomb = bombs[bi_c]
		if cb.grid_col == col and cb.grid_row == row and cb.can_chain_detonate():
			cb.detonation_pending = true
			if not chain_queue.has(bi_c):
				chain_queue.append(bi_c)
	# Clear exposed field items and deployed ground traps hit by water stream.
	_clear_item_at_cell(col, row)
	if delay_ticks == 0:
		_destroy_traps_at_cell(col, row, true)
	# Damage any active PvE monsters caught in the water stream (boss blasts spare the boss itself).
	if monster_component.enabled:
		var mon_kills: int = monster_component.apply_blast_at_cell(col, row, 1, from_boss)
		for dm: GONpcObject in monster_component.last_damaged_monsters:
			if dm != null and dm.hp > 0 and dm.is_boss:
				ctx.emit_ui_sound("Wave/Npc_Oct_MonsterDamage")
				if dm.anger_hp > 0 and dm.hp < dm.anger_hp and (dm.hp + 1) >= dm.anger_hp:
					ctx.emit_ui_sound("Wave/Npc_Oct_MonsterAnger")
			elif dm != null and dm.hp <= 0 and dm.is_boss and dm.state == GONpcObject.BOSS_STATE_LOCK_IN:
				ctx.emit_sound(77) # Wave/Cha_LockedIn (fallback until boss-specific lock SFX is confirmed)
				if use_mock_boss_server and mock_boss_server != null:
					mock_boss_server.register_boss_locked(self, dm, TRAP_DURATION_TICKS)
		if mon_kills > 0:
			_on_monster_kills(col, row, mon_kills, monster_component.last_killed_monsters.duplicate())
	var blast_pt: GOTilePassable = passable_tiles.get(Vector2i(col, row), null) as GOTilePassable
	if blast_pt != null:
		if delay_ticks == 0 and not blast_pt.blast_gate:
			_destroy_passable_if_breakable(col, row)
		else:
			blast_pt.set_pass_state(1 if (dir == GOBomberBase.DIR_UP or dir == GOBomberBase.DIR_DOWN) else 2, false)
	_trigger_lucci_tiles_adjacent_to(col, row)


func _step_blasts() -> void:
	var remaining: Array[Dictionary] = []
	for bl: Dictionary in blasts:
		var dly: int = int(bl.get("delay_ticks", 0))
		if dly > 0:
			dly -= 1
			bl["delay_ticks"] = dly
			if dly == 0:
				_destroy_traps_at_cell(int(bl["col"]), int(bl["row"]), true)
				_destroy_passable_if_breakable(int(bl["col"]), int(bl["row"]))
			remaining.append(bl)
			continue
		var t: int = int(bl["remaining_ticks"]) - 1
		if t > 0:
			bl["remaining_ticks"] = t
			_destroy_traps_at_cell(int(bl["col"]), int(bl["row"]), true)
			remaining.append(bl)
	blasts = remaining

	var next_flames: Array[GOFlame] = []
	for fl: GOFlame in flames:
		if fl.step_flame():
			next_flames.append(fl)
	flames = next_flames
	_check_flames_against_bombers()
	_check_flames_against_monsters()


func _check_flames_against_monsters() -> void:
	if not monster_component.enabled:
		return
	var active_cells: Dictionary = {}
	for bl: Dictionary in blasts:
		if int(bl.get("delay_ticks", 0)) <= 0:
			var cell := Vector2i(int(bl["col"]), int(bl["row"]))
			active_cells[cell] = bool(active_cells.get(cell, true)) and bool(bl.get("from_boss", false))
	if active_cells.is_empty():
		return
	for cell_v: Variant in active_cells.keys():
		var c: Vector2i = cell_v as Vector2i
		var mon_kills: int = monster_component.apply_blast_at_cell(c.x, c.y, 1, bool(active_cells[cell_v]))
		for dm: GONpcObject in monster_component.last_damaged_monsters:
			if dm != null and dm.hp > 0 and dm.is_boss:
				ctx.emit_ui_sound("Wave/Npc_Oct_MonsterDamage")
				if dm.anger_hp > 0 and dm.hp < dm.anger_hp and (dm.hp + 1) >= dm.anger_hp:
					ctx.emit_ui_sound("Wave/Npc_Oct_MonsterAnger")
			elif dm != null and dm.hp <= 0 and dm.is_boss and dm.state == GONpcObject.BOSS_STATE_LOCK_IN:
				ctx.emit_sound(77) # Wave/Cha_LockedIn (fallback until boss-specific lock SFX is confirmed)
				if use_mock_boss_server and mock_boss_server != null:
					mock_boss_server.register_boss_locked(self, dm, TRAP_DURATION_TICKS)
		if mon_kills > 0:
			_on_monster_kills(c.x, c.y, mon_kills, monster_component.last_killed_monsters.duplicate())


func _on_monster_kills(col: int, row: int, mon_kills: int, killed_mons: Array = []) -> void:
	var pslot: GameSessionSlot = game_context.get_slot(0)
	if pslot != null:
		for _mk in range(mon_kills):
			pslot.record_kill()
	if killed_mons.is_empty():
		var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
		_spawn_simple_fx(anchor.x, anchor.y, "Monster/SM00_Die", 18)
		ctx.emit_ui_sound("Wave/Npc_Oct_NpcDie")
	else:
		for km_v: Variant in killed_mons:
			var km: GONpcObject = km_v as GONpcObject
			if km == null:
				continue
			if km.is_boss:
				ctx.emit_ui_sound("Wave/Npc_Oct_MonsterDie")
				var boss_fx := GOMovingLucciEffect.new()
				boss_fx.launch(km.pos_x + 40, km.pos_y, km.pos_x + 40, maxi(km.pos_y - 67, 24), 0, GOMovingLucciEffect.SINGLE_COIN_DURATION_TICKS, GOMovingLucciEffect.COIN_TIER_GOLD, 7)
				moving_lucci_effects.append(boss_fx)
			else:
				var kc: Vector2i = km.get_grid_cell()
				var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(kc.x, kc.y)
				_spawn_simple_fx(anchor.x, anchor.y, "Monster/SM00_Die", 18)
				ctx.emit_ui_sound("Wave/Npc_Oct_NpcDie")
			if km.die_reward_lucci > 0:
				var kc: Vector2i = km.get_grid_cell()
				var pop_fx := GOMovingLucciEffect.new()
				pop_fx.launch(km.pos_x, km.pos_y, km.pos_x, maxi(km.pos_y - 67, 24), 0, GOMovingLucciEffect.SINGLE_COIN_DURATION_TICKS, GOMovingLucciEffect.COIN_TIER_SILVER, 1)
				moving_lucci_effects.append(pop_fx)
				var has_item: bool = false
				for fi: Dictionary in field_items:
					if int(fi.get("col", -1)) == kc.x and int(fi.get("row", -1)) == kc.y:
						has_item = true
						break
				if not has_item:
					var coin_code: int = AssetEnums.EItemCode.ITEM_COIN_SILVER
					var coin_tpl: String = "Item/Lucci"
					field_items.append({
						"col": kc.x,
						"row": kc.y,
						"item_code": coin_code,
						"name": coin_tpl,
						"obj": _create_field_item_obj(kc.x, kc.y, coin_code, coin_tpl),
					})
	if ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_RPG and not entrance_tiles.is_empty() and monster_component.get_alive_monster_count() == 0:
		activate_all_entrances()


# @c_ref: CPlayMap::sub_72BD92 -> CMapScriptStageClear::sub_7546A5/sub_7546DF -> CStageClearComponent::sub_756F14 / CMonSeason2Component::sub_7DB4ED
func load_stage_clear_script_xml(
	xml_text: String,
	mon_level: int = 0,
	difficulty: int = -1,
	assets_root: String = "",
	file_reader: Callable = Callable()
) -> MapScriptStageClear:
	var eff_diff: int = difficulty if difficulty >= 0 else maxi(ctx.pve_difficulty, 0)
	var sc_script := MapScriptStageClear.new()
	if file_reader.is_valid():
		sc_script.parser.file_reader = file_reader
	sc_script.load_from_xml(xml_text, game_context, mon_level, eff_diff, assets_root, sim_tick_index)
	if not sc_script.bgm_name.is_empty():
		ctx.request_stage_bgm(sc_script.bgm_name)
	stage_play_map.map_scripts.clear()
	stage_play_map.map_scripts.append(sc_script)
	if monster_component == mon_s2_component or GameStage.is_mon_season2_theme(match_map_theme_id):
		mon_s2_component.bind_map_script_and_boss_hp(stage_play_map, game_context)
		monster_component = mon_s2_component
	else:
		stage_clear_component.bind_map_script_stage_clear(sc_script)
		monster_component = stage_clear_component
	return sc_script


func spawn_monster_encounter(mon: GONpcObject, col: int, row: int) -> void:
	if mon == null:
		return
	if mon.template_name.is_empty():
		var resolved_tpl: String = _resolve_monster_template_name(mon)
		if not resolved_tpl.is_empty():
			mon.bind_template(resolved_tpl, -1, [])
	monster_component.enabled = true
	mon.spawn_at_cell(col, row)
	monster_component.spawn_monster(mon)


static func _resolve_monster_template_name(mon: GONpcObject) -> String:
	if mon is GONpcMonSeason2SandKing:
		return "Monster2nd/BossMon_SandKing"
	if mon is GONpcGolemMon:
		# TODO_VERIFY: MISSING_ASSET — no C literal in ca_part1/2.c; bind via StageClearScript XML image attr instead.
		return ""
	if mon is GONpcBlueMon:
		return "Game/BlueMon" # Drive fx/ObjectTable (monster_boss_audit_matrix.jsonl:39)
	if mon is GONpcAttackMon:
		return "Game/BigMonster" # @c_ref: ca_part1.c:702171 (aGameBigmonster); Drive ObjectTable verified
	if mon is GONpcMonSeason2BasicMon:
		return "Game/BounceMon" # Drive fx/ObjectTable (monster_boss_audit_matrix.jsonl:40)
	# TODO_VERIFY: MISSING_ASSET — no C literal for fallback "Game/AquaMon00"; require explicit XML image attr.
	return ""


# @c_ref: ca_part1.c:sub_6E21DB (L595740-595743) — delegates to GameContext's standalone CollidingObjectMan
func get_colliding_object_man() -> CollidingObjectMan:
	return game_context.get_colliding_object_man() if game_context != null else null


func _spawn_boss_blast_arm(start_cell: Vector2i, dir: int, length: int, include_start: bool, chain_queue: Array[int]) -> void:
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[dir]
	var first_step: int = 0 if include_start else 1
	var last_step: int = (length - 1) if include_start else length
	for step: int in range(first_step, last_step + 1):
		var tc: int = start_cell.x + delta.x * step
		var tr: int = start_cell.y + delta.y * step
		if not tile_grid.is_in_bounds(tc, tr) or tile_grid.is_static_blocked(tc, tr):
			break
		if tile_grid.is_box_blocked(tc, tr):
			_hit_box_at_cell(tc, tr)
			break
		_spawn_blast_cell(tc, tr, dir, step == last_step, false, chain_queue, false, 0, -1, 0, -1, -1, length, 0, true)


func _step_monsters() -> void:
	if not monster_component.enabled or monster_stop_ticks > 0:
		return
	var bomb_cells: Dictionary = {}
	for bomb: GOBomb in bombs:
		if bomb.is_valid:
			bomb_cells[bomb.get_current_grid_cell()] = true
	var events: Array[Dictionary] = monster_component.step_all(tile_grid, bombers, bomb_cells, passable_tiles, sim_tick_index)
	# Allow living players to pop a locked-in boss bubble on contact (BM00_Locking -> BM00_Die).
	for m_lock: GONpcObject in monster_component.monsters:
		if m_lock == null or not m_lock.is_valid or not m_lock.is_boss or m_lock.state != GONpcObject.BOSS_STATE_LOCK_IN:
			continue
		var lock_rect: Rect2i = m_lock.get_collision_rect()
		for b_pop: GOBomber in bombers:
			if b_pop != null and not b_pop.is_dead and not b_pop.is_trapped:
				var br: Rect2i = Rect2i(b_pop.pos_x, b_pop.pos_y - 39, 40, 40)
				if lock_rect.intersects(br):
					if use_mock_boss_server and mock_boss_server != null:
						mock_boss_server.request_pop_locked_boss(self, m_lock, "touch")
					break
	# Drain Boss/NPC XML <Action name="attack"> events emitted by ScriptObject.
	# @c_ref: CMapActionAttack::sub_76D342 -> opcode 126 (0x7E) via sub_70330E (type=1 directiondest) / sub_70344F (type=2 rectangle).
	# Box break/block behavior is emulated in MockBossServer [TỰ ĐỊNH NGHĨA].
	for m: GONpcObject in monster_component.monsters:
		if m == null or not m.is_valid or m.hp <= 0 or m.script_obj == null or m.script_obj.pending_attacks.is_empty():
			continue
		var atk_list: Array[Dictionary] = m.script_obj.pending_attacks.duplicate()
		m.script_obj.pending_attacks.clear()
		for atk: Dictionary in atk_list:
			var atk_func: String = str(atk.get("func", "rectangle"))
			var ac: Vector2i = atk.get("cell", m.get_grid_cell()) as Vector2i
			var adir: int = clampi(int(atk.get("dir", m.get_facing_dir())), 0, 3)
			var apower: int = maxi(int(atk.get("power", 1)), 0)
			ctx.emit_ui_sound("Wave/Npc_Oct_MonsterAttack")
			if m.has_method("on_script_anim_event"):
				m.call("on_script_anim_event", 16, 1) # Attack (dir + 15); matches WaitOnly in sub_772D0D & video WWe5SvG6-gI
			var dummy_chain: Array[int] = []
			if atk_func == "directiondest":
				var start_cell: Vector2i = atk.get("pos", ac) as Vector2i
				var max_len: int = clampi(apower, 1, maxi(tile_grid.cols, tile_grid.rows))
				if use_mock_boss_server and mock_boss_server != null:
					mock_boss_server.dispatched_packets.append({
						"opcode": 126,
						"npc_id": m.npc_id,
						"type": 1,
						"power": apower,
						"damage": m.damage,
						"dir": adir,
						"pos": start_cell,
					})
				_spawn_boss_blast_arm(start_cell, adir, max_len, true, dummy_chain)
			elif atk_func == "direction" or atk_func == "autokick":
				var kicked_any: bool = false
				if atk_func == "autokick":
					var kdelta: Vector2i = GOBomb.BOMB_DIR_DELTAS[adir]
					for kstep: int in range(1, maxi(apower, 1) + 1):
						var kc: int = ac.x + kdelta.x * kstep
						var kr: int = ac.y + kdelta.y * kstep
						if not tile_grid.is_in_bounds(kc, kr):
							break
						var bidx: int = find_bomb_at_cell(kc, kr)
						if bidx >= 0 and bidx < bombs.size() and bombs[bidx].is_valid:
							bombs[bidx].start_kick_slide(adir)
							if bidx < bomb_fuses.size():
								bomb_fuses[bidx] = _get_default_bomb_fuse(bombs[bidx])
							kicked_any = true
							break
				if not kicked_any:
					if atk_func == "autokick":
						# [TỰ ĐỊNH NGHĨA]: no existing bomb in line -> boss spawns a real bomb and kicks it along adir.
						var kdelta2: Vector2i = GOBomb.BOMB_DIR_DELTAS[adir]
						var spawn_cell: Vector2i = ac + kdelta2
						if not tile_grid.is_in_bounds(spawn_cell.x, spawn_cell.y) or tile_grid.is_static_blocked(spawn_cell.x, spawn_cell.y):
							spawn_cell = ac
						if tile_grid.is_in_bounds(spawn_cell.x, spawn_cell.y) and find_bomb_at_cell(spawn_cell.x, spawn_cell.y) < 0:
							var boss_bomb: GOBomb = GOBomb.new()
							boss_bomb.set_stage(game_stage)
							boss_bomb.set_cell_callbacks(Callable(self, "_is_cell_blocked_for_sliding_bomb"))
							boss_bomb.spawn_init({
								"owner_slot": -1,
								"power": maxi(apower, 1),
								"col": spawn_cell.x,
								"row": spawn_cell.y,
								"bomb_type": 0,
							}, tile_grid, ctx.bomb_deco_man)
							boss_bomb.sync_last_update_pos()
							boss_bomb.start_kick_slide(adir)
							bombs.append(boss_bomb)
							bomb_fuses.append(DEFAULT_FUSE_TICKS)
					else:
						var blen: int = clampi(apower, 1, maxi(tile_grid.cols, tile_grid.rows))
						_spawn_boss_blast_arm(ac, adir, blen, false, dummy_chain)
			else:
				var adist: int = clampi(int(atk.get("dist", 3)), 1, maxi(tile_grid.cols, tile_grid.rows))
				if use_mock_boss_server and mock_boss_server != null:
					mock_boss_server.dispatched_packets.append({
						"opcode": 126,
						"npc_id": m.npc_id,
						"type": 2,
						"damage": m.damage,
						"dist": adist,
						"pos": ac,
					})
				# Verified visually on WWe5SvG6-gI @ 02:34.342 & 02:40.85:
				# func="rectangle" blasts ONLY the hollow outer border of [cx-dist..cx+dist] x [cy-dist..cy+dist] instantaneously (delay_ticks = 0).
				for tr: int in range(ac.y - adist, ac.y + adist + 1):
					for tc: int in range(ac.x - adist, ac.x + adist + 1):
						if tc != ac.x - adist and tc != ac.x + adist and tr != ac.y - adist and tr != ac.y + adist:
							continue
						if not tile_grid.is_in_bounds(tc, tr) or tile_grid.is_static_blocked(tc, tr):
							continue
						if tile_grid.is_box_blocked(tc, tr):
							_hit_box_at_cell(tc, tr)
							continue
						var bdir: int = 3
						var bdx: int = tc - ac.x
						var bdy: int = tr - ac.y
						if absi(bdx) >= absi(bdy):
							bdir = 2 if bdx >= 0 else 0
						else:
							bdir = 3 if bdy >= 0 else 1
						_spawn_blast_cell(tc, tr, bdir, false, true, dummy_chain, false, 0, -1, 0, -1, -1, adist, 0, true)
	for ev: Dictionary in events:
		var kind: String = str(ev.get("kind", ""))
		if kind == "bomber_collide_npc" or kind == "attack_mon_hit":
			# @c_ref: CBasicMonCollider::sub_73FA78 -> CGOBomber::sub_5AF0BD -> sub_71538D(slot, 1) (instant die + item drop)
			var slot: int = int(ev.get("slot", -1))
			if slot >= 0 and slot < bombers.size():
				var b: GOBomber = bombers[slot]
				if b != null and not b.is_dead and b.invuln_timer <= 0 and int(b.buff_timers.get("shield", 0)) <= 0:
					_kill_bomber(slot)
		elif kind == "ice_mon_special":
			# @c_ref: CIceMonCollider::sub_73FBAC (states 20..21)
			var islot: int = int(ev.get("slot", -1))
			if islot >= 0 and islot < bombers.size():
				var ib: GOBomber = bombers[islot]
				if ib != null and not ib.is_dead and not ib.is_trapped:
					ib.trap_bubble_state = 0
					bomber_stats[islot]["trap_timer"] = TRAP_DURATION_TICKS
					ib.action_state_ticks = 0
					ib.idle_ticks = 0
					ib.custom_state_name = ""
					ib.is_ice_sliding = false
					ib.jump_duration = 0
					ib.jump_timer = 0
					ib.set_state_and_reset(GOBomber.STATE_LOCKED_IN)
					var ice_bub: GOBubble = GOIceBubble.new(islot, TRAP_DURATION_TICKS)
					ice_bub.attach_to_bomber(ib, TRAP_DURATION_TICKS)
					bubbles[islot] = ice_bub
					ctx.emit_sound(77)
		elif kind == "npc_frozen":
			ctx.emit_sound(int(ev.get("sfx_id", GONpcBasicMon.SFX_FREEZE)))
		elif kind == "npc_missile_hit":
			var mslot: int = int(ev.get("slot", -1))
			if mslot >= 0 and mslot < bombers.size() and not bombers[mslot].is_trapped:
				_kill_bomber(mslot)
		elif kind == "boss_bubble_popped":
			var popped_mon: GONpcObject = ev.get("monster", null) as GONpcObject
			if popped_mon != null:
				var pc: Vector2i = popped_mon.get_grid_cell()
				_on_monster_kills(pc.x, pc.y, 1, [popped_mon])
	if ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_RPG and not entrance_tiles.is_empty() and not monster_component.monsters.is_empty() and monster_component.get_alive_monster_count() == 0:
		activate_all_entrances()
	mon_s2_component.step_banners()


func _on_boss_bubble_popped(boss: GONpcObject) -> void:
	if boss == null:
		return
	monster_component.defeated_count += 1
	var lc: Vector2i = boss.get_grid_cell()
	_on_monster_kills(lc.x, lc.y, 1, [boss])


func _step_battle_effects() -> void:
	var to_remove: Array[int] = []
	for slot_key in bubbles.keys():
		var slot: int = int(slot_key)
		var bub: GOBubble = bubbles[slot] as GOBubble
		var b: GOBomber = bombers[slot] if slot >= 0 and slot < bombers.size() else null
		if bub == null or b == null:
			to_remove.append(slot)
		elif bub.state == 1 or bub.state == 2:
			if bub.state == 2 and b.is_dead and not b.is_valid:
				bub.set_valid(false)
			else:
				bub.step_bubble(b)
			if not bub.is_valid:
				to_remove.append(slot)
		elif not b.is_trapped or b.is_dead:
			to_remove.append(slot)
		else:
			bub.step_bubble(b)
			if not bub.is_valid:
				to_remove.append(slot)
	for s: int in to_remove:
		bubbles.erase(s)

	var next_fx: Array[GOSimpleShowEffect] = []
	for fx: GOSimpleShowEffect in active_effects:
		if fx.step_effect():
			next_fx.append(fx)
	active_effects = next_fx

	var next_bex: Array[GOBombExplosionEffect] = []
	for bex: GOBombExplosionEffect in bomb_explosion_effects:
		if bex != null and bex.is_valid:
			bex.step_anim()
			if bex.is_valid:
				next_bex.append(bex)
	bomb_explosion_effects = next_bex

	for item_obj: GOItem in field_item_objs:
		if item_obj != null and item_obj.is_valid:
			item_obj.step_anim()

	var next_lucci_fx: Array[GOMovingLucciEffect] = []
	for mlfx: GOMovingLucciEffect in moving_lucci_effects:
		if mlfx != null and mlfx.step_effect():
			next_lucci_fx.append(mlfx)
	moving_lucci_effects = next_lucci_fx

	var next_item_fx: Array[GOItemEffect] = []
	for ie: GOItemEffect in item_effects:
		if ie != null and ie.is_valid:
			ie.step_anim()
			if ie.is_valid:
				next_item_fx.append(ie)
	item_effects = next_item_fx

	var next_kicked_fx: Array[GOKickedObjectEffect] = []
	for kfx: GOKickedObjectEffect in kicked_object_effects:
		if kfx != null and kfx.step_effect():
			next_kicked_fx.append(kfx)
	kicked_object_effects = next_kicked_fx


func _spawn_simple_fx(x: int, y: int, fx_name: String, ttl: int = 16, fx_state: int = 0) -> void:
	var fx: GOSimpleShowEffect = GOSimpleShowEffect.new(fx_name)
	fx.play_at(x, y, fx_name, ttl, fx_state)
	active_effects.append(fx)


# @orig_method: 0x006EC9E0 CGameObjectMan::CheckFlameOverlap
func _collect_active_flame_cells() -> Dictionary:
	var active_cells: Dictionary = {}
	for fl: GOFlame in flames:
		if fl == null or not fl.is_valid:
			continue
		var layer: Dictionary = fl.get_active_layer()
		var st: int = int(layer.get("state", -1))
		var fr: int = int(layer.get("frame", -1))
		var max_fr: int = int(layer.get("max_frame", -1))
		if (st != -1 or fr != -1) and (fr >= 2 or fr <= max_fr - 2):
			active_cells[Vector2i(fl.grid_col, fl.grid_row)] = true
	return active_cells


# @orig_method: 0x006EC9E0 CGameObjectMan::CheckFlameOverlap
func _is_flame_hitbox_hit(flame_hb: Rect2i, overlap_pct: int, active_cells: Dictionary) -> bool:
	if flame_hb.size.x <= 0 or flame_hb.size.y <= 0 or active_cells.is_empty():
		return false
	var min_c: int = int(floor(float(flame_hb.position.x) / float(TileGrid.TILE_SIZE)))
	var max_c: int = int(floor(float(flame_hb.position.x + flame_hb.size.x - 1) / float(TileGrid.TILE_SIZE)))
	var min_r: int = int(floor(float(flame_hb.position.y) / float(TileGrid.TILE_SIZE)))
	var max_r: int = int(floor(float(flame_hb.position.y + flame_hb.size.y - 1) / float(TileGrid.TILE_SIZE)))
	var total_area: int = 0
	for r in range(min_r, max_r + 1):
		for c in range(min_c, max_c + 1):
			if not active_cells.has(Vector2i(c, r)):
				continue
			var tile_rect := Rect2i(c * TileGrid.TILE_SIZE, r * TileGrid.TILE_SIZE, TileGrid.TILE_SIZE, TileGrid.TILE_SIZE)
			var inter: Rect2i = flame_hb.intersection(tile_rect)
			if inter.size.x > 0 and inter.size.y > 0:
				total_area += inter.size.x * inter.size.y
	var req_area: int = int((overlap_pct * flame_hb.size.x * flame_hb.size.y) / 100)
	return total_area >= req_area


# @orig_method: 0x00702AA6 CGameStage::CheckBomberFlameHit
func _check_flames_against_bombers(extra_cells: Dictionary = {}) -> void:
	var active_cells: Dictionary = _collect_active_flame_cells()
	for cell_key in extra_cells.keys():
		active_cells[cell_key] = true
	if active_cells.is_empty():
		return
	for i in range(bombers.size()):
		var b: GOBomber = bombers[i]
		if not b.can_be_hit_by_flame():
			continue
		if _is_flame_hitbox_hit(b.get_flame_hitbox(), b.get_flame_overlap_percent(), active_cells):
			# Auto-Shield (Group 53/54) automatically triggers from belt to negate water blast.
			if i < item_belts.size():
				var as_slot: int = item_belts[i].find_auto_shield_slot()
				if as_slot >= 0:
					var as_entry: Dictionary = item_belts[i].get_slot(as_slot)
					var dur_ticks: int = maxi(int(int(as_entry.get("p3", 2000)) / 30), 1)
					var flash_ticks: int = maxi(int(int(as_entry.get("p4", 1000)) / 30), 0)
					item_belts[i].consume_slot(as_slot, 1)
					_sync_belt_to_bomber(i)
					b.buff_timers["shield"] = dur_ticks
					b.shield_flash_ticks = flash_ticks
					b.invuln_timer = maxi(b.invuln_timer, 30)
					_spawn_simple_fx(b.pos_x, b.pos_y, "Item/ShieldFlash", 18)
					ctx.emit_sound(133) # Wave/Itm_ShieldFlash
					continue
			# Mounted rideable ship absorbs 1 blast and dismounts bomber safely.
			if b.is_mounted_ship:
				# sub_5AF1D0 (0x5af23f..0x5af272) -> sub_702944: 50% chance to drop Item/Shark (items[49]) on Shark hit.
				if b.ship != null and b.ship.ship_id == AssetEnums.EShipId.SHIP_SHARK and _next_rand(100) < 50:
					var scell: Vector2i = b.get_grid_cell()
					if tile_grid.is_in_bounds(scell.x, scell.y):
						var s_item: GOItem = _create_field_item_obj(scell.x, scell.y, AssetEnums.EItemCode.ITEM_SHARK, "Item/Shark")
						field_items.append({"col": scell.x, "row": scell.y, "item_code": AssetEnums.EItemCode.ITEM_SHARK, "name": s_item.template_name, "obj": s_item})
				dismount_ship(i)
				continue
			if iam_boss_component.enabled and i == iam_boss_component.boss_slot:
				b.invuln_timer = 20
				var boss_dead: bool = iam_boss_component.damage_boss(1)
				if not boss_dead:
					_spawn_simple_fx(b.pos_x, b.pos_y, "IamBoss/B01-Effect-Transform", 18)
				if boss_dead:
					_kill_bomber(i)
				continue
			if snowball_component.enabled and (b is GOSnowBallBomber or b is GOSnowBearBomber):
				var dmg_team: int = GameplayEnums.ETeamColor.TEAM_BLUE if b.team_color == GameplayEnums.ETeamColor.TEAM_RED else GameplayEnums.ETeamColor.TEAM_RED
				var snow_dead: bool = true
				if b is GOSnowBearBomber:
					snow_dead = (b as GOSnowBearBomber).apply_bear_damage(75)
				elif b is GOSnowBallBomber:
					snow_dead = (b as GOSnowBallBomber).on_snowball_hit(50)
				var sb_res: int = snowball_component.record_hit(dmg_team, b.pos_x, b.pos_y, 1)
				if sb_res >= 0:
					_finish_special_mode_match(sb_res, "snowball_target")
				if not snow_dead:
					b.invuln_timer = 18
					continue
			_trap_bomber_in_bubble(i)
	for cb: GOCloneBomber in clone_bombers:
		if cb != null and cb.is_valid:
			if _is_flame_hitbox_hit(cb.get_flame_hitbox(), cb.get_flame_overlap_percent(), active_cells):
				cb.set_valid(false)
				_spawn_simple_fx(cb.pos_x, cb.pos_y, "Effect/SnowDust", 14, 0)


func _apply_blast_to_bombers(col: int, row: int) -> void:
	# sub_702AA6 + sub_6EC9E0 (ca_part1.c:624928, 606471):
	# Sum 40x40 flame tile overlap against bomber's 32x15 feet hitbox (sub_594B2D) >= 66% (316 px^2).
	_check_flames_against_bombers({Vector2i(col, row): true})


func _trap_bomber_in_bubble(slot: int) -> void:
	if slot < 0 or slot >= bombers.size():
		return
	var b: GOBomber = bombers[slot]
	if b.is_dead or b.is_trapped:
		return
	var st: Dictionary = bomber_stats[slot]
	var trap_dur: int = TRAP_DURATION_TICKS
	if bool(st.get("trap_oxygen_bonus", false)):
		trap_dur += 60
	b.trap_bubble_state = 0
	st["trap_timer"] = trap_dur
	b.action_state_ticks = 0
	b.idle_ticks = 0
	b.custom_state_name = ""
	b.is_ice_sliding = false
	b.jump_duration = 0
	b.jump_timer = 0
	b.set_state_and_reset(GOBomber.STATE_LOCKED_IN) # 25 = Locked In
	var bub: GOBubble = GOBubble.new(slot, trap_dur)
	bub.attach_to_bomber(b, trap_dur)
	bubbles[slot] = bub
	if slot < item_belts.size() and item_belts[slot] != null:
		item_belts[slot].suggest_needle_or_oxygen() # @c_ref: 0x0059E53F / 0x0059B51B
	game_context.push_event(_make_match_event("player_trapped", -1, slot, {}, sim_tick_index))
	ctx.emit_sound(77) # Wave/Cha_LockedIn


func _escape_bubble_for_bomber(slot: int, sfx_id: int = 128) -> void:
	if slot < 0 or slot >= bombers.size():
		return
	var b: GOBomber = bombers[slot]
	b.trap_bubble_state = -1
	bomber_stats[slot]["trap_timer"] = 0
	b.invuln_timer = 20
	b.move_dir = GOBomberBase.DIR_DOWN # C sub_5A0F75 case 26: forces facing Down -> StopDown -> Blink
	b.play_action_state(GOBomber.STATE_RELEASE, 16) # 26 = Release
	if bubbles.has(slot):
		(bubbles[slot] as GOBubble).begin_rescue_anim(b.pos_x, b.pos_y)
	ctx.emit_sound(sfx_id) # Wave/Cha_Release (128) or SJNeedle (137..144)


func _check_trap_overlaps() -> void:
	for i in range(bombers.size()):
		var a: GOBomber = bombers[i]
		if a.is_dead or not a.is_normal_alive():
			continue
		for j in range(bombers.size()):
			if i == j:
				continue
			var other: GOBomber = bombers[j]
			var res: int = a.check_trap_overlap(other)
			if res == 1:
				bomber_stats[j]["trap_timer"] = 0
				other.invuln_timer = 20
				other.move_dir = GOBomberBase.DIR_DOWN # C sub_5A0F75 case 26: forces facing Down -> StopDown -> Blink
				other.play_action_state(GOBomber.STATE_RELEASE, 16) # 26 = Release
				if bubbles.has(j):
					(bubbles[j] as GOBubble).begin_rescue_anim(other.pos_x, other.pos_y)
				var saver_slot: GameSessionSlot = game_context.get_slot(i)
				if saver_slot != null:
					saver_slot.record_rescue()
				game_context.push_event(_make_match_event("player_rescued", i, j, {}, sim_tick_index))
				ctx.emit_sound(128) # Wave/Cha_Release
			elif res == 2:
				other.action_state_ticks = 0
				other.set_state_and_reset(GOBomber.STATE_DIE) # 01 = Die
				other.do_not_repeat_flag = 1
				bomber_stats[j]["dead_ticks"] = 0
				if bubbles.has(j):
					(bubbles[j] as GOBubble).begin_pop_anim(other.pos_x, other.pos_y)
				var killer_slot: GameSessionSlot = game_context.get_slot(i)
				if killer_slot != null:
					killer_slot.record_kill()
				var victim_slot: GameSessionSlot = game_context.get_slot(j)
				if victim_slot != null:
					victim_slot.record_death()
				if hedgehog_component.enabled:
					hedgehog_component.record_pop(a.team_color)
				if confused_fight_component.enabled:
					confused_fight_component.add_points(i, 10, other.pos_x, other.pos_y)
				game_wnd.on_kill(i, killer_slot.kills if killer_slot != null else 1)
				game_context.push_event(_make_match_event("player_killed", i, j, {}, sim_tick_index))
				ctx.emit_sound(42) # Wave/Cha_Die
		a.emitted_events.clear()


func _kill_bomber(slot: int) -> void:
	var b: GOBomber = bombers[slot]
	b.trap_bubble_state = -1
	b.is_trapped = false
	b.is_popped = true
	b.is_dead = true
	b.action_state_ticks = 0
	b.set_state_and_reset(GOBomber.STATE_DIE) # 01 = Die
	b.do_not_repeat_flag = 1
	bomber_stats[slot]["dead_ticks"] = 0
	if bubbles.has(slot):
		(bubbles[slot] as GOBubble).begin_pop_anim(b.pos_x, b.pos_y)
	var victim_slot: GameSessionSlot = game_context.get_slot(slot)
	if victim_slot != null:
		victim_slot.record_death()
	if ai_battle_component != null:
		ai_battle_component.on_bomber_killed(slot)
	game_context.push_event(_make_match_event("player_killed", -1, slot, {}, sim_tick_index))
	ctx.emit_sound(42) # Wave/Cha_Die


# @c_ref: sub_89F9E0 (ca_part2.c:70472) — only SItem/* (plus multi-state Item/Lucci coins) use animated ObjectTable playback.
static func _is_animated_field_item_template(tpl_name: String) -> bool:
	return GOItem.is_animated_item_template_name(tpl_name) or tpl_name == "Item/Lucci"


func _create_field_item_obj(col: int, row: int, item_code: int, raw_name: String) -> GOItem:
	var item_obj: GOItem = GOItem.new()
	item_obj.set_map_grid(tile_grid)
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	item_obj.init_item(game_stage, field_item_objs.size(), item_code, 0, -1, -1, -1, anchor.x, anchor.y)
	item_obj.sync_last_update_pos()
	var tpl_name: String = _resolve_item_template_name(item_code, raw_name)
	item_obj.template_name = tpl_name
	item_obj.is_animated_template = _is_animated_field_item_template(tpl_name)
	item_obj.bind_icon(1 if item_obj.is_animated_template else GOItem.OUTLINE_FRAME_COUNT)
	item_obj.default_idle_state = _resolve_coin_idle_state(item_code)
	item_obj.set_state_and_reset(item_obj.default_idle_state)
	item_obj.set_draw_z_bias(15)
	field_item_objs.append(item_obj)
	return item_obj


func _create_field_item_obj_arc(col: int, row: int, item_code: int, raw_name: String, src_x: int, src_y: int) -> GOItem:
	var item_obj: GOItem = GOItem.new()
	item_obj.set_map_grid(tile_grid)
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	item_obj.init_item(game_stage, field_item_objs.size(), item_code, 0, src_x, src_y, -1, anchor.x, anchor.y)
	item_obj.sync_last_update_pos()
	var tpl_name: String = _resolve_item_template_name(item_code, raw_name)
	item_obj.template_name = tpl_name
	item_obj.is_animated_template = _is_animated_field_item_template(tpl_name)
	item_obj.bind_icon(1 if item_obj.is_animated_template else GOItem.OUTLINE_FRAME_COUNT)
	item_obj.default_idle_state = _resolve_coin_idle_state(item_code)
	# Keep state == -1 so GOItem.step_anim() animates the 15-tick parabolic scatter arc before landing at default_idle_state.
	item_obj.set_draw_z_bias(25)
	field_item_objs.append(item_obj)
	return item_obj


static func _resolve_coin_idle_state(item_code: int) -> int:
	match item_code:
		AssetEnums.EItemCode.ITEM_COIN_SILVER, AssetEnums.EItemCode.ITEM_COIN_SILVER_TreasureSilver:
			return 1
		AssetEnums.EItemCode.ITEM_COIN_GOLD, AssetEnums.EItemCode.ITEM_COIN_GOLD_TreasureGold:
			return 2
		_:
			return 0


static func _resolve_item_template_name(item_code: int, raw_name: String) -> String:
	match item_code:
		AssetEnums.EItemCode.ITEM_COIN_BRONZE, AssetEnums.EItemCode.ITEM_COIN_BRONZE_TreasureBronze, AssetEnums.EItemCode.ITEM_COIN_SILVER, AssetEnums.EItemCode.ITEM_COIN_SILVER_TreasureSilver, AssetEnums.EItemCode.ITEM_COIN_GOLD, AssetEnums.EItemCode.ITEM_COIN_GOLD_TreasureGold:
			return "Item/Lucci"
		AssetEnums.EItemCode.ITEM_COIN_POCKET_BRONZE, AssetEnums.EItemCode.ITEM_COIN_POCKET_BRONZE_TreasurePocketBronze:
			return "Item/CoinPocketBronze"
		AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER, AssetEnums.EItemCode.ITEM_COIN_POCKET_SILVER_TreasurePocketSilver:
			return "Item/CoinPocketSilver"
		AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD, AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_TreasurePocketGold:
			return "Item/CoinPocketGold"
		AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_EX:
			return "Item/CoinPocketGoldEx"
		AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_XMAS:
			return "Item/CoinPocketGoldXmas"
		AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_SPECIAL, AssetEnums.EItemCode.ITEM_COIN_POCKET_GOLD_SPECIAL_LucciPocketSpecial:
			return "Item/CoinPocketGoldSpecial"
		AssetEnums.EItemCode.ITEM_COIN_POCKET_RANDOM:
			return "Item/CoinPocketRandom"
		AssetEnums.EItemCode.ITEM_COIN_SNOW_RANDOM:
			return "Item/CoinSnowRandom"
		AssetEnums.EItemCode.ITEM_CAPOINT_POCKET:
			return "Item/CApointPocket"
	var attr_tpl: String = ActiveItemMan.get_item_pickup_template(item_code)
	if not attr_tpl.is_empty():
		return attr_tpl
	var clean: String = raw_name.strip_edges()
	if not clean.is_empty():
		var lower: String = clean.to_lower()
		if lower.begins_with("lucci"):
			return "Item/Lucci"
		if clean.find("/") >= 0:
			return clean
	var spec: Dictionary = ActiveItemMan.get_item_spec(item_code)
	if not spec.is_empty():
		var stpl: String = str(spec.get("template", ""))
		if not stpl.is_empty():
			return stpl
	return "Item/Bomb"


func _maybe_spawn_item_at(col: int, row: int, allow_random_drop: bool = true) -> void:
	var key: Vector2i = Vector2i(col, row)
	if _broken_preassigned_cells.erase(key):
		return
	if cell_item_map.has(key):
		var ci: Dictionary = cell_item_map[key]
		cell_item_map.erase(key)
		if _next_rand(100) < int(ci["chance"]):
			var ci_code: int = int(ci["code"])
			var ci_name: String = str(ci["name"])
			var ci_obj: GOItem = _create_field_item_obj(col, row, ci_code, ci_name)
			field_items.append({
				"col": col,
				"row": row,
				"item_code": ci_code,
				"name": ci_name,
				"obj": ci_obj,
			})
			return

	if not allow_random_drop:
		return

	# Exact CItemMan::RollRandomItem (sub_89B521, ca_part2.c:67143-67149):
	# Roll index in 0..32767 (0x8000); slots >= weighted_drops_total are empty (-1 -> no drop).
	if weighted_drops.is_empty() or weighted_drops_total <= 0:
		return
	var roll: int = _next_rand(RANDOM_ITEM_TABLE_SIZE)
	if roll >= weighted_drops_total:
		return
	var acc: int = 0
	for wd: Dictionary in weighted_drops:
		acc += int(wd["weight"])
		if roll < acc:
			var wd_code: int = int(wd["code"])
			var wd_name: String = str(wd["name"])
			var wd_obj: GOItem = _create_field_item_obj(col, row, wd_code, wd_name)
			field_items.append({
				"col": col,
				"row": row,
				"item_code": wd_code,
				"name": wd_name,
				"obj": wd_obj,
			})
			return


func _clear_item_at_cell(col: int, row: int) -> void:
	for i in range(field_items.size() - 1, -1, -1):
		if int(field_items[i]["col"]) == col and int(field_items[i]["row"]) == row:
			var obj_v: Variant = field_items[i].get("obj", null)
			if obj_v is GOItem:
				(obj_v as GOItem).set_valid(false)
				field_item_objs.erase(obj_v)
			field_items.remove_at(i)


func _destroy_traps_at_cell(col: int, row: int, _with_fx: bool = true) -> bool:
	var hit_any: bool = false
	for t_rec: Dictionary in active_traps:
		if int(t_rec.get("col", -1)) != col or int(t_rec.get("row", -1)) != row:
			continue
		var tobj: GOObstacleTrap = t_rec.get("obj", null) as GOObstacleTrap
		if tobj == null or not tobj.is_valid or bool(t_rec.get("destroying", false)):
			continue
		hit_any = true
		t_rec["destroying"] = true
		var sub: int = int(t_rec.get("subtype", ActiveItemMan.TRAP_CLAMP_LOCK))
		if sub == ActiveItemMan.TRAP_CLAMP_LOCK:
			tobj.trigger_destroy(13)
			t_rec["ttl_ticks"] = mini(int(t_rec.get("ttl_ticks", 13)), 13)
		else:
			tobj.trigger_destroy(0)
	return hit_any


func _check_item_pickup_for_bomber(slot: int) -> void:
	var b: GOBomber = bombers[slot]
	if b.is_dead or b.is_trapped or b.is_ship_transitioning() or b.has_ship_ability(1):
		return
	# Core hitbox (sub_5A0083: 20x20 centered) vs item 10x10 center so bomber must reach middle of item.
	var pickup_rect: Rect2i = b.get_core_hitbox(false)
	for i in range(field_items.size() - 1, -1, -1):
		var it: Dictionary = field_items[i]
		var it_rect := Rect2i(
			int(it["col"]) * TileGrid.TILE_SIZE + 15,
			int(it["row"]) * TileGrid.TILE_SIZE + 15,
			10,
			10
		)
		if pickup_rect.intersects(it_rect):
			var obj_v: Variant = it.get("obj", null)
			if obj_v is GOItem:
				var go_check: GOItem = obj_v as GOItem
				if go_check.state == -1 or go_check.is_bouncing or go_check.spawn_delay_ticks != 0:
					continue
			var item_col: int = int(it["col"])
			var item_row: int = int(it["row"])
			var code: int = int(it["item_code"])
			var drop_param: int = -1
			var item_tpl: String = ""
			if obj_v is GOItem:
				var go_it: GOItem = obj_v as GOItem
				drop_param = go_it.drop_param
				item_tpl = go_it.template_name
				go_it.set_valid(false)
				field_item_objs.erase(go_it)
			if item_tpl.is_empty():
				item_tpl = _resolve_item_template_name(code, "")
			field_items.remove_at(i)
			b.on_pickup_item(code, 1, 0)
			# sub_6E7C1A L601429-601435: item 209 (Clover) plays 267 (Wave/Itm_EatClover);
			# items outside 210..212 (EXP) play 68 (Wave/Itm_ItemEaten). No synthetic spark FX.
			if code == AssetEnums.EItemCode.ITEM_ITEM_CLOVER:
				ctx.emit_sound(267) # Wave/Itm_EatClover
			elif code < 210 or code > 212:
				ctx.emit_sound(68) # Wave/Itm_ItemEaten
			_apply_item_effect(slot, code, item_col, item_row)
			# sub_6E7C1A L601437-601443 -> sub_59C7F0: spawn CGOItemEffect when drop_param in 0..9
			if drop_param >= 0 and drop_param <= 9:
				_spawn_item_pickup_effect(b, item_tpl, drop_param)
			game_context.push_event(_make_match_event("item_pickup", slot, -1, {"item_code": code}, sim_tick_index))


func get_belt(slot: int) -> ActiveItemMan:
	if slot < 0 or slot >= item_belts.size():
		return null
	return item_belts[slot]


func give_active_item(slot: int, item_code: int, charges: int = -1, is_match_pickup: bool = false) -> int:
	if slot < 0 or slot >= item_belts.size():
		return -1
	if is_match_pickup:
		if item_belts[slot].set_picked_item(item_code, charges):
			_sync_belt_to_bomber(slot)
			return 0
		return -1
	var b_idx: int = item_belts[slot].add_item(item_code, charges)
	if b_idx >= 0:
		_sync_belt_to_bomber(slot)
	return b_idx


func _sync_belt_to_bomber(slot: int) -> void:
	if slot < 0 or slot >= bombers.size() or slot >= item_belts.size():
		return
	var belt: ActiveItemMan = item_belts[slot]
	var b: GOBomber = bombers[slot]
	var st: Dictionary = bomber_stats[slot]
	var needle_groups: Array[int] = [ActiveItemMan.GRP_NEEDLE, ActiveItemMan.GRP_CP_NEEDLE, ActiveItemMan.GRP_SJ_NEEDLE]
	st["needles"] = belt.count_charges_in_groups(needle_groups)
	var cur: Dictionary = belt.get_display_item()
	if cur.is_empty():
		for i in range(ActiveItemMan.MAX_BELT_SLOTS):
			var cand: Dictionary = belt.get_slot(i)
			if not cand.is_empty():
				cur = cand
				break
	if cur.is_empty():
		b.active_item_id = -1
		b.active_item_charges = 0
	else:
		b.active_item_id = int(cur["code"])
		b.active_item_charges = int(cur["charges"])


# @c_ref: sub_5992A0 (ca_part1.c:339718-339744) + sub_89CAC8 L68436-68459 + sub_89B0D4 (ca_part2.c:66858-66879)
func mount_ship(slot: int, ship_id: int, is_upgrade: bool = false, target_col: int = -1, target_row: int = -1) -> bool:
	if slot < 0 or slot >= bombers.size():
		return false
	var b: GOBomber = bombers[slot]
	if b.is_dead or b.is_trapped:
		return false
	var was_mounted: bool = b.is_mounted_ship
	if was_mounted and b.ship != null:
		b.apply_ship_abilities(b.ship.attr_stats, false)
	var st_mount: Dictionary = bomber_stats[slot]
	if st_mount.has("tank_saved_max_bombs"):
		st_mount["max_bombs"] = int(st_mount["tank_saved_max_bombs"])
		st_mount.erase("tank_saved_max_bombs")
	var sspec: Dictionary = ActiveItemMan.get_ship_spec(ship_id)
	var spd: int = int(sspec.get("speed", 5))
	var raw_speeds: Variant = sspec.get("speeds", [spd, 0])
	var ship_speeds: Array = raw_speeds if raw_speeds is Array else [spd, 0]
	var raw_abilities: Variant = sspec.get("abilities", [0, 0, 0, 0, 0])
	var ship_abilities: Array = raw_abilities if raw_abilities is Array else [0, 0, 0, 0, 0]
	var move_type: int = int(sspec.get("move_type", 0))
	var tpl: String = str(sspec.get("template", "Ship/Owl"))
	var target_x: int = b.pos_x
	var target_y: int = b.pos_y
	if not is_upgrade and target_col >= 0 and target_row >= 0:
		var anc: Vector2i = TileGrid.grid_to_pixel_anchor(target_col, target_row)
		target_x = anc.x
		target_y = anc.y
	if b.ship == null:
		b.ship = GOShip.new(b)
	b.ship.init_ship(
		ship_id,
		0,
		{
			"double_flag": move_type,
			"attr_speed": ship_speeds,
			"attr_stats": ship_abilities,
		},
		tpl,
		[]
	)
	b.ship.set_pos(target_x, target_y)
	b.ship.sync_last_update_pos()
	b.ship.set_draw_z_bias(-5)
	b.is_mounted_ship = true
	b.set_rail_tile_callback(Callable(tile_grid, "is_rail_or_race_ground_tile"))
	b.ship_turbo_override = false
	b.ship_fuel = GOBomber.DEFAULT_SHIP_FUEL
	b.fuel_warn_low_sent = false
	b.fuel_warn_empty_sent = false
	b.fuel_drain_toggle = false
	# sub_89CAC8 L68443-68455: apply CShipAttr values[3..7] abilities via sub_89B0D4(val, 1, bomber)
	b.apply_ship_abilities(ship_abilities, true)
	bomber_stats[slot]["ship_id"] = ship_id
	bomber_stats[slot]["ship_fire_cd"] = 0
	bomber_stats[slot]["shark_eaten_bombs"] = 0
	if slot < item_belts.size() and item_belts[slot] != null:
		item_belts[slot].suggest_for_ship_id(ship_id) # @c_ref: 0x0059B81C
	# User-requested override (client sub_599C68 only sets ability flag): Tank temporarily grants character max_bombs_cap.
	if int(sspec.get("special_type", 0)) == 5:
		var st_tank: Dictionary = bomber_stats[slot]
		if not st_tank.has("tank_saved_max_bombs"):
			st_tank["tank_saved_max_bombs"] = int(st_tank["max_bombs"])
		st_tank["max_bombs"] = maxi(int(st_tank["max_bombs"]), int(st_tank.get("max_bombs_cap", st_tank["max_bombs"])))
	var facing: int = clampi(b.get_mount_dir(), 0, 3)
	if b.ship.state != facing:
		b.ship.set_state_and_reset(facing)
	if not (is_upgrade and was_mounted):
		# sub_5992A0 + sub_593CE9 (vtable[81]): select mount state from current bomber state and snap via SetPos (vtable[26]).
		var cur_st: int = b.state
		var mount_state: int = GOBomber.STATE_STOP_RIDE_BASE + facing
		if cur_st >= 12 and cur_st <= 15:
			mount_state = cur_st - 8
		elif cur_st >= 16 and cur_st <= 19:
			mount_state = cur_st - 8
		elif cur_st >= 20 and cur_st <= 23:
			mount_state = cur_st - 12
		elif cur_st >= 27 and cur_st <= 30:
			mount_state = cur_st - 19
		elif cur_st >= 4 and cur_st <= 7:
			mount_state = cur_st
		elif cur_st == 0 or cur_st == 24:
			mount_state = 11
		b.set_state_and_reset(mount_state)
		b.set_pos(target_x, target_y)
		b.action_state_ticks = 0
		b.idle_ticks = 0
		b.start_ship_mount(target_x, target_y, GOBomber.SHIP_RIDE_MOUNT_TICKS)
	# sub_89CAC8 L68456-68459: only Tank mount (ship_id == 12) on local player plays 154 (Wave/Itm_TankRide).
	var is_local_rider: bool = (slot == 0) or (is_two_player_match() and slot == 1)
	if ship_id == AssetEnums.EShipId.SHIP_TANK and is_local_rider:
		ctx.emit_sound(154) # Wave/Itm_TankRide
	return true


# @c_ref: sub_59F248 (ca_part1.c:344380-344425) + sub_89C49E (ca_part2.c:67992-68013)
func dismount_ship(slot: int) -> bool:
	if slot < 0 or slot >= bombers.size():
		return false
	var b: GOBomber = bombers[slot]
	if not b.is_mounted_ship or b.ship_ride_counter < 0:
		return false
	b.ship_turbo_override = false
	if b.ship != null:
		b.apply_ship_abilities(b.ship.attr_stats, false)
		b.ship.set_shark_eaten_tier(0, false)
		if b.ship.ship_effect != null:
			b.ship.ship_effect.set_valid(false)
	bomber_stats[slot]["ship_id"] = 0
	bomber_stats[slot]["ship_fire_cd"] = 0
	bomber_stats[slot]["shark_eaten_bombs"] = 0
	var st_dismount: Dictionary = bomber_stats[slot]
	if st_dismount.has("tank_saved_max_bombs"):
		st_dismount["max_bombs"] = int(st_dismount["tank_saved_max_bombs"])
		st_dismount.erase("tank_saved_max_bombs")
	b.invuln_timer = maxi(b.invuln_timer, 45)
	b.idle_ticks = 0
	b.action_state_ticks = 0
	if b.state >= GOBomber.STATE_SLIDE_RIDE_BASE and b.state <= GOBomber.STATE_SLIDE_RIDE_BASE + 3:
		b.set_state_and_reset(b.state - 31)
	elif b.state >= GOBomber.STATE_RIDE_BASE and b.state <= GOBomber.STATE_RIDE_BASE + 3:
		b.set_state_and_reset(b.state + 4)
	elif b.state < GOBomber.STATE_STOP_RIDE_BASE or b.state > GOBomber.STATE_STOP_RIDE_BASE + 3:
		b.set_state_and_reset(GOBomber.STATE_STOP_RIDE_BASE + clampi(b.get_mount_dir(), 0, 3))
	b.start_ship_dismount(GOBomber.SHIP_RIDE_DISMOUNT_TICKS)
	return true


func _has_active_remote_bombs(slot: int) -> bool:
	for bm: GOBomb in bombs:
		if bm.is_valid and bm.owner_slot == slot and (bm.bomb_flags & GOBomb.FLAG_REMOTE) != 0:
			return true
	return false


func detonate_remote_bombs(slot: int) -> bool:
	var count: int = 0
	for bm: GOBomb in bombs:
		if bm.is_valid and bm.owner_slot == slot and (bm.bomb_flags & GOBomb.FLAG_REMOTE) != 0:
			bm.detonation_pending = true
			count += 1
	return count > 0


static func _is_coin_item_code(item_code: int) -> bool:
	var spec: Dictionary = ActiveItemMan.get_item_spec(item_code)
	if spec.is_empty():
		return false
	var grp: int = int(spec.get("group", 0))
	return (
		grp == ActiveItemMan.GRP_COIN_97
		or grp == ActiveItemMan.GRP_COIN_99
		or grp == ActiveItemMan.GRP_COIN_103
	)


func _spawn_item_pickup_effect(owner_b: GOBomber, icon_tpl: String, effect_kind: int) -> GOItemEffect:
	if owner_b == null or effect_kind < 0 or effect_kind > 9:
		return null
	var ie := GOItemEffect.new(owner_b, icon_tpl, effect_kind)
	if ie.init_item_effect(owner_b, icon_tpl, effect_kind, []):
		item_effects.append(ie)
		return ie
	return null


func _award_coin_lucci(
	slot: int,
	amount: int,
	coin_tier: int = GOMovingLucciEffect.COIN_TIER_GOLD,
	coin_count: int = 1,
	origin_x: int = -1,
	origin_y: int = -1
) -> void:
	if slot == 0 and ctx != null and ctx.item_inventory != null and amount > 0:
		ctx.item_inventory.lucci_balance += amount
		if ctx.lucci_display != null:
			ctx.lucci_display.set_lucci(ctx.item_inventory.lucci_balance, false)
	if amount > 0 and slot >= 0 and slot < bombers.size():
		var b: GOBomber = bombers[slot]
		var sx: int = origin_x if origin_x >= 0 else b.pos_x
		var sy: int = origin_y if origin_y >= 0 else b.pos_y
		# sub_599D02 L340360-340361: mounted bombers shift coin effect upward by 25px
		if b.is_mounted_ship:
			sy -= 25
		var fx := GOMovingLucciEffect.new()
		fx.launch(sx, sy, sx, maxi(sy - 67, 24), amount, GOMovingLucciEffect.SINGLE_COIN_DURATION_TICKS, coin_tier, coin_count)
		moving_lucci_effects.append(fx)
	# sub_89CAC8 L68356-68357 / L68374-68375: sound 151 (Wave/Itm_TakeCoin) only for local player
	if slot == 0 or (is_two_player_match() and slot == 1):
		ctx.emit_sound(151) # Wave/Itm_TakeCoin


static func _infer_coin_visual(spec: Dictionary, amount: int) -> Array[int]:
	var tpl_low: String = str(spec.get("template", "")).to_lower()
	var tier: int = GOMovingLucciEffect.COIN_TIER_GOLD
	if "bronze" in tpl_low or amount == 10 or amount == 100:
		tier = GOMovingLucciEffect.COIN_TIER_BRONZE
	elif "silver" in tpl_low or amount == 20 or amount == 200:
		tier = GOMovingLucciEffect.COIN_TIER_SILVER
	var count: int = 1
	if "pocket" in tpl_low or "random" in tpl_low or amount >= 100:
		if "special" in tpl_low or "ex" in tpl_low or "random" in tpl_low or amount >= 1000 or amount == 333:
			count = 7
		else:
			count = 3
	return [tier, count]


# @c_ref: sub_89B587 (ca_part2.c:67174-67198) — MonsterStop: p3 == 1 freezes monsters 6000ms (200 ticks) + SFX 196
func _apply_monster_stop_effect(slot: int, p3: int) -> bool:
	if p3 != 1:
		return false
	var b: GOBomber = bombers[slot]
	monster_stop_ticks = maxi(monster_stop_ticks, 200) # 6000ms / 30ms
	_spawn_simple_fx(b.pos_x, b.pos_y, "Item/MonsterStopEffect", 24)
	ctx.emit_sound(196) # Wave/Itm_MonsterStop (sub_89B587)
	return true


# @c_ref: sub_89CAC8 (ca_part2.c:68340-68480) — data-driven EatItem dispatch by ItemAttr.group & values[3..6]
func _apply_item_effect(slot: int, item_code: int, item_col: int = -1, item_row: int = -1) -> void:
	var b: GOBomber = bombers[slot]
	var spec: Dictionary = ActiveItemMan.get_item_spec(item_code)
	var grp: int = int(spec.get("group", 0))
	var p3: int = int(spec.get("p3", 0))
	var p4: int = int(spec.get("p4", 0))
	var p5: int = int(spec.get("p5", 0))
	var p6: int = int(spec.get("p6", 0))

	# Group 2: Rideable Mounts (ship_id = values[3])
	if grp == ActiveItemMan.GRP_MOUNT:
		mount_ship(slot, p3 if p3 > 0 else AssetEnums.EShipId.SHIP_OWL, false, item_col, item_row)
		return

	# Group 3: MonsterStop instant pickup (sub_89B587: p3 == 1 -> 6000ms / 200 ticks + SFX 196)
	if grp == ActiveItemMan.GRP_MONSTER_STOP:
		_apply_monster_stop_effect(slot, p3)
		return

	# Group 4: Basket / ItemPot system notice (ca_part2.c:68408: "BasketSysMsg%02d", p3)
	if grp == ActiveItemMan.GRP_BASKET_SYS_MSG:
		if slot == 0 or (is_two_player_match() and slot == 1):
			game_wnd.notice_banner = "BasketSysMsg%02d" % p3
		return

	# Groups 97, 99, 103: Coin / Lucci / CAPoint drops (sub_59C2B2: values[3] = amount, values[4] == -1 -> random)
	if grp == ActiveItemMan.GRP_COIN_97 or grp == ActiveItemMan.GRP_COIN_99 or grp == ActiveItemMan.GRP_COIN_103:
		var coin_x: int = item_col * TileGrid.TILE_SIZE if item_col >= 0 else -1
		var coin_y: int = item_row * TileGrid.TILE_SIZE + (TileGrid.TILE_SIZE - 1) if item_row >= 0 else -1
		var amount: int = p3
		if p4 == -1 or amount <= 0:
			var r_amounts: Array[int] = [100, 200, 500, 1000, 2000]
			amount = r_amounts[_next_rand(r_amounts.size())]
		var vis: Array[int] = _infer_coin_visual(spec, amount)
		_award_coin_lucci(slot, amount, vis[0], vis[1], coin_x, coin_y)
		return

	# Active Usable Item Groups -> match pickup slot (replaces previous picked-up item, keeps belt intact).
	if ActiveItemMan.is_active_group(grp):
		give_active_item(slot, item_code, -1, true)
		return

	# Group 1: Passive abilities from values[3..6] via sub_89C202 (ca_part2.c:68468-68475)
	if grp == ActiveItemMan.GRP_STAT_PASSIVE:
		var applied_any: bool = false
		for ab_code in [p3, p4, p5, p6]:
			if ab_code != 0:
				_apply_passive_ability(slot, ab_code, item_code, item_col, item_row)
				applied_any = true
		if applied_any:
			return

	# Mode-triggered / special Group 1 items whose values[3..6] are [0,0,0,0] in ItemAttr
	match item_code:
		AssetEnums.EItemCode.ITEM_BLACK_DEVIL:
			# sub_597233 (ca_part1.c:338164-338185): 1000 * 12 / 30 = 400 ticks reverse controls, picker only.
			b.buff_timers["reverse_curse"] = 400
			b.buff_timers["devil"] = 400
			b.black_devil_ticks = 400
			ctx.emit_sound(448) # Wave/Item_BlackDevil
		AssetEnums.EItemCode.ITEM_SUPER_STAR:
			# sub_5971BE (ca_part1.c:338127-338143): 144 ticks boost (no shield!), SFX 444.
			b.buff_timers["superstar"] = 144
			_spawn_simple_fx(b.pos_x, b.pos_y, "Item/SuperStarEffect", 24, 0)
			if slot == 0 or (is_two_player_match() and slot == 1):
				game_wnd.notice_banner = "★ SIÊU SAO! TĂNG SỨC MẠNH ★"
			ctx.emit_sound(444) # Wave/Item_SuperStarPowerUp (sub_5751B9 L307847)
		AssetEnums.EItemCode.ITEM_CLONE_BOMBER:
			_spawn_clone_bomber(slot)
			b.buff_timers["clone_bomber"] = maxi(int(b.buff_timers.get("clone_bomber", 0)), GOCloneBomber.DEFAULT_CLONE_DURATION_TICKS)
			ctx.emit_sound(388) # Wave/Item_CloneBomber (sub_7D42C7 L810168)
		AssetEnums.EItemCode.ITEM_LIQUID_MEDICINE:
			b.clear_all_curses()
			_spawn_simple_fx(b.pos_x, b.pos_y, "Item/LiquidMedicine_EatEffect", 22, 0)
			ctx.emit_sound(247) # Wave/Itm_EatMedicine
		AssetEnums.EItemCode.ITEM_ITEM_CLOVER:
			b.clear_all_curses()
			# sub_581A3D L319558-319562: CGOEatCloverEffect at (bomber_x + 20, bomber_y + 35)
			_spawn_simple_fx(b.pos_x + 20, b.pos_y + 35, "Item/EatCloverEffect", 22, 0)


# @c_ref: sub_89C202 (ca_part2.c:67890-67988) — exact passive ability switch (cases 1..19, 21, 27, 28, 99)
func _apply_passive_ability(slot: int, ability_code: int, item_code: int, item_col: int, item_row: int) -> void:
	var b: GOBomber = bombers[slot]
	var st: Dictionary = bomber_stats[slot]
	var ginseng_on: bool = int(st.get("ginseng_ticks", 0)) > 0
	var bomb_cap: int = int(st.get("max_bombs_cap", MAX_BOMB_LIMIT))
	var power_cap: int = int(st.get("max_power_cap", MAX_POWER_LIMIT))

	match ability_code:
		1: # +1 Bomb (ITEM_BOMB)
			if ginseng_on:
				st["ginseng_saved_bombs"] = mini(int(st["ginseng_saved_bombs"]) + 1, bomb_cap)
			else:
				st["max_bombs"] = mini(int(st["max_bombs"]) + 1, bomb_cap)
		2: # +1 Fire / Power (ITEM_FIRE)
			if ginseng_on:
				st["ginseng_saved_power"] = mini(int(st["ginseng_saved_power"]) + 1, power_cap)
			else:
				st["bomb_power"] = mini(int(st["bomb_power"]) + 1, power_cap)
		3: # +1 Speed (ITEM_ROLLER)
			if ginseng_on:
				st["ginseng_saved_speed"] = mini(int(st["ginseng_saved_speed"]) + 1, b.speed_cap)
			else:
				b.base_speed = mini(b.base_speed + 1, b.speed_cap)
		4: # Kick (ITEM_SHOE & RedDevil p3) — NO speed bonus in ca.exe
			st["can_kick"] = true
			b.can_kick_bombs = true
		5: # Punch / Throw (ITEM_PUNCH)
			st["can_punch"] = true
		6: # Max Power (ITEM_MAX_POWER)
			if ginseng_on:
				st["ginseng_saved_power"] = power_cap
			else:
				st["bomb_power"] = power_cap
		7: # Hollow / Ghost Cloak (sub_597134: 244 ticks, clears mask; alpha 128 only, no ghost state change)
			b.buff_timers["ghost_cloak"] = 244
			b.buff_timers["mask"] = 0
			b.ghost_flag = true
		8: # Skeleton0 slow curse (sub_597233: 1000 * 12 / 30 = 400 ticks)
			b.buff_timers["slow_curse"] = 400
			b.slow_curse_active = true
			if slot < item_belts.size() and item_belts[slot] != null:
				item_belts[slot].suggest_slot_for_item_names(["Item/ItemPotion"]) # @c_ref: 0x0059B81C
		9: # Skeleton1 min-power / no-bomb curse (sub_597233: 1000 * 12 / 30 = 400 ticks)
			b.buff_timers["min_power_curse"] = 400
			b.buff_timers["no_bomb_curse"] = 400
			if slot < item_belts.size() and item_belts[slot] != null:
				item_belts[slot].suggest_slot_for_item_names(["Item/ItemPotion"]) # @c_ref: 0x0059B81C
		10: # MoonWalk (sub_59716A: clears mask)
			b.buff_timers["moonwalk"] = 244
			b.buff_timers["mask"] = 0
		11: # SuperMan (sub_599A24: 144 ticks, SFX 150 start)
			b.clear_all_curses()
			if ginseng_on:
				st["ginseng_saved_bombs"] = bomb_cap
				st["ginseng_saved_power"] = power_cap
				st["ginseng_saved_speed"] = b.speed_cap
			else:
				st["max_bombs"] = bomb_cap
				st["bomb_power"] = power_cap
				b.base_speed = b.speed_cap
			b.buff_timers["superman"] = 144
			if slot == 0 or (is_two_player_match() and slot == 1):
				game_wnd.notice_banner = "★ SIÊU NHÂN! TỐI ĐA CHỈ SỐ ★"
			ctx.emit_sound(150) # Wave/Itm_SuperMan_Start
		12: # GreenDevil (scatter items 1-to-1)
			_scatter_items_for_green_devil(slot)
		13: # RandomBox
			_roll_random_box_item(slot, item_col, item_row)
		14: # LifeItem (extra life — no shield/invuln fabrication)
			st["extra_lives"] = int(st.get("extra_lives", 0)) + 1
		15: # MaxSpeed (ITEM_SKATE & RedDevil p4)
			if ginseng_on:
				st["ginseng_saved_speed"] = b.speed_cap
			else:
				b.base_speed = b.speed_cap
			if item_code == AssetEnums.EItemCode.ITEM_RED_DEVIL:
				b.buff_timers["red_devil"] = 244
		16, 17: # Swimming / Dive (sub_5971FD: 244 ticks, clears ghost_cloak)
			b.buff_timers["dive"] = 244
			b.buff_timers["ghost_cloak"] = 0
			b.ghost_flag = false
		18: # ItemSnow (snow bomb infusion)
			b.buff_timers["snow_bomb"] = 244
		19: # Mask (sub_599881: 244 ticks team disguise — NOT ghost_cloak or invuln)
			b.buff_timers["mask"] = 244
		21: # QuestionMark (sub_89C202 case 21 -> CGOEatQuestionMarkEffect at +20, +40)
			_spawn_simple_fx(b.pos_x + 20, b.pos_y + 40, "Item/QuestionMark", 20, 0)
			_roll_random_box_item(slot, item_col, item_row)
		27: # MonS2Niddle (passive grant of needle charge)
			give_active_item(slot, AssetEnums.EItemCode.ITEM_NIDDLE, 1)
		28: # Special ability 28
			st["ability_28_active"] = true
		99: # Icon/custom ability hook (sub_89C202 a4 == 99)
			st["last_custom_ability_item"] = item_code


func _roll_random_box_item(slot: int, item_col: int, item_row: int) -> void:
	var roll_pool: Array[int] = [
		AssetEnums.EItemCode.ITEM_BOMB,
		AssetEnums.EItemCode.ITEM_FIRE,
		AssetEnums.EItemCode.ITEM_MAX_POWER,
		AssetEnums.EItemCode.ITEM_ROLLER,
		AssetEnums.EItemCode.ITEM_SHOE,
		AssetEnums.EItemCode.ITEM_PUNCH,
		AssetEnums.EItemCode.ITEM_RED_DEVIL,
		AssetEnums.EItemCode.ITEM_GREEN_DEVIL,
		AssetEnums.EItemCode.ITEM_BLACK_DEVIL,
		AssetEnums.EItemCode.ITEM_HOLLOW,
		AssetEnums.EItemCode.ITEM_SUPER_MAN,
		AssetEnums.EItemCode.ITEM_SUPER_STAR,
		AssetEnums.EItemCode.ITEM_CLONE_BOMBER,
		AssetEnums.EItemCode.ITEM_SHIELD,
		AssetEnums.EItemCode.ITEM_NIDDLE,
	]
	var picked: int = roll_pool[_next_rand(roll_pool.size())]
	_apply_item_effect(slot, picked, item_col, item_row)


func _spawn_clone_bomber(slot: int) -> GOCloneBomber:
	if slot < 0 or slot >= bombers.size():
		return null
	var owner_b: GOBomber = bombers[slot]
	var facing: int = clampi(owner_b.get_facing_dir(), 0, 3)
	var mirror_dir: int = (facing + 2) % 4
	var cb: GOCloneBomber = GOCloneBomber.new(game_stage)
	cb.set_map_grid(tile_grid)
	cb.set_bomb_blocked_callback(Callable(self, "_is_bomb_blocking_for_bomber").bind(slot))
	cb.set_tile_move_check_callback(Callable(self, "_can_bomber_cross_tile").bind(slot))
	cb.init_clone(
		slot,
		owner_b.char_id,
		owner_b.team_color,
		owner_b.pos_x,
		owner_b.pos_y,
		mirror_dir,
		maxi(owner_b.get_base_speed(false), 5),
		GOCloneBomber.DEFAULT_CLONE_DURATION_TICKS,
		owner_b.template_name
	)
	cb.clamp_pos_and_set_bound(owner_b.pos_x, owner_b.pos_y, tile_grid.rows)
	cb.sync_last_update_pos()
	clone_bombers.append(cb)
	return cb


func _has_field_item_at_cell(col: int, row: int) -> bool:
	for it: Dictionary in field_items:
		if int(it["col"]) == col and int(it["row"]) == row:
			return true
	return false


func _scatter_items_for_green_devil(slot: int) -> int:
	if slot < 0 or slot >= bombers.size():
		return 0
	var b: GOBomber = bombers[slot]
	var st: Dictionary = bomber_stats[slot]
	var ginseng_on: bool = int(st.get("ginseng_ticks", 0)) > 0

	var init_bombs: int = int(st.get("init_bombs", DEFAULT_MAX_BOMBS))
	var init_power: int = int(st.get("init_power", DEFAULT_BOMB_POWER))
	var init_speed: int = int(st.get("init_speed", 4))

	var cur_bombs: int = int(st["ginseng_saved_bombs"]) if ginseng_on else int(st["max_bombs"])
	var cur_power: int = int(st["ginseng_saved_power"]) if ginseng_on else int(st["bomb_power"])
	var cur_speed: int = int(st["ginseng_saved_speed"]) if ginseng_on else b.base_speed

	var rem_bombs: int = maxi(cur_bombs - init_bombs, 0)
	var rem_power: int = maxi(cur_power - init_power, 0)
	var rem_speed: int = maxi(cur_speed - init_speed, 0)
	var rem_kick: int = 1 if bool(st.get("can_kick", false)) else 0
	var rem_punch: int = 1 if bool(st.get("can_punch", false)) else 0

	# Interleave collected upgrade items so every category scatters evenly around the bomber.
	var drop_queue: Array[Dictionary] = []
	while rem_bombs > 0 or rem_power > 0 or rem_speed > 0 or rem_kick > 0 or rem_punch > 0:
		if rem_bombs > 0:
			drop_queue.append({"code": AssetEnums.EItemCode.ITEM_BOMB, "name": "Item/Bomb", "stat": "bombs"})
			rem_bombs -= 1
		if rem_power > 0:
			drop_queue.append({"code": AssetEnums.EItemCode.ITEM_FIRE, "name": "Item/Fire", "stat": "power"})
			rem_power -= 1
		if rem_speed > 0:
			drop_queue.append({"code": AssetEnums.EItemCode.ITEM_ROLLER, "name": "Item/Roller", "stat": "speed"})
			rem_speed -= 1
		if rem_kick > 0:
			drop_queue.append({"code": AssetEnums.EItemCode.ITEM_SHOE, "name": "Item/Shoe", "stat": "kick"})
			rem_kick -= 1
		if rem_punch > 0:
			drop_queue.append({"code": AssetEnums.EItemCode.ITEM_PUNCH, "name": "Item/Punch", "stat": "punch"})
			rem_punch -= 1

	# Collect open ground cells expanding outward in rings (Chebyshev radius 1..6), skipping bomber cell, walls, boxes, bombs, and existing items.
	var bc: Vector2i = b.get_grid_cell()
	var free_cells: Array[Vector2i] = []
	for rad in range(1, 7):
		var ring_cells: Array[Vector2i] = []
		for r in range(bc.y - rad, bc.y + rad + 1):
			for c in range(bc.x - rad, bc.x + rad + 1):
				if maxi(absi(c - bc.x), absi(r - bc.y)) != rad:
					continue
				if not tile_grid.is_in_bounds(c, r):
					continue
				if tile_grid.get_tile_type(c, r) != MapEnums.ETileType.TILE_GROUND or tile_grid.is_ground_blocked(c, r):
					continue
				if find_bomb_at_cell(c, r) >= 0 or _has_field_item_at_cell(c, r):
					continue
				ring_cells.append(Vector2i(c, r))
		# Deterministic shuffle inside each distance ring using match RNG.
		for k in range(ring_cells.size() - 1, 0, -1):
			var swap_idx: int = _next_rand(k + 1)
			var tmp: Vector2i = ring_cells[k]
			ring_cells[k] = ring_cells[swap_idx]
			ring_cells[swap_idx] = tmp
		for rc: Vector2i in ring_cells:
			free_cells.append(rc)
		if free_cells.size() >= drop_queue.size():
			break

	var scattered_count: int = mini(drop_queue.size(), free_cells.size())
	for idx in range(scattered_count):
		var entry: Dictionary = drop_queue[idx]
		var dest: Vector2i = free_cells[idx]
		var code: int = int(entry["code"])
		var tpl_name: String = str(entry["name"])
		var item_obj: GOItem = _create_field_item_obj_arc(dest.x, dest.y, code, tpl_name, b.pos_x, b.pos_y)
		field_items.append({
			"col": dest.x,
			"row": dest.y,
			"item_code": code,
			"name": tpl_name,
			"obj": item_obj,
		})
		# Reduce the bomber's corresponding stat 1-to-1 for every scattered item.
		match str(entry["stat"]):
			"bombs":
				if ginseng_on:
					st["ginseng_saved_bombs"] = maxi(int(st["ginseng_saved_bombs"]) - 1, init_bombs)
				else:
					st["max_bombs"] = maxi(int(st["max_bombs"]) - 1, init_bombs)
			"power":
				if ginseng_on:
					st["ginseng_saved_power"] = maxi(int(st["ginseng_saved_power"]) - 1, init_power)
				else:
					st["bomb_power"] = maxi(int(st["bomb_power"]) - 1, init_power)
			"speed":
				if ginseng_on:
					st["ginseng_saved_speed"] = maxi(int(st["ginseng_saved_speed"]) - 1, init_speed)
				else:
					b.base_speed = maxi(b.base_speed - 1, init_speed)
			"kick":
				st["can_kick"] = false
				b.can_kick_bombs = false
			"punch":
				st["can_punch"] = false

	b.play_action_state(GOBomber.STATE_FAINT, 16)
	ctx.emit_sound(60) # Wave/Itm_GreenDevil (ca_part2.c:68266)
	return scattered_count


func use_belt_slot(slot: int, belt_idx: int) -> bool:
	if slot < 0 or slot >= bombers.size() or slot >= item_belts.size():
		return false
	var belt: ActiveItemMan = item_belts[slot]
	var is_picked: bool = (belt_idx == ActiveItemMan.PICKED_SLOT_IDX)
	var entry: Dictionary = belt.picked_item if is_picked else belt.get_slot(belt_idx)
	if entry.is_empty():
		return false
	if not is_picked:
		belt.selected_slot = belt_idx
		belt.display_suggested = false

	var b: GOBomber = bombers[slot]
	var st: Dictionary = bomber_stats[slot]
	var grp: int = int(entry["group"])
	var p3: int = int(entry.get("p3", 0))
	var p4: int = int(entry.get("p4", 0))
	var p5: int = int(entry.get("p5", 0))
	var p6: int = int(entry.get("p6", 0))

	# Resurrection (Group 49) works when dead or trapped; Needles/Oxygen/RescueCoin work when trapped.
	if grp == ActiveItemMan.GRP_RESURRECTION:
		if not b.is_dead and not b.is_trapped:
			return false
		b.is_dead = false
		b.is_popped = false
		b.trap_bubble_state = -1
		st["trap_timer"] = 0
		b.invuln_timer = 60
		b.move_dir = GOBomberBase.DIR_DOWN
		b.play_action_state(GOBomber.STATE_RELEASE, 18)
		if bubbles.has(slot):
			(bubbles[slot] as GOBubble).begin_rescue_anim(b.pos_x, b.pos_y)
		belt.consume_slot(belt_idx, 1)
		_sync_belt_to_bomber(slot)
		_spawn_simple_fx(b.pos_x, b.pos_y, "Item/ResurrectionCardEffect", 24)
		ctx.emit_sound(131) # Wave/Cha_Revive
		return true

	if b.is_dead:
		return false

	# Needles (Groups 23, 45, 46): escape water bubble when trapped.
	# sub_59C11F (ca_part1.c:341878-341894): Group 46 (SJNeedle1..7) plays SFX 137 + p3 (137..144).
	if ActiveItemMan.is_needle_group(grp):
		if not b.is_trapped:
			return false
		belt.consume_slot(belt_idx, 1)
		_sync_belt_to_bomber(slot)
		var needle_sfx: int = 137 + p3 if (grp == ActiveItemMan.GRP_SJ_NEEDLE and p3 >= 0 and p3 <= 7) else 128
		_escape_bubble_for_bomber(slot, needle_sfx)
		return true

	# Oxygen (Group 22, @c_ref: 0x0089BDEA case 22 -> 0x00597391): usable only when trapped; no BubbleEffect/SFX.
	if grp == ActiveItemMan.GRP_OXYGEN:
		if not b.is_trapped:
			return false
		st["trap_timer"] = int(st["trap_timer"]) + 120
		if bubbles.has(slot):
			(bubbles[slot] as GOBubble).remaining_ticks += 120
		belt.consume_slot(belt_idx, 1)
		_sync_belt_to_bomber(slot)
		return true

	# Rescue Coin (Group 47): rescues all trapped teammates (or self).
	if grp == ActiveItemMan.GRP_RESCUE_COIN:
		var rescued_any: bool = false
		for i in range(bombers.size()):
			var ally: GOBomber = bombers[i]
			if not ally.is_dead and ally.is_trapped and ally.team_color == b.team_color:
				_escape_bubble_for_bomber(i)
				_spawn_simple_fx(ally.pos_x, ally.pos_y, "Item/RescueCoinEffect", 22)
				rescued_any = true
		if not rescued_any:
			return false
		belt.consume_slot(belt_idx, 1)
		_sync_belt_to_bomber(slot)
		ctx.emit_sound(129) # Wave/Itm_RescueCoinUse
		return true

	if b.is_trapped:
		return false

	var cell: Vector2i = b.get_grid_cell()
	var facing: int = clampi(b.get_mount_dir(), 0, 3)
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[facing]

	match grp:
		ActiveItemMan.GRP_MONSTER_STOP:
			if not _apply_monster_stop_effect(slot, p3):
				return false
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			return true

		ActiveItemMan.GRP_TRAP:
			# @c_ref: sub_59AA2B (ca_part1.c:340988-341010)
			# p3=subtype, p4=requires_corridor, p5=hidden (0x80), p6=allow_on_special_tile
			if tile_grid.is_solid_blocked(cell.x, cell.y) or tile_grid.is_box_blocked(cell.x, cell.y):
				return false
			for existing_t: Dictionary in active_traps:
				var ex_obj: GOObstacleTrap = existing_t.get("obj", null) as GOObstacleTrap
				if ex_obj != null and ex_obj.is_valid and not bool(existing_t.get("destroying", false)):
					if int(existing_t.get("col", -1)) == cell.x and int(existing_t.get("row", -1)) == cell.y:
						return false
			var trap_orient: int = 0
			var has_corridor: bool = false
			if cell.x > 0 and cell.x < tile_grid.cols - 1:
				var left_wall: bool = tile_grid.is_solid_blocked(cell.x - 1, cell.y) or tile_grid.is_box_blocked(cell.x - 1, cell.y)
				var right_wall: bool = tile_grid.is_solid_blocked(cell.x + 1, cell.y) or tile_grid.is_box_blocked(cell.x + 1, cell.y)
				if left_wall and right_wall:
					trap_orient = 0
					has_corridor = true
			if not has_corridor and cell.y > 0 and cell.y < tile_grid.rows - 1:
				var up_wall: bool = tile_grid.is_solid_blocked(cell.x, cell.y - 1) or tile_grid.is_box_blocked(cell.x, cell.y - 1)
				var down_wall: bool = tile_grid.is_solid_blocked(cell.x, cell.y + 1) or tile_grid.is_box_blocked(cell.x, cell.y + 1)
				if up_wall and down_wall:
					trap_orient = 1
					has_corridor = true
			if p4 != 0 and not has_corridor:
				return false
			var trap_obj: GOObstacleTrap = GOObstacleTrap.new()
			var tpl: String = "Item/TrapGround"
			var default_trap_states: Array = [
				{"frames": _make_delay_frames(4, 2)},
				{"frames": _make_delay_frames(4, 2)},
				{"frames": _make_delay_frames(13, 1)},
			]
			if p3 == ActiveItemMan.TRAP_BOND_SLOW:
				tpl = "Item/BondGround"
				default_trap_states = [{"frames": _make_delay_frames(5, 3)}]
			elif p3 == ActiveItemMan.TRAP_BANANA_SLIP:
				tpl = "Item/BananaGround"
				default_trap_states = [{"frames": _make_delay_frames(1, 3)}]
			elif p3 == ActiveItemMan.TRAP_PUSHPIN_POP:
				tpl = "Item/PushpinGround"
				default_trap_states = [{"frames": _make_delay_frames(1, 3)}]
			trap_obj.bind_template(tpl, -1, default_trap_states)
			trap_obj.place_at(cell.x, cell.y)
			active_traps.append({
				"obj": trap_obj,
				"owner": slot,
				"subtype": p3,
				"col": cell.x,
				"row": cell.y,
				"orientation": trap_orient,
				"hidden": p5 != 0,
				"allow_special_tile": p6 != 0,
				"grace_ticks": 20,
				"ttl_ticks": 900,
				"destroying": false,
			})
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			ctx.emit_sound(112 if p3 == ActiveItemMan.TRAP_BANANA_SLIP else 114) # Wave/Itm_PutBanana / Wave/Itm_PutTrap
			return true

		ActiveItemMan.GRP_SHIP_UPGRADE:
			if not b.is_mounted_ship or b.ship == null or not b.ship.is_valid or b.is_ship_transitioning():
				return false
			var cur_sid: int = b.ship.ship_id
			var target_sid: int = -1
			if p4 > 0 and cur_sid == p4:
				target_sid = p3
			elif p6 > 0 and cur_sid == p6:
				target_sid = p5
			if target_sid <= 0:
				return false
			mount_ship(slot, target_sid, true)
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			var is_local_upg: bool = (slot == 0) or (is_two_player_match() and slot == 1)
			if is_local_upg:
				var is_spanner: bool = (cur_sid == AssetEnums.EShipId.SHIP_AIRSHIP_BROKEN or cur_sid == AssetEnums.EShipId.SHIP_MON_S2_TANK)
				ctx.emit_sound(170 if is_spanner else 168) # Wave/Itm_UseSpanner / Wave/Itm_UseCan (sub_59ADD8 0x59ae41..0x59ae93)
			return true

		ActiveItemMan.GRP_SHIP_MOTOR:
			# @c_ref: sub_59AEA1 (ca_part1.c:341057-341069)
			# Requires ship.ship_id == p3 and (attr_speed[0] != p4 || get_secondary_speed() != p5_eff).
			if not b.is_mounted_ship or b.ship == null or not b.ship.is_valid or b.is_ship_transitioning():
				return false
			if p3 > 0 and b.ship.ship_id != p3:
				return false
			var target_sec: int = p5 if p5 != 0 else p4
			if b.ship.attr_speed[0] == p4 and b.ship.get_secondary_speed() == target_sec:
				return false
			b.ship.attr_speed = [p4, p5]
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			ctx.emit_sound(169) # Wave/Itm_UseMotor (ca_part1.c:341067)
			return true

		ActiveItemMan.GRP_DART, ActiveItemMan.GRP_JAVELIN:
			var dart: GODart = GODart.new()
			var is_jav: bool = (grp == ActiveItemMan.GRP_JAVELIN)
			dart.bind_template("Item/ItemJavelin" if is_jav else "Item/ThrownDart", -1, [])
			dart.launch(slot, cell.x, cell.y, facing, 12 if is_jav else 8)
			active_darts.append({
				"obj": dart,
				"owner": slot,
				"pierce": is_jav,
				"hit_cells": {},
			})
			b.play_action_state(GOBomber.STATE_THROW_BASE + facing, 10) # 16..19 = Throw
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			ctx.emit_sound(160) # Wave/Itm_ThrowDart
			return true

		ActiveItemMan.GRP_SCANNER, ActiveItemMan.GRP_HC_HINT:
			scanner_ticks = maxi(scanner_ticks, 300)
			_apply_scanner_peek()
			_spawn_simple_fx(b.pos_x, b.pos_y, "Item/Scanner", 24)
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			ctx.emit_sound(133) # Wave/Itm_ShieldFlash
			return true

		ActiveItemMan.GRP_POTION:
			b.clear_all_curses()
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			ctx.emit_sound(248) # Wave/Itm_UseMedicine
			return true

		ActiveItemMan.GRP_SPRING:
			var jump_tgt: Dictionary = find_spring_jump_target(cell, facing, 3)
			if jump_tgt.is_empty():
				return false
			var land_cell: Vector2i = jump_tgt["cell"] as Vector2i
			var hops: int = int(jump_tgt["hops"])
			_spawn_simple_fx(b.pos_x, b.pos_y, "Effect/SnowDust", 14)
			b.start_spring_jump(land_cell.x, land_cell.y, hops, facing)
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			ctx.emit_sound(147) # Wave/Itm_Spring
			return true

		ActiveItemMan.GRP_DRILL:
			var target_c: Vector2i = cell + delta
			if not tile_grid.is_in_bounds(target_c.x, target_c.y) or not tile_grid.is_box_blocked(target_c.x, target_c.y):
				return false
			if _hit_box_at_cell(target_c.x, target_c.y, true):
				_maybe_spawn_item_at(target_c.x, target_c.y)
			var d_anc: Vector2i = TileGrid.grid_to_pixel_anchor(target_c.x, target_c.y)
			b.play_action_state(GOBomber.STATE_DRILL_BASE + facing, 14) # 35..38 = Drill
			_spawn_simple_fx(d_anc.x, d_anc.y, "Effect/SnowDust", 16)
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			ctx.emit_sound(44) # Wave/Itm_Drill
			return true

		ActiveItemMan.GRP_RADIO_BOMB:
			if _has_active_remote_bombs(slot):
				return detonate_remote_bombs(slot)
			if not try_place_bomb(slot, GOBomb.FLAG_REMOTE, 0, -1, REMOTE_BOMB_FUSE_TICKS, true):
				return false
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			return true

		ActiveItemMan.GRP_SHIELD, ActiveItemMan.GRP_AUTO_SHIELD, ActiveItemMan.GRP_COUPLE_AUTO_SHIELD:
			# @c_ref: ca_part1.c:630876-630887 — duration = p3 / 30, flash threshold = p4 / 30
			var sh_ticks: int = maxi(int(p3 / 30), 1)
			var sh_flash: int = maxi(int(p4 / 30), 0)
			b.buff_timers["shield"] = maxi(int(b.buff_timers.get("shield", 0)), sh_ticks)
			b.shield_flash_ticks = sh_flash
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			_spawn_simple_fx(b.pos_x, b.pos_y, "Item/ShieldOn", 18)
			ctx.emit_sound(134) # Wave/Itm_ShieldOn
			return true

		ActiveItemMan.GRP_TEAM_SHIELD:
			# @c_ref: ca_part1.c:630876-630887 — duration = p3 / 30, flash threshold = p4 / 30
			var tsh_ticks: int = maxi(int(p3 / 30), 1)
			var tsh_flash: int = maxi(int(p4 / 30), 0)
			for i in range(bombers.size()):
				var ally: GOBomber = bombers[i]
				if not ally.is_dead and ally.team_color == b.team_color:
					ally.buff_timers["team_shield"] = maxi(int(ally.buff_timers.get("team_shield", 0)), tsh_ticks)
					ally.team_shield_flash_ticks = tsh_flash
					_spawn_simple_fx(ally.pos_x, ally.pos_y, "Item/TeamShieldOn", 18)
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			ctx.emit_sound(135) # Wave/Itm_TeamShieldOn
			return true

		ActiveItemMan.GRP_SENSOR_MINE, ActiveItemMan.GRP_SNOW_SENSOR:
			# @c_ref: ca_part1.c:668051-668101 — lifetime = p3 / 30, arming/detect = p4 / 30
			var mine_fuse: int = maxi(int(p3 / 30), 1)
			var mine_arm: int = maxi(int(p4 / 30), 0)
			if not try_place_bomb(slot, GOBomb.FLAG_EXTRA_32, 0, -1, mine_fuse, true):
				return false
			if not bombs.is_empty():
				bombs[bombs.size() - 1].aux_value = mine_arm
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			ctx.emit_sound(114) # Wave/Itm_PutTrap
			return true

		ActiveItemMan.GRP_NITRO, ActiveItemMan.GRP_COOKIE_ROLLER:
			b.buff_timers["speed_boost"] = maxi(int(b.buff_timers.get("speed_boost", 0)), 150)
			b.speed_boost_active = true
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			ctx.emit_sound(74) # Wave/Itm_KartNitro
			return true

		ActiveItemMan.GRP_ENERGY:
			if slot == 0:
				local_skill_char.sp_current = local_skill_char.sp_max
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			ctx.emit_sound(150) # Wave/Itm_SuperMan_Start
			return true

		ActiveItemMan.GRP_HOLLOW_BOMB:
			if not try_place_bomb(slot, GOBomb.FLAG_STEALTH | GOBomb.FLAG_OWNER_VISIBLE, 0, -1, DEFAULT_FUSE_TICKS, true):
				return false
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			return true

		ActiveItemMan.GRP_FAKE_HEDGEHOG:
			# @c_ref: sub_89BDEA case 41 — Hedgehog mode disguise/decoy ability (does NOT place a water bomb)
			st["fake_hedgehog_ticks"] = maxi(int(st.get("fake_hedgehog_ticks", 0)), 150)
			if b is GOHedgehogBomber:
				(b as GOHedgehogBomber).set_hedgehog_transformed(true)
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			return true

		ActiveItemMan.GRP_SUPER_HEDGEHOG:
			# @c_ref: sub_89BDEA case 42 — Hedgehog mode super ability (does NOT place a water bomb)
			st["super_hedgehog_ticks"] = maxi(int(st.get("super_hedgehog_ticks", 0)), 150)
			if b is GOHedgehogBomber:
				(b as GOHedgehogBomber).set_hedgehog_transformed(true)
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			ctx.emit_sound(150) # Wave/Itm_SuperMan_Start
			return true

		ActiveItemMan.GRP_GINSENG:
			# WildGinseng (p5=0, ~10s) & MyriadGinseng (p5=1, ~18s): temporarily maxes bomb count, bomb power, and speed to character caps, then restores original stats on expiry.
			var dur: int = MYRIAD_GINSENG_TICKS if p5 >= 1 else WILD_GINSENG_TICKS
			if int(st.get("ginseng_ticks", 0)) <= 0:
				st["ginseng_saved_bombs"] = int(st["max_bombs"])
				st["ginseng_saved_power"] = int(st["bomb_power"])
				st["ginseng_saved_speed"] = b.base_speed
			st["ginseng_ticks"] = maxi(int(st.get("ginseng_ticks", 0)), dur)
			st["max_bombs"] = int(st.get("max_bombs_cap", MAX_BOMB_LIMIT))
			st["bomb_power"] = int(st.get("max_power_cap", MAX_POWER_LIMIT))
			b.base_speed = b.speed_cap
			if b.ginseng_effect != null:
				b.ginseng_effect.activate(dur * GameObject.TICK_MS)
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			_spawn_simple_fx(b.pos_x, b.pos_y, "Item/GinsengEffectStart", 24)
			ctx.emit_sound(224) # Wave/Itm_Ginseng_Start (sub_51A779)
			return true

		ActiveItemMan.GRP_RPG_STRENGTH:
			# @c_ref: sub_89BDEA case 50 — p3=strength bonus, p4=secondary bonus, p6=duration ms (/30 ticks)
			var str_ticks: int = maxi(int(p6 / 30), 1)
			st["rpg_strength_bonus"] = p3
			st["rpg_strength_aux"] = p4
			st["rpg_strength_ticks"] = maxi(int(st.get("rpg_strength_ticks", 0)), str_ticks)
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			ctx.emit_sound(150) # Wave/Itm_SuperMan_Start
			return true

		ActiveItemMan.GRP_SKILL_BOMB:
			var is_nuke: bool = (p3 == 1 or p3 == 4)
			var btype: int = 9 if is_nuke else 0
			var spow: int = MAX_POWER_LIMIT if (is_nuke or p3 == 2) else maxi(int(st["bomb_power"]) + 2, 4)
			if not try_place_bomb(slot, 0, btype, spow, 60, true):
				return false
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			return true

		ActiveItemMan.GRP_FAST_CAST:
			st["fast_cast_ticks"] = maxi(int(st.get("fast_cast_ticks", 0)), 300)
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			ctx.emit_sound(133) # Wave/Itm_ShieldFlash
			return true

		ActiveItemMan.GRP_SPECIAL_112:
			# @c_ref: sub_89BDEA (ca_part2.c:67781-67786) -> IItemUser+124
			st["special_112_ticks"] = maxi(int(p3 / 30), 1) if p3 > 0 else 150
			belt.consume_slot(belt_idx, 1)
			_sync_belt_to_bomber(slot)
			return true

		_:
			return false


func _step_active_items() -> void:
	if monster_stop_ticks > 0:
		monster_stop_ticks -= 1
	if scanner_ticks > 0:
		scanner_ticks -= 1
		_apply_scanner_peek()

	for i in range(bombers.size()):
		var b: GOBomber = bombers[i]
		var st: Dictionary = bomber_stats[i]
		# Sync slow_curse / speed_boost booleans from buff_timers.
		b.slow_curse_active = int(b.buff_timers.get("slow_curse", 0)) > 0
		b.speed_boost_active = int(b.buff_timers.get("speed_boost", 0)) > 0
		if int(st.get("fast_cast_ticks", 0)) > 0:
			st["fast_cast_ticks"] = int(st["fast_cast_ticks"]) - 1
		if int(st.get("rpg_strength_ticks", 0)) > 0:
			st["rpg_strength_ticks"] = int(st["rpg_strength_ticks"]) - 1
			if int(st["rpg_strength_ticks"]) <= 0:
				st["rpg_strength_bonus"] = 0
				st["rpg_strength_aux"] = 0
		if int(st.get("fake_hedgehog_ticks", 0)) > 0:
			st["fake_hedgehog_ticks"] = int(st["fake_hedgehog_ticks"]) - 1
		if int(st.get("super_hedgehog_ticks", 0)) > 0:
			st["super_hedgehog_ticks"] = int(st["super_hedgehog_ticks"]) - 1
		if b is GOHedgehogBomber:
			var hh_b: GOHedgehogBomber = b as GOHedgehogBomber
			var want_hh: bool = int(st.get("fake_hedgehog_ticks", 0)) > 0 or int(st.get("super_hedgehog_ticks", 0)) > 0
			if hh_b.is_hedgehog_form_active() != want_hh:
				hh_b.set_hedgehog_transformed(want_hh)
		if int(st.get("special_112_ticks", 0)) > 0:
			st["special_112_ticks"] = int(st["special_112_ticks"]) - 1
		# Step temporary Ginseng buff and restore original stats when expired.
		var g_rem: int = int(st.get("ginseng_ticks", 0))
		if g_rem > 0:
			g_rem -= 1
			st["ginseng_ticks"] = g_rem
			# sub_574B6B (0x00574BBC..0x00574C17): play SFX 223 when entering State 2 (remaining <= 66 ticks).
			if g_rem == 66 and not b.is_dead and not b.is_trapped:
				ctx.emit_sound(223) # Wave/Itm_Ginseng_End
			if g_rem <= 0:
				var b_init: int = int(st.get("init_bombs", DEFAULT_MAX_BOMBS))
				var b_cap: int = int(st.get("max_bombs_cap", MAX_BOMB_LIMIT))
				var p_init: int = int(st.get("init_power", DEFAULT_BOMB_POWER))
				var p_cap: int = int(st.get("max_power_cap", MAX_POWER_LIMIT))
				var s_init: int = int(st.get("init_speed", 4))
				st["max_bombs"] = clampi(int(st.get("ginseng_saved_bombs", b_init)), b_init, b_cap)
				st["bomb_power"] = clampi(int(st.get("ginseng_saved_power", p_init)), p_init, p_cap)
				b.base_speed = clampi(int(st.get("ginseng_saved_speed", s_init)), s_init, b.speed_cap)
				if b.ginseng_effect != null:
					b.ginseng_effect.deactivate()
				if not b.is_dead:
					_spawn_simple_fx(b.pos_x, b.pos_y, "Item/GinsengEffectOff", 22, 0)

	# Step active CloneBomber decoys and prune expired/popped clones.
	var next_clones: Array[GOCloneBomber] = []
	for cb: GOCloneBomber in clone_bombers:
		if cb != null and cb.step_clone():
			next_clones.append(cb)
	clone_bombers = next_clones

	# Step flying Darts & Javelins (Groups 21, 55).
	var next_darts: Array[Dictionary] = []
	for d_rec: Dictionary in active_darts:
		var dobj: GODart = d_rec.get("obj", null) as GODart
		if dobj == null or not dobj.is_valid:
			continue
		var owner_s: int = int(d_rec.get("owner", -1))
		var pierce: bool = bool(d_rec.get("pierce", false))
		var cell: Vector2i = dobj.step_dart(tile_grid)
		if cell.x < 0 or cell.y < 0:
			continue
		var hit: bool = false
		# 1. Hit bombs -> instant detonation.
		var b_idx: int = find_bomb_at_cell(cell.x, cell.y)
		if b_idx >= 0 and bombs[b_idx].is_valid:
			bombs[b_idx].detonation_pending = true
			hit = true
		# 2. Hit trapped enemy bombers -> instant pop; Javelin can also pop normal shields/mounts.
		for j in range(bombers.size()):
			if j == owner_s:
				continue
			var tgt: GOBomber = bombers[j]
			if tgt.is_dead:
				continue
			var tc: Vector2i = tgt.get_grid_cell()
			if tc.x == cell.x and tc.y == cell.y:
				if tgt.is_trapped:
					_kill_bomber(j)
					hit = true
				elif pierce and tgt.is_mounted_ship:
					dismount_ship(j)
					hit = true
		# 3. Hit PvE monsters -> deal 1 damage.
		if monster_component.enabled:
			var mk: int = monster_component.apply_blast_at_cell(cell.x, cell.y, 1)
			if mk > 0:
				hit = true
		if hit and not pierce:
			dobj.set_valid(false)
			continue
		if dobj.is_valid:
			next_darts.append(d_rec)
	active_darts = next_darts

	# Step deployable traps (Group 11: Bond/Slow Web, Clamp Trap, Banana Slip, Pushpin Pop).
	var next_traps: Array[Dictionary] = []
	for t_rec: Dictionary in active_traps:
		var tobj: GOObstacleTrap = t_rec.get("obj", null) as GOObstacleTrap
		if tobj == null or not tobj.is_valid:
			continue
		tobj.step_trap()
		if not tobj.is_valid:
			continue
		var ttl: int = int(t_rec.get("ttl_ticks", 0)) - 1
		if ttl <= 0:
			tobj.set_valid(false)
			continue
		t_rec["ttl_ticks"] = ttl
		if bool(t_rec.get("destroying", false)) or not tobj.armed:
			next_traps.append(t_rec)
			continue
		var grace: int = int(t_rec.get("grace_ticks", 0))
		if grace > 0:
			t_rec["grace_ticks"] = grace - 1
		var owner_s: int = int(t_rec.get("owner", -1))
		var subtype: int = int(t_rec.get("subtype", ActiveItemMan.TRAP_CLAMP_LOCK))
		var t_col: int = int(t_rec.get("col", 0))
		var t_row: int = int(t_rec.get("row", 0))
		var consumed: bool = false
		for j in range(bombers.size()):
			if j == owner_s and grace > 0:
				continue
			var tgt: GOBomber = bombers[j]
			if tgt.is_dead:
				continue
			var tc: Vector2i = tgt.get_grid_cell()
			if tc.x != t_col or tc.y != t_row:
				continue
			if subtype == ActiveItemMan.TRAP_PUSHPIN_POP:
				# @c_ref: ca_part2.c:66890/67215 (sub_89B145/sub_89B623) — PushpinGround (overlay_type=4) ignores bombers; bombs trigger it.
				continue
			elif tgt.is_trapped:
				continue
			elif subtype == ActiveItemMan.TRAP_BOND_SLOW:
				tgt.buff_timers["slow_curse"] = 180
				tgt.slow_curse_active = true
				tgt.play_action_state(GOBomber.STATE_FAINT, 18) # Stumble/dizzy reaction when stepping into web
				_spawn_simple_fx(tgt.pos_x, tgt.pos_y, "Item/BlackDevilEffect", 24)
				ctx.emit_sound(60) # Wave/Itm_GreenDevil
				consumed = true
				break
			elif subtype == ActiveItemMan.TRAP_CLAMP_LOCK:
				_spawn_simple_fx(tgt.pos_x, tgt.pos_y, "Game/RPG_SkillHitStun", 18)
				if int(tgt.buff_timers.get("shield", 0)) <= 0 and int(tgt.buff_timers.get("team_shield", 0)) <= 0 and tgt.invuln_timer <= 0:
					if tgt.is_mounted_ship:
						dismount_ship(j)
					else:
						_trap_bomber_in_bubble(j)
				consumed = true
				break
			elif subtype == ActiveItemMan.TRAP_BANANA_SLIP:
				var sdir: int = clampi(tgt.get_mount_dir(), 0, 3)
				var sdelta: Vector2i = GOBomb.BOMB_DIR_DELTAS[sdir]
				var dest: Vector2i = tc
				for step in range(1, 3):
					var cand: Vector2i = tc + sdelta * step
					if tile_grid.is_in_bounds(cand.x, cand.y) and not tile_grid.is_blocked(cand.x, cand.y, true):
						dest = cand
					else:
						break
				if dest != tc:
					var anc: Vector2i = TileGrid.grid_to_pixel_anchor(dest.x, dest.y)
					tgt.clamp_pos_and_set_bound(anc.x, anc.y, tile_grid.rows)
				var slip_state: int = (GOBomber.STATE_SLIDE_RIDE_BASE + sdir) if tgt.is_mounted_ship else (GOBomber.STATE_SLIDE_BASE + sdir)
				tgt.play_action_state(slip_state, 18) # 27..30 Slide or 39..42 Slide Ride
				_spawn_simple_fx(tgt.pos_x, tgt.pos_y, "Effect/SnowDust", 16)
				ctx.emit_sound(166) # Wave/Itm_UseBanana
				consumed = true
				break
		if consumed:
			tobj.set_valid(false)
			continue
		next_traps.append(t_rec)
	active_traps = next_traps


func _init_local_pet_and_cosmetics() -> void:
	if bombers.is_empty():
		return
	var player: GOBomber = bombers[0]
	var pet_items: Array[UserItem] = ctx.item_inventory.get_items_in_bag(ItemBagMapper.BAG_PET)
	for pit: UserItem in pet_items:
		if pit.equipped:
			local_pet = GOPet.new()
			local_pet.pet_id = pit.item_id
			local_pet.owner = player
			local_pet.owner_slot = 0
			local_pet.bind_template(CosmeticRegistry.get_pet_template_for_item(pit.item_id), -1, [])
			local_pet.bind_map(tile_grid)
			var cell: Vector2i = player.get_grid_cell()
			var pet_cell: Vector2i = cell
			if tile_grid != null:
				for d: Vector2i in GOBomb.BOMB_DIR_DELTAS:
					var cand: Vector2i = cell + d
					if tile_grid.is_in_bounds(cand.x, cand.y) and not tile_grid.is_blocked(cand.x, cand.y, true):
						pet_cell = cand
						break
			local_pet.teleport_to_grid(pet_cell.x, pet_cell.y)
			local_pet.set_valid(true)
			local_pet.sync_last_update_pos()
			local_pet.set_state_and_reset(8) # 08 StopDown
			local_pet_ai = PetAIFollowOwner.new(PetOwnerPlayer.new(player), 4)
			local_pet.behavior_proxy = local_pet_ai
			break
	var p1_loadout: Dictionary = ctx.get_active_cosmetic_loadout(player.char_id)
	player.apply_cosmetic_loadout(p1_loadout)
	_populate_deco_set_for_bomber(local_avatar_decos, player, p1_loadout)
	avatar_decos_by_slot[0] = local_avatar_decos

	if is_two_player_match() and bombers.size() > 1:
		var p2: GOBomber = bombers[1]
		var p2_loadout: Dictionary = ctx.get_p2_cosmetic_loadout()
		if int(p2_loadout.get("char_id", -1)) == p2.char_id:
			p2.apply_cosmetic_loadout(p2_loadout)
			var p2_set := GOCharDecoratorSet.new()
			_populate_deco_set_for_bomber(p2_set, p2, p2_loadout)
			avatar_decos_by_slot[1] = p2_set


func _populate_deco_set_for_bomber(dset: GOCharDecoratorSet, b: GOBomber, loadout: Dictionary) -> void:
	if dset == null or b == null or loadout.is_empty():
		return
	for deco_key in ["accessory", "effect"]:
		var dspec: Dictionary = loadout.get(deco_key, {}) as Dictionary
		if not dspec.is_empty():
			var dtpl: String = str(dspec.get("resolved_template", dspec.get("template", "")))
			var is_dir: bool = (deco_key == "accessory")
			var follower := GOCharDecoratorFollower.new(int(dspec.get("item_id", -1)), 2, dtpl, is_dir)
			follower.set_draw_z_bias(-2)
			dset.add_decorator(follower)
	var eff_d: Dictionary = loadout.get("effect", {}) as Dictionary
	if not eff_d.is_empty():
		var ftpl: String = str(eff_d.get("resolved_template", eff_d.get("template", "")))
		if not ftpl.is_empty():
			b.attach_bomber_effect(ftpl, true)


func _step_local_pet_and_cosmetics() -> void:
	if bombers.is_empty():
		return
	var player: GOBomber = bombers[0]
	for slot_key in avatar_decos_by_slot.keys():
		var s_idx: int = int(slot_key)
		if s_idx >= 0 and s_idx < bombers.size():
			var dset: GOCharDecoratorSet = avatar_decos_by_slot[slot_key] as GOCharDecoratorSet
			if dset != null:
				dset.update_for_bomber(bombers[s_idx])
	local_pet_save_fx.step_effect()
	if local_pet == null:
		return
	local_pet_helper.step_timers()
	local_pet.step_anim()
	if player.is_trapped and not player.is_dead and local_pet_helper.can_trigger_rescue():
		local_pet_helper.consume_rescue(300)
		player.trap_bubble_state = -1
		bomber_stats[0]["trap_timer"] = 0
		player.invuln_timer = 20
		player.move_dir = GOBomberBase.DIR_DOWN
		player.play_action_state(GOBomber.STATE_RELEASE, 16)
		if bubbles.has(0):
			(bubbles[0] as GOBubble).begin_rescue_anim(player.pos_x, player.pos_y)
		local_pet_save_fx.trigger_on_owner(0, player.pos_x, player.pos_y, 24)
		ctx.emit_sound(128) # Wave/Cha_Release


func _init_special_mode() -> void:
	var mid_c: int = int(tile_grid.cols / 2)
	var mid_r: int = int(tile_grid.rows / 2)
	match ctx.selected_game_mode:
		GameplayEnums.EGameMode.MODE_ZOMBIE:
			zombie_component.init_mode(bombers, 1 if bombers.size() > 1 else 0)
			_sync_special_mode_character_forms()
		GameplayEnums.EGameMode.MODE_IAM_BOSS:
			# @c_ref: CIamBossComponent::sub_4A9860 (Packet 173 sub_op 3) + CGameStage case 173 role/HP sync.
			if not iam_boss_component.role_assigned_by_server:
				iam_boss_component.init_mode(bombers, 1 if bombers.size() > 1 else 0, 10)
			_sync_special_mode_character_forms()
			if iam_boss_component.boss_slot >= 0 and iam_boss_component.boss_slot < bombers.size():
				var boss_b: GOBomber = bombers[iam_boss_component.boss_slot]
				_spawn_simple_fx(boss_b.pos_x, boss_b.pos_y, "IamBoss/B01-Effect-Transform", 24)
		GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT:
			snowball_component.enabled = true
		GameplayEnums.EGameMode.MODE_CAPTAIN:
			var blue_cap: int = 1 if bombers.size() > 1 else 0
			captain_component.assign_captains(0, blue_cap)
			for b_cap: GOBomber in bombers:
				if b_cap is GOCaptainBomber:
					var cap_obj: GOCaptainBomber = b_cap as GOCaptainBomber
					cap_obj.is_captain = (cap_obj.player_slot == captain_component.red_captain_slot or cap_obj.player_slot == captain_component.blue_captain_slot)
					cap_obj.crown_effect_visible = cap_obj.is_captain
		GameplayEnums.EGameMode.MODE_TIME_BOMB:
			_timebomb_active = true
			if timebomb_component == null:
				timebomb_component = TimebombComponent.new()
			timebomb_component.local_slot = 0
			for slot_idx in range(bombers.size()):
				timebomb_component.register_bomber(slot_idx, bombers[slot_idx])
			timebomb_component.set_state(TimebombState.STATE_DETERMINING, game_context.get_remaining_ms())
		GameplayEnums.EGameMode.MODE_GOLD_FLAG:
			gold_flag_component.init_flag(Vector2i(mid_c, mid_r))
		GameplayEnums.EGameMode.MODE_SURVIVAL:
			survival_component.enabled = true
		GameplayEnums.EGameMode.MODE_HEDGEHOG:
			hedgehog_component.init_mode(bomber_stats)
		GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT:
			confused_fight_component.enabled = true
		GameplayEnums.EGameMode.MODE_MONSTER:
			# @c_ref: CStageClearComponent::sub_7563FC (ca_part1.c:696305-696373), stage_idx & is_final_stage from fxdynmapinfo.json
			stage_clear_component.init_stage_clear(match_map_theme_id, false, current_stage_idx, is_final_stage)
			monster_component = stage_clear_component
		GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
			# @c_ref: CMonSeason2Component::sub_7DB74D (ca_part1.c:816557-816610) & sub_7DB4ED (CMonSeasonBossHP bind)
			var eff_s2_type: int = match_map_theme_id if GameStage.is_mon_season2_theme(match_map_theme_id) else MonSeason2Component.STAGE_TYPE_113
			mon_s2_component.init_mon_season2(is_final_stage, eff_s2_type, false, bombers.size())
			mon_s2_component.bind_map_script_and_boss_hp(stage_play_map, game_context)
			monster_component = mon_s2_component
		GameplayEnums.EGameMode.MODE_RPG:
			monster_component.init_stage(3)
		GameplayEnums.EGameMode.MODE_PRACTICE:
			var practice_humans: int = 2 if is_two_player_match() else 1
			for hslot in range(mini(practice_humans, bomber_stats.size())):
				bomber_stats[hslot]["max_bombs"] = 3
				bomber_stats[hslot]["bomb_power"] = 3
				give_active_item(hslot, AssetEnums.EItemCode.ITEM_NIDDLE, 3)
				give_active_item(hslot, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG, 2)
				give_active_item(hslot, AssetEnums.EItemCode.ITEM_SPRING, 3)
				give_active_item(hslot, AssetEnums.EItemCode.ITEM_DART, 3)
				give_active_item(hslot, AssetEnums.EItemCode.ITEM_BOND, 3)
				give_active_item(hslot, AssetEnums.EItemCode.ITEM_RADIO_BOMB, 3)

	if ctx.selected_game_mode != GameplayEnums.EGameMode.MODE_PRACTICE:
		var eff_belt_p1: Array[Dictionary] = ctx.build_effective_starter_belt_for_slot(0)
		if not eff_belt_p1.is_empty() and not item_belts.is_empty():
			for entry: Dictionary in eff_belt_p1:
				var ic: int = int(entry.get("item_code", 0))
				var cnt: int = maxi(int(entry.get("count", 1)), 1)
				if ic > 0:
					give_active_item(0, ic, cnt)
		if is_two_player_match() and item_belts.size() > 1:
			var eff_belt_p2: Array[Dictionary] = ctx.build_effective_starter_belt_for_slot(1)
			for entry2: Dictionary in eff_belt_p2:
				var ic2: int = int(entry2.get("item_code", 0))
				var cnt2: int = maxi(int(entry2.get("count", 1)), 1)
				if ic2 > 0:
					give_active_item(1, ic2, cnt2)


func _clear_cell_for_spawn(col: int, row: int) -> void:
	_remove_box_for_spawn(col, row)


func _apply_bomber_character_transform(slot: int, new_char_id: int) -> void:
	if slot < 0 or slot >= bombers.size():
		return
	var b: GOBomber = bombers[slot]
	if b == null:
		return
	var target_tpl: String = CharacterCatalog.get_template_name(new_char_id)
	if b.char_id == new_char_id and b.template_name == target_tpl:
		return
	b.set_char_id_and_avatar(new_char_id, b.team_color)
	b.bind_template(target_tpl, -1, [])
	var cstats: Dictionary = _get_char_base_stats(new_char_id)
	var s_init: int = int(cstats.get("speed_init", b.base_speed))
	var s_max: int = int(cstats.get("speed_max", b.speed_cap))
	var b_init: int = int(cstats.get("bombs_init", 1))
	var b_max: int = int(cstats.get("bombs_max", 8))
	var p_init: int = int(cstats.get("power_init", 1))
	var p_max: int = int(cstats.get("power_max", 7))
	b.speed_cap = maxi(b.speed_cap, s_max)
	b.base_speed = clampi(maxi(b.base_speed, s_init), 1, b.speed_cap)
	if slot < bomber_stats.size():
		var st: Dictionary = bomber_stats[slot]
		st["max_bombs_cap"] = maxi(int(st.get("max_bombs_cap", b_max)), b_max)
		st["max_bombs"] = clampi(maxi(int(st.get("max_bombs", b_init)), b_init), 1, int(st["max_bombs_cap"]))
		st["max_power_cap"] = maxi(int(st.get("max_power_cap", p_max)), p_max)
		st["bomb_power"] = clampi(maxi(int(st.get("bomb_power", p_init)), p_init), 1, int(st["max_power_cap"]))


func _sync_special_mode_character_forms() -> void:
	if zombie_component.enabled:
		for i in range(bombers.size()):
			if zombie_component.is_zombie(i):
				_apply_bomber_character_transform(i, CharacterCatalog.CHAR_Z01)
	elif iam_boss_component.enabled:
		var bslot: int = iam_boss_component.boss_slot
		if bslot >= 0 and bslot < bombers.size():
			_apply_bomber_character_transform(bslot, CharacterCatalog.CHAR_B01)


func _step_special_modes() -> void:
	var mode_result: int = -1
	if zombie_component.enabled:
		mode_result = zombie_component.step_mode(bombers)
		_sync_special_mode_character_forms()
	elif gold_flag_component.enabled:
		mode_result = gold_flag_component.step_flag(bombers)
		for fslot_k in gold_flag_component.hold_ticks_by_slot.keys():
			var cur_hold: int = int(gold_flag_component.hold_ticks_by_slot[fslot_k])
			var prev_hold: int = int(_last_gold_flag_holder_slots.get(fslot_k, 0))
			if prev_hold == 0 and cur_hold > 0:
				ctx.emit_flag_fanfare({}, -1, true)
			_last_gold_flag_holder_slots[fslot_k] = cur_hold
	elif captain_component.enabled:
		mode_result = captain_component.evaluate_captains(bombers)
	elif survival_component.enabled and bombers.size() > 1:
		mode_result = survival_component.update_survival(bombers)
	elif confused_fight_component.enabled:
		confused_fight_component.step_effects()
		mode_result = confused_fight_component.evaluate_outcome(game_context.get_remaining_ms())
	elif snowball_component.enabled:
		snowball_component.step_effects()
	elif _timebomb_active:
		_step_timebomb_mode()

	if mode_result >= 0:
		_finish_special_mode_match(mode_result)


func _step_timebomb_mode() -> void:
	var rem_ms: int = game_context.get_remaining_ms()
	timebomb_component.update(rem_ms)
	if not timebomb_component.emitted_packets.is_empty():
		var pkts: Array[Dictionary] = timebomb_component.emitted_packets.duplicate()
		timebomb_component.emitted_packets.clear()
		for pkt: Dictionary in pkts:
			var sub_op: int = int(pkt.get("sub_op", -1))
			if sub_op == 2:
				var alive_slots: Array[int] = []
				for b: GOBomber in bombers:
					if b != null and not b.is_dead:
						alive_slots.append(b.player_slot)
				if not alive_slots.is_empty():
					var picked: int = alive_slots[_next_rand(alive_slots.size())]
					timebomb_component.set_holder_slot(picked)
					timebomb_component.set_state(TimebombState.STATE_DETERMINED, rem_ms)
			elif sub_op == 5:
				var cand: int = int(pkt.get("payload", -1))
				if cand >= 0 and timebomb_component.cur_state is TimebombDetermined:
					(timebomb_component.cur_state as TimebombDetermined).set_holder(cand, rem_ms)
	var alive_count: int = 0
	var need_respin: bool = false
	for b: GOBomber in bombers:
		if b == null:
			continue
		if not b.is_dead:
			alive_count += 1
		if b is GOTimebombBomber:
			var tb: GOTimebombBomber = b as GOTimebombBomber
			tb.update_timebomb_phase(rem_ms)
			if tb.tb_phase == GOTimebombBomber.PHASE_PASSABLE or tb.tb_phase == GOTimebombBomber.PHASE_WARNING:
				for ob: GOBomber in bombers:
					if ob != null and ob != tb and not ob.is_dead and tb.can_pass_timebomb_to(ob):
						if timebomb_component.cur_state is TimebombDetermined:
							(timebomb_component.cur_state as TimebombDetermined).set_holder(ob.player_slot, rem_ms)
						else:
							tb.clear_timebomb()
							if ob is GOTimebombBomber:
								(ob as GOTimebombBomber).acquire_timebomb(rem_ms)
						break
			for ev: Dictionary in tb.emitted_events:
				if str(ev.get("type", "")) == "timebomb_detonate":
					if not tb.is_dead:
						_kill_bomber(tb.player_slot)
						need_respin = true
	if need_respin and alive_count > 1:
		timebomb_component.set_state(TimebombState.STATE_DETERMINING, rem_ms)


func _finish_special_mode_match(result: int, reason: String = "mode_rule") -> void:
	_finalize_match(result, reason)


func _count_team_survivors() -> Dictionary:
	if bombers.is_empty():
		return {"allies": 0, "enemies": 0}
	var player: GOBomber = bombers[0]
	var has_distinct_teams: bool = false
	for i in range(1, bombers.size()):
		if bombers[i].team_color != player.team_color:
			has_distinct_teams = true
			break
	var allies_alive: int = 0
	var enemies_alive: int = 0
	if has_distinct_teams:
		for b: GOBomber in bombers:
			if b.is_dead:
				continue
			if b.team_color == player.team_color:
				allies_alive += 1
			else:
				enemies_alive += 1
	else:
		allies_alive = 0 if player.is_dead else 1
		for i in range(1, bombers.size()):
			if not bombers[i].is_dead:
				enemies_alive += 1
	return {"allies": allies_alive, "enemies": enemies_alive}


func _get_alive_distinct_teams() -> Array[int]:
	var teams: Array[int] = []
	for b: GOBomber in bombers:
		if b.is_dead:
			continue
		if not teams.has(b.team_color):
			teams.append(b.team_color)
	return teams


func _resolve_winner_metadata(result: int) -> void:
	if not is_two_player_match():
		if result == GameplayEnums.EGameResult.RESULT_WIN:
			match_winner_slot = 0
			match_winner_label = ctx.player_name
		elif result == GameplayEnums.EGameResult.RESULT_DRAW:
			match_winner_slot = -1
			match_winner_label = "HÒA NHAU"
		else:
			match_winner_slot = -1
			match_winner_label = "ĐỐI THỦ"
		return

	var p1: GOBomber = bombers[0]
	var p2: GOBomber = bombers[1]
	var coop: bool = monster_component.enabled or (p1.team_color == p2.team_color)
	if coop:
		if result == GameplayEnums.EGameResult.RESULT_WIN:
			match_winner_slot = 0
			match_winner_label = "TỔ ĐỘI 2P (%s & %s)" % [ctx.player_name, ctx.player2_name]
		elif result == GameplayEnums.EGameResult.RESULT_DRAW:
			match_winner_slot = -1
			match_winner_label = "HÒA NHAU"
		else:
			match_winner_slot = -1
			match_winner_label = "ĐỐI THỦ"
		return

	if result == GameplayEnums.EGameResult.RESULT_DRAW:
		match_winner_slot = -1
		match_winner_label = "HÒA NHAU"
		return
	var alive_teams: Array[int] = _get_alive_distinct_teams()
	if alive_teams.size() == 1:
		if alive_teams[0] == p1.team_color:
			match_winner_slot = 0
			match_winner_label = "P1 (%s)" % ctx.player_name
		elif alive_teams[0] == p2.team_color:
			match_winner_slot = 1
			match_winner_label = "P2 (%s)" % ctx.player2_name
		else:
			match_winner_slot = -1
			match_winner_label = "PHE MÁY AI"
	elif not p1.is_dead and p2.is_dead:
		match_winner_slot = 0
		match_winner_label = "P1 (%s)" % ctx.player_name
	elif p1.is_dead and not p2.is_dead:
		match_winner_slot = 1
		match_winner_label = "P2 (%s)" % ctx.player2_name
	elif result == GameplayEnums.EGameResult.RESULT_WIN:
		match_winner_slot = 0
		match_winner_label = "P1 (%s)" % ctx.player_name
	else:
		match_winner_slot = -1
		match_winner_label = "ĐỐI THỦ"


func _on_stage_timeout() -> void:
	if game_stage.round_state == StageEnums.EGameRoundState.ROUND_RESULT and game_stage.game_result >= 0:
		return
	var timeout_res: int = GameplayEnums.EGameResult.RESULT_DRAW
	if monster_component.enabled:
		timeout_res = GameplayEnums.EGameResult.RESULT_WIN if monster_component.get_alive_monster_count() == 0 else GameplayEnums.EGameResult.RESULT_LOSE
	elif confused_fight_component.enabled:
		timeout_res = confused_fight_component.evaluate_outcome(0)
	elif snowball_component.enabled:
		if snowball_component.red_score > snowball_component.blue_score:
			timeout_res = GameplayEnums.EGameResult.RESULT_WIN
		elif snowball_component.blue_score > snowball_component.red_score:
			timeout_res = GameplayEnums.EGameResult.RESULT_LOSE
		else:
			timeout_res = GameplayEnums.EGameResult.RESULT_DRAW
	elif bombers.size() <= 1:
		timeout_res = GameplayEnums.EGameResult.RESULT_DRAW
	elif is_two_player_match() and bombers[0].team_color != bombers[1].team_color:
		var alive_teams: Array[int] = _get_alive_distinct_teams()
		if alive_teams.size() == 1:
			timeout_res = GameplayEnums.EGameResult.RESULT_WIN if alive_teams[0] == bombers[0].team_color else GameplayEnums.EGameResult.RESULT_LOSE
		else:
			timeout_res = GameplayEnums.EGameResult.RESULT_DRAW
	else:
		var surv: Dictionary = _count_team_survivors()
		timeout_res = _evaluate_match_outcome(int(surv["allies"]) > 0, int(surv["enemies"]), 0)
		if timeout_res < 0:
			timeout_res = GameplayEnums.EGameResult.RESULT_DRAW
	_finalize_match(timeout_res, "timeout")


# Local-server event record helper (distinct from CGameEvent Event Manager entry).
static func _make_match_event(ev_type: String, actor_slot: int, target_slot: int, payload: Dictionary, tick_index: int) -> Dictionary:
	return {
		"type": ev_type,
		"actor_slot": actor_slot,
		"target_slot": target_slot,
		"payload": payload.duplicate(true),
		"tick": tick_index,
	}


# TODO_VERIFY: exact match win/lose/draw resolution is server-authoritative in ca.exe (no server binary).
static func _evaluate_match_outcome(local_alive: bool, enemies_alive: int, remaining_ms: int) -> int:
	if not local_alive and enemies_alive <= 0:
		return GameplayEnums.EGameResult.RESULT_DRAW
	if not local_alive:
		return GameplayEnums.EGameResult.RESULT_LOSE
	if enemies_alive <= 0:
		return GameplayEnums.EGameResult.RESULT_WIN
	if remaining_ms <= 0:
		return GameplayEnums.EGameResult.RESULT_DRAW
	return -1


# TODO_VERIFY: exact EXP/Lucci reward calculation is server-authoritative in ca.exe (copied from a4 in sub_6FEB99).
static func _compute_local_server_rewards(
	p_result: int,
	p_kills: int,
	p_rescues: int,
	bonus_multiplier: float,
	exp_multiplier_override: float
) -> Dictionary:
	var kill_count: int = maxi(p_kills, 0)
	var rescue_count: int = maxi(p_rescues, 0)
	var mult_lucci: float = maxf(bonus_multiplier, 1.0)
	var mult_exp: float = maxf(exp_multiplier_override if exp_multiplier_override > 0.0 else mult_lucci, 1.0)
	var base_exp: int = 25
	var base_lucci: int = 30
	match p_result:
		GameplayEnums.EGameResult.RESULT_WIN:
			base_exp = 100
			base_lucci = 120
		GameplayEnums.EGameResult.RESULT_DRAW:
			base_exp = 45
			base_lucci = 50
	var raw_kill_exp: int = kill_count * 25 + rescue_count * 15
	var raw_kill_lucci: int = kill_count * 30 + rescue_count * 20
	var bonus_exp: int = maxi(int(round(float(base_exp + raw_kill_exp) * mult_exp)) - base_exp, 0) if mult_exp > 1.0 else raw_kill_exp
	var bonus_lucci: int = maxi(int(round(float(base_lucci + raw_kill_lucci) * mult_lucci)) - base_lucci, 0) if mult_lucci > 1.0 else raw_kill_lucci
	return {
		"result": p_result,
		"base_exp": base_exp,
		"bonus_exp": bonus_exp,
		"base_lucci": base_lucci,
		"bonus_lucci": bonus_lucci,
		"total_exp": base_exp + bonus_exp,
		"total_lucci": base_lucci + bonus_lucci,
		"kills": kill_count,
		"rescues": rescue_count,
		"lucci_mult": mult_lucci,
		"exp_mult": mult_exp,
	}


func _finalize_match(result: int, reason: String = "eliminate") -> void:
	if game_stage.round_state == StageEnums.EGameRoundState.ROUND_RESULT and game_stage.game_result >= 0:
		return
	match_end_reason = reason
	_resolve_winner_metadata(result)
	var player: GOBomber = bombers[0] if not bombers.is_empty() else null
	if is_two_player_match():
		var p1: GOBomber = bombers[0]
		var p2: GOBomber = bombers[1]
		var winning_team: int = -1
		if match_winner_slot == 0:
			winning_team = p1.team_color
		elif match_winner_slot == 1:
			winning_team = p2.team_color
		for b: GOBomber in bombers:
			if b.is_dead or b.is_trapped:
				continue
			if winning_team >= 0 and b.team_color == winning_team:
				b.play_action_state(GOBomber.STATE_HURRAH, 204)
			elif result != GameplayEnums.EGameResult.RESULT_DRAW:
				b.play_action_state(GOBomber.STATE_FAINT, 85)
	elif player != null and not player.is_dead and not player.is_trapped:
		if result == GameplayEnums.EGameResult.RESULT_WIN:
			player.play_action_state(GOBomber.STATE_HURRAH, 204) # 03 = Hurrah
		elif result == GameplayEnums.EGameResult.RESULT_LOSE:
			player.play_action_state(GOBomber.STATE_FAINT, 85) # 02 = Faint

	var pslot: GameSessionSlot = game_context.get_slot(0)
	var kills: int = pslot.kills if pslot != null else 0
	var rescues: int = pslot.rescues if pslot != null else 0
	var flawless: bool = result == GameplayEnums.EGameResult.RESULT_WIN and player != null and not player.is_dead and not player.is_trapped

	game_stage.finish_match(result)
	game_wnd.on_match_result(result, flawless)
	game_context.push_event(_make_match_event(
		"match_end",
		match_winner_slot,
		-1,
		{"result": result, "reason": reason, "kills": kills, "rescues": rescues, "winner_slot": match_winner_slot, "winner_label": match_winner_label},
		sim_tick_index
	))

	var priv_sum: Dictionary = ctx.get_privilege_summary()
	var event_mult: float = ctx.event_mgr.get_total_lucci_multiplier() if ctx.event_mgr != null else 1.0
	var lucci_mult: float = event_mult * float(priv_sum.get("lucci_mult", 1.0))
	var exp_mult: float = float(priv_sum.get("exp_mult", 1.0))
	var reward_totals: Dictionary = _compute_local_server_rewards(result, kills, rescues, lucci_mult, exp_mult)
	var server_reward_doc: Dictionary = {
		"result_code": result,
		"result_sub_code": 0,
		"player_count": 2 if is_two_player_match() else 1,
		"server_rewards": [reward_totals],
	}
	result_reward_dlg = GameResultRewardDlg.new(0, server_reward_doc)
	result_reward_dlg.open_reward_dialog()
	var total_exp: int = int(reward_totals.get("total_exp", 0))
	var total_lucci: int = int(reward_totals.get("total_lucci", 0))

	if AIBattleClientUtil.is_ai_battle_mode(game_stage.game_mode):
		mon_s2_result_dlg = null
		var prev_tier: int = ai_battle_component.stage_level
		var next_tier: int = ai_battle_component.on_round_finished(result == GameplayEnums.EGameResult.RESULT_WIN)
		ctx.ai_battle_tier = next_tier
		if next_tier != prev_tier:
			for i_lv: int in range(ctx.ai_slot_levels.size()):
				ctx.ai_slot_levels[i_lv] = next_tier
		ai_battle_result_dlg = DlgAIBattleResult.new()
		ai_battle_result_dlg.show_result(result, prev_tier, kills, next_tier > prev_tier)
		if lucci_mult > 1.0:
			ai_battle_result_dlg.reward_lucci = int(round(float(ai_battle_result_dlg.reward_lucci) * lucci_mult))
		total_lucci = ai_battle_result_dlg.reward_lucci
		last_reward_summary = ai_battle_result_dlg.get_summary()
		last_reward_summary["total_exp"] = total_exp
		last_reward_summary["total_lucci"] = total_lucci
		last_reward_summary["next_tier"] = next_tier
		last_reward_summary["reason"] = reason
		last_reward_summary["dialog_class"] = "CDlgAIBattleResult"
	elif match_map_theme_id == StageClearComponent.LONG_TIME_MAP_TYPE:
		# @c_ref: CStageClearComponent::sub_75718C (ca_part1.c:697014-697170) -> CDlgAntarcticResult (sub_64F64A) + CDlgAntarcticDailyRecord (sub_64E7DE)
		ai_battle_result_dlg = null
		mon_s2_result_dlg = null
		var elapsed_ms: int = maxi(0, game_context.time_limit_ms - game_context.get_remaining_ms())
		var p_records: Array[Dictionary] = [{
			"slot": 0,
			"player_name": ctx.player_name,
			"clear_time_ms": elapsed_ms,
			"cleared": result == GameplayEnums.EGameResult.RESULT_WIN,
		}]
		antarctic_result_dlg = DlgAntarcticResult.new()
		antarctic_result_dlg.set_result(result == GameplayEnums.EGameResult.RESULT_WIN, total_lucci, elapsed_ms, total_exp, p_records)
		antarctic_daily_record_dlg = DlgAntarcticDailyRecord.new()
		if result == GameplayEnums.EGameResult.RESULT_WIN:
			antarctic_daily_record_dlg.record_local_clear(ctx.player_name, elapsed_ms)
		last_reward_summary = reward_totals.duplicate()
		last_reward_summary["clear_time_ms"] = elapsed_ms
		last_reward_summary["time_text"] = antarctic_result_dlg.get_formatted_clear_time()
		last_reward_summary["reason"] = reason
		last_reward_summary["dialog_class"] = "CDlgAntarcticResult"
		game_stage.mode_result_dlg = antarctic_result_dlg
	elif game_stage.game_mode == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2 or GameStage.is_mon_season2_theme(match_map_theme_id):
		# @c_ref: CGameStage::sub_7190C6 (ca_part1.c:643385-643912 / code_0321.c) -> CMonSeason2ResultDlg (sub_524976)
		ai_battle_result_dlg = null
		antarctic_result_dlg = null
		antarctic_daily_record_dlg = null
		mon_s2_result_dlg = MonSeason2ResultDlg.new()
		last_reward_summary = reward_totals.duplicate()
		last_reward_summary["reason"] = reason
		last_reward_summary["dialog_class"] = "CMonSeason2ResultDlg"
		mon_s2_result_dlg.apply_result(last_reward_summary)
		game_stage.mode_result_dlg = mon_s2_result_dlg
	else:
		ai_battle_result_dlg = null
		mon_s2_result_dlg = null
		antarctic_result_dlg = null
		antarctic_daily_record_dlg = null
		last_reward_summary = reward_totals.duplicate()
		last_reward_summary["reason"] = reason
		last_reward_summary["dialog_class"] = "CGameResultRewardDlg"
	last_reward_summary["lucci_mult"] = lucci_mult
	last_reward_summary["exp_mult"] = exp_mult
	last_reward_summary["privilege_tags"] = priv_sum.get("tags", [])

	game_context.match_finished = true
	game_stage.result_reward_dlg = result_reward_dlg
	if game_stage.result_document != null:
		var doc_rows: Array[Dictionary] = []
		var doc_win_team: int = -1
		if match_winner_slot >= 0 and match_winner_slot < bombers.size() and bombers[match_winner_slot] != null:
			doc_win_team = bombers[match_winner_slot].team_color
		for bi in range(bombers.size()):
			var bb: GOBomber = bombers[bi]
			var s_slot: GameSessionSlot = game_context.get_slot(bi)
			doc_rows.append({
				"slot": bi,
				"team": bb.team_color if bb != null else -1,
				"kills": s_slot.kills if s_slot != null else 0,
				"rescues": s_slot.rescues if s_slot != null else 0,
				"dead": bb.is_dead if bb != null else false,
				"trapped": bb.is_trapped if bb != null else false,
			})
		game_stage.result_document.populate_result(doc_rows, doc_win_team)

	if game_stage.game_mode == GameplayEnums.EGameMode.MODE_LADDER and ctx.ladder_man != null:
		ctx.ladder_man.record_player_result(ctx.player_name, result)

	ctx.on_match_completed(result, total_exp, total_lucci)
	if result == GameplayEnums.EGameResult.RESULT_WIN or (is_two_player_match() and match_winner_slot == 1):
		# StageClear plays only 173 (after stopping BGM) via GOAllClearGlyph/GOStageClearGlyph (IDA sub_587BE4).
		if monster_component != stage_clear_component or stage_clear_component == null:
			ctx.emit_sound(173) # Wave/Ntc_Win (sub_BF8CAF 0xAD)
	elif result == GameplayEnums.EGameResult.RESULT_LOSE:
		ctx.emit_sound(78) # Wave/Ntc_Lose (sub_BF8CAF 0x4E)
	else:
		ctx.emit_sound(413 + (_next_rand(2) % 2)) # Wave/Ntc_Draw1..2


func _check_match_result() -> void:
	if game_stage.round_state == StageEnums.EGameRoundState.ROUND_RESULT:
		return
	if bombers.is_empty():
		return
	var player: GOBomber = bombers[0]
	if monster_component.enabled:
		if use_mock_boss_server and mock_boss_server != null and mock_boss_server.is_busy():
			return
		var all_humans_dead: bool = player.is_dead and (not is_two_player_match() or bombers[1].is_dead)
		if all_humans_dead:
			if use_mock_boss_server and mock_boss_server != null:
				mock_boss_server.on_all_humans_dead(self)
			else:
				_finalize_match(GameplayEnums.EGameResult.RESULT_LOSE, "boss_fail")
		elif monster_component.get_alive_monster_count() == 0 and (not monster_component.monsters.is_empty() or monster_component.defeated_count > 0):
			for bm_wait: GONpcObject in monster_component.monsters:
				if bm_wait != null and bm_wait.is_valid and bm_wait.is_boss and (bm_wait.state == 1 or bm_wait.state == GONpcObject.BOSS_STATE_LOCK_IN):
					return
			if horde_challenge_pending:
				return
			if use_mock_boss_server and mock_boss_server != null:
				mock_boss_server.on_stage_monsters_cleared(self)
				return
			var next_info: Dictionary = dyn_map_db.get_next_stage_map(map_name) if dyn_map_db != null else {}
			var next_code: String = str(next_info.get("map_code", ""))
			if not next_code.is_empty():
				var next_id: int = int(next_info.get("map_id", 0))
				var stage_no_1based: int = current_stage_idx + 1
				var is_horde_map: bool = ("horde" in map_name.to_lower()) or match_map_theme_id == 254
				# @c_ref: CGameStage::sub_7190C6 (ca_part1.c:643881-643906): Horde popup at stage_idx + 1 == 3 || 6
				if monster_component == stage_clear_component and is_horde_map and (stage_no_1based == 3 or stage_no_1based == 6):
					horde_challenge_pending = true
					pending_next_stage_map_code = next_code
					horde_challenge_prompt_requested.emit(stage_no_1based, next_code)
					return
				handle_stage_clear_advance_packet(2, next_id, next_code)
				return
			_finalize_match(GameplayEnums.EGameResult.RESULT_WIN, "boss_clear")
		return
	if bombers.size() <= 1:
		return
	# In 2P Versus mode (P1 and P2 on different teams), keep playing until <= 1 team remains alive.
	if is_two_player_match() and bombers[0].team_color != bombers[1].team_color:
		var alive_teams: Array[int] = _get_alive_distinct_teams()
		if alive_teams.is_empty():
			_finalize_match(GameplayEnums.EGameResult.RESULT_DRAW, "eliminate")
		elif alive_teams.size() == 1:
			var win_res: int = GameplayEnums.EGameResult.RESULT_WIN if alive_teams[0] == bombers[0].team_color else GameplayEnums.EGameResult.RESULT_LOSE
			_finalize_match(win_res, "eliminate")
		return
	var surv: Dictionary = _count_team_survivors()
	var allies_alive: int = int(surv["allies"])
	var enemies_alive: int = int(surv["enemies"])
	var rem_ms: int = maxi(game_context.get_remaining_ms(), 1)
	var outcome: int = _evaluate_match_outcome(allies_alive > 0, enemies_alive, rem_ms)
	if outcome >= 0:
		_finalize_match(outcome, "eliminate")


# @orig_method: 0x0071ADEC CGameStage::OnPacket571_StageAdvance (ca_part1.c:644919-645090 / code_0322.c)
# @c_ref: Closes result dialogs, updates next_map_id via sub_71ADEC, and queues outbound Packet 140(1) via sub_71AD24.
func handle_stage_clear_advance_packet(action_code: int, next_map_id: int, explicit_map_code: String = "") -> bool:
	if action_code != 2:
		return false
	result_reward_dlg = null
	mon_s2_result_dlg = null
	antarctic_result_dlg = null
	antarctic_daily_record_dlg = null
	horde_challenge_pending = false
	var next_code: String = explicit_map_code
	if next_code.is_empty() and dyn_map_db != null and next_map_id > 0:
		var rec: Dictionary = dyn_map_db.get_map_by_id(next_map_id)
		next_code = str(rec.get("map_code", ""))
	if next_code.is_empty() and dyn_map_db != null:
		var ninfo: Dictionary = dyn_map_db.get_next_stage_map(map_name)
		next_code = str(ninfo.get("map_code", ""))
		if next_map_id <= 0:
			next_map_id = int(ninfo.get("map_id", 0))
	pending_next_stage_map_code = next_code
	pending_stage_change_effect = dyn_map_db.get_stage_change_effect(match_map_theme_id) if dyn_map_db != null else ""
	game_stage.advance_next_stage(next_map_id)
	# @c_ref: sub_71AD24 -> Packet 140(1) client->server ready ack
	outbound_boss_packets.append({
		"opcode": 140,
		"sub_op": 1,
		"next_map_id": next_map_id,
		"next_map_code": next_code,
	})
	stage_advance_requested.emit(next_code, next_map_id, pending_stage_change_effect)
	return true


# @orig_method: 0x00709D5E CGameStage::OnPacket572_StageClearFail (ca_part1.c:630895-630985 / code_0313.c)
# Sets fail flag (this+19700=1), records reason ints (this+19736, this+19740), locks bombers (sub_592ADE(b,1)),
# and plays fail anim (24, 9973) on active bombers.
func handle_stage_clear_fail_packet(payload: Dictionary = {}) -> bool:
	stage_fail_flag = true
	stage_fail_reason_a = int(payload.get("reason_a", payload.get("v34", 0)))
	stage_fail_reason_b = int(payload.get("reason_b", payload.get("v3", 0)))
	horde_challenge_pending = false
	for b: GOBomber in bombers:
		if b != null and b.is_valid and not b.is_dead:
			b.set_state_and_reset(GOBomber.STATE_FAINT)
			b.action_state_ticks = 9973
	if game_stage.round_state != StageEnums.EGameRoundState.ROUND_RESULT:
		_finalize_match(GameplayEnums.EGameResult.RESULT_LOSE, "stage_clear_fail_572")
	return true


# @orig_method: 0x007190C6 CGameStage::OnHordeChallengeChoice (ca_part1.c:643881-643906)
# choice: 3 = accept challenge (Packet 184 accept=1 & advance), 2 = cancel/dismiss (no packet), 1/0 = decline (Packet 184 accept=0 & finish)
func submit_horde_challenge_choice(choice: int) -> Dictionary:
	horde_challenge_pending = false
	if choice == 2:
		return {"sent": false, "choice": 2, "accepted": false}
	var accepted: bool = (choice == 3)
	var pkt: Dictionary = {
		"opcode": 184,
		"accept": 1 if accepted else 0,
		"stage_no": current_stage_idx + 1,
	}
	outbound_boss_packets.append(pkt)
	if accepted:
		var next_info: Dictionary = dyn_map_db.get_next_stage_map(map_name) if dyn_map_db != null else {}
		var next_code: String = str(next_info.get("map_code", pending_next_stage_map_code))
		var next_id: int = int(next_info.get("map_id", 0))
		if use_mock_boss_server and mock_boss_server != null and mock_boss_server.phase == MockBossServer.EServerPhase.WAIT_HORDE_CHOICE:
			mock_boss_server.on_horde_choice_accepted(self)
		else:
			handle_stage_clear_advance_packet(2, next_id, next_code)
	else:
		if mock_boss_server != null:
			mock_boss_server.phase = MockBossServer.EServerPhase.DONE
		_finalize_match(GameplayEnums.EGameResult.RESULT_WIN, "horde_challenge_declined")
	return {"sent": true, "choice": choice, "accepted": accepted, "packet": pkt}


# @orig_method: 0x004A9860 CIamBossComponent::SendTriggerPacket173
func trigger_iam_boss_packet_173_sub3(slot_idx: int = 0) -> Dictionary:
	if iam_boss_component == null:
		return {}
	var pkt: Dictionary = iam_boss_component.build_packet_173_sub3(slot_idx)
	outbound_boss_packets.append(pkt)
	if ctx != null:
		ctx.emit_sound(IamBossComponent.SFX_IAM_BOSS_TRIGGER)
	return pkt


# Unified Boss Mode packet dispatcher for offline/online simulation:
# 169 (CMonSeason2Component::sub_7DBE7B), 299/357/541-543 (CMonsterComponent::sub_7B66EA + CComponentAddOnMonster::sub_7C6E46),
# 340/580 (CStageClearComponent::sub_756CDA), 571 (sub_71ADEC -> 140(1)), 572 (sub_709D5E), 184 (sub_7190C6), 173 (CIamBossComponent).
func dispatch_boss_mode_packet(opcode: int, payload: Dictionary = {}) -> bool:
	match opcode:
		571:
			return handle_stage_clear_advance_packet(
				int(payload.get("action_code", payload.get("action", 2))),
				int(payload.get("next_map_id", payload.get("map_id", 0))),
				str(payload.get("next_map_code", ""))
			)
		572:
			return handle_stage_clear_fail_packet(payload)
		184:
			var res184: Dictionary = submit_horde_challenge_choice(int(payload.get("choice", 3 if bool(payload.get("accept", true)) else 1)))
			return bool(res184.get("sent", false))
		173:
			if iam_boss_component == null:
				return false
			var handled173: bool = iam_boss_component.handle_packet_173(payload, bombers)
			if handled173:
				_sync_special_mode_character_forms()
			return handled173
		169:
			if mon_s2_component == null:
				return false
			var prev_cnt: int = mon_s2_component.packet_169_fx_events.size()
			var ok169: bool = mon_s2_component.handle_monster_packet(169, payload)
			if ok169 and mon_s2_component.packet_169_fx_events.size() > prev_cnt:
				var last_ev: Dictionary = mon_s2_component.packet_169_fx_events[-1]
				var sub_case: int = int(last_ev.get("case", -1))
				if sub_case == 4 or sub_case == 5:
					if ctx != null:
						ctx.emit_sound(MonSeason2Component.SFX_RECOVERY_358)
					var fx_x: float = float(last_ev.get("x", 0))
					var fx_y: float = float(last_ev.get("y", 0))
					var slot_i: int = int(last_ev.get("slot", 0))
					if fx_x == 0.0 and fx_y == 0.0 and slot_i >= 0 and slot_i < bombers.size() and bombers[slot_i] != null:
						fx_x = bombers[slot_i].pos_x
						fx_y = bombers[slot_i].pos_y
					_spawn_simple_fx(fx_x, fx_y, MonSeason2Component.FX_RECOVERY_SPRITE, 24)
			return ok169
		299, 340, 357, 541, 542, 543, 580:
			if monster_component == null:
				return false
			var ok_mon: bool = monster_component.handle_monster_packet(opcode, payload)
			if ok_mon and opcode == 357 and ctx != null:
				ctx.emit_sound(MonsterComponent.SFX_COMBO_GLYPH)
			return ok_mon
		_:
			return false


# @c_ref: sub_89EE86 (ca_part2.c:69928-69980) — exact ItemAttr / canonical enum lookup via ActiveItemMan
static func _item_name_to_code(item_name: String) -> int:
	return ActiveItemMan.resolve_code_from_string(item_name)


static func _make_delay_frames(count: int, delay: int) -> Array:
	var arr: Array = []
	for i in range(count):
		arr.append({"index": i, "delay": delay})
	return arr


static func _fallback_pin_pillar_mask(tile_name: String) -> PackedByteArray:
	var lower: String = tile_name.to_lower()
	if "pinpillar02" in lower or "pinblock02" in lower:
		return PackedByteArray([0, 1, 0, 0])
	if "pinpillar03" in lower or "pinblock03" in lower:
		return PackedByteArray([0, 0, 1, 0])
	if "pinpillar04" in lower or "pinblock04" in lower:
		return PackedByteArray([1, 0, 0, 0])
	if "pinpillar05" in lower or "pinblock05" in lower:
		return PackedByteArray([0, 0, 0, 1])
	return PackedByteArray([1, 1, 1, 1])


func _make_default_box_states(hp: int = 1) -> Array:
	var out: Array = [{"frames": _make_delay_frames(2, 2)}] # state 0: break animation
	var intact_states: int = maxi(1, hp * 2 - 1)
	for _i in range(intact_states):
		out.append({"frames": _make_delay_frames(1, 1)})
	return out


func _get_passable_tile_rc(row: int, col: int) -> GOTilePassable:
	return passable_tiles.get(Vector2i(col, row), null) as GOTilePassable


func _destroy_passable_if_breakable(col: int, row: int) -> bool:
	# @c_ref: ca_part1.c:665774/665965/635700/635760 — CGOTilePassable with dw6==0 (!blast_gate) is destroyed (SetValid(0)).
	var cp := Vector2i(col, row)
	var pt: GOTilePassable = passable_tiles.get(cp, null) as GOTilePassable
	if pt == null or pt.blast_gate:
		return false
	pt.set_valid(false)
	passable_tiles.erase(cp)
	tile_grid.destroy_passable(col, row)
	return true


func _remove_box_for_spawn(col: int, row: int) -> void:
	if tile_grid.is_in_bounds(col, row) and tile_grid.is_box_blocked(col, row):
		tile_grid.destroy_box(col, row)
	var cp := Vector2i(col, row)
	if fixed_boxes.has(cp):
		var fb: GOTileBoxFixed = fixed_boxes[cp] as GOTileBoxFixed
		if fb != null:
			fb.set_valid(false)
		fixed_boxes.erase(cp)
	if movable_boxes.has(cp):
		var mb: GOTileMoveAbleBox = movable_boxes[cp] as GOTileMoveAbleBox
		if mb != null:
			mb.set_valid(false)
		movable_boxes.erase(cp)


func _assign_hidden_item_to_box(box: GOTileBox, slot_id: int, code: int, tpl_name: String) -> void:
	# preview_icon_id must be non-zero for SetItemPeek (sub_5BF104 / sub_5C0634); ITEM_BOMB == 0.
	box.set_hidden_item(slot_id, code, code + 1)
	box.set_meta("hidden_item_name", tpl_name)


func _preassign_hidden_box_items() -> void:
	var next_slot_id: int = 0
	var all_boxes: Array[Dictionary] = []
	for cp in fixed_boxes.keys():
		all_boxes.append({"cp": cp, "box": fixed_boxes[cp]})
	for cp in movable_boxes.keys():
		all_boxes.append({"cp": cp, "box": movable_boxes[cp]})

	for entry: Dictionary in all_boxes:
		var cp: Vector2i = entry["cp"] as Vector2i
		var box: GOTileBox = entry["box"] as GOTileBox
		if box == null or box.has_meta("hidden_item_assigned"):
			continue
		box.set_meta("hidden_item_assigned", true)

		if cell_item_map.has(cp):
			var ci: Dictionary = cell_item_map[cp]
			cell_item_map.erase(cp)
			var ci_chance: int = int(ci.get("chance", 100))
			if ci_chance >= 100 or _next_rand(100) < ci_chance:
				_assign_hidden_item_to_box(box, next_slot_id, int(ci["code"]), str(ci["name"]))
				next_slot_id += 1
			continue

		if weighted_drops.is_empty() or weighted_drops_total <= 0:
			continue
		var roll: int = _next_rand(RANDOM_ITEM_TABLE_SIZE)
		if roll >= weighted_drops_total:
			continue
		var acc: int = 0
		for wd: Dictionary in weighted_drops:
			acc += int(wd["weight"])
			if roll < acc:
				_assign_hidden_item_to_box(box, next_slot_id, int(wd["code"]), str(wd["name"]))
				next_slot_id += 1
				break


# @orig_method: 0x005A700B CGOBomber::Render fluoroscope 5x5 peek scan (sub_5BF104 / sub_5C0634)
func _apply_scanner_peek() -> void:
	if tile_grid == null or bombers.is_empty():
		return
	var b: GOBomber = bombers[0]
	if b == null or not b.is_valid or b.is_dead:
		return
	var cell: Vector2i = b.get_grid_cell()
	var c0: int = maxi(0, cell.x - 2)
	var c1: int = mini(tile_grid.cols - 1, cell.x + 2)
	var r0: int = maxi(0, cell.y - 2)
	var r1: int = mini(tile_grid.rows - 1, cell.y + 2)
	for r in range(r0, r1 + 1):
		for c in range(c0, c1 + 1):
			var cp := Vector2i(c, r)
			var fb: GOTileBoxFixed = fixed_boxes.get(cp, null) as GOTileBoxFixed
			if fb != null:
				fb.set_item_peek(true)
			else:
				var mb: GOTileMoveAbleBox = movable_boxes.get(cp, null) as GOTileMoveAbleBox
				if mb != null:
					mb.set_item_peek(true)


func _hit_box_at_cell(col: int, row: int, immediate_break: bool = false) -> bool:
	if not tile_grid.is_in_bounds(col, row) or not tile_grid.is_box_blocked(col, row):
		return false
	var cp := Vector2i(col, row)
	var box: GOTileBox = fixed_boxes.get(cp, null) as GOTileBox
	var from_fixed: bool = box != null
	if box == null:
		box = movable_boxes.get(cp, null) as GOTileBox
	if box == null:
		return tile_grid.destroy_box(col, row)
	var hit_res: int = box.hit(immediate_break)
	if hit_res == 0:
		return false
	if from_fixed:
		fixed_boxes.erase(cp)
	else:
		movable_boxes.erase(cp)
	if box.is_valid and not breaking_boxes.has(box):
		breaking_boxes.append(box)
	if box.has_meta("hidden_item_assigned"):
		if not box.spawned_items.is_empty():
			for si: Dictionary in box.spawned_items:
				var si_code: int = int(si.get("item_type_id", -1))
				if si_code < 0:
					continue
				var si_name: String = str(box.get_meta("hidden_item_name", ""))
				if si_name.is_empty():
					si_name = _resolve_item_template_name(si_code, "")
				var si_obj: GOItem = _create_field_item_obj(col, row, si_code, si_name)
				field_items.append({
					"col": col,
					"row": row,
					"item_code": si_code,
					"name": si_name,
					"obj": si_obj,
				})
			box.spawned_items.clear()
		_broken_preassigned_cells[cp] = true
	return true


func get_all_box_objects() -> Array[GOTileBox]:
	var out: Array[GOTileBox] = []
	for fb_v in fixed_boxes.values():
		var fb: GOTileBox = fb_v as GOTileBox
		if fb != null and fb.is_valid:
			out.append(fb)
	for mb_v in movable_boxes.values():
		var mb: GOTileBox = mb_v as GOTileBox
		if mb != null and mb.is_valid:
			out.append(mb)
	for bb: GOTileBox in breaking_boxes:
		if bb != null and bb.is_valid and not out.has(bb):
			out.append(bb)
	return out


func _init_special_tiles_from_grid(map_data: Dictionary) -> void:
	var portal_candidates: Array[Vector2i] = []
	for r in range(tile_grid.rows):
		for c in range(tile_grid.cols):
			var idx: int = r * tile_grid.cols + c
			var gid: int = tile_grid.ground_ids[idx]
			var oid: int = tile_grid.object_ids[idx]
			var gname: String = tile_grid.get_ground_name(c, r)
			var oname: String = tile_grid.get_object_name(c, r)
			var ginfo: Dictionary = tile_grid.ground_infos[idx] if idx < tile_grid.ground_infos.size() else {}
			var oinfo: Dictionary = tile_grid.get_object_info(c, r)
			var ttype: int = tile_grid.get_tile_type(c, r)
			var cp := Vector2i(c, r)

			if gid >= 0 or not gname.is_empty():
				var g_states: Array = ginfo.get("states", []) if ginfo.get("states", null) is Array else []
				var gw: int = maxi(1, int(ginfo.get("width_tiles", 1)))
				var gh: int = maxi(1, int(ginfo.get("height_tiles", 1)))
				var lower_g_init: String = gname.to_lower()
				var gt: GOTileGround
				# @c_ref: 0x0072E942 (ca_part1.c:662908..662998) — ground tile subclass factory
				if bool(ginfo.get("is_lap_ground", false)):
					var lap := GOTileLap.new()
					lap.init_lap(ctx, gname, r, c, gh, gw, g_states, ginfo)
					gt = lap
					if lap_tiles.is_empty():
						min_lap_checkpoint_id = lap.lap_mode
						max_lap_checkpoint_id = lap.lap_mode
					else:
						min_lap_checkpoint_id = mini(min_lap_checkpoint_id, lap.lap_mode)
						max_lap_checkpoint_id = maxi(max_lap_checkpoint_id, lap.lap_mode)
					lap_tiles.append(lap)
				elif lower_g_init.begins_with("tilesquare_ground/squaregroundgbb"):
					var gbb := GOTileGBB.new()
					gbb.init_gbb_tile(ctx, gname, r, c, gh, gw, g_states, ginfo)
					gt = gbb
					gbb_tiles[gbb.pad_index] = gbb
				elif lower_g_init.begins_with("tilerpg_ground/entrance01") or lower_g_init.begins_with("tilerpg_ground/entrance02"):
					var ent := GOTileEntrance.new()
					ent.init_entrance(ctx, gname, r, c, gh, gw, g_states, ginfo)
					gt = ent
					entrance_tiles.append(ent)
				else:
					gt = GOTileGround.new()
					gt.init_ground(ctx, gname, r, c, gh, gw, g_states, ginfo)
				gt.sync_last_update_pos()
				ground_tiles[cp] = gt

			if ttype == MapEnums.ETileType.TILE_BOX:
				var box_hp: int = maxi(1, int(oinfo.get("damage_count", oinfo.get("hp", 1))))
				var raw_box_states: Variant = oinfo.get("states", null)
				var b_states: Array = raw_box_states as Array if (raw_box_states is Array and not (raw_box_states as Array).is_empty()) else _make_default_box_states(box_hp)
				if tile_grid.is_box_movable(c, r):
					var mb := GOTileMoveAbleBox.new()
					mb.set_passable_lookup(Callable(self, "_get_passable_tile_rc"))
					mb.init_move_able_box(ctx, oname, r, c, 0, 0, oid, b_states, oinfo, tile_grid)
					mb.sync_last_update_pos()
					movable_boxes[cp] = mb
				else:
					var fb := GOTileBoxFixed.new()
					fb.init_box_fixed(ctx, oname, r, c, 0, 0, b_states, oinfo, tile_grid)
					fb.sync_last_update_pos()
					fixed_boxes[cp] = fb
				# @c_ref: 0x007366CD..0x00736738 (sub_7354FD) — TILE_BOX pin mask lives in raw[12] (template_flag_68), bits 0x01..0x10.
				var box_pin_bits: int = int(oinfo.get("template_flag_68", 0)) & 0x1F
				if box_pin_bits != 0:
					tile_grid.set_cell_pin_box_mask(c, r, box_pin_bits)
			elif ttype == MapEnums.ETileType.TILE_DECORATOR:
				var raw_deco_states: Variant = oinfo.get("states", null)
				var d_states: Array = raw_deco_states as Array if raw_deco_states is Array else []
				var d_anc: Vector2i = TileGrid.grid_to_pixel_anchor(c, r)
				var dt := GOTileDecorator.new(oname, 0, 0, d_anc.x, d_anc.y, d_states)
				dt.set_pos(d_anc.x, d_anc.y)
				dt.set_valid(true)
				dt.sync_last_update_pos()
				decorator_tiles.append(dt)
			elif ttype == MapEnums.ETileType.TILE_PASSABLE:
				var pt := GOTilePassable.new()
				var lower_o: String = oname.to_lower()
				var default_states: Array = [
					{"frames": _make_delay_frames(1, 1)},
					{"frames": _make_delay_frames(3, 2)},
					{"frames": _make_delay_frames(3, 2)},
					{"frames": _make_delay_frames(1, 2)},
				]
				if "pass_left" in lower_o or "pass_right" in lower_o or "pass_up" in lower_o or "pass_down" in lower_o:
					default_states = [{"frames": _make_delay_frames(6, 3)}]
				elif "gasright" in lower_o:
					default_states = [
						{"frames": _make_delay_frames(1, 1)},
						{"frames": _make_delay_frames(8, 4)},
						{"frames": _make_delay_frames(1, 1)},
						{"frames": _make_delay_frames(1, 1)},
					]
				pt.init_passable(ctx, oname, r, c, 0, 0, default_states, oinfo)
				pt.set_overlap_check_callback(Callable(self, "_has_any_bomber_in_cell_rc"))
				passable_tiles[cp] = pt
				if pt.is_spike_tile:
					tile_grid.set_cell_pin_dir(c, r, -1, true)
					spike_hazards.append({
						"col": c,
						"row": r,
						"kind": "pin_tile",
						"tile_name": oname,
						"pin_dir_mask": PackedByteArray([0, 0, 0, 0]),
					})
			elif ttype == MapEnums.ETileType.TILE_STATIC and (oid >= 0 or not oname.is_empty()) and (int(oinfo.get("has_lucci_drop", 0)) == 1 or "lucci" in oname.to_lower()):
				var lt := GOTileStaticLucci.new()
				var lt_info: Dictionary = oinfo.duplicate()
				lt_info["has_lucci_drop"] = 1
				if int(lt_info.get("bronze_cnt", 0)) == 0 and int(lt_info.get("silver_cnt", 0)) == 0 and int(lt_info.get("gold_cnt", 0)) == 0:
					lt_info["bronze_cnt"] = 80
					lt_info["silver_cnt"] = 15
					lt_info["gold_cnt"] = 5
				var lt_states: Array = [
					{"frames": _make_delay_frames(1, 1)},
					{"frames": _make_delay_frames(36, 4)},
					{"frames": _make_delay_frames(4, 5)},
					{"frames": _make_delay_frames(1, 1)},
				]
				var lw: int = maxi(1, int(oinfo.get("width_tiles", 1)))
				var lh: int = maxi(1, int(oinfo.get("height_tiles", 1)))
				lt.init_lucci(ctx, oname, r, c, lh, lw, lt_states, lt_info)
				lt.set_state_and_reset(1)
				lucci_tiles[cp] = lt
			elif ttype == MapEnums.ETileType.TILE_STATIC and (oid >= 0 or not oname.is_empty()):
				var raw_st_states: Variant = oinfo.get("states", null)
				var s_states: Array = raw_st_states as Array if raw_st_states is Array else []
				var st_tile: GOTileStatic = GOTileStaticReactive.new(sim_tick_index * 30) if s_states.size() >= 4 else GOTileStatic.new()
				var sw: int = maxi(1, int(oinfo.get("width_tiles", 1)))
				var sh: int = maxi(1, int(oinfo.get("height_tiles", 1)))
				st_tile.init_static_tile(ctx, oname, r, c, sh, sw, s_states, oinfo)
				st_tile.sync_last_update_pos()
				static_tiles[cp] = st_tile
				if bool(oinfo.get("has_pin_dir_mask", false)) or "pinpillar" in oname.to_lower():
					var raw_mask: Variant = oinfo.get("pin_dir_mask", null)
					var mask: PackedByteArray = _fallback_pin_pillar_mask(oname)
					if raw_mask is PackedByteArray and (raw_mask as PackedByteArray).size() >= 4:
						var pm: PackedByteArray = raw_mask as PackedByteArray
						if pm[0] != 0 or pm[1] != 0 or pm[2] != 0 or pm[3] != 0:
							mask = pm.duplicate()
					tile_grid.set_cell_pin_faces_mask(c, r, mask)
					spike_hazards.append({
						"col": c,
						"row": r,
						"kind": "pin_pillar",
						"tile_name": oname,
						"pin_dir_mask": mask,
					})

			var lower_g: String = gname.to_lower()
			if tile_grid.is_pin_ground_tile(c, r):
				tile_grid.set_cell_pin_dir(c, r, -1, true)
				spike_hazards.append({
					"col": c,
					"row": r,
					"kind": "pin_ground",
					"tile_name": gname,
					"pin_dir_mask": PackedByteArray([0, 0, 0, 0]),
				})
			elif tile_grid.is_hole_ground_tile(c, r):
				hole_cells.append(cp)
				if not hole_group_cells.has(gname):
					hole_group_cells[gname] = []
				(hole_group_cells[gname] as Array).append(cp)
			elif "teleport" in lower_g or "portal" in lower_g:
				portal_candidates.append(cp)

	var raw_decos: Variant = map_data.get("decorators", [])
	if raw_decos is Array:
		for raw_d in (raw_decos as Array):
			if not (raw_d is Dictionary):
				continue
			var dd: Dictionary = raw_d as Dictionary
			var d_tpl: String = str(dd.get("template", dd.get("name", "")))
			if d_tpl.is_empty():
				continue
			var d_x: int = int(dd.get("x", int(dd.get("col", 0)) * TileGrid.TILE_SIZE))
			var d_y: int = int(dd.get("y", int(dd.get("row", 0)) * TileGrid.TILE_SIZE + GOTile.TILE_ANCHOR_Y_OFFSET))
			var d_st: Array = dd.get("states", []) if dd.get("states", null) is Array else []
			var dec := GOTileDecorator.new(d_tpl, 0, 0, d_x, d_y, d_st)
			dec.set_pos(d_x, d_y)
			dec.set_valid(true)
			dec.sync_last_update_pos()
			decorator_tiles.append(dec)

	var raw_teleports: Variant = map_data.get("teleports", [])
	if raw_teleports is Array:
		for pair_v in (raw_teleports as Array):
			if pair_v is Dictionary:
				var pd: Dictionary = pair_v as Dictionary
				var src_v: Variant = pd.get("from", [])
				var dst_v: Variant = pd.get("to", [])
				if src_v is Array and dst_v is Array and (src_v as Array).size() >= 2 and (dst_v as Array).size() >= 2:
					var sp_from := Vector2i(int(src_v[0]), int(src_v[1]))
					var sp_to := Vector2i(int(dst_v[0]), int(dst_v[1]))
					teleport_links[sp_from] = sp_to
					if bool(pd.get("bidirectional", true)):
						teleport_links[sp_to] = sp_from
	if teleport_links.is_empty() and portal_candidates.size() >= 2:
		for pi in range(portal_candidates.size()):
			teleport_links[portal_candidates[pi]] = portal_candidates[(pi + 1) % portal_candidates.size()]


func _has_any_bomber_in_cell_rc(row: int, col: int) -> bool:
	for b: GOBomber in bombers:
		if b.is_dead:
			continue
		var c: Vector2i = b.get_grid_cell()
		if c.x == col and c.y == row:
			return true
	return false


# @orig_method: 0x0059A458 CGOBomber::TrySpringJump
func find_spring_jump_target(cell: Vector2i, facing: int, max_hops: int = 3) -> Dictionary:
	if tile_grid == null or facing < 0 or facing >= 4:
		return {}
	var src_pt: GOTilePassable = passable_tiles.get(cell, null) as GOTilePassable
	if src_pt != null and not src_pt.can_walk_exit_dir(facing):
		return {}
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[facing]
	var cur: Vector2i = cell
	var hops: int = 0
	while true:
		cur += delta
		if not tile_grid.is_in_bounds(cur.x, cur.y):
			return {}
		var dst_pt: GOTilePassable = passable_tiles.get(cur, null) as GOTilePassable
		var fb: GOTileBoxFixed = fixed_boxes.get(cur, null) as GOTileBoxFixed
		var mb: GOTileMoveAbleBox = movable_boxes.get(cur, null) as GOTileMoveAbleBox
		var blocked: bool = (
			tile_grid.is_solid_blocked(cur.x, cur.y)
			or tile_grid.is_box_blocked(cur.x, cur.y)
			or (fb != null and fb.is_valid)
			or (mb != null and mb.is_valid)
			or find_bomb_at_cell(cur.x, cur.y) >= 0
			or (dst_pt != null and not dst_pt.can_walk_enter_dir(facing))
		)
		if blocked:
			hops += 1
			if hops <= 3:
				continue
			return {}
		if hops == 0 or hops > 3 or hops > max_hops:
			return {}
		return {"cell": cur, "hops": hops}
	return {}


# @c_ref: 0x005C1027 (bomber exit bytes 4..7) + 0x005C0EE2 (bomber enter bytes 4..7)
func _can_bomber_cross_tile(from_col: int, from_row: int, to_col: int, to_row: int, eff_dir: int, _slot: int) -> bool:
	var src_pt: GOTilePassable = passable_tiles.get(Vector2i(from_col, from_row), null) as GOTilePassable
	if src_pt != null and not src_pt.can_walk_exit_dir(eff_dir):
		return false
	var dst_pt: GOTilePassable = passable_tiles.get(Vector2i(to_col, to_row), null) as GOTilePassable
	if dst_pt != null and not dst_pt.can_walk_enter_dir(eff_dir):
		return false
	return true


# @c_ref: 0x0059D894 (ca_part1.c:343298..343303) — tile_attr_32 != 100 || is_mounted_ship, state = 2 - (dir % 2 != 0).
func _on_bomber_crossed_cell(new_col: int, new_row: int, eff_dir: int, old_col: int, old_row: int, slot: int) -> void:
	var shake_state: int = 2 if (eff_dir == GOBomberBase.DIR_LEFT or eff_dir == GOBomberBase.DIR_RIGHT) else 1
	var is_mounted: bool = slot >= 0 and slot < bombers.size() and bombers[slot].is_mounted_ship
	var new_pt: GOTilePassable = passable_tiles.get(Vector2i(new_col, new_row), null) as GOTilePassable
	if new_pt != null:
		new_pt.has_overlapping_bomber = true
		if new_pt.tile_attr_32 != 100 or is_mounted:
			new_pt.set_pass_state(shake_state, true)
			for sid: int in new_pt.emitted_sounds:
				ctx.emit_sound(sid)
			new_pt.emitted_sounds.clear()
	if old_col != new_col or old_row != new_row:
		var old_pt: GOTilePassable = passable_tiles.get(Vector2i(old_col, old_row), null) as GOTilePassable
		if old_pt != null:
			old_pt.has_overlapping_bomber = _has_any_bomber_in_cell_rc(old_row, old_col)
			if old_pt.tile_attr_32 != 100 or is_mounted:
				old_pt.set_pass_state(shake_state, false)


func is_cell_opaque_cover(col: int, row: int) -> bool:
	var pt: GOTilePassable = passable_tiles.get(Vector2i(col, row), null) as GOTilePassable
	return pt != null and pt.has_opaque_cover


func is_local_viewer_in_cell(col: int, row: int) -> bool:
	if not bombers.is_empty():
		var p1: GOBomber = bombers[0]
		if not p1.is_dead:
			var c0: Vector2i = p1.get_grid_cell()
			if c0.x == col and c0.y == row:
				return true
	if is_two_player_match() and bombers.size() >= 2:
		var p2: GOBomber = bombers[1]
		if not p2.is_dead:
			var c1: Vector2i = p2.get_grid_cell()
			if c1.x == col and c1.y == row:
				return true
	return false


func is_cell_hidden_from_local_viewer(col: int, row: int) -> bool:
	return is_cell_opaque_cover(col, row) and not is_local_viewer_in_cell(col, row)


# @c_ref: 0x00591C41 (ca_part1.c:333307) — TileInfo+17 controls bomb visibility under passable tiles.
func is_bomb_hidden_at(col: int, row: int) -> bool:
	var pt: GOTilePassable = passable_tiles.get(Vector2i(col, row), null) as GOTilePassable
	return pt != null and not pt.show_bomb_on_tile and not is_local_viewer_in_cell(col, row)


# @c_ref: TileInfo+16 (show_flame_under) controls flame visibility under passable tiles.
func is_flame_hidden_at(col: int, row: int) -> bool:
	var pt: GOTilePassable = passable_tiles.get(Vector2i(col, row), null) as GOTilePassable
	return pt != null and not pt.show_flame_under and not is_local_viewer_in_cell(col, row)


# @c_ref: TileInfo+18 (show_item_on_tile) controls item visibility under passable tiles.
func is_item_hidden_at(col: int, row: int) -> bool:
	var pt: GOTilePassable = passable_tiles.get(Vector2i(col, row), null) as GOTilePassable
	return pt != null and not pt.show_item_on_tile and not is_local_viewer_in_cell(col, row)


func should_fade_passable_at(col: int, row: int) -> bool:
	return is_cell_opaque_cover(col, row) and is_local_viewer_in_cell(col, row)


func is_slot_ally_of_local_viewer(slot: int) -> bool:
	if slot < 0 or slot >= bombers.size():
		return false
	if slot == 0:
		return true
	if is_two_player_match() and slot == 1:
		return true
	return bombers[slot].team_color == bombers[0].team_color


# @c_ref: 0x00878934 / 0x0072946F (ca_part2.c:37438..37447) — multi-tile CGOTileGBB lookup via bottom-left ground anchor
func get_gbb_tile_at(col: int, row: int) -> GOTileGBB:
	var anc: Vector2i = tile_grid.get_ground_anchor(col, row)
	var gt: Variant = ground_tiles.get(anc, null)
	if gt is GOTileGBB:
		return gt as GOTileGBB
	return null


# @c_ref: 0x005BF0C6 (ca_part1.c:780176) — open RPG entrance tiles (state 0 -> 1) when monsters are cleared
func activate_all_entrances() -> int:
	var opened: int = 0
	for ent: GOTileEntrance in entrance_tiles:
		if ent != null and ent.is_valid and ent.activate_entrance() == 1:
			opened += 1
	return opened


# @c_ref: 0x005BFE05 (ca_part1.c:346297..346490)
func is_bomber_on_water_ground(slot: int) -> bool:
	if slot < 0 or slot >= bombers.size() or tile_grid == null:
		return false
	var b: GOBomber = bombers[slot]
	if b == null or b.is_dead:
		return false
	var cell: Vector2i = b.get_grid_cell()
	return tile_grid.is_water_ground_tile(cell.x, cell.y)


# @c_ref: 0x00599864 + 0x005BFE05 (ca_part1.c:346297..346490)
func is_bomber_water_stealth(slot: int) -> bool:
	if slot < 0 or slot >= bombers.size():
		return false
	var b: GOBomber = bombers[slot]
	if b == null or b.is_dead:
		return false
	return b.is_water_stealth(is_bomber_on_water_ground(slot))


# @c_ref: 0x005A1A97 / 0x005A1C6D / 0x005A1EBE (ca_part1.c:346297..346490) — enemy hidden (0.0), ally/self 128/255 alpha
func get_bomber_water_visibility_alpha(slot: int) -> float:
	if not is_bomber_water_stealth(slot):
		return 1.0
	if is_slot_ally_of_local_viewer(slot):
		return 128.0 / 255.0
	return 0.0


func is_bomber_hidden_from_local_viewer(slot: int) -> bool:
	if slot < 0 or slot >= bombers.size():
		return false
	var b: GOBomber = bombers[slot]
	if b.overlay_hidden:
		return true
	if b.ghost_flag and not is_slot_ally_of_local_viewer(slot):
		return true
	if is_bomber_water_stealth(slot) and not is_slot_ally_of_local_viewer(slot):
		return true
	return false


func _update_bomber_cover_visibility() -> void:
	for b: GOBomber in bombers:
		if b.is_dead:
			b.overlay_hidden = false
			continue
		var c: Vector2i = b.get_grid_cell()
		b.overlay_hidden = is_cell_hidden_from_local_viewer(c.x, c.y)


func _step_passable_tiles() -> void:
	for cp in passable_tiles.keys():
		var pos: Vector2i = cp as Vector2i
		var pt: GOTilePassable = passable_tiles[pos] as GOTilePassable
		if pt == null:
			continue
		pt.has_overlapping_bomber = _has_any_bomber_in_cell_rc(pos.y, pos.x)
		pt.step_anim()
		if not pt.emitted_sounds.is_empty():
			for sid: int in pt.emitted_sounds:
				ctx.emit_sound(sid)
			pt.emitted_sounds.clear()


func _has_multi_frame_state(obj: GameObject, check_state: int = 0) -> bool:
	if obj == null or check_state < 0 or check_state >= obj._template_states.size():
		return false
	var st_entry: Variant = obj._template_states[check_state]
	if not (st_entry is Dictionary):
		return false
	var frs: Variant = (st_entry as Dictionary).get("frames", [])
	return (frs is Array) and (frs as Array).size() > 1


func _step_box_and_tile_objects() -> void:
	for cp in fixed_boxes.keys():
		var fb: GOTileBoxFixed = fixed_boxes[cp] as GOTileBoxFixed
		if fb == null:
			continue
		fb.sync_last_update_pos()
		fb.step_anim()

	for cp in movable_boxes.keys():
		var mb: GOTileMoveAbleBox = movable_boxes[cp] as GOTileMoveAbleBox
		if mb != null:
			mb.step_anim()

	var next_breaking: Array[GOTileBox] = []
	for bb: GOTileBox in breaking_boxes:
		if bb == null or not bb.is_valid:
			continue
		bb.step_anim()
		if not bb.break_events.is_empty():
			for bev: Dictionary in bb.break_events:
				var be_effect: String = str(bev.get("destroy_effect", ""))
				if not be_effect.is_empty():
					ctx.emit_effect(be_effect, Vector2(bb.pos_x, bb.pos_y))
			bb.break_events.clear()
		if bb.is_valid:
			next_breaking.append(bb)
	breaking_boxes = next_breaking

	for gt_v in ground_tiles.values():
		var gt: GOTileGround = gt_v as GOTileGround
		if gt != null and gt.is_valid and (gt is GOTileGBB or gt is GOTileLap or gt is GOTileEntrance or _has_multi_frame_state(gt, gt.state)):
			gt.step_anim()

	var bomber_cells: Array[Vector2i] = []
	for b: GOBomber in bombers:
		if b != null and b.is_valid and not b.is_dead:
			bomber_cells.append(b.get_grid_cell())

	for st_v in static_tiles.values():
		var st: GOTileStatic = st_v as GOTileStatic
		if st == null or not st.is_valid:
			continue
		if st is GOTileStaticReactive:
			(st as GOTileStaticReactive).step_reactive(sim_tick_index * 30, bomber_cells)
		elif _has_multi_frame_state(st, st.state):
			st.step_fixed_anim()

	for dt: GOTileDecorator in decorator_tiles:
		if dt != null and dt.is_valid and _has_multi_frame_state(dt, dt.state):
			dt.step_anim()


func _step_lucci_tiles() -> void:
	for cp in lucci_tiles.keys():
		var lt: GOTileStaticLucci = lucci_tiles[cp] as GOTileStaticLucci
		if lt != null:
			lt.step_anim()


func _find_lucci_drop_cells(col: int, row: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for rad in range(1, 3):
		for r in range(row - rad, row + rad + 1):
			for c in range(col - rad, col + rad + 1):
				if maxi(absi(c - col), absi(r - row)) != rad:
					continue
				if not tile_grid.is_in_bounds(c, r):
					continue
				if tile_grid.get_tile_type(c, r) != MapEnums.ETileType.TILE_GROUND or tile_grid.is_ground_blocked(c, r):
					continue
				if find_bomb_at_cell(c, r) >= 0 or _has_field_item_at_cell(c, r):
					continue
				out.append(Vector2i(c, r))
	return out


func _trigger_lucci_tiles_adjacent_to(col: int, row: int) -> void:
	if lucci_tiles.is_empty():
		return
	for d in range(4):
		var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
		var nb := Vector2i(col + delta.x, row + delta.y)
		var nb_anc: Vector2i = tile_grid.get_static_anchor(nb.x, nb.y)
		if lucci_tiles.has(nb_anc):
			trigger_lucci_tile_at(nb_anc.x, nb_anc.y)


func trigger_lucci_tile_at(col: int, row: int) -> int:
	var cp := Vector2i(col, row)
	var lt: GOTileStaticLucci = lucci_tiles.get(cp, null) as GOTileStaticLucci
	if lt == null or lt.get_state() != 1:
		return -1
	var spawn_cells: Array[Vector2i] = _find_lucci_drop_cells(col, row)
	var roll_idx: int = _next_rand(GOTileStaticLucci.LOOT_TABLE_SIZE)
	var item_id: int = lt.trigger_lucci_drop(not is_network_client, spawn_cells, roll_idx)
	for sid: int in lt.emitted_sounds:
		ctx.emit_sound(sid)
	lt.emitted_sounds.clear()
	if item_id >= 0 and not spawn_cells.is_empty():
		var dest: Vector2i = spawn_cells[_next_rand(spawn_cells.size())]
		var src_anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
		var item_obj: GOItem = _create_field_item_obj_arc(dest.x, dest.y, item_id, "", src_anchor.x, src_anchor.y)
		field_items.append({
			"col": dest.x,
			"row": dest.y,
			"item_code": item_id,
			"name": item_obj.template_name,
			"obj": item_obj,
		})
	return item_id


# @c_ref: 0x005C04D9 / 0x005C0525 / 0x005C056E (ca_part1.c:339038..339101, 659876..659963)
func _step_bomber_lap_tile(slot: int, b: GOBomber, st: Dictionary, lap: GOTileLap) -> void:
	if lap == null:
		return
	var slot_idx: int = (b.player_slot % 2) if b.player_slot >= 0 else (slot % 2)
	if max_lap_checkpoint_id <= 0:
		lap.trigger_slot(slot_idx)
		return
	if not st.has("lap_checkpoint_progress"):
		st["lap_checkpoint_progress"] = -1 if min_lap_checkpoint_id == 0 else 0
	if not st.has("laps_completed"):
		st["laps_completed"] = 0
	var progress: int = int(st["lap_checkpoint_progress"])
	if lap.lap_mode != progress + 1:
		return
	progress += 1
	st["lap_checkpoint_progress"] = progress
	if progress != 0:
		lap.reset_slot(slot_idx)
		for sid: int in lap.emitted_sounds:
			ctx.emit_sound(sid)
		lap.emitted_sounds.clear()
		# sub_72AED6: clear_slot on all other lap tiles sharing this checkpoint id
		for other_lap: GOTileLap in lap_tiles:
			if other_lap != null and other_lap != lap and other_lap.lap_mode == progress:
				other_lap.clear_slot(slot_idx)
	else:
		# sub_72AF4E: reset_slot on all lap tiles with checkpoint id 0
		for other_lap: GOTileLap in lap_tiles:
			if other_lap != null and other_lap.lap_mode == 0:
				other_lap.reset_slot(slot_idx)
				for sid0: int in other_lap.emitted_sounds:
					ctx.emit_sound(sid0)
				other_lap.emitted_sounds.clear()
	if progress == max_lap_checkpoint_id:
		st["laps_completed"] = int(st["laps_completed"]) + 1
		progress = 0
		st["lap_checkpoint_progress"] = 0
	# sub_72AE55: trigger_slot on all lap tiles for the next target checkpoint (progress + 1)
	var next_cp: int = progress + 1
	for next_lap: GOTileLap in lap_tiles:
		if next_lap != null and next_lap.lap_mode == next_cp:
			next_lap.trigger_slot(slot_idx)


# @c_ref: sub_59ED72 (0x0059ED72) + sub_5A6244 (0x5a6574) — Kart refuel (tile_attr_32 == 100), drain, and SFX 50 / 127.
func _step_kart_fuel(slot: int) -> void:
	if slot < 0 or slot >= bombers.size():
		return
	var b: GOBomber = bombers[slot]
	if not b.is_mounted_ship or not b.has_ship_ability(4):
		return
	var fcell: Vector2i = b.get_grid_cell()
	var on_rail: bool = tile_grid.is_rail_or_race_ground_tile(fcell.x, fcell.y)
	var is_local_rider: bool = (slot == 0) or (is_two_player_match() and slot == 1)
	var obj_info: Dictionary = tile_grid.get_object_info(fcell.x, fcell.y)
	var is_refuel_tile: bool = int(obj_info.get("tile_attr_32", 0)) == 100
	if is_refuel_tile:
		b.ship_fuel += 7
		if b.ship_fuel >= GOBomber.LOW_FUEL_THRESHOLD:
			if b.fuel_warn_low_sent:
				_spawn_simple_fx(b.pos_x, b.pos_y, "Item/Nitro", 18)
			b.fuel_warn_low_sent = false
			b.fuel_warn_empty_sent = false
		if b.ship_fuel <= 680:
			if is_local_rider:
				ctx.emit_sound(127) # Wave/Ntc_KartRefuel
		else:
			b.ship_fuel = GOBomber.DEFAULT_SHIP_FUEL
	elif not on_rail and b.move_input_dir >= 0:
		if not b.fuel_drain_toggle:
			b.ship_fuel -= 1
		b.fuel_drain_toggle = not b.fuel_drain_toggle
		if b.ship_fuel < GOBomber.LOW_FUEL_THRESHOLD and not b.fuel_warn_low_sent:
			b.fuel_warn_low_sent = true
			if is_local_rider:
				ctx.emit_sound(50) # Wave/Ntc_KartFuelWarning
		if b.ship_fuel < 0:
			b.ship_fuel = 0
			if is_local_rider and not b.fuel_warn_empty_sent:
				b.fuel_warn_empty_sent = true
				ctx.emit_sound(50) # Wave/Ntc_KartFuelWarning


func _prepare_special_floor_movement(slot: int) -> void:
	var b: GOBomber = bombers[slot]
	var st: Dictionary = bomber_stats[slot]
	if b.is_dead or not b.is_normal_alive() or b.is_flying_mount() or b.jump_duration > 0 or b.is_ship_transitioning():
		b.is_ice_sliding = false
		st["ice_last_dir"] = -1
		return
	var cell: Vector2i = b.get_grid_cell()
	var pt: GOTilePassable = passable_tiles.get(cell, null) as GOTilePassable
	# @c_ref: sub_5C10B9 / sub_7D5E4B (ca_part1.c:811778, 811808) — bush rustle SFX 389 when entering passable tile_sub_type == 1
	if pt != null and pt.tile_sub_type == 1:
		var last_c: Vector2i = st.get("last_bush_cell", Vector2i(-1, -1))
		if last_c != cell:
			st["last_bush_cell"] = cell
			ctx.emit_sound(389)
	elif st.has("last_bush_cell"):
		st.erase("last_bush_cell")
	if pt != null and pt.is_conveyor_pass and pt.conveyor_dir >= 0:
		b.is_ice_sliding = false
		st["ice_last_dir"] = pt.conveyor_dir
		b.move_in_direction(pt.conveyor_dir, 2)
		return

	# @c_ref: 0x005BFA43 CGOTileGround::ApplyConveyor (flag0=speed, flag1=center-pull bitmask, flag2=push dir)
	var g_anc: Vector2i = tile_grid.get_ground_anchor(cell.x, cell.y)
	var gt: GOTileGround = ground_tiles.get(g_anc, null) as GOTileGround
	# @c_ref: 0x005C04D9 / 0x005C0525 / 0x005C056E (ca_part1.c:339038..339101, 659876..659963)
	if gt is GOTileLap:
		_step_bomber_lap_tile(slot, b, st, gt as GOTileLap)
	if gt != null and gt.tile_info_flag0 > 0:
		b.is_ice_sliding = false
		var rem: int = gt.tile_info_flag0
		var tile_anc: Vector2i = TileGrid.grid_to_pixel_anchor(cell.x, cell.y)
		var f1: int = gt.tile_info_flag1
		if (f1 & 1) != 0 and b.pos_x > tile_anc.x:
			rem -= b.move_in_direction(GOBomberBase.DIR_LEFT, mini(rem, b.pos_x - tile_anc.x))
		if (f1 & 2) != 0 and b.pos_y > tile_anc.y:
			rem -= b.move_in_direction(GOBomberBase.DIR_UP, mini(rem, b.pos_y - tile_anc.y))
		if (f1 & 4) != 0 and b.pos_x < tile_anc.x:
			rem -= b.move_in_direction(GOBomberBase.DIR_RIGHT, mini(rem, tile_anc.x - b.pos_x))
		if (f1 & 8) != 0 and b.pos_y < tile_anc.y:
			rem -= b.move_in_direction(GOBomberBase.DIR_DOWN, mini(rem, tile_anc.y - b.pos_y))
		if rem >= gt.tile_info_flag0 and gt.tile_info_flag2 >= 0 and gt.tile_info_flag2 <= 3:
			b.move_in_direction(gt.tile_info_flag2, rem)
		var cdir: int = gt.get_conveyor_dir()
		if cdir >= 0 and cdir <= 3:
			st["ice_last_dir"] = cdir
		return
	if tile_grid.is_ice_ground_tile(cell.x, cell.y):
		if b.move_input_dir >= 0 and b.move_input_dir <= 3:
			st["ice_last_dir"] = b.move_input_dir
			b.is_ice_sliding = false
		else:
			var slide_dir: int = int(st.get("ice_last_dir", -1))
			if slide_dir >= 0 and slide_dir <= 3:
				var moved_px: int = b.move_in_direction(slide_dir, maxi(b.get_base_speed(false) - 1, 3))
				if moved_px > 0:
					b.is_ice_sliding = true
				else:
					b.is_ice_sliding = false
					st["ice_last_dir"] = -1
			else:
				b.is_ice_sliding = false
	else:
		b.is_ice_sliding = false
		st["ice_last_dir"] = -1


func _check_teleport_for_bomber(slot: int) -> void:
	if teleport_links.is_empty():
		return
	var b: GOBomber = bombers[slot]
	var st: Dictionary = bomber_stats[slot]
	if b.is_dead or not b.is_normal_alive() or b.is_ship_transitioning() or int(st.get("teleport_cooldown", 0)) > 0:
		return
	var cell: Vector2i = b.get_grid_cell()
	if not teleport_links.has(cell):
		return
	var dst: Vector2i = teleport_links[cell] as Vector2i
	if not tile_grid.is_in_bounds(dst.x, dst.y):
		return
	var dst_anchor: Vector2i = TileGrid.grid_to_pixel_anchor(dst.x, dst.y)
	b.set_pos(dst_anchor.x, dst_anchor.y)
	b.sync_last_update_pos()
	st["teleport_cooldown"] = 25


# @c_ref: 0x0072D669 (ca_part1.c:662057..662144) — all other unblocked Hole cells on the map chain together.
func _get_linked_holes(col: int, row: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var src := Vector2i(col, row)
	for hp: Vector2i in hole_cells:
		if hp == src:
			continue
		if tile_grid.is_solid_blocked(hp.x, hp.y) or tile_grid.is_box_blocked(hp.x, hp.y):
			continue
		out.append(hp)
	return out


# @c_ref: 0x007299A8 — b20[0]=LEFT(-1,0), b20[1]=UP(0,-1), b20[2]=RIGHT(+1,0), b20[3]=DOWN(0,+1).
func get_spike_hazard_cells(hz: Dictionary) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var col: int = int(hz["col"])
	var row: int = int(hz["row"])
	var kind: String = str(hz["kind"])
	if kind == "pin_ground":
		if not tile_grid.is_solid_blocked(col, row) and not tile_grid.is_box_blocked(col, row):
			cells.append(Vector2i(col, row))
	elif kind == "pin_tile":
		cells.append(Vector2i(col, row))
	elif kind == "pin_pillar":
		var mask: PackedByteArray = hz["pin_dir_mask"] as PackedByteArray
		for d in range(4):
			if d < mask.size() and mask[d] != 0:
				var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[d]
				var tc := Vector2i(col - delta.x, row - delta.y)
				if tile_grid.is_in_bounds(tc.x, tc.y) and not tile_grid.is_solid_blocked(tc.x, tc.y) and not tile_grid.is_box_blocked(tc.x, tc.y):
					cells.append(tc)
	return cells


func is_spike_hazard_active(hz: Dictionary) -> bool:
	var kind: String = str(hz["kind"])
	if kind == "pin_ground":
		var hcol: int = int(hz["col"])
		var hrow: int = int(hz["row"])
		return not tile_grid.is_solid_blocked(hcol, hrow) and not tile_grid.is_box_blocked(hcol, hrow)
	return kind == "pin_tile" or kind == "pin_pillar"


func get_spike_visual_info(col: int, row: int, kind: String = "") -> Dictionary:
	for hz: Dictionary in spike_hazards:
		if int(hz["col"]) == col and int(hz["row"]) == row:
			if kind.is_empty() or str(hz["kind"]) == kind:
				return hz
	return {}


func _get_bomb_spike_cell(bm: GOBomb) -> Vector2i:
	if bm == null:
		return Vector2i(-1, -1)
	if bm.slide_state == GOBomb.SLIDE_KICK:
		return Vector2i(
			floori(float(bm.pos_x + 20) / float(TileGrid.TILE_SIZE)),
			floori(float(bm.pos_y - 19) / float(TileGrid.TILE_SIZE))
		)
	return Vector2i(bm.grid_col, bm.grid_row)


func _consume_pushpin_trap_at_cell(col: int, row: int) -> bool:
	# @c_ref: ca_part1.c:331560 (sub_58F957) + ca_part1.c:332994/369583 — PushpinGround (overlay_type=4) clears and detonates bomb.
	for i in range(active_traps.size() - 1, -1, -1):
		var t_rec: Dictionary = active_traps[i]
		if int(t_rec.get("subtype", -1)) != ActiveItemMan.TRAP_PUSHPIN_POP:
			continue
		if bool(t_rec.get("destroying", false)):
			continue
		if int(t_rec.get("col", -1)) != col or int(t_rec.get("row", -1)) != row:
			continue
		var tobj: GOObstacleTrap = t_rec.get("obj", null) as GOObstacleTrap
		if tobj == null or not tobj.is_valid or not tobj.armed:
			continue
		tobj.set_valid(false)
		active_traps.remove_at(i)
		return true
	return false


# @c_ref: 0x0058F806 / 0x0058F957 (ca_part1.c:331541, 331560) — center pin (0x10) or PushpinGround detonates ground/landed bombs only.
# Sliding bombs (SLIDE_KICK) are handled on exact center arrival inside GOBomb.update_slide() (sub_5913AF) so they visibly slide into the pin tile first.
func _trigger_bomb_if_on_center_pin(bm: GOBomb) -> bool:
	if bm == null or not bm.is_valid:
		return false
	if bm.slide_state == GOBomb.SLIDE_KICK:
		return false
	var cell: Vector2i = _get_bomb_spike_cell(bm)
	var uncovered: bool = not tile_grid.is_solid_blocked(cell.x, cell.y) and not tile_grid.is_box_blocked(cell.x, cell.y)
	var hit_pin: bool = uncovered and tile_grid.has_cell_pin_dir(cell.x, cell.y, -1)
	var hit_pushpin: bool = _consume_pushpin_trap_at_cell(cell.x, cell.y)
	if hit_pin or hit_pushpin:
		if hit_pushpin:
			ctx.emit_sound(137) # Wave/Itm_SJNeedle1
		bm.detonation_pending = true
		return true
	return false


func _step_spike_hazards() -> void:
	# @c_ref: 0x007299A8 — in ca.exe pin tiles have no cycle timer and NEVER kill/pop bombers or monsters;
	# center pins (0x10) and directional pins (0x01..0x08) only detonate bombs via _step_bombs(), GOBomb.update_slide(), and _try_kick_or_push_for_bomber().
	pass

