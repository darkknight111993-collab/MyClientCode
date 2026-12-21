# @c_ref: implementation_plan.md (Batch 004..019 headless test suite across all 9 matrix files)
class_name TestMatrixBatches004To019
extends RefCounted


func _assert_eq(failures: Array[String], label: String, got: Variant, expected: Variant) -> void:
	if got != expected:
		failures.append("%s: expected=%s got=%s" % [label, str(expected), str(got)])


func _assert_true(failures: Array[String], label: String, cond: bool) -> void:
	if not cond:
		failures.append("%s: expected true" % label)


func run() -> Array[String]:
	var failures: Array[String] = []
	_test_stage1_foundation_cosmetics(failures)
	_test_stage2_bomber_tree(failures)
	_test_stage3_gameslot_and_shared_core(failures)
	_test_stage4_shop_markets_coupons(failures)
	_test_stage5_myinfo_guild_quest_social(failures)
	_test_stage6_gamescreen_engine_and_mon2(failures)
	return failures


# ------------------------------------------------------------------------------
# Stage 1: Batches 007 & 008 (Inventory, Cosmetics, Icons, Emotions)
# ------------------------------------------------------------------------------
func _test_stage1_foundation_cosmetics(failures: Array[String]) -> void:
	var inv := UserInventoryMan.new()
	var dyn := UserDynamicInfo.new()
	# VIP Luxury override for slot 0 (Dao -> Luxury Dao 20)
	dyn.is_vip = true
	var upg_card := ItemInfo.new()
	upg_card.item_type = UserInventoryMan.ITEM_TYPE_UPGRADE_CARD
	upg_card.item_char_id = 0
	upg_card.item_num = 1
	inv.add_item_record(upg_card)
	inv.rebuild_effective_chars(0, dyn)
	_assert_eq(failures, "B007.vip_dao_upgrade", inv.get_effective_char_id(0, 0), 20)
	# Demotion sub_6962B8 when requesting unowned special char 16 -> Bazzi 5
	_assert_eq(failures, "B007.demote_unowned_special", inv.resolve_demoted_char_id(0, 16), UserInventoryMan.CHAR_ID_BAZZI_FALLBACK)
	# Immutable item_state=4 protection
	var imm := UserItem.new(99, 1001, "PermanentEvent", UserItem.CATEGORY_DECO, 1, 0, 10)
	imm.item_state = ItemInfo.STATE_IMMUTABLE
	imm.extend_days(30)
	_assert_eq(failures, "B007.immutable_item_not_extended", imm.remaining_days, 10)

	# GOAvatar compatibility sub_970BBC + case 14 -> A05_30_0010 + 11 mutual-exclusion cases
	_assert_true(failures, "B008.compat_base_dao_on_lux_dao", GOAvatar.is_avatar_group_compatible(0, 20))
	_assert_true(failures, "B008.incompat_lux_dao_on_base_dao", not GOAvatar.is_avatar_group_compatible(20, 0))
	var av := GOAvatar.new()
	av.set_character_prefix("Character/C14", 14)
	var layers14: Array[String] = av.resolve_composite_layers()
	_assert_true(failures, "B008.char14_default_A05_30_0010", layers14.has("AvatarDeco/A05_30_0010"))
	var excl_full: Dictionary = GOAvatar.get_mutual_exclusion_targets(UserInventoryMan.ITEM_TYPE_AVATAR_DECO, GOAvatar.SLOT_SET_FULL)
	_assert_true(failures, "B008.mutual_excl_full_clears_head_and_body", excl_full.has("clear_avatar_slots"))

	# FxImageLib ladder + disk typo aliases
	_assert_eq(failures, "B008.fx_small_ld", FxImageLib.get_ladder_icon_path(false), "fx/Ladder/Small_LD")
	_assert_eq(failures, "B008.fx_big_ld", FxImageLib.get_ladder_icon_path(true), "fx/Ladder/Big_LD")
	var fxlib := FxImageLib.new()
	_assert_eq(
		failures,
		"B008.fx_typo_alias_staitc",
		fxlib.resolve_path("AvatarDeco/A10_60_0009_0LayerStatic"),
		"AvatarDeco/A10_60_0009_0LayerStaitc"
	)

	# EmotionMan UI remap (sub_970B60) vs Render remap (12->6, 13->0) + EmotionH041
	_assert_eq(failures, "B008.emotion_ui_remap_lux_dao", EmotionMan.remap_char_id_for_ui(20), 0)
	_assert_eq(failures, "B008.emotion_render_remap_12", EmotionMan.remap_char_id_for_render(12), 6)
	_assert_eq(failures, "B008.emotion_render_remap_13", EmotionMan.remap_char_id_for_render(13), 0)
	_assert_eq(failures, "B008.emotion_h041_sound", EmotionMan.format_emotion_sound_path(41), "fx/Wave/Emotion041")


