# @orig_class: UserItem
# @orig_class: ShopItem
# @orig_class: CItemInventoryNew
# @orig_class: CItemBagMapper
# @orig_class: CInvenItemView
# @orig_class: CInventoryWndNew
# @orig_class: CInventoryWndStrategy
# @orig_class: CInventoryWndStrategyMyInfo
# @orig_class: CInventoryWndStrategyExchange
# @orig_class: CInventoryWndStrategyPetWnd
# @orig_class: CItemWnd
# @orig_class: CItemBuyDlg
# @orig_class: CBuyItemListDlg
# @orig_class: CItemSearchDlg
# @orig_class: CItemSelectDlg
# @orig_class: CSearchByItemSN
# @orig_class: CLucciDisplay
# @orig_class: CLucciEvent
# @orig_class: CItemEvent
# @orig_class: CGOMovingLucciEffect
# @orig_class: CLucciPocketEffect
# @orig_class: IGachaponHandler
# @orig_class: CGachaponSingleton
# @orig_class: CMagicBoxDlg
# @orig_class: CMagicBoxResultView
# @orig_class: CDataI16Avatar
# @orig_class: CAvatarContextGame
# @orig_class: CAvatarContextMyInfo
# @orig_class: CGOAvatar
# @orig_class: CGOCharDecorator
# @orig_class: CGOCharDecoratorFollower
# @orig_class: CGOCharDecoratorSet
# @orig_class: CGOSetItemEffect
# @orig_class: CGOSlotDecorator
# @orig_class: CSlotViewerStrategyAvatar
# @orig_class: IPetOwner
# @orig_class: CPetOwnerPlayer
# @orig_class: CPetHelper
# @orig_class: CPetAI
# @orig_class: CPetAIFollowOwner
# @orig_class: CPetAIRoaming
# @orig_class: CPetBagDialog
# @orig_class: CPetWnd
# @orig_class: CPetSaveEffectOnOwner
# @orig_class: CPetSaveEffectOnPet
# @orig_class: CPetShieldEffect
# @orig_class: CPetTrailEffect
# @orig_class: CPetTrailEffectSP
class_name TestInventoryAvatarPet
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func _test_inventory_shop_gacha_magicbox(failures: Array[String]) -> void:
	var inv: ItemInventoryNew = ItemInventoryNew.new()
	var hat_shop: ShopItem = ShopItem.new(1, 101, "Pirate Hat", 400, UserItem.CATEGORY_AVATAR, ShopItem.CURRENCY_LUCCI, 1, -1, 1)
	hat_shop.sale_percent = 25
	_check(hat_shop.get_final_price() == 300, "25% discount on 400 should be 300", failures)

	var buy_dlg: ItemBuyDlg = ItemBuyDlg.new()
	buy_dlg.open_for_item(hat_shop, 1)
	var bought_hat: UserItem = buy_dlg.confirm_purchase(inv)
	_check(bought_hat != null and inv.lucci_balance == 4700, "ItemBuyDlg should deduct 300 Lucci", failures)
	_check(SearchByItemSN.find_in_list(inv.items, bought_hat.item_sn) == bought_hat, "SearchByItemSN must locate bought item", failures)

	var cart: BuyItemListDlg = BuyItemListDlg.new()
	var wing_shop: ShopItem = ShopItem.new(2, 202, "Angel Wings", 500, UserItem.CATEGORY_DECO, ShopItem.CURRENCY_LUCCI, 5, -1, 1)
	var needle_shop: ShopItem = ShopItem.new(3, 303, "Needle Pack", 200, UserItem.CATEGORY_CONSUME, ShopItem.CURRENCY_LUCCI, UserItem.SLOT_NONE, -1, 3)
	cart.add_to_cart(wing_shop)
	cart.add_to_cart(needle_shop)
	var cart_bought: Array[UserItem] = cart.checkout(inv)
	_check(cart_bought.size() == 2 and inv.lucci_balance == 4000, "Cart checkout should buy 2 items for 700 Lucci", failures)

	var search: ItemSearchDlg = ItemSearchDlg.new()
	var found: Array[ShopItem] = search.search_catalog([hat_shop, wing_shop, needle_shop], "angel", UserItem.CATEGORY_DECO)
	_check(found.size() == 1 and found[0].item_id == 202, "ItemSearchDlg should match Angel Wings", failures)

	var wnd: InventoryWndNew = InventoryWndNew.new(inv, InventoryWndStrategyMyInfo.new())
	wnd.select_bag(ItemBagMapper.BAG_AVATAR)
	_check(wnd.item_views.size() == 2, "Avatar bag should contain hat + wings", failures)
	_check(wnd.click_slot(0) and bought_hat.equipped, "MyInfo strategy click should equip hat", failures)
	_check(wnd.click_slot(0) and not bought_hat.equipped, "Second MyInfo click should unequip hat", failures)

	var ex_strat: InventoryWndStrategyExchange = InventoryWndStrategyExchange.new()
	wnd.set_strategy(ex_strat)
	_check(wnd.click_slot(0) and ex_strat.selected_trade_sns.size() == 1, "Exchange strategy should select tradable SN", failures)

	var pet_strat: InventoryWndStrategyPetWnd = InventoryWndStrategyPetWnd.new()
	wnd.set_strategy(pet_strat)
	_check(wnd.strategy.strategy_name == "PetWnd", "PetWnd strategy should bind cleanly", failures)

	var item_wnd: ItemWnd = ItemWnd.new()
	inv.equip_by_sn(bought_hat.item_sn)
	item_wnd.sync_from_inventory(inv)
	_check(item_wnd.equipped_preview_ids.has(101), "ItemWnd should list equipped item id 101", failures)

	var select_dlg: ItemSelectDlg = ItemSelectDlg.new()
	select_dlg.open_choices(inv.items)
	_check(select_dlg.select_choice(0) != null, "ItemSelectDlg should return chosen item", failures)

	var ldisp: LucciDisplay = LucciDisplay.new()
	ldisp.set_lucci(200, false)
	ldisp.step_roll(100)
	ldisp.step_roll(100)
	_check(ldisp.displayed_lucci == 200, "LucciDisplay should roll up to 200", failures)

	var lev: LucciEvent = LucciEvent.new(100, 4100, "match_reward", 10)
	var iev: ItemEvent = ItemEvent.new(ItemEvent.ACTION_ACQUIRED, bought_hat.item_sn, 101, 1)
	_check(lev.delta_lucci == 100 and iev.item_id == 101, "LucciEvent and ItemEvent payloads should match", failures)

	var coin_fx: GOMovingLucciEffect = GOMovingLucciEffect.new()
	coin_fx.launch(0, 0, 100, 100, 50, 2)
	_check(coin_fx.step_effect() and not coin_fx.step_effect(), "GOMovingLucciEffect should complete in 2 ticks", failures)
	var pocket_fx: LucciPocketEffect = LucciPocketEffect.new()
	pocket_fx.pulse(50, 2)
	_check(pocket_fx.step_effect() and not pocket_fx.step_effect(), "LucciPocketEffect should finish in 2 ticks", failures)

	var gacha: GachaponSingleton = GachaponSingleton.new()
	var gh: IGachaponHandler = IGachaponHandler.new()
	gacha.register_handler(gh)
	var gacha_item: UserItem = gacha.roll(inv)
	_check(gacha_item != null and gh.received_rewards.size() == 1, "Gachapon roll should add item and notify handler", failures)

	var mat1: UserItem = inv.add_user_item(901, "Shard A", UserItem.CATEGORY_CONSUME, 1)
	var mat2: UserItem = inv.add_user_item(902, "Shard B", UserItem.CATEGORY_CONSUME, 1)
	var mbox: MagicBoxDlg = MagicBoxDlg.new()
	_check(mbox.add_material_sn(mat1.item_sn) and mbox.add_material_sn(mat2.item_sn), "MagicBox should accept 2 materials", failures)
	var synth: UserItem = mbox.synthesize(inv)
	_check(synth != null and mbox.result_view.is_open, "MagicBox synthesis should create reward and open result view", failures)


