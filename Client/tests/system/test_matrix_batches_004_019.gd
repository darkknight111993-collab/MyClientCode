# @c_ref: implementation_plan.md (Batch 004..019 + all resolved unknowns across the 8 updated matrix .md files)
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
	_test_stage7_view_matrix_wiring(failures)
	return failures


# ------------------------------------------------------------------------------
# Stage 1: Batches 007 & 008 (Inventory, Privileges, Cosmetics, Icons, Emotions)
# ------------------------------------------------------------------------------
func _test_stage1_foundation_cosmetics(failures: Array[String]) -> void:
	var inv := UserInventoryMan.new()
	var dyn := UserDynamicInfo.new()
	# Resolved character ID 2 (&off_C48FF0 = "Mos")
	_assert_eq(failures, "B007.char_id_2_mos", UserInventoryMan.CHAR_ID_2_NAME, "Mos")

	# Resolved 6 client privilege IDs (0, 9, 10, 12, 13, 16) + sub_9B9693 player sub-maps
	dyn.set_privilege(UserDynamicInfo.PRIV_BYPASS_MAP_ENTRY_A, true)
	dyn.set_privilege(UserDynamicInfo.PRIV_PC_ROOM_MAP_ICON, true)
	dyn.set_privilege(UserDynamicInfo.PRIV_LUXURY_DAO, true)
	_assert_true(failures, "B007.priv_bypass_map", dyn.can_bypass_map_entry_requirements())
	_assert_eq(failures, "B007.priv9_pcroom_icon", dyn.get_authority_map_icon_path(), "Theme/PCmap_Icon")
	_assert_true(failures, "B007.char_map_ignores_255", not dyn.set_character_map_entry(0, 255, 7))
	_assert_true(failures, "B007.char_map_inserts_entry", dyn.set_character_map_entry(0, 4, 10))
	_assert_eq(failures, "B007.char_map_reads_entry", dyn.get_character_map_entry(0, 4), 10)

	inv.rebuild_effective_chars(0, dyn)
	_assert_eq(failures, "B007.priv16_dao_to_lux_dao_13", inv.get_effective_char_id(0, 0), 13)
	# Demotion sub_6962B8 when requesting unowned Sue (8) -> Bazzi (5)
	_assert_eq(failures, "B007.demote_unowned_sue", inv.resolve_demoted_char_id(0, 8), UserInventoryMan.CHAR_ID_BAZZI_FALLBACK)
	# Immutable item_state=4 protection
	var imm := UserItem.new(99, 1001, "PermanentEvent", UserItem.CATEGORY_DECO, 1, 0, 10)
	imm.item_state = ItemInfo.STATE_IMMUTABLE
	imm.extend_days(30)
	_assert_eq(failures, "B007.immutable_item_not_extended", imm.remaining_days, 10)

	# GOAvatar compatibility sub_970BBC + resolved BomberAttr[5]='C06' -> A06_30_0001 / A06_30_0010
	_assert_true(failures, "B008.compat_base_bazzi_on_super_bazzi", GOAvatar.is_avatar_group_compatible(5, 14))
	_assert_true(failures, "B008.incompat_lux_dao_on_base_dao", not GOAvatar.is_avatar_group_compatible(13, 0))
	var av5 := GOAvatar.new()
	av5.set_character_prefix("Character/C06", 5)
	_assert_true(failures, "B008.char5_default_A06_30_0001", av5.resolve_composite_layers().has("AvatarDeco/A06_30_0001"))
	var av14 := GOAvatar.new()
	av14.set_character_prefix("Character/C17", 14)
	_assert_true(failures, "B008.char14_default_A06_30_0010", av14.resolve_composite_layers().has("AvatarDeco/A06_30_0010"))
	var excl_full: Dictionary = GOAvatar.get_mutual_exclusion_targets(UserInventoryMan.ITEM_TYPE_AVATAR_DECO, GOAvatar.SLOT_SET_FULL)
	_assert_true(failures, "B008.mutual_excl_full_clears_avatar_and_chardeco", not (excl_full.get("avatar_slots", []) as Array).is_empty())

	# Resolved dword_C4890C default variant table [5,6,2,2,6,0,1,3,0,0]
	_assert_eq(failures, "B008.variant_c4890c_char0", GOCharDecorator.get_default_variant_for_char(0), 5)
	_assert_eq(failures, "B008.variant_c4890c_char4", GOCharDecorator.get_default_variant_for_char(4), 6)
	_assert_eq(failures, "B008.variant_c4890c_char7", GOCharDecorator.get_default_variant_for_char(7), 3)
	_assert_eq(failures, "B008.variant_suffix_neg1", GOCharDecorator.format_variant_suffix(-1), "")
	_assert_eq(failures, "B008.variant_suffix_5", GOCharDecorator.format_variant_suffix(5), "/5")

	# Resolved IconMan off_E48018 8 emotion fallback icons ('A'..'H')
	_assert_eq(failures, "B008.icon_off_e48018_A", IconMan.get_emotion_fallback_icon("A"), "Shop/EmotSmile")
	_assert_eq(failures, "B008.icon_off_e48018_H", IconMan.get_emotion_fallback_icon("H"), "Shop/EmotSpecial")

	# FxImageLib ladder + disk typo aliases
	_assert_eq(failures, "B008.fx_small_ld", FxImageLib.get_ladder_icon_path(false), "fx/Ladder/Small_LD")
	_assert_eq(failures, "B008.fx_big_ld", FxImageLib.get_ladder_icon_path(true), "fx/Ladder/Big_LD")
	var fxlib := FxImageLib.new()
	_assert_eq(
		failures,
		"B008.fx_typo_alias_staitc",
		fxlib.resolve_path("charte/AvatarDeco/A10_60_0009_0LayerStatic"),
		"charte/AvatarDeco/A10_60_0009_0LayerStaitc"
	)

	# EmotionMan UNK_03 (8 slots in VN) + UNK_06 (Super Bazzi 14 -> 5, Super Sue 15 -> 8) + EmotionH041
	var em := EmotionMan.new()
	_assert_eq(failures, "B008.emotion_vn_8_slots", em.get_slot_count(), 8)
	_assert_eq(failures, "B008.emotion_ui_remap_lux_dao", EmotionMan.remap_char_id_for_ui(13), 0)
	_assert_eq(failures, "B008.emotion_render_remap_12", EmotionMan.remap_char_id_for_render(12), 6)
	_assert_eq(failures, "B008.emotion_render_remap_13", EmotionMan.remap_char_id_for_render(13), 0)
	_assert_eq(failures, "B008.emotion_unk06_super_bazzi", EmotionMan.resolve_emotion_item_char_id(14), 5)
	_assert_eq(failures, "B008.emotion_unk06_super_sue", EmotionMan.resolve_emotion_item_char_id(15), 8)
	_assert_eq(failures, "B008.emotion_h041_sound", EmotionMan.format_emotion_sound_path(41), "Wave/Emotion041")
	_assert_eq(failures, "B008.emotion_shop_cat_0", EmotionMan.get_shop_category_key(0), "Shop/EmotSmile")
	_assert_eq(failures, "B008.emotion_shop_cat_7", EmotionMan.get_shop_category_key(7), "Shop/EmotSpecial")
	_assert_eq(failures, "B008.emotion_shop_icon_h041", EmotionMan.format_shop_icon_path(7, 41), "Icon/Emotion_H041Icon")
	var ew := EmotionWnd.new(em)
	_assert_eq(failures, "B008.emotion_wnd_no_emote", ew.can_open_slot_popup(0, 0, true).get("error_key", ""), "NoEmotion")
	_assert_eq(failures, "B008.emotion_wnd_no_couple", ew.can_open_slot_popup(7, 1, false).get("error_key", ""), "NotHaveCouple")
	_assert_eq(failures, "B008.emotion_wnd_slot5_pos", EmotionWnd.get_slot_label_pos(5), Vector2i(364, 333))
	var ep := EmotionPopupDlg.new()
	ep.total_items = 19
	ep.set_page_offset(11)
	_assert_eq(failures, "B008.emotion_popup_page_snap", ep.page_offset, 9)
	_assert_true(failures, "B008.emotion_popup_can_right", ep.can_page_right())
	var bad_kw: Dictionary = ep.confirm_keyword("bad", func(_s: String) -> bool: return false)
	_assert_eq(failures, "B008.emotion_popup_curse", bad_kw.get("error_key", ""), "CurseWarnMsg")
	var ok_kw: Dictionary = ep.confirm_keyword("hi", func(_s: String) -> bool: return true)
	_assert_eq(failures, "B008.emotion_popup_pkt274", int((ok_kw.get("packet", {}) as Dictionary).get("opcode", 0)), 274)
	_assert_eq(failures, "B008.emotion_leave_couple_slot7", int(EmotionPopupDlg.build_clear_couple_packet(0).get("slot_idx", -1)), 7)
	var ae := GameSlotAutoEmotion.new()
	_assert_eq(failures, "B008.auto_emote_cycle", ae.schedule_next_cycle(100), 266)
	_assert_eq(failures, "B008.auto_emote_pkt25", int(GameSlotAutoEmotion.build_chat_emotion_packet(1, "hi").get("opcode", 0)), 25)
	_assert_true(failures, "B008.auto_emote_pkt25_reject_slot2", GameSlotAutoEmotion.build_chat_emotion_packet(2, "hi").is_empty())


