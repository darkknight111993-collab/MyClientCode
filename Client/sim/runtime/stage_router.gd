# @orig_class: StageRouter (Godot extraction of CMainWnd stage factory/lifecycle; no RTTI in ca.exe)
# @c_ref: ca_part2.c:sub_8F8C88 (L146805-146835: 0->CGameStage 22288B, 1->CHiddenCatchGameStage 24384B), sub_8F8EEC (L146991-147015, JUMPOUT 0x138E546 # TODO_VERIFY)
class_name StageRouter
extends RefCounted

var ctx: AppContext = null
var current_stage: Stage = null
var active_match: MatchController = null
var total_ticks: int = 0
var _stage_changed_cb: Callable = Callable()


func _init(p_ctx: AppContext = null) -> void:
	ctx = p_ctx if p_ctx != null else AppContext.new()
	current_stage = null
	active_match = null
	total_ticks = 0


func set_stage_changed_callback(cb: Callable) -> void:
	_stage_changed_cb = cb


func create_stage(stage_id: int) -> Stage:
	match stage_id:
		StageEnums.EStageId.STAGE_LOGIN:
			return LoginStage.new()
		StageEnums.EStageId.STAGE_SELECT_SERVER:
			return SelectServerStage.new()
		StageEnums.EStageId.STAGE_LOBBY:
			return LobbyStage.new()
		StageEnums.EStageId.STAGE_PREPARE:
			return PrepareStage.new()
		StageEnums.EStageId.STAGE_GAME:
			return GameStage.new()
		StageEnums.EStageId.STAGE_SQUARE:
			return SquareStage.new()
		StageEnums.EStageId.STAGE_LOBBY_SQUARE:
			return LobbySquareStage.new()
		StageEnums.EStageId.STAGE_SLOT:
			return SlotStage.new()
		StageEnums.EStageId.STAGE_EXCHANGE:
			return ExchangeStage.new()
		StageEnums.EStageId.STAGE_MAGIC_BOOK_MARKET:
			return MagicBookMarketStage.new()
		StageEnums.EStageId.STAGE_USER_MARKET:
			return UserMarketStage.new()
		StageEnums.EStageId.STAGE_CREDIT:
			return CreditStage.new()
		StageEnums.EStageId.STAGE_SESSION:
			return SessionStage.new()
		StageEnums.EStageId.STAGE_CHAT:
			return ChatStage.new()
		StageEnums.EStageId.STAGE_CHATTING:
			return ChattingStage.new()
		StageEnums.EStageId.STAGE_HIDDEN_CATCH_PREPARE:
			return HiddenCatchPrepareStage.new()
		StageEnums.EStageId.STAGE_HIDDEN_CATCH_SINGLE_PREPARE:
			return HiddenCatchSinglePrepareStage.new()
		StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME:
			return HiddenCatchGameStage.new()
		_:
			return Stage.new(stage_id)


static func get_default_stage_bgm(stage_id: int) -> String:
	match stage_id:
		StageEnums.EStageId.STAGE_LOGIN:
			return "Mp3/StageLogin"
		StageEnums.EStageId.STAGE_SELECT_SERVER:
			return "Mp3/StageChannel"
		StageEnums.EStageId.STAGE_LOBBY, StageEnums.EStageId.STAGE_PREPARE, StageEnums.EStageId.STAGE_LOBBY_SQUARE, StageEnums.EStageId.STAGE_SQUARE:
			return "Mp3/Prepare"
		StageEnums.EStageId.STAGE_HIDDEN_CATCH_PREPARE, StageEnums.EStageId.STAGE_HIDDEN_CATCH_SINGLE_PREPARE:
			return "Mp3/hiddencatch_prepare"
		StageEnums.EStageId.STAGE_HIDDEN_CATCH_GAME:
			return "Mp3/hiddencatch_Normalmode"
		_:
			return ""


