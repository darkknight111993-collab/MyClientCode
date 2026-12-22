# @orig_class: CUIDialog
# @orig_class: CShopAction
# @orig_class: CFindGuildDlg
# @orig_class: CFindItemPasswordDlg
# @orig_class: CFindPasswordDlg
# @orig_class: CLoginImgAuthConfirmDlg
# @orig_class: CLoginScreen
# @orig_class: CLoginStageChina
# @orig_class: CShopActionMapInsert
# @orig_class: CShopActionMapRemove
# @orig_class: CShopActionWait
# @orig_class: CShopConnectionMan
# @orig_class: CShopContext
# @orig_class: CShopInventoryPopupDlg
# @orig_class: CShopItemMan
# @orig_class: CShopItemPurchase
# @orig_class: CShopModifyDlg
# @orig_class: CShopNexonPassCheckDlg
# @orig_class: CShopOrderMan
# @orig_class: CShopPlayItemMan
# @orig_class: CShopPlayMap
# @orig_class: CShopPlayWnd
# @orig_class: CShopPresentDlg
# @orig_class: CShopRentDlg
# @orig_class: CShopSearchInfo
# @orig_class: CShopSlotWnd
# @orig_class: CShopStageNew
# @orig_class: CShopTypeDlg
# @orig_class: CUIButton
# @orig_class: CUICheckBox
# @orig_class: CUIComboBox
# @orig_class: CUIConfig
# @orig_class: CUIEdit
# @orig_class: CUIImage
# @orig_class: CUIItemSlot
# @orig_class: CUILabel
# @orig_class: CUIListBox
# @orig_class: CUIPanel
# @orig_class: CUIProgressBar
# @orig_class: CUIRadioButton
# @orig_class: CUIScrollBar
# @orig_class: CUISlider
# @orig_class: CUITab
# @orig_class: CUITextBox
# @orig_class: CUITexture
class_name TestUIFramework
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func run() -> Array[String]:
	var failures: Array[String] = []

	var dlg: UIDialog = UIDialog.new()
	_check(dlg.create({"dialog_id": 5, "opacity": 200}) and dlg.is_open and dlg.opacity == 200, "UIDialog create", failures)

	var btn: UIButton = UIButton.new("OK")
	_check(btn.trigger_click() and btn.click_count == 1, "UIButton click", failures)
	var chk: UICheckBox = UICheckBox.new("Save")
	_check(chk.toggle() and chk.checked, "UICheckBox toggle", failures)
	var combo: UIComboBox = UIComboBox.new()
	combo.add_item("Alpha")
	combo.add_item("Beta")
	_check(combo.select_index(1) and combo.get_selected_text() == "Beta", "UIComboBox selection", failures)
	var cfg: UIConfig = UIConfig.new()
	cfg.load_config({"EtcDlgOpacity": 180})
	_check(cfg.default_opacity == 180, "UIConfig load", failures)
	var edit: UIEdit = UIEdit.new(4)
	edit.set_text("ABCDEF")
	_check(edit.text == "ABCD", "UIEdit max_length clamp", failures)
	var img: UIImage = UIImage.new("ui/logo")
	var slot: UIItemSlot = UIItemSlot.new()
	slot.set_item(77, 2)
	var lbl: UILabel = UILabel.new("Hello")
	var lb: UIListBox = UIListBox.new()
	lb.add_row("Row1")
	var panel: UIPanel = UIPanel.new("bg")
	var bar: UIProgressBar = UIProgressBar.new(0.0, 100.0)
	bar.set_value(25.0)
	var r1: UIRadioButton = UIRadioButton.new(1, "A")
	var r2: UIRadioButton = UIRadioButton.new(1, "B")
	r2.select_in_group([r1, r2])
	var sb: UIScrollBar = UIScrollBar.new(0, 50, 10)
	var sl: UISlider = UISlider.new(0.0, 1.0, 0.25)
	sl.set_slider_value(0.6)
	var tab: UITab = UITab.new()
	tab.add_tab("Main")
	var tb: UITextBox = UITextBox.new(2)
	tb.append_line("L1")
	tb.append_line("L2")
	tb.append_line("L3")
	var tex: UITexture = UITexture.new()
	_check(img != null and not slot.is_empty() and lbl.text == "Hello" and lb.select_row(0) and panel != null, "UI controls group 1", failures)
	_check(bar.get_ratio() == 0.25 and not r1.selected and r2.selected and sb.scroll_by(12) == 12, "UI controls group 2", failures)
	_check(sl.value == 0.5 and tab.select_tab(0) and tb.lines.size() == 2 and tex.load_texture("tex/a", 64, 64), "UI controls group 3", failures)

	var wait_act: ShopActionWait = ShopActionWait.new(500)
	_check(not wait_act.execute(250) and wait_act.execute(250), "ShopActionWait timing", failures)
	var play_map: ShopPlayMap = ShopPlayMap.new()
	var ins_act: ShopActionMapInsert = ShopActionMapInsert.new(play_map, Vector2i(1, 2), 9, 0)
	var rem_act: ShopActionMapRemove = ShopActionMapRemove.new(play_map, Vector2i(1, 2))
	ins_act.execute(16)
	_check(play_map.has_preview_tile(Vector2i(1, 2)), "ShopActionMapInsert", failures)
	rem_act.execute(16)
	_check(not play_map.has_preview_tile(Vector2i(1, 2)), "ShopActionMapRemove", failures)

	var shop_stage: ShopStageNew = ShopStageNew.new()
	shop_stage.context.set_balances(100, 500)
	_check(shop_stage.context.can_afford(400, false) and not shop_stage.context.can_afford(200, true), "ShopContext affordability", failures)
	var purchase: ShopItemPurchase = ShopItemPurchase.new(10, 50, 3)
	shop_stage.order_man.enqueue_order(purchase)
	_check(shop_stage.order_man.pop_next_order().get_total_price() == 150, "ShopOrderMan total price", failures)

	var fg: FindGuildDlg = FindGuildDlg.new()
	var fip: FindItemPasswordDlg = FindItemPasswordDlg.new()
	var fp: FindPasswordDlg = FindPasswordDlg.new()
	var limg: LoginImgAuthConfirmDlg = LoginImgAuthConfirmDlg.new()
	var lscr: LoginScreen = LoginScreen.new()
	var lcn: LoginStageChina = LoginStageChina.new()
	var spop: ShopInventoryPopupDlg = ShopInventoryPopupDlg.new()
	var sim: ShopItemMan = ShopItemMan.new()
	var smod: ShopModifyDlg = ShopModifyDlg.new()
	var spass: ShopNexonPassCheckDlg = ShopNexonPassCheckDlg.new()
	var spim: ShopPlayItemMan = ShopPlayItemMan.new()
	var spres: ShopPresentDlg = ShopPresentDlg.new()
	var srent: ShopRentDlg = ShopRentDlg.new()
	var sinfo: ShopSearchInfo = ShopSearchInfo.new()
	var stype: ShopTypeDlg = ShopTypeDlg.new()
	_check(fg != null and fip.submit_answer("ok", "ok") and fp.submit_recovery("u", "a@b.c") and limg.submit_auth_code("1234"), "Auth & search dialogs", failures)
	lscr.set_credentials("user", "pw")
	_check(lscr.on_window_message(SystemEnums.EWindowMessage.WM_COMMAND) and lscr.submit_requested and lcn.begin_sdo_login("tkt") and spop != null and sim != null, "Login & shop managers", failures)
	_check(smod.apply_modification("Sale", 10) and spass.verify_pass("pw", "pw") and spim is ItemMan and spres.submit_present(1, "bob"), "Shop dialogs 1", failures)
	_check(srent.confirm_rent(1, 7, 100) and sinfo.matches({"price": 50, "name": "hat"}) and stype.select_type(2), "Shop dialogs 2", failures)

	var msg_btn: UIButton = UIButton.new("Go")
	msg_btn.on_window_message(SystemEnums.EWindowMessage.WM_MOUSEMOVE)
	_check(msg_btn.button_state == StageEnums.EUIButtonState.BTN_HOVER, "UIButton WM_MOUSEMOVE hover", failures)
	msg_btn.on_window_message(SystemEnums.EWindowMessage.WM_LBUTTONDOWN)
	_check(msg_btn.button_state == StageEnums.EUIButtonState.BTN_PRESSED, "UIButton WM_LBUTTONDOWN press", failures)
	_check(msg_btn.on_window_message(SystemEnums.EWindowMessage.WM_LBUTTONUP) and msg_btn.click_count == 1, "UIButton WM_LBUTTONUP click", failures)

	var msg_edit: UIEdit = UIEdit.new(8)
	msg_edit.on_window_message(SystemEnums.EWindowMessage.WM_LBUTTONDOWN)
	msg_edit.on_window_message(SystemEnums.EWindowMessage.WM_CHAR, 65)
	_check(msg_edit.text == "A", "UIEdit WM_CHAR input", failures)
	msg_edit.on_window_message(SystemEnums.EWindowMessage.WM_KEYDOWN, 8)
	_check(msg_edit.text == "", "UIEdit WM_KEYDOWN backspace", failures)

	var gbar: CACtrlGlobalBar = CACtrlGlobalBar.new("server")
	_check(gbar.position == Vector2(0.0, 566.0) and gbar.size == Vector2(800.0, 34.0), "CACtrlGlobalBar init rect (0,566,800,34)", failures)
	_check(gbar.get_visible_bar_buttons().size() == CACtrlGlobalBar.CORE_BUTTON_COUNT, "CACtrlGlobalBar always shows 9 core buttons on server", failures)
	_check(gbar.get_button("toggle_ui") != null and gbar.get_button("toggle_ui").position == Vector2(2.0, 4.0) and gbar.get_button("toggle_ui").disabled, "CACtrlGlobalBar 6035 ToggleUI at (2,4) disabled on server", failures)
	_check(gbar.get_button("option") != null and not gbar.get_button("option").disabled, "CACtrlGlobalBar option enabled", failures)
	_check(gbar.get_button("shop") != null and gbar.get_button("shop").disabled, "CACtrlGlobalBar server disables shop", failures)
	_check(gbar.get_button("market") != null and gbar.get_button("market").position == Vector2(212.0, 6.0) and gbar.get_button("market").disabled, "CACtrlGlobalBar 6005 UserMarket at (212,6) disabled on server", failures)
	_check(gbar.get_button("quest") != null and gbar.get_button("quest").position == Vector2(551.0, 6.0) and gbar.get_button("quest").disabled, "CACtrlGlobalBar 6011 Quest at (551,6) disabled on server", failures)
	_check(gbar.get_button("myitem") != null and gbar.get_button("myitem").disabled, "CACtrlGlobalBar server disables myitem", failures)
	_check(gbar.get_button("square") == null, "CACtrlGlobalBar omits dead-code 6003/6004 square/lobby", failures)
	_check(gbar.get_button("guide") == null, "CACtrlGlobalBar omits overlapping 6009 guide from bar", failures)

	# Bind mock CAImageLib with real 2x14 GlobalUI/GlobalBar and authentic 9-button sprites
	var mock_lib: CAImageLib = _make_mock_global_bar_lib()
	gbar.bind_assets(mock_lib)
	_check(gbar.position == Vector2(0.0, 566.0) and gbar.size == Vector2(800.0, 34.0), "CACtrlGlobalBar keeps (0,566,800,34) after bind_assets", failures)

	for st_key: String in ["server", "lobby", "lobby_square", "prepare", "shop"]:
		gbar.configure_for_stage(st_key)
		_check(gbar.get_visible_bar_buttons().size() == CACtrlGlobalBar.CORE_BUTTON_COUNT, "CACtrlGlobalBar[%s] visible button count == 9" % st_key, failures)
		_check_global_bar_layout(gbar, [], "CACtrlGlobalBar[" + st_key + "]", failures)

	gbar.configure_for_stage("lobby")
	_check(not gbar.get_button("toggle_ui").disabled and gbar.get_button("toggle_ui").control_id == CACtrlGlobalBar.ID_TOGGLE_UI, "CACtrlGlobalBar lobby enables 6035 ToggleUI", failures)
	_check(not gbar.get_button("shop").disabled and not gbar.get_button("market").disabled and not gbar.get_button("quest").disabled and not gbar.get_button("myitem").disabled, "CACtrlGlobalBar lobby enables shop/market/quest/myitem", failures)
	gbar.set_two_player_mode(true)
	_check(gbar.get_button("toggle_ui").disabled, "CACtrlGlobalBar lobby 2P disables 6035 ToggleUI (sub_5E01AA)", failures)
	gbar.set_two_player_mode(false)
	gbar.configure_for_stage("lobby_square")
	_check(gbar.get_button("toggle_ui").disabled, "CACtrlGlobalBar lobby_square disables 6035 ToggleUI (sub_5E01AA)", failures)
	gbar.configure_for_stage("prepare")
	_check(gbar.get_button("toggle_ui").disabled and not gbar.get_button("shop").disabled and not gbar.get_button("market").disabled and not gbar.get_button("quest").disabled and not gbar.get_button("myitem").disabled, "CACtrlGlobalBar prepare disables toggle_ui & enables shop/market/quest/myitem", failures)
	gbar.configure_for_stage("shop")
	_check(gbar.get_button("toggle_ui").disabled and gbar.get_button("shop").disabled and not gbar.get_button("market").disabled and not gbar.get_button("quest").disabled and not gbar.get_button("myitem").disabled, "CACtrlGlobalBar shop disables toggle_ui/shop & enables market/quest/myitem", failures)
	gbar.configure_for_stage("user_market")
	_check(not gbar.get_button("shop").disabled and gbar.get_button("market").disabled, "CACtrlGlobalBar user_market disables market & enables shop", failures)

	# Verify exact VN bar sounds, sprites, labels, and BtMessengerArrv unread state
	for silent_k: String in ["toggle_ui", "back", "shop", "market", "exit"]:
		_check(gbar.get_button(silent_k).click_sound_wave == "" and gbar.get_button(silent_k).hover_sound_wave == "", "CACtrlGlobalBar %s silent click/hover" % silent_k, failures)
	for pop_k: String in ["option", "quest", "myitem", "messenger"]:
		_check(gbar.get_button(pop_k).click_sound_wave == "Bt_c_Pop" and gbar.get_button(pop_k).hover_sound_wave == "", "CACtrlGlobalBar %s click=Bt_c_Pop hover=silent" % pop_k, failures)
	_check(gbar.get_button("toggle_ui").text == "" and gbar.get_button("back").text == "" and gbar.get_button("exit").text == "", "CACtrlGlobalBar icon-only buttons have empty fallback labels", failures)
	_check(gbar.get_button("myitem").tooltip_text == "Đồ của tôi", "CACtrlGlobalBar 6012 MyItem tooltip == 'Đồ của tôi'", failures)
	var messenger_btn: CACtrlButton = gbar.get_button("messenger")
	_check(messenger_btn.sprite_res == mock_lib.load_sprite("GlobalUI/BtMessenger"), "CACtrlGlobalBar 6013 default sprite BtMessenger", failures)
	gbar.set_messenger_unread(true)
	_check(messenger_btn.sprite_res == mock_lib.load_sprite("GlobalUI/BtMessengerArrv"), "CACtrlGlobalBar 6013 unread sprite BtMessengerArrv", failures)
	gbar.set_messenger_unread(false)

	# CGlobalButtonMenuDlg popup toggle via 6000 (BtMenu) with exact 11 menu entries
	_check(CACtrlGlobalBar.MENU_ITEM_SPECS.size() == 11, "CGlobalButtonMenuDlg has 11 entries", failures)
	for mkey: String in ["shop", "myitem", "profile", "guild", "quest", "market", "messenger", "option", "guide", "back", "exit"]:
		var mb_chk: CACtrlButton = gbar.get_menu_button(mkey)
		_check(mb_chk != null and mb_chk.hover_sound_wave == "Bt_r_List", "CGlobalButtonMenuDlg contains %s with hover=Bt_r_List" % mkey, failures)
	_check(gbar.get_menu_button("option").control_id != CACtrlGlobalBar.ID_MENU and gbar.get_menu_button("guide").control_id != CACtrlGlobalBar.ID_PROMO_MARBLE_COIN and gbar.get_menu_button("myitem").control_id != CACtrlGlobalBar.ID_MYITEM, "CGlobalButtonMenuDlg IDs do not collide with bar 6000/6009/6012", failures)
	for msilent: String in ["quest", "market", "back", "exit"]:
		_check(gbar.get_menu_button(msilent).click_sound_wave == "", "CGlobalButtonMenuDlg %s click sound is silent" % msilent, failures)
	for mpop: String in ["shop", "myitem", "profile", "guild", "messenger", "option", "guide"]:
		_check(gbar.get_menu_button(mpop).click_sound_wave == "Bt_c_Pop", "CGlobalButtonMenuDlg %s click sound is Bt_c_Pop" % mpop, failures)
	_check(gbar.get_menu_popup_rect() == Rect2(0.0, -295.0, 117.0, 295.0), "CGlobalButtonMenuDlg VN+guild rect 117x295", failures)
	_check(gbar.get_menu_button("back").orig_pos.y - gbar.get_menu_button("guide").orig_pos.y == 28.0, "CGlobalButtonMenuDlg has +3px gap before Back", failures)
	_check(gbar.get_menu_bg_candidates()[0] == "GlobalUI/MenuDlg_Back", "CGlobalButtonMenuDlg VN+guild bg MenuDlg_Back", failures)

	var menu_hits: Array[String] = []
	gbar.action_triggered.connect(func(ak: String) -> void: menu_hits.append(ak))
	gbar.get_button("option").pressed.emit()
	_check(gbar.is_menu_open() and menu_hits.is_empty(), "CACtrlGlobalBar 6000 toggles menu popup", failures)
	gbar.get_menu_button("guide").pressed.emit()
	_check(not gbar.is_menu_open() and menu_hits.size() == 1 and menu_hits[0] == "guide", "CACtrlGlobalBar menu dispatches guide", failures)
	gbar.get_button("option").pressed.emit()
	gbar.get_menu_button("profile").pressed.emit()
	_check(not gbar.is_menu_open() and menu_hits.size() == 2 and menu_hits[1] == "profile", "CACtrlGlobalBar menu dispatches profile", failures)
	gbar.get_button("option").pressed.emit()
	gbar.get_menu_button("option").pressed.emit()
	_check(not gbar.is_menu_open() and menu_hits.size() == 3 and menu_hits[2] == "option", "CACtrlGlobalBar menu dispatches option", failures)

	# EventConfigManager integration (data/global_bar_events.json + conditional menu height + channel flags)
	var ev_mgr := EventConfigManager.new()
	ev_mgr.load_config()
	for gev_d: Dictionary in ev_mgr.global_bar_events:
		ev_mgr.set_global_bar_event_enabled(str(gev_d.get("id", "")), false, false)
	ev_mgr.set_server_channel_flag("is_global_version_sub_40176C", false, false)
	ev_mgr.set_server_channel_flag("has_guild_sub_99AF0F", true, false)
	ev_mgr.set_server_channel_flag("is_battle_channel_130_sub_8DAF28", false, false)
	ev_mgr.set_server_channel_flag("is_channel_type_82_sub_8DADA3", false, false)
	gbar.bind_event_config(ev_mgr)
	gbar.configure_for_stage("lobby")
	_check(gbar.get_visible_event_buttons().is_empty(), "CACtrlGlobalBar hides all event buttons when disabled in JSON", failures)

	# U3 stripped/dead slots (pos == null, 0 creators in VN binary) must stay hidden even if enabled
	var u3_dead_ids: Array[String] = ["confused_fight_alt_6021", "sea_champion", "bnb_olympic", "funfun_binggo", "slot_3257"]
	for dead_id: String in u3_dead_ids:
		ev_mgr.set_global_bar_event_enabled(dead_id, true, false)
	_check(gbar.get_visible_event_buttons().is_empty(), "CACtrlGlobalBar keeps U3 dead/stripped slots hidden when pos is null", failures)
	for dead_id: String in u3_dead_ids:
		ev_mgr.set_global_bar_event_enabled(dead_id, false, false)

	# Verified coords: 6009 promo_marble_coin (469,8), 6010 gachapon (393,8), 6027 special_login (426,5)
	ev_mgr.set_global_bar_event_enabled("promo_marble_coin", true, false)
	var b_promo: CACtrlButton = gbar.get_event_button("promo_marble_coin")
	_check(b_promo != null and b_promo.visible and b_promo.orig_pos == Vector2(469.0, 8.0), "CACtrlGlobalBar 6009 promo_marble_coin at (469,8)", failures)
	_check_global_bar_layout(gbar, gbar.get_visible_event_buttons(), "CACtrlGlobalBar[lobby+6009]", failures)
	ev_mgr.set_global_bar_event_enabled("gachapon", true, false)
	var b_gacha: CACtrlButton = gbar.get_event_button("gachapon")
	_check(b_gacha != null and b_gacha.visible and b_gacha.orig_pos == Vector2(393.0, 8.0), "CACtrlGlobalBar 6010 gachapon at (393,8)", failures)
	ev_mgr.set_global_bar_event_enabled("promo_marble_coin", false, false)
	ev_mgr.set_global_bar_event_enabled("gachapon", false, false)
	ev_mgr.set_global_bar_event_enabled("special_login", true, false)
	var b_slogin: CACtrlButton = gbar.get_event_button("special_login")
	_check(b_slogin != null and b_slogin.visible and b_slogin.orig_pos == Vector2(426.0, 5.0), "CACtrlGlobalBar 6027 special_login at (426,5)", failures)
	_check_global_bar_layout(gbar, gbar.get_visible_event_buttons(), "CACtrlGlobalBar[lobby+6027]", failures)
	ev_mgr.set_global_bar_event_enabled("special_login", false, false)

	# U1 VN coords (v5 = 43) at stage 11 (lobby)
	var u1_expected_pos: Dictionary = {
		"coupon_shop": Vector2(262.0, 6.0),
		"magic_box": Vector2(259.0, 6.0),
		"magic_market": Vector2(323.0, 6.0),
		"plant_tree": Vector2(255.0, 4.0),
		"iam_boss": Vector2(255.0, 0.0),
		"big_event": Vector2(255.0, 3.0),
		"quest_marble": Vector2(255.0, 4.0),
		"level_bar": Vector2(255.0, 3.0),
		"capoint_bar": Vector2(255.0, 3.0),
	}
	for u1_id: String in u1_expected_pos.keys():
		for gev_r: Dictionary in ev_mgr.global_bar_events:
			ev_mgr.set_global_bar_event_enabled(str(gev_r.get("id", "")), false, false)
		ev_mgr.set_global_bar_event_enabled(u1_id, true, false)
		if u1_id == "big_event":
			ev_mgr.set_global_bar_event_enabled("dynamic_img_ctx", true, false)
		gbar.configure_for_stage("lobby")
		var u1_btn: CACtrlButton = gbar.get_event_button(u1_id)
		var exp_p: Vector2 = u1_expected_pos[u1_id] as Vector2
		_check(u1_btn != null and u1_btn.visible and u1_btn.orig_pos == exp_p, "CACtrlGlobalBar U1 VN %s at %s" % [u1_id, str(exp_p)], failures)

	# U1 Global non-ch130 (v5 = 0) hides coupon_shop, magic_box, magic_market
	for gev_r: Dictionary in ev_mgr.global_bar_events:
		ev_mgr.set_global_bar_event_enabled(str(gev_r.get("id", "")), false, false)
	ev_mgr.set_server_channel_flag("is_global_version_sub_40176C", true, false)
	ev_mgr.set_server_channel_flag("is_battle_channel_130_sub_8DAF28", false, false)
	for gid_v: String in ["coupon_shop", "magic_box", "magic_market"]:
		ev_mgr.set_global_bar_event_enabled(gid_v, true, false)
	gbar.configure_for_stage("lobby")
	for gid_v: String in ["coupon_shop", "magic_box", "magic_market"]:
		var gb_v: CACtrlButton = gbar.get_event_button(gid_v)
		_check(gb_v == null or not gb_v.visible, "CACtrlGlobalBar U1 global non-ch130 hides %s" % gid_v, failures)
	ev_mgr.set_server_channel_flag("is_global_version_sub_40176C", false, false)

	# U2: 6017 BtMagic suppresses 6022 SnowyChamp, 6023 IamBoss, 6028 AttendKing
	for gev_r: Dictionary in ev_mgr.global_bar_events:
		ev_mgr.set_global_bar_event_enabled(str(gev_r.get("id", "")), false, false)
	for eid_m: String in ["magic_box", "snowy_champ", "iam_boss", "attend_king"]:
		ev_mgr.set_global_bar_event_enabled(eid_m, true, false)
	gbar.configure_for_stage("lobby")
	var b_m6017: CACtrlButton = gbar.get_event_button("magic_box")
	_check(b_m6017 != null and b_m6017.visible, "CACtrlGlobalBar U2 6017 magic_box visible at lobby", failures)
	for sup_id: String in ["snowy_champ", "iam_boss", "attend_king"]:
		var b_sup: CACtrlButton = gbar.get_event_button(sup_id)
		_check(b_sup == null or not b_sup.visible, "CACtrlGlobalBar U2 6017 suppresses %s" % sup_id, failures)

	# U2: 6018 BtMagicMarket hides 6006 CouponShop at stage 11
	for gev_r: Dictionary in ev_mgr.global_bar_events:
		ev_mgr.set_global_bar_event_enabled(str(gev_r.get("id", "")), false, false)
	for eid_mm: String in ["coupon_shop", "magic_box", "magic_market"]:
		ev_mgr.set_global_bar_event_enabled(eid_mm, true, false)
	gbar.configure_for_stage("lobby")
	var b_mm11_mb: CACtrlButton = gbar.get_event_button("magic_box")
	var b_mm11_mm: CACtrlButton = gbar.get_event_button("magic_market")
	var b_mm11_cp: CACtrlButton = gbar.get_event_button("coupon_shop")
	_check(b_mm11_mb != null and b_mm11_mb.visible and b_mm11_mm != null and b_mm11_mm.visible and (b_mm11_cp == null or not b_mm11_cp.visible), "CACtrlGlobalBar U2 6018 hides 6006 coupon_shop at lobby", failures)

	# U2: stage 21 (magic_market) shows 6017 only, hides 6018, keeps 6006 visible
	gbar.configure_for_stage("magic_market")
	var b_s21_mb: CACtrlButton = gbar.get_event_button("magic_box")
	var b_s21_mm: CACtrlButton = gbar.get_event_button("magic_market")
	var b_s21_cp: CACtrlButton = gbar.get_event_button("coupon_shop")
	_check(b_s21_mb != null and b_s21_mb.visible and (b_s21_mm == null or not b_s21_mm.visible) and b_s21_cp != null and b_s21_cp.visible, "CACtrlGlobalBar U2 stage 21 shows 6017 & 6006, hides 6018", failures)

	# U2: stage 14 (shop) requires shop_magic_sub_stage_11 for 6017/6018
	for gev_r: Dictionary in ev_mgr.global_bar_events:
		ev_mgr.set_global_bar_event_enabled(str(gev_r.get("id", "")), false, false)
	ev_mgr.set_global_bar_event_enabled("magic_box", true, false)
	ev_mgr.set_global_bar_event_enabled("magic_market", true, false)
	ev_mgr.set_server_channel_flag("shop_magic_sub_stage_11", false, false)
	gbar.configure_for_stage("shop")
	var b_s14_mb0: CACtrlButton = gbar.get_event_button("magic_box")
	var b_s14_mm0: CACtrlButton = gbar.get_event_button("magic_market")
	_check((b_s14_mb0 == null or not b_s14_mb0.visible) and (b_s14_mm0 == null or not b_s14_mm0.visible), "CACtrlGlobalBar U2 stage 14 hides 6017/6018 when shop_magic_sub_stage_11=false", failures)
	ev_mgr.set_server_channel_flag("shop_magic_sub_stage_11", true, false)
	gbar.configure_for_stage("shop")
	var b_s14_mb1: CACtrlButton = gbar.get_event_button("magic_box")
	var b_s14_mm1: CACtrlButton = gbar.get_event_button("magic_market")
	_check(b_s14_mb1 != null and b_s14_mb1.visible and b_s14_mm1 != null and b_s14_mm1.visible, "CACtrlGlobalBar U2 stage 14 shows 6017/6018 when shop_magic_sub_stage_11=true", failures)
	ev_mgr.set_server_channel_flag("shop_magic_sub_stage_11", false, false)

	# U2: 6029 BigEvent requires both big_event and dynamic_img_ctx
	for gev_r: Dictionary in ev_mgr.global_bar_events:
		ev_mgr.set_global_bar_event_enabled(str(gev_r.get("id", "")), false, false)
	ev_mgr.set_global_bar_event_enabled("big_event", true, false)
	gbar.configure_for_stage("lobby")
	var b_be0: CACtrlButton = gbar.get_event_button("big_event")
	_check(b_be0 == null or not b_be0.visible, "CACtrlGlobalBar U2 6029 big_event hidden without dynamic_img_ctx", failures)
	ev_mgr.set_global_bar_event_enabled("dynamic_img_ctx", true, false)
	gbar.configure_for_stage("lobby")
	var b_be1: CACtrlButton = gbar.get_event_button("big_event")
	_check(b_be1 != null and b_be1.visible and b_be1.orig_pos == Vector2(255.0, 3.0), "CACtrlGlobalBar U2 6029 big_event visible at (255,3) with dynamic_img_ctx", failures)

	# U2: ch80 / ch81 hide promo, coupon, magic, magic_market; tournament 6016 visible iff ch80
	for gev_r: Dictionary in ev_mgr.global_bar_events:
		ev_mgr.set_global_bar_event_enabled(str(gev_r.get("id", "")), false, false)
	for eid_ch: String in ["promo_marble_coin", "coupon_shop", "tournament", "magic_box", "magic_market"]:
		ev_mgr.set_global_bar_event_enabled(eid_ch, true, false)
	ev_mgr.set_server_channel_flag("is_channel_type_80_sub_8DAD87", true, false)
	ev_mgr.set_server_channel_flag("is_channel_type_81_sub_8DAD95", false, false)
	gbar.configure_for_stage("lobby")
	var b_ch80_t: CACtrlButton = gbar.get_event_button("tournament")
	_check(b_ch80_t != null and b_ch80_t.visible, "CACtrlGlobalBar U2 ch80 shows 6016 tournament", failures)
	for hid_ch80: String in ["promo_marble_coin", "coupon_shop", "magic_box", "magic_market"]:
		var bh80: CACtrlButton = gbar.get_event_button(hid_ch80)
		_check(bh80 == null or not bh80.visible, "CACtrlGlobalBar U2 ch80 hides %s" % hid_ch80, failures)
	ev_mgr.set_server_channel_flag("is_channel_type_80_sub_8DAD87", false, false)
	ev_mgr.set_server_channel_flag("is_channel_type_81_sub_8DAD95", true, false)
	gbar.configure_for_stage("lobby")
	for hid_ch81: String in ["promo_marble_coin", "coupon_shop", "tournament", "magic_box", "magic_market"]:
		var bh81: CACtrlButton = gbar.get_event_button(hid_ch81)
		_check(bh81 == null or not bh81.visible, "CACtrlGlobalBar U2 ch81 hides %s" % hid_ch81, failures)
	ev_mgr.set_server_channel_flag("is_channel_type_81_sub_8DAD95", false, false)

	# Conditional popup sizes & channel flags
	gbar.configure_for_stage("lobby")
	ev_mgr.set_server_channel_flag("has_guild_sub_99AF0F", false, false)
	_check(gbar.get_menu_popup_rect() == Rect2(0.0, -271.0, 117.0, 271.0) and not gbar.get_menu_button("guild").visible, "CGlobalButtonMenuDlg no-guild rect 117x271", failures)
	ev_mgr.set_server_channel_flag("is_global_version_sub_40176C", true, false)
	_check(gbar.get_menu_popup_rect() == Rect2(0.0, -246.0, 117.0, 246.0) and not gbar.get_menu_button("market").visible and gbar.get_menu_bg_candidates()[0] == "GlobalUI/MenuDlg_Back02", "CGlobalButtonMenuDlg global no-guild rect 117x246", failures)
	ev_mgr.set_server_channel_flag("is_global_version_sub_40176C", false, false)
	ev_mgr.set_server_channel_flag("has_guild_sub_99AF0F", true, false)
	ev_mgr.set_server_channel_flag("is_battle_channel_130_sub_8DAF28", true, false)
	_check(gbar.get_button("market").disabled and not gbar.get_menu_button("guild").visible, "CACtrlGlobalBar ch130 disables market & hides guild", failures)
	ev_mgr.set_server_channel_flag("is_battle_channel_130_sub_8DAF28", false, false)

	# U2: ch82 hides promo/magic/magic_market/coupon and disables shop/market/quest/myitem/profile/guild
	for gev_r: Dictionary in ev_mgr.global_bar_events:
		ev_mgr.set_global_bar_event_enabled(str(gev_r.get("id", "")), false, false)
	for eid_82: String in ["promo_marble_coin", "magic_box", "magic_market", "coupon_shop"]:
		ev_mgr.set_global_bar_event_enabled(eid_82, true, false)
	ev_mgr.set_server_channel_flag("is_channel_type_82_sub_8DADA3", true, false)
	gbar.configure_for_stage("lobby")
	_check(gbar.get_button("shop").disabled and gbar.get_button("market").disabled and gbar.get_button("quest").disabled and gbar.get_button("myitem").disabled and gbar.get_menu_button("profile").disabled and gbar.get_menu_button("guild").disabled, "CACtrlGlobalBar ch82 disables shop/market/quest/myitem/profile/guild", failures)
	for hid_82: String in ["promo_marble_coin", "magic_box", "magic_market", "coupon_shop"]:
		var bh82: CACtrlButton = gbar.get_event_button(hid_82)
		_check(bh82 == null or not bh82.visible, "CACtrlGlobalBar U2 ch82 hides %s" % hid_82, failures)
	ev_mgr.set_server_channel_flag("is_channel_type_82_sub_8DADA3", false, false)

	# U4: menu index 8 ("guide" / Help) disabled on ch200 or CHiddenCatchLobbyStrategy
	ev_mgr.set_server_channel_flag("is_hidden_catch_channel_200_sub_8DAF47", false, false)
	ev_mgr.set_server_channel_flag("is_hidden_catch_lobby_strategy", false, false)
	gbar.configure_for_stage("lobby")
	_check(not gbar.get_menu_button("guide").disabled, "CACtrlGlobalBar U4 guide enabled when ch200/hc_lobby false", failures)
	ev_mgr.set_server_channel_flag("is_hidden_catch_channel_200_sub_8DAF47", true, false)
	gbar.configure_for_stage("lobby")
	_check(gbar.get_menu_button("guide").disabled, "CACtrlGlobalBar U4 guide disabled when ch200 true", failures)
	ev_mgr.set_server_channel_flag("is_hidden_catch_channel_200_sub_8DAF47", false, false)
	ev_mgr.set_server_channel_flag("is_hidden_catch_lobby_strategy", true, false)
	gbar.configure_for_stage("lobby")
	_check(gbar.get_menu_button("guide").disabled, "CACtrlGlobalBar U4 guide disabled when is_hidden_catch_lobby_strategy true", failures)
	ev_mgr.set_server_channel_flag("is_hidden_catch_lobby_strategy", false, false)
	for gev_r: Dictionary in ev_mgr.global_bar_events:
		ev_mgr.set_global_bar_event_enabled(str(gev_r.get("id", "")), false, false)
	gbar.bind_event_config(null)

	var pag5: CACtrlPaginator = CACtrlPaginator.new(100, CACtrlPaginator.EPaginatorMode.MODE_NUMBERED_5)
	pag5.set_pagination(0, 56, 8)
	_check(pag5.total_pages == 7 and pag5.current_page == 0, "CACtrlPaginator numbered init", failures)
	pag5.shift_group(5, false)
	_check(pag5.page_group == 5 and pag5.current_page == 5, "CACtrlPaginator shift group", failures)

	var pag_c: CACtrlPaginator = CACtrlPaginator.new(200, CACtrlPaginator.EPaginatorMode.MODE_COMPACT)
	pag_c.set_pagination(0, 18, 8, "món")
	pag_c.go_to_page(2, false)
	_check(pag_c.total_pages == 3 and pag_c.current_page == 2, "CACtrlPaginator compact paging", failures)

	var vbar: CACtrlScrollBar = CACtrlScrollBar.new(300, CACtrlScrollBar.EOrientation.VERTICAL)
	vbar.configure_range(0, 40, 10, 5)
	_check(vbar.scroll_by(15) == 15 and vbar.scroll_by(100) == 40, "CACtrlScrollBar scroll clamp", failures)

	var srv_view: SelectServerStageView = SelectServerStageView.new()
	var test_ctx: AppContext = AppContext.new()
	srv_view.ctx = test_ctx
	srv_view.img_lib = mock_lib
	srv_view._bind_static_buttons()
	_check_global_bar_layout(srv_view._global_bar, [], "SelectServerStageView._global_bar", failures)
	srv_view.channel_defs = [
		{"id": 1, "channel_id": 1, "type": StageEnums.EChannelType.CHANNEL_NOVICE, "name": "Nov1", "users": 10, "max_users": 200},
		{"id": 2, "channel_id": 2, "type": StageEnums.EChannelType.CHANNEL_FREE, "name": "Free1", "users": 10, "max_users": 200},
		{"id": 70, "channel_id": 70, "type": StageEnums.EChannelType.CHANNEL_LADDER, "name": "Lad70", "users": 10, "max_users": 200},
		{"id": 901, "channel_id": 901, "type": StageEnums.EChannelType.CHANNEL_FREE, "name": "HC1", "users": 10, "max_users": 200, "is_hc": true},
	]
	test_ctx.user_dynamic_info.level = 3
	srv_view._did_auto_recommend = false
	srv_view._apply_recommended_channel()
	_check(srv_view._recommended_channel_id == 1 and srv_view._active_tab == 0, "SelectServer recommend lv<=5", failures)
	test_ctx.user_dynamic_info.level = 20
	srv_view._did_auto_recommend = false
	srv_view._apply_recommended_channel()
	_check(srv_view._recommended_channel_id == 70 and srv_view._active_tab == 2, "SelectServer recommend lv<=30", failures)
	test_ctx.user_dynamic_info.level = 40
	srv_view._did_auto_recommend = false
	srv_view._apply_recommended_channel()
	_check(srv_view._recommended_channel_id == -1 and srv_view._active_tab == 1, "SelectServer recommend lv>30 none", failures)

	var hits: Dictionary = {"exit": 0, "back": 0, "hc": 0, "square": 0, "quest": 0, "messenger": 0, "user_market": 0}
	srv_view.exit_requested.connect(func() -> void: hits["exit"] = int(hits["exit"]) + 1)
	srv_view.back_to_login_requested.connect(func() -> void: hits["back"] = int(hits["back"]) + 1)
	srv_view.open_messenger_requested.connect(func() -> void: hits["messenger"] = int(hits["messenger"]) + 1)
	srv_view._on_global_bar_action("messenger")
	srv_view._on_global_bar_action("exit")
	_check(srv_view._exit_scrim != null and srv_view._exit_scrim.visible and int(hits["exit"]) == 0, "SelectServer exit opens confirm dialog", failures)
	srv_view._exit_ok_btn.pressed.emit()
	srv_view._on_global_bar_action("back")
	_check(int(hits["exit"]) == 1 and int(hits["back"]) == 1 and int(hits["messenger"]) == 1 and not srv_view._exit_scrim.visible, "SelectServer exit/back/messenger signals", failures)

	srv_view.channel_entered.connect(func(cd: Dictionary) -> void:
		if bool(cd.get("is_hc", false)):
			hits["hc"] = int(hits["hc"]) + 1
	)
	srv_view._toggle_game_mode(1)
	var hc_list: Array[Dictionary] = srv_view._get_active_tab_channels()
	_check(hc_list.size() == 1 and int(hc_list[0].get("channel_id", -1)) == 901, "SelectServer HC channel filter", failures)
	srv_view._begin_channel_connect(hc_list[0])
	srv_view._complete_pending_connect()
	_check(int(hits["hc"]) == 1, "SelectServer HC enters lobby via channel_entered", failures)
	srv_view.free()

	var lobby_view: LobbyStageView = LobbyStageView.new()
	lobby_view.img_lib = mock_lib
	lobby_view.refresh_assets()
	_check_global_bar_layout(lobby_view._global_bar, [], "LobbyStageView._global_bar", failures)
	# Verify fabricated left profile card, page labels, and text gametype badge are absent
	_check(not ("_avatar_view" in lobby_view) and not ("_profile_meta_lbl" in lobby_view), "LobbyStageView removed fabricated top-left avatar/profile card", failures)
	_check(not ("_user_page_lbl" in lobby_view) and not ("_room_page_lbl" in lobby_view) and not ("_gametype_badge_lbl" in lobby_view), "LobbyStageView removed fabricated page labels & text mode badge", failures)
	# Verify CUserListUIWnd layout (11 rows, own account hitbox at 21,175, hidden PCRoom btn 2106 at 152,176)
	_check(lobby_view._user_row_btns.size() == 11, "LobbyStageView CUserListUIWnd has 11 rows (sub_514ED9)", failures)
	_check(lobby_view._own_account_btn != null and lobby_view._own_account_btn.orig_pos == Vector2(21.0, 175.0), "LobbyStageView own account bar at (21,175)", failures)
	_check(lobby_view._btn_pcroom != null and lobby_view._btn_pcroom.control_id == 2106 and not lobby_view._btn_pcroom.visible, "LobbyStageView 2106 PCRoom button hidden by default (sub_6B3623)", failures)
	# Verify set_lobby_data with empty rooms & no set_lobby_users does NOT fabricate fake rooms or dump friends
	lobby_view.set_lobby_data("Kênh Tự Do 01", {"name": "Player1", "level": 12, "exp_permille": 456}, [])
	_check(lobby_view._filtered_rooms.is_empty() and lobby_view._all_users.is_empty(), "LobbyStageView does not fabricate rooms or channel users", failures)
	for si in range(LobbyStageView.ROOMS_PER_PAGE):
		_check(lobby_view._slot_btns[si].disabled and lobby_view._slot_btns[si].modulate == Color.WHITE and not lobby_view._slot_info_btns[si].visible, "LobbyStageView empty room slot %d disabled cleanly" % si, failures)
	lobby_view.open_square_requested.connect(func() -> void: hits["square"] = int(hits["square"]) + 1)
	lobby_view.feature_dialog_requested.connect(func(dk: String) -> void:
		if dk == "quest":
			hits["quest"] = int(hits["quest"]) + 1
		elif dk == "user_market":
			hits["user_market"] = int(hits["user_market"]) + 1
	)
	lobby_view._global_bar.get_button("toggle_ui").pressed.emit()
	lobby_view._global_bar.get_button("quest").pressed.emit()
	lobby_view._global_bar.get_button("market").pressed.emit()
	_check(int(hits["square"]) == 1 and int(hits["quest"]) == 1 and int(hits["user_market"]) == 1, "LobbyStageView global bar 6035/6011/6005 (user_market) dispatch", failures)
	lobby_view.free()

	var sq_view := LobbySquareView.new()
	_check(sq_view._global_bar != null and sq_view._global_bar.no_fallback_draw, "LobbySquareView sets global bar no_fallback_draw", failures)
	sq_view.free()

	var shop_view: ShopStageView = ShopStageView.new()
	var shop_ctx: AppContext = AppContext.new()
	shop_ctx.ensure_shop_catalog_loaded()
	shop_view.bind_context(shop_ctx, mock_lib, null)
	_check(shop_view._global_bar != null and shop_view._global_bar.no_fallback_draw, "ShopStageView sets global bar no_fallback_draw", failures)
	_check_global_bar_layout(shop_view._global_bar, [], "ShopStageView._global_bar", failures)

	# Verify 5 main tabs (5000..5004) from shop_group_item.json & exact C positions
	_check(shop_view.shop_groups.size() == 5, "ShopStageView loads 5 main tabs from shop_group_item.json", failures)
	for ti in range(5):
		var tid: int = 5000 + ti
		var tbtn: CACtrlButton = shop_view._main_tab_btns.get(tid, null) as CACtrlButton
		_check(tbtn != null and tbtn.orig_pos == Vector2(36.0 + float(ti) * 82.0, 42.0), "ShopStageView main tab %d pos" % tid, failures)

	# Verify exact CShopStageNew VN coordinates & Control IDs
	_check(shop_view._btn_search != null and shop_view._btn_search.control_id == 6103 and shop_view._btn_search.orig_pos == Vector2(470.0, 46.0), "Shop 6103 Search pos (470,46)", failures)
	_check(shop_view._btn_filter_cash != null and shop_view._btn_filter_cash.control_id == 4900 and shop_view._btn_filter_cash.orig_pos == Vector2(408.0, 88.0), "Shop 4900 Cash filter pos", failures)
	_check(shop_view._btn_filter_lucci != null and shop_view._btn_filter_lucci.control_id == 4901 and shop_view._btn_filter_lucci.orig_pos == Vector2(452.0, 88.0), "Shop 4901 Lucci filter pos", failures)
	_check(shop_view._btn_char_toggle != null and shop_view._btn_char_toggle.control_id == 6100 and shop_view._btn_char_toggle.orig_pos == Vector2(557.0, 5.0), "Shop 6100 Char toggle collapsed pos (557,5)", failures)
	shop_view._btn_char_toggle.pressed.emit()
	_check(shop_view.char_selector_expanded and shop_view._btn_char_toggle.orig_pos == Vector2(557.0, 149.0), "Shop 6100 Char toggle expanded pos (557,149)", failures)
	shop_view._btn_char_toggle.pressed.emit()
	_check(shop_view._btn_undo != null and shop_view._btn_undo.control_id == 6102 and shop_view._btn_undo.orig_pos == Vector2(528.0, 287.0), "Shop 6102 Undo pos (528,287)", failures)
	_check(shop_view._btn_hide != null and shop_view._btn_hide.control_id == 6101 and shop_view._btn_hide.orig_pos == Vector2(528.0, 311.0), "Shop 6101 Hide pos (528,311)", failures)
	_check(shop_view._btn_charge_cash != null and shop_view._btn_charge_cash.control_id == 6104 and shop_view._btn_charge_cash.orig_pos == Vector2(542.0, 482.0), "Shop 6104 ChargeCash pos (542,482)", failures)
	_check(shop_view._btn_coupon != null and shop_view._btn_coupon.control_id == 4002 and shop_view._btn_coupon.orig_pos == Vector2(662.0, 485.0), "Shop 4002 Coupon pos (662,485)", failures)
	_check(shop_view._btn_lucky != null and shop_view._btn_lucky.control_id == 6107 and shop_view._btn_lucky.orig_pos == Vector2(558.0, 526.0), "Shop 6107 Lucky pos (558,526)", failures)
	_check(shop_view._btn_scr_left != null and shop_view._btn_scr_left.orig_pos == Vector2(130.0, 528.0), "Shop 4000 ScrLeft pos (130,528)", failures)
	_check(shop_view._btn_scr_right != null and shop_view._btn_scr_right.orig_pos == Vector2(354.0, 528.0), "Shop 4001 ScrRight pos (354,528)", failures)
	_check(shop_view._page_btns.size() == 5 and shop_view._page_btns[0].orig_pos == Vector2(172.0, 530.0) and shop_view._page_btns[4].orig_pos == Vector2(308.0, 530.0), "Shop 4005..4009 5-button pagination positions", failures)
	_check(not ("_btn_act_bomb" in shop_view) and not ("_btn_act_shield" in shop_view), "ShopStageView removed 4 invented preview action buttons", failures)

	# Verify Mode A (CSlotListMain on 5050) vs Mode B (CSlotListNormal 10 slots/page on 5001/5100)
	_check(shop_view.is_main_featured_mode() and shop_view._main_list_root.visible and not shop_view._pagination_root.visible, "Shop starts in CSlotListMain with pagination hidden", failures)
	shop_view.select_main_tab(5001)
	_check(not shop_view.is_main_featured_mode() and shop_view._normal_list_root.visible and shop_view._pagination_root.visible and shop_view._normal_slot_entries.size() == 10, "Shop switches to CSlotListNormal (10 slots/page + pagination visible)", failures)

	# Verify code_prefix filtering on 5004 Slot (5200 IDDeco/IDDeco vs 5201 IDDeco/Shop_IDDeco)
	shop_view.select_main_tab(5004)
	shop_view.select_sub_tab(5201)
	var all_shop_iddeco: bool = not shop_view.filtered_items.is_empty()
	for si_chk: ShopItem in shop_view.filtered_items:
		if not si_chk.item_code.begins_with("IDDeco/Shop_IDDeco"):
			all_shop_iddeco = false
	_check(all_shop_iddeco, "Shop 5201 code_prefix filters IDDeco/Shop_IDDeco accurately", failures)

	# Verify Hide (6101) clears preview_loadout and Coupon (4002) toggles coupon_mode_enabled
	shop_view.preview_loadout = {0: 12345}
	shop_view._btn_hide.pressed.emit()
	_check(shop_view.preview_loadout.is_empty() and shop_view._preview_avatar.cosmetic_loadout.is_empty(), "Shop 6101 Hide clears preview_loadout and CAGameSlotView", failures)
	_check(shop_view._preview_avatar is CAGameSlotView and shop_view._preview_avatar.size == Vector2(98.0, 98.0) and shop_view._preview_avatar.position == Vector2(5.0, 0.0), "ShopStageView uses unified 98x98 CAGameSlotView", failures)
	shop_view._btn_coupon.pressed.emit()
	_check(shop_view.coupon_mode_enabled and shop_view.shop_stage_sim.slot_wnd.coupon_mode_enabled, "Shop 4002 Coupon toggles state", failures)

	var inv_wnd := InventoryWndView.new()
	inv_wnd.bind_context(shop_ctx, mock_lib)
	_check(inv_wnd._avatar_view is CAGameSlotView and inv_wnd._avatar_view.show_id_slot and inv_wnd._avatar_view.size == Vector2(98.0, 118.0), "InventoryWndView uses unified CAGameSlotView with CIDSlot", failures)
	inv_wnd.free()

	shop_ctx.selected_character_id = GameplayEnums.ECharacterId.CHAR_C02 # Uni (A02)
	shop_ctx.item_inventory.items.clear()
	shop_ctx.item_inventory.lucci_balance = 5000
	shop_ctx.item_inventory.max_bag_slots = 40
	shop_ctx.couple_mgr.partner_name = ""
	var ui_pet: UserItem = shop_ctx.item_inventory.add_user_item(4001, "Rescue Puppy Pet", UserItem.CATEGORY_PET, 1, CosmeticRegistry.SLOT_PET)
	shop_ctx.item_inventory.equip_by_sn(ui_pet.item_sn)
	var ui_hat: UserItem = shop_ctx.item_inventory.add_user_item(2001, "Mũ Thuyền Trưởng (A02)", UserItem.CATEGORY_AVATAR, 1, CosmeticRegistry.SLOT_HEAD)
	shop_ctx.item_inventory.add_user_item(1001, "Needle Pack", UserItem.CATEGORY_CONSUME, 2, UserItem.SLOT_NONE)
	var ui_s01: UserItem = shop_ctx.item_inventory.add_user_item(6201, "Hình Nền Bầu Trời Xanh", UserItem.CATEGORY_DECO, 1, CosmeticRegistry.SLOT_SLOT_BG)
	var ui_s04: UserItem = shop_ctx.item_inventory.add_user_item(6202, "Hình Nền Lâu Đài Phép Thuật", UserItem.CATEGORY_DECO, 1, CosmeticRegistry.SLOT_SLOT_BG)
	shop_ctx.item_inventory.add_user_item(6401, "Biểu Cảm: Cười Vui Vẻ", UserItem.CATEGORY_DECO, 1, CosmeticRegistry.SLOT_EMOTE)
	var prof_dlg := ProfilePartySystemDlgView.new()
	var em_msgs: Array[String] = []
	prof_dlg.emotion_triggered.connect(func(m: String) -> void: em_msgs.append(m))
	prof_dlg.bind_context(shop_ctx, mock_lib)
	_check(prof_dlg._avatar_view is CAGameSlotView and prof_dlg._avatar_view.size == Vector2(98.0, 98.0) and not prof_dlg._avatar_view.show_id_slot, "ProfilePartySystemDlgView uses single left-column 98x98 CAGameSlotView without extra ID bar", failures)
	_check(prof_dlg._left_chk_1.caption.is_empty() and prof_dlg._left_chk_2.caption.is_empty() and prof_dlg._left_chk_3.caption.is_empty(), "ProfilePartySystemDlgView gender checkboxes are icon-only", failures)
	_check(prof_dlg._lucci_val_lbl.position.y >= 300.0 and prof_dlg._inv_pager_fg != null and prof_dlg._pet_pager_fg != null, "ProfilePartySystemDlgView places green gold bar at y>=300 with foreground pagers", failures)
	_check(prof_dlg._pet_name_edit.text == "Thú Cưng #01", "ProfilePartySystemDlgView shows Vietnamese pet name from item_master_table (got '%s')" % prof_dlg._pet_name_edit.text, failures)

	# 1. SUBTAB_ITEM: 4x2 (8 slots) + 5-page pager + docked CPetWnd 2x2 (4 slots) + Vietnamese names
	prof_dlg.open_profile(MyPageWnd.SUBTAB_ITEM)
	_check(prof_dlg._inv_slot_nodes.size() == 8 and prof_dlg._inv_page_btns.size() == 5 and prof_dlg._pet_slot_nodes.size() == 4 and prof_dlg._pet_page_btns.size() == 2, "ProfilePartySystemDlgView uses C++ 4x2 bag (5 pages) + docked 2x2 pet bag (2 pages)", failures)
	var item_hat_idx: int = prof_dlg.visible_items.find(ui_hat)
	_check(item_hat_idx == 0 and prof_dlg._inv_slot_nodes[item_hat_idx].tooltip_text.begins_with("Mũ Tai Mèo Trắng"), "ProfilePartySystemDlgView Vật phẩm slot tooltip uses Vietnamese name from item_master_table (got '%s')" % prof_dlg._inv_slot_nodes[maxi(0, item_hat_idx)].tooltip_text, failures)
	prof_dlg._on_inv_slot_clicked(item_hat_idx)
	prof_dlg._toggle_lock_selected()
	_check(ui_hat.locked, "ProfilePartySystemDlgView _toggle_lock_selected locks selected item", failures)
	prof_dlg._on_command(MyPageWnd.ID_BTN_ITEM_CAT_BASE + 3)
	_check(prof_dlg.visible_items.size() == 1 and prof_dlg._inv_slot_nodes[0].tooltip_text.begins_with("Kim Tự Cứu"), "ProfilePartySystemDlgView category 3 resolves consumable 1001 to 'Kim Tự Cứu' (got '%s')" % prof_dlg._inv_slot_nodes[0].tooltip_text, failures)
	prof_dlg._on_command(MyPageWnd.ID_BTN_ITEM_CAT_BASE)

	# 2. Search toggle (4511) & query filter & Bag expansion (4503) & single Avatar preview facing rotation
	prof_dlg._on_command(ProfilePartySystemDlgView.ID_BTN_SEARCH_INVEN)
	_check(prof_dlg._search_edit.visible and not Rect2(prof_dlg._search_edit.position, prof_dlg._search_edit.size).intersects(Rect2(prof_dlg._btn_search_inven.position, prof_dlg._btn_search_inven.size)), "ProfilePartySystemDlgView 4511 opens search edit without overlapping 4511 button", failures)
	prof_dlg._on_command(ProfilePartySystemDlgView.ID_BTN_SEARCH_INVEN)
	_check(not prof_dlg._search_edit.visible, "ProfilePartySystemDlgView 4511 toggles search edit closed", failures)
	prof_dlg.sim_dialog.my_page_wnd.item_search_query = "Mèo"
	prof_dlg._refresh_item_pane()
	_check(prof_dlg.visible_items.size() == 1 and prof_dlg.visible_items[0].item_id == 2001, "ProfilePartySystemDlgView search filters items by Vietnamese name", failures)
	prof_dlg.sim_dialog.my_page_wnd.item_search_query = ""
	prof_dlg._on_command(ProfilePartySystemDlgView.ID_INV_PAGE_BASE + 1)
	_check(prof_dlg.sim_dialog.my_page_wnd.item_page_index == 1, "ProfilePartySystemDlgView bag pager switches to page 02", failures)
	prof_dlg._on_command(ProfilePartySystemDlgView.ID_INV_PAGE_BASE)
	prof_dlg._on_command(ProfilePartySystemDlgView.ID_PET_PAGE_BASE + 1)
	_check(prof_dlg._pet_page_index == 1, "CPetWnd pager switches to page 02", failures)
	var old_facing: int = prof_dlg.sim_dialog.my_page_wnd.avatar_ctx.preview_facing
	prof_dlg._rotate_avatar_preview()
	_check(prof_dlg.sim_dialog.my_page_wnd.avatar_ctx.preview_facing != old_facing and prof_dlg._avatar_view.facing_state == "Left", "ProfilePartySystemDlgView right-click avatar preview rotates facing Down -> Left", failures)
	var standalone_prof := ProfilePartySystemDlgView.new()
	standalone_prof.open_profile(1)
	_check(standalone_prof.visible and standalone_prof.active_main_tab == 1 and standalone_prof.active_sub_tab == MyPageWnd.SUBTAB_CHARA and standalone_prof._chara_slots_root.visible and standalone_prof._chara_slot_nodes[0].compact_frame_mode, "Standalone ProfilePartySystemDlgView.new().open_profile(1) defaults to SUBTAB_CHARA with compact slot frames", failures)
	standalone_prof.free()
	prof_dlg._on_command(MyPageWnd.ID_BTN_BUY_INVEN)
	_check(shop_ctx.item_inventory.max_bag_slots == 48 and shop_ctx.item_inventory.lucci_balance == 4000, "ProfilePartySystemDlgView 4503 expands bag from 40 to 48 for 1000 Lucci", failures)

	# 3. SUBTAB_CHARA: 4x3 = 12 slots C++ layout + wearable items (2001) + paper-doll equipping
	prof_dlg.open_profile(MyPageWnd.SUBTAB_CHARA)
	_check(prof_dlg._chara_slots_root.visible and prof_dlg._chara_slot_nodes.size() == 12 and prof_dlg._chara_slot_lbls[1].position.x - prof_dlg._chara_slot_lbls[0].position.x == 75.0, "ProfilePartySystemDlgView SUBTAB_CHARA renders 12 slots in 4x3 C++ spacing", failures)
	var hat_idx: int = prof_dlg.visible_items.find(ui_hat)
	_check(hat_idx >= 0, "SUBTAB_CHARA includes compatible hat 2001", failures)
	if hat_idx >= 0:
		prof_dlg._on_inv_slot_clicked(hat_idx)
		prof_dlg._activate_selected_item_by_subtab()
	_check(ui_hat.equipped and int(shop_ctx.get_active_cosmetic_loadout().get("head", {}).get("item_id", 0)) == 2001, "SUBTAB_CHARA equips 2001 onto avatar loadout", failures)

	# 4. SUBTAB_EMOTE: opens CEmotionPopupDlg (CAUIPanel), sets hotkey + chat, blocks slot 7 without couple
	prof_dlg.open_profile(MyPageWnd.SUBTAB_EMOTE)
	_check(prof_dlg._emote_slots_root.visible and prof_dlg._emote_slot_nodes.size() == 8 and prof_dlg._emote_popup_panel is CAUIPanel, "ProfilePartySystemDlgView SUBTAB_EMOTE renders 8 emote slots and CAUIPanel popup", failures)
	prof_dlg._on_emote_slot_clicked(7, true)
	_check(not prof_dlg._emote_popup_panel.visible, "SUBTAB_EMOTE slot 7 refuses modal without active couple", failures)
	prof_dlg._on_emote_slot_clicked(0, true)
	_check(prof_dlg._emote_popup_panel.visible, "SUBTAB_EMOTE opens CEmotionPopupDlg modal for unlocked slot 0", failures)
	prof_dlg._on_emote_popup_tile_clicked(0)
	prof_dlg._on_command(prof_dlg.CMD_EMOTE_POPUP_OK)
	var slot0_em: Dictionary = shop_ctx.get_emote_slot(0)
	_check(not prof_dlg._emote_popup_panel.visible and int(slot0_em.get("item_id", 0)) == 6401 and em_msgs.size() >= 1, "SUBTAB_EMOTE saves slot 0 emote and emits emotion_triggered", failures)

	# 5. SUBTAB_SLOT: 5x2 C++ layout + multi-layer Slot01 + Slot04 simultaneous equip/unequip & 4800 ladder_show toggle
	prof_dlg.open_profile(MyPageWnd.SUBTAB_SLOT)
	_check(prof_dlg._deco_slots_root.visible and prof_dlg._deco_slot_nodes.size() == 10 and prof_dlg._chk_ladder_show.visible and prof_dlg._deco_slot_lbls[1].position.x - prof_dlg._deco_slot_lbls[0].position.x == 62.0, "ProfilePartySystemDlgView SUBTAB_SLOT shows 5x2 C++ deco slots + 4800 ladder toggle", failures)
	var idx_s01: int = prof_dlg.visible_items.find(ui_s01)
	var idx_s04: int = prof_dlg.visible_items.find(ui_s04)
	_check(idx_s01 >= 0 and idx_s04 >= 0, "SUBTAB_SLOT shows both Slot01 (6201) and Slot04 (6202)", failures)
	if idx_s01 >= 0:
		prof_dlg._on_inv_slot_clicked(idx_s01)
		prof_dlg._activate_selected_item_by_subtab()
	if idx_s04 >= 0:
		prof_dlg._on_inv_slot_clicked(idx_s04)
		prof_dlg._activate_selected_item_by_subtab()
	_check(ui_s01.equipped and ui_s04.equipped, "SUBTAB_SLOT allows equipping Slot01 and Slot04 simultaneously", failures)
	prof_dlg._unequip_deco_slot_idx(3)
	_check(ui_s01.equipped and not ui_s04.equipped, "SUBTAB_SLOT unequipping Slot04 keeps Slot01 equipped", failures)
	prof_dlg._chk_ladder_show.toggled_state.emit(false)
	_check(not shop_ctx.ladder_show_enabled, "SUBTAB_SLOT 4800 checkbox updates ctx.ladder_show_enabled", failures)
	prof_dlg.free()

	shop_view.free()

	var shared_cat := CatalogDB.new()
	var shared_lib: CAImageLib = shared_cat.get_shared_image_lib()
	var flow_ui := StageFlowUI.new()
	var meta_ui := MetaOverlayUI.new()
	var stage_view := GameStageView.new()
	flow_ui.bind_runtime(null, null, [], shared_cat)
	meta_ui.bind_runtime(null, null, shared_cat)
	stage_view.bind_match(null, shared_cat)
	stage_view._build_hud()
	_check(shared_lib != null and flow_ui.img_lib == shared_lib and meta_ui.img_lib == shared_lib and stage_view._img_lib == shared_lib, "StageFlowUI, MetaOverlayUI, and GameStageView share exact same CatalogDB CAImageLib instance", failures)
	flow_ui.open_feature_dialog("profile_item")
	_check(flow_ui._profile_party_dlg != null and flow_ui._profile_party_dlg.visible and flow_ui._profile_party_dlg.active_main_tab == 1 and flow_ui._profile_party_dlg.active_sub_tab == MyPageWnd.SUBTAB_CHARA, "StageFlowUI 'profile_item' opens ProfilePartySystemDlgView on VẬT PHẨM / Trang bị tab", failures)
	flow_ui.open_feature_dialog("")
	_check(stage_view._portrait_slots.size() == 8, "GameStageView builds 8 portrait slots", failures)
	if not stage_view._portrait_slots.is_empty():
		var holder0: Node2D = stage_view._portrait_slots[0].get("holder", null) as Node2D
		var s0_spr: Sprite2D = stage_view._portrait_slots[0].get("static", null) as Sprite2D
		var hand0_spr: Sprite2D = stage_view._portrait_slots[0].get("hand", null) as Sprite2D
		_check(stage_view._portrait_slots[0].get("clip", null) == null and stage_view._portrait_slots[0].get("bomber_view", null) == null, "CPortraitWnd omits invented PortraitClip box and zoomed full-body bomber_view", failures)
		_check(holder0 != null and s0_spr != null and s0_spr.get_parent() == holder0 and s0_spr.position == Vector2(1.0, 1.0) and hand0_spr != null and hand0_spr.get_parent() == holder0, "CPortraitWnd attaches 1:1 portrait layers and hand overlay directly to holder", failures)

	var res_lib := CAImageLib.new()
	res_lib._put_sprite_cache("Game/RewResultDlg01_1p", _make_mock_sprite(560.0, 161.0))
	var win_res := CAImageResource.new()
	for wi in range(4):
		var wtex := PlaceholderTexture2D.new()
		wtex.size = Vector2(40.0, 44.0)
		win_res.append_frame(wtex, Vector2.ZERO, 100)
	res_lib._put_sprite_cache("Game/Win", win_res)
	var bar_res := CAImageResource.new()
	for bi in range(4):
		var btex := PlaceholderTexture2D.new()
		btex.size = Vector2(356.0, 18.0)
		bar_res.append_frame(btex, Vector2.ZERO, 100)
	res_lib._put_sprite_cache("Game/ResultInfoBar", bar_res)

	var res_dlg := GameResultDlgView.new()
	res_dlg.bind_image_lib(res_lib)
	res_dlg.open_result({
		"mode": GameResultDlgView.EResultMode.MODE_NORMAL,
		"outcome": "WIN",
		"exp_gain": 120,
		"lucci_gain": 250,
		"rows": [
			{"name": "Bazzi", "kills": 2, "exp": 120, "lucci": 250, "is_self": true},
			{"name": "Dao", "kills": 0, "exp": 20, "lucci": 40, "is_self": false},
		],
	})
	_check(res_dlg.position == Vector2(40.0, 68.0) and res_dlg.bg_image == null and res_dlg._bottom_bg_img != null and res_dlg._bottom_bg_img.visible and res_dlg._bottom_bg_img.position == Vector2(0.0, 283.0) and res_dlg._bottom_bg_img.size == Vector2(560.0, 161.0), "GameResultDlgView centers at (40,68) and anchors RewResultDlg01_1p (560x161) at bottom", failures)
	var vis_glyphs: int = 0
	for og: CACtrlImage in res_dlg._outcome_glyphs:
		if og.visible:
			vis_glyphs += 1
	_check(vis_glyphs == 4 and not res_dlg._headline_lbl.visible, "GameResultDlgView renders multi-glyph Game/Win banner and hides fallback headline", failures)
	var row0: Control = res_dlg._rows_box.get_child(0) as Control if res_dlg._rows_box.get_child_count() > 0 else null
	_check(res_dlg._header_bar_img != null and res_dlg._header_bar_img.visible and res_dlg._header_bar_img.frame_idx == 0 and not res_dlg._header_fallback_labels[0].visible, "GameResultDlgView renders ResultInfoBar once in _rows_header and hides fallback labels", failures)
	_check(res_dlg._rows_box.get_child_count() == 2 and row0 != null and row0.size == Vector2(356.0, 18.0) and row0.get_child_count() == 5 and row0.get_child(0) is CACtrlLabel, "GameResultDlgView populates clean 356x18 5-column player rows without ResultInfoBar bg", failures)
	res_dlg.free()

	flow_ui.free()
	meta_ui.free()
	stage_view.free()

	gbar.free()
	pag5.free()
	pag_c.free()
	vbar.free()

	return failures


