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

	# Prepare Stage C-parity checks (GameMode, BGM, Backgrounds, Slots, Real Asset Paths, Team Bar, Map Info)
	_check(GameplayEnums.to_cpp_game_type(GameplayEnums.EGameMode.MODE_RPG) == 17 and GameplayEnums.to_cpp_game_type(GameplayEnums.EGameMode.MODE_AI_BATTLE) == 16 and GameplayEnums.to_cpp_game_type(GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT) == 18 and GameplayEnums.to_cpp_game_type(GameplayEnums.EGameMode.MODE_HIDDEN_CATCH) == 28, "GameplayEnums C++ GameType ID mapping", failures)

	_check(PrepareStage.get_layout_for_mode(GameplayEnums.EGameMode.MODE_LADDER) == PrepareStage.LAYOUT_LADDER and PrepareStage.get_max_slots_for_mode(GameplayEnums.EGameMode.MODE_LADDER) == 3, "PrepareStage Ladder uses 3-slot layout", failures)
	_check(PrepareStage.get_layout_for_mode(GameplayEnums.EGameMode.MODE_BONUS) == PrepareStage.LAYOUT_PRACTICE and PrepareStage.get_max_slots_for_mode(GameplayEnums.EGameMode.MODE_BONUS) == 2, "PrepareStage Bonus uses 2-slot layout", failures)
	_check(PrepareStage.get_layout_for_mode(GameplayEnums.EGameMode.MODE_SQUARE) == PrepareStage.LAYOUT_PRACTICE and PrepareStage.get_max_slots_for_mode(GameplayEnums.EGameMode.MODE_SQUARE) == 2, "PrepareStage Square uses 2-slot layout", failures)
	_check(PrepareStage.get_max_slots_for_mode(GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE) == 1 and PrepareStage.get_max_slots_for_mode(GameplayEnums.EGameMode.MODE_HIDDEN_CATCH) == 4, "PrepareStage HC Single=1 / HC=4 slots", failures)

	var bgm_ctx := AppContext.new()
	var bgm_router := StageRouter.new(bgm_ctx)
	for m_id: int in [
		GameplayEnums.EGameMode.MODE_NORMAL,
		GameplayEnums.EGameMode.MODE_MONSTER,
		GameplayEnums.EGameMode.MODE_AI_BATTLE,
		GameplayEnums.EGameMode.MODE_LADDER,
		GameplayEnums.EGameMode.MODE_RPG,
		GameplayEnums.EGameMode.MODE_PRACTICE,
		GameplayEnums.EGameMode.MODE_BONUS,
	]:
		bgm_ctx.selected_game_mode = m_id
		var ps_m: PrepareStage = bgm_router.enter_stage(StageEnums.EStageId.STAGE_PREPARE, 0) as PrepareStage
		_check(ps_m != null and ps_m.active_bgm == "Mp3/Prepare" and bgm_ctx.sound_man.bgm_track == "Mp3/Prepare", "PrepareStage mode %d uses Mp3/Prepare" % m_id, failures)
	for hc_m: int in [GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE]:
		bgm_ctx.selected_game_mode = hc_m
		var ps_hc: PrepareStage = bgm_router.enter_stage(StageEnums.EStageId.STAGE_PREPARE, 0) as PrepareStage
		_check(ps_hc != null and ps_hc.active_bgm == "Mp3/hiddencatch_prepare" and bgm_ctx.sound_man.bgm_track == "Mp3/hiddencatch_prepare", "PrepareStage HiddenCatch mode %d uses Mp3/hiddencatch_prepare" % hc_m, failures)
	_check(hc_prep.get_bgm_name() == "Mp3/hiddencatch_prepare" and hc_single.get_bgm_name() == "Mp3/hiddencatch_prepare", "HiddenCatchPrepareStage uses Mp3/hiddencatch_prepare", failures)

	_check(CAUISkinRegistry.get_stage_backgrounds("prepare") == ["Prepare/CAStage_1", "Prepare/CAStage"], "CAUISkinRegistry prepare bg", failures)
	_check(CAUISkinRegistry.get_stage_backgrounds("prepare_ai_battle") == ["Prepare/CAStage_1", "Prepare/CAStage"], "CAUISkinRegistry prepare_ai_battle uses 8-slot Prepare/CAStage_1", failures)
	_check(CAUISkinRegistry.get_stage_backgrounds("prepare_ladder") == ["Prepare/CAStageLadder_1", "Prepare/CAStageLadder"], "CAUISkinRegistry prepare_ladder bg", failures)
	_check(CAUISkinRegistry.get_stage_backgrounds("prepare_bonus") == ["Prepare/CAStageSquare_1", "Prepare/CAStageSquare"] and CAUISkinRegistry.get_stage_backgrounds("prepare_practice") == ["Prepare/CAStageSquare_1", "Prepare/CAStageSquare"], "CAUISkinRegistry prepare_bonus/practice bg", failures)
	_check(CAUISkinRegistry.get_stage_backgrounds("prepare_rpg") == ["RPG/CAStagePrepare"] and CAUISkinRegistry.get_stage_backgrounds("prepare_hc") == ["Prepare_HC/CAStageHiddenCatch"], "CAUISkinRegistry prepare_rpg/hc bg", failures)
	_check(CAUISkinRegistry.get_button_candidates("prepare_ai_stage_overlay").is_empty() and CAUISkinRegistry.get_button_candidates("prepare_slot_ai_close").is_empty(), "CAUISkinRegistry removes fake overlay & slot_ai_close", failures)
	_check(CAUISkinRegistry.get_button_candidates("prepare_char_rand") == ["Prepare/S_Selrandom"] and CAUISkinRegistry.get_button_candidates("prepare_char_lock") == ["Etc/SelCharLocked"] and CAUISkinRegistry.get_button_candidates("prepare_sf_logo") == ["Lobby/Superfighterspicon"], "CAUISkinRegistry authentic Prepare/Etc/Lobby paths", failures)
	_check(CAUISkinRegistry.get_button_candidates("prepare_chainfo_random_sf") == ["Etc/ChaInfo_Random_SFS", "Etc/ChaInfo_Random"], "CAUISkinRegistry prepare_chainfo_random_sf uses ChaInfo_Random_SFS", failures)
	_check(CAUISkinRegistry.get_button_candidates("prepare_practice_banner") == ["PraticePrepare/Practice_Title"] and CAUISkinRegistry.get_button_candidates("prepare_bonus_banner") == ["BonusPrepare/Practice_Title_Bonus"] and CAUISkinRegistry.get_button_candidates("prepare_heart") == ["Prepare/HeartPoint_Bt_Vote"], "CAUISkinRegistry authentic Practice/Bonus/Heart paths", failures)
	_check(CAUISkinRegistry.get_button_candidates("prepare_slot_rpg_open") == ["RPG/RPG_PRE_Bt_Slot-Open"] and CAUISkinRegistry.get_button_candidates("prepare_slot_rpg_close") == ["RPG/RPG_PRE_Bt_Slot-Close"] and CAUISkinRegistry.get_button_candidates("prepare_rpg_img") == ["RPG/RPG_PRE_Img"], "CAUISkinRegistry authentic RPG_PRE casing", failures)

	var sv0 := CASlotViewerView.new(0)
	var sv5 := CASlotViewerView.new(5)
	_check(sv0._toggle_btn.fixed_hitbox_size == Vector2(98.0, 98.0), "CASlotViewerView std slot button hitbox is 98x98", failures)
	_check(sv0._slot_btn_skin_key(true) == "prepare_slot_open" and sv0._slot_btn_skin_key(false) == "prepare_slot_close", "CASlotViewerView closed->Open, open->Close", failures)
	_check(sv0._closed and sv5._closed, "CASlotViewerView empty slots default to closed (PRE_Bt_Slot-Open X icon)", failures)
	sv0.apply_slot_data({"occupied": false})
	_check(sv0._closed, "CASlotViewerView apply_slot_data unoccupied defaults to closed=true", failures)
	sv0.apply_slot_data({"occupied": false, "closed": false})
	_check(not sv0._closed, "CASlotViewerView apply_slot_data closed=false opens empty slot", failures)
	sv0.set_skin_mode("ai_battle")
	sv5.set_skin_mode("ai_battle")
	_check(sv0._slot_btn_skin_key(true) == "prepare_slot_open" and sv5._slot_btn_skin_key(true) == "prepare_slot_ai_open", "CASlotViewerView AI Battle uses AlBattle_Open only for slot_index >= 4", failures)
	var tmp_img_lib := CAImageLib.new(null)
	sv5._last_img_lib = tmp_img_lib
	sv5.apply_slot_data({"occupied": true, "name": "AI_Bot", "bot": true, "ready": true, "master": false})
	_check(not sv5._status_img.playing, "CASlotViewerView status strip never animates across PRE_Img frames", failures)
	sv0.set_skin_mode("rpg")
	_check(sv0._toggle_btn.fixed_hitbox_size == Vector2(131.0, 110.0) and sv0._slot_btn_skin_key(true) == "prepare_slot_rpg_open" and sv0._slot_btn_skin_key(false) == "prepare_slot_rpg_close", "CASlotViewerView RPG uses 131x110 hitbox and RPG_PRE_Bt_Slot-*", failures)
	sv0.free()
	sv5.free()

	var prep_view := PrepareStageView.new()
	_check(not ("_ai_stage_overlay" in prep_view) and prep_view._bonus_banner_img != null, "PrepareStageView removes _ai_stage_overlay and adds _bonus_banner_img", failures)
	_check(prep_view._char_info_candidates(1)[0] == "Etc/ChaInfo_Char01", "PrepareStageView uses Etc/ChaInfo_CharXX (not CharaXX)", failures)
	_check(prep_view._map_preview_candidates("Patrit01")[0] == "Theme/Patrit" and prep_view._map_preview_candidates("Camp01")[0] == "Theme/Camp", "PrepareStageView strips digits for Theme/<BaseTheme> map preview", failures)

	prep_view.apply_mode_state({"mode_id": GameplayEnums.EGameMode.MODE_AI_BATTLE, "map_name": "Patrit01", "room_title": "AI Room", "slots": []})
	_check(prep_view._use_4_team_bar and prep_view._team_btns_4[0].visible and not prep_view._team_btns_4[0].disabled and prep_view._team_btns_4[1].disabled, "PrepareStageView AI Battle shows 4-team bar with team 0 enabled & 1..3 disabled", failures)
	_check(prep_view._slot_views[0].position == Vector2(27.0, 94.0) and prep_view._slot_views[4].position == Vector2(27.0, 239.0) and prep_view._slot_views[7].visible, "PrepareStageView AI Battle places 8 slots at y=94 & y=239", failures)
	_check(prep_view._chat_view.position == Vector2(28.0, 396.0) and prep_view._chat_view.size == Vector2(391.0, 116.0) and prep_view._chat_scroll.position == Vector2(425.0, 393.0) and prep_view._chat_scroll.size == Vector2(19.0, 120.0), "PrepareStageView AI Battle uses 8-slot chat rect below bottom slots", failures)
	_check(prep_view._map_max_lbl.text.begins_with("Người :") and prep_view._map_lv_lbl.text.begins_with("Cấp") and prep_view._map_diff_lbl.text == "Sao   :", "PrepareStageView renders Vietnamese Map Info labels", failures)
	_check(prep_view._room_title_lbl.visible, "PrepareStageView Normal/AI shows room title label", failures)

	prep_view.apply_mode_state({"mode_id": GameplayEnums.EGameMode.MODE_HIDDEN_CATCH, "map_name": "Patrit01", "slots": []})
	_check(prep_view._slot_views[0].position == Vector2(27.0, 94.0) and prep_view._slot_views[3].position == Vector2(345.0, 94.0) and not prep_view._slot_views[4].visible, "PrepareStageView HiddenCatch places 4 slots at y=94", failures)
	_check(prep_view._chat_view.position == Vector2(28.0, 396.0) and prep_view._chat_scroll.position == Vector2(425.0, 393.0), "PrepareStageView HiddenCatch uses standard chat y=396", failures)

	prep_view.apply_mode_state({"mode_id": GameplayEnums.EGameMode.MODE_HIDDEN_CATCH_SINGLE, "map_name": "Patrit01", "slots": []})
	_check(prep_view._slot_views[0].position == Vector2(27.0, 94.0) and not prep_view._slot_views[1].visible and prep_view._chat_view.position == Vector2(28.0, 396.0), "PrepareStageView HiddenCatch Single places 1 slot at (27,94) and chat y=396", failures)

	for hide_hdr_m: int in [GameplayEnums.EGameMode.MODE_PRACTICE, GameplayEnums.EGameMode.MODE_BONUS]:
		prep_view.apply_mode_state({"mode_id": hide_hdr_m, "map_name": "Patrit01", "room_id": 119, "room_title": "Hidden Header", "slots": []})
		_check(not prep_view._room_num_lbl.visible and not prep_view._room_title_lbl.visible, "PrepareStageView hides room num & title in Practice/Bonus mode %d" % hide_hdr_m, failures)

	prep_view.apply_mode_state({"mode_id": GameplayEnums.EGameMode.MODE_RPG, "map_name": "Patrit01", "slots": []})
	_check(prep_view._map_preview_img.orig_pos == Vector2(477.0, 342.0) and prep_view._map_name_lbl.position == Vector2(631.0, 339.0) and prep_view._map_max_lbl.position == Vector2(635.0, 362.0) and prep_view._map_lv_lbl.position == Vector2(635.0, 381.0) and prep_view._map_diff_lbl.position == Vector2(635.0, 400.0), "PrepareStageView RPG offsets Map Preview & Info labels by (-12, -7)", failures)
	_check(prep_view._chat_scroll.position == Vector2(425.0, 306.0) and prep_view._chat_scroll.size == Vector2(19.0, 207.0), "PrepareStageView RPG scrollbar aligned to (425, 306, 19, 207)", failures)

	for hide_m: int in [GameplayEnums.EGameMode.MODE_LADDER, GameplayEnums.EGameMode.MODE_RPG, GameplayEnums.EGameMode.MODE_MONSTER, GameplayEnums.EGameMode.MODE_PRACTICE, GameplayEnums.EGameMode.MODE_BONUS]:
		prep_view.apply_mode_state({"mode_id": hide_m, "map_name": "Patrit01", "slots": []})
		_check(not prep_view._team_btns_8[0].visible and not prep_view._team_btns_4[0].visible, "PrepareStageView hides team bar for mode %d" % hide_m, failures)

	# Verify switching from tall-chat mode (MODE_MONSTER, h=228) down to 8-slot/HC modes (h=120) shrinks chat & scrollbar cleanly
	prep_view.apply_mode_state({"mode_id": GameplayEnums.EGameMode.MODE_MONSTER, "map_name": "Patrit01", "slots": []})
	_check(prep_view._chat_scroll.size == Vector2(19.0, 228.0) and prep_view._chat_view.size == Vector2(392.0, 229.0), "PrepareStageView Monster expands chat & scrollbar to 228px", failures)
	for short_m: int in [GameplayEnums.EGameMode.MODE_AI_BATTLE, GameplayEnums.EGameMode.MODE_HIDDEN_CATCH]:
		prep_view.apply_mode_state({"mode_id": short_m, "map_name": "Patrit01", "slots": []})
		var sb_inc_h: float = prep_view._chat_scroll._btn_inc.size.y
		_check(prep_view._chat_scroll.custom_minimum_size == Vector2(19.0, 120.0) and prep_view._chat_scroll.size == Vector2(19.0, 120.0), "PrepareStageView shrinks _chat_scroll to 120px when leaving Monster to mode %d" % short_m, failures)
		_check(prep_view._chat_scroll._btn_inc.orig_pos.y <= 120.0 - sb_inc_h + 1.0, "PrepareStageView repositions _chat_scroll down arrow inside 120px bounds in mode %d" % short_m, failures)
		_check(prep_view._chat_view.custom_minimum_size == Vector2(391.0, 116.0) and prep_view._chat_view.size == Vector2(391.0, 116.0), "PrepareStageView shrinks _chat_view to 116px in mode %d" % short_m, failures)

	# Verify unified CAGameSlotView (98x98, 4-pass CGameSlot order, GOBomberView Tier-2, Pass-3 unclipped CGOPet, CGradeIconTab, CASlotViewerView)
	var gs_std := CAGameSlotView.new("prepare", false)
	var gs_id := CAGameSlotView.new("myinfo", true, "bottom")
	_check(CAGameSlotView.SLOT_SIZE == Vector2(98.0, 98.0) and gs_std.size == Vector2(98.0, 98.0) and gs_id.size == Vector2(98.0, 118.0), "CAGameSlotView standard 98x98 and +20px CIDSlot dimensions", failures)
	_check(gs_std._back_canvas.get_index() < gs_std._tier2_clip.get_index() and gs_std._tier2_clip.get_index() < gs_std._pet_sprite.get_index() and gs_std._pet_sprite.get_index() < gs_std._front_canvas.get_index(), "CAGameSlotView enforces 4-pass CGameSlot draw order (back -> tier2_clip -> pet -> front)", failures)
	_check(gs_std._tier2_clip.clip_contents and gs_std._tier2_clip.size == Vector2(98.0, 98.0), "CAGameSlotView clips Tier 2 contents strictly to 98x98", failures)
	_check(gs_std._bomber_view is GOBomberView and gs_std._bomber_view.get_parent() == gs_std._tier2_clip and gs_std._sim_bomber is GOBomber, "CAGameSlotView embeds real GOBomberView + GOBomber inside Tier 2", failures)
	_check(gs_std._pet_sprite is Sprite2D and gs_std._pet_sprite.get_parent() == gs_std and CAGameSlotView.PET_SLOT_POS == Vector2(-8.0, 95.0) and gs_std._avatar_renderer.get_parent() == gs_std._tier2_clip and gs_std._avatar_renderer.skip_slot_decorators, "CAGameSlotView hosts unclipped Pass-3 CGOPet Sprite2D at (-8, 95) and fallback CAAvatarRenderer inside Tier 2", failures)

	var slot_cat := CatalogDB.new()
	var slot_lib: CAImageLib = slot_cat.get_shared_image_lib()
	var pet_spec_4001: Dictionary = CosmeticRegistry.get_spec(4001)
	var pet_spec_4002: Dictionary = CosmeticRegistry.get_spec(4002)
	var pet_cands: Array[String] = CosmeticRegistry.expand_sprite_candidates("Pet/Pet_001")
	_check(str(pet_spec_4001.get("template", "")) == "Pet/Pet001_blink" and str(pet_spec_4002.get("template", "")) == "Pet/Pet001_blink" and pet_cands.has("Pet/Pet001_blink") and pet_cands.has("Pet/Pet001_AirshipDown"), "CosmeticRegistry resolves Pet items to Pet/Pet001_blink with fallback candidates", failures)

	var vip_ld: Dictionary = CosmeticRegistry.build_bomber_loadout(null, 1)
	CosmeticRegistry._apply_spec_to_loadout(vip_ld, 4001, 1)
	CosmeticRegistry._apply_spec_to_loadout(vip_ld, 2001, 1)
	CosmeticRegistry._apply_spec_to_loadout(vip_ld, 2002, 1)
	CosmeticRegistry._apply_spec_to_loadout(vip_ld, 5001, 1)
	_check(int((vip_ld.get("pet", {}) as Dictionary).get("item_id", 0)) == 4001 and int(vip_ld.get("pet_id", 0)) == 4001, "CosmeticRegistry._apply_spec_to_loadout populates pet spec dict", failures)

	gs_std.bind_slot(slot_lib, null, 1, vip_ld, "BazziPro", "prepare", GameplayEnums.ETeamColor.TEAM_BLUE, 45)
	_check(gs_std._bomber_view.visible and not gs_std._avatar_renderer.visible and gs_std._bomber_view.z_index == 0 and gs_std._bomber_view.scale == Vector2.ONE, "CAGameSlotView activates GOBomberView at z_index=0 and 1:1 scale when CatalogDB is bound", failures)
	_check(CAGameSlotView.BOMBER_SLOT_POS == Vector2i(12, 94) and gs_std._sim_bomber.pos_x == 12 and gs_std._sim_bomber.pos_y == 94 and (gs_std._sim_bomber as GOBomber).team_color == GameplayEnums.ETeamColor.TEAM_BLUE and gs_std.player_level == 45, "CAGameSlotView anchors GOBomber at C++ (12,94) with forwarded team_color and player_level", failures)
	_check(gs_id._id_deco_clip.clip_contents and gs_id._id_deco_clip.size.x == 98.0, "CAGameSlotView clips CIDSlot IDDeco strictly to 98px width", failures)

	var acc_json_path: String = "res://data/mock_accounts.json"
	if FileAccess.file_exists(acc_json_path):
		var acc_parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(acc_json_path))
		if acc_parsed is Dictionary:
			for acc_v: Variant in ((acc_parsed as Dictionary).get("users", (acc_parsed as Dictionary).get("accounts", [])) as Array):
				if acc_v is Dictionary and str((acc_v as Dictionary).get("user_id", (acc_v as Dictionary).get("account_id", ""))) == "test01":
					var t1_ld: Dictionary = CosmeticRegistry.build_loadout_from_account_dict(acc_v as Dictionary, 5)
					var t1_ld_incompat: Dictionary = CosmeticRegistry.build_loadout_from_account_dict(acc_v as Dictionary, 1)
					_check(int(t1_ld.get("pet_id", 0)) == 4001 and int((t1_ld.get("head", {}) as Dictionary).get("item_id", 0)) == 2003 and int((t1_ld.get("cloth", {}) as Dictionary).get("item_id", 0)) == 2102 and (t1_ld_incompat.get("head", {}) as Dictionary).is_empty() and (t1_ld_incompat.get("cloth", {}) as Dictionary).is_empty() and not (t1_ld.get("face", {}) as Dictionary).is_empty() and not (t1_ld.get("slot_bg", {}) as Dictionary).is_empty() and not (t1_ld.get("id_deco", {}) as Dictionary).is_empty() and int(t1_ld.get("bomb_deco_id", 0)) == 0, "mock_accounts test01 (BazziPro) keeps A06 loadout on char_id=5, filters A06 AvatarDeco on char_id=1, and keeps bomb_deco_id=0", failures)

	prep_view.apply_mode_state({"mode_id": GameplayEnums.EGameMode.MODE_NORMAL, "map_name": "Patrit01", "slots": [
		{"occupied": true, "name": "BlueP", "char_id": 1, "team": GameplayEnums.ETeamColor.TEAM_BLUE, "level": 32, "loadout": vip_ld},
	]})
	_check(prep_view._slot_views[0]._game_slot is CAGameSlotView and prep_view._slot_views[0]._game_slot.position == Vector2(0.0, 0.0) and prep_view._slot_views[0]._game_slot.team_color == GameplayEnums.ETeamColor.TEAM_BLUE and prep_view._slot_views[0]._game_slot.player_level == 32, "CASlotViewerView hosts CAGameSlotView at (0,0) and forwards team_color + player_level", failures)
	prep_view.apply_mode_state({"mode_id": GameplayEnums.EGameMode.MODE_RPG, "map_name": "Patrit01", "slots": []})
	_check(prep_view._slot_views[0]._game_slot.position == Vector2(40.0, 25.0) and prep_view._slot_views[0].get_avatar_renderer() == prep_view._slot_views[0]._game_slot.get_avatar_renderer(), "CASlotViewerView centers CAGameSlotView at (40,25) in RPG mode", failures)

	# Mock image library verifying all 6 CGameSlot / CASlotViewerView invariants
	var mock_slot_lib := CAImageLib.new()
	var _add_mock_spr := func(rel_path: String, sz: Vector2, off: Vector2, frame_count: int) -> void:
		var r := CAImageResource.new()
		for fi: int in range(frame_count):
			var t := PlaceholderTexture2D.new()
			t.size = sz
			r.append_frame(t, off, 100)
		r.resource_path = rel_path
		mock_slot_lib._put_sprite_cache(rel_path, r)
	_add_mock_spr.call("GradeDeco/GradeDeco_S001_01", Vector2(14.0, 16.0), Vector2.ZERO, 1)
	_add_mock_spr.call("LadderDeco/LadderDeco_A000", Vector2(20.0, 24.0), Vector2(-7.0, -3.0), 1)
	_add_mock_spr.call("Prepare/PRE_Img", Vector2(40.0, 16.0), Vector2.ZERO, 12)
	_add_mock_spr.call("Etc/LevelIcons", Vector2(18.0, 18.0), Vector2(-9.0, -9.0), 46)
	_add_mock_spr.call("Slot/Slot00_0001", Vector2(98.0, 98.0), Vector2.ZERO, 1)
	_add_mock_spr.call("Slot/Slot01_0001", Vector2(98.0, 98.0), Vector2.ZERO, 1)
	_add_mock_spr.call("Slot/Slot04_0001", Vector2(42.0, 54.0), Vector2(54.0, 37.0), 1)
	_add_mock_spr.call("Slot/Slot06_0001", Vector2(94.0, 21.0), Vector2(2.0, 75.0), 1)
	_add_mock_spr.call("IDDeco/IDDeco_C001", Vector2(92.0, 18.0), Vector2.ZERO, 1)
	_add_mock_spr.call("Prepare/AIBattle_Lev_Flag", Vector2(39.0, 68.0), Vector2(55.0, 20.0), 1)

	# 1) Slot04 + Slot06 + GradeDeco + LadderDeco + 3-layer Etc/LevelIcons + IDDeco separation
	var slot_ld_deco: Dictionary = {}
	CosmeticRegistry._apply_spec_to_loadout(slot_ld_deco, 6001, 1)
	CosmeticRegistry._apply_spec_to_loadout(slot_ld_deco, 6202, 1)
	CosmeticRegistry._apply_spec_to_loadout(slot_ld_deco, 6203, 1)
	CosmeticRegistry._apply_spec_to_loadout(slot_ld_deco, 6301, 1)
	gs_std.bind_slot(mock_slot_lib, null, 1, slot_ld_deco, "DecoTest", "prepare", GameplayEnums.ETeamColor.TEAM_RED, 25, 1)
	var b_tags: Array[String] = []
	var lv_comp_frames: Array[int] = []
	for bl_d: Dictionary in gs_std._back_layers:
		var t_b: String = str(bl_d.get("tag", ""))
		b_tags.append(t_b)
		if str(bl_d.get("mode", "")) == "level_icon":
			lv_comp_frames.append(int(bl_d.get("frame_idx", -1)))
	var expected_lv25: Array[int] = LevelIconDrawer.get_composite_frames(25)
	var has_lv_icon: bool = (lv_comp_frames == expected_lv25)
	var f_tags: Array[String] = []
	for fl_d: Dictionary in gs_std._front_layers:
		f_tags.append(str(fl_d.get("tag", "")))
	_check(b_tags.has("slot_deco_4") and not b_tags.has("pre_shadow") and has_lv_icon, "CAGameSlotView Pass 1 draws Slot04 (skipping PRE_Img shadow) and 3-layer Etc/LevelIcons for player_level", failures)
	_check(f_tags.has("slot_deco_6") and f_tags.has("flag") and f_tags.has("grade_badge") and not f_tags.has("id_deco"), "CAGameSlotView Pass 4 draws Slot06 + CGradeIconTab (flag + grade_badge) while excluding IDDeco from 98x98", failures)
	_check(gs_std._id_deco_res != null and gs_id.show_id_slot, "CAGameSlotView separates IDDeco into CIDSlot only when show_id_slot is true", failures)

	# 2) Occupied slot with EMPTY loadout gets PRE_Img frame 10 shadow + 3-layer Etc/LevelIcons + default CGradeIconTab (flag + grade_badge)
	gs_std.bind_slot(mock_slot_lib, null, 2, {}, "EmptyLoadout", "prepare", GameplayEnums.ETeamColor.TEAM_BLUE, 10, 1)
	var has_def_shadow: bool = false
	for bl_d2: Dictionary in gs_std._back_layers:
		if str(bl_d2.get("tag", "")) == "pre_shadow" and int(bl_d2.get("frame_idx", -1)) == 10 and str(bl_d2.get("mode", "")) == "pre_shadow":
			has_def_shadow = true
	var f_tags_def: Array[String] = []
	for fl_d2: Dictionary in gs_std._front_layers:
		f_tags_def.append(str(fl_d2.get("tag", "")))
	_check(has_def_shadow and f_tags_def.has("flag") and f_tags_def.has("grade_badge"), "CAGameSlotView draws default PRE_Img frame 10 shadow and CGradeIconTab flag+grade on occupied slots with empty loadout", failures)

	# 3) Slot00 full-set override skips Slot01..03 and Slot05..08
	var ld_s00: Dictionary = {
		"slot_deco_0": "Slot/Slot00_0001",
		"slot_deco_1": "Slot/Slot01_0001",
		"slot_deco_4": "Slot/Slot04_0001",
		"slot_deco_6": "Slot/Slot06_0001",
	}
	gs_std.bind_slot(mock_slot_lib, null, 1, ld_s00, "Slot00Test", "prepare", GameplayEnums.ETeamColor.TEAM_RED, 45, 1)
	var b00: Array[String] = []
	for bl00: Dictionary in gs_std._back_layers:
		b00.append(str(bl00.get("tag", "")))
	var f00: Array[String] = []
	for fl00: Dictionary in gs_std._front_layers:
		f00.append(str(fl00.get("tag", "")))
	_check(gs_std._has_slot00 and b00.has("slot_deco_0") and not b00.has("slot_deco_1") and b00.has("slot_deco_4") and not f00.has("slot_deco_6"), "CAGameSlotView Slot00 overrides Slot01..03 and Slot05..08 while keeping Slot04", failures)

	# 4) AI Battle & Practice AIBattle_Lev_Flag + LevelUp/Down + flag click cycling 1..5 + is_ai_npc hides Grade/Level/PRE_Img + top slots never show AI flag
	for tier_idx: int in range(1, 6):
		var tier_roster: Array[int] = CharacterCatalog.get_ai_battle_tier_roster(tier_idx)
		_check(tier_roster.size() == 4, "CharacterCatalog AI Battle tier %d returns 4 NPCs" % tier_idx, failures)
		for t_cid: int in tier_roster:
			_check(AIBattleUtil.is_selectable_ai_battle_npc(t_cid), "AI Battle tier %d NPC %d is strictly selectable (never Event/Boss)" % [tier_idx, t_cid], failures)
	_check(CharacterCatalog.get_ai_battle_tier_roster(4) == [CharacterCatalog.CHAR_N01, CharacterCatalog.CHAR_N02, CharacterCatalog.CHAR_N03, CharacterCatalog.CHAR_N04], "AI Battle tier 4 uses Classic N01..N04 instead of Event/Boss NPCs", failures)

	for ai_m: int in [GameplayEnums.EGameMode.MODE_AI_BATTLE, GameplayEnums.EGameMode.MODE_PRACTICE]:
		var bot_sidx: int = 4 if ai_m == GameplayEnums.EGameMode.MODE_AI_BATTLE else 1
		var slots_cfg: Array = []
		for si: int in range(bot_sidx + 1):
			if si == 0:
				slots_cfg.append({"occupied": true, "master": true, "name": "Host", "char_id": 0, "bot": false, "is_ai_npc": false, "loadout": {"id_deco": "IDDeco/IDDeco_C001"}})
			elif si == 1 and ai_m == GameplayEnums.EGameMode.MODE_AI_BATTLE:
				slots_cfg.append({"occupied": true, "master": false, "name": "RedAlly", "char_id": 2, "bot": true, "is_ai_npc": false})
			elif si == bot_sidx:
				slots_cfg.append({"occupied": true, "master": false, "name": "AI Bot", "char_id": 20, "bot": true, "is_ai_npc": true, "ai_level": 4})
			else:
				slots_cfg.append({"occupied": false})
		prep_view.apply_mode_state({"mode_id": ai_m, "map_name": "Patrit01", "slots": slots_cfg})
		var sv_ai: CASlotViewerView = prep_view.get_slot_view(bot_sidx)
		sv_ai.apply_slot_data(slots_cfg[bot_sidx] as Dictionary, mock_slot_lib)
		_check(sv_ai._ai_flag_ctrl.visible and sv_ai._btn_lv_up.visible and sv_ai._btn_lv_down.visible and not sv_ai._ai_lv_lbl.visible, "CASlotViewerView shows AIBattle_Lev_Flag & LevelUp/Down and hides text label on bot slot in mode %d" % ai_m, failures)
		_check(sv_ai.get_ai_badge_composite_frames() == LevelIconDrawer.get_composite_frames(CASlotViewerView.get_ai_badge_level(4)) and CASlotViewerView.get_ai_badge_level(1) == 3 and CASlotViewerView.get_ai_badge_level(5) == 163 and CASlotViewerView.AI_LEVEL_ICON_POS == Vector2(72.0, 60.0), "CASlotViewerView draws 3-layer Etc/LevelIcons badge at (72,60) via 0x00E54644 table for AI level 1..5", failures)
		var exp_lv_up_pos: Vector2 = Vector2(63.0, 22.0) if ai_m == GameplayEnums.EGameMode.MODE_AI_BATTLE else Vector2(63.0, 26.0)
		var exp_lv_dn_pos: Vector2 = Vector2(63.0, 78.0) if ai_m == GameplayEnums.EGameMode.MODE_AI_BATTLE else Vector2(63.0, 70.0)
		_check(
			sv_ai._btn_lv_up.position == exp_lv_up_pos
			and sv_ai._btn_lv_up.fixed_hitbox_size == Vector2(19.0, 18.0)
			and sv_ai._btn_lv_down.position == exp_lv_dn_pos
			and sv_ai._btn_lv_down.fixed_hitbox_size == Vector2(19.0, 18.0),
			"CASlotViewerView centers Lev_Bt-Up %s and Lev_Bt-Down %s over AI_LEVEL_ICON_POS in mode %d" % [str(exp_lv_up_pos), str(exp_lv_dn_pos), ai_m],
			failures
		)
		var lv_off_res := CAImageResource.new()
		var lv_off_img := Image.create(19, 18, false, Image.FORMAT_RGBA8)
		lv_off_res.append_frame(ImageTexture.create_from_image(lv_off_img), Vector2(6.0, -3.0), 100)
		sv_ai._btn_lv_up.sprite_res = lv_off_res
		sv_ai._btn_lv_up.has_orig_sprite = true
		sv_ai._sync_lv_button_positions(Rect2(CASlotViewerView.AI_FLAG_DEFAULT_POS, CASlotViewerView.AI_FLAG_DEFAULT_SIZE))
		_check(
			sv_ai._btn_lv_up.position + lv_off_res.get_frame_offset(0) == exp_lv_up_pos,
			"CASlotViewerView compensates sprite frame_offset so Lev_Bt-Up renders centered in mode %d" % ai_m,
			failures
		)
		_check(sv_ai._game_slot.is_ai_npc and sv_ai._game_slot._back_layers.is_empty() and sv_ai._game_slot._front_layers.is_empty(), "AI NPC slot suppresses PRE_Img shadow, Etc/LevelIcons, and CGradeIconTab flag+grade", failures)
		if ai_m == GameplayEnums.EGameMode.MODE_AI_BATTLE:
			var sv_ally: CASlotViewerView = prep_view.get_slot_view(1)
			sv_ally.apply_slot_data(slots_cfg[1] as Dictionary, mock_slot_lib)
			_check(not sv_ally._ai_flag_ctrl.visible and not sv_ally._btn_lv_up.visible and not sv_ally._btn_lv_down.visible and not sv_ally._game_slot.is_ai_npc, "AI Battle top slots 0..3 never show AIBattle_Lev_Flag or AI Up/Down arrows", failures)
		var sv_host: CASlotViewerView = prep_view.get_slot_view(0)
		_check(sv_host._id_deco_clip.clip_contents and sv_host._id_deco_clip.size.x == 98.0, "CASlotViewerView clips IDDeco strictly to 98px nickname strip", failures)
		var click_ev := InputEventMouseButton.new()
		click_ev.button_index = MOUSE_BUTTON_LEFT
		click_ev.pressed = true
		sv_ai._on_ai_flag_gui_input(click_ev)
		_check(sv_ai.ai_level == 5 and sv_ai.get_ai_badge_composite_frames() == LevelIconDrawer.get_composite_frames(163), "Clicking AIBattle_Lev_Flag advances AI level 4 -> 5 in mode %d" % ai_m, failures)
		sv_ai._on_ai_flag_gui_input(click_ev)
		_check(sv_ai.ai_level == 1 and sv_ai.get_ai_badge_composite_frames() == LevelIconDrawer.get_composite_frames(3), "Clicking AIBattle_Lev_Flag wraps AI level 5 -> 1 in mode %d" % ai_m, failures)

	# 5) Classic AI NPC Vietnamese names (N01..N04) & PrepareStage default closed slots + toggle
	_check(CharacterCatalog.get_char_name_vn(CharacterCatalog.CHAR_N01) == "Tê Tê" and CharacterCatalog.get_char_name_vn(CharacterCatalog.CHAR_N02) == "Khỉ Đột" and CharacterCatalog.get_char_name_vn(CharacterCatalog.CHAR_N03) == "Hồn Ma" and CharacterCatalog.get_char_name_vn(CharacterCatalog.CHAR_N04) == "Yêu Quái", "CharacterCatalog N01..N04 use authentic Vietnamese NPC names", failures)
	_check(CAOrigUI.get_char_vn_name(CharacterCatalog.CHAR_N01) == "Tê Tê" and CAOrigUI.get_char_vn_name(CharacterCatalog.CHAR_N02) == "Khỉ Đột" and CAOrigUI.get_char_vn_name(CharacterCatalog.CHAR_N03) == "Hồn Ma" and CAOrigUI.get_char_vn_name(CharacterCatalog.CHAR_N04) == "Yêu Quái", "CAOrigUI resolves N01..N04 to authentic Vietnamese NPC names", failures)

	var prep_st2 := PrepareStage.new()
	var all_def_closed: bool = true
	for ps_slot: Dictionary in prep_st2.slots:
		if not bool(ps_slot.get("closed", false)):
			all_def_closed = false
	_check(all_def_closed, "PrepareStage initializes all 8 room slots closed=true by default", failures)
	prep_st2.occupy_slot(0, 1, 0)
	_check(not bool(prep_st2.slots[0].get("closed", true)), "PrepareStage.occupy_slot marks occupied slot closed=false", failures)
	_check(prep_st2.toggle_slot_closed(2) and not bool(prep_st2.slots[2].get("closed", true)) and prep_st2.toggle_slot_closed(2) and bool(prep_st2.slots[2].get("closed", false)), "PrepareStage.toggle_slot_closed toggles unoccupied slot closed <-> open", failures)
	prep_st2.reset_room_slots()
	_check(not bool(prep_st2.slots[0].get("occupied", true)) and bool(prep_st2.slots[0].get("closed", false)), "PrepareStage.reset_room_slots vacates and restores closed=true", failures)

	# 6) LevelIconDrawer 3-layer composite frames & MatchController per-slot AI levels from AppContext
	_check(LevelIconDrawer.get_sprite_key() == "Etc/LevelIcons" and LevelIconDrawer.get_composite_frames(1) == [3, 0, 8] and LevelIconDrawer.get_composite_frames(226) == [26, 23, 31], "LevelIconDrawer.get_composite_frames matches CLevelIconEffector::sub_905BC0", failures)
	var ai_rows: Array = []
	for r_i: int in range(7):
		var ai_row: Array = []
		for c_i: int in range(7):
			ai_row.append({"ground": 0, "object": -1})
		ai_rows.append(ai_row)
	var ai_map: Dictionary = {"cols": 7, "rows": 7, "spawns": [[1, 1], [5, 1], [1, 5], [5, 5]], "grid": ai_rows, "items": [], "item_drop_rate": 0}
	var ai_ctx := AppContext.new()
	var ai_router := StageRouter.new(ai_ctx)
	ai_ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_AI_BATTLE
	ai_ctx.ai_battle_tier = 2
	ai_ctx.ai_ally_count = 1
	ai_ctx.ai_enemy_count = 2
	ai_ctx.ai_slot_levels = [2, 3, 2, 2, 5, 1, 2, 2]
	var mc_ai_lv: MatchController = ai_router.start_match_from_context(ai_map, {1: "Tile00_Static/Pillar"}, 0, 55)
	_check(mc_ai_lv.ai_players.size() == 3 and mc_ai_lv.ai_players[0].ability.difficulty_level == 3 and mc_ai_lv.ai_players[1].ability.difficulty_level == 5 and mc_ai_lv.ai_players[2].ability.difficulty_level == 1, "MatchController preserves per-slot ai_slot_levels into AIBattlePlayer.ability.difficulty_level", failures)
	_check(int(mc_ai_lv.bomber_stats[2].get("level", 0)) == AIBattleUtil.get_ai_level_badge_value(5) and int(mc_ai_lv.bomber_stats[3].get("level", 0)) == AIBattleUtil.get_ai_level_badge_value(1) and int(mc_ai_lv.bomber_stats[2].get("ai_level", 0)) == 5 and int(mc_ai_lv.bomber_stats[3].get("ai_level", 0)) == 1, "MatchController maps AI Battle enemy portrait levels via dword_E54644 (Lv.5->163, Lv.1->3)", failures)
	_check(mc_ai_lv.bombers[2].speed_cap == 9 and mc_ai_lv.bombers[3].speed_cap == 3 and int(mc_ai_lv.bomber_stats[2].get("max_bombs_cap", 0)) == 10 and int(mc_ai_lv.bomber_stats[3].get("max_bombs_cap", 0)) == 1, "MatchController applies per-slot AIBattleUtil stat overrides for Lv.5 vs Lv.1 enemies", failures)
	ai_ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_PRACTICE
	ai_ctx.practice_dummy_enabled = true
	ai_ctx.practice_bot_levels = [1, 4, 1, 1, 1, 1, 1, 1]
	var mc_pr_lv: MatchController = ai_router.start_match_from_context(ai_map, {1: "Tile00_Static/Pillar"}, 0, 56)
	_check(mc_pr_lv.ai_players.size() == 1 and mc_pr_lv.ai_players[0].ability.difficulty_level == 4, "MatchController applies AppContext.practice_bot_levels in MODE_PRACTICE", failures)
	_check(int(mc_pr_lv.bomber_stats[1].get("level", 0)) == AIBattleUtil.get_ai_level_badge_value(4) and int(mc_pr_lv.bomber_stats[1].get("ai_level", 0)) == 4, "MatchController maps Practice bot portrait level via dword_E54644 (Lv.4->109)", failures)

	gs_std.free()
	gs_id.free()
	slot_cat.clear_caches()

	# Verify 10-slot character roster order (Room.png / prepare_char_slots), C08/C09 button sprites, and C02/C03/C08/C09 banners
	_check(PrepareStageView.CHAR_ROSTER_IDS == [0, 1, 3, 5, 4, 6, 2, 7, 8, 9], "PrepareStageView CHAR_ROSTER_IDS matches Room.png prepare_char_slots order", failures)
	_check(prep_view._char_button_candidates(8)[0] == "Shop/S_SelChara14" and prep_view._char_button_candidates(9)[0] == "Shop/S_SelChara15", "PrepareStageView maps C08->S_SelChara14 and C09->S_SelChara15", failures)
	_check(prep_view._char_info_candidates(6)[0] == "Etc/ChaInfo_Char06" and prep_view._char_info_candidates(2)[0] == "Etc/ChaInfo_Char02" and prep_view._char_info_candidates(3)[0] == "Etc/ChaInfo_Char03" and prep_view._char_info_candidates(8)[0] == "Etc/ChaInfo_Char08" and prep_view._char_info_candidates(-1)[0] == "Etc/ChaInfo_Random", "PrepareStageView resolves authentic ChaInfo banners via vn_locale/defaults", failures)

	# Verify vn_locale.json & maps_vi.json parsing (spawns, w1_teams, w2_teamsize, category_vi, sub_category_vi) + PrepareStageView & MapSelectDlgView
	CAOrigUI.override_locale_for_test({
		"characters": {
			"Character/C02": {"name_vn": "Bé Bỏng", "banner_sprite": "Etc/ChaInfo_Char06"},
			"Character/C08": {"name_vn": "Thiên Sứ", "banner_sprite": "Etc/ChaInfo_Char08"},
		},
		"prepare_char_slots": [
			{"slot": 0, "char": "Character/C00", "button_sprite": "Shop/S_SelChara00", "banner_sprite": "Etc/ChaInfo_Char00"},
			{"slot": 1, "char": "Character/C01", "button_sprite": "Shop/S_SelChara01", "banner_sprite": "Etc/ChaInfo_Char01"},
			{"slot": 2, "char": "Character/C03", "button_sprite": "Shop/S_SelChara03", "banner_sprite": "Etc/ChaInfo_Char02"},
			{"slot": 3, "char": "Character/C05", "button_sprite": "Shop/S_SelChara05", "banner_sprite": "Etc/ChaInfo_Char03"},
			{"slot": 4, "char": "Character/C04", "button_sprite": "Shop/S_SelChara04", "banner_sprite": "Etc/ChaInfo_Char04"},
			{"slot": 5, "char": "Character/C06", "button_sprite": "Shop/S_SelChara06", "banner_sprite": "Etc/ChaInfo_Char05"},
			{"slot": 6, "char": "Character/C02", "button_sprite": "Shop/S_SelChara02", "banner_sprite": "Etc/ChaInfo_Char06"},
			{"slot": 7, "char": "Character/C07", "button_sprite": "Shop/S_SelChara07", "banner_sprite": "Etc/ChaInfo_Char07"},
			{"slot": 8, "char": "Character/C08", "button_sprite": "Shop/S_SelChara14", "banner_sprite": "Etc/ChaInfo_Char08"},
			{"slot": 9, "char": "Character/C09", "button_sprite": "Shop/S_SelChara15", "banner_sprite": "Etc/ChaInfo_Char09"},
			{"slot": 10, "char": "Random", "button_sprite": "Prepare/S_Selrandom", "banner_sprite": "Etc/ChaInfo_Random"},
		],
	}, [
		{"map": "Camp01", "theme": "Camp", "spawns": 4, "w1_teams": 2, "w2_teamsize": 2, "name_vi": "Doanh trại 01", "category_vi": "Đấu đội", "sub_category_vi": "Doanh trại"},
		{"map": "Patrit01", "theme": "Patrit", "spawns": 8, "w1_teams": 8, "w2_teamsize": 1, "name_vi": "Cướp biển 01", "category_vi": "Thường", "sub_category_vi": "Cướp biển"},
	])
	var loc_slots: Array[Dictionary] = CAOrigUI.get_prepare_char_slots()
	_check(int(loc_slots[0].get("char_id", -1)) == 0 and int(loc_slots[2].get("char_id", -1)) == 2 and int(loc_slots[6].get("char_id", -1)) == 6 and prep_view._char_info_candidates(-1)[0] == "Etc/ChaInfo_Random" and prep_view._char_info_candidates(6)[0] == "Etc/ChaInfo_Char06", "CAOrigUI parses prepare_char_slots \"char\" key cleanly", failures)

	var camp_info: Dictionary = CAOrigUI.get_map_vn_info("Camp01")
	_check(int(camp_info.get("max_players", 0)) == 4 and int(camp_info.get("w1_teams", 0)) == 2 and int(camp_info.get("w2_teamsize", 0)) == 2, "CAOrigUI reads spawns/w1_teams/w2_teamsize from maps_vi.json", failures)
	_check(str(camp_info.get("name_vn", "")) == "Doanh trại 01" and str(camp_info.get("category_vi", "")) == "Đấu đội" and str(camp_info.get("sub_category_vi", "")) == "Doanh trại" and str(camp_info.get("theme_vn", "")) == "Doanh trại", "CAOrigUI prioritizes sub_category_vi & returns category_vi", failures)
	var th_list: Array[Dictionary] = CAOrigUI.get_themes_for_maps(["Camp01", "Patrit01"])
	_check(th_list.size() == 2 and str(th_list[0].get("theme_key", "")) == "Camp" and str(th_list[0].get("sub_category_vi", "")) == "Doanh trại" and int(th_list[0].get("count", 0)) == 1, "CAOrigUI.get_themes_for_maps returns MapSelectDlgView schema", failures)

	prep_view.apply_mode_state({"mode_id": GameplayEnums.EGameMode.MODE_NORMAL, "map_name": "Camp01", "slots": []})
	_check(prep_view._use_4_team_bar and not prep_view._team_btns_8[0].visible and prep_view._team_btns_4[0].visible, "PrepareStageView auto-switches to 4-team bar when w1_teams in 1..4", failures)
	_check(not prep_view._team_btns_4[0].disabled and not prep_view._team_btns_4[1].disabled and prep_view._team_btns_4[2].disabled and prep_view._team_btns_4[3].disabled, "PrepareStageView enables first w1_teams=2 team buttons & disables rest", failures)
	_check(prep_view._map_name_lbl.text == "Doanh trại 01" and prep_view._map_max_lbl.text == "Người : 4", "PrepareStageView displays maps_vi name_vi & spawns count", failures)

	var map_dlg := MapSelectDlgView.new()
	map_dlg.set_map_catalog(["Camp01", "Patrit01"])
	map_dlg.open_dialog("Camp01", GameplayEnums.EGameMode.MODE_NORMAL)
	var has_camp_hdr: bool = map_dlg._visible_rows.size() >= 2 and bool(map_dlg._visible_rows[0].get("is_header", false)) and str(map_dlg._visible_rows[0].get("display_name", "")) == "Doanh trại"
	var has_camp_child: bool = map_dlg._visible_rows.size() >= 2 and not bool(map_dlg._visible_rows[1].get("is_header", false)) and str(map_dlg._visible_rows[1].get("display_name", "")) == "Doanh trại 01" and int(map_dlg._visible_rows[1].get("max_players", 0)) == 4
	_check(has_camp_hdr and has_camp_child and map_dlg._selected_map == "Camp01", "MapSelectDlgView auto-expands current map theme tree & selects Camp01 (sub_64B0E7)", failures)
	_check(map_dlg._btn_list_avail.orig_pos == Vector2(223.0, 65.0) and map_dlg._btn_list_all.orig_pos == Vector2(363.0, 65.0) and map_dlg._btn_ok.orig_pos == Vector2(160.0, 447.0) and map_dlg._btn_cancel.orig_pos == Vector2(277.0, 447.0) and map_dlg._scroll_bar.position == Vector2(500.0, 124.0) and map_dlg._desc_view.position == Vector2(30.0, 289.0) and map_dlg._desc_view.size == Vector2(143.0, 136.0), "MapSelectDlgView matches exact CMapSelectDialog Renew coordinates (ca_part1.c:475244-475481)", failures)
	_check(map_dlg._row_btns.size() == 21 and map_dlg._tree_btns.size() == 21 and map_dlg._row_bm_btns.size() == 21 and map_dlg._row_btns[0].orig_pos == Vector2(195.0, 124.0) and map_dlg._tree_btns[0].orig_pos == Vector2(193.0, 123.0) and map_dlg._row_bm_btns[0].orig_pos == Vector2(427.0, 124.0), "MapSelectDlgView builds exact 21 virtualized row/tree/bookmark controls (IDs 1600/1800/3000)", failures)
	map_dlg._on_bookmark_pressed(1)
	_check(map_dlg._bookmarked_maps.has("Camp01") and str(map_dlg._visible_rows[0].get("kind", "")) == "bookmark_header", "MapSelectDlgView bookmark button adds map & expands BookMark section (sub_649CFE)", failures)

	# Verify maps_vi.json mode_ids (shared multi-mode arrays, shared groups, cpp_game_types, Vietnamese category_vi) & case-insensitive dedup
	CAOrigUI.override_locale_for_test({}, {
		"category_modes": {
			"Tùy chỉnh PvP": [1, 3],
		},
		"maps": [
			{"map": "Patrit01", "theme": "Patrit", "name_vi": "Cướp biển 01", "category_vi": "Thường", "sub_category_vi": "Cướp biển"},
			{"map": "Camp01", "theme": "Camp", "name_vi": "Doanh trại 01", "mode_ids": [1, 3], "sub_category_vi": "Doanh trại"},
			{"map": "Forest01", "theme": "Forest", "name_vi": "Khu rừng 01", "mode_ids": ["pvp_classic"], "sub_category_vi": "Khu rừng"},
			{"map": "Mon01", "theme": "Monster", "name_vi": "Bạch tuộc 01", "cpp_game_types": [14], "sub_category_vi": "Quái vật"},
			{"map": "Bonus01", "theme": "Bonus", "name_vi": "Bản đồ thưởng 01", "category_vi": "Bản đồ thưởng", "sub_category_vi": "Thưởng"},
			{"map": "Custom01", "theme": "Village", "name_vi": "Làng tùy chỉnh", "category_vi": "Tùy chỉnh PvP", "sub_category_vi": "Làng"},
		],
	})
	var all_test_maps: Array[String] = ["patrit01", "Patrit01", "Camp01", "Forest01", "Mon01", "Bonus01", "Custom01"]
	var norm_maps: Array[String] = CAOrigUI.get_maps_for_mode(GameplayEnums.EGameMode.MODE_NORMAL, all_test_maps, true)
	var hedge_maps: Array[String] = CAOrigUI.get_maps_for_mode(GameplayEnums.EGameMode.MODE_HEDGEHOG, all_test_maps, true)
	var mon_maps: Array[String] = CAOrigUI.get_maps_for_mode(GameplayEnums.EGameMode.MODE_MONSTER, all_test_maps, true)
	var bonus_maps: Array[String] = CAOrigUI.get_maps_for_mode(GameplayEnums.EGameMode.MODE_BONUS, all_test_maps, true)
	var filt_surv: Array[String] = CAOrigUI.filter_maps_for_mode(["Patrit01", "Camp01", "Mon01"], GameplayEnums.EGameMode.MODE_SURVIVAL)
	_check(norm_maps.size() == 2 and norm_maps.has("patrit01") and norm_maps.has("Forest01") and not norm_maps.has("Camp01") and not norm_maps.has("Mon01"), "CAOrigUI MODE_NORMAL honors Thường + pvp_classic & deduplicates casing", failures)
	_check(hedge_maps.has("patrit01") and hedge_maps.has("Camp01") and hedge_maps.has("Forest01") and hedge_maps.has("Custom01") and not hedge_maps.has("Mon01") and not hedge_maps.has("Bonus01"), "CAOrigUI MODE_HEDGEHOG shares mode_ids [1,3], Thường, pvp_classic, and root category_modes", failures)
	_check(mon_maps == ["Mon01"] and bonus_maps == ["Bonus01"], "CAOrigUI separates cpp_game_types=[14] Monster & Bản đồ thưởng without collision", failures)
	_check(filt_surv == ["Patrit01", "Camp01"], "CAOrigUI.filter_maps_for_mode filters shared Survival maps cleanly", failures)
	map_dlg.set_map_catalog(["Patrit01", "Camp01", "Mon01"])
	map_dlg.open_dialog("Mon01", GameplayEnums.EGameMode.MODE_MONSTER)
	_check(map_dlg._selected_map == "Mon01" and map_dlg._visible_rows.size() == 2, "MapSelectDlgView filters visible list strictly by mode_ids/maps_vi.json", failures)
	map_dlg.free()

	CAOrigUI.reload_locale_from_files()

	prep_view.free()

	# 7) CCreateDlgRenew (ca_part1.c: sub_616D92, sub_618A1A, sub_618BB7, sub_617BE3, sub_617593, sub_617DA5) & CACtrlToggle (sub_A7A804)
	var sf_create := StageFlowUI.new()
	sf_create._build_create_room_modal()
	var events_hidden: bool = true
	for ei: int in range(6):
		if sf_create._create_mode_btns[ei].visible:
			events_hidden = false
	var std_cards_ok: bool = (
		sf_create._create_mode_btns[6].visible and sf_create._create_mode_btns[6].position == Vector2(35.0, 65.0)
		and sf_create._create_mode_btns[7].visible and sf_create._create_mode_btns[7].position == Vector2(160.0, 65.0)
		and sf_create._create_mode_btns[8].visible and sf_create._create_mode_btns[8].position == Vector2(285.0, 65.0)
		and sf_create._create_mode_btns[9].visible and sf_create._create_mode_btns[9].position == Vector2(410.0, 65.0)
	)
	_check(not sf_create._create_is_wide_layout and events_hidden and std_cards_ok, "CCreateDlgRenew defaults to 4-card layout (5106..5109 at x=35/160/285/410, 5100..5105 hidden)", failures)
	var sub_x: float = sf_create._create_mode_btns[9].position.x + 13.0
	var sub_order_ok: bool = (
		int(StageFlowUI.CREATE_MODE_DEFS[10]["id"]) == GameplayEnums.EGameMode.MODE_SURVIVAL
		and int(StageFlowUI.CREATE_MODE_DEFS[11]["id"]) == GameplayEnums.EGameMode.MODE_HEDGEHOG
		and int(StageFlowUI.CREATE_MODE_DEFS[12]["id"]) == GameplayEnums.EGameMode.MODE_CAPTAIN
		and int(StageFlowUI.CREATE_MODE_DEFS[13]["id"]) == GameplayEnums.EGameMode.MODE_TIME_BOMB
		and sf_create._create_mode_btns[10].position == Vector2(sub_x, 116.0)
		and sf_create._create_mode_btns[11].position == Vector2(sub_x, 148.0)
		and sf_create._create_mode_btns[12].position == Vector2(sub_x, 180.0)
		and sf_create._create_mode_btns[13].position == Vector2(sub_x, 212.0)
	)
	_check(sub_order_ok, "CCreateDlgRenew places 5110..5113 inside card 5109 at (card5109.x+13, 116/148/180/212) in exact C++ order", failures)
	_check(
		sf_create._create_mode_btns[6].ca_frame_mode == CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
		and sf_create._create_ok_btn.ca_frame_mode == CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
		and sf_create._create_cancel_btn.ca_frame_mode == CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH,
		"CCreateDlgRenew uses MODE_CA_RADIO_TAB for mode buttons and MODE_CA_PUSH for OK/Cancel",
		failures
	)
	sf_create._create_mode_btns[9].pressed.emit()
	_check(
		sf_create._create_selected_mode == GameplayEnums.EGameMode.MODE_SURVIVAL
		and sf_create._create_mode_btns[9].is_selected
		and sf_create._create_mode_btns[10].is_selected
		and not sf_create._create_mode_btns[6].is_selected,
		"CCreateDlgRenew clicking 5109 (Gametype_bt01) selects 5110 (Survival) and keeps 5109 selected",
		failures
	)
	_check(
		sf_create._create_title_edit.position == Vector2(173.0, 279.0)
		and sf_create._create_rule_toggles[0].position == Vector2(171.0, 304.0)
		and sf_create._create_rule_toggles[1].position == Vector2(306.0, 304.0)
		and sf_create._create_rule_toggles[2].position == Vector2(441.0, 304.0)
		and sf_create._create_pwd_toggle.position == Vector2(171.0, 331.0)
		and sf_create._create_password_edit.position == Vector2(379.0, 331.0)
		and sf_create._create_ok_btn.position == Vector2(201.0, 378.0)
		and sf_create._create_cancel_btn.position == Vector2(316.0, 378.0),
		"CCreateDlgRenew matches exact sub_616D92 4-card control coordinates",
		failures
	)
	_check(not sf_create._create_password_edit.visible and not sf_create._create_password_edit.editable, "CCreateDlgRenew hides password edit when private checkbox is unchecked", failures)
	sf_create._create_pwd_toggle.set_checked(true, true)
	_check(sf_create._create_password_edit.visible and sf_create._create_password_edit.editable and sf_create._create_back_overlay.z_index < sf_create._create_password_edit.z_index, "CCreateDlgRenew shows password edit above Dlg_Password when private checkbox is checked", failures)
	sf_create._create_password_edit.text = "1234"
	sf_create._create_pwd_toggle.set_checked(false, true)
	_check(not sf_create._create_password_edit.visible and sf_create._create_password_edit.text.is_empty(), "CCreateDlgRenew hides and clears password edit when private checkbox is unchecked", failures)
	sf_create._select_create_mode(GameplayEnums.EGameMode.MODE_MONSTER)
	_check(
		not sf_create._create_is_wide_layout
		and sf_create._create_rule_toggles[0].enabled
		and sf_create._create_rule_toggles[0].checked
		and not sf_create._create_rule_toggles[1].enabled
		and not sf_create._create_rule_toggles[2].enabled,
		"CCreateDlgRenew MODE_MONSTER keeps 4-card layout, disables Free/Random, and forces Manner",
		failures
	)
	sf_create._select_create_mode(GameplayEnums.EGameMode.MODE_NORMAL)
	_check(
		sf_create._create_rule_toggles[0].enabled
		and sf_create._create_rule_toggles[1].enabled
		and sf_create._create_rule_toggles[2].enabled,
		"CCreateDlgRenew MODE_NORMAL enables all 3 rule checkboxes",
		failures
	)
	sf_create._select_create_mode(GameplayEnums.EGameMode.MODE_AI_BATTLE)
	_check(
		sf_create._create_rule_toggles[0].enabled
		and sf_create._create_rule_toggles[1].enabled
		and not sf_create._create_rule_toggles[2].enabled,
		"CCreateDlgRenew MODE_AI_BATTLE enables Manner/Free and disables Random",
		failures
	)
	sf_create.free()

	var cb5_res := CAImageResource.new()
	var dummy_img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var dummy_tex := ImageTexture.create_from_image(dummy_img)
	for _fi: int in range(5):
		cb5_res.append_frame(dummy_tex)
	var cb5_tog := CACtrlToggle.new(5004, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "", false)
	cb5_tog.sprite_res = cb5_res
	var f_un_idle: int = cb5_tog._resolve_sprite_frame()
	cb5_tog._pressed = true
	var f_un_press: int = cb5_tog._resolve_sprite_frame()
	cb5_tog._pressed = false
	cb5_tog.checked = true
	var f_ch_idle: int = cb5_tog._resolve_sprite_frame()
	cb5_tog._pressed = true
	var f_ch_press: int = cb5_tog._resolve_sprite_frame()
	cb5_tog._pressed = false
	cb5_tog.enabled = false
	var f_dis: int = cb5_tog._resolve_sprite_frame()
	_check(
		f_un_idle == 0 and f_un_press == 1 and f_ch_press == 2 and f_ch_idle == 3 and f_dis == 4,
		"CACtrlToggle maps 5-frame Etc/BtCheckBox per C++ sub_A7A804 (0=UnIdle,1=UnPress,2=ChPress,3=ChIdle,4=Dis)",
		failures
	)
	cb5_tog.free()

	# --- Regression tests: Normal mode team switching (w1_teams=1 must NOT lock team bar), Room Info dialog (Full & Simple), AI Battle slots & NPC selector ---
	var sf_prep := StageFlowUI.new()
	sf_prep._ready()
	var ctx_p := AppContext.new()
	var router_p := StageRouter.new(ctx_p)
	var test_maps: Array[String] = ["Patrit01", "Camp01", "Village01", "Forest01"]
	sf_prep.bind_runtime(ctx_p, router_p, test_maps, null)
	ctx_p.selected_game_mode = GameplayEnums.EGameMode.MODE_NORMAL
	ctx_p.selected_map_name = "Patrit01"
	var p_stage: PrepareStage = router_p.enter_stage(StageEnums.EStageId.STAGE_PREPARE) as PrepareStage
	p_stage.room_id = 105
	p_stage.room_title = "Phòng Đấu Thường"
	sf_prep._refresh_prepare_screen(p_stage)

	# 1) Normal mode with w1_teams == 1 (raw MapGroup value) MUST show 8-team bar with all 8 buttons enabled and switch P1 team color cleanly
	sf_prep._prepare_view.apply_mode_state({
		"mode_id": GameplayEnums.EGameMode.MODE_NORMAL,
		"map_name": "Patrit01",
		"w1_teams": 1,
		"host_team": GameplayEnums.ETeamColor.TEAM_BLUE,
		"slots": [{"occupied": true, "master": true, "name": "Player1", "char_id": 0, "team": GameplayEnums.ETeamColor.TEAM_BLUE}],
	})
	var all8_enabled: bool = not sf_prep._prepare_view._use_4_team_bar
	for tb8: CACtrlButton in sf_prep._prepare_view._team_btns_8:
		if not tb8.visible or tb8.disabled:
			all8_enabled = false
	_check(
		all8_enabled and sf_prep._prepare_view._p1_team_id == GameplayEnums.ETeamColor.TEAM_BLUE,
		"Normal mode with w1_teams=1 keeps 8-team bar enabled and preserves chosen team color",
		failures
	)
	# Clicking team button 6 (Green) updates ctx.room_slot_teams[0] and slot 0 team; button 3 -> Yellow; 2-team Camp01 -> [Red, Blue]
	sf_prep._prepare_view._team_btns_8[6].pressed.emit()
	_check(
		ctx_p.room_slot_teams[0] == GameplayEnums.ETeamColor.TEAM_GREEN
		and int(p_stage.slots[0].get("team", 0)) == GameplayEnums.ETeamColor.TEAM_GREEN,
		"Normal mode clicking team button 6 updates AppContext and PrepareStage slot 0 team color to GREEN",
		failures
	)
	sf_prep._prepare_view._team_btns_8[3].pressed.emit()
	_check(
		ctx_p.room_slot_teams[0] == GameplayEnums.ETeamColor.TEAM_YELLOW
		and int(p_stage.slots[0].get("team", 0)) == GameplayEnums.ETeamColor.TEAM_YELLOW,
		"Normal mode clicking team button 3 updates team color to YELLOW per C++ Basic00..07 order",
		failures
	)
	sf_prep._prepare_view.apply_mode_state({
		"mode_id": GameplayEnums.EGameMode.MODE_NORMAL,
		"map_name": "Camp01",
		"w1_teams": 2,
		"host_team": GameplayEnums.ETeamColor.TEAM_RED,
		"slots": [{"occupied": true, "master": true, "name": "Player1", "char_id": 0, "team": GameplayEnums.ETeamColor.TEAM_RED}],
	})
	sf_prep._prepare_view._team_btns_4[1].pressed.emit()
	_check(
		ctx_p.room_slot_teams[0] == GameplayEnums.ETeamColor.TEAM_BLUE,
		"2-team map clicking 4-team bar index 1 selects TEAM_BLUE instead of Orange/Yellow",
		failures
	)
	# Runtime swatch calibration reads button textures so swapped sprite palettes never mismatch character hue
	GOBomberView.clear_shared_materials()
	var test_swatch_colors: Array[Color] = [
		Color(0.20, 0.45, 0.98, 1.0), # index 0 carries Blue sprite
		Color(0.95, 0.55, 0.12, 1.0), # Orange
		Color(0.98, 0.35, 0.68, 1.0), # Pink
		Color(0.96, 0.88, 0.15, 1.0), # Yellow
		Color(0.15, 0.85, 0.92, 1.0), # Cyan
		Color(0.92, 0.16, 0.16, 1.0), # index 5 carries Red sprite
		Color(0.18, 0.82, 0.28, 1.0), # Green
		Color(0.62, 0.24, 0.88, 1.0), # Purple
	]
	for sbi: int in range(8):
		var sw_img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
		sw_img.fill(test_swatch_colors[sbi])
		var sw_res := CAImageResource.new()
		sw_res.append_frame(ImageTexture.create_from_image(sw_img))
		sf_prep._prepare_view._team_btns_8[sbi].sprite_res = sw_res
	sf_prep._prepare_view._calibrate_team_buttons_from_sprites()
	var cal_mat: ShaderMaterial = GOBomberView.get_team_adjust_material(GameplayEnums.ETeamColor.TEAM_BLUE)
	_check(
		sf_prep._prepare_view._get_team8_id(0) == GameplayEnums.ETeamColor.TEAM_BLUE
		and sf_prep._prepare_view._get_team8_id(5) == GameplayEnums.ETeamColor.TEAM_RED
		and cal_mat != null,
		"PrepareStageView runtime swatch calibration bijectively maps button sprite hue to ETeamColor and GOBomberView tint",
		failures
	)
	GOBomberView.clear_shared_materials()

	# 2) Room Info button (ID 3003) opens authentic ModifyRoomInfoDlgView (Full for Normal, Simple for AI Battle)
	# Also verify dynamic Prepare/Dlg_PRE-R* frame discovery + Lobby/Dlg_LB-NMCreate fallback without losing dialog frame
	var ri_mock_lib := CAImageLib.new(null)
	ri_mock_lib._dir_listing_cache[CAImageLib.ASSETS_ROOT + "/fx"] = {
		"dirs": ["Prepare"],
		"dirs_lower": {"prepare": "Prepare"},
		"files": [],
		"files_lower": {},
		"img_stems_lower": {},
	}
	ri_mock_lib._dir_listing_cache[CAImageLib.ASSETS_ROOT + "/fx/Prepare"] = {
		"dirs": ["Dlg_PRE-RoomFullTest", "Dlg_PRE-RoomSimpleTest"],
		"dirs_lower": {"dlg_pre-roomfulltest": "Dlg_PRE-RoomFullTest", "dlg_pre-roomsimpletest": "Dlg_PRE-RoomSimpleTest"},
		"files": [],
		"files_lower": {},
		"img_stems_lower": {},
	}
	var ri_full_res := CAImageResource.new()
	ri_full_res.append_frame(ImageTexture.create_from_image(Image.create(436, 444, false, Image.FORMAT_RGBA8)))
	var ri_simple_res := CAImageResource.new()
	ri_simple_res.append_frame(ImageTexture.create_from_image(Image.create(422, 248, false, Image.FORMAT_RGBA8)))
	ri_mock_lib._sprite_cache["Prepare/Dlg_PRE-RoomFullTest"] = ri_full_res
	ri_mock_lib._sprite_cache["Prepare/Dlg_PRE-RoomSimpleTest"] = ri_simple_res
	sf_prep._room_info_dlg_view.bind_image_lib(ri_mock_lib)
	_check(
		sf_prep._room_info_dlg_view._bg_full_res == ri_full_res
		and sf_prep._room_info_dlg_view._bg_simple_res == ri_simple_res,
		"ModifyRoomInfoDlgView dynamically discovers Full & Simple Prepare room-info frame sprites",
		failures
	)

	sf_prep._prepare_view._btn_roominfo.pressed.emit()
	_check(
		sf_prep._room_info_dlg_view.visible
		and not sf_prep._room_info_dlg_view.is_simple_mode
		and sf_prep._room_info_dlg_view._panel.bg_image == ri_full_res
		and sf_prep._room_info_dlg_view._title_edit.position == Vector2(138.0, 285.0)
		and sf_prep._room_info_dlg_view._btn_ok.position == Vector2(116.0, 384.0)
		and sf_prep._room_info_dlg_view._btn_cancel.position == Vector2(231.0, 384.0),
		"RoomInfo button opens Full CModifyRoomInfoDlg in Normal mode with exact C++ coordinates and panel frame",
		failures
	)
	sf_prep._room_info_dlg_view._title_edit.text = "Phòng Mới Đổi"
	sf_prep._room_info_dlg_view._private_toggle.set_checked(true, true)
	sf_prep._room_info_dlg_view._password_edit.text = "7777"
	sf_prep._room_info_dlg_view._sub_mode_btns[1].pressed.emit() # MODE_HEDGEHOG -> disables Random
	_check(
		sf_prep._room_info_dlg_view.selected_mode == GameplayEnums.EGameMode.MODE_HEDGEHOG
		and not sf_prep._room_info_dlg_view._rule_random_toggle.enabled,
		"Full ModifyRoomInfoDlg switching to Hedgehog disables Random rule per C++ sub_62EC33",
		failures
	)
	sf_prep._room_info_dlg_view.confirm()
	_check(
		not sf_prep._room_info_dlg_view.visible
		and p_stage.room_title == "Phòng Mới Đổi"
		and p_stage.room_private
		and p_stage.room_password == "7777"
		and ctx_p.selected_game_mode == GameplayEnums.EGameMode.MODE_HEDGEHOG,
		"Confirming Full ModifyRoomInfoDlg updates PrepareStage title, password, private flag, and game mode",
		failures
	)

	# 3) AI Battle mode: Simple RoomInfo dialog, slot open/close auto-adds/removes AI, and AI NPC Selector chooses NPC per slot
	ctx_p.selected_game_mode = GameplayEnums.EGameMode.MODE_AI_BATTLE
	sf_prep._refresh_prepare_screen(p_stage)
	sf_prep._prepare_view._btn_roominfo.pressed.emit()
	_check(
		sf_prep._room_info_dlg_view.visible
		and sf_prep._room_info_dlg_view.is_simple_mode
		and sf_prep._room_info_dlg_view._title_edit.position == Vector2(121.0, 76.0)
		and sf_prep._room_info_dlg_view._btn_ok.position == Vector2(98.0, 195.0),
		"AI Battle RoomInfo button opens Simple CSimpleModifyRoomInfoDlg per C++ sub_975083",
		failures
	)
	sf_prep._room_info_dlg_view.cancel()

	# Default AI Battle starts with 2 active AI enemies (slots 4 & 5 occupied, slots 6 & 7 closed)
	_check(
		bool(p_stage.slots[4].get("occupied", false))
		and bool(p_stage.slots[5].get("occupied", false))
		and not bool(p_stage.slots[6].get("occupied", false))
		and sf_prep._prepare_view._slot_views[4]._btn_ai_select.visible
		and not sf_prep._prepare_view._slot_views[6]._btn_ai_select.visible,
		"AI Battle shows AI Select button (ID 3904..3907) on occupied AI slots and hides it on closed slots",
		failures
	)
	# Opening closed AI slot 6 automatically spawns an AI opponent in slot 6
	sf_prep._on_prepare_slot_toggle(6)
	_check(
		bool(p_stage.slots[6].get("occupied", false))
		and ctx_p.ai_enemy_count == 3
		and ctx_p.ai_enemy_slot_enabled[2]
		and sf_prep._prepare_view._slot_views[6]._btn_ai_select.visible,
		"AI Battle opening closed slot 6 automatically spawns an AI opponent",
		failures
	)
	# Clicking AI Select button on slot 6 opens AIBattleNpcSelectorView and picking N10 updates slot 6 NPC
	sf_prep._prepare_view._slot_views[6]._btn_ai_select.pressed.emit()
	_check(
		sf_prep._prepare_view.is_ai_npc_selector_open()
		and sf_prep._prepare_view._ai_npc_selector.target_slot_idx == 6
		and sf_prep._prepare_view._ai_npc_selector.opens_right,
		"AI Battle clicking slot 6 AI Select button opens CAIBattleNpcSelector popup anchored right",
		failures
	)
	# Index 5 in NPC_ROSTER is N10 (char_id 29, SexyGirl2)
	sf_prep._prepare_view._ai_npc_selector._npc_btns[5].pressed.emit()
	_check(
		not sf_prep._prepare_view.is_ai_npc_selector_open()
		and ctx_p.get_ai_enemy_char_id(2) == 29,
		"AI Battle selecting NPC from CAIBattleNpcSelector updates slot 6 char_id and closes popup",
		failures
	)
	# Closing occupied AI slots 6 & 5 removes them; trying to close the last remaining AI (slot 4) keeps >= 1 AI
	sf_prep._on_prepare_slot_toggle(6)
	sf_prep._on_prepare_slot_toggle(5)
	sf_prep._on_prepare_slot_toggle(4)
	_check(
		not bool(p_stage.slots[6].get("occupied", false))
		and not bool(p_stage.slots[5].get("occupied", false))
		and bool(p_stage.slots[4].get("occupied", false))
		and ctx_p.ai_enemy_count == 1,
		"AI Battle closing AI slots removes them and enforces minimum 1 active AI opponent",
		failures
	)
	sf_prep.free()

	# 4) GameStageView CPortraitWnd: 3-layer Etc/LevelIcons badge + 1:1 Portrait + 3-part PortraitDie + ConfusedFight-only skull
	var p_cat := CatalogDB.new()
	var p_img_lib: CAImageLib = p_cat.get_shared_image_lib()
	var _put_cat_spr := func(rel_path: String, sz: Vector2, off: Vector2 = Vector2.ZERO) -> Texture2D:
		var t := PlaceholderTexture2D.new()
		t.size = sz
		p_cat._sprite_cache[rel_path] = {"frames": [{"file": "mock.png", "offset": [int(-off.x), int(-off.y)]}], "_base_dir": "res://"}
		p_cat._texture_cache["%s#0" % rel_path] = {"texture": t, "offset": off, "flag": -1, "extra": []}
		return t
	_put_cat_spr.call("Character/C01-Portrait_ALayerStatic", Vector2(30.0, 29.0))
	_put_cat_spr.call("Character/C02-PortraitDie_ALayerStatic", Vector2(28.0, 26.0))
	_put_cat_spr.call("Character/C02-PortraitDie_BLayerStatic", Vector2(28.0, 26.0))
	_put_cat_spr.call("Character/C02-PortraitDie_CLayerAdjust", Vector2(28.0, 26.0))
	var lv_res_g := CAImageResource.new()
	for _lfi in range(46):
		var lt := PlaceholderTexture2D.new()
		lt.size = Vector2(16.0, 14.0)
		lv_res_g.append_frame(lt, Vector2.ZERO, 100)
	lv_res_g.resource_path = "Etc/LevelIcons"
	p_img_lib._put_sprite_cache("Etc/LevelIcons", lv_res_g)
	var skel_res_g := CAImageResource.new()
	var sk_t := PlaceholderTexture2D.new()
	sk_t.size = Vector2(34.0, 32.0)
	skel_res_g.append_frame(sk_t, Vector2.ZERO, 100)
	p_img_lib._put_sprite_cache("ConfusedFight/PortraitDieSkelton", skel_res_g)

	var p_ctx := AppContext.new()
	p_ctx.user_dynamic_info.level = 45
	var p_router := StageRouter.new(p_ctx)
	var g_rows: Array = []
	for _gr in range(7):
		var grow: Array = []
		for _gc in range(7):
			grow.append({"ground": 0, "object": -1})
		g_rows.append(grow)
	var g_map: Dictionary = {"cols": 7, "rows": 7, "spawns": [[1, 1], [5, 5]], "grid": g_rows, "items": [], "item_drop_rate": 0}
	var g_mc: MatchController = p_router.start_quick_match(g_map, {}, "PortraitTest", 1, 100, 7)
	g_mc.bombers[0].set_char_id_and_avatar(1, GameplayEnums.ETeamColor.TEAM_RED)
	g_mc.bombers[1].set_char_id_and_avatar(2, GameplayEnums.ETeamColor.TEAM_BLUE)
	g_mc.bombers[1].is_dead = true

	var gs_view := GameStageView.new()
	gs_view.bind_match(g_mc, p_cat)
	gs_view.sync_from_sim(0)
	var slot0_rec: Dictionary = gs_view._portrait_slots[0]
	var slot0_ps0: Sprite2D = (slot0_rec["parts_static"] as Array)[0] as Sprite2D
	var slot0_lv_sprs: Array = slot0_rec["level_sprites"] as Array
	var slot0_lv_lbl: Label = slot0_rec["level"] as Label
	var exp_lv45: Array[int] = LevelIconDrawer.get_composite_frames(45)
	_check(
		slot0_ps0 != null
		and slot0_ps0.visible
		and slot0_ps0.scale == Vector2.ONE
		and slot0_ps0.position == Vector2(1.0, 1.0)
		and (slot0_lv_sprs[0] as Sprite2D).visible
		and (slot0_lv_sprs[0] as Sprite2D).texture == lv_res_g.get_frame_texture(exp_lv45[0])
		and (slot0_lv_sprs[2] as Sprite2D).texture == lv_res_g.get_frame_texture(exp_lv45[2])
		and not slot0_lv_lbl.visible,
		"GameStageView CPortraitWnd renders 1:1 Portrait sprite and 3-layer Etc/LevelIcons badge",
		failures
	)
	var slot1_rec: Dictionary = gs_view._portrait_slots[1]
	var slot1_ps: Array = slot1_rec["parts_static"] as Array
	var slot1_pa: Array = slot1_rec["parts_adjust"] as Array
	var slot1_dead: Sprite2D = slot1_rec["dead"] as Sprite2D
	_check(
		(slot1_ps[0] as Sprite2D).visible
		and (slot1_ps[1] as Sprite2D).visible
		and (slot1_pa[2] as Sprite2D).visible
		and not slot1_dead.visible,
		"GameStageView CPortraitWnd switches dead character in Normal mode to PortraitDie without skull overlay",
		failures
	)
	p_ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT
	g_mc.game_stage.game_mode = GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT
	gs_view.sync_from_sim(0)
	_check(
		slot1_dead.visible,
		"GameStageView CPortraitWnd shows PortraitDieSkelton only in MODE_CONFUSED_FIGHT",
		failures
	)
	gs_view.free()
	p_cat.clear_caches()

	# 5) CACtrlGlobalBar "exit" emits exit_game_requested separately from "back" across Lobby, LobbySquare, Prepare, and Shop
	var exit_hit := [0, 0]
	var lb_exit_v := LobbyStageView.new()
	lb_exit_v.back_to_server_requested.connect(func() -> void: exit_hit[0] += 1)
	lb_exit_v.exit_game_requested.connect(func() -> void: exit_hit[1] += 1)
	lb_exit_v._bind_user_tab_button(lb_exit_v._btn_user_all, "lobby_user_all", "Tất cả")
	lb_exit_v._on_global_bar_action("back")
	lb_exit_v._on_global_bar_action("exit")
	_check(exit_hit[0] == 1 and exit_hit[1] == 1 and lb_exit_v._btn_user_all.ca_frame_mode == CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB, "LobbyStageView binds user tabs via bind_sprite and separates back vs exit_game_requested", failures)
	lb_exit_v.free()

	return failures