# ------------------------------------------------------------------------------
# Stage 2: Batches 004–006 (Bomber Tree, Factory 27 cases, GOFieldItem .rdata, Transforms)
# ------------------------------------------------------------------------------
func _test_stage2_bomber_tree(failures: Array[String]) -> void:
	_assert_eq(failures, "B004.sub_40176c_vn_zero", BomberFactory.SUB_40176C_VN_VALUE, 0)
	for case_id in range(BomberFactory.TOTAL_FACTORY_CASES):
		var b: GOBomber = BomberFactory.create_bomber_by_type(case_id, null, true)
		_assert_true(failures, "B004.factory_case_%d" % case_id, b != null)
		if b != null and b.has_method("dispose"):
			b.call("dispose")
	var npc := GOLobbySquareQuestNpc.new(201, "Guide")
	_assert_true(failures, "B004.quest_npc_extends_lobby_square_bomber", npc is GOLobbySquareBomber)
	npc.register_quest(77)
	_assert_true(failures, "B004.quest_npc_register_quest", npc.npc_quest_ids.has(77))
	npc.dispose()

	# Resolved GOFieldItem .rdata tables (dbl_C34088, byte_E2E8E8, byte_E2E8C4, dword_E2E810, dbl_E2E910)
	var fi := GOFieldItem.new()
	_assert_true(failures, "B005.field_item_held_scale_055", is_equal_approx(GOFieldItem.HELD_SCALE, 0.55))
	fi.start_absorb(2, "Item/Test")
	_assert_true(failures, "B005.field_item_kind2_f0_behind", fi.is_drawn_behind_body())
	_assert_eq(failures, "B005.field_item_kind2_f0_xoff", fi.get_draw_x_offset(), 12)
	for _s in range(7):
		fi.step_absorb()
	_assert_true(failures, "B005.field_item_kind2_f7_front", not fi.is_drawn_behind_body())
	_assert_eq(failures, "B005.field_item_kind2_f7_blit0", fi.get_blit_mode(), 0)
	_assert_eq(failures, "B005.field_item_kind2_f7_xoff27", fi.get_draw_x_offset(), 27)
	_assert_true(failures, "B005.field_item_f7_scale_1", is_equal_approx(fi.get_draw_scale(), 1.0))

	# Resolved MI vtables on IAbilityObject
	_assert_eq(failures, "B004.mi_vtable_cgobomber", IAbilityObject.MI_VTABLE_CGOBOMBER_ADDR, 0x00C349EC)
	_assert_eq(failures, "B004.mi_vtable_ieventlistener", IAbilityObject.MI_VTABLE_IEVENT_LISTENER_ADDR, 0x00C356D4)

	# Resolved CGOBomber::vtable+392 (is_hedgehog_form_active)
	var base_b := GOBomber.new()
	_assert_true(failures, "B005.base_bomber_vtable392_false", not base_b.is_hedgehog_form_active())
	var hh := GOHedgehogBomber.new()
	hh.set_hedgehog_transformed(true)
	_assert_true(failures, "B005.hedgehog_vtable392_true", hh.is_hedgehog_form_active())
	_assert_true(failures, "B005.hedgehog_hides_costumes", hh.should_hide_costumes())
	hh.set_hedgehog_transformed(false)
	_assert_true(failures, "B005.hedgehog_vtable392_false", not hh.is_hedgehog_form_active())
	_assert_true(failures, "B005.hedgehog_reset_restores_costumes", not hh.should_hide_costumes())
	hh.dispose()

	var zb := GOZombieBomber.new()
	zb.set_role_state(1)
	_assert_eq(failures, "B005.zombie_char_id", GOZombieBomber.ZOMBIE_CHAR_ID, 41)
	_assert_true(failures, "B005.zombie_hides_costumes", zb.should_hide_costumes())

	var ib := GOIamBossBomber.new()
	ib.set_role_state(2) # ROLE_IAM_BOSS (index 0=HUMAN, 1=INFECTEE, 2=IAM_BOSS, 3=SEED_IAM_BOSS)
	_assert_eq(failures, "B005.iamboss_char_id", GOIamBossBomber.IAM_BOSS_CHAR_ID, 42)
	_assert_true(failures, "B005.iamboss_hides_costumes", ib.should_hide_costumes())

	_assert_eq(
		failures,
		"B005.sanitize_extension_shadow",
		BomberFactory.sanitize_extension_shadow_path("Effect/GourdBottleEffect "),
		"Effect/GourdBottleEffect"
	)
	_assert_eq(failures, "B005.painters_order_10_layers", BomberFactory.PAINTERS_ORDER_10_LAYERS.size(), 10)


