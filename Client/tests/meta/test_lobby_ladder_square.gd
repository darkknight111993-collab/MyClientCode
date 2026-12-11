# @orig_class: CChannelInfo
# @orig_class: CChannelCache
# @orig_class: CChannelEnterTimer
# @orig_class: CIDSlot
# @orig_class: CLobbyTopWnd
# @orig_class: CLobbyRoomUIWnd
# @orig_class: CCreateDlgRenew
# @orig_class: CCreateOneGameTypeDialog
# @orig_class: CCreateHiddenCatchDlg
# @orig_class: CCreateLadderDlg
# @orig_class: CModifyRoomInfoDlg
# @orig_class: CSimpleModifyRoomInfoDlg
# @orig_class: CRoomDetailInfoDialog
# @orig_class: CAskBanPlayerDialog
# @orig_class: CPracticeDlg
# @orig_class: CLobbyStrategy
# @orig_class: CNormalLobbyStrategy
# @orig_class: CRPGLobbyStrategy
# @orig_class: CLadderLobbyStrategy
# @orig_class: CMissionLobbyStrategy
# @orig_class: CStageClearLobbyStrategy
# @orig_class: CHiddenCatchLobbyStrategy
# @orig_class: CExchangeLobbyStrategy
# @orig_class: CWinningLobbyStrategy
# @orig_class: CSpecialTournamentLobbyStrategy
# @orig_class: CMapSelectDialogStrategy
# @orig_class: CMapSelectNormalStrategy
# @orig_class: CMapSelectRPGStrategy
# @orig_class: CMapSelectStageClearStrategy
# @orig_class: CMapSelectDialog
# @orig_class: CLadderInfo
# @orig_class: CLadderSeasonInfo
# @orig_class: CLadderManager
# @orig_class: CCheckLadderRestrict
# @orig_class: CSeasonLadderWnd
# @orig_class: CSquareGameContext
# @orig_class: CSquarePlayMap
# @orig_class: CGOSquareObject
# @orig_class: CSquareMsgCache
# @orig_class: CLobbySquareGameContext
# @orig_class: CLobbySquareMiniMap
# @orig_class: CLobbySquareLeftSideUI
# @orig_class: CLobbyStageWithSquareUI
# @orig_class: CGOLobbySquareBigTree
# @orig_class: CGOLobbySquareQuestNpc
# @orig_class: CMapScriptSquare
class_name TestLobbyLadderSquare
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func _test_channels_and_room_dialogs(failures: Array[String]) -> void:
	var cache: ChannelCache = ChannelCache.new()
	var ch1: ChannelInfo = ChannelInfo.new(1, "Free 1", ChannelInfo.TYPE_FREE, 50, 200)
	var ch2: ChannelInfo = ChannelInfo.new(2, "Ladder 1", ChannelInfo.TYPE_LADDER, 10, 100)
	cache.upsert_channel(ch1)
	cache.upsert_channel(ch2)
	_check(ch1.can_enter(5) and ch1.get_load_ratio() == 0.25, "ChannelInfo load and entry gate should match", failures)
	_check(cache.get_channels_by_type(ChannelInfo.TYPE_LADDER).size() == 1, "ChannelCache should filter ladder channels", failures)

	var timer: ChannelEnterTimer = ChannelEnterTimer.new()
	_check(timer.start_enter(2, 1000) and not timer.start_enter(1, 1000), "ChannelEnterTimer should throttle while cooling down", failures)
	_check(timer.step_ms(1000) and timer.cooldown_ms == 0, "ChannelEnterTimer should complete after 1000ms", failures)

	var slot: IDSlot = IDSlot.new(0)
	slot.assign_player("DaoHost", GameplayEnums.ECharacterId.CHAR_C00, true, false)
	_check(slot.is_occupied() and slot.is_host and slot.is_ready, "IDSlot host should be occupied and ready", failures)
	slot.clear_slot()
	_check(not slot.is_occupied(), "IDSlot clear should empty slot", failures)

	var top: LobbyTopWnd = LobbyTopWnd.new()
	top.bind_channel(ch1)
	_check(top.channel_title == "Free 1" and top.online_users == 50, "LobbyTopWnd should display bound channel", failures)

	var rui: LobbyRoomUIWnd = LobbyRoomUIWnd.new()
	var rooms: Array[Dictionary] = []
	for i in range(10):
		rooms.append({"id": 100 + i, "title": "Room %d" % i, "state": StageEnums.ERoomState.ROOM_WAITING})
	rui.refresh_page(rooms, 1)
	_check(rui.displayed_rooms.size() == 2 and rui.select_room_at(0) == 108, "LobbyRoomUIWnd page 1 should show rooms 108-109", failures)

	var cdlg: CreateDlgRenew = CreateDlgRenew.new()
	cdlg.configure("Fast Game", GameplayEnums.EGameMode.MODE_ZOMBIE, 6, "1234")
	var cinfo: Dictionary = cdlg.confirm_create()
	_check(bool(cinfo["has_password"]) and int(cinfo["max_players"]) == 6, "CreateDlgRenew should emit configured room info", failures)

	var one_dlg: CreateOneGameTypeDialog = CreateOneGameTypeDialog.new(GameplayEnums.EGameMode.MODE_CAPTAIN)
	one_dlg.configure("Cap Room", GameplayEnums.EGameMode.MODE_NORMAL, 4)
	_check(one_dlg.game_mode == GameplayEnums.EGameMode.MODE_CAPTAIN, "CreateOneGameTypeDialog must preserve locked mode", failures)

	var hc_dlg: CreateHiddenCatchDlg = CreateHiddenCatchDlg.new(true)
	var lad_dlg: CreateLadderDlg = CreateLadderDlg.new(2)
	_check(hc_dlg.single_mode and hc_dlg.max_players == 1 and lad_dlg.max_players == 4, "Specialized create dialogs should set capacities", failures)

	var mod_dlg: ModifyRoomInfoDlg = ModifyRoomInfoDlg.new()
	var smod_dlg: SimpleModifyRoomInfoDlg = SimpleModifyRoomInfoDlg.new()
	var mres: Dictionary = mod_dlg.apply_changes("New Title", "", false)
	var sres: Dictionary = smod_dlg.rename_room("Quick Rename")
	_check(not bool(mres["allow_items"]) and str(sres["title"]) == "Quick Rename", "Modify room dialogs should update settings", failures)

	var det: RoomDetailInfoDialog = RoomDetailInfoDialog.new()
	det.inspect_room({"id": 7, "title": "Pro Room", "map_name": "Patrit01", "player_names": ["Dao", "Bazzi"]})
	_check(det.player_names.size() == 2 and det.is_open, "RoomDetailInfoDialog should open with 2 players", failures)

	var ban: AskBanPlayerDialog = AskBanPlayerDialog.new()
	ban.prompt_kick(3, "Troll")
	_check(ban.confirm() == 3 and ban.confirmed_kick, "AskBanPlayerDialog should return kicked slot", failures)

	var prac: PracticeDlg = PracticeDlg.new()
	prac.configure_practice("Patrit01", 3, 2)
	var pcfg: Dictionary = prac.confirm_start()
	_check(int(pcfg["bot_count"]) == 3 and int(pcfg["game_mode"]) == GameplayEnums.EGameMode.MODE_PRACTICE, "PracticeDlg should emit practice config", failures)


