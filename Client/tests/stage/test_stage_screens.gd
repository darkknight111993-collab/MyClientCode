# @orig_class: CChatStage
# @orig_class: CChattingStage
# @orig_class: CCreditStage
# @orig_class: CExchangeStage
# @orig_class: CHiddenCatchGameStage
# @orig_class: CHiddenCatchPrepareStage
# @orig_class: CHiddenCatchSinglePrepareStage
# @orig_class: CLobbySquareStage
# @orig_class: CLobbyStage
# @orig_class: CLoginStage
# @orig_class: CMagicBookMarketStage
# @orig_class: CPrepareStage
# @orig_class: CSelectServerStage
# @orig_class: CSessionStage
# @orig_class: CSlotStage
# @orig_class: CSquareStage
# @orig_class: CTakeCareOfEventWidgetForLobbyStage
# @orig_class: CTakeCareOfEventWidgetForPrepareStage
# @orig_class: CUserMarketStage
class_name TestStageScreens
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func run() -> Array[String]:
	var failures: Array[String] = []

	var chat_st: ChatStage = ChatStage.new()
	chat_st.mute_user("spammer")
	_check(not chat_st.append_chat_message("spammer", "hi"), "ChatStage mute filter", failures)
	_check(chat_st.append_chat_message("hero", "hello"), "ChatStage message append", failures)

	var sess_st: SessionStage = SessionStage.new()
	sess_st.open_session(10, 1, 8)
	_check(sess_st.session_active and sess_st.session_id == 10, "SessionStage open", failures)

	var slot_st: SlotStage = SlotStage.new()
	_check(slot_st.occupy_slot(0, 101, 0) and slot_st.set_slot_ready(0, true), "SlotStage occupy and ready", failures)

	var prep_st: PrepareStage = PrepareStage.new()
	prep_st.occupy_slot(0, 1, 0)
	prep_st.occupy_slot(1, 2, 1)
	prep_st.set_slot_ready(1, true)
	_check(prep_st.start_room_match() and prep_st.next_stage_id == StageEnums.EStageId.STAGE_GAME, "PrepareStage launch match", failures)

	var login_st: LoginStage = LoginStage.new()
	_check(login_st.begin_login("player1"), "LoginStage begin login", failures)
	login_st.complete_login(true)
	_check(login_st.next_stage_id == StageEnums.EStageId.STAGE_SELECT_SERVER, "LoginStage transition", failures)

	var srv_st: SelectServerStage = SelectServerStage.new()
	srv_st.set_channels([
		{"id": 1, "channel_id": 1, "type": StageEnums.EChannelType.CHANNEL_NOVICE, "users": 10, "max_users": 200},
		{"id": 2, "channel_id": 2, "type": StageEnums.EChannelType.CHANNEL_FREE, "users": 200, "max_users": 200},
		{"id": 901, "channel_id": 901, "type": StageEnums.EChannelType.CHANNEL_FREE, "users": 5, "max_users": 200, "is_hc": true},
	])
	_check(srv_st.compute_recommended_channel(3) == 1 and srv_st.active_tab_index == 0, "SelectServerStage recommend lv<=5", failures)
	_check(not srv_st.set_active_tab(-1) and not srv_st.set_active_tab(5), "SelectServerStage tab bounds no wrap", failures)
	srv_st.toggle_game_mode()
	_check(srv_st.game_mode == SelectServerStage.EGameMode.MODE_HC and srv_st.get_filtered_channels().size() == 1, "SelectServerStage HC filter", failures)
	_check(not srv_st.validate_channel_entry({"users": 200, "max_users": 200}, 5, false).is_empty(), "SelectServerStage full channel check", failures)
	srv_st.select_channel(1, 2, StageEnums.EChannelType.CHANNEL_LOBBY_SQUARE)
	_check(srv_st.next_stage_id == StageEnums.EStageId.STAGE_LOBBY_SQUARE, "SelectServerStage square transition", failures)

	var lobby_st: LobbyStage = LobbyStage.new()
	lobby_st.upsert_room(1, "Fun Room", StageEnums.ERoomState.ROOM_WAITING)
	lobby_st.upsert_room(2, "Busy Room", StageEnums.ERoomState.ROOM_PLAYING)
	lobby_st.filter_waiting_only = true
	_check(lobby_st.get_visible_rooms().size() == 1, "LobbyStage waiting room filter", failures)

	var ex_st: ExchangeStage = ExchangeStage.new()
	ex_st.add_offer(0, 100)
	ex_st.add_offer(1, 200)
	_check(not ex_st.confirm_exchange(0) and ex_st.confirm_exchange(1), "ExchangeStage dual confirmation", failures)

	var hc_single: HiddenCatchSinglePrepareStage = HiddenCatchSinglePrepareStage.new()
	hc_single.unlock_stage(1)
	_check(hc_single.select_single_stage(1), "HiddenCatchSinglePrepareStage stage unlock", failures)

	var hc_game: HiddenCatchGameStage = HiddenCatchGameStage.new()
	hc_game.configure_round(1, 2)
	_check(hc_game.record_find(1, 150) and hc_game.game_result == GameplayEnums.EGameResult.RESULT_WIN and hc_game.game_mode == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, "HiddenCatchGameStage win on all found", failures)

	var credit_st: CreditStage = CreditStage.new()
	var chatting_st: ChattingStage = ChattingStage.new()
	var hc_prep: HiddenCatchPrepareStage = HiddenCatchPrepareStage.new()
	var lobby_sq: LobbySquareStage = LobbySquareStage.new()
	var sq_st: SquareStage = SquareStage.new()
	var mb_market: MagicBookMarketStage = MagicBookMarketStage.new()
	var user_market: UserMarketStage = UserMarketStage.new()
	var w_lobby: TakeCareOfEventWidgetForLobbyStage = TakeCareOfEventWidgetForLobbyStage.new()
	var w_prep: TakeCareOfEventWidgetForPrepareStage = TakeCareOfEventWidgetForPrepareStage.new()
	_check(credit_st.advance_credits(40000, 1000.0), "CreditStage scroll finish", failures)
	_check(chatting_st != null and hc_prep.game_mode == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH and lobby_sq.map_theme == MapEnums.EMapTheme.THEME_SQUARE and sq_st.game_mode == GameplayEnums.EGameMode.MODE_SQUARE, "Remaining stages instantiation and enum bindings", failures)
	mb_market.buyer_balance = 500
	mb_market.add_listing(10, 300, 1)
	_check(mb_market.purchase_listing(0) and mb_market.buyer_balance == 200, "MagicBookMarketStage purchase", failures)
	user_market.register_market_item(1, 50, "Super Bubble")
	_check(user_market.filter_by_keyword("bubble").size() == 1, "UserMarketStage keyword filter", failures)
	_check(w_lobby.add_care_progress(100, 100), "Lobby event widget threshold", failures)
	w_prep.care_points = 100
	_check(w_prep.claim_reward(100), "Prepare event widget reward claim", failures)

	return failures
