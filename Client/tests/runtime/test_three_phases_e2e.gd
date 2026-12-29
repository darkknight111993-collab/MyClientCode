class_name TestThreePhasesE2E
extends RefCounted

var _failures: Array[String] = []


func _expect(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)


func _sample_map() -> Dictionary:
	var rows: Array = []
	for r in range(13):
		var row: Array = []
		for c in range(15):
			var is_box: bool = (r == 1 and c == 2)
			var is_pillar: bool = (r % 2 == 1 and c % 2 == 1 and not (r == 1 and c == 1))
			row.append({
				"ground": 0,
				"object": 2 if is_box else (1 if is_pillar else -1),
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


func _sample_id_map() -> Dictionary:
	return {
		1: "Tile00_Static/Pillar",
		2: "Tile00_Box/Crate",
	}


func test_phase1_vertical_slice_and_skill() -> void:
	var ctx := AppContext.new()
	var router := StageRouter.new(ctx)
	var mc: MatchController = router.start_quick_match(_sample_map(), _sample_id_map(), "Patrit01", 1, 0, 1337)
	_expect(mc.bombers.size() == 2, "Phase 1 spawns P1 + 1 bot")
	_expect(mc.tile_grid.get_tile_type(2, 1) == MapEnums.ETileType.TILE_BOX, "Phase 1 box exists before blast")

	# Place bomb and step until detonation breaks box at (2, 1)
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_SPACE)
	router.step_tick(30)
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_SPACE)
	_expect(mc.bombs.size() == 1, "Phase 1 bomb placed via InputMan")

	# Cast Q skill
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_Q)
	router.step_tick(60)
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_Q)
	_expect(mc.local_skill_char.sp_current < mc.local_skill_char.sp_max, "Phase 1 VK_Q skill consumes SP")

	# Walk south out of blast radius and wait for bomb fuse
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_DOWN)
	for t in range(100):
		router.step_tick(90 + t * 30)
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_DOWN)
	_expect(mc.tile_grid.get_tile_type(2, 1) == MapEnums.ETileType.TILE_GROUND, "Phase 1 bomb blast destroys box")


func test_phase2_full_stage_flow() -> void:
	var ctx := AppContext.new()
	ctx.set_player_name("TesterVN")
	var router := StageRouter.new(ctx)

	var login_st: LoginStage = router.enter_stage(StageEnums.EStageId.STAGE_LOGIN, 0) as LoginStage
	_expect(login_st != null, "Phase 2 entered LoginStage")
	login_st.begin_login(ctx.player_name)
	login_st.complete_login(true, 0)
	router.step_tick(10)
	_expect(router.current_stage is SelectServerStage, "Phase 2 LoginStage -> SelectServerStage")

	var srv_st: SelectServerStage = router.current_stage as SelectServerStage
	srv_st.select_channel(1, 1, StageEnums.EChannelType.CHANNEL_FREE)
	router.step_tick(20)
	_expect(router.current_stage is LobbyStage, "Phase 2 SelectServerStage -> LobbyStage")

	var lobby_st: LobbyStage = router.current_stage as LobbyStage
	lobby_st.upsert_room(101, "Arena Room", StageEnums.ERoomState.ROOM_WAITING, 1, 8)
	_expect(lobby_st.get_visible_rooms().size() == 1, "Phase 2 LobbyStage room visible")

	var prep_st: PrepareStage = router.enter_stage(StageEnums.EStageId.STAGE_PREPARE, 100) as PrepareStage
	ctx.map_select_dlg.load_catalog(["Patrit01", "Village01", "Camp01"])
	ctx.map_select_dlg.select_map("Village01")
	ctx.selected_map_name = "Village01"
	ctx.selected_character_id = GameplayEnums.ECharacterId.CHAR_C01
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_GOLD_FLAG
	ctx.room_bot_count = 2
	prep_st.occupy_slot(0, 1, GameplayEnums.ETeamColor.TEAM_RED)
	prep_st.set_slot_ready(0, true)
	prep_st.apply_map_selection("Village01")
	_expect(prep_st.start_room_match(), "Phase 2 PrepareStage.start_room_match succeeds")

	var mc: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 200, 777)
	_expect(mc.map_name == "Village01", "Phase 2 match uses selected map")
	_expect(mc.bombers[0].char_id == GameplayEnums.ECharacterId.CHAR_C01, "Phase 2 match uses selected character")
	_expect(mc.gold_flag_component.enabled, "Phase 2 match enables selected Gold Flag mode")
	_expect(mc.bombers.size() == 3, "Phase 2 match spawns 1 player + 2 bots")


func test_phase3_shop_pet_monster_and_lan_sync() -> void:
	var ctx := AppContext.new()
	var router := StageRouter.new(ctx)

	# Shop purchase + Pet equip
	_expect(ctx.shop_catalog.size() >= 5, "Phase 3 seeded shop catalog")
	var pet_shop_item: ShopItem = ctx.shop_catalog[0]
	var buy_dlg := ItemBuyDlg.new()
	buy_dlg.open_for_item(pet_shop_item, 1)
	var bought_pet: UserItem = buy_dlg.confirm_purchase(ctx.item_inventory)
	_expect(bought_pet != null, "Phase 3 purchased Rescue Puppy Pet")
	_expect(ctx.item_inventory.equip_by_sn(bought_pet.item_sn), "Phase 3 equipped purchased Pet")

	# Monster PvE StageClearScript + fx/MapScriptTemplate load + PvE victory when monsters defeated
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_MONSTER
	ctx.room_bot_count = 1
	var mc_pve: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 0, 42)
	var sample_templates: Dictionary = {
		"fx/MapScriptTemplate/MonInfo_00_MonGolem_00/data.xml":
			"<MonInfo><InitInfo type=\"NpcGolemMon\" image=\"Game/MonGolem\" boss=\"1\" life=\"Max=2000,Anger=400,gageBar=1\" damage=\"1\" defaultSpeed=\"2\"/><MonLevel value=\"1\"><Difficulty value=\"1\"><InitInfo life=\"Max=1000,Anger=350,gageBar=1\"/></Difficulty><Difficulty value=\"3\"><InitInfo life=\"Max=2000,Anger=500,gageBar=1\"/></Difficulty></MonLevel></MonInfo>",
		"fx/MapScriptTemplate/MonAction_00_MonGolem_00/data.xml":
			"<MonAction><Triggers><Time until=\"-1\"><Trigger type=\"bossAnger\" actionList=\"601\"/></Time></Triggers><ActionLists><ActionList name=\"601\"><Action name=\"playAnim\"/></ActionList></ActionLists></MonAction>",
	}
	var sample_sc_xml: String = "<MapScript><StageClearScript><ScriptObjects><ScriptObject><InitInfo type=\"NpcBasicMon\" image=\"Game/AquaMon00\" pos=\"5,6\" life=\"Max=1\" fromStart=\"1\"/></ScriptObject><ScriptObject><InitInfo type=\"NpcBasicMon\" image=\"Game/AquaMon00\" pos=\"9,6\" life=\"Max=1\" fromStart=\"1\"/></ScriptObject></ScriptObjects><ScriptObjectTemplates difficulty=\"1,3\"><ScriptObjectTemplate monInfo=\"MonInfo_00_MonGolem_00\" monAction=\"MonAction_00_MonGolem_00\"><InitInfo pos=\"7,6\" fromStart=\"1\"/></ScriptObjectTemplate></ScriptObjectTemplates></StageClearScript></MapScript>"
	var tpl_reader := func(p: String) -> String: return str(sample_templates.get(p, ""))
	mc_pve.load_stage_clear_script_xml(sample_sc_xml, 1, 1, "", tpl_reader)
	_expect(mc_pve.local_pet != null, "Phase 3 equipped pet spawned in match")
	_expect(mc_pve.monster_component.enabled, "Phase 3 Monster PvE component enabled")
	_expect(mc_pve.monster_component.get_alive_monster_count() == 3, "Phase 3 Monster PvE spawns 2 Basic + 1 Golem from StageClearScript XML")

	for mon: GONpcObject in mc_pve.monster_component.monsters:
		mon.hp = 0
		mon.set_valid(false)
	mc_pve.step_tick()
	_expect(mc_pve.game_stage.round_state == StageEnums.EGameRoundState.ROUND_RESULT, "Phase 3 Monster PvE finishes when all monsters die")
	_expect(mc_pve.game_stage.game_result == GameplayEnums.EGameResult.RESULT_WIN, "Phase 3 Monster PvE grants Victory")

	# LAN UDPPeerMan + NetSyncMan + remote slot input & snapshot sync
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_NORMAL
	ctx.udp_peer_man.register_peer(2, "192.168.1.50", 27015)
	_expect(ctx.udp_peer_man.get_peer_count() == 1, "Phase 3 UDPPeerMan tracks LAN peer")
	ctx.net_sync_man.local_tick = 10
	ctx.net_sync_man.apply_sync_sample(12, 18)
	_expect(ctx.net_sync_man.synced and ctx.net_sync_man.rtt_ms == 18, "Phase 3 NetSyncMan syncs server tick & RTT")

	var mc_host: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 100, 99)
	mc_host.set_slot_remote_controlled(1, true)
	var before_x: int = mc_host.bombers[1].pos_x
	mc_host.apply_remote_input(1, GOBomberBase.DIR_LEFT, false, false)
	mc_host.step_tick()
	_expect(mc_host.bombers[1].pos_x < before_x, "Phase 3 remote slot input moves remote player on host")

	var snap: Dictionary = mc_host.export_net_snapshot()
	var mc_client := MatchController.new(ctx, GameStage.new())
	mc_client.load_map(_sample_map(), _sample_id_map(), "Patrit01", 1, 99)
	mc_client.apply_net_snapshot(snap)
	_expect(mc_client.bombers[1].pos_x == mc_host.bombers[1].pos_x, "Phase 3 client snapshot sync matches host position")


func test_templates_and_bgm_management() -> void:
	var ctx := AppContext.new()
	var loaded: int = ctx.load_sound_table_dict({
		"wave": {"24": {"path": "Wave/BombSet"}},
		"mp3": {
			"36": {"path": "Mp3/Patrit"},
			"45": {"path": "Mp3/StageLogin"},
		},
	})
	_expect(loaded == 3, "SoundTable nested loader loads wave + mp3 entries")
	_expect(ctx.sound_man.get_wave_path(24) == "Wave/BombSet", "SoundManRenew registers wave from nested sound_table")
	_expect(ctx.sound_man.get_mp3_path(36) == "Mp3/Patrit", "SoundManRenew registers mp3 from nested sound_table")
	_expect(ctx.sound_man.play_bgm_id(36) and ctx.sound_man.bgm_track == "Mp3/Patrit", "SoundManRenew.play_bgm_id sets bgm_track")

	var router := StageRouter.new(ctx)
	router.enter_stage(StageEnums.EStageId.STAGE_LOGIN, 0)
	_expect(ctx.sound_man.bgm_track == "Mp3/StageLogin", "LoginStage selects Mp3/StageLogin BGM")
	router.enter_stage(StageEnums.EStageId.STAGE_SELECT_SERVER, 30)
	_expect(ctx.sound_man.bgm_track == "Mp3/StageChannel", "SelectServerStage selects Mp3/StageChannel BGM")
	router.enter_stage(StageEnums.EStageId.STAGE_PREPARE, 60)
	_expect(ctx.sound_man.bgm_track == "Mp3/Prepare", "PrepareStage selects Mp3/Prepare BGM")

	var map_with_bgm: Dictionary = _sample_map()
	map_with_bgm["bgm"] = "fx/MP3/Patrit/sound.ogg"
	var mc: MatchController = router.start_quick_match(map_with_bgm, _sample_id_map(), "Patrit01", 1, 90, 1337)
	_expect(ctx.sound_man.bgm_track == "fx/MP3/Patrit/sound.ogg", "Normal match plays map.json bgm path")

	# Detonate bomb to verify GOFlame + GOItem template bindings
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_SPACE)
	router.step_tick(120)
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_SPACE)
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_DOWN)
	var saw_flame_tpl: bool = false
	var saw_normal_exp_fx: bool = false
	for t in range(100):
		router.step_tick(150 + t * 30)
		for fl: GOFlame in mc.flames:
			if fl.template_name == "Flame/Flame":
				saw_flame_tpl = true
		for sfx: GOSimpleShowEffect in mc.active_effects:
			if sfx.template_name.find("BombExplosion") >= 0:
				saw_normal_exp_fx = true
		if not mc.bomb_explosion_effects.is_empty():
			saw_normal_exp_fx = true
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_DOWN)
	_expect(saw_flame_tpl, "Blast flames bind Flame/Flame objecttable template")
	_expect(not saw_normal_exp_fx, "Normal bombs spawn only GOFlame water streams and zero BombExplosion001")
	_expect(not mc.field_item_objs.is_empty() and not mc.field_item_objs[0].template_name.is_empty(), "Dropped field items spawn GOItem with template_name")

	# Verify Pet + Monster templates + Monster mode BGM override
	var buy_dlg := ItemBuyDlg.new()
	buy_dlg.open_for_item(ctx.shop_catalog[0], 1)
	var bought_pet: UserItem = buy_dlg.confirm_purchase(ctx.item_inventory)
	if bought_pet != null:
		ctx.item_inventory.equip_by_sn(bought_pet.item_sn)
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_MONSTER
	var mc_mon: MatchController = router.start_match_from_context(map_with_bgm, _sample_id_map(), 5000, 42)
	var mon_tpl_xml: String = "<MapScript><StageClearScript><ScriptObjects><ScriptObject><InitInfo type=\"NpcBasicMon\" image=\"Game/AquaMon00\" pos=\"5,6\" life=\"Max=1\" fromStart=\"1\"/></ScriptObject><ScriptObject><InitInfo type=\"NpcBasicMon\" image=\"Game/AquaMon00\" pos=\"9,6\" life=\"Max=1\" fromStart=\"1\"/></ScriptObject><ScriptObject><InitInfo type=\"NpcGolemMon\" image=\"Game/MonGolem\" boss=\"1\" pos=\"7,6\" life=\"Max=2000,Anger=400,gageBar=1\" fromStart=\"1\"/></ScriptObject></ScriptObjects></StageClearScript></MapScript>"
	mc_mon.load_stage_clear_script_xml(mon_tpl_xml, 1, 1)
	_expect(ctx.sound_man.bgm_track == "Mp3/boss", "Monster mode switches BGM to Mp3/boss")
	_expect(mc_mon.local_pet != null and mc_mon.local_pet.template_name == "Pet/Pet_001", "Local pet binds Pet/Pet_001 template")
	_expect(mc_mon.monster_component.monsters.size() == 3 and mc_mon.monster_component.monsters[2].template_name == "Game/MonGolem", "Monsters bind authentic StageClearScript XML templates")