func _test_avatar_and_decorators(failures: Array[String]) -> void:
	var inv: ItemInventoryNew = ItemInventoryNew.new()
	var a1: UserItem = inv.add_user_item(11, "Hat", UserItem.CATEGORY_AVATAR, 1, 0)
	var a2: UserItem = inv.add_user_item(12, "Suit", UserItem.CATEGORY_AVATAR, 1, 1)
	var a3: UserItem = inv.add_user_item(13, "Wings", UserItem.CATEGORY_DECO, 1, 2)
	inv.equip_by_sn(a1.item_sn)
	inv.equip_by_sn(a2.item_sn)
	inv.equip_by_sn(a3.item_sn)

	var game_ctx: AvatarContextGame = AvatarContextGame.new(0, 1)
	game_ctx.apply_from_inventory(inv)
	_check(game_ctx.avatar_data.count_equipped_parts() == 3 and game_ctx.active_set_id == 1, "AvatarContextGame should detect 3-piece set aura", failures)

	var my_ctx: AvatarContextMyInfo = AvatarContextMyInfo.new(1)
	my_ctx.equip_preview(0, 11)
	_check(my_ctx.dirty and my_ctx.rotate_preview(1) != GOBomberBase.DIR_DOWN, "AvatarContextMyInfo should update preview and rotate", failures)

	var go_av: GOAvatar = GOAvatar.new()
	go_av.bind_avatar(game_ctx.avatar_data)
	_check(go_av.layer_templates.size() == 3, "GOAvatar should build 3 layer templates", failures)

	var stage: GameStage = GameStage.new()
	var b: GOBomber = GOBomber.new(stage)
	b.reset_attrs()
	b.set_valid(true)
	b.set_pos(120, 160)
	var dset: GOCharDecoratorSet = GOCharDecoratorSet.new()
	var d1: GOCharDecorator = GOCharDecorator.new(13, 0, -20)
	var d2: GOCharDecoratorFollower = GOCharDecoratorFollower.new(14, 2)
	dset.add_decorator(d1)
	dset.add_decorator(d2)
	dset.update_for_bomber(b)
	_check(d1.pos_x == 120 and d1.pos_y == 140 and d2.is_valid, "Decorators should track bomber position", failures)

	var aura: GOSetItemEffect = GOSetItemEffect.new()
	aura.activate_set(1, 120, 160)
	aura.step_aura(124, 160)
	_check(aura.aura_tick == 1 and aura.pos_x == 124, "GOSetItemEffect should advance aura tick", failures)

	var slot_deco: GOSlotDecorator = GOSlotDecorator.new(0)
	slot_deco.apply_slot_cosmetics(55, 77)
	var viewer: SlotViewerStrategyAvatar = SlotViewerStrategyAvatar.new()
	var preview: Dictionary = viewer.build_slot_preview(game_ctx)
	_check(slot_deco.frame_deco_id == 55 and bool(preview["set_aura"]), "Slot decorator and viewer strategy should report set aura", failures)


