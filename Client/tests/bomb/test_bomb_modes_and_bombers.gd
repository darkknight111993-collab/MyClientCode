# @orig_class: CTimebombState
# @orig_class: CTimebombNondetermined
# @orig_class: CTimebombDetermining
# @orig_class: CTimebombDetermined
# @orig_class: CTimebombRouletteStopping
# @orig_class: CTimebombRoulette
# @orig_class: CTimebombComponent
# @orig_class: CGOTimebombDisplay
# @orig_class: CGOTimebombBomber
# @orig_class: CGOHiddenCatchBombExplodeEffect
# @orig_class: CGOHiddenCatchBombPointEffect
# @orig_class: CGOHiddenCatchBomber
# @orig_class: CZombieBomberState
# @orig_class: CGOZombieBomber
# @orig_class: CIamBossBomberState
# @orig_class: CGOIamBossBomber
# @orig_class: CGOSurvivalBomber
# @orig_class: CGODisplayBomber
# @orig_class: CGOCAHeroDlgBomber
# @orig_class: CGONaviBomber
# @orig_class: CGOShopBomber
# @orig_class: CSquareGOBomberEffect
# @orig_class: CGOLobbySquareBomber
# @orig_class: CGOSquareNPCGuideBomber
# @orig_class: CGOAIBattleBomber
# @orig_class: CGOCAHeroGameBomber
# @orig_class: CGOFighterOfLegendBomber
# @orig_class: CGOCaptainBomber
# @orig_class: CGONpcCaptainBomber
# @orig_class: CGOCloverBomber
# @orig_class: CGOHedgehogBomber
# @orig_class: CGOMonGameBomber
# @orig_class: CGOStageClearBomber
# @orig_class: CGOOlympicShootingBomber
# @orig_class: CGOMonSeason2Bomber
# @orig_class: CGORPGBomber
# @orig_class: CGORPGDamageEffectBomber
# @orig_class: CGOSnowBallBomber
# @orig_class: CGOSnowBearBomber
# @orig_class: CGOSnowBomberHpEffect
# @orig_class: CGOSuperFighterBomber
# @orig_class: CGOTutorialBomber
# @orig_class: CGOZzolmanBomber
# @orig_class: CShopActionBomberLocked
# @orig_class: CShopActionBomberRelease
# @orig_class: CShopActionBomberUseNormalItem
# @orig_class: CShopActionBomberUseScanner
# @orig_class: CShopActionBomberUseShield
# @orig_class: CShopActionBomberUseSpecialItem
# @orig_class: CShopActionBomberUseSpring
# @orig_class: CShopActionSetBomb
# @orig_class: CShopActionSetRemoteBomb
# @orig_class: CUpgradeBomberNoticeDlg
# @orig_class: CBomberDecoDlg
class_name TestBombModesAndBombers
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func run() -> Array[String]:
	var failures: Array[String] = []

	var tb_comp: TimebombComponent = TimebombComponent.new()
	var tb_disp: GOTimebombDisplay = GOTimebombDisplay.new()
	var tb_bomber: GOTimebombBomber = GOTimebombBomber.new()
	var tb_roulette: TimebombRoulette = TimebombRoulette.new()
	_check(tb_comp != null and tb_disp != null and tb_bomber != null and tb_roulette != null, "M6 timebomb classes", failures)

	var hc_exp: GOHiddenCatchBombExplodeEffect = GOHiddenCatchBombExplodeEffect.new()
	var hc_pt: GOHiddenCatchBombPointEffect = GOHiddenCatchBombPointEffect.new()
	var hc_bomber: GOHiddenCatchBomber = GOHiddenCatchBomber.new()
	var z_bomber: GOZombieBomber = GOZombieBomber.new()
	var boss_bomber: GOIamBossBomber = GOIamBossBomber.new()
	var surv_bomber: GOSurvivalBomber = GOSurvivalBomber.new()
	_check(hc_exp != null and hc_pt != null and hc_bomber != null and z_bomber != null and boss_bomber != null and surv_bomber != null, "M6 mode bombers", failures)

	var ai_battle: GOAIBattleBomber = GOAIBattleBomber.new()
	var hero_game: GOCAHeroGameBomber = GOCAHeroGameBomber.new()
	var legend: GOFighterOfLegendBomber = GOFighterOfLegendBomber.new()
	_check(ai_battle.ai_think_interval == 16, "GOAIBattleBomber default think interval 16", failures)
	_check(hero_game.ai_think_interval == 32, "GOCAHeroGameBomber think interval 32", failures)
	legend.init_fighter_of_legend(10, 20, 30, false)
	_check(legend.legend_stats_enabled and legend.legend_stat_a == 10 and legend.legend_stat_c == 30, "GOFighterOfLegendBomber sub_488EDF legend stats", failures)

	var disp: GODisplayBomber = GODisplayBomber.new()
	disp.equip_decorator(1, 1001)
	_check(disp.decorator_ids.has(1001), "GODisplayBomber decorator equip", failures)

	var hero_dlg: GOCAHeroDlgBomber = GOCAHeroDlgBomber.new()
	_check(hero_dlg.hero_slot_index == -2, "GOCAHeroDlgBomber default slot -2", failures)

	var navi: GONaviBomber = GONaviBomber.new()
	var sq_fx: SquareGOBomberEffect = SquareGOBomberEffect.new(42)
	var lobby_sq: GOLobbySquareBomber = GOLobbySquareBomber.new()
	var guide_sq: GOSquareNPCGuideBomber = GOSquareNPCGuideBomber.new()
	_check(navi != null and sq_fx.square_effect_param == 42 and lobby_sq != null and guide_sq != null and guide_sq.guide_objects.size() == 2, "M7a display/square bombers", failures)

	var captain: GOCaptainBomber = GOCaptainBomber.new()
	var npc_cap: GONpcCaptainBomber = GONpcCaptainBomber.new()
	var clover: GOCloverBomber = GOCloverBomber.new()
	var hedge: GOHedgehogBomber = GOHedgehogBomber.new()
	captain.init_captain(true)
	clover.set_clover_count(3)
	clover.start_clover_cooldown()
	_check(captain.is_captain and captain.captain_flag_obj.is_valid and npc_cap != null and clover.clover_count == 3 and clover.clover_cooldown_ticks == 33 and hedge != null, "M7b captain/clover/hedgehog bombers", failures)

	var mon_b: GOMonGameBomber = GOMonGameBomber.new()
	var clear_b: GOStageClearBomber = GOStageClearBomber.new()
	var olympic_b: GOOlympicShootingBomber = GOOlympicShootingBomber.new()
	var s2_b: GOMonSeason2Bomber = GOMonSeason2Bomber.new()
	var rpg_b: GORPGBomber = GORPGBomber.new()
	var dmg_fx: GORPGDamageEffectBomber = GORPGDamageEffectBomber.new(256, true)
	_check(mon_b.game_mode == GameplayEnums.EGameMode.MODE_MONSTER and clear_b != null and olympic_b is GOStageClearBomber and olympic_b.game_mode == GameplayEnums.EGameMode.MODE_OLYMPIC and s2_b.game_mode == GameplayEnums.EGameMode.MODE_MONSTER_SEASON2 and rpg_b.game_mode == GameplayEnums.EGameMode.MODE_RPG, "M7c monster/RPG bombers & game_mode enums", failures)
	_check(ai_battle.game_mode == GameplayEnums.EGameMode.MODE_AI_BATTLE and hero_game.game_mode == GameplayEnums.EGameMode.MODE_CA_HERO, "AI/Hero bomber game_mode enums", failures)
	_check(dmg_fx.glyph_digits == [2, 5, 6], "GORPGDamageEffectBomber glyph digits", failures)

	var snow_b: GOSnowBallBomber = GOSnowBallBomber.new()
	var bear_b: GOSnowBearBomber = GOSnowBearBomber.new()
	var hp_fx: GOSnowBomberHpEffect = GOSnowBomberHpEffect.new()
	var super_b: GOSuperFighterBomber = GOSuperFighterBomber.new()
	var tut_b: GOTutorialBomber = GOTutorialBomber.new()
	var zzol_b: GOZzolmanBomber = GOZzolmanBomber.new()
	hp_fx.set_hp(50, 100)
	_check(snow_b.primary_motion_id == 335 and snow_b.secondary_motion_id == 337 and bear_b.primary_motion_id == 335 and bear_b.snow_action_mode == 3 and hp_fx.get_hp_ratio() == 0.5, "Snowball mode bombers", failures)
	_check(super_b is GOGameBomber and tut_b.game_mode == GameplayEnums.EGameMode.MODE_PRACTICE and zzol_b.activate_zzolman_skill(1) and zzol_b.last_sfx_id == 273 and not zzol_b.activate_zzolman_skill(99), "Super/Tutorial/Zzolman bombers", failures)

	var shop_b: GOShopBomber = GOShopBomber.new()
	shop_b.enqueue_action(ShopActionBomberLocked.new(shop_b))
	shop_b.enqueue_action(ShopActionBomberRelease.new(shop_b))
	shop_b.enqueue_action(ShopActionBomberUseShield.new(shop_b))
	shop_b.enqueue_action(ShopActionBomberUseScanner.new(shop_b))
	shop_b.enqueue_action(ShopActionBomberUseSpring.new(shop_b, Vector2i(3, 3), 1))
	shop_b.enqueue_action(ShopActionBomberUseNormalItem.new(shop_b, null, 7))
	shop_b.enqueue_action(ShopActionBomberUseSpecialItem.new(shop_b, null, 9))
	shop_b.enqueue_action(ShopActionSetBomb.new(shop_b, Vector2i(2, 2), 3))
	shop_b.enqueue_action(ShopActionSetRemoteBomb.new(shop_b, Vector2i(4, 4)))
	for _i: int in range(9):
		shop_b.update_actions(16)
	_check(shop_b.is_shield_active and shop_b.is_scanner_active and shop_b.placed_bombs.size() == 2, "GOShopBomber shop action queue", failures)
	_check(shop_b.last_used_normal_item_id == 7 and shop_b.last_used_special_item_id == 9, "GOShopBomber item actions", failures)
	_check(shop_b.emitted_sounds.has(AssetEnums.ESoundId.SOUND_SHIELD_ON) and shop_b.emitted_sounds.has(AssetEnums.ESoundId.SOUND_BOMB_IGNITE), "GOShopBomber emitted sound enums", failures)

	var notice_dlg: UpgradeBomberNoticeDlg = UpgradeBomberNoticeDlg.new(4, 1)
	var deco_dlg: BomberDecoDlg = BomberDecoDlg.new(1)
	deco_dlg.equip_deco(0, 500)
	_check(notice_dlg.notice_skin_key == "Shop/s_DlgMaridNotice", "UpgradeBomberNoticeDlg Marid skin", failures)
	_check(deco_dlg.selected_item_id == 500, "BomberDecoDlg equip deco", failures)

	return failures