# ------------------------------------------------------------------------------
# Stage 2: Batches 004–006 (Bomber Tree, Factory 27 cases, Transforms)
# ------------------------------------------------------------------------------
func _test_stage2_bomber_tree(failures: Array[String]) -> void:
	for case_id in range(BomberFactory.TOTAL_FACTORY_CASES):
		var b: GOBomber = BomberFactory.create_bomber_by_type(case_id, null, true)
		_assert_true(failures, "B004.factory_case_%d" % case_id, b != null)
		if b != null:
			b.dispose()
	var npc := GOLobbySquareQuestNpc.new(201, "Guide")
	_assert_true(failures, "B004.quest_npc_extends_lobby_square_bomber", npc is GOLobbySquareBomber)
	npc.register_quest(77)
	_assert_true(failures, "B004.quest_npc_register_quest", npc.quest_ids.has(77))
	npc.dispose()

	# Transforms hide costumes
	var hh := GOHedgehogBomber.new()
	hh.set_hedgehog_transformed(true)
	_assert_true(failures, "B005.hedgehog_hides_costumes", hh.should_hide_costumes())
	hh.set_hedgehog_transformed(false)
	_assert_true(failures, "B005.hedgehog_reset_restores_costumes", not hh.should_hide_costumes())
	hh.dispose()

	var zb := GOZombieBomber.new()
	zb.set_role_state(1)
	_assert_eq(failures, "B005.zombie_char_id", GOZombieBomber.ZOMBIE_CHAR_ID, 41)
	_assert_true(failures, "B005.zombie_hides_costumes", zb.should_hide_costumes())
	zb.dispose()

	var ib := GOIamBossBomber.new()
	ib.set_role_state(1)
	_assert_eq(failures, "B005.iamboss_char_id", GOIamBossBomber.IAM_BOSS_CHAR_ID, 42)
	_assert_true(failures, "B005.iamboss_hides_costumes", ib.should_hide_costumes())
	ib.dispose()

	# Sanitize trailing whitespace on GourdBottleEffect
	_assert_eq(
		failures,
		"B005.sanitize_extension_shadow",
		BomberFactory.sanitize_extension_shadow_path("Effect/GourdBottleEffect "),
		"Effect/GourdBottleEffect"
	)
	_assert_eq(failures, "B005.painters_order_10_layers", BomberFactory.PAINTERS_ORDER_10_LAYERS.size(), 10)