func test_prepare_room_dynamic_layouts() -> void:
	var ctx := AppContext.new()
	var router := StageRouter.new(ctx)
	var prep: PrepareStage = router.enter_stage(StageEnums.EStageId.STAGE_PREPARE, 0) as PrepareStage

	# 1. Layout detection + PrepareStage slot locking + map strategy swap
	_expect(PrepareStage.get_layout_for_mode(GameplayEnums.EGameMode.MODE_NORMAL) == PrepareStage.LAYOUT_PVP_8, "Normal uses PvP 8-slot layout")
	_expect(PrepareStage.get_layout_for_mode(GameplayEnums.EGameMode.MODE_MONSTER) == PrepareStage.LAYOUT_PVE_4, "Monster uses PvE 4-slot layout")
	_expect(PrepareStage.get_layout_for_mode(GameplayEnums.EGameMode.MODE_RPG) == PrepareStage.LAYOUT_PVE_4, "RPG uses PvE 4-slot layout")
	_expect(PrepareStage.get_layout_for_mode(GameplayEnums.EGameMode.MODE_AI_BATTLE) == PrepareStage.LAYOUT_AI_BATTLE, "AI Battle uses 2-faction layout")
	_expect(PrepareStage.get_layout_for_mode(GameplayEnums.EGameMode.MODE_PRACTICE) == PrepareStage.LAYOUT_PRACTICE, "Practice uses solo practice layout")

	prep.configure_for_mode(GameplayEnums.EGameMode.MODE_MONSTER)
	_expect(prep.room_layout == PrepareStage.LAYOUT_PVE_4 and prep.max_player_slots == 4, "PrepareStage PvE configures 4 active slots")
	_expect(not bool(prep.slots[3]["locked"]) and bool(prep.slots[4]["locked"]), "PrepareStage PvE unlocks slots 0..3 and locks 4..7")
	_expect(prep.map_select_dialog.strategy is MapSelectStageClearStrategy, "PrepareStage Monster swaps to MapSelectStageClearStrategy")

	prep.configure_for_mode(GameplayEnums.EGameMode.MODE_RPG)
	_expect(prep.map_select_dialog.strategy is MapSelectRPGStrategy, "PrepareStage RPG swaps to MapSelectRPGStrategy")

	prep.configure_for_mode(GameplayEnums.EGameMode.MODE_AI_BATTLE)
	_expect(prep.room_layout == PrepareStage.LAYOUT_AI_BATTLE and prep.max_player_slots == 8, "PrepareStage AI Battle unlocks all 8 faction slots")
	_expect(not bool(prep.slots[7]["locked"]), "PrepareStage AI Battle slot 7 is unlocked")

	prep.configure_for_mode(GameplayEnums.EGameMode.MODE_PRACTICE)
	_expect(prep.room_layout == PrepareStage.LAYOUT_PRACTICE and prep.max_player_slots == 2, "PrepareStage Practice caps at 2 slots")
	_expect(not bool(prep.slots[1]["locked"]) and bool(prep.slots[2]["locked"]), "PrepareStage Practice locks slots 2..7")

	# 2. CreateDlgRenew auto max_players + room_layout metadata
	var cdlg := CreateDlgRenew.new()
	cdlg.configure("Boss Raid", GameplayEnums.EGameMode.MODE_MONSTER, -1, "777")
	var c_pve: Dictionary = cdlg.confirm_create()
	_expect(int(c_pve["max_players"]) == 4 and int(c_pve["room_layout"]) == PrepareStage.LAYOUT_PVE_4 and bool(c_pve["has_password"]), "CreateDlgRenew caps PvE room to 4 slots and reports PvE layout")

	cdlg.configure("Solo Lab", GameplayEnums.EGameMode.MODE_PRACTICE, -1, "")
	var c_prac: Dictionary = cdlg.confirm_create()
	_expect(int(c_prac["max_players"]) == 2 and int(c_prac["room_layout"]) == PrepareStage.LAYOUT_PRACTICE, "CreateDlgRenew caps Practice room to 2 slots")

	# 3. MatchController PvP custom team colors
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_NORMAL
	ctx.room_bot_count = 2
	ctx.room_slot_teams[0] = GameplayEnums.ETeamColor.TEAM_GREEN
	ctx.room_slot_teams[1] = GameplayEnums.ETeamColor.TEAM_GREEN
	ctx.room_slot_teams[2] = GameplayEnums.ETeamColor.TEAM_PURPLE
	var mc_pvp: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 100, 11)
	_expect(mc_pvp.bombers.size() == 3, "PvP spawns player + 2 bots")
	_expect(mc_pvp.bombers[0].team_color == GameplayEnums.ETeamColor.TEAM_GREEN and mc_pvp.bombers[1].team_color == GameplayEnums.ETeamColor.TEAM_GREEN and mc_pvp.bombers[2].team_color == GameplayEnums.ETeamColor.TEAM_PURPLE, "PvP applies custom per-slot team colors")

	# 4. MatchController PvE 4-slot cap, all-Red squad, and MonInfo <MonLevel><Difficulty> XML override
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_MONSTER
	ctx.room_bot_count = 6  # exceeds 4-slot cap -> must clamp to 3 allies (4 total)
	var diff_tpls: Dictionary = {
		"fx/MapScriptTemplate/MonInfo_00_MonGolem_00/data.xml":
			"<MonInfo><InitInfo type=\"NpcGolemMon\" image=\"Game/MonGolem\" boss=\"1\" life=\"Max=2000,Anger=400,gageBar=1\"/><MonLevel value=\"1\"><Difficulty value=\"1\"><InitInfo life=\"Max=1000,Anger=350,gageBar=1\"/></Difficulty><Difficulty value=\"3\"><InitInfo life=\"Max=2000,Anger=500,gageBar=1\"/></Difficulty></MonLevel></MonInfo>",
	}
	var diff_sc_xml: String = "<MapScript><StageClearScript><ScriptObjectTemplates difficulty=\"1,3\"><ScriptObjectTemplate monInfo=\"MonInfo_00_MonGolem_00\"><InitInfo pos=\"7,6\" fromStart=\"1\"/></ScriptObjectTemplate></ScriptObjectTemplates></StageClearScript></MapScript>"
	var diff_reader := func(p: String) -> String: return str(diff_tpls.get(p, ""))
	ctx.pve_difficulty = 1
	var mc_pve_easy: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 200, 22)
	mc_pve_easy.load_stage_clear_script_xml(diff_sc_xml, 1, 1, "", diff_reader)
	var easy_boss_hp: int = mc_pve_easy.monster_component.monsters[0].max_hp
	ctx.pve_difficulty = 3
	var mc_pve_hard: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 300, 22)
	mc_pve_hard.load_stage_clear_script_xml(diff_sc_xml, 1, 3, "", diff_reader)
	_expect(mc_pve_hard.bombers.size() == 4, "PvE clamps squad size to 4 co-op bombers max")
	_expect(mc_pve_hard.bombers[3].team_color == GameplayEnums.ETeamColor.TEAM_RED, "PvE puts all squad members on Red co-op team")
	_expect(easy_boss_hp == 1000 and mc_pve_hard.monster_component.monsters[0].max_hp == 2000, "PvE difficulty overrides boss HP via MonInfo <MonLevel><Difficulty> XML")

	# 5. MatchController AI Battle 2 factions (Red allies vs Blue enemies + AI tier)
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_AI_BATTLE
	ctx.ai_battle_tier = 4
	ctx.ai_ally_count = 2
	ctx.ai_enemy_count = 3
	var mc_ai: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 400, 33)
	_expect(mc_ai.ai_battle_component.stage_level == 4, "AI Battle applies configured AI tier")
	_expect(mc_ai.bombers.size() == 6, "AI Battle spawns 1 player + 2 Red allies + 3 Blue enemies")
	_expect(mc_ai.bombers[0].team_color == GameplayEnums.ETeamColor.TEAM_RED and mc_ai.bombers[2].team_color == GameplayEnums.ETeamColor.TEAM_RED, "AI Battle assigns player & allies to Red faction")
	_expect(mc_ai.bombers[3].team_color == GameplayEnums.ETeamColor.TEAM_BLUE and mc_ai.bombers[5].team_color == GameplayEnums.ETeamColor.TEAM_BLUE, "AI Battle assigns enemies to Blue faction")

	# 6. MatchController Practice solo vs dummy toggle
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_PRACTICE
	ctx.practice_dummy_enabled = false
	var mc_prac_solo: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 500, 44)
	_expect(mc_prac_solo.bombers.size() == 1, "Practice with dummy disabled spawns solo player only")
	ctx.practice_dummy_enabled = true
	var mc_prac_dummy: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 600, 44)
	_expect(mc_prac_dummy.bombers.size() == 2, "Practice with dummy enabled spawns player + 1 target dummy")


func test_match_end_timeout_and_reward_dialogs() -> void:
	# 1. Standalone GameStage timeout defaults game_result to RESULT_DRAW
	var gs_standalone := GameStage.new()
	gs_standalone.on_match_end()
	_expect(gs_standalone.round_state == StageEnums.EGameRoundState.ROUND_RESULT and gs_standalone.game_result == GameplayEnums.EGameResult.RESULT_DRAW, "Standalone GameStage.on_match_end defaults game_result to RESULT_DRAW")

	# 2. PvP timeout -> MatchController evaluates RESULT_DRAW + opens CGameResultRewardDlg + credits exact Lucci
	var ctx := AppContext.new()
	var router := StageRouter.new(ctx)
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_NORMAL
	ctx.room_bot_count = 1
	var lucci_before: int = ctx.item_inventory.lucci_balance
	var mc_pvp: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 0, 101)
	mc_pvp.game_context.elapsed_ms = mc_pvp.game_context.time_limit_ms - GameObject.TICK_MS
	mc_pvp.step_tick()
	_expect(mc_pvp.game_stage.round_state == StageEnums.EGameRoundState.ROUND_RESULT, "PvP timeout enters ROUND_RESULT")
	_expect(mc_pvp.game_stage.game_result == GameplayEnums.EGameResult.RESULT_DRAW, "PvP timeout resolves to RESULT_DRAW via MatchController")
	_expect(mc_pvp.match_end_reason == "timeout", "PvP timeout records timeout end reason")
	_expect(mc_pvp.result_reward_dlg != null and mc_pvp.result_reward_dlg.is_open, "PvP timeout opens GameResultRewardDlg")
	var pvp_totals: Dictionary = mc_pvp.last_reward_summary
	_expect(ctx.item_inventory.lucci_balance == lucci_before + int(pvp_totals["total_lucci"]), "PvP timeout credits exact local-server reward Lucci")

	# 3. PvE Boss timeout with Boss alive -> RESULT_LOSE
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_MONSTER
	ctx.room_bot_count = 1
	var mc_pve: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 100, 102)
	mc_pve.game_context.elapsed_ms = mc_pve.game_context.time_limit_ms - GameObject.TICK_MS
	mc_pve.step_tick()
	_expect(mc_pve.game_stage.game_result == GameplayEnums.EGameResult.RESULT_LOSE and mc_pve.match_end_reason == "timeout", "PvE Boss timeout with monsters alive resolves to RESULT_LOSE")
	_expect(mc_pve.result_reward_dlg != null and mc_pve.result_reward_dlg.result_code == GameplayEnums.EGameResult.RESULT_LOSE, "PvE timeout populates GameResultRewardDlg with RESULT_LOSE")

	# 4. AI Battle win -> opens CDlgAIBattleResult + updates AI tier + credits exact AI Lucci
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_AI_BATTLE
	ctx.ai_battle_tier = 2
	ctx.ai_ally_count = 0
	ctx.ai_enemy_count = 2
	var ai_lucci_before: int = ctx.item_inventory.lucci_balance
	var mc_ai: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 200, 103)
	for i in range(1, mc_ai.bombers.size()):
		mc_ai._kill_bomber(i)
	mc_ai.step_tick()
	_expect(mc_ai.game_stage.game_result == GameplayEnums.EGameResult.RESULT_WIN, "AI Battle win triggers RESULT_WIN")
	_expect(mc_ai.ai_battle_result_dlg != null and mc_ai.ai_battle_result_dlg.is_open, "AI Battle win opens DlgAIBattleResult")
	_expect(mc_ai.ai_battle_result_dlg.achieved_tier == 2 and mc_ai.ai_battle_result_dlg.reward_lucci > 0, "DlgAIBattleResult computes tier and reward Lucci")
	_expect(str(mc_ai.last_reward_summary.get("dialog_class", "")) == "CDlgAIBattleResult", "AI Battle summary tags CDlgAIBattleResult")
	_expect(ctx.item_inventory.lucci_balance == ai_lucci_before + mc_ai.ai_battle_result_dlg.reward_lucci, "AI Battle win credits exact DlgAIBattleResult Lucci")