func _test_pet_ai_effects_and_runtime(failures: Array[String]) -> void:
	var ctx: AppContext = AppContext.new()
	var pet_item: UserItem = ctx.item_inventory.add_user_item(801, "Baby Penguin", UserItem.CATEGORY_PET, 1, 10)
	var wing_item: UserItem = ctx.item_inventory.add_user_item(802, "Flame Wings", UserItem.CATEGORY_DECO, 1, 5)
	ctx.item_inventory.equip_by_sn(wing_item.item_sn)

	var pet_bag: PetBagDialog = PetBagDialog.new()
	pet_bag.load_from_inventory(ctx.item_inventory)
	_check(pet_bag.equip_pet(ctx.item_inventory, pet_item.item_sn), "PetBagDialog should equip pet", failures)

	var pet_wnd: PetWnd = PetWnd.new()
	pet_wnd.active_pet_id = 801
	_check(pet_wnd.feed_pet(20, 100) and pet_wnd.helper.pet_level == 2, "Feeding 100 EXP should level pet to Lv2", failures)

	var mc: MatchController = MatchController.new(ctx)
	mc.load_map({"cols": 11, "rows": 9, "tiles": [], "spawns": [[1, 1], [9, 7]]}, {}, "test_pet_map", 1, 77)
	_check(mc.local_pet != null and mc.local_pet_ai != null, "MatchController should spawn equipped local pet with follow AI", failures)
	_check(mc.local_avatar_decos.decorators.size() == 1, "MatchController should attach equipped deco follower", failures)

	# Move owner far away to test follow AI jump command
	var far_anchor: Vector2i = TileGrid.grid_to_pixel_anchor(7, 5)
	mc.bombers[0].clamp_pos_and_set_bound(far_anchor.x, far_anchor.y, mc.tile_grid.rows)
	_check(mc.local_pet_ai.think(mc.local_pet) == PetAI.CMD_JUMP, "PetAIFollowOwner should request jump when owner is >4 tiles away", failures)

	# Trap player and verify pet auto-rescue triggers only when explicitly enabled
	mc.bombers[0].trap_bubble_state = 0
	mc.bomber_stats[0]["trap_timer"] = 100
	mc.step_tick()
	_check(mc.bombers[0].is_trapped and not mc.local_pet_save_fx.is_valid, "Pet must not auto-rescue trapped owner by default", failures)
	mc.local_pet_helper.auto_rescue_enabled = true
	mc.step_tick()
	_check(not mc.bombers[0].is_trapped and mc.local_pet_save_fx.is_valid, "Pet auto-rescue should free trapped owner and play save FX when enabled", failures)

	# Test roaming AI and remaining pet FX
	var roam: PetAIRoaming = PetAIRoaming.new(PetOwnerPlayer.new(mc.bombers[0]), 3)
	_check(roam.think(mc.local_pet) == PetAI.CMD_MOVE, "PetAIRoaming should output CMD_MOVE", failures)
	var pet_fx: PetSaveEffectOnPet = PetSaveEffectOnPet.new()
	pet_fx.trigger_on_pet(801, 40, 40, 2)
	_check(pet_fx.step_effect() and not pet_fx.step_effect(), "PetSaveEffectOnPet should expire in 2 ticks", failures)
	var sh_fx: PetShieldEffect = PetShieldEffect.new()
	sh_fx.activate_shield(40, 40, 2)
	_check(sh_fx.step_effect(44, 40) and not sh_fx.step_effect(48, 40), "PetShieldEffect should expire in 2 ticks", failures)
	var tr_fx: PetTrailEffect = PetTrailEffect.new()
	tr_fx.spawn_trail(40, 40, 2)
	_check(tr_fx.step_effect() and not tr_fx.step_effect(), "PetTrailEffect should expire in 2 ticks", failures)
	var sp_fx: PetTrailEffectSP = PetTrailEffectSP.new()
	sp_fx.spawn_special_trail(40, 40, 2, 1.8)
	_check(sp_fx.sparkle_scale > 1.7 and sp_fx.step_effect(), "PetTrailEffectSP should preserve sparkle scale", failures)