func _test_lobby_and_map_select_strategies(failures: Array[String]) -> void:
	var s_base: LobbyStrategy = LobbyStrategy.new()
	var s_norm: NormalLobbyStrategy = NormalLobbyStrategy.new()
	var s_rpg: RPGLobbyStrategy = RPGLobbyStrategy.new()
	var s_lad: LadderLobbyStrategy = LadderLobbyStrategy.new()
	var s_mis: MissionLobbyStrategy = MissionLobbyStrategy.new()
	var s_stg: StageClearLobbyStrategy = StageClearLobbyStrategy.new()
	var s_hc: HiddenCatchLobbyStrategy = HiddenCatchLobbyStrategy.new()
	var s_ex: ExchangeLobbyStrategy = ExchangeLobbyStrategy.new()
	var s_win: WinningLobbyStrategy = WinningLobbyStrategy.new()
	var s_trn: SpecialTournamentLobbyStrategy = SpecialTournamentLobbyStrategy.new(9)
	_check(s_base.allow_room_create and s_norm.default_game_mode == GameplayEnums.EGameMode.MODE_NORMAL, "Base/Normal lobby strategy check", failures)
	_check(s_rpg.make_create_dialog().game_mode == GameplayEnums.EGameMode.MODE_RPG, "RPG lobby strategy should produce RPG create dialog", failures)
	_check(s_lad.make_create_dialog().game_mode == GameplayEnums.EGameMode.MODE_LADDER, "Ladder lobby strategy should produce Ladder create dialog", failures)
	_check(s_mis.default_game_mode == GameplayEnums.EGameMode.MODE_MONSTER and s_stg.default_game_mode == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2, "Mission/StageClear lobby modes", failures)
	_check(s_hc.make_create_dialog().game_mode == GameplayEnums.EGameMode.MODE_HIDDEN_CATCH and not s_ex.allow_quick_join, "HiddenCatch/Exchange lobby strategies", failures)
	_check(s_win.default_game_mode == GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT and not s_trn.allow_room_create, "Winning/Tournament lobby strategies", failures)

	var catalog: Array[String] = ["Patrit01", "Village10", "RPG_Dungeon01", "StageClear_Boss01"]
	var m_base: MapSelectDialogStrategy = MapSelectDialogStrategy.new()
	var m_norm: MapSelectNormalStrategy = MapSelectNormalStrategy.new()
	var m_rpg: MapSelectRPGStrategy = MapSelectRPGStrategy.new()
	var m_stg: MapSelectStageClearStrategy = MapSelectStageClearStrategy.new()
	_check(m_base.filter_maps(catalog).size() == 4, "Base map strategy returns all maps", failures)
	_check(m_norm.filter_maps(catalog).size() == 2, "Normal map strategy matches Patrit + Village", failures)
	_check(m_rpg.filter_maps(catalog).size() == 2, "RPG map strategy matches RPG + Boss", failures)
	_check(m_stg.filter_maps(catalog).size() == 1, "StageClear map strategy matches StageClear_Boss01", failures)

	var prep: PrepareStage = PrepareStage.new()
	prep.map_select_dialog.load_catalog(catalog)
	_check(prep.apply_map_selection("Village10") and prep.selected_map_name == "Village10", "PrepareStage should apply selected map from MapSelectDialog", failures)
	_check(not prep.map_select_dialog.select_random(1).is_empty(), "MapSelectDialog random pick should return a map", failures)