func test_bomb_kick_and_movable_box_push() -> void:
	# Build open corridor map on row 2: player at (1, 2), movable box at (2, 2), open (3, 2) & (4, 2), static pillar at (5, 2)
	var rows: Array = []
	for r in range(13):
		var row: Array = []
		for c in range(15):
			var obj_id: int = -1
			var movable: bool = false
			if r == 2 and c == 2:
				obj_id = 2
				movable = true
			elif r == 2 and c == 5:
				obj_id = 1
			elif r == 1 and c == 2:
				obj_id = 2
				movable = false
			row.append({"ground": 0, "object": obj_id, "movable": movable})
		rows.append(row)
	var map_d: Dictionary = {
		"cols": 15,
		"rows": 13,
		"spawns": [[1, 2], [13, 11]],
		"grid": rows,
		"items": [],
		"item_drop_rate": 0,
	}
	var ctx := AppContext.new()
	var router := StageRouter.new(ctx)
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_PRACTICE
	ctx.practice_dummy_enabled = false
	var mc: MatchController = router.start_match_from_context(map_d, _sample_id_map(), 0, 202)
	_expect(mc.tile_grid.is_box_movable(2, 2), "Cell (2,2) loads as movable box")
	_expect(not mc.tile_grid.is_box_movable(2, 1), "Cell (2,1) loads as non-movable box")

	# 1. Push movable box from (2,2) -> (3,2) by holding RIGHT for PUSH_BOX_HOLD_TICKS
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_RIGHT)
	for t in range(MatchController.PUSH_BOX_HOLD_TICKS + 4):
		router.step_tick(t * 30)
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_RIGHT)
	_expect(mc.tile_grid.get_tile_type(2, 2) == MapEnums.ETileType.TILE_GROUND, "Movable box vacated source cell (2,2)")
	_expect(mc.tile_grid.is_box_movable(3, 2), "Movable box moved into destination cell (3,2)")
	var box_evs: Array[Dictionary] = mc.drain_box_move_events()
	_expect(box_evs.size() == 1 and box_evs[0]["from"] == Vector2i(2, 2) and box_evs[0]["to"] == Vector2i(3, 2), "MatchController emits box move event for GameStageView")
	var pushed_mb: GOTileMoveAbleBox = mc.movable_boxes.get(Vector2i(3, 2), null) as GOTileMoveAbleBox
	_expect(pushed_mb != null and pushed_mb.pos_x > 80 and pushed_mb.pos_x < 120, "GOTileMoveAbleBox slides smoothly at SLIDE_STEP_PX=4 px/tick toward target cell")
	for extra_t in range(6):
		router.step_tick((MatchController.PUSH_BOX_HOLD_TICKS + 4 + extra_t) * 30)
	_expect(pushed_mb != null and pushed_mb.pos_x == 120, "GOTileMoveAbleBox snaps to destination cell anchor after 10 slide ticks")

	# 2. Kick bomb using Shoe item: place bomb at (2, 4), move player to (1, 4), pick up Shoe, press RIGHT
	mc.bombers[0].clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 4).x, TileGrid.grid_to_pixel_anchor(2, 4).y, mc.tile_grid.rows)
	_expect(mc.try_place_bomb(0), "Placed bomb at (2,4)")
	mc.bombers[0].clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(1, 4).x, TileGrid.grid_to_pixel_anchor(1, 4).y, mc.tile_grid.rows)
	mc.bomber_stats[0]["can_kick"] = true
	mc.tile_grid.set_cell(6, 4, MapEnums.ETileType.TILE_STATIC, 1, 0, false)
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_RIGHT)
	router.step_tick(1000)
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_RIGHT)
	_expect(mc.bombs.size() == 1 and mc.bombs[0].slide_state == GOBomb.SLIDE_KICK, "Kicking adjacent bomb starts SLIDE_KICK")
	_expect(mc.kicked_object_effects.size() >= 1 and mc.kicked_object_effects[0].template_name == "Effect/KickedObject", "Kicking adjacent bomb spawns authentic GOKickedObjectEffect (Effect/KickedObject)")
	_expect(mc.bombs[0].can_draw(true), "Kicked sliding bomb remains visible via can_draw()")
	for t in range(30):
		router.step_tick(1030 + t * 30)
	_expect(mc.bombs[0].grid_col == 5 and mc.bombs[0].grid_row == 4 and mc.bombs[0].slide_state == GOBomb.SLIDE_LANDED, "Kicked bomb slides across corridor and stops cleanly at (5,4) before static wall (6,4)")

	# 2b. Real field_items pickup of Item/Shoe + perpendicular offset kick (10x10 inner core corner check, sub_59DA6F) + flying mount suppression
	mc.bombs.clear()
	mc.bomb_fuses.clear()
	mc.bomber_stats[0]["can_kick"] = false
	mc.field_items.clear()
	mc.field_item_objs.clear()
	var shoe_obj: GOItem = mc._create_field_item_obj(1, 5, AssetEnums.EItemCode.ITEM_SHOE, "Item/Shoe")
	mc.field_items.append({"col": 1, "row": 5, "item_code": AssetEnums.EItemCode.ITEM_SHOE, "name": "Item/Shoe", "obj": shoe_obj})
	mc.bombers[0].clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(1, 5).x, TileGrid.grid_to_pixel_anchor(1, 5).y, mc.tile_grid.rows)
	mc._check_item_pickup_for_bomber(0)
	_expect(bool(mc.bomber_stats[0]["can_kick"]), "Picking up Item/Shoe from field_items enables can_kick")
	var off_bomb := GOBomb.new()
	off_bomb.set_stage(mc.game_stage)
	off_bomb.spawn_init({"owner_slot": 1, "power": 1, "col": 2, "row": 4}, mc.tile_grid, ctx.bomb_deco_man)
	mc.bombs.append(off_bomb)
	mc.bomb_fuses.append(90)
	# pos_x=55 (right core edge 79), pos_y=215 (row 4 bomb hit by top core 191 while get_grid_cell().y == 5)
	mc.bombers[0].set_pos(55, 215)
	mc.bombers[0].move_input_dir = GOBomberBase.DIR_RIGHT
	mc._try_kick_or_push_for_bomber(0)
	_expect(off_bomb.slide_state == GOBomb.SLIDE_KICK, "Shoe kicks bomb at perpendicular core offset where get_grid_cell() lands in neighbor row")
	off_bomb.slide_state = GOBomb.SLIDE_IDLE
	mc.mount_ship(0, AssetEnums.EShipId.SHIP_AIRSHIP)
	mc._try_kick_or_push_for_bomber(0)
	_expect(off_bomb.slide_state == GOBomb.SLIDE_IDLE, "Flying mount does not kick ground bombs")
	mc.bombers[0].is_mounted_ship = false
	mc.bombers[0].ship = null


func test_active_item_groups_and_mounts() -> void:
	var ctx := AppContext.new()
	var router := StageRouter.new(ctx)
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_NORMAL
	var mc: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 1, 303)
	var p0: GOBomber = mc.bombers[0]
	var p1: GOBomber = mc.bombers[1]
	p0.team_color = GameplayEnums.ETeamColor.TEAM_RED
	p1.team_color = GameplayEnums.ETeamColor.TEAM_BLUE
	mc.set_slot_remote_controlled(1, true)

	# 1. Wild Ginseng (GRP_GINSENG): temporarily maxes bombs/power/speed and restores original stats (+ pickups during buff) on expiry.
	var orig_bombs: int = int(mc.bomber_stats[0]["max_bombs"])
	var orig_power: int = int(mc.bomber_stats[0]["bomb_power"])
	var orig_speed: int = p0.base_speed
	var g_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG, 1)
	_expect(g_slot >= 0 and mc.use_belt_slot(0, g_slot), "Wild Ginseng activates from belt")
	_expect(int(mc.bomber_stats[0]["max_bombs"]) == int(mc.bomber_stats[0]["max_bombs_cap"]) and int(mc.bomber_stats[0]["bomb_power"]) == int(mc.bomber_stats[0]["max_power_cap"]) and p0.base_speed == p0.speed_cap, "Wild Ginseng boosts bombs, power, and speed to character MAX caps")
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_BOMB)
	mc.bomber_stats[0]["ginseng_ticks"] = 1
	mc.step_tick()
	_expect(int(mc.bomber_stats[0]["max_bombs"]) == orig_bombs + 1 and int(mc.bomber_stats[0]["bomb_power"]) == orig_power and p0.base_speed == orig_speed, "Wild Ginseng restores original stats (+ pickup during buff) on expiry")

	# 2. Slow-Web Trap (ITEM_BOND -> TRAP_BOND_SLOW): enemy stepping on trap gets slowed to speed 2.
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(4, 2).x, TileGrid.grid_to_pixel_anchor(4, 2).y, mc.tile_grid.rows)
	p1.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(4, 2).x, TileGrid.grid_to_pixel_anchor(4, 2).y, mc.tile_grid.rows)
	var bond_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_BOND, 1)
	_expect(mc.use_belt_slot(0, bond_slot) and mc.active_traps.size() == 1, "Bond slow web places active trap")
	mc.step_tick()
	_expect(p1.slow_curse_active and p1.get_base_speed(false) == 2, "Bond slow web slows enemy bomber to speed 2")

	# 3. Radio / Remote Bomb (GRP_RADIO_BOMB): places FLAG_REMOTE bomb, then detonates on second trigger without spending charge.
	p1.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(13, 11).x, TileGrid.grid_to_pixel_anchor(13, 11).y, mc.tile_grid.rows)
	var rad_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_RADIO_BOMB, 2)
	_expect(mc.use_belt_slot(0, rad_slot) and mc.bombs.size() == 1 and (mc.bombs[0].bomb_flags & GOBomb.FLAG_REMOTE) != 0, "RadioBomb places FLAG_REMOTE bomb")
	_expect(int(mc.get_belt(0).get_slot(rad_slot)["charges"]) == 1, "RadioBomb consumes 1 charge on placement")
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 4).x, TileGrid.grid_to_pixel_anchor(2, 4).y, mc.tile_grid.rows)
	_expect(mc.use_belt_slot(0, rad_slot) and mc.bombs[0].detonation_pending, "Second RadioBomb trigger detonates planted remote bomb")
	_expect(int(mc.get_belt(0).get_slot(rad_slot)["charges"]) == 1, "Remote detonation does not consume an extra charge")
	mc.step_tick()
	_expect(mc.bombs.is_empty(), "Remote bomb explodes on next tick")

	# 4. Mount Repair / Upgrade (AirshipBroken + Spanner, Turtle0 + Can, RailCar + Motor) & Blast Dismount.
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_AIRSHIP_BROKEN)
	_expect(p0.is_mounted_ship and p0.ship.ship_id == AssetEnums.EShipId.SHIP_AIRSHIP_BROKEN, "Picking up AirshipBroken mounts broken airship")
	var span_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_SPANNER, 1)
	_expect(mc.use_belt_slot(0, span_slot) and p0.ship.ship_id == AssetEnums.EShipId.SHIP_AIRSHIP and p0.get_base_speed(false) == 10, "Spanner repairs AirshipBroken into full-speed Airship")
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_TURTLE0)
	_expect(p0.ship.ship_id == AssetEnums.EShipId.SHIP_AIRSHIP, "Picking up Turtle0 while mounted on Airship does not switch ships")
	mc.dismount_ship(0)
	for _dt0 in range(GOBomber.SHIP_RIDE_DISMOUNT_TICKS):
		mc.step_tick()
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_TURTLE0)
	var can_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_CAN, 1)
	_expect(mc.use_belt_slot(0, can_slot) and p0.ship.ship_id == AssetEnums.EShipId.SHIP_TURTLE1 and p0.get_base_speed(false) == 9, "Can upgrades Turtle0 into fast Turtle1")
	mc.dismount_ship(0)
	for _dr0 in range(GOBomber.SHIP_RIDE_DISMOUNT_TICKS):
		mc.step_tick()
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_RAIL_CAR)
	var mot_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_MOTOR, 1)
	_expect(mc.use_belt_slot(0, mot_slot) and p0.get_base_speed(false) == 9 and p0.ship.attr_speed[0] == 9, "Motor upgrades RailCar attr_speed to 9 (sub_59AEA1)")
	p0.invuln_timer = 0
	p0.buff_timers["shield"] = 0
	mc._apply_blast_to_bombers(p0.get_grid_cell().x, p0.get_grid_cell().y)
	_expect(not p0.is_mounted_ship and not p0.is_trapped, "Water blast dismounts ship safely instead of trapping bomber")

	# 5. Spring Jump, Drill, Dart, Auto-Shield, Sensor Mine, MonsterStop, Scanner.
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(4, 5).x, TileGrid.grid_to_pixel_anchor(4, 5).y, mc.tile_grid.rows)
	p0.move_dir = GOBomberBase.DIR_RIGHT
	var spr_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_SPRING, 1)
	_expect(mc.use_belt_slot(0, spr_slot) and p0.jump_duration > 0 and p0.jump_col == 6, "Spring launches bomber 2 tiles right")
	for _j in range(p0.jump_duration + 2):
		mc.step_tick()
	_expect(p0.get_grid_cell() == Vector2i(6, 5), "Bomber lands cleanly at spring target cell (6,5)")

	mc.tile_grid.set_cell(7, 5, MapEnums.ETileType.TILE_BOX, 2, 0, false)
	var drl_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_DRILL, 1)
	_expect(mc.use_belt_slot(0, drl_slot) and not mc.tile_grid.is_box_blocked(7, 5), "Drill destroys box directly ahead")

	mc.bombers[1].clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(8, 5).x, TileGrid.grid_to_pixel_anchor(8, 5).y, mc.tile_grid.rows)
	_expect(mc.try_place_bomb(1), "Enemy placed bomb at (8,5)")
	var dart_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_DART, 1)
	_expect(mc.use_belt_slot(0, dart_slot) and mc.active_darts.size() == 1, "Dart launches GODart projectile")
	for _dt in range(15):
		mc.step_tick()
	_expect(mc.bombs.is_empty(), "Dart hits and detonates bomb along its trajectory")

	# Auto-Shield blocks water blast automatically.
	p0.invuln_timer = 0
	p0.buff_timers["shield"] = 0
	p0.buff_timers["team_shield"] = 0
	mc.give_active_item(0, AssetEnums.EItemCode.ITEM_ITEM_AUTO_SHIELD, 1)
	mc._apply_blast_to_bombers(p0.get_grid_cell().x, p0.get_grid_cell().y)
	_expect(not p0.is_trapped and int(p0.buff_timers.get("shield", 0)) > 0, "AutoShield automatically consumes charge and blocks water blast")

	# MonsterStop & Scanner & FastCast.
	var ms_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_MONSTER_STOP, 1)
	var sc_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_SCANNER, 1)
	var fc_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_ITEM_FAST_CAST, 1)
	_expect(mc.use_belt_slot(0, ms_slot) and mc.monster_stop_ticks > 0, "MonsterStop freezes monsters")
	var p0_cell: Vector2i = p0.get_grid_cell()
	var near_cell := Vector2i(mini(mc.tile_grid.cols - 1, p0_cell.x + 1), p0_cell.y)
	var far_cell := Vector2i(mini(mc.tile_grid.cols - 1, p0_cell.x + 4), p0_cell.y)
	var near_box := GOTileBoxFixed.new()
	near_box.init_box_fixed(mc.ctx, "Tile/Box", near_cell.y, near_cell.x, 0, 0, [], {"hp": 1}, mc.tile_grid)
	mc._assign_hidden_item_to_box(near_box, 999, AssetEnums.EItemCode.ITEM_BOMB, "Item/Bomb")
	mc.fixed_boxes[near_cell] = near_box
	var far_box := GOTileBoxFixed.new()
	far_box.init_box_fixed(mc.ctx, "Tile/Box", far_cell.y, far_cell.x, 0, 0, [], {"hp": 1}, mc.tile_grid)
	mc._assign_hidden_item_to_box(far_box, 1000, AssetEnums.EItemCode.ITEM_FIRE, "Item/Fire")
	mc.fixed_boxes[far_cell] = far_box
	_expect(mc.use_belt_slot(0, sc_slot) and mc.scanner_ticks > 0, "Scanner activates radar reveal")
	mc._step_box_and_tile_objects()
	_expect(near_box.peek_phase == 1 and near_box.peek_alpha_step > 0, "Scanner reveals hidden ITEM_BOMB inside 5x5 box")
	_expect(far_box.peek_phase == 0 and far_box.peek_alpha_step == 0, "Scanner does not reveal box outside 5x5 range")
	_expect(mc.use_belt_slot(0, fc_slot) and int(mc.bomber_stats[0]["fast_cast_ticks"]) > 0, "FastCast activates quick fuse buff")


