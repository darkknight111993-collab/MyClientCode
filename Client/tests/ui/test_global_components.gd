# @orig_class: CButtonList, CButtonWithTextList, CTabList, CTabWithTextList, CCtrlInner, CScrollViewWnd, CCtrlPosition, CRadioButtonGroup, CCharacterNameMan, CLoadingDlg, CLoadingDlgEx, CMoveAreaLoadingDlg, CConfusedFightLoading, CMainWnd, CWindowMan, CNoticeDlg, CNoticeDlgImgBack, CNoticeDlgWithoutButton, CTimerNoticeDlg, CStringDlg, CNumberEnterDlg, CLayerPopupDlg, COneClickBaseDlg, CSelectUserDlg, CDropDownListDlg, CScrollDropDownListDlg, CSlotWndViewer, CQuestAttachWnd, CGradeIconTab, CBnbNaviWnd, CNaviContentListWnd, CBnbNaviContentCtrl, CAdminMsgViewBase, CAdminMsgViewORG, CAdminMsgViewIME, CWebControl, CWebWnd, CWebDlg
class_name TestGlobalComponents
extends RefCounted


func _check(cond: bool, msg: String, failures: Array[String]) -> void:
	if not cond:
		failures.append(msg)


func run() -> Array[String]:
	var failures: Array[String] = []

	# 1. CButtonList / CButtonWithTextList / CTabList / CTabWithTextList
	var host := CAWndView.new(1, Vector2.ZERO, Vector2(800.0, 600.0))
	var tab_list := CATabList.new()
	tab_list.init_list(host)
	var tb0: CACtrlButton = tab_list.add_button(5000, Vector2(36.0, 42.0), "")
	var tb1: CACtrlButton = tab_list.add_button(5001, Vector2(118.0, 42.0), "")
	_check(tb0 != null and tb1 != null and tab_list.get_button_ids().size() == 2, "CATabList creates 2 buttons", failures)
	tab_list.select_tab(5001)
	_check(tab_list.get_selected_id() == 5001 and tb1.is_selected and not tb0.is_selected, "CATabList exclusive selection resets sibling", failures)

	var txt_tabs := CATabWithTextList.new()
	txt_tabs.init_list(host)
	var tt0: CACtrlButton = txt_tabs.add_text_button(5100, Vector2(40.0, 88.0), "TabA")
	var tt1: CACtrlButton = txt_tabs.add_text_button(5101, Vector2(120.0, 88.0), "TabB")
	txt_tabs.select_tab(5100)
	_check(tt0 != null and tt1 != null and txt_tabs.get_selected_id() == 5100 and tt0.is_selected and not tt1.is_selected, "CATabWithTextList exclusive selection", failures)
	host.free()

	# 2. CCtrlInner / CScrollViewWnd / CCtrlPosition / CRadioButtonGroup
	var inner := CACtrlInner.new(10, Vector2(10.0, 20.0), Vector2(200.0, 100.0))
	var inner_cmds: Array[int] = []
	inner.command_received.connect(func(cid: int) -> void: inner_cmds.append(cid))
	var ibtn := CACtrlButton.new(77, Vector2.ZERO)
	inner.add_inner_ctrl(77, ibtn)
	ibtn.pressed.emit()
	_check(inner.get_ctrl(77) == ibtn and inner_cmds.size() == 1 and inner_cmds[0] == 77, "CACtrlInner routes child command", failures)
	inner.free()

	var svw := CAScrollViewWnd.new(11, Vector2.ZERO, Vector2(200.0, 120.0))
	svw.grid_cols = 4
	svw.grid_rows = 3
	svw.cell_width = 32
	svw.cell_height = 40
	svw.add_item({"name": "Item0"})
	svw.add_item({"name": "Item1"})
	svw.select_item(1)
	_check(svw.get_item_count() == 2 and svw.selected_index == 1 and svw.compute_virtual_size() == Vector2i(128, 120), "CAScrollViewWnd items, selection, and dynamic virtual size", failures)
	svw.free()

	var pos_ctrl := CACtrlPosition.new(12, Vector2(272.0, 75.0), Vector2(19.0, 106.0), true, false)
	pos_ctrl.set_range(0, 10, 3, 2)
	pos_ctrl.step_next()
	_check(
		pos_ctrl.current_pos == 2
		and CACtrlPosition.ASSET_VSCROLL_UP == "Etc/VScroll_BtUp"
		and CACtrlPosition.ASSET_HSCROLL_UP == "Etc/HScroll_BtLeft"
		and CACtrlPosition.ASSET_HSCROLL_DOWN == "Etc/HScroll_BtRight"
		and CACtrlPosition.ASSET_HSCROLL_BALL == "Etc/HScroll_Ball",
		"CACtrlPosition range/step and verified vertical + horizontal assets",
		failures
	)
	pos_ctrl.free()

	var rg := CARadioButtonGroup.new(1)
	var rb1 := UIRadioButton.new(1, "Opt1")
	var rb2 := UIRadioButton.new(1, "Opt2")
	rg.add_sim_radio(101, rb1)
	rg.add_sim_radio(102, rb2)
	rg.select_id(102)
	_check(rg.get_selected_id() == 102 and rb2.selected and not rb1.selected, "CARadioButtonGroup exclusive selection", failures)

	# 3. CCharacterNameMan (resolved IDs 0/2/6 + 4 sprite tables + AI NPC 20..39 keys from IDA .rdata)
	var cnm := CharacterNameMan.new()
	_check(
		cnm.get_character_name(0) == "Dao"
		and cnm.get_character_name(2) == "Mos"
		and cnm.get_character_name(6) == "Uni"
		and cnm.get_ai_npc_name(20) == "AIBattleNpcName00"
		and cnm.get_ai_npc_name(39) == "AIBattleNpcName19",
		"CharacterNameMan resolved IDs 0/2/6 and AI NPC keys AIBattleNpcName00..19",
		failures
	)
	_check(cnm.get_etc_sel_chara_sprite(1) == "Etc/SelChara01", "CharacterNameMan Etc/SelChara01 (id=1)", failures)
	_check(cnm.get_shop_sel_chara_sprite(1) == "Shop/S_SelChara01", "CharacterNameMan Shop/S_SelChara01 (id=1)", failures)
	_check(cnm.get_shop_chara_sprite(1) == "Shop/S_Chara01", "CharacterNameMan Shop/S_Chara01 (id=1)", failures)
	_check(cnm.get_chainfo_sprite(1) == "Etc/ChaInfo_Char01", "CharacterNameMan Etc/ChaInfo_Char01 (id=1)", failures)

	# 4. CLoadingDlg / CNoticeDlg family / CStringDlg
	var ldlg := CALoadingDlg.new(20, CALoadingDlg.ASSET_LADDER_STAGE, CALoadingDlg.DURATION_LADDER_MS)
	ldlg.set_draw_origin(10.0, 20.0)
	_check(
		ldlg.step_ms == 1300
		and ldlg.bg_sprite_path == "Ladder/Ladder_loadingStage"
		and ldlg.compute_bar_segments(2600) == 2
		and ldlg.compute_bar_segments(1300 * 9) == 0
		and ldlg.get_bar_pip_pos(0) == Vector2(139.0, 110.0)
		and ldlg.get_bar_pip_pos(2) == Vector2(167.0, 110.0),
		"CALoadingDlg C bar segments wrap 0..8 and pip coords (129+14*i, 90)",
		failures
	)
	ldlg.advance_step(650)
	_check(is_equal_approx(ldlg.get_progress_ratio(), 0.5), "CALoadingDlg progress ratio", failures)
	ldlg.free()

	var ndlg := CANoticeDlg.new(21, CANoticeDlg.ENoticeLayout.LAYOUT_OK_CANCEL)
	ndlg.set_notice_text("Line 1")
	_check(CANoticeDlg.compute_center_padding_lines(1) == 3 and ndlg.msg_view.get_line_count() == 4, "CANoticeDlg vertical centering < 7 lines", failures)
	_check(
		CANoticeDlg.ASSET_BT_RECEIVE == "Etc/BtReceive"
		and CANoticeDlg.ASSET_BT_DELETE == "Etc/BtDelete"
		and ndlg.btn_primary.orig_pos == Vector2(51.0, 207.0)
		and ndlg.btn_secondary.orig_pos == Vector2(167.0, 207.0),
		"CANoticeDlg OK/Cancel C coords and verified Etc/BtReceive + Etc/BtDelete paths",
		failures
	)
	ndlg.btn_primary.pressed.emit()
	_check(ndlg.is_closed and ndlg.last_result_id == CANoticeDlg.CTRL_ID_OK, "CANoticeDlg OK closes with ID 1", failures)
	ndlg.free()

	var nib := CANoticeDlgImgBack.new(22, "")
	nib.set_overlay_images("Etc/BtOk", Vector2(10.0, 20.0), "Etc/BtCancel", Vector2(80.0, 20.0))
	_check(
		nib.custom_back_sprite_path == "Etc/Dlg_Notice"
		and nib.overlay_slots.size() == 2
		and CANoticeDlgImgBack.COLOR_TEXT_DEFAULT == Color8(0, 76, 161),
		"CANoticeDlgImgBack default bg, 2 caller overlay slots, and text color",
		failures
	)
	nib.free()

	var nnb := CANoticeDlgWithoutButton.new(23)
	_check(nnb.bg_sprite_path == "Etc/Dlg_Notice_NoBt" and nnb.btn_primary == null and nnb.btn_secondary == null, "CANoticeDlgWithoutButton has 0 buttons and Etc/Dlg_Notice_NoBt", failures)
	nnb.free()

	var tdlg1 := CATimerNoticeDlg.new(24, 2, CANoticeDlg.ENoticeLayout.LAYOUT_SINGLE_CLOSE)
	_check(not tdlg1.tick_frame() and tdlg1.tick_frame() and tdlg1.is_closed and tdlg1.last_result_id == 1, "CATimerNoticeDlg 1-btn tick countdown closes with result 1", failures)
	tdlg1.free()

	var tdlg2 := CATimerNoticeDlg.new(240, 1, CANoticeDlg.ENoticeLayout.LAYOUT_OK_CANCEL)
	_check(tdlg2.tick_frame() and tdlg2.is_closed and tdlg2.last_result_id == 2, "CATimerNoticeDlg 2-btn tick countdown closes with result 2", failures)
	tdlg2.free()

	var sdlg := CAStringDlg.new(25, "Prompt", "InitVal")
	_check(
		sdlg.multi_edit != null
		and sdlg.multi_edit.control_id == 4646
		and CAStringDlg.EDIT_RECT_MULTILINE == Rect2i(35, 86, 220, 95)
		and CAStringDlg.EDIT_MAX_TOTAL_CHARS == 320
		and sdlg.get_input_text() == "InitVal",
		"CAStringDlg edit ID 4646, rect (35,86,220,95), max 320",
		failures
	)
	sdlg.free()

	# 5. CNumberEnterDlg / CLayerPopupDlg / COneClickBaseDlg / CSelectUserDlg / CDropDownListDlg
	var num_dlg := CANumberEnterDlg.new(26, CANumberEnterDlg.ENumberKind.KIND_LUCCI, 50000)
	_check(
		CANumberEnterDlg.CTRL_ID_OK == 8000
		and CANumberEnterDlg.CTRL_ID_CANCEL == 2
		and CANumberEnterDlg.CTRL_ID_EDIT == 8001
		and num_dlg.btn_ok.orig_pos == Vector2(19.0, 100.0)
		and num_dlg.btn_cancel.orig_pos == Vector2(135.0, 100.0)
		and CANumberEnterDlg.EDIT_RECT == Rect2i(111, 62, 147, 17)
		and CANumberEnterDlg.EDIT_MAX_LENGTH == 9
		and num_dlg.btn_ok.disabled,
		"CANumberEnterDlg C IDs 8000/2/8001, coords, edit rect, max_len=9, OK initially disabled",
		failures
	)
	_check(CANumberEnterDlg.is_valid_digits("12345") and not CANumberEnterDlg.is_valid_digits("12a45"), "CANumberEnterDlg digit validation", failures)
	num_dlg.set_input_text("5000")
	_check(num_dlg.btn_ok.disabled and not num_dlg.submit_current(), "CLucciEnterDlg rejects < 10000 and keeps OK disabled", failures)
	num_dlg.set_input_text("25000")
	_check(not num_dlg.btn_ok.disabled and num_dlg.submit_current() and num_dlg.last_result_id == 3, "CLucciEnterDlg enables OK and submits 25000 with result 3", failures)
	num_dlg.free()

	var lpop := CALayerPopupDlg.new(27, CALayerPopupDlg.ASSET_LEVEL_UP, 10, 0)
	lpop.configure_close_button("Etc/BtClose", Vector2(200.0, 10.0))
	var sfx_fade_in: int = lpop.set_life_state(CALayerPopupDlg.ELifeState.STATE_FADE_IN, 100)
	_check(
		lpop.delay_ms == 0
		and lpop.fade_in_ms == 26
		and lpop.hold_ms == 33
		and lpop.fade_out_ms == 26
		and sfx_fade_in == 253
		and lpop.btn_confirm.control_id == 2
		and lpop.compute_alpha(113) == 128,
		"CALayerPopupDlg 4-state timings (0/26/33/26), sfx 253, close ID 2, alpha",
		failures
	)
	lpop.free()

	var ocd := CAOneClickBaseDlg.new(28, CAOneClickBaseDlg.EOneClickKind.KIND_SELECT, false)
	_check(
		ocd.msg_view.control_id == 6911
		and CAOneClickBaseDlg.MSG_RECT_STANDARD == Rect2i(35, 112, 390, 120)
		and ocd.btn_primary.control_id == 6930
		and ocd.btn_secondary.control_id == 6931,
		"CAOneClickBaseDlg MsgView 6911 rect (35,112,390,120) and select IDs 6930/6931",
		failures
	)
	ocd.btn_secondary.pressed.emit()
	_check(ocd.is_closed and ocd.last_result_id == 1, "CAOneClickBaseDlg decline returns 1", failures)
	ocd.free()

	var sud := CASelectUserDlg.new(29, "Alice", "Bob")
	var picked_user: Array[String] = []
	sud.user_selected.connect(func(_idx: int, uname: String) -> void: picked_user.append(uname))
	sud.btn_select_1.pressed.emit()
	_check(
		sud.btn_select_0.control_id == 8000
		and sud.btn_select_1.control_id == 8001
		and CASelectUserDlg.POS_LABEL_PROMPT == Vector2(32.0, 76.0)
		and CASelectUserDlg.POS_LABEL_USER_0 == Vector2(144.0, 109.0)
		and CASelectUserDlg.POS_LABEL_USER_1 == Vector2(144.0, 136.0)
		and picked_user.size() == 1
		and picked_user[0] == "Bob",
		"CASelectUserDlg IDs 8000/8001, label coords, select Bob",
		failures
	)
	sud.free()

	var sdd := CAScrollDropDownListDlg.new(30, Vector2.ZERO, Vector2(140.0, 80.0), 2)
	sdd.add_item("A", 1, true, 16.0)
	sdd.add_item("B", 2, true, 16.0)
	sdd.add_item("C", 3, true, 16.0)
	sdd.handle_mouse_wheel(-120)
	_check(
		sdd.scrollbar.orig_pos == Vector2(241.0, 5.0)
		and CAScrollDropDownListDlg.LIST_START_Y == 2
		and sdd.hit_test_y(20.0, float(CAScrollDropDownListDlg.LIST_START_Y)) == 1
		and sdd.get_visible_items().size() == 2
		and str(sdd.get_visible_items()[0].get("label", "")) == "B",
		"CAScrollDropDownListDlg pos (241,5), LIST_START_Y=2, hit_test_y, wheel scroll",
		failures
	)
	sdd.free()

	# 6. CSlotWndViewer / CQuestAttachWnd / CGradeIconTab / CBnbNavi* / CAdminMsgView* / CWeb*
	var swv := CASlotWndViewer.new(31, Vector2.ZERO, Vector2(100.0, 100.0))
	swv.set_slot_rect(3, Rect2i(12, 24, 36, 36))
	swv.select_slot(3)
	_check(swv.selected_slot_index == 3 and swv.get_slot_rect(3) == Rect2i(12, 24, 36, 36), "CASlotWndViewer select_slot and sub_944245 slot_rects", failures)
	swv.free()

	var qaw := CAQuestAttachWnd.new(32, Vector2.ZERO, Vector2(100.0, 100.0))
	qaw.set_attach_slot(0, 11)
	_check(qaw.attach_slots.size() == 2 and qaw.set_attach_slot(1, 55) and int(qaw.get_attach_slot(9).get("quest_id", -1)) == 11, "CAQuestAttachWnd 2 attach slots and sub_4EDFC7 >1 clamp to 0", failures)
	qaw.free()

	var gtab := CAGradeIconTab.new(33)
	_check(
		gtab.sim_tab.default_sprite_path == "charte/LadderDeco/LadderDeco_A000"
		and CAGradeIconTab.OFFSET_GRADE_ICON == Vector2(-3.0, 6.0)
		and CAGradeIconTab.BACKDROP_ALPHA == 127
		and gtab.select_grade(2) == "charte/Icon/LadderDeco_A002icon",
		"CAGradeIconTab passive badge offset (-3,6), alpha 127, and LadderDeco paths",
		failures
	)
	gtab.free()

	var navi := CABnbNaviWnd.new(34)
	var nctrl := CABnbNaviContentCtrl.new(35, {"title": "Daily", "summary": "Win 1", "is_new": true})
	_check(
		CABnbNaviContentCtrl.compute_auto_height(2, 12) == 49
		and CABnbNaviContentCtrl.compute_tooltip_bg_pos(Vector2(100.0, 200.0)) == Vector2(86.0, 116.0)
		and CABnbNaviContentCtrl.compute_tooltip_icon_pos(Vector2(100.0, 200.0)) == Vector2(102.0, 188.0),
		"CABnbNaviContentCtrl auto-height formula and tooltip offsets (-14,-84)/(+16,+72)",
		failures
	)
	navi.get_section(0).add_content(nctrl)
	_check(
		navi.orig_pos == Vector2(553.0, 30.0)
		and navi.btn_hide.control_id == 140610000
		and navi.btn_show.control_id == 140610001
		and navi.btn_hide.orig_pos == Vector2(141.0, 0.0)
		and navi.scrollbar.control_id == 140610002
		and navi.get_section(0).btn_unfold.orig_pos == Vector2(6.0, 2.0)
		and navi.get_section(0).scrollbar.orig_pos == Vector2(203.0, 24.0)
		and navi.sections.size() == 4
		and navi.get_section(0).has_new_badge,
		"CABnbNaviWnd / CANaviContentListWnd verified C IDs, coords, and 4 sections",
		failures
	)
	navi.get_section(0).set_folded(true)
	_check(navi.get_section(0).is_folded and not nctrl.visible, "CANaviContentListWnd fold hides content", failures)
	navi.free()

	var amv := CAAdminMsgViewIME.new(36)
	amv.push_admin_message("Notice GM")
	_check(
		amv.is_showing_message
		and amv.display_duration_ms == 10000
		and CAAdminMsgViewBase.ASSET_CHAT_BALLOON == "Game/ChatBalloon"
		and amv.compute_anchor_pos(Vector2i(800, 600), Vector2i(200, 100)) == Vector2i(225, 250),
		"CAAdminMsgViewIME displays 10000ms and centers on (screen_w - 150)",
		failures
	)
	amv.tick_ms(10000)
	_check(not amv.is_showing_message, "CAAdminMsgViewIME expires after 10000ms", failures)
	amv.free()

	var amv_org := CAAdminMsgViewORG.new(37)
	_check(
		CAAdminMsgViewORG.INPUT_BACKEND_KIND == "ORG"
		and amv_org.compute_anchor_pos(Vector2i(800, 600), Vector2i(200, 100)) == Vector2i(300, 250),
		"CAAdminMsgViewORG backend tag and full-screen centering",
		failures
	)
	amv_org.free()

	var ww := CAWebWnd.new(38)
	_check(
		ww.btn_exit.control_id == 2010
		and ww.btn_exit.orig_pos == Vector2(679.0, 572.0)
		and ww.navigate("https://example.invalid")
		and ww.web_control.is_loading
		and CAWebWnd.ASSET_WEB_SCREEN == "Etc/WebScreen",
		"CAWebWnd exit ID 2010 at (679,572), navigation & loading state",
		failures
	)
	ww.btn_exit.pressed.emit()
	_check(ww.is_closed, "CAWebWnd closes on exit button 2010", failures)
	ww.free()

	var wd := CAWebDlg.new(39, Vector2(10.0, 20.0), Vector2(300.0, 20.0))
	wd.btn_show_again.pressed.emit()
	_check(wd.dont_show_again and wd.btn_show_again.control_id == 2011 and wd.btn_close.control_id == 2010, "CAWebDlg IDs 2010/2011 and ShowAgain toggle", failures)
	wd.btn_close.pressed.emit()
	_check(wd.is_closed, "CAWebDlg closes on 2010", failures)
	wd.free()

	# 7. CWindowMan / CMainWnd / CLoadingDlgEx / CMoveAreaLoadingDlg / CConfusedFightLoading
	var sim_wm := WindowMan.new()
	var sim_d1 := UIDialog.new()
	var sim_d2 := UIDialog.new()
	sim_wm.push_dialog(sim_d1)
	sim_wm.push_dialog(sim_d2)
	sim_wm.bring_to_front(sim_d1)
	sim_wm.focus_locked = true
	var focus_blocked: bool = not sim_wm.set_focused_window(99)
	sim_wm.focus_locked = false
	var focus_allowed: bool = sim_wm.set_focused_window(99)
	_check(
		sim_wm.default_ui_sounds.size() == 7
		and sim_wm.get_default_ui_sound(0) == -1
		and sim_wm.get_top_dialog() == sim_d1
		and focus_blocked
		and focus_allowed
		and sim_wm.focused_window_id == 99
		and sim_wm.pop_top_modal() == sim_d1
		and sim_wm.get_top_dialog() == sim_d2,
		"WindowMan 7 default -1 sounds, focus_locked gate, bring_to_front, pop_top_modal",
		failures
	)

	var main_wnd := CAMainWnd.new()
	var wm_view: CAWindowManagerView = main_wnd.window_man_view
	_check(
		main_wnd.get_stage_id() == CAMainWnd.STAGE_ID_NONE
		and main_wnd.get_stage_id() == 23
		and main_wnd.get_prev_stage_id() == 23
		and CAMainWnd.get_stage_class_name(CAMainWnd.STAGE_ID_LOGIN) == "CLoginStage"
		and CAMainWnd.get_stage_class_name(CAMainWnd.STAGE_ID_SHOP) == "CShopStageNew"
		and CAMainWnd.get_stage_class_name(CAMainWnd.STAGE_ID_MAGIC_BOOK_MARKET) == "CMagicBookMarketStage"
		and CAMainWnd.is_valid_stage_id(14)
		and not CAMainWnd.is_valid_stage_id(22)
		and wm_view.get_root_window() == main_wnd
		and wm_view.dim_opacity_byte == 51
		and CAWindowManagerView.ASSET_DIM_BACKDROP == "Etc/Dlg_Opacity",
		"CAMainWnd initial stage 23, verified sub_8F8EEC stage table, CAWindowManagerView root binding",
		failures
	)

	main_wnd.register_stage_factory(11, func() -> CAStageBaseView: return CAStageBaseView.new("Stage11"))
	main_wnd.register_stage_factory(12, func() -> CAStageBaseView: return CAStageBaseView.new("Stage12"))
	var st11: CAStageBaseView = main_wnd.change_stage(11)
	_check(
		st11 != null
		and main_wnd.get_active_stage() == st11
		and main_wnd.get_stage_id() == 11
		and main_wnd.get_prev_stage_id() == 23,
		"CAMainWnd change_stage activates registered Stage11",
		failures
	)

	var m1 := CAWndView.new(501, Vector2.ZERO, Vector2(200.0, 120.0))
	var m2 := CAWndView.new(502, Vector2.ZERO, Vector2(200.0, 120.0))
	wm_view.push_modal(m1)
	wm_view.push_modal(m2)
	_check(
		wm_view.get_top_modal() == m2
		and main_wnd.get_event_target() == m2
		and main_wnd.dispatch_escape()
		and wm_view.get_top_modal() == m1
		and wm_view.has_open_modal(),
		"CAWindowManagerView modal stack and top-only ESC pop via CAMainWnd",
		failures
	)
	wm_view.pop_modal(m1)
	_check(
		not wm_view.has_open_modal()
		and wm_view.active_window == main_wnd
		and main_wnd.get_event_target() == main_wnd,
		"CAWindowManagerView restores root active_window when last modal closes",
		failures
	)

	# Verified C hook (sub_8F995D): stage 11 + packet 117 -> stage 12
	var pkt_handled: bool = main_wnd.dispatch_packet(117)
	_check(
		pkt_handled
		and main_wnd.get_stage_id() == 12
		and main_wnd.get_prev_stage_id() == 11
		and main_wnd.get_active_stage().stage_key == "Stage12",
		"CAMainWnd sub_8F995D hook transitions stage 11 + packet 117 -> stage 12",
		failures
	)

	var ld_ex := CALoadingDlgEx.new(601)
	ld_ex.set_draw_origin(10.0, 20.0)
	ld_ex.open_loading(wm_view, 0)
	_check(
		ld_ex.bg_sprite_path == "HiddenCatch/HC_loading"
		and ld_ex.step_ms == 625
		and ld_ex.compute_bar_segments(1250) == 2
		and ld_ex.compute_bar_segments(625 * 9) == 0
		and ld_ex.get_bar_pip_pos(1) == Vector2(153.0, 110.0)
		and ld_ex.get_emblem_pos() == Vector2(120.0, 68.0)
		and wm_view.has_active_loading()
		and main_wnd.get_event_target() == ld_ex,
		"CALoadingDlgEx HiddenCatch/HC_loading, 625ms step, 0..8 wrap, pip/emblem coords, loading lock",
		failures
	)
	ld_ex.close_loading(wm_view)
	_check(not wm_view.has_active_loading(), "CALoadingDlgEx pops loading overlay on close", failures)

	var move_dlg := CAMoveAreaLoadingDlg.new(602)
	var sent_move_pkts: Array[int] = []
	var sent_cancel_pkts: Array[int] = []
	move_dlg.move_request_sent.connect(func(_a: int, _b: int, _c: int, pid: int) -> void: sent_move_pkts.append(pid))
	move_dlg.move_cancel_sent.connect(func(pid: int) -> void: sent_cancel_pkts.append(pid))
	_check(
		move_dlg.btn_retry.disabled
		and not move_dlg.btn_cancel.disabled
		and move_dlg.btn_retry.orig_pos == Vector2(34.0, 204.0)
		and move_dlg.btn_cancel.orig_pos == Vector2(129.0, 204.0)
		and CAMoveAreaLoadingDlg.POS_PROGRESS == Vector2(94.0, 91.0),
		"CAMoveAreaLoadingDlg C coords, Retry initially disabled, Cancel initially enabled",
		failures
	)
	move_dlg.open_loading(wm_view)
	move_dlg.set_target_area(1, 2, 3, true)
	move_dlg.step_state(100) # SEND_MOVE -> pkt 407 -> WAITING
	move_dlg.step_state(1099) # 30 * 999 = 29970 < 30000 -> still WAITING
	var still_waiting: bool = (move_dlg.state == CAMoveAreaLoadingDlg.EMoveState.STATE_WAITING)
	move_dlg.step_state(1100) # 30 * 1000 = 30000 >= 30000 -> ALLOW_RETRY
	move_dlg.step_state(1101) # ALLOW_RETRY -> enables Retry -> RETRY_IDLE
	_check(
		sent_move_pkts.size() == 1
		and sent_move_pkts[0] == 407
		and still_waiting
		and move_dlg.state == CAMoveAreaLoadingDlg.EMoveState.STATE_RETRY_IDLE
		and not move_dlg.btn_retry.disabled,
		"CAMoveAreaLoadingDlg 5-state timeout 30*(now-start)>=30000 emits 407 and enables Retry",
		failures
	)
	move_dlg.btn_retry.pressed.emit()
	move_dlg.step_state(1200)
	_check(sent_move_pkts.size() == 2, "CAMoveAreaLoadingDlg Retry button re-emits packet 407", failures)
	move_dlg.btn_cancel.pressed.emit()
	_check(
		sent_cancel_pkts.size() == 1
		and sent_cancel_pkts[0] == 408
		and move_dlg.is_closed
		and move_dlg.last_result_id == 1
		and not wm_view.has_active_loading(),
		"CAMoveAreaLoadingDlg Cancel button emits 408 and closes with result 1",
		failures
	)

	var cf_dlg := CAConfusedFightLoading.new(603)
	cf_dlg.show_loading(wm_view)
	cf_dlg.trigger_fail_overlay()
	_check(
		CAConfusedFightLoading.compute_anim_frame(0) == 0
		and CAConfusedFightLoading.compute_anim_frame(10) == 1
		and CAConfusedFightLoading.compute_anim_frame(20) == 2
		and CAConfusedFightLoading.compute_anim_frame(30) == 3
		and CAConfusedFightLoading.compute_anim_frame(40) == 0
		and cf_dlg.fail_flag == 100
		and cf_dlg.is_fail_overlay_visible()
		and CAConfusedFightLoading.POS_ANI == Vector2(207.0, 0.0)
		and CAConfusedFightLoading.POS_FAIL_OVERLAY == Vector2(99.0, 201.0)
		and wm_view.active_window == cf_dlg,
		"CAConfusedFightLoading 4-frame 40-tick cycle, fail=100 at (99,201), Active Window claim",
		failures
	)
	cf_dlg.hide_loading(wm_view)
	st11.free()
	main_wnd.free()

	# 8. Startup wiring check (StageFlowUI <-> CAMainWnd <-> CAWindowManagerView <-> 4 loading dialogs)
	var boot_main_wnd := CAMainWnd.new()
	var boot_flow := StageFlowUI.new()
	boot_flow.attach_main_wnd(boot_main_wnd)
	boot_flow.bind_runtime(null, null, [], null)
	var boot_ld: CALoadingDlgEx = boot_flow.show_loading_dlg_ex("", 0)
	boot_flow.step_loading_overlays(1250, 10)
	_check(
		boot_flow.main_wnd == boot_main_wnd
		and boot_flow.window_man_view == boot_main_wnd.window_man_view
		and boot_main_wnd.mouse_filter == Control.MOUSE_FILTER_IGNORE
		and boot_flow.has_open_modal()
		and boot_ld != null
		and boot_ld.current_segments == 2
		and boot_flow.move_area_loading_dlg != null
		and boot_flow.confused_fight_loading != null,
		"StageFlowUI shares CAMainWnd + CAWindowManagerView and steps wired loading overlays",
		failures
	)
	boot_flow.hide_all_loading_dialogs()
	_check(not boot_flow.window_man_view.has_active_loading(), "StageFlowUI hide_all_loading_dialogs clears loading stack", failures)

	# 9. C-parity exit confirmation dialogs (sub_5FCF72, sub_5E127D, sub_7E9BE0, sub_7E84EF, sub_7E6C02, sub_4B5AB4)
	var confirm_hits: Dictionary = {"ok": 0, "cancel": 0}
	var c1: CANoticeDlg = boot_flow.window_man_view.show_confirm_notice_dlg(
		"First?",
		func() -> void: confirm_hits["ok"] += 1,
		func() -> void: confirm_hits["cancel"] += 1
	)
	var c2: CANoticeDlg = boot_flow.window_man_view.show_confirm_notice_dlg(
		"Second?",
		func() -> void: confirm_hits["ok"] += 1,
		func() -> void: confirm_hits["cancel"] += 1
	)
	_check(
		c1.is_closed
		and int(confirm_hits["cancel"]) == 1
		and boot_flow.window_man_view.get_active_confirm_dlg() == c2
		and c2.bg_sprite_path == CANoticeDlg.ASSET_BG_NOTICE_RET,
		"show_confirm_notice_dlg replaces prior active confirm slot (dword_E64010)",
		failures
	)
	_check(boot_flow.window_man_view.handle_escape() and c2.is_closed and int(confirm_hits["cancel"]) == 2, "CANoticeDlg ESC closes with cancel", failures)
	var c3: CANoticeDlg = boot_flow.window_man_view.show_confirm_notice_dlg(
		"Confirm?",
		func() -> void: confirm_hits["ok"] += 1,
		func() -> void: confirm_hits["cancel"] += 1
	)
	c3.close_with_result(CANoticeDlg.CTRL_ID_OK)
	_check(int(confirm_hits["ok"]) == 1 and boot_flow.window_man_view.get_active_confirm_dlg() == null, "CANoticeDlg OK triggers confirm callback and clears slot", failures)
	boot_flow._request_global_exit_confirm()
	_check(boot_flow.window_man_view.get_active_confirm_dlg() != null, "StageFlowUI GlobalBar exit (6014) opens CANoticeDlg confirm", failures)
	boot_flow.window_man_view.handle_escape()
	_check(
		GameStage.get_exit_confirm_message(GameplayEnums.EGameMode.MODE_NORMAL) == ""
		and GameStage.get_exit_confirm_message(GameplayEnums.EGameMode.MODE_SURVIVAL) == ""
		and GameStage.get_exit_confirm_message(GameplayEnums.EGameMode.MODE_CAPTAIN) == ""
		and GameStage.get_exit_confirm_message(GameplayEnums.EGameMode.MODE_AI_BATTLE) == ""
		and GameStage.get_exit_confirm_message(GameplayEnums.EGameMode.MODE_PRACTICE) == ""
		and not GameStage.get_exit_confirm_message(GameplayEnums.EGameMode.MODE_ZOMBIE).is_empty()
		and not GameStage.get_exit_confirm_message(GameplayEnums.EGameMode.MODE_LADDER).is_empty()
		and not GameStage.get_exit_confirm_message(GameplayEnums.EGameMode.MODE_SNOWBALL_FIGHT).is_empty()
		and not GameStage.get_exit_confirm_message(GameplayEnums.EGameMode.MODE_CA_HERO).is_empty()
		and not GameStage.get_exit_confirm_message(GameplayEnums.EGameMode.MODE_CONFUSED_FIGHT).is_empty()
		and not GameStage.get_exit_confirm_message(GameplayEnums.EGameMode.MODE_MONSTER).is_empty()
		and not GameStage.get_exit_confirm_message(GameplayEnums.EGameMode.MODE_MONSTER_SEASON2).is_empty()
		and not GameStage.get_exit_confirm_message(GameplayEnums.EGameMode.MODE_RPG).is_empty()
		and not GameStage.get_exit_confirm_message(GameplayEnums.EGameMode.MODE_NORMAL, true).is_empty(),
		"GameStage.get_exit_confirm_message matches C sub_7E9BE0/sub_7E84EF/sub_7E6C02 rules",
		failures
	)
	boot_flow.free()

	return failures