func _test_shop_master_catalog_loading(failures: Array[String]) -> void:
	var ctx := AppContext.new()
	var count: int = ctx.ensure_shop_catalog_loaded()
	_check(count == 1715, "AppContext should load all 1715 in_shop_catalog items including 23 MotionBlur styles (got %d)" % count, failures)
	_check(ctx.shop_groups.size() == 5, "shop_group_item.json should provide 5 main tabs", failures)
	for mt: Dictionary in ctx.shop_groups:
		var subs: Array = mt.get("sub_tabs", []) as Array
		_check(subs.size() >= 3 and subs.size() <= 6, "Main tab %s should keep 3..6 sub_tabs to fit 1 row" % str(mt.get("key", "")), failures)

	var char_tab: Dictionary = ctx.shop_groups[3]
	var char_subs: Array = char_tab.get("sub_tabs", []) as Array
	var char_all_sub: Dictionary = char_subs[0] as Dictionary
	var char_all: Array[ShopItem] = ctx.filter_shop_items("char", char_all_sub, "", -1, false)
	_check(char_all.size() == 499, "char_all sub-tab should match 499 char items (got %d)" % char_all.size(), failures)

	var c00_strict: Array[ShopItem] = ctx.filter_shop_items("char", char_all_sub, "", 0, true)
	var c03_strict: Array[ShopItem] = ctx.filter_shop_items("char", char_all_sub, "", 3, true)
	_check(c00_strict.size() > 0 and c00_strict.size() < char_all.size(), "Strict char compatibility filter should narrow items for C00", failures)
	_check(c03_strict.size() > 0 and c03_strict.size() < char_all.size(), "Strict char compatibility filter should narrow items for C03", failures)

	var bomb_search: Array[ShopItem] = ctx.filter_shop_items("char", char_all_sub, "Pha Lê", -1, false)
	_check(bomb_search.size() >= 1, "Search query 'Pha Lê' should match crystal items", failures)

	var blur_search: Array[ShopItem] = ctx.filter_shop_items("char", char_all_sub, "Vệt Cầu Vồng", -1, false)
	_check(blur_search.size() >= 1, "Search query 'Vệt Cầu Vồng' should match RainbowBlur shop item", failures)
	if not blur_search.is_empty():
		var ui_blur: UserItem = ctx.item_inventory.purchase_shop_item(blur_search[0])
		_check(ui_blur != null and ui_blur.equip_slot == CosmeticRegistry.SLOT_MOTION_BLUR, "MotionBlur item should equip in SLOT_MOTION_BLUR", failures)
		if ui_blur != null:
			ctx.item_inventory.equip_by_sn(ui_blur.item_sn)
	var adv_search: Array[ShopItem] = ctx.filter_shop_items("item", ctx.shop_groups[1]["sub_tabs"][0], "AdvMotionBlur", -1, false)
	_check(adv_search.size() >= 1, "AdvMotionBlur should appear in item shop", failures)
	if not adv_search.is_empty():
		var ui_adv: UserItem = ctx.item_inventory.purchase_shop_item(adv_search[0])
		_check(ui_adv != null and ui_adv.category == UserItem.CATEGORY_CARD and ui_adv.equip_slot == CosmeticRegistry.SLOT_ADV_MOTION_BLUR, "AdvMotionBlur should live in Card tab and be equippable", failures)
		var lo_unequipped: Dictionary = ctx.get_active_cosmetic_loadout(0)
		_check(not bool(lo_unequipped.get("adv_motion_blur", false)), "AdvMotionBlur should be inactive before equipping", failures)
		if ui_adv != null:
			var mp_chk := MyPageWnd.new()
			mp_chk.active_sub_tab = MyPageWnd.SUBTAB_PRESENT
			var paged_on: Dictionary = mp_chk.get_paged_visible_entries(ctx)
			var adv_alpha_on: int = -1
			for e_chk in (paged_on.get("all_entries", []) as Array):
				var eu: UserItem = (e_chk as Dictionary).get("item", null) as UserItem
				if eu != null and eu.item_sn == ui_adv.item_sn:
					adv_alpha_on = int((e_chk as Dictionary).get("alpha", -1))
			_check(adv_alpha_on == 255, "AdvMotionBlur should be bright when a motion blur is equipped", failures)
			ctx.item_inventory.unequip_slot(CosmeticRegistry.SLOT_MOTION_BLUR)
			var paged_off: Dictionary = mp_chk.get_paged_visible_entries(ctx)
			var adv_alpha_off: int = -1
			for e_chk2 in (paged_off.get("all_entries", []) as Array):
				var eu2: UserItem = (e_chk2 as Dictionary).get("item", null) as UserItem
				if eu2 != null and eu2.item_sn == ui_adv.item_sn:
					adv_alpha_off = int((e_chk2 as Dictionary).get("alpha", -1))
			_check(adv_alpha_off == SlotViewerStrategyAvatar.ALPHA_INCOMPATIBLE, "AdvMotionBlur should dim when no motion blur is equipped", failures)
			if not blur_search.is_empty():
				for bi: UserItem in ctx.item_inventory.items:
					if bi.equip_slot == CosmeticRegistry.SLOT_MOTION_BLUR:
						ctx.item_inventory.equip_by_sn(bi.item_sn)
						break
			_check(ctx.item_inventory.equip_by_sn(ui_adv.item_sn), "AdvMotionBlur should equip successfully from Card tab", failures)
	var lo_mb: Dictionary = ctx.get_active_cosmetic_loadout(0)
	_check(int(lo_mb.get("blur_type", 255)) == GOMotionBlur.BLUR_RAINBOW and bool(lo_mb.get("adv_motion_blur", false)), "Loadout should carry blur_type=2 and adv_motion_blur=true", failures)


