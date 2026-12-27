# @orig_class: CGameStage
# @status: partial
class_name GameStage
extends Stage

const COUNTDOWN_SFX_ID: int = 165
const COUNTDOWN_MIN_MS: int = 1001
const COUNTDOWN_MAX_OFFSET: int = 0x2326 # 9999 - 1001 = 8998
const MockMatchRewardServer := preload("res://sim/hud/mock_match_reward_server.gd")

var match_clock: GameClock = null
var round_state: int = StageEnums.EGameRoundState.ROUND_INTRO
var game_mode: int = GameplayEnums.EGameMode.MODE_NORMAL
var game_result: int = -1
var time_limit_ms: int = 180000
var paused_ms: int = 0
var match_paused: bool = false
var intro_ready_sent: bool = false
var match_tick_count: int = 0

var exit_flag: bool = false # this[5343]
var cpp_exit_stage_id: int = -1
var result_document: GameResultDocument = null # this[5394]
var result_reward_dlg: GameResultRewardDlg = null # this[5395]
var mode_result_dlg: RefCounted = null # this[5396]
var bonus_swap_state: int = 0 # this[5402]
var saved_context_index: int = -1 # this[5403]
var bonus_flag_active: bool = false
var backup_components: Array[GameComponent] = [] # this[5404]
var game_context: GameContext = null # this[5407]
var active_context_index: int = 0 # this[5408]
var game_contexts: Array[GameContext] = [] # this[5409..5410]
var active_components: Array[GameComponent] = [] # this[5413]
var game_strategy: GameStrategy = null # this[5417]
var rpg_wnds: Array = [null, null, null] # this[5418..5420]: [GameQuestWnd, GameMiniMapWnd, GamePartyWnd]
var lucky_card_dlg: LuckyCardSelectDlg = null # this[5561]

var chat_rect: Rect2i = Rect2i(25, 463, 442, 66)
var chat_input_rect: Rect2i = Rect2i(25, 539, 438, 12)
var notice_rect: Rect2i = Rect2i(647, 38, 140, 12)
var chat_bg_asset: String = ""
var pending_map_id: int = -1
var stage_advance_count: int = 0
var bomber_factory_type: int = BomberFactory.CASE_GAME

var shake_ticks: int = 0
var shake_amplitude: int = 0
var shake_offset: Vector2i = Vector2i.ZERO
var emitted_sounds: Array[int] = []

# Verified CGameStage fields from sub_709A38 / sub_7060B2 / sub_707F0F / sub_716B75 / sub_70B57D:
var match_started_flag: bool = false # this+19700 (sub_709A38)
var match_seed_a: int = 0 # this+19736 (sub_709A38)
var match_seed_b: int = 0 # this+19740 (sub_709A38)
var match_mode_byte: int = 0 # this+19652 (sub_709A38)
var end_packet_sent: bool = false # this+22012 (sub_707F0F)
var exit_button_enabled: bool = false # this+22284 (sub_7060B2)
var long_exit_delay_mode: bool = false # sub_8DAD3E()==1 || sub_8DAB40()==1 -> 10000ms vs 1000ms (sub_7060B2)
var trap_min_ticks: int = 0 # this+5549 (sub_716B75)
var trap_max_ticks: int = 0 # this+5552 (sub_716B75)
var slot_finish_timers: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0] # this+21512 (sub_70B57D)
var shield_cooldown_ticks: Array[int] = [0, 0, 0, 0] # sub_7074E0 args (sub_709A38: ms / 30)
var pending_stage_events: Array[Dictionary] = []

var _sub_tick_callback: Callable = Callable()
var _match_end_callback: Callable = Callable()
var _result_tick_callback: Callable = Callable()
var _match_controller: MatchController = null


# @orig_method: 0x0070CBAF CGameStage::CGameStage
func _init(clock_source: Callable = Callable()) -> void:
	super._init(StageEnums.EStageId.STAGE_GAME)
	match_clock = GameClock.new(clock_source)


func set_sub_tick_callback(cb: Callable) -> void:
	_sub_tick_callback = cb


func set_match_end_callback(cb: Callable) -> void:
	_match_end_callback = cb


func set_result_tick_callback(cb: Callable) -> void:
	_result_tick_callback = cb


func bind_match_controller(ctrl: MatchController) -> void:
	_match_controller = ctrl


func get_match_controller() -> MatchController:
	return _match_controller


func drain_emitted_sounds() -> Array[int]:
	var out: Array[int] = emitted_sounds.duplicate()
	emitted_sounds.clear()
	return out


func ensure_game_context() -> GameContext:
	if game_context == null:
		game_context = GameContext.new()
	if game_contexts.is_empty():
		game_contexts.append(game_context)
		active_context_index = 0
	if match_clock != null:
		game_context.bind_clock(match_clock)
	return game_context


# @orig_method: 0x006FFFDB CGameStage::GetActiveContext
func get_active_context() -> GameContext:
	return game_context


# @orig_method: 0x00704E16 CGameStage::SelectContext
func select_context(idx: int) -> bool:
	if idx < 0 or idx >= game_contexts.size():
		return false
	active_context_index = idx
	game_context = game_contexts[idx]
	if game_context != null and game_context.match_clock != null:
		match_clock = game_context.match_clock
	return true


# @orig_method: 0x006FFFF5 CGameStage::IsBonusActive
func is_bonus_active() -> bool:
	return game_context != null and game_context.is_bonus_context and bonus_swap_state == 1