func _has_active_fx(mc: MatchController, tpl: String) -> bool:
	for fx: GOSimpleShowEffect in mc.active_effects:
		if fx != null and fx.is_valid and fx.template_name == tpl:
			return true
	return false


func test_character_state_animations_and_effects() -> void:
	var ctx := AppContext.new()
	var router := StageRouter.new(ctx)
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_NORMAL
	ctx.selected_character_id = 0
	var mc: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 1, 7777)
	var p0: GOBomber = mc.bombers[0]
	var p1: GOBomber = mc.bombers[1]
	mc.set_slot_remote_controlled(1, true)

	# 1. Match Start animation (STATE_START = 24) + BlueSpark FX, cancelled smoothly when moving.
	_expect(p0.state == GOBomber.STATE_START and p0.action_state_ticks > 0, "Spawn starts bomber in STATE_START (24)")
	_expect(_has_active_fx(mc, "Item/BlueSpark"), "Spawn emits verified Item/BlueSpark FX")
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_RIGHT)
	mc.step_tick()
	ctx.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_RIGHT)
	_expect(p0.state == GOBomber.STATE_WALK_BASE + GOBomberBase.DIR_RIGHT, "Moving cancels STATE_START into STATE_WALK")

	# 2. Idle facing Down triggers STATE_BLINK (0) after 90 idle ticks.
	p0.move_dir = GOBomberBase.DIR_DOWN
	p0.move_input_dir = -1
	mc._update_bomber_visual_state(p0)
	for _i in range(95):
		mc.step_tick()
	_expect(p0.state == GOBomber.STATE_BLINK, "Standing idle facing Down triggers STATE_BLINK (0)")

	# 3. Mount Ship hop + Ride / StopRide + Ship animation sync + Dismount hop + SnowDust/RedSpark + authentic SFX 70/71.
	ctx.drain_sounds()
	mc.mount_ship(0, AssetEnums.EShipId.SHIP_TURTLE0, false)
	_expect(ctx.drain_sounds().has(70), "mount_ship emits authentic Obj_ItemShip00 (70)")
	_expect(p0.is_mounted_ship and p0.ship_ride_counter == GOBomber.SHIP_RIDE_MOUNT_TICKS and p0.get_jump_z_offset() > 0, "Mounting ship triggers 15-tick hop arc")
	_expect(p0.state >= GOBomber.STATE_STOP_RIDE_BASE and p0.state <= GOBomber.STATE_STOP_RIDE_BASE + 3, "Mounting ship holds StopRide pose")
	for _m in range(GOBomber.SHIP_RIDE_MOUNT_TICKS):
		mc.step_tick()
	_expect(p0.state >= GOBomber.STATE_STOP_RIDE_BASE and p0.state <= GOBomber.STATE_STOP_RIDE_BASE + 3, "Idle mounted bomber transitions to STATE_STOP_RIDE")
	p0.move_dir = GOBomberBase.DIR_RIGHT
	p0.move_input_dir = GOBomberBase.DIR_RIGHT
	mc._update_bomber_visual_state(p0)
	_expect(p0.state == GOBomber.STATE_RIDE_BASE + GOBomberBase.DIR_RIGHT, "Moving mounted bomber plays STATE_RIDE")
	_expect(p0.ship.state == GOBomberBase.DIR_RIGHT, "GOShip animation syncs with mounted bomber STATE_RIDE")
	ctx.drain_sounds()
	mc.dismount_ship(0)
	_expect(ctx.drain_sounds().has(71), "dismount_ship emits authentic Obj_ItemShip01 (71)")
	_expect(p0.is_mounted_ship and p0.ship_ride_counter == -GOBomber.SHIP_RIDE_DISMOUNT_TICKS and p0.state >= GOBomber.STATE_STOP_RIDE_BASE and p0.state <= GOBomber.STATE_STOP_RIDE_BASE + 3, "Dismount starts -50 tick transition holding StopRide")
	_expect(_has_active_fx(mc, "Effect/SnowDust") and _has_active_fx(mc, "Item/RedSpark"), "Dismount emits verified SnowDust + RedSpark FX")

	# 4. Spring Jump parabolic arc + STATE_JUMP_BASE + dir.
	p0.finalize_ship_dismount()
	p0.action_state_ticks = 0
	p0.mount_hop_ticks = 0
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(4, 5).x, TileGrid.grid_to_pixel_anchor(4, 5).y, mc.tile_grid.rows)
	p0.move_dir = GOBomberBase.DIR_RIGHT
	var spr_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_SPRING, 1)
	_expect(mc.use_belt_slot(0, spr_slot) and p0.state == GOBomber.STATE_JUMP_BASE + GOBomberBase.DIR_RIGHT, "Spring sets STATE_JUMP_BASE + dir")
	for _s in range(4):
		mc.step_tick()
	_expect(p0.get_jump_z_offset() > 0, "Mid-air spring jump produces positive jump_z_offset")
	for _s2 in range(p0.jump_duration + 2):
		mc.step_tick()
	_expect(p0.get_jump_z_offset() == 0, "Landing resets jump_z_offset to 0")

	# 5. Action states: Drill -> STATE_DRILL_BASE + dir, Dart -> STATE_THROW_BASE + dir.
	mc.tile_grid.set_cell(7, 5, MapEnums.ETileType.TILE_BOX, 2, 0, false)
	p0.move_dir = GOBomberBase.DIR_RIGHT
	var drl_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_DRILL, 1)
	_expect(mc.use_belt_slot(0, drl_slot) and p0.state == GOBomber.STATE_DRILL_BASE + GOBomberBase.DIR_RIGHT, "Drill plays STATE_DRILL_BASE + dir")
	var dart_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_DART, 1)
	_expect(mc.use_belt_slot(0, dart_slot) and p0.state == GOBomber.STATE_THROW_BASE + GOBomberBase.DIR_RIGHT, "Dart plays STATE_THROW_BASE + dir")

	# 6. Traps: Banana Slip on foot -> STATE_SLIDE_BASE, mounted -> STATE_SLIDE_RIDE_BASE, Bond -> STATE_FAINT, Clamp -> STATE_LOCKED_IN + RPG_SkillHitStun.
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 2).x, TileGrid.grid_to_pixel_anchor(2, 2).y, mc.tile_grid.rows)
	p1.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 2).x, TileGrid.grid_to_pixel_anchor(2, 2).y, mc.tile_grid.rows)
	p1.invuln_timer = 0
	p1.move_dir = GOBomberBase.DIR_LEFT
	var ban_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_BANANA00, 2)
	_expect(mc.use_belt_slot(0, ban_slot), "Banana peel placed")
	mc.step_tick()
	_expect(p1.state >= GOBomber.STATE_SLIDE_BASE and p1.state <= GOBomber.STATE_SLIDE_BASE + 3, "Banana slip on foot plays STATE_SLIDE")

	mc.mount_ship(1, AssetEnums.EShipId.SHIP_TURTLE0, false)
	p1.ship_ride_counter = 0
	p1.action_state_ticks = 0
	p1.mount_hop_ticks = 0
	p1.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 2).x, TileGrid.grid_to_pixel_anchor(2, 2).y, mc.tile_grid.rows)
	_expect(mc.use_belt_slot(0, ban_slot), "Second banana peel placed")
	mc.step_tick()
	_expect(p1.state >= GOBomber.STATE_SLIDE_RIDE_BASE and p1.state <= GOBomber.STATE_SLIDE_RIDE_BASE + 3, "Banana slip on mount plays STATE_SLIDE_RIDE")

	mc.dismount_ship(1)
	p1.finalize_ship_dismount()
	p1.action_state_ticks = 0
	p1.invuln_timer = 0
	p1.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 2).x, TileGrid.grid_to_pixel_anchor(2, 2).y, mc.tile_grid.rows)
	var bnd_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_BOND, 1)
	_expect(mc.use_belt_slot(0, bnd_slot), "Bond trap placed")
	mc.step_tick()
	_expect(p1.state == GOBomber.STATE_FAINT and _has_active_fx(mc, "Item/BlackDevilEffect"), "Bond slow web plays STATE_FAINT + BlackDevilEffect")

	p1.action_state_ticks = 0
	p1.invuln_timer = 0
	var clp_slot: int = mc.give_active_item(0, AssetEnums.EItemCode.ITEM_TRAP, 1)
	_expect(mc.use_belt_slot(0, clp_slot), "Clamp trap placed")
	# Move owner off the trap cell so enemy overlap check does not immediately pop the newly trapped bubble.
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 4).x, TileGrid.grid_to_pixel_anchor(2, 4).y, mc.tile_grid.rows)
	mc.step_tick()
	_expect(p1.is_trapped and p1.state == GOBomber.STATE_LOCKED_IN and _has_active_fx(mc, "Game/RPG_SkillHitStun"), "Clamp trap locks bomber into STATE_LOCKED_IN + RPG_SkillHitStun")

	# 7. Match end animations: Win -> STATE_HURRAH (3), Lose (alive) -> STATE_FAINT (2).
	mc._finalize_match(GameplayEnums.EGameResult.RESULT_WIN, "test_win")
	_expect(p0.state == GOBomber.STATE_HURRAH, "Winning bomber celebrates with STATE_HURRAH (3)")
	mc.game_stage.round_state = StageEnums.EGameRoundState.ROUND_PLAYING
	mc.game_stage.game_result = -1
	mc._finalize_match(GameplayEnums.EGameResult.RESULT_LOSE, "test_lose")
	_expect(p0.state == GOBomber.STATE_FAINT, "Losing alive bomber drops into STATE_FAINT (2)")