# ------------------------------------------------------------------------------
# Stage 3: Batches 009–010 (GameSlot 4-Pass, dword_E3CA38/3C, Fanfare, Shared Core)
# ------------------------------------------------------------------------------
func _test_stage3_gameslot_and_shared_core(failures: Array[String]) -> void:
	var gs := GameSlot.new(0)
	_assert_eq(failures, "B009.slot_size", GameSlot.SLOT_SIZE, Vector2i(98, 98))
	_assert_eq(failures, "B009.pos_pet_unclipped", GameSlot.POS_PET_OUTSIDE_CLIP, Vector2i(-8, 95))
	_assert_eq(failures, "B009.couple_ring_sprite", GameSlot.COUPLE_RING_SPRITE, "Item/ItemCoupleRing_S")
	_assert_eq(failures, "B009.id_slot_level_icon_off84", GameSlot.ID_SLOT_LEVEL_ICON_EFFECTOR_OFFSET, 84)
	_assert_eq(failures, "B009.chatting_12_slots", GameSlot.CHATTING_STAGE_SLOT_POSITIONS_E3CA38_3C.size(), 12)
	_assert_eq(failures, "B009.chatting_slot0_pos", GameSlot.CHATTING_STAGE_SLOT_POSITIONS_E3CA38_3C[0], Vector2i(36, 82))
	_assert_eq(failures, "B009.chatting_slot11_pos", GameSlot.CHATTING_STAGE_SLOT_POSITIONS_E3CA38_3C[11], Vector2i(666, 231))
	var passes: Array[Dictionary] = gs.build_render_passes()
	_assert_eq(failures, "B009.four_render_passes", passes.size(), 4)

	var fanfare := GOFanfareActor.new()
	_assert_eq(failures, "B009.fanfare014_audio_skipped", GOFanfareActor.format_sound_path(14), "")
	_assert_eq(failures, "B009.fanfare001_audio_ok", GOFanfareActor.format_sound_path(1), "emote/Wave/Fanfare001")
	_assert_eq(failures, "B009.fanfare_obj_table", GOFanfareActor.format_object_table_path(1), "ObjectTable/Fanfare001")
	_assert_true(failures, "B009.fanfare_play", fanfare.play(1, 10) and fanfare.is_playing())
	_assert_true(failures, "B009.fanfare_out_of_range_neg2", not fanfare.play(-2, 10))
	_assert_true(failures, "B009.fanfare_out_of_range_999", not fanfare.play(999, 10))
	_assert_true(failures, "B009.fanfare_silent_preview", fanfare.play(1, 1, true, false) and fanfare.sound_path == "")
	_assert_true(failures, "B009.fanfare_loop_stays_active", fanfare.step_tick() and fanfare.active)
	_assert_true(failures, "B009.fanfare_stop_neg1", fanfare.play(-1) and not fanfare.is_playing())
	var gs_auto := GameSlot.new(0)
	gs_auto.queue_pending_fanfare(1)
	gs_auto.step_actors_tick(17, 256)
	_assert_true(failures, "B009.fanfare_auto_skip_rpg", not gs_auto.fanfare_actor.is_playing())
	gs_auto.step_actors_tick(0, 127)
	_assert_true(failures, "B009.fanfare_auto_skip_alpha", not gs_auto.fanfare_actor.is_playing())
	gs_auto.step_actors_tick(0, 128)
	_assert_true(failures, "B009.fanfare_auto_fires_128", gs_auto.fanfare_actor.is_playing())

	# Resolved UNK_01 CBomberAttr offsets & color cycle % 13
	_assert_eq(failures, "B010.unk01_portrait_336", AvatarContextMyInfo.format_bomber_attr_sprite("C06", 336), "Character/C06_Portrait")
	_assert_eq(failures, "B010.unk01_prepare_208", AvatarContextMyInfo.format_bomber_attr_sprite("C06", 208), "Prepare/C06")
	var ctx_mi := AvatarContextMyInfo.new(0)
	_assert_eq(failures, "B010.color_cycle_step1", ctx_mi.cycle_team_color(0, 1), 1)
	_assert_eq(failures, "B010.color_cycle_mod13", ctx_mi.cycle_team_color(0, 12), 0)

	# Resolved UNK_04 UserMarket/UM_IconSale & alpha=107 vs Emotion alpha=255
	_assert_eq(failures, "B010.unk04_um_icon_sale", SlotViewerStrategyAvatar.ICON_USERMARKET_SALE, "UserMarket/UM_IconSale")
	var strat_av := SlotViewerStrategyAvatar.new()
	var lux_item := UserItem.new(1, 500, "LuxHat", UserItem.CATEGORY_AVATAR)
	lux_item.item_type = UserInventoryMan.ITEM_TYPE_AVATAR_DECO
	lux_item.item_char_id = 13 # Luxury Dao
	var res_av: Dictionary = strat_av.evaluate_item(lux_item, 0) # Base Dao
	_assert_eq(failures, "B010.avatar_strategy_dim_107", res_av.get("alpha", -1), 107)

	var strat_em := SlotViewerStrategyEmotion.new()
	var lux_em := UserItem.new(2, 600, "DaoSmile", UserItem.CATEGORY_DECO)
	lux_em.item_type = UserInventoryMan.ITEM_TYPE_EMOTION
	lux_em.item_char_id = 13
	var res_em: Dictionary = strat_em.evaluate_item(lux_em, 0)
	_assert_eq(failures, "B010.emotion_strategy_remapped_255", res_em.get("alpha", -1), 255)
	var neg_em := UserItem.new(3, 601, "InvalidCharEmote", UserItem.CATEGORY_DECO)
	neg_em.item_type = UserInventoryMan.ITEM_TYPE_EMOTION
	neg_em.item_char_id = -1
	_assert_eq(failures, "B010.emotion_strategy_neg_char_dim_107", strat_em.evaluate_item(neg_em, 0).get("alpha", -1), 107)


