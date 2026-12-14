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
	gbar.configure_for_stage("lobby_square")
	_check(not gbar.get_button("toggle_ui").disabled, "CACtrlGlobalBar lobby_square enables 6035 ToggleUI", failures)
	gbar.configure_for_stage("prepare")
	_check(gbar.get_button("toggle_ui").disabled and gbar.get_button("shop").disabled and gbar.get_button("market").disabled and not gbar.get_button("quest").disabled and not gbar.get_button("myitem").disabled, "CACtrlGlobalBar prepare disables toggle_ui/shop/market & enables quest/myitem", failures)
	gbar.configure_for_stage("shop")
	_check(gbar.get_button("toggle_ui").disabled and gbar.get_button("shop").disabled and not gbar.get_button("market").disabled and not gbar.get_button("quest").disabled and not gbar.get_button("myitem").disabled, "CACtrlGlobalBar shop disables toggle_ui/shop & enables market/quest/myitem", failures)

	# CGlobalButtonMenuDlg popup toggle via 6000 (BtMenu) with exact 11 menu entries
	_check(CACtrlGlobalBar.MENU_ITEM_SPECS.size() == 11, "CGlobalButtonMenuDlg has 11 entries", failures)
	for mkey: String in ["shop", "myitem", "profile", "guild", "quest", "market", "messenger", "option", "guide", "back", "exit"]:
		_check(gbar.get_menu_button(mkey) != null, "CGlobalButtonMenuDlg contains %s" % mkey, failures)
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
	test_ctx.profile_mgr.level = 3
	srv_view._did_auto_recommend = false
	srv_view._apply_recommended_channel()
	_check(srv_view._recommended_channel_id == 1 and srv_view._active_tab == 0, "SelectServer recommend lv<=5", failures)
	test_ctx.profile_mgr.level = 20
	srv_view._did_auto_recommend = false
	srv_view._apply_recommended_channel()
	_check(srv_view._recommended_channel_id == 70 and srv_view._active_tab == 2, "SelectServer recommend lv<=30", failures)
	test_ctx.profile_mgr.level = 40
	srv_view._did_auto_recommend = false
	srv_view._apply_recommended_channel()
	_check(srv_view._recommended_channel_id == -1 and srv_view._active_tab == 1, "SelectServer recommend lv>30 none", failures)

	var hits: Dictionary = {"exit": 0, "back": 0, "hc": 0, "square": 0, "quest": 0}
	srv_view.exit_requested.connect(func() -> void: hits["exit"] = int(hits["exit"]) + 1)
	srv_view.back_to_login_requested.connect(func() -> void: hits["back"] = int(hits["back"]) + 1)
	srv_view._on_global_bar_action("exit")
	_check(srv_view._exit_scrim != null and srv_view._exit_scrim.visible and int(hits["exit"]) == 0, "SelectServer exit opens confirm dialog", failures)
	srv_view._exit_ok_btn.pressed.emit()
	srv_view._on_global_bar_action("back")
	_check(int(hits["exit"]) == 1 and int(hits["back"]) == 1 and not srv_view._exit_scrim.visible, "SelectServer exit confirm vs back signals", failures)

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
	lobby_view.open_square_requested.connect(func() -> void: hits["square"] = int(hits["square"]) + 1)
	lobby_view.feature_dialog_requested.connect(func(dk: String) -> void:
		if dk == "quest":
			hits["quest"] = int(hits["quest"]) + 1
	)
	lobby_view._global_bar.get_button("toggle_ui").pressed.emit()
	lobby_view._global_bar.get_button("quest").pressed.emit()
	_check(int(hits["square"]) == 1 and int(hits["quest"]) == 1, "LobbyStageView global bar 6035 toggle_ui & 6011 quest dispatch", failures)
	lobby_view.free()

	var shop_view: ShopStageView = ShopStageView.new()
	shop_view._global_bar.bind_assets(mock_lib)
	shop_view._global_bar.configure_for_stage("shop")
	_check_global_bar_layout(shop_view._global_bar, [], "ShopStageView._global_bar", failures)
	shop_view.free()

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
			rects.append(Rect2(eb.position, eb.size))
			names.append("mid:%d" % eb.control_id)

	for i: int in range(rects.size()):
		var r: Rect2 = rects[i]
		var in_bounds: bool = r.position.x >= 0.0 and (r.position.x + r.size.x) <= 800.0 and r.position.y >= 566.0 and (r.position.y + r.size.y) <= 600.0
		_check(in_bounds, "%s %s screen rect %s inside (0,566,800,34)" % [label, names[i], str(r)], failures)
		for j: int in range(i + 1, rects.size()):
			_check(not r.intersects(rects[j]), "%s %s %s overlaps %s %s" % [label, names[i], str(r), names[j], str(rects[j])], failures)