# @orig_method: 0x00704EA8 CGameStage::GetActiveRemainingMs
func get_active_remaining_ms() -> int:
	if is_bonus_active() and saved_context_index >= 0 and saved_context_index < game_contexts.size():
		var saved_ctx: GameContext = game_contexts[saved_context_index]
		if saved_ctx != null:
			return saved_ctx.get_remaining_ms()
	if game_context != null:
		return game_context.get_remaining_ms()
	return get_remaining_match_ms()


# @orig_method: 0x00988CCC IsMonSeason2Theme
# @c_ref: IsMonSeason2Theme @ 0x00988CCC
static func is_mon_season2_theme(map_theme_id: int) -> bool:
	return map_theme_id == 113 or map_theme_id == 115


# @orig_method: 0x00988BAD IsStageClearTheme (ca_part2.c:269076-269079 / code_0578.c)
static func is_stage_clear_theme(map_theme_id: int) -> bool:
	return map_theme_id == 131 or map_theme_id == 134 or map_theme_id == 132 or map_theme_id == 136


func _apply_default_hud_layout() -> void:
	# @c_ref: CGameStage::CreateStrategy @ 0x007011C0 (sub_683272 / sub_67BE81 default layout when !v9)
	chat_rect = Rect2i(25, 463, 442, 66)
	chat_input_rect = Rect2i(25, 539, 438, 12)
	notice_rect = Rect2i(647, 38, 140, 12)
	chat_bg_asset = ""


# @orig_method: 0x00700F05 CGameStage::CreateStrategy
# @c_ref: CGameStage::CreateStrategy @ 0x00700F05
func create_strategy_c(
	cpp_game_type: int,
	map_theme_id: int = -1,
	is_bonus_stage: bool = false,
	local_player_count: int = 1
) -> GameStrategy:
	# @c_ref: CGameStage::CreateStrategy @ 0x00700F34 (sub_8E78DB == 17 -> sub_7E6E28)
	if cpp_game_type == 17:
		game_strategy = RPGGameStrategy.new()
		chat_rect = Rect2i(25, 413, 442, 66)
		chat_input_rect = Rect2i(27, 481, 570, 12)
		notice_rect = Rect2i(145, 7, 565, 12)
		chat_bg_asset = "RPG/RPG_ChatBg"
		return game_strategy
	# @c_ref: CGameStage::CreateStrategy @ 0x0070103E (sub_8E7E3F != 0 -> sub_7E6DBD)
	if is_bonus_stage:
		game_strategy = NormalGameStrategy.new(0)
		_apply_default_hud_layout()
		return game_strategy
	# @c_ref: CGameStage::CreateStrategy @ 0x0070108A (game_type 18/21/25 -> sub_7E6DF2)
	if cpp_game_type == 18 or cpp_game_type == 21 or cpp_game_type == 25:
		game_strategy = NormalGameStrategy.new(1)
		_apply_default_hud_layout()
		return game_strategy
	# @c_ref: CGameStage::CreateStrategy @ 0x00701093 (sub_988CCC -> sub_7E6E5C)
	if is_mon_season2_theme(map_theme_id):
		game_strategy = MonSeason2GameStrategy.new()
		notice_rect = Rect2i(145, 7, 462, 12)
		chat_bg_asset = ""
		# @c_ref: CGameStage::CreateStrategy @ 0x0070110F (sub_99AEE3 <= 1)
		if local_player_count <= 1:
			chat_rect = Rect2i(25, 457, 442, 66)
			chat_input_rect = Rect2i(27, 525, 570, 12)
		else:
			chat_rect = Rect2i(25, 442, 442, 66)
			chat_input_rect = Rect2i(27, 500, 570, 12)
		return game_strategy
	# @c_ref: CGameStage::CreateStrategy @ 0x00701196 (theme == 114 -> sub_7E6E90)
	if map_theme_id == 114:
		game_strategy = ConfusedFightGameStrategy.new()
		_apply_default_hud_layout()
		return game_strategy
	# @c_ref: CGameStage::CreateStrategy @ 0x0070104A (default -> sub_7E6DBD)
	game_strategy = NormalGameStrategy.new(0)
	_apply_default_hud_layout()
	return game_strategy


static func to_cpp_component_case(e_game_mode: int) -> int:
	match e_game_mode:
		GameplayEnums.EGameMode.MODE_NORMAL:
			return 0
		GameplayEnums.EGameMode.MODE_ZOMBIE:
			return 6
		GameplayEnums.EGameMode.MODE_GOLD_FLAG:
			return 7
		GameplayEnums.EGameMode.MODE_SURVIVAL:
			return 10
		GameplayEnums.EGameMode.MODE_HEDGEHOG:
			return 11
		GameplayEnums.EGameMode.MODE_CAPTAIN:
			return 12
		GameplayEnums.EGameMode.MODE_TIME_BOMB:
			return 13
		GameplayEnums.EGameMode.MODE_MONSTER:
			return 14
		GameplayEnums.EGameMode.MODE_PRACTICE:
			return 15
		GameplayEnums.EGameMode.MODE_AI_BATTLE:
			return 16
		GameplayEnums.EGameMode.MODE_RPG:
			return 17
		GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT:
			return 20
		GameplayEnums.EGameMode.MODE_MONSTER_SEASON2:
			return 22
		GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT:
			return 23
		GameplayEnums.EGameMode.MODE_IAM_BOSS:
			return 27
		GameplayEnums.EGameMode.MODE_CA_HERO:
			return 32
		_:
			return 0


