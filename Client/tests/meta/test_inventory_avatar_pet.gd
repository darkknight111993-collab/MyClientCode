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

	# Trap player and verify pet auto-rescue triggers on step_tick
	mc.bombers[0].trap_bubble_state = 0
	mc.bomber_stats[0]["trap_timer"] = 100
	mc.step_tick()
	_check(not mc.bombers[0].is_trapped and mc.local_pet_save_fx.is_valid, "Pet auto-rescue should free trapped owner and play save FX", failures)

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
		ctx.item_inventory.purchase_shop_item(adv_search[0])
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
	var level_before: int = ctx.profile_mgr.level
	var exp_before: int = ctx.profile_mgr.exp
	mc._finalize_match(GameplayEnums.EGameResult.RESULT_WIN, "test_priv")
	_check(int(mc.last_reward_summary.get("total_lucci", 0)) == 360, "Win reward with 3.0x Lucci privilege should grant 360 Lucci (got %s)" % str(mc.last_reward_summary.get("total_lucci", 0)), failures)
	_check(int(mc.last_reward_summary.get("total_exp", 0)) == 300, "Win reward with 3.0x EXP privilege should grant 300 EXP (got %s)" % str(mc.last_reward_summary.get("total_exp", 0)), failures)
	var gained_exp: int = ctx.profile_mgr.exp - exp_before
	for lv in range(level_before, ctx.profile_mgr.level):
		gained_exp += lv * 200
	_check(ctx.item_inventory.lucci_balance == lucci_before + 360 and gained_exp == 300, "Privileged match completion should credit multiplied Lucci and EXP (level=%d exp=%d gained=%d)" % [ctx.profile_mgr.level, ctx.profile_mgr.exp, gained_exp], failures)


func run() -> Array[String]:
	var failures: Array[String] = []
	_test_inventory_shop_gacha_magicbox(failures)
	_test_avatar_and_decorators(failures)
	_test_pet_ai_effects_and_runtime(failures)
	_test_shop_master_catalog_loading(failures)
	_test_privileges_and_shop_consumables_in_match(failures)
	return failures
