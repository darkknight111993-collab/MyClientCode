# @orig_class: CAvatarMan
# @orig_class: CCAHeroMan
# @orig_class: CCharacterNameMan
# @orig_class: CCollidingMapObject
# @orig_class: CDominoMan
# @orig_class: CDynamicMapMan
# @orig_class: CEffectMan
# @orig_class: CEmotionMan
# @orig_class: CFontMan
# @orig_class: CForbiddanceReasonTable
# @orig_class: CGOCollidingMapObject
# @orig_class: CGameItemMan
# @orig_class: CGridMan
# @orig_class: CIDDecoMan
# @orig_class: CIconMan
# @orig_class: CImeMan
# @orig_class: CInputMan
# @orig_class: CItemAttr
# @orig_class: CItemAttrTableBase
# @orig_class: CItemEquipHelpMan
# @orig_class: CItemLockQuestionMan
# @orig_class: CItemMan
# @orig_class: CItemResourceMan
# @orig_class: CLobbySquareGameContextMan
# @orig_class: CLogoMan
# @orig_class: CMagicBoxInfoMan
# @orig_class: CMapActionAirplane
# @orig_class: CMapActionAttack
# @orig_class: CMapActionBomb
# @orig_class: CMapActionChageBGM
# @orig_class: CMapActionCreateCollidingObj
# @orig_class: CMapActionCreateEffectArea
# @orig_class: CMapActionCreateScriptObj
# @orig_class: CMapActionDestroyBox
# @orig_class: CMapActionDropItem
# @orig_class: CMapActionEventMessage
# @orig_class: CMapActionGround
# @orig_class: CMapActionItem
# @orig_class: CMapActionLobbySquareDefault
# @orig_class: CMapActionMissileAttack
# @orig_class: CMapActionMove
# @orig_class: CMapActionMp3
# @orig_class: CMapActionObjAnim
# @orig_class: CMapActionObjState
# @orig_class: CMapActionOrderScript
# @orig_class: CMapActionPattern
# @orig_class: CMapActionRabbitAppear
# @orig_class: CMapActionRabbitCreate
# @orig_class: CMapActionRabbitDisappear
# @orig_class: CMapActionRabbitSuicide
# @orig_class: CMapActionRabbitTransfer
# @orig_class: CMapActionRabbitWait
# @orig_class: CMapActionSay
# @orig_class: CMapActionSetGameArea
# @orig_class: CMapActionShowEffect
# @orig_class: CMapActionSpecialAttack
# @orig_class: CMapActionSquareDefault
# @orig_class: CMapActionSquareInit
# @orig_class: CMapActionState
# @orig_class: CMapActionTeleport
# @orig_class: CMapActionTriggerOption
# @orig_class: CMapActionTurn
# @orig_class: CMapActionWait
# @orig_class: CMapActionWave
# @orig_class: CMapActionWrigglePattern
# @orig_class: CMapActionWriggleState
# @orig_class: CMapGroup
# @orig_class: CMapObjToTileInfo
# @orig_class: CMemMan
# @orig_class: CNMAuthMan
# @orig_class: CNetSyncMan
# @orig_class: CPackSysMan
# @orig_class: CPermissionMan
# @orig_class: CQuestConfigTable
# @orig_class: CQuestStringMan
# @orig_class: CRPGMapClientMan
# @orig_class: CRPGUpgradeItemMan
# @orig_class: CReplayMan
# @orig_class: CSDOMan
# @orig_class: CSearchByItemAttr
# @orig_class: CSelectServerMan
# @orig_class: CShipAttr
# @orig_class: CSkillTable
# @orig_class: CSkillTableMan
# @orig_class: CSoundFile
# @orig_class: CSoundFileInLocal
# @orig_class: CSoundFileInPack
# @orig_class: CSoundMan
# @orig_class: CSoundManRenew
# @orig_class: CSpecialTileAttrList
# @orig_class: CSpecialTournamentMatchTableElim
# @orig_class: CSpecialTournamentMatchTableFinal
# @orig_class: CUDPPeerMan
# @orig_class: CUserInventoryMan
# @orig_class: CUserItemMan
# @orig_class: CUserPetMan
# @orig_class: CUserPetTable
# @orig_class: CUserQuestMan
# @orig_class: CVMMan
# @orig_class: CWindowMan
# @orig_class: IWaveTable
class_name TestSystemManagers
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func run() -> Array[String]:
	var failures: Array[String] = []

	var dyn: DynamicMapMan = DynamicMapMan.new()
	var wait_ma: MapActionWait = MapActionWait.new(1)
	wait_ma.wait_duration_ms = 200
	dyn.add_action(wait_ma)
	dyn.add_action(MapActionAirplane.new(2))
	dyn.add_action(MapActionAttack.new(3))
	dyn.add_action(MapActionBomb.new(4))
	dyn.running = true
	dyn.step(100)
	_check(dyn.current_index == 0, "DynamicMapMan waits until action completes", failures)
	dyn.step(100)
	_check(dyn.current_index == 1, "DynamicMapMan advances after action completes", failures)

	var sound_man: SoundMan = SoundMan.new()
	sound_man.set_clock_override_ms(1000)
	sound_man.play_bgm("village")
	_check(sound_man.channels.size() == 16 and sound_man.current_bgm == "village" and sound_man.play_sfx(10), "SoundMan 16 channels, BGM & SFX", failures)
	sound_man.set_clock_override_ms(1050)
	_check(sound_man.count_active_within_window(10, 200) == 1, "SoundMan CountActiveWithinWindow within 200ms", failures)
	sound_man.set_clock_override_ms(1250)
	_check(sound_man.count_active_within_window(10, 200) == 0, "SoundMan CountActiveWithinWindow expires after 200ms", failures)
	sound_man.stop_wave_by_id(10)
	_check(sound_man.count_active_within_window(10, 500) == 0, "SoundMan StopWaveById stops active sample", failures)
	sound_man.stop_bgm()
	_check(sound_man.current_bgm.is_empty(), "SoundMan StopBgm clears current_bgm", failures)

	var sound_renew: SoundManRenew = SoundManRenew.new()
	sound_renew.set_clock_override_ms(1000)
	sound_renew.register_wave(1, "Wave/Boom.wav")
	sound_renew.register_wave(7, "Wave/Cha_BombExplode")
	sound_renew.register_wave(8, "Wave/Cha_BombExplodeMulti")
	sound_renew.register_mp3(1, "MP3/Village")
	sound_renew.register_mp3(15, "MP3/Override")
	sound_renew.register_wave(42, "Wave/Cha_Die", 75)
	_check(sound_renew.find_wave_id_by_name("wave\\boom.wav") == 1, "IWaveTable normalized FindWaveIdByName", failures)
	_check(sound_renew.find_wave_id_by_name("fx/Wave/Cha_Die") == 42 and absf(sound_renew.get_wave_volume(42) - 0.75) < 0.01, "IWaveTable strips fx/ prefix & preserves per-wave volume", failures)
	_check(sound_renew.play_wave_id(1) and sound_renew.get_wave_path(1) == "Wave/Boom.wav", "SoundManRenew wave lookup", failures)
	var dyn_id: int = sound_renew.play_wave_by_name("emote/Wave/Fanfare000")
	_check(dyn_id >= 1000 and sound_renew.get_wave_path(dyn_id) == "emote/Wave/Fanfare000", "SoundManRenew PlayWaveByName dynamic allocate & register", failures)
	# Case 7/8 bomb 200ms single (7) -> rapid chain (8) rule (sub_675175)
	sound_renew.set_clock_override_ms(2000)
	sound_renew.play_wave_id(7)
	var b1: int = sound_renew.last_dispatched_wave_id
	sound_renew.set_clock_override_ms(2050)
	sound_renew.play_wave_id(7)
	var b2: int = sound_renew.last_dispatched_wave_id
	sound_renew.set_clock_override_ms(2100)
	sound_renew.play_wave_id(7)
	var b3: int = sound_renew.last_dispatched_wave_id
	sound_renew.set_clock_override_ms(2350)
	sound_renew.play_wave_id(7)
	var b4: int = sound_renew.last_dispatched_wave_id
	_check(b1 == 7 and b2 == 8 and b3 == 8 and b4 == 7, "SoundManRenew Case 7/8 200ms single(7)->chain(8)->expired(7)", failures)
	# Case 49/48 looping warning refcount
	sound_renew.play_wave_id(49)
	sound_renew.play_wave_id(49)
	_check(sound_renew.sound_driver.count_active_within_window(49, 1000, 2100) == 1, "SoundManRenew Case 49 refcounted loop starts once", failures)
	sound_renew.play_wave_id(48)
	_check(sound_renew.sound_driver.count_active_within_window(49, 1000, 2100) == 1, "SoundManRenew Case 48 keeps loop while refcount > 0", failures)
	sound_renew.play_wave_id(48)
	_check(sound_renew.sound_driver.count_active_within_window(49, 1000, 2100) == 0, "SoundManRenew Case 48 stops wave 49 at refcount 0", failures)
	# Case 40/39 temporary BGM stack + Case 117 StopBgm
	sound_renew.play_bgm_id(1)
	sound_renew.play_wave_id(40)
	_check(sound_renew.bgm_track == "MP3/Override", "SoundManRenew Case 40 switches BGM to MP3 15", failures)
	sound_renew.play_wave_id(39)
	_check(sound_renew.bgm_track == "MP3/Village", "SoundManRenew Case 39 restores saved BGM", failures)
	sound_renew.play_wave_id(117)
	_check(sound_renew.bgm_track.is_empty(), "SoundManRenew Case 117 stops BGM", failures)
	# Case 203..207 / 209..211 voice gate
	sound_renew.voice_enabled = false
	_check(not sound_renew.play_wave_id(203) and not sound_renew.play_wave_id(210), "SoundManRenew gates voice waves when voice_enabled=false", failures)
	sound_renew.voice_enabled = true
	_check(sound_renew.play_wave_id(203) and sound_renew.play_wave_id(210), "SoundManRenew allows voice waves when voice_enabled=true", failures)
	# Case 325, 327..332 90ms throttle
	sound_renew.set_clock_override_ms(3000)
	_check(sound_renew.play_wave_id(325) and not sound_renew.play_wave_id(325, false, 0, 3040) and sound_renew.play_wave_id(325, false, 0, 3100), "SoundManRenew throttles waves 325/327..332 within 90ms", failures)

	# Unified AppContext -> SoundManRenew -> AudioBridge / CAFlagAudioPlayer delegation
	var uctx: AppContext = AppContext.new()
	uctx.emit_ui_sound("Bt_c_Pop")
	var cmds: Array[Dictionary] = uctx.sound_man.consume_commands()
	_check(cmds.size() == 1 and str(cmds[0].get("path", "")) in ["Wave/Bt_c_Pop", "fx/Wave/Bt_c_Pop"] and AudioBridge._build_audio_candidates("Mp3/boss").has("res://Assets/fx/MP3/Boss/sound.ogg"), "Unified AppContext UI sound & AudioBridge Mp3/boss candidates", failures)
	var flag_del: CAFlagAudioPlayer = CAFlagAudioPlayer.new()
	_check(flag_del.get_child_count() == 0, "CAFlagAudioPlayer owns zero duplicate AudioStreamPlayer children", failures)

	var sf_local: SoundFileInLocal = SoundFileInLocal.new("a.wav", "/sfx")
	var sf_pack: SoundFileInPack = SoundFileInPack.new("main.pak", "a.wav", 64)
	_check(sf_local.get_resolved_path() == "/sfx/a.wav" and sf_pack.entry_offset == 64, "SoundFile subclasses", failures)

	var inv: UserInventoryMan = UserInventoryMan.new()
	inv.add_item(100, 3)
	_check(inv.equip(0, 100) and inv.consume_item(100, 2), "UserInventoryMan add/equip/consume", failures)

	var pet_man: UserPetMan = UserPetMan.new()
	pet_man.put_pet(5, {"name": "Yeti"})
	_check(pet_man.equip_pet(5) and pet_man.active_pet_id == 5, "UserPetMan inheritance & equip", failures)

	var q_man: UserQuestMan = UserQuestMan.new()
	q_man.accept_quest(1, 2)
	_check(not q_man.advance_quest(1, 1) and q_man.advance_quest(1, 1) and q_man.completed_quest_ids.has(1), "UserQuestMan progression", failures)

	var replay: ReplayMan = ReplayMan.new()
	replay.start_recording()
	replay.record_frame(1, {"dx": 1})
	_check(replay.start_playback() and int(replay.next_frame().get("tick", 0)) == 1, "ReplayMan record/playback", failures)

	var search_attr: SearchByItemAttr = SearchByItemAttr.new("rarity", 3)
	_check(search_attr.matches({"price": 100, "rarity": 3}) and not search_attr.matches({"price": 100, "rarity": 1}), "SearchByItemAttr filter", failures)

	var win_man: WindowMan = WindowMan.new()
	var d1: UIDialog = UIDialog.new()
	win_man.push_dialog(d1)
	_check(win_man.focused_dialog == d1, "WindowMan focus push", failures)
	win_man.pop_dialog(d1)
	_check(win_man.focused_dialog == null, "WindowMan focus pop", failures)

	var grid: GridMan = GridMan.new(15, 13, 40)
	_check(grid.pixel_to_tile(Vector2i(85, 45)) == Vector2i(2, 1), "GridMan pixel_to_tile", failures)

	var perm: PermissionMan = PermissionMan.new()
	perm.grant_flag(4)
	_check(perm.has_flag(4), "PermissionMan bitflag", failures)

	var net_sync: NetSyncMan = NetSyncMan.new()
	net_sync.local_tick = 10
	net_sync.apply_sync_sample(15, 30)
	_check(net_sync.get_estimated_server_tick() == 15, "NetSyncMan server tick estimate", failures)

	var tourn_final: SpecialTournamentMatchTableFinal = SpecialTournamentMatchTableFinal.new()
	tourn_final.finalist_a = "Red"
	tourn_final.finalist_b = "Blue"
	tourn_final.set_final_result(2, 1)
	_check(tourn_final.champion == "Red", "SpecialTournamentMatchTableFinal winner", failures)

	var game_items: GameItemMan = GameItemMan.new()
	game_items.register_item(1, {"category": 2})
	game_items.set_drop_weight(1, 50)
	_check(game_items.has_item(1) and game_items.get_drop_weight(1) == 50, "GameItemMan extends ItemMan", failures)

	var go_col: GOCollidingMapObject = GOCollidingMapObject.new(Vector2i(1, 1), 2)
	_check(not go_col.hit(1) and go_col.hit(1) and not go_col.solid, "GOCollidingMapObject destructible", failures)

	var input_man: InputMan = InputMan.new()
	input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, 65)
	input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_LBUTTONDOWN)
	_check(input_man.is_key_down(65) and (input_man.mouse_buttons & 1) != 0, "InputMan WM_KEYDOWN/WM_LBUTTONDOWN", failures)
	input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_KEYUP, 65)
	input_man.dispatch_window_message(SystemEnums.EWindowMessage.WM_LBUTTONUP)
	_check(not input_man.is_key_down(65) and input_man.mouse_buttons == 0, "InputMan WM_KEYUP/WM_LBUTTONUP", failures)

	var ship_attr: ShipAttr = ShipAttr.new()
	var item_attr: ItemAttr = ItemAttr.new()
	var turn_act: MapActionTurn = MapActionTurn.new(5)
	_check(ship_attr.ship_id == AssetEnums.EShipId.SHIP_AIRSHIP and item_attr.item_id == AssetEnums.EItemCode.ITEM_BOMB and turn_act.facing_dir == GameplayEnums.EDirection.DIR_DOWN, "System enum bindings", failures)

	return failures