# @orig_method: 0x0070C092 CGameStage::ResolveComponentCase (ca_part1.c:633011-633136 / code_0314.c)
static func resolve_cpp_component_case(
	e_game_mode: int,
	map_theme_id: int = -1,
	is_bonus: bool = false,
	is_sub_8e7f2e: bool = false
) -> int:
	var comp_case: int = to_cpp_component_case(e_game_mode)
	var allow_theme_override: bool = (not is_bonus) or comp_case == 16 or comp_case == 17
	if allow_theme_override:
		match map_theme_id:
			109:
				return 18
			112:
				return 21
			123:
				return 26
			137:
				return 27
			114:
				return 23
		if is_mon_season2_theme(map_theme_id):
			return 22
		if map_theme_id == 118 or is_stage_clear_theme(map_theme_id):
			return 14
	elif is_bonus:
		if map_theme_id == 95:
			return 14
		if map_theme_id == 96:
			return 20
		if is_sub_8e7f2e and map_theme_id == 98:
			return 0
	return comp_case


func create_strategy_for_godot_mode(
	e_game_mode: int,
	map_theme_id: int = -1,
	is_bonus_stage: bool = false,
	local_player_count: int = 1
) -> GameStrategy:
	var eff_bonus: bool = is_bonus_stage or e_game_mode == GameplayEnums.EGameMode.MODE_BONUS
	return create_strategy_c(GameplayEnums.to_cpp_game_type(e_game_mode), map_theme_id, eff_bonus, local_player_count)


# @orig_method: 0x0070139A CGameStage::CreateRPGWnds
func create_rpg_wnds(cpp_game_type: int) -> Array:
	if cpp_game_type == 17:
		rpg_wnds = [GameQuestWnd.new(), GameMiniMapWnd.new(), GamePartyWnd.new()]
	else:
		rpg_wnds = [null, null, null]
	return rpg_wnds


# @orig_method: 0x0070C5DC CGameStage::SwapBonusState
# @c_ref: ca_part1.c:633340-633408 (sub_70C5DC)
func swap_bonus_state(next_state: int, bonus_ctx_index: int = 1) -> int:
	if bonus_swap_state == next_state:
		return next_state
	if next_state == 0 or next_state == 2:
		bonus_swap_state = next_state
		return next_state
	if next_state == 1:
		backup_components.clear()
		for c: GameComponent in active_components:
			if c != null:
				backup_components.append(c)
		active_components.clear()
		saved_context_index = active_context_index
		select_context(bonus_ctx_index)
		bonus_flag_active = true
		bonus_swap_state = 1
		return 1
	if next_state == 3:
		active_components.clear()
		for c: GameComponent in backup_components:
			if c != null:
				active_components.append(c)
		backup_components.clear()
		select_context(saved_context_index)
		saved_context_index = -1
		bonus_flag_active = false
		bonus_swap_state = 3
		return 3
	return next_state - 3


# @orig_method: 0x0070EEF3 CGameStage::PlayMapBGM
static func resolve_map_bgm_c(
	dynamic_map_idx: int,
	map_name: String,
	dynamic_bgm_name: String,
	rand_val: int = 0
) -> String:
	if dynamic_map_idx == -1:
		if map_name.contains("Event"):
			return "Mp3/EventBgm"
		return ""
	var bgm_name: String = dynamic_bgm_name
	if bgm_name.contains("Xmas"):
		bgm_name = "Carol%02d" % (absi(rand_val) % 4)
	if bgm_name.is_empty():
		return ""
	return "Mp3/%s" % bgm_name


# @orig_method: 0x00708BF6 CGameStage::UpdateComponents
func update_components(delta_ms: int) -> void:
	for c: GameComponent in active_components:
		if c != null:
			c.step(delta_ms)


# @orig_method: 0x006FFE5A CGameStage::UpdateGameWnds
func update_game_wnds() -> void:
	for wnd in rpg_wnds:
		if wnd != null and wnd.has_method("step_wnd"):
			wnd.step_wnd()


# @orig_method: 0x00709969 CGameStage::HandleBomberDeath
# @c_ref: ca_part1.c:630684-630735 (sub_709969)
func handle_bomber_death(bomber: Variant) -> bool:
	if bomber == null:
		return false
	for c: GameComponent in active_components:
		if c != null and c.can_handle_bomber_death(bomber) != 0:
			return true
	var obj := bomber as Object
	if obj != null and obj.has_method("is_alive") and not bool(obj.call("is_alive")):
		return false
	if obj != null and obj.has_method("force_die"):
		obj.call("force_die")
	pending_stage_events.append({"opcode": 15, "kind": "bomber_death", "bomber": bomber})
	return true


# @orig_method: 0x0070B57D CGameStage::CheckAliveTeamsEnd
# @c_ref: ca_part1.c:632235-632373 (sub_70B57D)
func check_alive_teams_end(alive_team_ids: Array[int], suppress_auto_end: bool = false) -> bool:
	if round_state == StageEnums.EGameRoundState.ROUND_RESULT or suppress_auto_end:
		return false
	var distinct: Dictionary = {}
	for tid: int in alive_team_ids:
		if tid >= 0:
			distinct[tid] = true
	return distinct.size() <= 1