func _make_mock_sprite(w: float, h: float, off: Vector2 = Vector2.ZERO) -> CAImageResource:
	var res := CAImageResource.new()
	var tex := PlaceholderTexture2D.new()
	tex.size = Vector2(w, h)
	res.append_frame(tex, off, 100)
	return res


func _make_mock_global_bar_lib() -> CAImageLib:
	var lib := CAImageLib.new()
	lib._put_sprite_cache("GlobalUI/GlobalBar", _make_mock_sprite(2.0, 14.0, Vector2(4.0, 6.0)))
	lib._put_sprite_cache("LobbySquare/GlobalButtonDlg_Img_BG", _make_mock_sprite(800.0, 34.0))
	lib._put_sprite_cache("LobbySquare/GlobalButtonDlg_Bt_ToggleUI", _make_mock_sprite(14.0, 26.0))
	lib._put_sprite_cache("GlobalUI/BtMenu", _make_mock_sprite(72.0, 24.0))
	lib._put_sprite_cache("GlobalUI/BtBack", _make_mock_sprite(31.0, 24.0))
	lib._put_sprite_cache("GlobalUI/BtShop", _make_mock_sprite(66.0, 24.0))
	lib._put_sprite_cache("GlobalUI/BtUserMarket", _make_mock_sprite(38.0, 24.0))
	lib._put_sprite_cache("GlobalUI/BtQuest", _make_mock_sprite(66.0, 24.0))
	lib._put_sprite_cache("GlobalUI/BtMyitem", _make_mock_sprite(67.0, 24.0))
	lib._put_sprite_cache("GlobalUI/BtMessenger", _make_mock_sprite(31.0, 24.0))
	lib._put_sprite_cache("GlobalUI/BtMessengerArrv", _make_mock_sprite(31.0, 24.0))
	lib._put_sprite_cache("GlobalUI/BtExit", _make_mock_sprite(31.0, 24.0))
	return lib