func test_field_items_devils_and_glove_throw() -> void:
	var ctx := AppContext.new()
	var router := StageRouter.new(ctx)
	ctx.selected_game_mode = GameplayEnums.EGameMode.MODE_NORMAL
	ctx.selected_character_id = 0
	var mc: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 1, 8888)
	var p0: GOBomber = mc.bombers[0]
	var p1: GOBomber = mc.bombers[1]
	mc.set_slot_remote_controlled(1, true)

	# 1. Item name resolution distinguishes BlackDevil, RedDevil, GreenDevil, Punch, Skate, Hollow, Skeleton1.
	_expect(MatchController._item_name_to_code("Item/BlackDevil") == AssetEnums.EItemCode.ITEM_BLACK_DEVIL, "BlackDevil resolves to ITEM_BLACK_DEVIL")
	_expect(MatchController._item_name_to_code("Item/RedDevil") == AssetEnums.EItemCode.ITEM_RED_DEVIL, "RedDevil resolves to ITEM_RED_DEVIL")
	_expect(MatchController._item_name_to_code("Item/GreenDevil") == AssetEnums.EItemCode.ITEM_GREEN_DEVIL, "GreenDevil resolves to ITEM_GREEN_DEVIL")
	_expect(MatchController._item_name_to_code("Item/Punch") == AssetEnums.EItemCode.ITEM_PUNCH, "Punch resolves to ITEM_PUNCH")
	_expect(MatchController._item_name_to_code("Item/Hollow") == AssetEnums.EItemCode.ITEM_HOLLOW, "Hollow resolves to ITEM_HOLLOW")
	_expect(MatchController._item_name_to_code("Item/ItemHollow") == AssetEnums.EItemCode.ITEM_HOLLOW, "ItemHollow resolves to ITEM_HOLLOW")
	_expect(MatchController._item_name_to_code("Item/HollowBomb") == AssetEnums.EItemCode.ITEM_HOLLOW_BOMB, "HollowBomb resolves to ITEM_HOLLOW_BOMB")
	_expect(MatchController._item_name_to_code("Item/SuperHedgehog") == AssetEnums.EItemCode.ITEM_SUPER_HEDGEHOG, "SuperHedgehog resolves to ITEM_SUPER_HEDGEHOG")
	_expect(MatchController._item_name_to_code("Item/ItemSuperMan") == AssetEnums.EItemCode.ITEM_SUPER_MAN, "ItemSuperMan resolves to ITEM_SUPER_MAN")
	_expect(MatchController._item_name_to_code("Item/ItemSuperStar") == AssetEnums.EItemCode.ITEM_SUPER_STAR, "ItemSuperStar resolves to ITEM_SUPER_STAR")
	_expect(MatchController._item_name_to_code("Item/CloneBomber") == AssetEnums.EItemCode.ITEM_CLONE_BOMBER, "CloneBomber resolves to ITEM_CLONE_BOMBER")

	# 2. Bao tay (ITEM_PUNCH): Space on own bomb launches parabolic throw arc over tiles + Throw anim (sub_5B1D7B / sub_59187C).
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 4).x, TileGrid.grid_to_pixel_anchor(2, 4).y, mc.tile_grid.rows)
	p0.move_dir = GOBomberBase.DIR_RIGHT
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_PUNCH)
	_expect(bool(mc.bomber_stats[0]["can_punch"]), "ITEM_PUNCH enables can_punch")
	_expect(mc.try_place_bomb(0) and mc.bombs.size() == 1, "Bomber places bomb before throwing")
	var start_col: int = mc.bombs[0].grid_col
	var pre_fuse: int = mc.bomb_fuses[0]
	p0.trigger_bomb_or_action()
	mc._process_bomber_events(0)
	_expect(mc.bombs[0].slide_state == GOBomb.SLIDE_THROW_NORMAL, "Second Space on own bomb with Punch starts parabolic throw")
	_expect(p0.state == GOBomber.STATE_THROW_BASE + GOBomberBase.DIR_RIGHT, "Punch throw plays STATE_THROW_BASE + dir")
	_expect(mc.bomb_fuses[0] > pre_fuse, "Punch throw extends bomb fuse by C calc_throw_target extra_ms")
	_expect(not _has_active_fx(mc, "Effect/SnowDust"), "Punch throw does not spawn fabricated Effect/SnowDust")
	for _t in range(40):
		mc.step_tick()
	_expect(not mc.bombs.is_empty() and mc.bombs[0].slide_state == GOBomb.SLIDE_LANDED and mc.bombs[0].grid_col != start_col, "Thrown bomb flies across tiles and lands cleanly at computed destination")

	# 2b. Real field_items pickup of Item/Punch: C sub_5B1D7B ONLY throws a bomb under the bomber's OWN cell;
	#     pressing Space while standing adjacent to another bomb places a new bomb under foot instead, then second Space throws the under-foot bomb.
	mc.bombs.clear()
	mc.bomb_fuses.clear()
	mc.bomber_stats[0]["can_punch"] = false
	mc.bomber_stats[0]["max_bombs"] = 3
	mc.field_items.clear()
	mc.field_item_objs.clear()
	var punch_obj: GOItem = mc._create_field_item_obj(1, 4, AssetEnums.EItemCode.ITEM_PUNCH, "Item/Punch")
	mc.field_items.append({"col": 1, "row": 4, "item_code": AssetEnums.EItemCode.ITEM_PUNCH, "name": "Item/Punch", "obj": punch_obj})
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(1, 4).x, TileGrid.grid_to_pixel_anchor(1, 4).y, mc.tile_grid.rows)
	mc._check_item_pickup_for_bomber(0)
	_expect(bool(mc.bomber_stats[0]["can_punch"]), "Picking up Item/Punch from field_items enables can_punch")
	var adj_bomb := GOBomb.new()
	adj_bomb.set_stage(mc.game_stage)
	adj_bomb.spawn_init({"owner_slot": 1, "power": 1, "col": 2, "row": 4}, mc.tile_grid, ctx.bomb_deco_man)
	mc.bombs.append(adj_bomb)
	mc.bomb_fuses.append(90)
	p0.move_dir = GOBomberBase.DIR_RIGHT
	p0.move_input_dir = GOBomberBase.DIR_RIGHT
	p0.trigger_bomb_or_action()
	mc._process_bomber_events(0)
	_expect(mc.bombs.size() == 2 and adj_bomb.slide_state == GOBomb.SLIDE_IDLE, "Pressing Space while adjacent to a bomb places a new bomb under foot (C sub_5B1D7B never throws adjacent bombs)")
	p0.trigger_bomb_or_action()
	mc._process_bomber_events(0)
	_expect(mc.bombs.size() == 2 and mc.bombs[1].slide_state == GOBomb.SLIDE_THROW_NORMAL, "Second Space on the newly placed under-foot bomb throws it cleanly")

	# 3. Per-character caps (Bazzi C00: speed 5..7, bombs 1..10, power 1..7) & Mặt quỷ đỏ (ITEM_RED_DEVIL): sets speed to character's OWN max speed_cap (7, NOT 10!) + can_kick + red_devil aura.
	_expect(p0.speed_cap == 7 and int(mc.bomber_stats[0]["max_bombs_cap"]) == 10 and int(mc.bomber_stats[0]["max_power_cap"]) == 7, "Bazzi (C00) loads authentic bomber_attr.json caps (speed 7, bombs 10, power 7)")
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_RED_DEVIL)
	_expect(bool(mc.bomber_stats[0]["can_kick"]) and p0.base_speed == p0.speed_cap and p0.base_speed == 7 and int(p0.buff_timers["red_devil"]) > 0, "RedDevil grants character-cap max speed (7), kick, and red aura")
	_expect(_has_active_fx(mc, "Item/RedSpark"), "RedDevil emits Item/RedSpark")

	# 4. Mặt quỷ xanh (ITEM_GREEN_DEVIL): scatters collected upgrade items onto free surrounding tiles and reduces each corresponding stat 1-to-1, with NO reverse curse.
	mc.field_items.clear()
	mc.field_item_objs.clear()
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_BOMB)
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_BOMB)
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_FIRE)
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_PUNCH)
	var pre_bombs: int = int(mc.bomber_stats[0]["max_bombs"])
	var pre_power: int = int(mc.bomber_stats[0]["bomb_power"])
	var pre_speed: int = p0.base_speed
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_GREEN_DEVIL)
	_expect(not p0.is_reverse_control_curse(), "GreenDevil does NOT apply reverse control curse")
	_expect(mc.field_items.size() >= 5, "GreenDevil scatters collected upgrade items onto surrounding tiles")
	_expect(int(mc.bomber_stats[0]["max_bombs"]) < pre_bombs and int(mc.bomber_stats[0]["bomb_power"]) < pre_power and p0.base_speed < pre_speed, "GreenDevil reduces bombs, power, and speed 1-to-1 for scattered items")
	_expect(not bool(mc.bomber_stats[0]["can_kick"]) and not bool(mc.bomber_stats[0]["can_punch"]), "GreenDevil removes Shoe kick and Punch glove once scattered")
	_expect((mc.field_items[0]["obj"] as GOItem).state == -1, "Scattered items launch in GOItem parabolic flight arc (state == -1)")
	for _arc in range(18):
		mc.step_tick()
	_expect((mc.field_items[0]["obj"] as GOItem).state >= 0, "Scattered items land on ground tiles after 15-tick arc")

	# 5. Mặt quỷ tím (ITEM_BLACK_DEVIL): reverses controls ONLY on picker + BlackDevilEffect, NO contact contagion.
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_BLACK_DEVIL)
	_expect(p0.is_reverse_control_curse() and p0.black_devil_ticks > 0 and _has_active_fx(mc, "Item/BlackDevilEffect"), "BlackDevil activates reverse_curse + black_devil_ticks + BlackDevilEffect")
	var x_before: int = p0.pos_x
	p0.move_in_direction(GOBomberBase.DIR_RIGHT, 6)
	_expect(p0.pos_x < x_before, "BlackDevil reverse curse moves LEFT when pressing RIGHT")
	# Touching p1 must NOT spread BlackDevil curse.
	p1.clamp_pos_and_set_bound(p0.pos_x, p0.pos_y, mc.tile_grid.rows)
	mc.step_tick()
	_expect(p1.black_devil_ticks == 0 and not p1.is_reverse_control_curse(), "BlackDevil does NOT spread on contact to other bombers")

	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_LIQUID_MEDICINE)
	_expect(not p0.has_any_curse(), "LiquidMedicine clears BlackDevil reverse curse")

	# 6. Hollow (ghost cloak), MoonWalk (backwards facing), Skeleton1 (no_bomb + min power), ItemSnow (snow flame), SuperMan (character caps).
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_SKELETON1)
	_expect(not mc.try_place_bomb(0), "Skeleton1 no_bomb_curse blocks placing bombs")
	p0.clear_all_curses()
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_HOLLOW)
	_expect(p0.ghost_flag and int(p0.buff_timers["ghost_cloak"]) > 0, "ITEM_HOLLOW enables ghost cloak")
	_expect(p0.state != GOBomber.STATE_GHOST_APPEAR, "ITEM_HOLLOW does not switch to STATE_GHOST_APPEAR (sub_597134)")
	p0.action_state_ticks = 0
	p0.move_dir = GOBomberBase.DIR_RIGHT
	p0.move_input_dir = GOBomberBase.DIR_RIGHT
	mc._update_bomber_visual_state(p0)
	_expect(p0.state == GOBomber.STATE_WALK_BASE + GOBomberBase.DIR_RIGHT, "Active ghost_flag moving keeps normal WALK state (alpha 128 only)")
	p0.move_input_dir = -1
	mc._update_bomber_visual_state(p0)
	_expect(p0.state == GOBomber.STATE_STOP_BASE + GOBomberBase.DIR_RIGHT, "Active ghost_flag idle keeps normal STOP state (alpha 128 only)")
	p0.buff_timers["ghost_cloak"] = 1
	mc.step_tick()
	_expect(not p0.ghost_flag and p0.state != GOBomber.STATE_GHOST_DISAPPEAR, "ghost_cloak expiry clears ghost_flag without STATE_GHOST_DISAPPEAR (sub_597134)")
	p0.action_state_ticks = 0
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_MOON_WALK)
	p0.action_state_ticks = 0
	p0.move_dir = GOBomberBase.DIR_RIGHT
	p0.move_input_dir = GOBomberBase.DIR_RIGHT
	mc._update_bomber_visual_state(p0)
	_expect(p0.state == GOBomber.STATE_WALK_BASE + GOBomberBase.DIR_LEFT, "ITEM_MOON_WALK flips character facing backwards")
	mc.bombs.clear()
	mc.bomb_fuses.clear()
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_ITEM_SNOW)
	p0.clear_all_curses()
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(6, 6).x, TileGrid.grid_to_pixel_anchor(6, 6).y, mc.tile_grid.rows)
	_expect(mc.try_place_bomb(0) and mc.bombs[mc.bombs.size() - 1].snow_flag == 1, "ITEM_ITEM_SNOW imbues placed bombs with snow_flag")
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_BLACK_DEVIL)
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_SUPER_MAN)
	_expect(not p0.has_any_curse(), "ITEM_SUPER_MAN clears active curses")
	_expect(int(mc.bomber_stats[0]["max_bombs"]) == int(mc.bomber_stats[0]["max_bombs_cap"]) and int(mc.bomber_stats[0]["bomb_power"]) == int(mc.bomber_stats[0]["max_power_cap"]) and p0.base_speed == p0.speed_cap and int(p0.buff_timers["superman"]) > 0, "ITEM_SUPER_MAN maxes stats to character caps and enables superman aura")

	# 7. SuperStar (PowerUp state 0 -> PowerDown state 1 on expiry) & CloneBomber (autonomous decoy + blast pop).
	mc.active_effects.clear()
	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_SUPER_STAR)
	_expect(int(p0.buff_timers["superstar"]) == 144, "ITEM_SUPER_STAR activates authentic 144-tick superstar timer (sub_5971BE)")
	var has_powerup_fx: bool = false
	for fx_u: GOSimpleShowEffect in mc.active_effects:
		if fx_u.effect_name == "Item/SuperStarEffect" and fx_u.state == 0:
			has_powerup_fx = true
	_expect(has_powerup_fx, "ITEM_SUPER_STAR spawns Item/SuperStarEffect in state 0 (PowerUp)")
	mc.active_effects.clear()
	p0.buff_timers["superstar"] = 1
	mc.step_tick()
	var has_powerdown_fx: bool = false
	for fx_d: GOSimpleShowEffect in mc.active_effects:
		if fx_d.effect_name == "Item/SuperStarEffect" and fx_d.state == 1:
			has_powerdown_fx = true
	_expect(has_powerdown_fx, "ITEM_SUPER_STAR expiry spawns Item/SuperStarEffect in state 1 (PowerDown)")

	mc._apply_item_effect(0, AssetEnums.EItemCode.ITEM_CLONE_BOMBER)
	_expect(mc.clone_bombers.size() == 1 and int(p0.buff_timers["clone_bomber"]) > 0, "ITEM_CLONE_BOMBER spawns GOCloneBomber decoy and buff timer")
	var clone0: GOCloneBomber = mc.clone_bombers[0]
	var clone_start := Vector2i(clone0.pos_x, clone0.pos_y)
	for _ct in range(5):
		mc.step_tick()
	_expect(clone0.is_valid and (clone0.pos_x != clone_start.x or clone0.pos_y != clone_start.y), "GOCloneBomber decoy moves autonomously")
	var ccell: Vector2i = clone0.get_grid_cell()
	mc._apply_blast_to_bombers(ccell.x, ccell.y)
	_expect(not clone0.is_valid, "Water blast pops GOCloneBomber decoy")


func test_1p_vs_2p_keymaps_and_match_flow() -> void:
	# 1. 1P Mode: both Arrows and WASD control P1; slot 1 is AI.
	var ctx1 := AppContext.new()
	var router1 := StageRouter.new(ctx1)
	ctx1.set_local_player_count(1)
	var mc1: MatchController = router1.start_match_from_context(_sample_map(), _sample_id_map(), 1, 5001)
	_expect(not mc1.is_two_player_match(), "1P mode reports is_two_player_match() == false")
	_expect(mc1.bombers.size() == 2 and bool(mc1.bomber_stats[1]["is_ai"]), "1P mode spawns AI bot in slot 1")
	var p1_solo: GOBomber = mc1.bombers[0]
	p1_solo.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 2).x, TileGrid.grid_to_pixel_anchor(2, 2).y, mc1.tile_grid.rows)
	var x0: int = p1_solo.pos_x
	ctx1.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_RIGHT)
	mc1.step_tick()
	ctx1.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_RIGHT)
	_expect(p1_solo.pos_x > x0, "1P mode accepts Arrow RIGHT to move P1")
	var x1: int = p1_solo.pos_x
	ctx1.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_D)
	mc1.step_tick()
	ctx1.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_D)
	_expect(p1_solo.pos_x > x1, "1P mode also accepts WASD (D) to move P1")

	# 2. 2P Mode: P1 & P2 human slots, 0 default bots, independent characters & names, strict keyboard split.
	var ctx2 := AppContext.new()
	var router2 := StageRouter.new(ctx2)
	ctx2.set_player_name("Minh")
	ctx2.set_player2_name("Lan")
	ctx2.selected_character_id = GameplayEnums.ECharacterId.CHAR_C00
	ctx2.selected_character_id_p2 = GameplayEnums.ECharacterId.CHAR_C02
	ctx2.set_local_player_count(2)
	var mc2: MatchController = router2.start_match_from_context(_sample_map(), _sample_id_map(), 1, 5002)
	_expect(mc2.is_two_player_match(), "2P mode reports is_two_player_match() == true")
	_expect(mc2.bombers.size() == 2 and mc2.ai_players.is_empty(), "2P mode defaults to clean P1 vs P2 with 0 bots")
	_expect(not bool(mc2.bomber_stats[1]["is_ai"]), "2P slot 1 is human (is_ai == false)")
	_expect(mc2.bombers[1].char_id == GameplayEnums.ECharacterId.CHAR_C02, "2P slot 1 uses selected_character_id_p2")
	_expect(mc2.get_slot_display_name(1) == "Lan", "2P slot 1 displays player2_name")

	var p1: GOBomber = mc2.bombers[0]
	var p2: GOBomber = mc2.bombers[1]
	p1.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 2).x, TileGrid.grid_to_pixel_anchor(2, 2).y, mc2.tile_grid.rows)
	p2.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(8, 8).x, TileGrid.grid_to_pixel_anchor(8, 8).y, mc2.tile_grid.rows)

	# Arrow RIGHT moves ONLY P2 (NOT P1).
	var p1_x_before: int = p1.pos_x
	var p2_x_before: int = p2.pos_x
	ctx2.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_RIGHT)
	mc2.step_tick()
	ctx2.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_RIGHT)
	_expect(p1.pos_x == p1_x_before and p2.pos_x > p2_x_before, "2P Arrow RIGHT moves ONLY P2, never P1")

	# D moves ONLY P1 (NOT P2).
	p1_x_before = p1.pos_x
	p2_x_before = p2.pos_x
	ctx2.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_D)
	mc2.step_tick()
	ctx2.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_D)
	_expect(p1.pos_x > p1_x_before and p2.pos_x == p2_x_before, "2P key D moves ONLY P1, never P2")

	# P2 Enter drops bomb owned by slot 1; P1 Space drops bomb owned by slot 0.
	ctx2.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_RETURN)
	mc2.step_tick()
	ctx2.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_RETURN)
	_expect(mc2.bombs.size() == 1 and mc2.bombs[0].owner_slot == 1, "2P Enter places bomb exclusively for P2 (slot 1)")

	ctx2.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_SPACE)
	mc2.step_tick()
	ctx2.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_SPACE)
	_expect(mc2.bombs.size() == 2 and mc2.bombs[1].owner_slot == 0, "2P Space places bomb exclusively for P1 (slot 0)")

	# Belt key separation: VK_7 uses P2 belt slot 0, VK_1 uses P1 belt slot 0.
	mc2.give_active_item(0, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG, 1)
	mc2.give_active_item(1, AssetEnums.EItemCode.ITEM_ITEM_WILD_GINSENG, 1)
	ctx2.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_7)
	mc2.step_tick()
	ctx2.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_7)
	_expect(int(mc2.bomber_stats[1]["ginseng_ticks"]) > 0 and int(mc2.bomber_stats[0]["ginseng_ticks"]) == 0, "2P key 7 triggers P2 belt slot 0 without affecting P1")

	# P2 needle escape via VK_SLASH.
	mc2.give_active_item(1, AssetEnums.EItemCode.ITEM_NIDDLE, 1)
	mc2._trap_bomber_in_bubble(1)
	_expect(p2.is_trapped, "P2 trapped before VK_SLASH escape test")
	ctx2.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, MatchController.VK_SLASH)
	mc2.step_tick()
	ctx2.input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, MatchController.VK_SLASH)
	_expect(not p2.is_trapped, "2P Slash key uses P2 needle to escape bubble")

	# 3. 2P PvP Versus Winner Resolution: eliminating P1 crowns P2 (winner_slot == 1) & plays HURRAH on P2.
	mc2._kill_bomber(0)
	mc2._check_match_result()
	_expect(mc2.game_stage.round_state == StageEnums.EGameRoundState.ROUND_RESULT, "2P PvP ends once P1 is eliminated")
	_expect(mc2.match_winner_slot == 1 and "P2" in mc2.match_winner_label, "2P PvP records P2 as match winner")
	_expect(p2.state == GOBomber.STATE_HURRAH, "Winning P2 celebrates with STATE_HURRAH")

	# 4. 2P PvE Boss Co-op: P1 dying does NOT fail match while P2 is still alive.
	var ctx_pve := AppContext.new()
	var router_pve := StageRouter.new(ctx_pve)
	ctx_pve.selected_game_mode = GameplayEnums.EGameMode.MODE_MONSTER
	ctx_pve.set_local_player_count(2)
	var mc_pve: MatchController = router_pve.start_match_from_context(_sample_map(), _sample_id_map(), 1, 5003)
	_expect(mc_pve.monster_component.enabled and mc_pve.is_two_player_match(), "2P PvE Boss match initializes with both human players")
	mc_pve._kill_bomber(0)
	mc_pve._check_match_result()
	_expect(mc_pve.game_stage.round_state != StageEnums.EGameRoundState.ROUND_RESULT, "2P PvE continues when P1 dies while P2 is still alive")
	mc_pve._kill_bomber(1)
	mc_pve._check_match_result()
	_expect(mc_pve.game_stage.round_state == StageEnums.EGameRoundState.ROUND_RESULT and mc_pve.game_stage.game_result == GameplayEnums.EGameResult.RESULT_LOSE, "2P PvE fails only once BOTH P1 and P2 are dead")