# ------------------------------------------------------------------------------
# Stage 4: Batches 011–012 (Shop, dword_E44F18/1C, TimeLimitShop, KR Refund)
# ------------------------------------------------------------------------------
func _test_stage4_shop_markets_coupons(failures: Array[String]) -> void:
	# Resolved UNK_07 exact sub_63E895 5 chars / 7 real paths (only 8 & 9 branch on a3)
	_assert_eq(failures, "B011.upgrade_dao", UpgradeBomberNoticeDlg.resolve_skin_key(0, 1), "fx/Shop/S_DlgDaoNotice")
	_assert_eq(failures, "B011.upgrade_marid", UpgradeBomberNoticeDlg.resolve_skin_key(4, 1), "fx/Shop/S_DlgMaridNotice")
	_assert_eq(failures, "B011.upgrade_kephi", UpgradeBomberNoticeDlg.resolve_skin_key(7, 0), "fx/Shop/S_DlgKephiNotice")
	_assert_eq(failures, "B011.upgrade_sue_0", UpgradeBomberNoticeDlg.resolve_skin_key(8, 0), "fx/Dialog/S_DlgSueNotice")
	_assert_eq(failures, "B011.upgrade_sue_1", UpgradeBomberNoticeDlg.resolve_skin_key(8, 1), "fx/Dialog/S_DlgSueNotice02")
	_assert_eq(failures, "B011.upgrade_hoou_0", UpgradeBomberNoticeDlg.resolve_skin_key(9, 0), "fx/Dialog/S_DlgHooUNotice")
	_assert_eq(failures, "B011.upgrade_hoou_1", UpgradeBomberNoticeDlg.resolve_skin_key(9, 1), "fx/Dialog/S_DlgHooUNotice02")
	_assert_eq(failures, "B011.upgrade_unknown_empty", UpgradeBomberNoticeDlg.resolve_skin_key(99, 0), "")

	# Resolved ShopStageNew dword_E44F18/1C 10 catalog slots
	var s0: Dictionary = ShopStageNew.get_catalog_slot_layout(0)
	var s9: Dictionary = ShopStageNew.get_catalog_slot_layout(9)
	_assert_eq(failures, "B011.shop_slot0_pos", s0.get("pos", Vector2i.ZERO), Vector2i(33, 295))
	_assert_eq(failures, "B011.shop_slot0_btn", s0.get("buy_button_id", 0), 5750)
	_assert_eq(failures, "B011.shop_slot9_pos", s9.get("pos", Vector2i.ZERO), Vector2i(367, 407))
	_assert_eq(failures, "B011.shop_slot9_btn", s9.get("buy_button_id", 0), 5759)

	var shop := ShopStageNew.new()
	var gate_deny: Dictionary = shop.can_purchase_item(UserInventoryMan.ITEM_TYPE_AVATAR_DECO, 13, 0)
	_assert_true(failures, "B011.shop_luxury_gate_blocks_without_upgrade", not bool(gate_deny.get("ok", true)))

	var tls := TimeLimitShopDlg.new()
	_assert_eq(failures, "B012.timelimit_id_slot_pos", TimeLimitShopDlg.POS_ID_SLOT, Vector2i(488, 93))
	_assert_eq(failures, "B012.timelimit_game_slot_pos", TimeLimitShopDlg.POS_GAME_SLOT, Vector2i(510, 120))
	tls.set_offers([{"item_id": 100, "price": 50}], 300)

	# Resolved 5 KR Refund .rdata paths
	var r_move := RefundDlg.new(55, 100, true)
	var r_cancel := RefundDlg.new(56, 100, false)
	_assert_eq(failures, "B012.refund_move_sprite", r_move.get_dialog_sprite_path(), "MyInfo/MP_DigItemMove")
	_assert_eq(failures, "B012.refund_cancel_sprite", r_cancel.get_dialog_sprite_path(), "MyInfo/MP_DigSubscription-cancel")
	_assert_eq(failures, "B012.refund_bt_pickup", RefundDlg.SPRITE_BT_ITEM_MOVE, "MyInfo/MP_BtItemMove")
	_assert_eq(failures, "B012.refund_bt_cancel", RefundDlg.SPRITE_BT_SUBSCRIPTION_CANCEL, "MyInfo/MP_BtSubscription-cancel")

	var cash_dlg := CashInventoryDlg.new()
	_assert_eq(failures, "B012.cash_outbox_sprite", CashInventoryDlg.SPRITE_DLG_OUTBOX, "MyInfo/MP_DigOutbox")
	var ci := UserItem.new(777, 2001, "CashBox", UserItem.CATEGORY_CONSUME)
	cash_dlg.load_cash_items([ci])
	var claimed: UserItem = cash_dlg.claim_item(777)
	_assert_true(failures, "B012.cash_inventory_claim_by_item_sn", claimed != null and claimed.item_sn == 777)