# @orig_method: 0x0070B57D CGameStage::StepTeamSurvivalCheck
# @c_ref: ca_part1.c:632235-632373 (sub_70B57D -> sub_709969)
func step_team_survival_check(suppress_auto_end: bool = false) -> bool:
	var ctx_obj: GameContext = get_active_context()
	if ctx_obj == null:
		return false
	if round_state == StageEnums.EGameRoundState.ROUND_RESULT:
		var any_expired: bool = false
		for i: int in range(mini(ctx_obj.bombers.size(), slot_finish_timers.size())):
			var b: Variant = ctx_obj.bombers[i]
			if b != null and slot_finish_timers[i] > 0:
				var prev: int = slot_finish_timers[i]
				slot_finish_timers[i] = prev - 1
				if prev == 1:
					any_expired = true
					pending_stage_events.append({"kind": "finish_timer_expired", "slot": i, "bomber": b})
		return any_expired
	if suppress_auto_end or is_bonus_active():
		return false
	var alive_teams: Array[int] = []
	for b in ctx_obj.bombers:
		if b == null:
			continue
		var obj := b as Object
		var alive: bool = bool(obj.call("is_alive")) if obj != null and obj.has_method("is_alive") else true
		if alive:
			var tid: int = int(b.get("team_id")) if "team_id" in b else 0
			alive_teams.append(tid)
	if check_alive_teams_end(alive_teams, suppress_auto_end):
		for b in ctx_obj.bombers:
			if b != null:
				handle_bomber_death(b)
		return true
	return false


# @orig_method: 0x00708FFE CGameStage::RequestExitStage
func request_exit_stage(return_to_lobby: bool = false) -> void:
	exit_flag = true
	cpp_exit_stage_id = 20 if return_to_lobby else 11
	request_transition(StageEnums.EStageId.STAGE_LOBBY if return_to_lobby else StageEnums.EStageId.STAGE_PREPARE)


# @c_ref: sub_7E9BE0 (ca_part1.c:828964), sub_7E84EF (ca_part1.c:827829), sub_7E6C02 (ca_part1.c:826261)
# Returns empty string when the original C client exits immediately without a CNoticeDlg prompt.
static func get_exit_confirm_message(mode_id: int, is_bonus_key_active: bool = false) -> String:
	if is_bonus_key_active:
		return "Bạn đang có chìa khóa Bonus Map.\nBạn có chắc muốn thoát màn chơi?"
	match mode_id:
		GameplayEnums.EGameMode.MODE_MONSTER, GameplayEnums.EGameMode.MODE_MONSTER_SEASON2, GameplayEnums.EGameMode.MODE_RPG:
			return "Bạn có muốn thoát màn chơi này không?"
		GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT:
			return "Bạn có muốn thoát chế độ Hỗn chiến không?"
		GameplayEnums.EGameMode.MODE_ZOMBIE:
			return "Bạn có muốn thoát chế độ Zombie không?"
		GameplayEnums.EGameMode.MODE_LADDER:
			return "Bạn có muốn rời khỏi trận đấu Xếp hạng không?"
		GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT:
			return "Bạn có muốn thoát chế độ Ném tuyết không?"
		GameplayEnums.EGameMode.MODE_CA_HERO:
			return "Bạn có muốn thoát chế độ CAHero không?"
	return ""


# @orig_method: 0x0071AD24 CGameStage::AdvanceNextStage
func advance_next_stage(next_map_id: int) -> void:
	if result_reward_dlg != null:
		result_reward_dlg.close()
		result_reward_dlg = null
	if mode_result_dlg != null:
		if mode_result_dlg.has_method("close"):
			mode_result_dlg.close()
		mode_result_dlg = null
	if lucky_card_dlg != null:
		lucky_card_dlg.close()
		lucky_card_dlg = null
	exit_flag = false
	round_state = StageEnums.EGameRoundState.ROUND_INTRO
	game_result = -1
	pending_map_id = next_map_id
	stage_advance_count += 1


# @orig_method: 0x00701316 CGameStage::ResolveBomberType (vtable+632 -> sub_576D99)
func resolve_bomber_type(
	map_theme_id: int = -1,
	map_sub_type: int = 0,
	is_ai_flag: bool = false,
	ai_sub_mode: int = 0
) -> int:
	return BomberFactory.resolve_bomber_type_for_godot_mode(
		game_mode,
		map_theme_id,
		map_sub_type,
		is_ai_flag,
		ai_sub_mode,
		true
	)


# @orig_method: 0x00718AC8 CGameStage::SpawnMatchBombers (vtable+632 -> sub_6EBC30 -> sub_6EB9A9 -> sub_576FCD)
func spawn_match_bombers(
	slot_count: int,
	map_theme_id: int = -1,
	map_sub_type: int = 0,
	is_ai_flag: bool = false,
	ai_sub_mode: int = 0
) -> Array[GOBomber]:
	bomber_factory_type = resolve_bomber_type(map_theme_id, map_sub_type, is_ai_flag, ai_sub_mode)
	var ctx_obj: GameContext = ensure_game_context()
	return ctx_obj.rebuild_bombers(bomber_factory_type, slot_count, self, true)


# @orig_method: 0x00718AC8 CGameStage::InitStageForMatch
func init_stage_for_match(
	p_mode: int,
	p_map_name: String,
	p_cols: int,
	p_rows: int,
	p_spawns: Array[Vector2i],
	p_map_theme_id: int = -1,
	p_is_bonus: bool = false,
	p_local_players: int = 1,
	p_time_limit_ms: int = 180000,
	p_slot_count: int = 0
) -> void:
	game_mode = p_mode
	time_limit_ms = p_time_limit_ms
	exit_flag = false
	bonus_swap_state = 0
	saved_context_index = -1
	bonus_flag_active = false
	ensure_game_context()
	game_context.game_mode = p_mode
	game_context.map_name = p_map_name
	game_context.time_limit_ms = maxi(p_time_limit_ms, 1000)
	var pm := PlayMap.new(p_cols, p_rows)
	pm.set_starting_points(p_spawns)
	game_context.bind_play_map(pm)
	bomber_factory_type = resolve_bomber_type(p_map_theme_id, 0, false, 0)
	if p_slot_count > 0:
		game_context.rebuild_bombers(bomber_factory_type, p_slot_count, self, true)
	create_strategy_for_godot_mode(p_mode, p_map_theme_id, p_is_bonus, p_local_players)
	create_rpg_wnds(GameplayEnums.to_cpp_game_type(p_mode))
	for old_c: GameComponent in active_components:
		if old_c != null:
			old_c.on_end()
	active_components.clear()
	backup_components.clear()
	var comp_obj: RefCounted = GameComponent.create_for_case(
		resolve_cpp_component_case(p_mode, p_map_theme_id, p_is_bonus),
		p_is_bonus
	)
	if comp_obj is GameComponent:
		var comp: GameComponent = comp_obj as GameComponent
		comp.on_start()
		active_components.append(comp)
	result_document = GameResultDocument.new()