func test_mock_accounts_json_offline_flows() -> void:
	var ctx := AppContext.new()
	var router := StageRouter.new(ctx)
	var json_path: String = "res://data/mock_accounts.json"
	var raw_dict: Dictionary = {}
	if FileAccess.file_exists(json_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(json_path))
		if parsed is Dictionary:
			raw_dict = parsed as Dictionary
	_expect(not raw_dict.is_empty(), "mock_accounts.json loads cleanly as Dictionary")
	var loaded_count: int = ctx.load_mock_accounts_dict(raw_dict)
	_expect(loaded_count == 10, "mock_accounts.json contains 10 virtual accounts")
	_expect(ctx.ladder_man.get_leaderboard().size() == 10, "All 10 virtual accounts are seeded onto Ladder leaderboard")

	# 1. Wrong password rejected
	var bad_pw: Dictionary = ctx.login_mock_account("test01", "wrongpw")
	_expect(not bool(bad_pw.get("ok", true)) and str(bad_pw.get("code", "")) == "wrong_password", "Wrong password rejected with code=wrong_password")

	# 2. Banned account rejected (test10)
	var banned_res: Dictionary = ctx.login_mock_account("test10", "123456")
	_expect(not bool(banned_res.get("ok", true)) and str(banned_res.get("code", "")) == "banned", "Banned account test10 blocked from login")

	# 3. Full VIP login (test01 BazziPro)
	var ok1: Dictionary = ctx.login_mock_account("test01", "123456")
	_expect(bool(ok1.get("ok", false)), "test01 BazziPro login succeeds")
	_expect(ctx.player_name == "BazziPro" and ctx.user_dynamic_info.level == 45, "test01 loads nickname BazziPro and Lv.45")
	_expect(ctx.selected_character_id == GameplayEnums.ECharacterId.CHAR_C06, "test01 selects Bazzi (CHAR_C06)")
	_expect(ctx.item_inventory.lucci_balance == 99999 and ctx.item_inventory.cash_balance == 5000, "test01 loads 99999 Lucci and 5000 Cash")
	_expect(ctx.couple_mgr.is_coupled() and ctx.couple_mgr.partner_name == "DizniLove", "test01 loads Couple partner DizniLove")
	_expect(ctx.active_guild_name == "BoomVN Legends" and ctx.active_friends.size() == 5, "test01 loads Guild & 5 friends")
	_expect(not ctx.item_inventory.get_items_in_bag(ItemBagMapper.BAG_PET).is_empty(), "test01 owns Rescue Puppy Pet in Pet bag")
	_expect(ctx.user_pet_man.active_pet_id == 1 and int(ctx.user_pet_man.get_active_pet_record().get("is_limitless_unsealed", 0)) == 1, "test01 hydrates UserPetMan active pet #1")
	_expect(not ctx.user_inventory_man.item_records.is_empty(), "test01 syncs UserInventoryMan item_records")

	# Modify test01 Lucci, switch to test03 (NewbieDao), then switch back and verify snapshot persistence
	ctx.item_inventory.lucci_balance -= 1000
	var ok3: Dictionary = ctx.login_mock_account("test03", "123456")
	_expect(bool(ok3.get("ok", false)) and ctx.player_name == "NewbieDao", "Switching to test03 NewbieDao succeeds")
	_expect(ctx.user_dynamic_info.level == 1 and ctx.item_inventory.lucci_balance == 500 and ctx.item_inventory.items.is_empty(), "test03 starts at Lv.1, 500 Lucci, empty inventory")
	_expect(not ctx.couple_mgr.is_coupled() and ctx.active_guild_name.is_empty(), "test03 has no couple and no guild")
	ctx.login_mock_account("test01", "123456")
	_expect(ctx.item_inventory.lucci_balance == 98999, "Switching back to test01 preserves modified Lucci balance (98999)")

	# 4. Edge-case inventory account (test09 MaridFun: expired + locked items)
	var ok9: Dictionary = ctx.login_mock_account("test09", "123456")
	_expect(bool(ok9.get("ok", false)) and ctx.player_name == "MaridFun", "test09 MaridFun login succeeds")
	var expired_item: UserItem = null
	var locked_item: UserItem = null
	for ui: UserItem in ctx.item_inventory.items:
		if ui.is_expired():
			expired_item = ui
		if ui.locked:
			locked_item = ui
	_expect(expired_item != null and not ctx.item_inventory.equip_by_sn(expired_item.item_sn), "test09 expired item cannot be equipped")
	_expect(locked_item != null and not ctx.item_inventory.remove_item_by_sn(locked_item.item_sn, 1), "test09 locked item cannot be removed")

	# 5. PvE Boss account (test05 BossHunter) + 2P P2 account (test02 DizniLove) + starter belt granted on match start
	ctx.login_mock_account("test05", "123456")
	_expect(ctx.selected_game_mode == GameplayEnums.EGameMode.MODE_MONSTER and ctx.ai_battle_tier == 5, "test05 configures MODE_MONSTER and AI tier 5")
	_expect(ctx.item_inventory.max_bag_slots == 48, "test05 derives 48 bag slots from slots.inventory_slot_pages=6")
	_expect(ctx.quest_log.quests.size() == 2, "test05 loads 2 quests from quests.records")
	ctx.set_local_player_count(2)
	_expect(ctx.select_mock_p2_account("test02"), "Selecting test02 DizniLove as P2 succeeds")
	_expect(ctx.player2_name == "DizniLove" and ctx.selected_character_id_p2 == GameplayEnums.ECharacterId.CHAR_C01, "P2 uses DizniLove and CHAR_C01")
	var mc: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 1, 6001)
	_expect(mc.item_belts[0].count_charges_in_groups([ActiveItemMan.GRP_NEEDLE]) == 5, "Match grants test05 starter belt needles (5) to P1")
	_expect(mc.item_belts[0].count_charges_in_groups([ActiveItemMan.GRP_RADIO_BOMB]) == 4, "Match grants test05 starter belt radio bombs (4) to P1")
	_expect(mc.item_belts[1].count_charges_in_groups([ActiveItemMan.GRP_SHIELD]) == 2, "Match grants test02 P2 starter belt shields (2) to P2")

	# 6. Verify MockAccountStore also loads pure account_schema.json["example_account_json"] directly
	_expect(int(ctx.mock_accounts.session.get("world_id", 0)) == 1, "mock_accounts stores top-level session.world_id=1")
	var pure_store := MockAccountStore.new()
	var pure_loaded: int = pure_store.load_from_dict({
		"session": {"world_id": 2, "login_auth_result": 1},
		"users": [{
			"user_sn": 200001,
			"user_id": "schema_only",
			"level": 25,
			"lucci": 150000,
			"selected_character_id": 0,
			"slots": {"inventory_slot_pages": 6, "extra_slot_rows": 1},
			"inventory": [{"item_id": 1001, "slot_index": 255, "item_count": 3, "expire_ole_date": 73050.0, "remain_duration": -1, "item_state": 0}],
			"pets": [{"pet_id": 1, "pet_name": "BazziPet", "pet_stage": 1, "is_limitless_unsealed": 0, "satiety_days": 10}],
			"quests": {"records": [{"quest_id": 1001, "log_1_to_6": [1, 0, 0, 0, 0, 0], "quest_type": 1, "quest_state": 2}]},
		}],
	})
	var pure_ctx := AppContext.new()
	_expect(pure_loaded == 1 and pure_store.apply_account_to_context(pure_ctx, pure_store.find_account("schema_only"), false), "Pure account_schema.json users[] loads cleanly")
	_expect(pure_ctx.item_inventory.lucci_balance == 150000 and pure_ctx.item_inventory.max_bag_slots == 52, "Pure schema_only applies lucci=150000 and slots=8*6+4*1=52")
	_expect(not pure_ctx.item_inventory.get_items_in_bag(ItemBagMapper.BAG_PET).is_empty() and pure_ctx.quest_log.quests.has(1001), "Pure schema_only hydrates pets[] and quests.records[]")
	_expect(pure_ctx.user_pet_man.owned_pets.has(1) and pure_ctx.user_quest_man.completed_quest_ids.has(1001), "Pure schema_only syncs UserPetMan and UserQuestMan")

	# 7. Verify offline disk persistence roundtrip via user:// temp file
	var tmp_save_path: String = "user://_e2e_test_accounts_save.json"
	if FileAccess.file_exists(tmp_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_save_path))
	var persist_base: Dictionary = {
		"schema_version": 2,
		"users": [{
			"user_sn": 300001,
			"user_id": "persist_u1",
			"password": "pw",
			"nickname": "PersistOne",
			"level": 5,
			"lucci": 2000,
			"cash": 100,
			"selected_character_id": GameplayEnums.ECharacterId.CHAR_C06,
			"slots": {"inventory_slot_pages": 5, "extra_slot_rows": 0},
			"inventory": [],
			"pets": [{"pet_id": 1, "pet_name": "PersistPet", "pet_stage": 1, "is_limitless_unsealed": 0, "satiety_days": 5}],
			"quests": {"records": [], "hud_quest_tracker_map_1": [], "hud_quest_tracker_map_2": []},
		}],
	}
	var persist_ctx1 := AppContext.new()
	_expect(persist_ctx1.load_mock_accounts_with_persistence(persist_base, tmp_save_path, true) == 1, "Persistence loads base user")
	_expect(bool(persist_ctx1.login_mock_account("persist_u1", "pw").get("ok", false)), "Persistence login succeeds")
	persist_ctx1.item_inventory.lucci_balance = 7777
	persist_ctx1.user_pet_man.feed_pet(1, 3)
	persist_ctx1.sync_active_account_snapshot()

	var persist_ctx2 := AppContext.new()
	persist_ctx2.load_mock_accounts_with_persistence(persist_base, tmp_save_path, true)
	persist_ctx2.login_mock_account("persist_u1", "pw")
	_expect(persist_ctx2.item_inventory.lucci_balance == 7777 and int(persist_ctx2.user_pet_man.get_active_pet_record().get("satiety_days", 0)) == 8, "Persistence roundtrip restores Lucci and pet satiety from disk")
	if FileAccess.file_exists(tmp_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_save_path))