func _test_privileges_and_shop_consumables_in_match(failures: Array[String]) -> void:
	var ctx := AppContext.new()
	ctx.ensure_shop_catalog_loaded()
	ctx.item_inventory.lucci_balance = 50000
	ctx.item_inventory.cash_balance = 50000
	var item_tab: Dictionary = ctx.shop_groups[1]
	var item_all_sub: Dictionary = item_tab["sub_tabs"][0] as Dictionary

	for query_code in ["DoubleLucci01", "DoubleExp01", "PremiumTicketDay", "NiddlePlus", "ResurrectionTicket", "RescueCoinPlus", "BanReflex", "SuperChief", "RoomTicket", "Mìn Ngầm"]:
		var found: Array[ShopItem] = ctx.filter_shop_items("item", item_all_sub, query_code, -1, false)
		if not found.is_empty():
			ctx.item_inventory.purchase_shop_item(found[0])

	var privs: Dictionary = ctx.get_privilege_summary()
	_check(bool(privs.get("double_lucci", false)) and bool(privs.get("double_exp", false)) and bool(privs.get("premium", false)), "PermissionMan should detect DoubleLucci, DoubleExp, and Premium privileges", failures)
	_check(absf(float(privs.get("lucci_mult", 1.0)) - 3.0) < 0.01 and absf(float(privs.get("exp_mult", 1.0)) - 3.0) < 0.01, "DoubleLucci/Exp + Premium should stack to 3.0x multiplier", failures)
	_check(ctx.permission_man.has_flag(PermissionMan.PERM_BAN_REFLEX) and ctx.permission_man.has_flag(PermissionMan.PERM_SUPER_CHIEF), "PermissionMan should grant BanReflex and SuperChief flags", failures)

	var prep := PrepareStage.new()
	prep.apply_context_privileges(privs)
	_check(prep.super_chief_active and prep.room_ticket_active and not prep.can_kick_slot(0), "BanReflex should block kicking local slot 0", failures)

	var mc := MatchController.new(ctx)
	mc.load_map({"cols": 11, "rows": 9, "tiles": [], "spawns": [[1, 1], [9, 7]]}, {}, "test_priv_map", 1, 88)
	var belt0: ActiveItemMan = mc.get_belt(0)
	_check(belt0 != null and belt0.find_needle_slot() >= 0, "NiddlePlus privilege should auto-populate needles into match belt", failures)
	_check(belt0 != null and belt0.find_slot_by_group(ActiveItemMan.GRP_RESURRECTION) >= 0, "ResurrectionTicket privilege should auto-populate resurrection into match belt", failures)
	_check(belt0 != null and belt0.find_slot_by_group(ActiveItemMan.GRP_RESCUE_COIN) >= 0, "RescueCoinPlus privilege should auto-populate rescue coin into match belt", failures)
	_check(belt0 != null and belt0.find_slot_by_group(ActiveItemMan.GRP_SHIELD) >= 0, "Premium privilege should auto-populate starter shield into match belt", failures)
	_check(belt0 != null and belt0.find_slot_by_group(ActiveItemMan.GRP_TRAP) >= 0, "Purchased shop Trap consumable (ID 10000+) should auto-populate match belt", failures)

	var lucci_before: int = ctx.item_inventory.lucci_balance
	var level_before: int = ctx.user_dynamic_info.level
	var exp_before: int = ctx.user_dynamic_info.exp
	mc._finalize_match(GameplayEnums.EGameResult.RESULT_WIN, "test_priv")
	_check(int(mc.last_reward_summary.get("total_lucci", 0)) == 360, "Win reward with 3.0x Lucci privilege should grant 360 Lucci (got %s)" % str(mc.last_reward_summary.get("total_lucci", 0)), failures)
	_check(int(mc.last_reward_summary.get("total_exp", 0)) == 300, "Win reward with 3.0x EXP privilege should grant 300 EXP (got %s)" % str(mc.last_reward_summary.get("total_exp", 0)), failures)
	var gained_exp: int = ctx.user_dynamic_info.exp - exp_before
	for lv in range(level_before, ctx.user_dynamic_info.level):
		gained_exp += lv * 200
	_check(ctx.item_inventory.lucci_balance == lucci_before + 360 and gained_exp == 300, "Privileged match completion should credit multiplied Lucci and EXP (level=%d exp=%d gained=%d)" % [ctx.user_dynamic_info.level, ctx.user_dynamic_info.exp, gained_exp], failures)