# ------------------------------------------------------------------------------
# Stage 5: Batches 013–014 (MyInfo 4x3 paper-doll, Season, Guild pkt 365/366)
# ------------------------------------------------------------------------------
func _test_stage5_myinfo_guild_quest_social(failures: Array[String]) -> void:
	# Resolved MyPageCharaWnd 4x3 paper-doll layout
	var c0: Dictionary = MyPageCharaWnd.get_slot_binding(0)
	var c4: Dictionary = MyPageCharaWnd.get_slot_binding(4)
	var c11: Dictionary = MyPageCharaWnd.get_slot_binding(11)
	_assert_eq(failures, "B013.mypage_cell0_pos", c0.get("pos", Vector2i.ZERO), Vector2i(253, 118))
	_assert_eq(failures, "B013.mypage_cell4_label", c4.get("label_key", ""), "MP_CharSlot04")
	_assert_eq(failures, "B013.mypage_cell11_no_label", c11.get("label_key", "x"), "")

	# Resolved SeasonLadderWnd VN vs KR sprites, SeasonWinningWnd active/inactive & EtcAdminWnd VN bg
	_assert_eq(failures, "B013.season_ladder_bg_vn", SeasonLadderWnd.get_background_sprite(false), "MyInfo/MP_BackLadderSn")
	_assert_eq(failures, "B013.season_ladder_bg_kr_noseason", SeasonLadderWnd.get_background_sprite(true, false), "MyInfo/MP_BackLadderSnKoreaNoSeason")
	_assert_eq(failures, "B013.season_win_bg_active", SeasonWinningWnd.get_background_sprite(true), "MyInfo/MP_BackWinnigSeason")
	_assert_eq(failures, "B013.season_win_bg_inactive", SeasonWinningWnd.get_background_sprite(false), "MyInfo/MP_BackWinnigSeasonOff")
	_assert_eq(failures, "B014.etc_admin_bg_vn", EtcAdminWnd.BG_SPRITE_VN, "MyInfo/MP_Back_GuildControl-etc")

	var guild_menu := GuildPopUpMenuDlg.new()
	var master_actions: Array[String] = guild_menu.open_for_member(42, 3)
	var member_actions: Array[String] = guild_menu.open_for_member(42, 1)
	_assert_true(failures, "B014.guild_popup_rank3_more_actions", master_actions.size() > member_actions.size())

	# Resolved pkt 366 approval/reject 1:1 buttons
	var join_admin := UserJoinAdminWnd.new()
	var pkt366_ok: Dictionary = join_admin.decide_applicant(1001, true)
	var pkt366_no: Dictionary = join_admin.decide_applicant(1002, false)
	_assert_eq(failures, "B014.user_join_admin_pkt366", pkt366_ok.get("opcode", 0), 366)
	_assert_eq(failures, "B014.pkt366_approve_btn_2000", pkt366_ok.get("button_id", 0), 2000)
	_assert_eq(failures, "B014.pkt366_approve_sprite", pkt366_ok.get("sprite", ""), "MyInfo/MP_BtGuildControl-approval")
	_assert_eq(failures, "B014.pkt366_reject_btn_2001", pkt366_no.get("button_id", 0), 2001)
	_assert_eq(failures, "B014.pkt366_reject_sprite", pkt366_no.get("sprite", ""), "MyInfo/MP_BtGuildControl-reject")

	# Resolved pkt 365 GuildNoticeDlg button sprites
	_assert_eq(failures, "B014.pkt365_btn_4001", GuildNoticeDlg.get_button_sprite(4001), "MyInfo/MP_BtGuildnotice_update")
	_assert_eq(failures, "B014.pkt365_btn_4002", GuildNoticeDlg.get_button_sprite(4002), "MyInfo/MP_BtGuildnotice_reload")
	_assert_eq(failures, "B014.pkt365_btn_4003", GuildNoticeDlg.get_button_sprite(4003), "MyInfo/MP_BtGuildnotice_del")

	var user_admin := UserAdminWnd.new()
	var pkt365: Dictionary = user_admin.build_admin_packet(1, 1001)
	_assert_eq(failures, "B014.user_admin_pkt365", pkt365.get("opcode", 0), 365)