func test_cosmetics_frames_groups_shared_and_bomb_deco() -> void:
	# 1. Character body groups match CharTEObjectTable AvatarDeco prefixes
	_expect(CosmeticRegistry.get_char_body_group(GameplayEnums.ECharacterId.CHAR_C02) == CosmeticRegistry.GROUP_A02, "Uni (C02) belongs to AvatarDeco group A02")
	_expect(CosmeticRegistry.get_char_body_group(GameplayEnums.ECharacterId.CHAR_C06) == CosmeticRegistry.GROUP_A06, "Bazzi (C06) belongs to AvatarDeco group A06")
	_expect(CosmeticRegistry.get_char_body_group(GameplayEnums.ECharacterId.CHAR_C10) == CosmeticRegistry.GROUP_A10, "Luxury Marid (C10) belongs to AvatarDeco group A10")

	var ctx := AppContext.new()
	var router := StageRouter.new(ctx)
	ctx.selected_character_id = GameplayEnums.ECharacterId.CHAR_C02 # Uni (A02)

	# 2. Equip group-matched gear (A02), reject mismatched group (A10), and allow shared cosmetics
	var hat_a02: UserItem = ctx.item_inventory.add_user_item(2001, "Mũ Thuyền Trưởng (A02)", 1, 1, CosmeticRegistry.SLOT_HEAD)
	var cloth_a02: UserItem = ctx.item_inventory.add_user_item(2101, "Áo Choàng Hải Tặc (A02)", 1, 1, CosmeticRegistry.SLOT_CLOTH)
	var armor_a10: UserItem = ctx.item_inventory.add_user_item(2103, "Áo Giáp Săn Boss (A10)", 1, 1, CosmeticRegistry.SLOT_CLOTH)
	var wings: UserItem = ctx.item_inventory.add_user_item(2002, "Cánh Thiên Thần", 1, 1, CosmeticRegistry.SLOT_ACCESSORY)
	var aura: UserItem = ctx.item_inventory.add_user_item(5001, "Hào Quang Ngôi Sao", 1, 1, CosmeticRegistry.SLOT_EFFECT)
	var frame: UserItem = ctx.item_inventory.add_user_item(6001, "Khung Hoàng Kim VIP", 4, 1, CosmeticRegistry.SLOT_FRAME)
	var flag: UserItem = ctx.item_inventory.add_user_item(6102, "Cờ Chiến Thần", 4, 1, CosmeticRegistry.SLOT_FLAG)
	var bomb_skin: UserItem = ctx.item_inventory.add_user_item(7004, "Bóng Nước Rồng Lửa", 4, 1, CosmeticRegistry.SLOT_BOMB)

	_expect(bool(ctx.item_inventory.equip_by_sn_for_char(hat_a02.item_sn, GameplayEnums.ECharacterId.CHAR_C02).get("ok", false)), "Uni (A02) can equip A02 Pirate Hat")
	_expect(bool(ctx.item_inventory.equip_by_sn_for_char(cloth_a02.item_sn, GameplayEnums.ECharacterId.CHAR_C02).get("ok", false)), "Uni (A02) can equip A02 Pirate Coat")
	var bad_grp: Dictionary = ctx.item_inventory.equip_by_sn_for_char(armor_a10.item_sn, GameplayEnums.ECharacterId.CHAR_C02)
	_expect(not bool(bad_grp.get("ok", true)) and str(bad_grp.get("code", "")) == "group_mismatch", "Uni (A02) rejects A10 Boss Hunter Armor with code=group_mismatch")

	for shared_ui: UserItem in [wings, aura, frame, flag, bomb_skin]:
		_expect(bool(ctx.item_inventory.equip_by_sn_for_char(shared_ui.item_sn, GameplayEnums.ECharacterId.CHAR_C02).get("ok", false)), "Shared cosmetic #%d equips cleanly" % shared_ui.item_id)

	var ld_a02: Dictionary = ctx.get_active_cosmetic_loadout()
	_expect(int((ld_a02.get("head", {}) as Dictionary).get("item_id", 0)) == 2001, "Active A02 loadout contains Pirate Hat")
	_expect(int((ld_a02.get("cloth", {}) as Dictionary).get("item_id", 0)) == 2101, "Active A02 loadout contains Pirate Coat")
	_expect(int((ld_a02.get("frame", {}) as Dictionary).get("item_id", 0)) == 6001, "Active loadout contains GradeDeco VIP Frame")
	_expect(int((ld_a02.get("flag", {}) as Dictionary).get("item_id", 0)) == 6102, "Active loadout contains LadderDeco Flag")
	_expect(int(ld_a02.get("bomb_deco_id", 0)) == 18, "Active loadout resolves Dragon Bomb deco_id == 18")

	# 3. Switching character to Luxury Marid (A10) filters out incompatible A02 gear while keeping shared cosmetics
	ctx.selected_character_id = GameplayEnums.ECharacterId.CHAR_C10
	var ld_a10: Dictionary = ctx.get_active_cosmetic_loadout()
	_expect((ld_a10.get("head", {}) as Dictionary).is_empty() and (ld_a10.get("cloth", {}) as Dictionary).is_empty(), "Switching to Luxury Marid (A10) filters out incompatible A02 head & cloth")
	_expect(int((ld_a10.get("accessory", {}) as Dictionary).get("item_id", 0)) == 2002, "Switching character preserves shared Angel Wings")
	_expect(int((ld_a10.get("frame", {}) as Dictionary).get("item_id", 0)) == 6001 and int(ld_a10.get("bomb_deco_id", 0)) == 18, "Switching character preserves shared Frame & BombDeco")

	# 4. In-match binding: bomber loadout, CharDeco followers, BombDeco spawn & explosion flame tint
	ctx.selected_character_id = GameplayEnums.ECharacterId.CHAR_C02
	var mc: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 1, 7001)
	var p0: GOBomber = mc.bombers[0]
	_expect(p0.bomb_deco_id == 18, "MatchController assigns equipped bomb_deco_id (18) to P1 bomber")
	_expect(CosmeticRegistry.count_active_cosmetics(p0.cosmetic_loadout) >= 7, "MatchController attaches full cosmetic_loadout to P1 bomber")
	_expect(mc.local_avatar_decos.decorators.size() >= 2, "MatchController spawns CharDeco follower objects for Wings & Aura")

	_expect(mc.try_place_bomb(0), "P1 places custom BombDeco water balloon")
	var placed_bomb: GOBomb = mc.bombs[0]
	_expect(placed_bomb.deco_id == 18 and placed_bomb.get_exp_deco_id() == 4 and placed_bomb.template_name == "BombDeco/Bomb018", "Placed GOBomb binds BombDeco/Bomb018 and exp_deco_id == 4")
	var det_chain: Array[int] = []
	mc._detonate_bomb(0, det_chain)
	_expect(not mc.flames.is_empty() and mc.flames[0].bomb_deco_id == 18, "Detonated BombDeco passes bomb_deco_id == 18 to spawned GOFlame blasts")
	_expect(mc.bomb_explosion_effects.size() == 1 and mc.bomb_explosion_effects[0].template_name == "BombExplosion/BombExplosion004", "Detonated BombDeco spawns GOBombExplosionEffect BombExplosion004")

	# 4b. Verify ray flame C states/wave delays and breakable box stopping without GOFlame overlay
	var open_grid_rows: Array = []
	for rr_o in range(7):
		var row_c: Array = []
		for cc_o in range(7):
			var obj_o: int = 2 if (cc_o == 4 and rr_o == 3) else -1
			row_c.append({"ground": 1, "object": obj_o})
		open_grid_rows.append(row_c)
	var mc_wave := MatchController.new(AppContext.new())
	mc_wave.load_map({"cols": 7, "rows": 7, "spawns": [[2, 3], [5, 5]], "grid": open_grid_rows}, _sample_id_map(), "WaveTest", 1, 9001)
	mc_wave.bomber_stats[0]["bomb_power"] = 3
	mc_wave.bombers[0].set_pos(TileGrid.grid_to_pixel_anchor(2, 3).x, TileGrid.grid_to_pixel_anchor(2, 3).y)
	_expect(mc_wave.try_place_bomb(0), "Wave test bomber places power=3 normal bomb at (2,3)")
	var wchain: Array[int] = []
	mc_wave._detonate_bomb(0, wchain)
	_expect(mc_wave.bomb_explosion_effects.is_empty() and not mc_wave.active_effects.any(func(fx: GOSimpleShowEffect) -> bool: return fx.template_name.contains("BombExplosion")), "Normal power=3 detonation spawns no BombExplosion effect")
	_expect(mc_wave.tile_grid.get_tile_type(4, 3) == MapEnums.ETileType.TILE_GROUND, "Ray destroys breakable box at (4,3)")
	var saw_center_p3: bool = false
	var saw_left_step0_hidden: bool = false
	var saw_box_flame: bool = false
	for wfl: GOFlame in mc_wave.flames:
		if wfl.grid_col == 2 and wfl.grid_row == 3:
			saw_center_p3 = (int(wfl.get_active_layer()["state"]) == 2 and int(wfl.get_active_layer()["frame"]) == 0)
		elif wfl.grid_col == 0 and wfl.grid_row == 3:
			saw_left_step0_hidden = (int(wfl.get_active_layer()["state"]) == -1 and wfl.layers_state[0] == 15 + 1 and wfl.layers_frame[0] == -1)
		elif wfl.grid_col == 4 and wfl.grid_row == 3:
			saw_box_flame = true
	_expect(saw_center_p3, "Center flame at power=3 uses state=2 (FireC03) frame=0")
	_expect(saw_left_step0_hidden, "Ray step0=1 at (0,3) uses state=16 and start_frame=-1 (hidden until next tick)")
	_expect(not saw_box_flame, "Destroyed box cell (4,3) does NOT spawn GOFlame on top of box")
	for tick_i in range(4):
		for wfl_chk: GOFlame in mc_wave.flames:
			if wfl_chk != null and wfl_chk.is_valid:
				_expect(wfl_chk.get_interpolated_pos(0) == wfl_chk.get_pos(), "GOFlame tick %d interpolated(0) == pos" % tick_i)
				_expect(wfl_chk.get_interpolated_pos(15) == wfl_chk.get_pos(), "GOFlame tick %d interpolated(15) == pos" % tick_i)
		if tick_i < 3:
			mc_wave.step_tick()
	var fx_interp_test := GOSimpleShowEffect.new("Effect/BubbleEffect")
	fx_interp_test.play_at(160, 199)
	_expect(fx_interp_test.get_interpolated_pos(15) == Vector2i(160, 199), "GOSimpleShowEffect.play_at(160, 199) keeps get_interpolated_pos(15) == (160, 199)")

	# 5. Mock accounts 2P mode carries P2's own cosmetics & BombDeco independently
	var json_path: String = "res://data/mock_accounts.json"
	if FileAccess.file_exists(json_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(json_path))
		if parsed is Dictionary:
			ctx.load_mock_accounts_dict(parsed as Dictionary)
			ctx.login_mock_account("test01", "123456")
			ctx.set_local_player_count(2)
			ctx.select_mock_p2_account("test02")
			var mc2: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 1, 7002)
			_expect(mc2.bombers[0].bomb_deco_id == 0, "2P P1 (test01 BazziPro) defaults to BasicBomb (0)")
			_expect(mc2.bombers[1].bomb_deco_id == 5, "2P P2 (test02 DizniLove) carries Pink Heart BombDeco (5)")
			_expect(int((mc2.bombers[1].cosmetic_loadout.get("frame", {}) as Dictionary).get("item_id", 0)) == 6004, "2P P2 carries Galaxy Frame (6004)")

	# 6. Verify bomber_attr.json C01 (Dao) stats, partial-overlap flame hitbox, and authentic action/chain SFX IDs
	var c01_ctx := AppContext.new()
	c01_ctx.selected_character_id = GameplayEnums.ECharacterId.CHAR_C01
	var mc_c01 := MatchController.new(c01_ctx)
	mc_c01.load_map(_sample_map(), _sample_id_map(), "StatTest", 1, 9101)
	_expect(mc_c01.bombers[0].base_speed == 4 and int(mc_c01.bomber_stats[0]["max_bombs"]) == 2, "C01 starts with bomber_attr.json speed=4 & max_bombs=2")

	# Grazing cell (3,3) -> Rect2i(120,120,40,40) at pos_x=90 (hitbox x=94..126 -> 6*15=90 px^2 < 316) must NOT trap;
	# >= 66% overlap at pos_x=106 (hitbox x=110..142 -> 22*15=330 px^2 >= 316) traps bomber.
	mc_c01.bombers[1].set_pos(90, 159)
	mc_c01.bombers[1].trap_bubble_state = -1
	mc_c01.bombers[1].invuln_timer = 0
	mc_c01._apply_blast_to_bombers(3, 3)
	_expect(not mc_c01.bombers[1].is_trapped, "Grazing overlap (pos_x=90 -> 90 px^2 < 316) does NOT trap bomber")
	mc_c01.bombers[1].set_pos(106, 159)
	mc_c01._apply_blast_to_bombers(3, 3)
	_expect(mc_c01.bombers[1].is_trapped, "Authentic >=66% feet hitbox overlap (pos_x=106 -> 330 px^2 >= 316) traps bomber")

	# Kick (76), Throw (159), Revival (131) SFX IDs + single (7) vs rapid chain (8) explode SFX
	c01_ctx.drain_sounds()
	mc_c01.bomber_stats[0]["can_punch"] = true
	mc_c01.bombers[0].action_state_ticks = 0
	mc_c01.bombers[0].trap_bubble_state = -1
	mc_c01.bombers[0].is_dead = false
	mc_c01.bombers[0].set_pos(TileGrid.grid_to_pixel_anchor(1, 2).x, TileGrid.grid_to_pixel_anchor(1, 2).y)
	mc_c01.bombers[0].move_dir = GOBomberBase.DIR_RIGHT
	mc_c01.try_place_bomb(0)
	_expect(mc_c01.try_punch_throw_bomb(0) and c01_ctx.drain_sounds().has(159), "Punching/throwing bomb emits Cha_ThrowBomb (159)")
	mc_c01.bombs.clear()
	mc_c01.bomb_fuses.clear()
	mc_c01.bomber_stats[0]["can_kick"] = true
	mc_c01.bomber_stats[0]["max_bombs"] = 3
	mc_c01.bombers[0].action_state_ticks = 0
	mc_c01.bombers[0].trap_bubble_state = -1
	mc_c01.bombers[0].is_dead = false
	mc_c01.bombers[0].set_pos(TileGrid.grid_to_pixel_anchor(1, 2).x + 19, TileGrid.grid_to_pixel_anchor(1, 2).y)
	var b_kick := GOBomb.new()
	b_kick.set_stage(mc_c01.game_stage)
	b_kick.spawn_init({"owner_slot": 0, "power": 1, "col": 2, "row": 2}, mc_c01.tile_grid, c01_ctx.bomb_deco_man)
	mc_c01.bombs.append(b_kick)
	mc_c01.bomb_fuses.append(90)
	mc_c01.bombers[0].move_input_dir = GOBomberBase.DIR_RIGHT
	c01_ctx.drain_sounds()
	mc_c01._try_kick_or_push_for_bomber(0)
	_expect(c01_ctx.drain_sounds().has(76), "Kicking bomb emits Cha_KickBomb (76)")
	mc_c01.bombs.clear()
	mc_c01.bomb_fuses.clear()
	c01_ctx.sound_man.set_clock_override_ms(5000)
	mc_c01.bombers[0].set_pos(TileGrid.grid_to_pixel_anchor(1, 1).x, TileGrid.grid_to_pixel_anchor(1, 1).y)
	mc_c01.try_place_bomb(0)
	c01_ctx.drain_sounds()
	var ch_s: Array[int] = []
	mc_c01._detonate_bomb(0, ch_s)
	var det1: Array[int] = c01_ctx.drain_sounds()
	_expect(det1.has(7) and not det1.has(8), "Single bomb detonation emits Cha_BombExplode (7) only")
	mc_c01.flames.clear()
	c01_ctx.sound_man.set_clock_override_ms(5050)
	mc_c01.try_place_bomb(0)
	c01_ctx.drain_sounds()
	var ch_m: Array[int] = []
	mc_c01._detonate_bomb(0, ch_m)
	var det2: Array[int] = c01_ctx.drain_sounds()
	_expect(det2.has(8), "Second bomb within 200ms emits Cha_BombExplodeMulti (8)")

	# 7. Verify ActiveItemMan dynamic item_attr.json loading (ships + passive items + coin non-active safety) and authentic item SFX IDs
	ActiveItemMan.ensure_item_attr_loaded()
	var airship_spec: Dictionary = ActiveItemMan.get_ship_spec(AssetEnums.EShipId.SHIP_AIRSHIP)
	var owl_spec: Dictionary = ActiveItemMan.get_ship_spec(AssetEnums.EShipId.SHIP_OWL)
	var bomb_spec: Dictionary = ActiveItemMan.get_item_spec(AssetEnums.EItemCode.ITEM_BOMB)
	_expect(str(airship_spec.get("template", "")) == "Ship/Airship" and int(airship_spec.get("speed", 0)) == 10, "ActiveItemMan loads Ship/Airship speed == 10")
	_expect(str(owl_spec.get("template", "")) == "Ship/Owl" and int(owl_spec.get("speed", 0)) == 5, "ActiveItemMan loads Ship/Owl speed == 5")
	_expect(int(bomb_spec.get("group", 0)) == ActiveItemMan.GRP_STAT_PASSIVE and not ActiveItemMan.is_active_usable_item(AssetEnums.EItemCode.ITEM_BOMB), "ActiveItemMan loads ITEM_BOMB with GRP_STAT_PASSIVE (not active belt)")
	_expect(not ActiveItemMan.is_active_usable_item(AssetEnums.EItemCode.ITEM_COIN_BRONZE), "Coins are never routed into the active item belt even when item_attr.json is loaded")
	c01_ctx.drain_sounds()
	mc_c01.bombers[0].trap_bubble_state = -1
	mc_c01.bombers[0].is_dead = false
	var sh_slot: int = mc_c01.give_active_item(0, AssetEnums.EItemCode.ITEM_SHIELD, 1)
	_expect(mc_c01.use_belt_slot(0, sh_slot) and c01_ctx.drain_sounds().has(134), "Shield emits authentic Itm_ShieldOn (134)")
	var tsh_slot: int = mc_c01.give_active_item(0, AssetEnums.EItemCode.ITEM_TEAM_SHIELD, 1)
	_expect(mc_c01.use_belt_slot(0, tsh_slot) and c01_ctx.drain_sounds().has(135), "TeamShield emits authentic Itm_TeamShieldOn (135)")
	var ban_slot: int = mc_c01.give_active_item(0, AssetEnums.EItemCode.ITEM_BANANA00, 1)
	_expect(mc_c01.use_belt_slot(0, ban_slot) and c01_ctx.drain_sounds().has(112), "Placing Banana emits authentic Itm_PutBanana (112)")