func get_ai_battle_component() -> AIBattleComponent:
	for comp: GameComponent in active_components:
		if comp is AIBattleComponent:
			return comp as AIBattleComponent
	return null


# @orig_method: 0x0071B519 CGameStage::OnEnter
func on_enter(now_ms: int = 0) -> void:
	super.on_enter(now_ms)
	round_state = StageEnums.EGameRoundState.ROUND_INTRO
	game_result = -1
	paused_ms = 0
	match_paused = false
	exit_flag = false
	cpp_exit_stage_id = -1
	pending_map_id = -1
	bonus_swap_state = 0
	saved_context_index = -1
	bonus_flag_active = false
	intro_ready_sent = false
	match_tick_count = 0
	shake_ticks = 0
	shake_offset = Vector2i.ZERO
	emitted_sounds.clear()
	ensure_game_context()


func start_match(p_time_limit_ms: int = 180000, rtt_ms: int = 0) -> void:
	time_limit_ms = p_time_limit_ms
	paused_ms = 0
	match_clock.start_clock(p_time_limit_ms, rtt_ms)
	round_state = StageEnums.EGameRoundState.ROUND_PLAYING


func enter_sudden_death() -> void:
	round_state = StageEnums.EGameRoundState.ROUND_SUDDEN_DEATH


func finish_match(p_result: int) -> void:
	game_result = p_result
	round_state = StageEnums.EGameRoundState.ROUND_RESULT
	match_clock.clock_active = false
	match_clock.clock_running = false


# [SERVER-MOCK] Tự định nghĩa: populates result_document using MockMatchRewardServer when no live server exists.
func apply_mock_match_rewards(accounts: Array[Dictionary], stats_list: Array[Dictionary], winning_team: int = 0) -> GameResultDocument:
	result_document = MockMatchRewardServer.build_match_result_doc(accounts, stats_list, winning_team) as GameResultDocument
	return result_document


# @orig_method: 0x006E1F27 GetRemainingMatchTimeMs
func get_remaining_match_ms() -> int:
	if not match_clock.is_clock_active():
		return time_limit_ms
	var total_paused_ms: int = GameClock.u32(match_clock.get_paused_ms() + paused_ms)
	var elapsed: int = GameClock.elapsed_u32(match_clock.get_elapsed_ms(), total_paused_ms)
	var limit_u32: int = GameClock.u32(time_limit_ms)
	if elapsed > limit_u32:
		elapsed = limit_u32
	return GameClock.u32(limit_u32 - elapsed)


# @orig_method: 0x007027B0 CGameStage::OnIntroWait
func on_intro_wait() -> void:
	if not intro_ready_sent:
		intro_ready_sent = true


# @orig_method: 0x0070151D CGameStage::StepScreenShake
func step_screen_shake() -> void:
	if shake_ticks <= 0:
		return
	shake_ticks -= 1
	if shake_ticks <= 0:
		shake_offset = Vector2i.ZERO
		return
	var idx: int = int(shake_ticks / 3) & 7
	var a: int = shake_amplitude
	match idx:
		0: shake_offset = Vector2i(a, a)
		1: shake_offset = Vector2i(a, -a)
		2: shake_offset = Vector2i(-a, a)
		3: shake_offset = Vector2i(0, -a)
		4: shake_offset = Vector2i(-a, -a)
		5: shake_offset = Vector2i(a, 0)
		6: shake_offset = Vector2i(0, a)
		7: shake_offset = Vector2i(-a, 0)


# @orig_method: 0x007060B2 CGameStage::CheckExitButtonEnable
# @c_ref: ca_part1.c:627511-627553 (sub_7060B2)
func check_exit_button_enable(has_blocking_local_bomber: bool = false) -> bool:
	var threshold_ms: int = 10000 if long_exit_delay_mode else 1000
	var elapsed_ms: int = match_clock.get_elapsed_ms() if match_clock != null else 0
	if elapsed_ms < threshold_ms or has_blocking_local_bomber:
		exit_button_enabled = false
		return false
	exit_button_enabled = true
	return true


# @orig_method: 0x00719C5D CGameStage::StepResultDialogs
# @c_ref: ca_part1.c:644054-644101 (sub_719C5D)
func step_result_dialogs() -> void:
	if round_state != StageEnums.EGameRoundState.ROUND_RESULT:
		return
	if result_document != null and result_document.has_method("step_tick"):
		result_document.call("step_tick")
	if result_reward_dlg != null and result_reward_dlg.has_method("step_tick"):
		result_reward_dlg.call("step_tick")
	if lucky_card_dlg != null and lucky_card_dlg.has_method("step_tick"):
		lucky_card_dlg.call("step_tick")
	if mode_result_dlg != null and mode_result_dlg.has_method("step_tick"):
		mode_result_dlg.call("step_tick")