# ------------------------------------------------------------------------------
# Stage 6: Batches 015–019 (PlayMap, MapScript, 24 C++ Modes, AI/Boss, RTTI, Mon2)
# ------------------------------------------------------------------------------
func _test_stage6_gamescreen_engine_and_mon2(failures: Array[String]) -> void:
	# Batch 015: PlayMap resolved LoadMap/PlayMapBGM/sub_5CA183 + 13 grids 101x101
	var pmap := PlayMap.new(25, 25)
	_assert_eq(failures, "B015.playmap_13_grids", PlayMap.GRID_LAYER_COUNT, 13)
	_assert_eq(failures, "B015.playmap_max_dim_101", PlayMap.MAX_GRID_DIM, 101)
	_assert_eq(failures, "B015.playmap_bgm_xmas", PlayMap.format_map_bgm_path("Xmas", 2), "Mp3/Carol02")
	_assert_eq(failures, "B015.playmap_bgm_event", PlayMap.format_map_bgm_path("Event"), "Mp3/EventBgm")
	_assert_eq(failures, "B015.sub_5ca183_kind1", PlayMap.evaluate_impassable_gate_sub_5ca183(1, 7, 9), 7)
	_assert_eq(failures, "B015.sub_5ca183_kind3", PlayMap.evaluate_impassable_gate_sub_5ca183(3, 7, 9), 9)
	_assert_eq(failures, "B015.sub_5ca183_kind5", PlayMap.evaluate_impassable_gate_sub_5ca183(5), 1)
	_assert_eq(failures, "B015.sub_5ca183_kind2", PlayMap.evaluate_impassable_gate_sub_5ca183(2), 0)
	_assert_true(failures, "B015.playmap_set_grid_cell", pmap.set_grid_cell(12, 10, 10, 99))
	_assert_eq(failures, "B015.playmap_get_grid_cell", pmap.get_grid_cell(12, 10, 10), 99)
	_assert_eq(failures, "B015.playmap_occluded_alpha_half", PlayMap.compute_occluded_alpha(250, true), 125)
	var cam: Vector2i = pmap.update_camera_for_players(Vector2i(500, 500), Vector2i(540, 520))
	_assert_true(failures, "B015.playmap_camera_clamped_nonneg", cam.x >= 0 and cam.y >= 0)

	# Batch 016: MapScript resolved TutorialScript (null) + 733 XML + GOItemBird + AirPlaneEvent pkt 196
	_assert_true(failures, "B016.map_script_tutorial_no_factory", MapScript.create_from_xml_tag("TutorialScript") == null)
	_assert_eq(failures, "B016.map_script_733_total", MapScript.TOTAL_DISK_SCRIPT_XML_COUNT, 733)
	var scr_snow: MapScript = MapScript.create_from_xml_tag("snowyfieldscript")
	_assert_true(failures, "B016.map_script_snowyfield", scr_snow != null)
	var spr: MapScript = MapScript.create_from_xml_tag("sprinklerscript")
	_assert_true(failures, "B016.map_script_sprinkler_type", spr is MapScriptSprinkler)
	spr.step(2000)
	_assert_true(failures, "B016.sprinkler_pangland15_triggered", (spr as MapScriptSprinkler).triggered)
	_assert_eq(failures, "B016.sprinkler_pangland15_53_bombs", (spr as MapScriptSprinkler).bomb_count, 53)

	var act_air := MapActionAirplane.new(10)
	var pkt141: Dictionary = act_air.trigger_airplane_packet(9)
	_assert_eq(failures, "B016.airplane_pkt_141", pkt141.get("opcode", 0), 141)
	_assert_eq(failures, "B016.airplane_clamped_3", pkt141.get("count", 0), 3)

	_assert_eq(failures, "B016.pkt196_sec_to_ms", AirPlaneEvent.normalize_pkt_196_duration_ms(15), 15000)
	_assert_eq(failures, "B016.pkt196_ms_passthrough", AirPlaneEvent.normalize_pkt_196_duration_ms(2500), 2500)
	var bird := GOItemBird.new(0, 120, 1, false)
	var alias_plane := GOAirplaneUnknownC3601C.new(0, 120, 1, false)
	_assert_true(failures, "B016.airplane_alias_is_go_item_bird", alias_plane is GOItemBird)
	bird.step_flight()
	_assert_eq(failures, "B016.bird_speed_8", bird.pos_x, 8)
	_assert_eq(failures, "B016.bird_drop_offset_neg119", GOItemBird.DROP_OFFSET_Y_PX, -119)
	_assert_eq(failures, "B016.bird_init_sfx_70", bird.last_played_sfx_ids[0], 70)

	# Batch 017: GameComponent exact 24 C++ cases (incl. resolved 16/32 AIBattle, 26 FighterOfLegend, 33 SnowBear)
	for cid: int in GameComponent.RESOLVED_CPP_CASE_IDS:
		var comp: RefCounted = GameComponent.create_for_case(cid)
		_assert_true(failures, "B017.game_component_cpp_case_%d" % cid, comp != null)
	_assert_true(failures, "B017.case_16_ai_battle", GameComponent.create_for_case(16) is AIBattleComponent)
	_assert_true(failures, "B017.case_32_ai_battle", GameComponent.create_for_case(32) is AIBattleComponent)
	_assert_true(failures, "B017.case_26_fighter_of_legend", GameComponent.create_for_case(26) is FighterOfLegendComponent)
	_assert_true(failures, "B017.case_33_snow_bear", GameComponent.create_for_case(33) is SnowBearComponent)

	var rev := ComponentAddOnRevival.configure_for_mode("stageclear")
	_assert_eq(failures, "B017.revival_delay_3500", ComponentAddOnRevival.REVIVAL_DELAY_MS, 3500)
	_assert_true(failures, "B017.revival_strict_gt_3500", not rev.is_revive_elapsed_at_tick(116, 0)) # 3480ms <= 3500ms
	_assert_true(failures, "B017.revival_strict_gt_3510", rev.is_revive_elapsed_at_tick(117, 0)) # 3510ms > 3500ms
	var rctx: AutoReviveContext = rev.schedule_revive(0)
	rev.step_addon(3500)
	_assert_true(failures, "B017.revival_completes_at_3500ms", rctx != null and rctx.completed)

	# Batch 018: IAIAbleObject bitmask, MonSeasonBossHP XML Anger ratios + sentinel 987, GONpcBasicMon 21 subcodes
	var ai_bits: Dictionary = IAIAbleObject.decode_ai_action_bits(0x3035)
	_assert_eq(failures, "B018.ai_bits_dir", ai_bits.get("dir_bits", -1), 5)
	_assert_true(failures, "B018.ai_bits_bomb", bool(ai_bits.get("place_bomb", false)))
	_assert_true(failures, "B018.ai_bits_lock", bool(ai_bits.get("locked", false)))

	_assert_true(failures, "B018.boss_anger_golem_020", is_equal_approx(MonSeasonBossHP.get_xml_anger_ratio("MonGolem"), 0.20))
	_assert_true(failures, "B018.boss_anger_octo_003", is_equal_approx(MonSeasonBossHP.get_xml_anger_ratio("MonOcto"), 0.03))
	_assert_true(failures, "B018.boss_anger_ghost_008", is_equal_approx(MonSeasonBossHP.get_xml_anger_ratio("MonGhost"), 0.08))
	var boss := GONpcObject.new(1, "Boss", 2000, 1.5, true)
	boss.hp = 2000
	boss.set_valid(true)
	var bhp := MonSeasonBossHP.new()
	bhp.bind_boss(boss, 987) # Mutation sentinel value
	_assert_eq(failures, "B018.boss_hp_anger_sentinel_987", bhp.anger_hp_threshold, 987)
	boss.hp = 987
	bhp.sync_from_boss()
	_assert_eq(failures, "B018.boss_hp_equal_anger_stays_active", bhp.ui_state, MonSeasonBossHP.STATE_ACTIVE)
	boss.hp = 986
	bhp.sync_from_boss()
	_assert_eq(failures, "B018.boss_hp_shake_state_3", bhp.ui_state, MonSeasonBossHP.STATE_ANGER_SHAKE)

	_assert_eq(failures, "B018.pattern_21_subcodes", PatternHandler.SUBCODE_V3_TABLE.size(), 21)
	_assert_eq(failures, "B018.mon_attack_vtable_480", GONpcBasicMon.compute_attack_anim_state(480, 2), 13)
	_assert_eq(failures, "B018.mon_attack_vtable_500", GONpcBasicMon.compute_attack_anim_state(500, 2), 31)
	var mon := GONpcBasicMon.new(5)
	var sub3: Dictionary = mon.handle_pattern_subcode(3)
	_assert_true(failures, "B018.mon_subcode3_known", bool(sub3.get("known", false)))
	_assert_eq(failures, "B018.mon_subcode3_hitflash_16", mon.hit_flash_ticks, 16)
	var frz: Dictionary = mon.freeze()
	_assert_eq(failures, "B018.mon_freeze_pkt125", frz.get("opcode", 0), 125)
	_assert_eq(failures, "B018.mon_freeze_subop24", frz.get("subop", 0), 24)
	_assert_eq(failures, "B018.mon_freeze_sfx290", frz.get("sfx_id", 0), 290)
	_assert_true(failures, "B018.mon_unfreezes_at_5000ms", mon.step_freeze_timer(5000))

	_assert_eq(failures, "B018.skill_continue_template", GOSkillContinueEffect.TEMPLATE_SKILL_CONTINUE, "RPG/RPG_SkillContinueEffect")

	# Batch 019: Glyphs, Coins, Resolved RTTI (GOCoinEffect3, GameResultDocument, RPGGameResultDlg), Assets
	var g_start := GOStartGlyph.new()
	_assert_eq(failures, "B019.glyph_start_real_tpl", g_start.template_name, "Game/Start")
	var g_combo := GOComboGlyphEffect.new()
	_assert_eq(failures, "B019.glyph_combo_real_tpl", g_combo.template_name, "Game/Wriggle_ImageCombo2")
	var g_kill := GOKillGlyphEffect.new()
	_assert_eq(failures, "B019.glyph_kill_real_tpl", g_kill.template_name, "Game/Kill_Image0")

	var coin1 := GOCoinEffect.new()
	coin1.start_parabola(Vector2i(10, 100), Vector2i(130, 100), 1)
	var mid_pos := Vector2i.ZERO
	for i in range(GOCoinEffect.PARABOLA_TOTAL_TICKS):
		var p: Vector2i = coin1.step_parabola()
		if i == 11:
			mid_pos = p
	_assert_true(failures, "B019.coin_parabola_rises_midflight", mid_pos.y < 100)
	_assert_eq(failures, "B019.coin5_burst_7", GOCoinEffect5.new().trigger_burst(Vector2i.ZERO, Vector2i(50, 50)), 7)
	var c3 := GOCoinEffect3.new()
	_assert_eq(failures, "B019.coin3_burst_3", c3.trigger_burst(Vector2i.ZERO, Vector2i(50, 50)), 3)
	_assert_true(failures, "B019.coin3_alias_extends_resolved", GOCoinEffect3UnknownC3087C.new() is GOCoinEffect3)

	var mon2_dlg := MonSeason2ResultDlg.new()
	mon2_dlg.apply_result({"score": 12345, "cleared": true, "rank": "S"})
	_assert_eq(failures, "B019.mon2_result_13_components", mon2_dlg.components.size(), 13)
	_assert_true(failures, "B019.mon2_result_has_portrait", mon2_dlg.portrait_wnd != null)
	_assert_eq(failures, "B019.mon2_bg0_sprite", MonSeason2ResultDlg.BG_SPRITE_0, "MonsterSeason2/UI_Mon2Result_BG0")

	var grd := GameResultDocument.new()
	grd.populate_result([{"slot": 0, "win": true}], 0)
	_assert_eq(failures, "B019.game_result_doc_rows", grd.player_rows.size(), 1)
	_assert_true(failures, "B019.game_result_alias_extends_doc", GameResultFrameUnknownC54B6C.new() is GameResultDocument)

	var rpg_dlg := RPGGameResultDlg.new()
	rpg_dlg.set_rpg_result(true, 450)
	_assert_eq(failures, "B019.rpg_result_exp", rpg_dlg.reward_exp, 450)
	_assert_true(failures, "B019.rpg_result_alias_extends_dlg", RPGResultDlgUnknownC3E88C.new() is RPGGameResultDlg)

	# Resolved game_unknown_16, 17, 18 asset & CWnd strings
	_assert_eq(failures, "B019.dark_hero_resolved_sprite", GOResurrectionCardEffect.DARK_EVENT_REWARD_SPRITE, "Item/DarkEventRewardEffect")
	_assert_eq(failures, "B019.go_id_tag_couple_match", GOIdTag.COUPLE_MATCH_ICON_SPRITE, "Game/IconCoupleMatch")
	_assert_eq(failures, "B019.game_option_bg", GameOptionDlg.SPRITE_OPTION_BG, "Etc/Dlg_Option")
	_assert_eq(failures, "B019.chat_ignore_bg", ChatIgnoreDlg.SPRITE_BG, "Lobby/Dlg_LB_IgnoreList")


