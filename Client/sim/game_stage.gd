# @orig_class: CGameStage
# @status: done
class_name GameStage
extends Stage

const COUNTDOWN_SFX_ID: int = 165
const COUNTDOWN_MIN_MS: int = 1001
const COUNTDOWN_MAX_OFFSET: int = 0x2326 # 9999 - 1001 = 8998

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
static func is_mon_season2_theme(map_theme_id: int) -> bool:
	return map_theme_id == 113 or map_theme_id == 115


# @orig_method: 0x00988BAD IsStageClearTheme (ca_part2.c:269076-269079 / code_0578.c)
static func is_stage_clear_theme(map_theme_id: int) -> bool:
	return map_theme_id == 131 or map_theme_id == 134 or map_theme_id == 132 or map_theme_id == 136


func _apply_default_hud_layout() -> void:
	chat_rect = Rect2i(25, 463, 442, 66)
	chat_input_rect = Rect2i(25, 539, 438, 12)
	notice_rect = Rect2i(647, 38, 140, 12)
	chat_bg_asset = ""


# @orig_method: 0x00700F05 CGameStage::CreateStrategy
func create_strategy_c(
	cpp_game_type: int,
	map_theme_id: int = -1,
	is_bonus_stage: bool = false,
	local_player_count: int = 1
) -> GameStrategy:
	if cpp_game_type == 17:
		game_strategy = RPGGameStrategy.new()
		chat_rect = Rect2i(25, 413, 442, 66)
		chat_input_rect = Rect2i(27, 481, 570, 12)
		notice_rect = Rect2i(145, 7, 565, 12)
		chat_bg_asset = "RPG/RPG_ChatBg"
		return game_strategy
	if is_bonus_stage:
		game_strategy = NormalGameStrategy.new(0)
		_apply_default_hud_layout()
		return game_strategy
	if cpp_game_type == 18 or cpp_game_type == 21 or cpp_game_type == 25:
		game_strategy = NormalGameStrategy.new(1)
		_apply_default_hud_layout()
		return game_strategy
	if is_mon_season2_theme(map_theme_id):
		game_strategy = MonSeason2GameStrategy.new()
		notice_rect = Rect2i(145, 7, 462, 12)
		chat_bg_asset = ""
		if local_player_count <= 1:
			chat_rect = Rect2i(25, 457, 442, 66)
			chat_input_rect = Rect2i(27, 525, 570, 12)
		else:
			chat_rect = Rect2i(25, 442, 442, 66)
			chat_input_rect = Rect2i(27, 500, 570, 12)
		return game_strategy
	if map_theme_id == 114:
		game_strategy = ConfusedFightGameStrategy.new()
		_apply_default_hud_layout()
		return game_strategy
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


# @orig_method: 0x0070B57D CGameStage::CheckAliveTeamsEnd
func check_alive_teams_end(alive_team_ids: Array[int], suppress_auto_end: bool = false) -> bool:
	if round_state == StageEnums.EGameRoundState.ROUND_RESULT or suppress_auto_end:
		return false
	var distinct: Dictionary = {}
	for tid: int in alive_team_ids:
		if tid >= 0:
			distinct[tid] = true
	return distinct.size() <= 1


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


# @orig_method: 0x0071BF9A CGameStage::OnMatchTick
func on_match_tick(ticks: int, start_tick: int) -> void:
	match_tick_count += 1
	for i in range(ticks):
		step_screen_shake()
		if exit_flag or match_paused:
			break
		if _sub_tick_callback.is_valid():
			_sub_tick_callback.call(start_tick + i)
		update_components(GameObject.TICK_MS)
		update_game_wnds()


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


# MISSING_SYMBOL — JUMPOUT(0x132171E) in code_0311.c:sub_705AF4 (ca_part1.c:627462)
# Only caller in calls.txt: code_0320.c:sub_715E1B when tick % 50 == 0.
# TODO_VERIFY: Body jumps outside analyzed code; provide handler only after target disassembly is verified.
var sub_705af4_cb: Callable = Callable()

# MISSING_SYMBOL — JUMPOUT(0x1329638) in code_0318.c:sub_712006 (ca_part1.c:638228)
# Only caller in calls.txt: code_0320.c:sub_715E1B when sub_6FFFE2 && tick % 10 == 0.
# TODO_VERIFY: Body jumps outside analyzed code; provide handler only after target disassembly is verified.
var sub_712006_cb: Callable = Callable()