func _test_ladder_square_and_runtime(failures: Array[String]) -> void:
	var ctx: AppContext = AppContext.new()
	_check(ctx.channel_cache.get_channel(1) != null and ctx.ladder_man != null, "AppContext should initialize ChannelCache and LadderManager", failures)

	var restrict: CheckLadderRestrict = CheckLadderRestrict.new(5)
	_check(not restrict.can_queue(3, ctx.ladder_man.current_season) and restrict.can_queue(10, ctx.ladder_man.current_season), "CheckLadderRestrict should gate by level", failures)

	ctx.ladder_man.record_player_result("Rival", GameplayEnums.EGameResult.RESULT_WIN, 150)
	ctx.ladder_man.record_player_result(ctx.player_name, GameplayEnums.EGameResult.RESULT_WIN, 200)
	var season_wnd: SeasonLadderWnd = SeasonLadderWnd.new()
	season_wnd.refresh_from_manager(ctx.ladder_man, ctx.player_name)
	_check(season_wnd.local_rank == 1 and ctx.ladder_man.my_ladder_info.tier_id >= 2, "SeasonLadderWnd should rank Player1 #1 with tier upgrade", failures)
	_check(not ctx.ladder_man.current_season.is_eligible_for_reward(ctx.ladder_man.my_ladder_info), "1 match should not yet meet 10-match reward threshold", failures)

	# MatchController ladder integration
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_LADDER
	var mc: MatchController = MatchController.new(ctx)
	mc.load_map({"cols": 11, "rows": 9, "tiles": [], "spawns": [[1, 1], [9, 7]]}, {}, "Patrit01", 1, 99)
	mc.bombers[1].is_dead = true
	mc.step_tick()
	_check(ctx.ladder_man.my_ladder_info.wins == 2, "Winning a MODE_LADDER match should increment ladder wins", failures)

	# LobbyStageWithSquareUI + Square hub
	var lsq: LobbyStageWithSquareUI = LobbyStageWithSquareUI.new()
	lsq.apply_strategy(NormalLobbyStrategy.new())
	lsq.upsert_room(1, "Lobby Room 1", StageEnums.ERoomState.ROOM_WAITING, 2, 8)
	lsq.square_ctx.enter_visitor("Player1", Vector2i(10, 7))
	lsq.square_ctx.msg_cache.push_message("Player1", "Hello Square!", 1)
	lsq.square_ctx.play_map.script_def.add_portal(Vector2i(10, 7), "SHOP")
	lsq.square_ctx.big_tree.add_wish(10)
	lsq.square_ctx.quest_npc.register_quest(501)
	lsq.left_side_ui.trigger_shortcut("INVENTORY")
	lsq.refresh_lobby_ui()
	_check(lsq.room_ui_wnd.displayed_rooms.size() == 1, "LobbyStageWithSquareUI should populate room UI", failures)
	_check(lsq.square_minimap.markers.size() >= 3, "Square minimap should track visitor + tree + quest NPC", failures)
	_check(lsq.square_ctx.big_tree.growth_stage == 2 and lsq.square_ctx.play_map.script_def.query_portal(Vector2i(10, 7)) == "SHOP", "Square tree growth and portal query should work", failures)
	var tree_pos: Vector2i = TileGrid.grid_to_pixel_anchor(10, 7)
	_check(lsq.square_ctx.play_map.find_interactable_near(tree_pos.x, tree_pos.y) == lsq.square_ctx.big_tree, "SquarePlayMap should find Big Tree in interact range", failures)


func run() -> Array[String]:
	var failures: Array[String] = []
	_test_channels_and_room_dialogs(failures)
	_test_lobby_and_map_select_strategies(failures)
	_test_ladder_square_and_runtime(failures)
	return failures