func _test_item_master_table_name_and_icon_resolution(failures: Array[String]) -> void:
	var ctx := AppContext.new()
	var master_count: int = ctx.ensure_item_master_loaded()
	_check(master_count == 2115, "AppContext.ensure_item_master_loaded should index all 2115 item_master_table entries (got %d)" % master_count, failures)
	_check(ctx.shop_catalog.size() == 1715, "shop_catalog size must remain 1715 when indexing full master table (got %d)" % ctx.shop_catalog.size(), failures)

	var niddle_vn: String = ctx.resolve_item_name_by_id(1001, "Needle Pack", UserItem.CATEGORY_CONSUME, UserItem.SLOT_NONE)
	_check(niddle_vn == "Kim Tự Cứu", "Legacy ID 1001 (in_shop_catalog=false) should resolve to 'Kim Tự Cứu' (got '%s')" % niddle_vn, failures)

	var pet_vn: String = ctx.resolve_item_name_by_id(4001, "Rescue Puppy Pet", UserItem.CATEGORY_PET, CosmeticRegistry.SLOT_PET)
	_check(pet_vn == "Thú Cưng #01", "Legacy Pet ID 4001 (in_shop_catalog=false) should resolve to 'Thú Cưng #01' (got '%s')" % pet_vn, failures)

	var shield_vn: String = ctx.resolve_item_name_by_id(1002, "Shield Pack", UserItem.CATEGORY_CONSUME, UserItem.SLOT_NONE)
	_check(shield_vn == "Khiên Nước", "Legacy ID 1002 should resolve to 'Khiên Nước' (got '%s')" % shield_vn, failures)

	var hat_vn: String = ctx.resolve_item_name_by_id(2001, "Old Hat", UserItem.CATEGORY_AVATAR, CosmeticRegistry.SLOT_HEAD)
	_check(hat_vn == "Mũ Tai Mèo Trắng", "Legacy Cosmetic ID 2001 should resolve to 'Mũ Tai Mèo Trắng' (got '%s')" % hat_vn, failures)

	var consume_5001: String = ctx.resolve_item_name_by_id(5001, "Phi Tiêu Lửa", UserItem.CATEGORY_CONSUME, UserItem.SLOT_NONE)
	_check(consume_5001 == "Phi Tiêu Lửa", "Consume ID 5001 with SLOT_NONE must not collide with CharDeco 5001 (got '%s')" % consume_5001, failures)

	var pet_icon: String = ctx.resolve_item_icon_path_by_id(4001, UserItem.CATEGORY_PET, CosmeticRegistry.SLOT_PET)
	_check(pet_icon.ends_with("fx/Item/ItemPet001/frames/frame_0000.png"), "Legacy Pet ID 4001 should resolve icon_png_path from item_master_table (got '%s')" % pet_icon, failures)

	var store := MockAccountStore.new()
	store.apply_account_to_context(ctx, {
		"id": "vn_test",
		"nickname": "VNTest",
		"inventory": [
			{"item_id": 4001, "item_name": "Rescue Puppy Pet", "category": UserItem.CATEGORY_PET, "equip_slot": CosmeticRegistry.SLOT_PET, "quantity": 1, "equipped": true},
			{"item_id": 1001, "item_name": "Needle Pack", "category": UserItem.CATEGORY_CONSUME, "equip_slot": UserItem.SLOT_NONE, "quantity": 3},
		],
	}, false)
	_check(ctx.item_inventory.items.size() == 2 and ctx.item_inventory.items[0].item_name == "Thú Cưng #01" and ctx.item_inventory.items[1].item_name == "Kim Tự Cứu", "MockAccountStore should resolve Vietnamese item names on account load", failures)

	var mp_dlg := MyPageDialog.new()
	mp_dlg.sync_from_context(ctx)
	_check(mp_dlg.active_pet_name == "Thú Cưng #01", "MyPageDialog should show Vietnamese pet name from item_master_table (got '%s')" % mp_dlg.active_pet_name, failures)