func _check_global_bar_layout(bar: CACtrlGlobalBar, extra_screen_btns: Array[CACtrlButton], label: String, failures: Array[String]) -> void:
	_check(bar != null and bar.position == Vector2(0.0, 566.0) and bar.size == Vector2(800.0, 34.0), "%s rect == (0,566,800,34)" % label, failures)
	if bar == null:
		return
	var rects: Array[Rect2] = []
	var names: Array[String] = []
	for b: CACtrlButton in bar.get_visible_bar_buttons():
		var sr := Rect2(bar.position + b.position, b.size)
		rects.append(sr)
		names.append("bar:%d" % b.control_id)
	for eb: CACtrlButton in extra_screen_btns:
		if eb != null and eb.visible:
			var eb_origin: Vector2 = (bar.position + eb.position) if eb.get_parent() == bar else eb.position
			rects.append(Rect2(eb_origin, eb.size))
			names.append("mid:%d" % eb.control_id)

	for i: int in range(rects.size()):
		var r: Rect2 = rects[i]
		var in_bounds: bool = r.position.x >= 0.0 and (r.position.x + r.size.x) <= 800.0 and r.position.y >= 566.0 and (r.position.y + r.size.y) <= 600.0
		_check(in_bounds, "%s %s screen rect %s inside (0,566,800,34)" % [label, names[i], str(r)], failures)
		for j: int in range(i + 1, rects.size()):
			_check(not r.intersects(rects[j]), "%s %s %s overlaps %s %s" % [label, names[i], str(r), names[j], str(rects[j])], failures)