# ------------------------------------------------------------------------------
# Stage 3: Batches 009–010 (GameSlot 4-Pass, Fanfare, Shared Shop↔MyInfo Core)
# ------------------------------------------------------------------------------
func _test_stage3_gameslot_and_shared_core(failures: Array[String]) -> void:
	var gs := GameSlot.new(0)
	_assert_eq(failures, "B009.slot_size", GameSlot.SLOT_SIZE, Vector2i(98, 98))
	_assert_eq(failures, "B009.pos_pet_unclipped", GameSlot.POS_PET_OUTSIDE_CLIP, Vector2i(-8, 95))
	var passes: Array[Dictionary] = gs.build_render_passes()
	_assert_eq(failures, "B009.four_render_passes", passes.size(), 4)

	var fanfare := GOFanfareActor.new()
	_assert_eq(failures, "B009.fanfare014_audio_skipped", GOFanfareActor.format_sound_path(14), "")
	_assert_eq(failures, "B009.fanfare001_audio_ok", GOFanfareActor.format_sound_path(1), "emote/Wave/Fanfare001")
	_assert_true(failures, "B009.fanfare_play", fanfare.play(1, 10))

	var ctx_mi := AvatarContextMyInfo.new(0)
	var c1: int = ctx_mi.cycle_team_color(0, 1)
	var c13: int = ctx_mi.cycle_team_color(0, 12)
	_assert_eq(failures, "B010.color_cycle_step1", c1, 1)
	_assert_eq(failures, "B010.color_cycle_mod13", c13, 0)

	# SlotViewerStrategyAvatar alpha=107 for Luxury on Base vs SlotViewerStrategyEmotion alpha=255
	var strat_av := SlotViewerStrategyAvatar.new()
	var lux_item := UserItem.new(1, 500, "LuxHat", UserItem.CATEGORY_AVATAR)
	lux_item.item_type = UserInventoryMan.ITEM_TYPE_AVATAR_DECO
	lux_item.item_char_id = 20 # Luxury Dao
	var res_av: Dictionary = strat_av.evaluate_item(lux_item, 0) # Base Dao
	_assert_eq(failures, "B010.avatar_strategy_dim_107", res_av.get("alpha", -1), 107)

	var strat_em := SlotViewerStrategyEmotion.new()
	var lux_em := UserItem.new(2, 600, "DaoSmile", UserItem.CATEGORY_DECO)
	lux_em.item_type = UserInventoryMan.ITEM_TYPE_EMOTION
	lux_em.item_char_id = 20
	var res_em: Dictionary = strat_em.evaluate_item(lux_em, 0)
	_assert_eq(failures, "B010.emotion_strategy_remapped_255", res_em.get("alpha", -1), 255)


# ------------------------------------------------------------------------------
# Stage 4: Batches 011–012 (Shop, Markets & Coupon Dialogs)
# ------------------------------------------------------------------------------
func _test_stage4_shop_markets_coupons(failures: Array[String]) -> void:
	# UpgradeBomberNoticeDlg exact 5 chars / 7 real paths
	_assert_eq(failures, "B011.upgrade_dao_0", UpgradeBomberNoticeDlg.resolve_skin_key(0, 0), "Shop/S_DlgDaoNotice")
	_assert_eq(failures, "B011.upgrade_dao_1", UpgradeBomberNoticeDlg.resolve_skin_key(0, 1), "Shop/S_DlgDaoNotice02")
	_assert_eq(failures, "B011.upgrade_marid_1", UpgradeBomberNoticeDlg.resolve_skin_key(4, 1), "Shop/S_DlgMaridNotice02")
	_assert_eq(failures, "B011.upgrade_hoou_0", UpgradeBomberNoticeDlg.resolve_skin_key(9, 0), "Shop/S_DlgHoouNotice")
	_assert_eq(failures, "B011.upgrade_unknown_empty", UpgradeBomberNoticeDlg.resolve_skin_key(99, 0), "")

	var shop := ShopStageNew.new()
	var gate_deny: Dictionary = shop.can_purchase_item(UserInventoryMan.ITEM_TYPE_AVATAR_DECO, 20, 0)
	_assert_true(failures, "B011.shop_luxury_gate_blocks_without_upgrade", not bool(gate_deny.get("allowed", true)))

	var tls := TimeLimitShopDlg.new()
	_assert_eq(failures, "B012.timelimit_pos", TimeLimitShopDlg.DIALOG_POS, Vector2i(510, 120))
	tls.set_offers([{"item_id": 100, "price": 50}], 300)

	var cash_dlg := CashInventoryDlg.new()
	var ci := UserItem.new(777, 2001, "CashBox", UserItem.CATEGORY_CONSUME)
	cash_dlg.load_cash_items([ci])
	var claimed: UserItem = cash_dlg.claim_item(777)
	_assert_true(failures, "B012.cash_inventory_claim_by_item_sn", claimed != null and claimed.item_sn == 777)