func _test_mypage_equip_deco_and_emote(failures: Array[String]) -> void:
	var ctx := AppContext.new()
	ctx.selected_character_id = 6 # Uni (A02)
	ctx.couple_mgr.partner_name = ""
	var inv: ItemInventoryNew = ctx.item_inventory
	inv.items.clear()
	inv.lucci_balance = 2000

	var s01: UserItem = inv.add_user_item(6201, "Slot01", UserItem.CATEGORY_DECO, 1, CosmeticRegistry.SLOT_SLOT_BG)
	var s04: UserItem = inv.add_user_item(6202, "Slot04", UserItem.CATEGORY_DECO, 1, CosmeticRegistry.SLOT_SLOT_BG)
	var hat_a02: UserItem = inv.add_user_item(2001, "Mũ Thuyền Trưởng", UserItem.CATEGORY_AVATAR, 1, CosmeticRegistry.SLOT_HEAD)
	var hat_a06: UserItem = inv.add_user_item(2003, "Mũ Tốc Độ", UserItem.CATEGORY_AVATAR, 1, CosmeticRegistry.SLOT_HEAD)
	var needle: UserItem = inv.add_user_item(1001, "Kim Tự Cứu", UserItem.CATEGORY_CONSUME, 3, UserItem.SLOT_NONE)
	var em1: UserItem = inv.add_user_item(6401, "Cười", UserItem.CATEGORY_DECO, 1, CosmeticRegistry.SLOT_EMOTE)

	# Multi-layer Slot01 + Slot04 equip & selective unequip
	_check(inv.equip_by_sn(s01.item_sn) and inv.equip_by_sn(s04.item_sn), "Slot01 and Slot04 should both equip", failures)
	_check(s01.equipped and s04.equipped and inv.get_equipped_slot_deco_items().size() == 2, "equipped_slot_deco_sn_by_layer should hold both Slot01 and Slot04", failures)
	_check(inv.unequip_by_sn(s04.item_sn) and s01.equipped and not s04.equipped, "unequip_by_sn on Slot04 must preserve Slot01", failures)

	# Lock toggle & Bag expand
	var lk: Dictionary = inv.toggle_lock_by_sn(hat_a02.item_sn)
	_check(bool(lk.get("ok", false)) and hat_a02.locked, "toggle_lock_by_sn should lock item", failures)
	var ex_ok: Dictionary = inv.expand_bag_slots(1000, 8, 120)
	_check(bool(ex_ok.get("ok", false)) and inv.max_bag_slots == 48 and inv.lucci_balance == 1000, "expand_bag_slots should add 8 slots for 1000 Lucci", failures)

	# MyPageDialog direct subtab routing & MyPageWnd filtering
	var mp := MyPageDialog.new()
	mp.sync_from_context(ctx)
	mp.open_tab(MyPageWnd.SUBTAB_CHARA)
	_check(mp.my_page_wnd.active_sub_tab == MyPageWnd.SUBTAB_CHARA and mp.my_page_wnd.active_main_tab == MyPageWnd.TAB_MY_ITEM, "MyPageDialog.open_tab(SUBTAB_CHARA) must not clamp to 0..2", failures)
	var chara_items: Array[UserItem] = mp.my_page_wnd.get_visible_items_for_active_subtab(ctx)
	_check(chara_items.has(hat_a02) and not chara_items.has(hat_a06) and not chara_items.has(s01) and not chara_items.has(needle), "SUBTAB_CHARA should only list char-compatible wearable items", failures)

	mp.open_tab(MyPageWnd.SUBTAB_ITEM)
	mp.my_page_wnd.selected_item_category = 3
	var cat3_items: Array[UserItem] = mp.my_page_wnd.get_visible_items_for_active_subtab(ctx)
	_check(cat3_items.size() == 1 and cat3_items[0] == needle, "SUBTAB_ITEM cat 3 should show only consumables", failures)
	mp.my_page_wnd.selected_item_category = 0
	mp.my_page_wnd.item_search_query = "6202"
	var q_items: Array[UserItem] = mp.my_page_wnd.get_visible_items_for_active_subtab(ctx)
	_check(q_items.size() == 1 and q_items[0] == s04, "MyPageWnd search query should match by item_id", failures)
	mp.my_page_wnd.item_search_query = ""

	mp.open_tab(MyPageWnd.SUBTAB_SLOT)
	var deco_items: Array[UserItem] = mp.my_page_wnd.get_visible_items_for_active_subtab(ctx)
	_check(deco_items.has(s01) and deco_items.has(s04) and not deco_items.has(hat_a02), "SUBTAB_SLOT should list only slot/frame/flag/id_deco items", failures)

	mp.open_tab(MyPageWnd.SUBTAB_EMOTE)
	var em_items: Array[UserItem] = mp.my_page_wnd.get_visible_items_for_active_subtab(ctx)
	_check(em_items.size() == 1 and em_items[0] == em1, "SUBTAB_EMOTE should list emote items", failures)

	# Emote slot assignment & slot 7 couple-gate
	_check(not ctx.set_emote_slot(7, 6401), "Emote slot 7 must reject assignment when uncoupled", failures)
	_check(ctx.set_emote_slot(0, 6401) and int(ctx.get_emote_slot(0).get("item_id", 0)) == 6401 and not str(ctx.get_emote_slot(0).get("text", "")).is_empty(), "Emote slot 0 assignment should fill preset text", failures)
	_check(CosmeticRegistry.get_emote_custom_state_name(6401) == "Emot00", "Emote custom state name should resolve to Emot00", failures)
	ctx.sync_inventory_managers()
	_check(ctx.user_inventory_man.item_records.size() == inv.items.size() and ctx.user_inventory_man.emotion_hotkeys[0][0] != null, "sync_inventory_managers populates UserInventoryMan item_records and emotion_hotkeys", failures)


func run() -> Array[String]:
	var failures: Array[String] = []
	_test_inventory_shop_gacha_magicbox(failures)
	_test_avatar_and_decorators(failures)
	_test_pet_ai_effects_and_runtime(failures)
	_test_shop_master_catalog_loading(failures)
	_test_privileges_and_shop_consumables_in_match(failures)
	_test_item_master_table_name_and_icon_resolution(failures)
	_test_mypage_equip_deco_and_emote(failures)
	return failures