func enter_stage(stage_id: int, now_ms: int = 0) -> Stage:
	if current_stage != null:
		current_stage.set_transition_callback(Callable())
		current_stage.on_leave()
	if stage_id != StageEnums.EStageId.STAGE_GAME:
		if active_match != null:
			active_match.dispose()
			active_match = null

	var next_stage: Stage = create_stage(stage_id)
	if next_stage is PrepareStage and ctx != null:
		(next_stage as PrepareStage).configure_for_mode(ctx.selected_game_mode)
	next_stage.set_transition_callback(Callable(self, "_on_stage_transition_requested"))
	current_stage = next_stage
	current_stage.on_enter(now_ms)
	var bgm: String = current_stage.active_bgm
	if bgm.is_empty():
		bgm = get_default_stage_bgm(stage_id)
		if not bgm.is_empty():
			current_stage.active_bgm = bgm
	if not bgm.is_empty():
		ctx.sound_man.play_bgm(bgm)
	if _stage_changed_cb.is_valid():
		_stage_changed_cb.call(current_stage)
	return current_stage


func enter_shop_stage(now_ms: int = 0) -> ShopStageNew:
	if current_stage != null:
		current_stage.set_transition_callback(Callable())
		current_stage.on_leave()
	if active_match != null:
		active_match.dispose()
		active_match = null
	var shop_st: ShopStageNew = ShopStageNew.new()
	shop_st.set_transition_callback(Callable(self, "_on_stage_transition_requested"))
	current_stage = shop_st
	current_stage.on_enter(now_ms)
	var bgm: String = current_stage.active_bgm if not current_stage.active_bgm.is_empty() else "Mp3/Prepare"
	ctx.sound_man.play_bgm(bgm)
	if _stage_changed_cb.is_valid():
		_stage_changed_cb.call(current_stage)
	return shop_st


func start_quick_match(map_data: Dictionary, id_to_name: Dictionary = {}, p_map_name: String = "", bot_count: int = 1, now_ms: int = 0, p_seed: int = 1337) -> MatchController:
	if active_match != null:
		active_match.dispose()
		active_match = null
	var st: Stage = enter_stage(StageEnums.EStageId.STAGE_GAME, now_ms)
	var gs: GameStage = st as GameStage
	if gs != null:
		gs.game_mode = ctx.selected_game_mode
	active_match = MatchController.new(ctx, gs)
	if gs != null:
		gs.bind_match_controller(active_match)
		gs.set_sub_tick_callback(Callable(active_match, "_on_stage_sub_tick"))
		gs.set_result_tick_callback(Callable(active_match, "_on_stage_result_tick"))
	active_match.load_map(map_data, id_to_name, p_map_name, bot_count, p_seed)
	return active_match


func start_match_from_context(map_data: Dictionary, id_to_name: Dictionary = {}, now_ms: int = 0, p_seed: int = 1337) -> MatchController:
	return start_quick_match(map_data, id_to_name, ctx.selected_map_name, ctx.room_bot_count, now_ms, p_seed)


func dispose() -> void:
	_stage_changed_cb = Callable()
	if active_match != null:
		active_match.dispose()
		active_match = null
	if current_stage != null:
		current_stage.set_transition_callback(Callable())
		current_stage.on_leave()
		current_stage = null
	ctx = null


func _on_stage_transition_requested(target_stage_id: int) -> void:
	if target_stage_id >= 0:
		enter_stage(target_stage_id, total_ticks * GameObject.TICK_MS)


func step_tick(now_ms: int = 0) -> void:
	if ctx == null:
		return
	total_ticks += 1
	if ctx.dynamic_map_man != null and ctx.dynamic_map_man.running:
		ctx.dynamic_map_man.step(GameObject.TICK_MS)
	if current_stage != null:
		current_stage.on_update(1, total_ticks, now_ms)
		if current_stage is GameStage:
			for sid: int in (current_stage as GameStage).drain_emitted_sounds():
				ctx.emit_sound(sid)