# ------------------------------------------------------------------------------
# Stage 7: View Matrix Wiring Regression Tests (Batches 1-4)
# ------------------------------------------------------------------------------
func _test_stage7_view_matrix_wiring(failures: Array[String]) -> void:
	# Batch 1: GameSlot + CAGameSlotView 4-pass & actor integration
	var gs := GameSlot.new(0)
	gs.apply_loadout_decorators(0, {}, 1, 5, 1, "Hero")
	gs.play_fanfare(1, 30, true)
	var passes_fan: Array[Dictionary] = gs.build_render_passes()
	_assert_eq(failures, "W1.passes_count_4", passes_fan.size(), 4)
	_assert_true(failures, "W1.pass1_couple_ring_hidden", not bool((passes_fan[0].get("couple_ring", {}) as Dictionary).get("visible", true)))
	_assert_true(failures, "W1.pass4_grade_hidden", not bool((passes_fan[3].get("grade_deco", {}) as Dictionary).get("visible", true)))
	_assert_true(failures, "W1.pass4_level_hidden", not bool((passes_fan[3].get("level_icon", {}) as Dictionary).get("visible", true)))
	_assert_true(failures, "W1.pass4_pre_img_hidden", not bool((passes_fan[3].get("pre_img", {}) as Dictionary).get("visible", true)))
	_assert_true(failures, "W1.pass4_fanfare", bool((passes_fan[3].get("fanfare", {}) as Dictionary).get("visible", false)))
	gs.stop_fanfare()
	gs.trigger_emotion(7, 1, false)
	var passes_emo: Array[Dictionary] = gs.build_render_passes()
	_assert_true(failures, "W1.pass4_emotion_actor", bool((passes_emo[3].get("emotion_actor", {}) as Dictionary).get("visible", false)))
	var gsv := CAGameSlotView.new("shop", false)
	_assert_true(failures, "W1.gsv_has_sim_game_slot", gsv.get_sim_game_slot() != null)
	gsv.play_fanfare(5, 30, true)
	_assert_true(failures, "W1.gsv_fanfare_active", gsv.is_fanfare_active())
	gsv.stop_fanfare()
	_assert_true(failures, "W1.gsv_fanfare_stopped", not gsv.is_fanfare_active())
	gsv.trigger_emotion_actor(7, 1, false)
	_assert_true(failures, "W1.gsv_emotion_active", gsv.is_emotion_active())
	gsv.stop_emotion_actor()
	_assert_true(failures, "W1.gsv_emotion_stopped", not gsv.is_emotion_active())
	gsv.free()

	# Batch 2: SlotStage, PrepareStage, CASlotViewerView, LobbyStageView, StageFlowUI
	var prep_st := PrepareStage.new()
	prep_st.configure_for_mode(GameplayEnums.EGameMode.MODE_NORMAL)
	prep_st.room_id = 1
	prep_st.room_title = "TestRoom"
	prep_st.selected_map_name = "Patrit01"
	prep_st.set_slot_closed(2, true)
	_assert_true(failures, "W2.prepare_id_slot_closed", prep_st.id_slots[2].is_closed)
	prep_st.set_slot_closed(2, false)
	_assert_true(failures, "W2.prepare_id_slot_opened", not prep_st.id_slots[2].is_closed)
	prep_st.sync_slot_metadata(0, "Hero", 15, true, false)
	_assert_eq(failures, "W2.slot_stage_sync_name", prep_st.id_slots[0].occupant_name, "Hero")

	var svv := CASlotViewerView.new(0)
	_assert_true(failures, "W2.svv_has_id_and_fanfare", svv.sim_id_slot != null and svv.sim_fanfare != null)
	_assert_true(failures, "W2.svv_no_id_bar_inside_slot", svv.get_game_slot_view() != null and not svv.get_game_slot_view().show_id_slot)
	svv.free()

	var lbv := LobbyStageView.new()
	_assert_true(failures, "W2.lobby_room_wnd_bound", lbv._lobby_room_wnd != null and lbv._session_slots.size() == 6)
	lbv.free()

	var sf := StageFlowUI.new()
	sf._ready()
	sf._open_create_modal()
	_assert_true(failures, "W2.create_uidialog_bound", sf._create_uidialog is CreateDlgRenew)
	sf.free()

	# Batch 3: ShopStageView, ShopSpecialMarketDlgView, ShopBuyPresentDlgView
	var sctx := AppContext.new()
	sctx.ensure_shop_catalog_loaded()
	var sv := ShopStageView.new()
	sv.bind_context(sctx, null, null)
	_assert_true(failures, "W3.shop_main_slot_list_sim", sv.main_slot_list_sim is SlotListMain)
	_assert_true(failures, "W3.shop_inventory_man_synced", sv.shop_stage_sim.inventory_man != null)
	var lux_item := ShopItem.new(9999, 2999, "Ao Luxury Dao", 1000, UserItem.CATEGORY_AVATAR, ShopItem.CURRENCY_LUCCI, CosmeticRegistry.SLOT_CLOTH)
	lux_item.required_char_code = "C13"
	lux_item.compat_rule = "character_unlock_target"
	sv.preview_char_id = 0
	_assert_true(failures, "W3.shop_upgrade_gate_blocks_luxury", not sv._can_purchase_with_upgrade_gate(lux_item))
	sv.free()

	var mkt := ShopSpecialMarketDlgView.new()
	mkt.bind_context(sctx, null)
	_assert_true(failures, "W3.special_market_sims", mkt.coupon_dlg_sim != null and mkt.market_wnd_sim != null and mkt.magic_market_wnd_sim != null and mkt._preview_slot_view is CAGameSlotView)
	mkt.free()

	var bp := ShopBuyPresentDlgView.new()
	bp.bind_context(sctx, null)
	bp.open_for_item(lux_item, ShopBuyPresentDlgView.EShopDlgMode.MODE_TIME_LIMIT)
	_assert_true(failures, "W3.time_limit_sim_and_slot_view", bp.time_limit_sim is TimeLimitShopDlg and bp.visible)
	bp.free()

	# Batch 4: MyPageWnd, ProfilePartySystemDlgView, CoupleDlgView, RpgModeViews
	sctx.selected_character_id = 6 # Uni (A02)
	sctx.item_inventory.items.clear()
	var compat_hat: UserItem = sctx.item_inventory.add_user_item(2001, "Hat A02", UserItem.CATEGORY_AVATAR, 1, CosmeticRegistry.SLOT_HEAD)
	var incompat_hat: UserItem = sctx.item_inventory.add_user_item(2003, "Hat A06", UserItem.CATEGORY_AVATAR, 1, CosmeticRegistry.SLOT_HEAD)
	var prof := ProfilePartySystemDlgView.new()
	prof.bind_context(sctx, null)
	var mp: MyPageWnd = prof.sim_dialog.my_page_wnd
	_assert_true(failures, "W4.mypage_subwindows", mp.char_deco_wnd != null and mp.emotion_wnd != null and mp.slot_deco_wnd != null and mp.user_page_wnd != null)
	prof.open_profile(MyPageWnd.SUBTAB_CHARA)
	var idx_incompat: int = prof.visible_items.find(incompat_hat)
	_assert_true(failures, "W4.chara_subtab_lists_dimmed_incompat", idx_incompat >= 0 and prof._inv_slot_nodes[idx_incompat].modulate.a < 0.5)
	prof._on_inv_slot_clicked(idx_incompat)
	prof._activate_selected_item_by_subtab()
	_assert_true(failures, "W4.incompat_item_blocked_from_equip", not incompat_hat.equipped)
	var idx_compat: int = prof.visible_items.find(compat_hat)
	_assert_true(failures, "W4.compat_item_bright", idx_compat >= 0 and prof._inv_slot_nodes[idx_compat].modulate.a > 0.9)
	prof._preview_emote_item(6401, "Hi", false)
	_assert_true(failures, "W4.emote_preview_activates_actor", prof._avatar_view.is_emotion_active())
	prof.free()

	var cdlg := CoupleDlgView.new()
	cdlg.bind_context(sctx, null)
	_assert_true(failures, "W4.couple_dlg_slots", cdlg.couple_wnd_sim is CoupleWnd and cdlg._self_slot_view is CAGameSlotView and not cdlg._event_icon_img.visible)
	cdlg._edit_partner.text = "Partner01"
	cdlg._on_command(CoupleDlgView.CMD_PROPOSE)
	_assert_true(failures, "W4.couple_propose_activates_ring_and_icon", cdlg._event_icon_img.visible and cdlg._partner_slot_view.visible and cdlg._self_slot_view.get_sim_game_slot().couple_ring_active)
	cdlg.free()

	var rpgv := RpgModeViews.new()
	sctx.user_dynamic_info.level = 12
	rpgv.bind_context(sctx, null)
	_assert_true(failures, "W4.rpg_sims_synced", rpgv.rpg_my_info_sim.rpg_level == 12 and rpgv._hero_slot_view is CAGameSlotView)
	rpgv.free()