func test_ship_specials_airborne_lock_and_bomb_flight() -> void:
	var ctx := AppContext.new()
	var router := StageRouter.new(ctx)
	var mc: MatchController = router.start_match_from_context(_sample_map(), _sample_id_map(), 1, 9090)
	var p0: GOBomber = mc.bombers[0]
	var p1: GOBomber = mc.bombers[1]
	mc.set_slot_remote_controlled(1, true)

	# 1. Dynamic Ship attributes from item_attr.json: Chicken (id=9) is a flying mount (move_type=2, can_fly=true).
	ActiveItemMan.ensure_item_attr_loaded()
	var chicken_spec: Dictionary = ActiveItemMan.get_ship_spec(AssetEnums.EShipId.SHIP_CHICKEN)
	var tank_spec: Dictionary = ActiveItemMan.get_ship_spec(AssetEnums.EShipId.SHIP_TANK)
	var shark_spec: Dictionary = ActiveItemMan.get_ship_spec(AssetEnums.EShipId.SHIP_SHARK)
	_expect(int(chicken_spec.get("move_type", 0)) == 2 and bool(chicken_spec.get("can_fly", false)), "ActiveItemMan marks SHIP_CHICKEN (id=9) as move_type == 2 / can_fly == true")
	_expect(int(tank_spec.get("special_type", 0)) == 5 and not bool(tank_spec.get("can_fly", false)), "ActiveItemMan marks SHIP_TANK as special_type == 5")
	_expect(int(shark_spec.get("special_type", 0)) == 6 and not bool(shark_spec.get("can_fly", false)), "ActiveItemMan marks SHIP_SHARK as special_type == 6")
	mc.mount_ship(0, AssetEnums.EShipId.SHIP_CHICKEN, false)
	_expect(p0.is_flying_mount(), "Mounted SHIP_CHICKEN (id=9) reports is_flying_mount() == true")

	# 2. Airborne bomb lock: mount_hop_ticks > 0 and Spring jump (jump_duration > 0) both block try_place_bomb() until landed.
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 2).x, TileGrid.grid_to_pixel_anchor(2, 2).y, mc.tile_grid.rows)
	p0.move_dir = GOBomberBase.DIR_RIGHT
	mc.mount_ship(0, AssetEnums.EShipId.SHIP_TANK, false)
	_expect(p0.ship_ride_counter == GOBomber.SHIP_RIDE_MOUNT_TICKS and p0.get_jump_z_offset() > 0, "Mounting Tank starts 15-tick hop arc")
	_expect(not mc.try_place_bomb(0), "try_place_bomb() returns false while mount_hop_ticks > 0")
	for _mh in range(GOBomber.SHIP_RIDE_MOUNT_TICKS):
		mc.step_tick()
	_expect(p0.ship_ride_counter == 0 and p0.mount_hop_ticks == 0 and p0.get_jump_z_offset() == 0, "Mount hop finishes cleanly with jump_z_offset == 0")

	p1.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(4, 4).x, TileGrid.grid_to_pixel_anchor(4, 4).y, mc.tile_grid.rows)
	p1.move_dir = GOBomberBase.DIR_RIGHT
	var spr_slot: int = mc.give_active_item(1, AssetEnums.EItemCode.ITEM_SPRING, 1)
	_expect(mc.use_belt_slot(1, spr_slot) and p1.jump_duration > 0 and p1.jump_step < p1.jump_duration, "Spring jump activates jump_duration > 0")
	_expect(not mc.try_place_bomb(1), "try_place_bomb() returns false while airborne on Spring jump")
	for _sj in range(p1.jump_duration + 2):
		mc.step_tick()
	_expect(p1.get_jump_z_offset() == 0 and mc.try_place_bomb(1), "try_place_bomb() returns true immediately once landed (jump_z_offset == 0)")
	mc.bombs.clear()
	mc.bomb_fuses.clear()

	# 3. Tank firing (special_type == 5): launches ground-sliding bomb forward (SLIDE_KICK), sets state 8 + facing, 26-tick cooldown, SFX 152 & 155.
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(2, 2).x, TileGrid.grid_to_pixel_anchor(2, 2).y, mc.tile_grid.rows)
	p0.move_dir = GOBomberBase.DIR_RIGHT
	ctx.drain_sounds()
	var tank_ok: bool = mc.try_place_bomb(0)
	var tank_sfx: Array[int] = ctx.drain_sounds()
	_expect(tank_ok and mc.bombs.size() == 1 and mc.bombs[0].slide_state == GOBomb.SLIDE_KICK, "Tank firing launches a ground-sliding bomb forward (SLIDE_KICK)")
	_expect(tank_sfx.has(152) and tank_sfx.has(155), "Tank firing emits authentic Tank/Ship fire SFX (152 & 155)")
	_expect(int(mc.bomber_stats[0]["ship_fire_cd"]) == 26 and p0.ship.state == 8 + GOBomberBase.DIR_RIGHT, "Tank firing sets 26-tick cooldown and ship state 8 + facing")
	_expect(not mc.try_place_bomb(0), "Tank firing is blocked during 26-tick cooldown")
	mc.bombs.clear()
	mc.bomb_fuses.clear()

	# 4. Shark eat & spit (special_type == 6): auto-eats adjacent stationary bomb on walk contact (SFX 156, state 12 + facing, Ship/Shark01, GOShipEffectSharkEatBomb),
	#    then Space spits 2 * eaten bombs via SLIDE_THROW_FAR to distinct targets (SFX 157, state 8 + facing, Ship/Shark00).
	mc.mount_ship(0, AssetEnums.EShipId.SHIP_SHARK, false)
	p0.ship_ride_counter = 0
	p0.mount_hop_ticks = 0
	mc.bomber_stats[0]["ship_fire_cd"] = 0
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(3, 2).x, TileGrid.grid_to_pixel_anchor(3, 2).y, mc.tile_grid.rows)
	p0.move_dir = GOBomberBase.DIR_RIGHT
	p0.move_input_dir = GOBomberBase.DIR_RIGHT
	var adj_bomb: GOBomb = mc._spawn_bomb_object_at(1, Vector2i(4, 2), 0, 0, 1, 200)
	_expect(adj_bomb != null and mc.bombs.size() == 1, "Spawned stationary bomb adjacent to Shark at (4,2)")
	ctx.drain_sounds()
	mc._try_kick_or_push_for_bomber(0)
	p0.move_input_dir = -1
	_expect(mc.bombs.is_empty() and int(mc.bomber_stats[0]["shark_eaten_bombs"]) == 1, "Shark walk-contact automatically eats adjacent stationary bomb and increments shark_eaten_bombs")
	_expect(p0.ship.template_name == "Ship/Shark01" and p0.ship.ship_effect is GOShipEffectSharkEatBomb and p0.ship.ship_effect.is_valid, "Shark eat switches template to Ship/Shark01 and triggers GOShipEffectSharkEatBomb")
	_expect(ctx.drain_sounds().has(156), "Shark eat emits authentic Itm_SharkEatBomb (156)")
	_expect(p0.ship.state == 12 + GOBomberBase.DIR_RIGHT, "Shark eat sets ship state 12 + facing")
	ctx.drain_sounds()
	var throw_ok: bool = mc.try_place_bomb(0)
	_expect(throw_ok and mc.bombs.size() == 2 and mc.bombs[0].slide_state == GOBomb.SLIDE_THROW_FAR and mc.bombs[1].slide_state == GOBomb.SLIDE_THROW_FAR, "Shark with eaten==1 spits 2*1=2 bombs via SLIDE_THROW_FAR")
	_expect(Vector2i(mc.bombs[0].grid_col, mc.bombs[0].grid_row) != Vector2i(mc.bombs[1].grid_col, mc.bombs[1].grid_row), "Shark spat bombs target distinct valid cells")
	_expect(int(mc.bomber_stats[0]["shark_eaten_bombs"]) == 0 and p0.ship.template_name == "Ship/Shark00" and int(mc.bomber_stats[0]["ship_fire_cd"]) == 26 and p0.ship.state == 8 + GOBomberBase.DIR_RIGHT, "Shark spit resets shark_eaten_bombs, restores Ship/Shark00, sets 26-tick cooldown and ship state 8 + facing")
	_expect(ctx.drain_sounds().has(157), "Shark spit emits authentic Itm_SharkThrowBomb (157)")
	mc.dismount_ship(0)
	_expect(int(mc.bomber_stats[0]["ship_fire_cd"]) == 0 and int(mc.bomber_stats[0]["shark_eaten_bombs"]) == 0, "dismount_ship resets ship_fire_cd and shark_eaten_bombs")
	_expect(p0.ship_ride_counter == -GOBomber.SHIP_RIDE_DISMOUNT_TICKS and not mc.try_place_bomb(0), "try_place_bomb() returns false while hopping off ship")

	# 5. Bomb flight over passable tile during phase 1 + C phase-4 1-tile bounce past blocked box at (10,2) onto open tile (11,2).
	mc.bombs.clear()
	mc.bomb_fuses.clear()
	p0.finalize_ship_dismount()
	p0.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(1, 1).x, TileGrid.grid_to_pixel_anchor(1, 1).y, mc.tile_grid.rows)
	p1.clamp_pos_and_set_bound(TileGrid.grid_to_pixel_anchor(13, 11).x, TileGrid.grid_to_pixel_anchor(13, 11).y, mc.tile_grid.rows)
	mc.tile_grid.set_cell(2, 2, MapEnums.ETileType.TILE_PASSABLE, 0, 0, false)
	mc.tile_grid.set_cell(6, 2, MapEnums.ETileType.TILE_STATIC, 1, 0, false)
	mc.tile_grid.set_cell(10, 2, MapEnums.ETileType.TILE_BOX, 2, 0, false)
	mc.tile_grid.set_cell(11, 2, MapEnums.ETileType.TILE_GROUND, -1, 0, false)
	var fly_bomb: GOBomb = mc._spawn_bomb_object_at(0, Vector2i(0, 2), 0, 0, 1, 200)
	fly_bomb.start_throw(GOBomberBase.DIR_RIGHT, false, 0, 2)
	_expect(fly_bomb.grid_col == 11 and fly_bomb.grid_row == 2, "C calc_throw_target skips blocked (10,2) and precomputes landing cell (11,2)")
	var saw_phase2: bool = false
	for _f1 in range(18):
		mc.step_tick()
		if fly_bomb.throw_phase == 2:
			saw_phase2 = true
	_expect(not saw_phase2 and fly_bomb.throw_phase == 3, "Thrown bomb flies cleanly over passable tile at (2,2) without aborting into phase 2 and enters phase 3 after 6 tiles")
	for _f2 in range(16):
		mc.step_tick()
	_expect(fly_bomb.slide_state == GOBomb.SLIDE_THROW_NORMAL and fly_bomb.throw_phase == 4 and fly_bomb.throw_bounce_count == 1, "Thrown bomb stays in phase 4 (1-tile hops, never resetting to phase 3) past blocked box at (10,2)")
	for _f3 in range(6):
		mc.step_tick()
	_expect(fly_bomb.slide_state == GOBomb.SLIDE_LANDED and fly_bomb.grid_col == 11 and fly_bomb.grid_row == 2, "Thrown bomb lands cleanly on open tile (11,2) after single phase-4 bounce")
	_expect(not mc.tile_grid.is_static_blocked(fly_bomb.grid_col, fly_bomb.grid_row) and not mc.tile_grid.is_box_blocked(fly_bomb.grid_col, fly_bomb.grid_row), "Landed bomb never rests inside a blocked wall or box")


func run() -> Array[String]:
	_failures.clear()
	test_phase1_vertical_slice_and_skill()
	test_phase2_full_stage_flow()
	test_phase3_shop_pet_monster_and_lan_sync()
	test_templates_and_bgm_management()
	test_prepare_room_dynamic_layouts()
	test_match_end_timeout_and_reward_dialogs()
	test_bomb_kick_and_movable_box_push()
	test_active_item_groups_and_mounts()
	test_character_state_animations_and_effects()
	test_field_items_devils_and_glove_throw()
	test_1p_vs_2p_keymaps_and_match_flow()
	test_mock_accounts_json_offline_flows()
	test_cosmetics_frames_groups_shared_and_bomb_deco()
	test_ship_specials_airborne_lock_and_bomb_flight()
	return _failures