# @orig_method: 0x0071BF9A CGameStage::OnMatchTick
# @c_ref: ca_part1.c:645798-645857 (sub_71BF9A -> sub_7060B2, sub_701646, sub_718CF3, sub_70B57D, sub_708BF6, sub_6FFE5A, sub_719C5D)
func on_match_tick(ticks: int, start_tick: int) -> void:
	match_tick_count += 1
	check_exit_button_enable()
	for i in range(ticks):
		step_screen_shake()
		if exit_flag or match_paused:
			break
		if _sub_tick_callback.is_valid():
			_sub_tick_callback.call(start_tick + i)
		if game_context != null:
			var pm: PlayMap = game_context.get_play_map()
			if pm != null and pm.has_method("step_tiles"):
				pm.call("step_tiles", GameObject.TICK_MS)
		update_components(GameObject.TICK_MS)
		update_game_wnds()
	if not exit_flag and not match_paused:
		for _j in range(ticks):
			step_result_dialogs()


# @orig_method: 0x00704837 CGameStage::OnMatchEnd
func on_match_end() -> void:
	if round_state == StageEnums.EGameRoundState.ROUND_RESULT and game_result >= 0:
		return
	round_state = StageEnums.EGameRoundState.ROUND_RESULT
	match_clock.clock_running = false
	if _match_end_callback.is_valid():
		_match_end_callback.call()
	elif game_result < 0:
		game_result = GameplayEnums.EGameResult.RESULT_DRAW


# @orig_method: 0x0070572A CGameStage::OnUpdate
func on_update(ticks: int, p_total_ticks: int, now_ms: int = 0) -> void:
	super.on_update(ticks, p_total_ticks, now_ms)
	if not match_clock.clock_active:
		if round_state == StageEnums.EGameRoundState.ROUND_RESULT:
			if _result_tick_callback.is_valid():
				_result_tick_callback.call()
		else:
			on_intro_wait()
		return
	var rem_ms: int = get_remaining_match_ms()
	if rem_ms > 0 and match_clock.clock_running:
		on_match_tick(ticks, p_total_ticks - ticks + 1)
		var off: int = GameClock.u32(rem_ms - COUNTDOWN_MIN_MS)
		if off <= COUNTDOWN_MAX_OFFSET:
			emitted_sounds.append(COUNTDOWN_SFX_ID)
	else:
		on_match_end()
		if _result_tick_callback.is_valid():
			_result_tick_callback.call()


# @orig_method: 0x00718C5A CGameStage::OnLeave
func on_leave() -> void:
	super.on_leave()
	match_clock.clock_active = false
	match_clock.clock_running = false
	exit_flag = false
	_sub_tick_callback = Callable()
	_match_end_callback = Callable()
	_result_tick_callback = Callable()
	_match_controller = null
	for c: GameComponent in active_components:
		if c != null:
			c.on_end()


# @orig_method: 0x00704AFA CGameStage::CheckCollidingObject
# @c_ref: ca_part1.c:626594-626626 (sub_704AFA -> sub_6E21DB -> sub_6DA1B6 -> bomber+492)
func check_colliding_object(bomber: Variant, matcher: Callable = Callable()) -> Variant:
	var ctx_obj: GameContext = get_active_context()
	if ctx_obj == null or bomber == null:
		return null
	var mgr: CollidingObjectMan = ctx_obj.get_colliding_object_man()
	if mgr == null:
		return null
	if matcher.is_valid():
		return mgr.query_colliding(matcher)
	var b_obj := bomber as Object
	var rect: Rect2i = Rect2i()
	if b_obj != null and b_obj.has_method("get_collision_rect"):
		rect = b_obj.call("get_collision_rect")
	elif "tile_pos" in bomber:
		rect = Rect2i(bomber.get("tile_pos"), Vector2i.ONE)
	var hit: Dictionary = mgr.query_colliding_rect(rect)
	if not hit.is_empty():
		if b_obj != null and b_obj.has_method("on_colliding_object_hit"):
			b_obj.call("on_colliding_object_hit", hit)
		return hit
	return null


# @orig_method: 0x00704B85 CGameStage::CheckEffectArea
# @c_ref: ca_part1.c:626629-626645 (sub_704B85 -> sub_6E21DB -> sub_6DA2EA -> bomber+496)
func check_effect_area(bomber: Variant, point: Vector2i = Vector2i.ZERO) -> Dictionary:
	var ctx_obj: GameContext = get_active_context()
	if ctx_obj == null or bomber == null:
		return {}
	var mgr: CollidingObjectMan = ctx_obj.get_colliding_object_man()
	if mgr == null:
		return {}
	var query_pt: Vector2i = point
	if query_pt == Vector2i.ZERO and bomber is Object and "tile_pos" in bomber:
		query_pt = bomber.get("tile_pos")
	var hit: Dictionary = mgr.query_effect_area(query_pt, query_pt)
	if not hit.is_empty() and bomber is Object and (bomber as Object).has_method("on_effect_area"):
		(bomber as Object).call("on_effect_area", hit)
	return hit


# @orig_method: 0x00702AA6 CGameStage::CheckInteraction
# @c_ref: ca_part1.c:624928-624974 (sub_702AA6 -> sub_6E413C -> bomber+484)
func check_interaction(bomber: Variant, a2: int = 0, a3: int = 0, a4: int = 0, a5: int = 0) -> int:
	var ctx_obj: GameContext = get_active_context()
	if ctx_obj == null or bomber == null:
		return 0
	var hit_id: int = ctx_obj.query_interaction(a2, a3, a4, a5)
	if hit_id != 0 and bomber is Object and (bomber as Object).has_method("on_interaction_hit"):
		var elapsed_ms: int = match_clock.get_elapsed_ms() if match_clock != null else 0
		(bomber as Object).call("on_interaction_hit", hit_id, elapsed_ms)
	return hit_id