# ------------------------------------------------------------------------------
# Stage 5: Batches 013–014 (MyInfo, Guild, Quest & Social Dialogs)
# ------------------------------------------------------------------------------
func _test_stage5_myinfo_guild_quest_social(failures: Array[String]) -> void:
	var guild_menu := GuildPopUpMenuDlg.new()
	var master_actions: Array[String] = guild_menu.open_for_member(42, 3)
	var member_actions: Array[String] = guild_menu.open_for_member(42, 1)
	_assert_true(failures, "B014.guild_popup_rank3_more_actions", master_actions.size() > member_actions.size())

	var join_admin := UserJoinAdminWnd.new()
	var pkt366: Dictionary = join_admin.decide_applicant(1001, true)
	_assert_eq(failures, "B014.user_join_admin_pkt366", pkt366.get("opcode", 0), 366)

	var user_admin := UserAdminWnd.new()
	var pkt365: Dictionary = user_admin.build_admin_packet(1, 1001)
	_assert_eq(failures, "B014.user_admin_pkt365", pkt365.get("opcode", 0), 365)


# ------------------------------------------------------------------------------
# Stage 6: Batches 015–019 (PlayMap, MapScript, 34 Modes, AI/Boss, Glyphs, Mon2 UI)
# ------------------------------------------------------------------------------
func _test_stage6_gamescreen_engine_and_mon2(failures: Array[String]) -> void:
	# Batch 015: PlayMap 13 grids 101x101 + occluded alpha/2 + camera clamp
	var pmap := PlayMap.new(25, 25)
	_assert_eq(failures, "B015.playmap_13_grids", PlayMap.GRID_LAYER_COUNT, 13)
	_assert_eq(failures, "B015.playmap_max_dim_101", PlayMap.MAX_GRID_DIM, 101)
	_assert_true(failures, "B015.playmap_set_grid_cell", pmap.set_grid_cell(12, 10, 10, 99))
	_assert_eq(failures, "B015.playmap_get_grid_cell", pmap.get_grid_cell(12, 10, 10), 99)
	_assert_eq(failures, "B015.playmap_occluded_alpha_half", PlayMap.compute_occluded_alpha(250, true), 125)
	var cam: Vector2i = pmap.update_camera_for_players(Vector2i(500, 500), Vector2i(540, 520))
	_assert_true(failures, "B015.playmap_camera_clamped_nonneg", cam.x >= 0 and cam.y >= 0)

	# Batch 016: MapScript XML factory, Sprinkler PangLand15, Airplane pkt 141 + off_C3601C
	var scr_snow: MapScript = MapScript.create_from_xml_tag("snowyfieldscript")
	_assert_true(failures, "B016.map_script_snowyfield", scr_snow != null)
	var spr: MapScript = MapScript.create_from_xml_tag("sprinklerscript")
	_assert_true(failures, "B016.map_script_sprinkler_type", spr is MapScriptSprinkler)
	spr.step(2000)
	_assert_eq(failures, "B016.sprinkler_pangland15_53_bombs", (spr as MapScriptSprinkler).spawned_bombs.size(), 53)

	var act_air := MapActionAirplane.new(10)
	var pkt141: Dictionary = act_air.trigger_airplane_packet(9)
	_assert_eq(failures, "B016.airplane_pkt_141", pkt141.get("opcode", 0), 141)
	_assert_eq(failures, "B016.airplane_clamped_3", pkt141.get("count", 0), 3)

	var plane := GOAirplaneUnknownC3601C.new(0, 120, 1, false)
	var step_air: Dictionary = plane.step_flight()
	_assert_eq(failures, "B016.airplane_speed_8", plane.pos_x, 8)
	_assert_eq(failures, "B016.airplane_drop_offset_neg119", GOAirplaneUnknownC3601C.DROP_OFFSET_Y_PX, -119)
	_assert_eq(failures, "B016.airplane_sfx_70", step_air.get("sfx", 0), 70)

	# Batch 017: GameComponent 24 cases + ComponentAddOnRevival 3500ms
	for cid in range(GameComponent.TOTAL_FACTORY_CASES):
		var comp: RefCounted = GameComponent.create_for_case(cid)
		_assert_true(failures, "B017.game_component_case_%d" % cid, comp != null)
	var rev := ComponentAddOnRevival.configure_for_mode("Survival")
	_assert_eq(failures, "B017.revival_delay_3500", ComponentAddOnRevival.REVIVAL_DELAY_MS, 3500)
	var rctx: AutoReviveContext = rev.schedule_revive(0)
	rev.step_addon(3500)
	_assert_true(failures, "B017.revival_completes_at_3500ms", rctx.revived)

	# Batch 018: MonSeasonBossHP XML Anger sentinel mutation test (987) + GONpcBasicMon freeze 5000ms + SkillContinue
	var boss := GONpcObject.new(1, "Boss", 2000, 1.5, true)
	var bhp := MonSeasonBossHP.new()
	bhp.bind_boss(boss, 987) # Mutation sentinel value
	_assert_eq(failures, "B018.boss_hp_anger_sentinel_987", bhp.anger_threshold_hp, 987)
	boss.hp = 987
	bhp.sync_from_boss()
	_assert_eq(failures, "B018.boss_hp_shake_state_3", bhp.bar_state, MonSeasonBossHP.STATE_ANGER_SHAKE)

	var mon := GONpcBasicMon.new(5)
	var frz: Dictionary = mon.freeze()
	_assert_eq(failures, "B018.mon_freeze_pkt125", frz.get("opcode", 0), 125)
	_assert_eq(failures, "B018.mon_freeze_subop24", frz.get("subop", 0), 24)
	_assert_eq(failures, "B018.mon_freeze_sfx290", frz.get("sfx", 0), 290)
	_assert_true(failures, "B018.mon_unfreezes_at_5000ms", mon.step_freeze_timer(5000))

	_assert_eq(failures, "B018.skill_continue_template", GOSkillContinueEffect.TEMPLATE_SKILL_CONTINUE, "RPG/RPG_SkillContinueEffect")

	# Batch 019: Glyphs real templates, Coin effects (24-tick, 7-coin, 3-coin), MonSeason2ResultDlg & 14 Mon2 UI
	var g_start := GOStartGlyph.new()
	_assert_eq(failures, "B019.glyph_start_real_tpl", g_start.sprite_template, "Game/Start")
	var g_combo := GOComboGlyphEffect.new()
	_assert_eq(failures, "B019.glyph_combo_real_tpl", g_combo.sprite_template, "Game/Wriggle_ImageCombo2")
	var g_kill := GOKillGlyphEffect.new()
	_assert_eq(failures, "B019.glyph_kill_real_tpl", g_kill.sprite_template, "Game/Kill_Image0")

	var coin1 := GOCoinEffect.new()
	coin1.start_parabola(Vector2i(10, 100), Vector2i(130, 100), 1)
	var mid_pos := Vector2i.ZERO
	for i in range(GOCoinEffect.PARABOLA_TOTAL_TICKS):
		var p: Vector2i = coin1.step_parabola()
		if i == 11:
			mid_pos = p
	_assert_true(failures, "B019.coin_parabola_rises_midflight", mid_pos.y < 100)
	_assert_eq(failures, "B019.coin5_burst_7", GOCoinEffect5.new().trigger_burst(Vector2i.ZERO, Vector2i(50, 50)), 7)
	_assert_eq(failures, "B019.coin3_burst_3", GOCoinEffect3UnknownC3087C.new().trigger_burst(Vector2i.ZERO, Vector2i(50, 50)), 3)

	var mon2_dlg := MonSeason2ResultDlg.new()
	mon2_dlg.apply_result({"score": 12345, "cleared": true, "rank": "S"})
	_assert_eq(failures, "B019.mon2_result_14_components", mon2_dlg.result_components.size(), 14)

	var grf := GameResultFrameUnknownC54B6C.new()
	grf.populate_result([{"slot": 0, "win": true}], 0)
	_assert_eq(failures, "B019.game_result_frame_rows", grf.result_rows.size(), 1)

	var rpg_dlg := RPGResultDlgUnknownC3E88C.new()
	rpg_dlg.set_rpg_result(true, 450)
	_assert_eq(failures, "B019.rpg_result_exp", rpg_dlg.exp_gained, 450)