# @orig_method: 0x0070B993 CGameStage::OnBomberRescue (vtable+604)
# @c_ref: ca_part1.c:632478-632500 (sub_70B993)
func on_bomber_rescue(victim: Variant, victim_slot: int, rescuer_slot: int) -> void:
	if victim is Object and (victim as Object).has_method("rescue_from_bubble"):
		(victim as Object).call("rescue_from_bubble", rescuer_slot)
	pending_stage_events.append({
		"opcode": 12,
		"kind": "rescue",
		"score_event": 4,
		"victim_slot": victim_slot,
		"rescuer_slot": rescuer_slot,
	})


# @orig_method: 0x007172E7 CGameStage::OnBomberPop (vtable+600)
# @c_ref: ca_part1.c:641925-641953 (sub_7172E7)
func on_bomber_pop(victim: Variant, victim_slot: int, killer_slot: int) -> void:
	if victim is Object and (victim as Object).has_method("pop_bubble"):
		(victim as Object).call("pop_bubble", killer_slot)
	pending_stage_events.append({
		"opcode": 13,
		"kind": "pop",
		"score_event": 6 if killer_slot != -1 else 0,
		"victim_slot": victim_slot,
		"killer_slot": killer_slot,
	})


# @orig_method: 0x00716B75 CGameStage::CheckBomberRescueOrPop
# @c_ref: ca_part1.c:641485-641684 (sub_716B75 -> +600 sub_7172E7 / +604 sub_70B993)
func check_bomber_rescue_pop(bomber: Variant, bombers: Array = []) -> Dictionary:
	if bomber == null or not (bomber is Object):
		return {}
	var b_obj := bomber as Object
	var is_trapped: bool = bool(b_obj.call("is_trapped")) if b_obj.has_method("is_trapped") else false
	if not is_trapped:
		# TODO_VERIFY: non-trapped monster/object 40x40 overlap (area >= 400) -> opcode 136 / ride unmount.
		return {}
	var trap_ticks: int = int(b_obj.call("get_trap_ticks")) if b_obj.has_method("get_trap_ticks") else 0
	var b_slot: int = int(bomber.get("slot_id")) if "slot_id" in bomber else 0
	if trap_ticks < trap_min_ticks:
		return {}
	if trap_max_ticks > 0 and trap_ticks >= trap_max_ticks:
		on_bomber_pop(bomber, b_slot, -1)
		return {"action": "auto_pop", "victim_slot": b_slot, "actor_slot": -1}
	var b_pos: Vector2i = bomber.get("pixel_pos") if "pixel_pos" in bomber else Vector2i.ZERO
	var b_rect := Rect2i(b_pos.x, b_pos.y - 39, 40, 40)
	var b_team: int = int(bomber.get("team_id")) if "team_id" in bomber else -1
	for other in bombers:
		if other == null or other == bomber or not (other is Object):
			continue
		var o_obj := other as Object
		if o_obj.has_method("is_alive") and not bool(o_obj.call("is_alive")):
			continue
		var o_pos: Vector2i = other.get("pixel_pos") if "pixel_pos" in other else Vector2i.ZERO
		var o_rect := Rect2i(o_pos.x, o_pos.y - 39, 40, 40)
		var inter: Rect2i = b_rect.intersection(o_rect)
		if inter.size.x * inter.size.y >= 400:
			var o_slot: int = int(other.get("slot_id")) if "slot_id" in other else -1
			var o_team: int = int(other.get("team_id")) if "team_id" in other else -2
			if b_team >= 0 and b_team == o_team:
				on_bomber_rescue(bomber, b_slot, o_slot)
				return {"action": "rescue", "victim_slot": b_slot, "actor_slot": o_slot}
			else:
				on_bomber_pop(bomber, b_slot, o_slot)
				return {"action": "pop", "victim_slot": b_slot, "actor_slot": o_slot}
	return {}


# @orig_method: 0x00718CF3 CGameStage::StepBomberInteractions
# @c_ref: ca_part1.c:643105-643148 (sub_718CF3 -> sub_704AFA, sub_716B75, sub_702AA6, sub_704B85)
func step_bomber_interactions(bombers: Array = [], matcher: Callable = Callable()) -> Array[Dictionary]:
	var target_list: Array = bombers
	if target_list.is_empty() and game_context != null:
		target_list = game_context.bombers
	var results: Array[Dictionary] = []
	for b in target_list:
		if b == null:
			continue
		var col_hit: Variant = check_colliding_object(b, matcher)
		var rp_res: Dictionary = check_bomber_rescue_pop(b, target_list)
		var inter_id: int = check_interaction(b)
		var ea_hit: Dictionary = check_effect_area(b)
		if col_hit != null or not rp_res.is_empty() or inter_id != 0 or not ea_hit.is_empty():
			results.append({
				"bomber": b,
				"colliding": col_hit,
				"rescue_pop": rp_res,
				"interaction_id": inter_id,
				"effect_area": ea_hit,
			})
	return results


# @orig_method: 0x00709A38 CGameStage::OnPacketMatchStart (opcode 191)
# @c_ref: ca_part1.c:630738-630892 (sub_709A38)
@warning_ignore("integer_division")
func on_packet_match_start(pkt: Dictionary) -> void:
	match_started_flag = true
	var p_time_ms: int = int(pkt.get("time_limit_ms", time_limit_ms))
	match_seed_a = int(pkt.get("seed_a", 0))
	match_seed_b = int(pkt.get("seed_b", 0))
	match_mode_byte = int(pkt.get("mode_byte", 0)) & 0xFF
	start_match(p_time_ms, 0)
	if pkt.has("shield_ms") and pkt["shield_ms"] is Array and (pkt["shield_ms"] as Array).size() >= 4:
		var sm: Array = pkt["shield_ms"] as Array
		shield_cooldown_ticks = [int(sm[0]) / 30, int(sm[1]) / 30, int(sm[2]) / 30, int(sm[3]) / 30]
	for c: GameComponent in active_components:
		if c != null:
			c.on_start()


# @orig_method: 0x0070E9FC CGameStage::BuildItemSyncPacket (opcode 141)
# @c_ref: ca_part1.c:635138-635179 (sub_70E9FC)
func build_item_sync_packet(items: Array[Vector2i], ctx_id: int = 0, room_id: int = 0) -> Dictionary:
	var count: int = clampi(items.size(), 0, 3)
	if count <= 0:
		return {}
	var coords: Array[Vector2i] = []
	for i: int in range(count):
		coords.append(items[i])
	return {
		"opcode": 141,
		"ctx_id": ctx_id,
		"room_id": room_id,
		"count": count,
		"coords": coords,
	}


# @orig_method: 0x00707F0F CGameStage::BuildMatchEndPacket (opcode 192)
# @c_ref: ca_part1.c:629138-629206 (sub_707F0F)
func build_match_end_packet(local_player_count: int = 1, slot_stats: Array[Dictionary] = []) -> Dictionary:
	if end_packet_sent:
		return {}
	end_packet_sent = true
	var clamped_players: int = mini(maxi(local_player_count, 0), 2)
	var entries: Array[Dictionary] = []
	for i: int in range(clamped_players):
		entries.append(slot_stats[i] if i < slot_stats.size() else {})
	return {
		"opcode": 192,
		"local_players": clamped_players,
		"entries": entries,
	}


# @orig_method: 0x00719A3C CGameStage::OnPacket311 (opcode 311, sub_cmd == 5)
# @c_ref: ca_part1.c:643915-644029 (sub_719A3C)
func on_packet_311(pkt: Dictionary) -> Array[Dictionary]:
	if int(pkt.get("sub_cmd", -1)) != 5:
		return []
	var raw_items: Array = pkt.get("items", []) as Array
	var parsed: Array[Dictionary] = []
	var pm: PlayMap = game_context.get_play_map() if game_context != null else null
	for rec in raw_items:
		if not (rec is Dictionary):
			continue
		var d: Dictionary = rec as Dictionary
		var item := {
			"id": int(d.get("id", 0)),
			"x": int(d.get("x", 0)),
			"y": int(d.get("y", 0)),
			"flag_v8": int(d.get("flag_v8", 0)) & 0xFF,
			"flag_v23": int(d.get("flag_v23", 0)) & 0xFF,
		}
		parsed.append(item)
		if int(item["flag_v8"]) == 0:
			pending_stage_events.append({"opcode": 203, "x": item["x"], "y": item["y"]})
			if pm != null and pm.has_method("on_tile_trigger_c"):
				pm.call("on_tile_trigger_c", int(item["y"]), int(item["x"]))
	for c: GameComponent in active_components:
		if c != null and c.has_method("on_packet_311_items"):
			c.call("on_packet_311_items", parsed)
	return parsed


# @orig_method: 0x0071B631 CGameStage::OnPacket
# @c_ref: ca_part1.c:645323-645795 (sub_71B631)
func on_packet(opcode: int, pkt: Dictionary = {}) -> bool:
	match opcode:
		20:
			return true
		173:
			if bool(pkt.get("force_exit", false)):
				request_exit_stage(false)
			return true
		191:
			on_packet_match_start(pkt)
			return true
		192:
			finish_match(int(pkt.get("result", GameplayEnums.EGameResult.RESULT_DRAW)))
			if pkt.has("result_rows") and pkt["result_rows"] is Array:
				if result_document == null:
					result_document = GameResultDocument.new()
				var rows_typed: Array[Dictionary] = []
				for r in (pkt["result_rows"] as Array):
					if r is Dictionary:
						rows_typed.append(r as Dictionary)
				result_document.populate_result(rows_typed, int(pkt.get("winning_team", -1)))
			return true
		311:
			on_packet_311(pkt)
			return true
	# LABEL_138 fallback: strategy (+48), then active components (+64).
	if game_strategy != null and game_strategy.has_method("on_packet"):
		if bool(game_strategy.call("on_packet", opcode, pkt)):
			return true
	var handled: bool = false
	for c: GameComponent in active_components:
		if c != null and c.has_method("on_packet"):
			if bool(c.call("on_packet", opcode, pkt)):
				handled = true
	return handled


# MISSING_SYMBOL — JUMPOUT(0x132171E) in code_0311.c:sub_705AF4 (ca_part1.c:627462)
# Only caller in calls.txt: code_0320.c:sub_715E1B when tick % 50 == 0.
# TODO_VERIFY: Body jumps outside analyzed code; provide handler only after target disassembly is verified.
var sub_705af4_cb: Callable = Callable()

# MISSING_SYMBOL — JUMPOUT(0x1329638) in code_0318.c:sub_712006 (ca_part1.c:638228)
# Only caller in calls.txt: code_0320.c:sub_715E1B when sub_6FFFE2 && tick % 10 == 0.
# TODO_VERIFY: Body jumps outside analyzed code; provide handler only after target disassembly is verified.
var sub_712006_cb: Callable = Callable()
