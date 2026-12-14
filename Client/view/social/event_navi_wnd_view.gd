# @orig_class: CEventManager, CGameEvent, CCustomEvent, CItemEvent, CAirPlaneEvent, CFreeBonusMapEvent, CGoldenFlagMapEvent, CSuperCharacterEvent, CSurpriseEventDlg, CEventMessageDlg, CEventNoticeDlg, CEventSendDataArgs, CQueryEventID, EventCounter, ICtrlEventHandler, IEventArgs, IEventListener, ISnowBallFightEventHandler, CBnbNaviWnd, CBrandNewNaviWnd, CBnbNaviContentCtrl, CEventNaviWnd, CDailyQuestNaviWnd, CDailyQuestNaviContent, CNormalQuestNaviWnd, CNormalQuestNaviContent, CEventPopupNaviContent, CMessagePopupNaviContent, CNonePopupNaviContent, CSeasonLadderPopupNaviContent, CWebPopupNaviContent, CNaviContentListWnd, CGONaviClockNpc
# @port_phase: P5_SOCIAL_MODES
class_name EventNaviWndView
extends CAUIPanel

# Authentic Crazy Arcade Event Control Center & Navi Notification Drawer mirroring:
#   - CEventManager / CGameEvent / CAirPlaneEvent / CGoldenFlagMapEvent / CFreeBonusMapEvent / CSuperCharacterEvent
#   - CBnbNaviWnd / CBrandNewNaviWnd / CEventNaviWnd / CDailyQuestNaviWnd / CNormalQuestNaviWnd / CNaviContentListWnd / CGONaviClockNpc
#   - Live JSON Event Activation Panel backed by Client/data/events_config.json (EventConfigManager).

signal event_reward_claimed(event_id: String, lucci_bonus: int)
signal navi_item_activated(navi_id: String)
signal event_toggled(event_id: String, enabled: bool)
signal dialog_closed

const CMD_CHECK_IN: int = 9901
const CMD_CLAIM_EVENT: int = 9902
const CMD_CLOSE: int = 9903
const CMD_ENABLE_ALL: int = 9904
const CMD_DISABLE_ALL: int = 9905

var ctx: AppContext = null
var img_lib: CAImageLib = null
var checked_in_days: int = 3
var events_data: Array[Dictionary] = [
	{"id": "ev_golden_flag", "title": "[Cờ Vàng] Săn Cờ Vàng nhận x2 Lucci", "reward": 500, "claimed": false},
	{"id": "ev_airplane", "title": "[Máy Bay Quà] Rơi hộp quà mỗi 15 phút", "reward": 350, "claimed": false},
	{"id": "ev_bonus_map", "title": "[Bonus Map] Bản đồ thưởng miễn phí cuối tuần", "reward": 400, "claimed": false},
	{"id": "ev_super_char", "title": "[Siêu Nhân Vật] Mở khóa trải nghiệm Super Khò Khò", "reward": 600, "claimed": false},
]
var selected_ev_idx: int = 0
var active_tab: int = 0 # 0 = Bật/Tắt Sự Kiện JSON, 1 = Điểm Danh & Quà Navi

var _frame: PanelContainer = null
var _tabs: CACtrlTab = null
var _json_panel: PanelContainer = null
var _json_list_vb: VBoxContainer = null
var _navi_panel: PanelContainer = null
var _navi_reward_img: CACtrlImage = null
var _navi_list: CACtrlListCombo = null
var _checkin_bar: CACtrlBarSlider = null
var _clock_lbl: CACtrlLabel = null
var _status_lbl: CACtrlLabel = null
var _btn_claim: CACtrlButton = null
var _btn_close: CACtrlButton = null


func _init() -> void:
	super._init(9900, Vector2(82.0, 52.0), Vector2(636.0, 496.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	if ctx != null:
		ctx.ensure_manifest_and_events_loaded()
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds("bnb_navi"))
		if bg != null and bg.is_valid():
			set_bg_image(bg)
		if _navi_reward_img != null:
			_navi_reward_img.bind_sprite(img_lib, [
				"BnbNavi/SurpriseEvent_Img_RewardAni",
				"BnbNavi/DailyQuest_Img_DefaultReward",
			], Vector2.ZERO)
		CAUISkinRegistry.bind_button(_btn_claim, img_lib, "navi_reward", "NHẬN QUÀ NAVI", Vector2(138.0, 30.0), "gold")
		CAUISkinRegistry.bind_button(_btn_close, img_lib, "navi_close", "ĐÓNG", Vector2(88.0, 30.0), "blue")
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_ENABLE_ALL: "common_yes",
			CMD_DISABLE_ALL: "common_no",
			CMD_CHECK_IN: "common_complete",
		})
	if has_valid_bg_sprite():
		if _frame != null:
			_frame.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 0, 10, 10, 0))
		if _json_panel != null:
			CAOrigUI.style_inner_panel(_json_panel, Color(0.95, 0.99, 1.0, 0.76))
		if _navi_panel != null:
			CAOrigUI.style_inner_panel(_navi_panel, Color(0.95, 0.99, 1.0, 0.76))
	_refresh_events()


func open_navi() -> void:
	if ctx != null:
		ctx.ensure_manifest_and_events_loaded()
		ctx.emit_ui_sound("Bt_c_Pop")
	_refresh_events()
	visible = true
	move_spring_to(Vector2(82.0, 52.0), Vector2(82.0, 28.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _refresh_events() -> void:
	_rebuild_json_event_rows()
	if _navi_list != null:
		_navi_list.clear_items()
		for ev: Dictionary in events_data:
			var tag: String = "[Đã nhận]" if bool(ev.get("claimed", false)) else "[Đang diễn ra]"
			_navi_list.add_entry("%s %s (+%d Lucci)" % [tag, str(ev.get("title", "")), int(ev.get("reward", 0))])
		_navi_list.select_entry(clampi(selected_ev_idx, 0, maxi(0, events_data.size() - 1)))
	if _checkin_bar != null:
		_checkin_bar.set_bar_value(clampf(float(checked_in_days) / 7.0 * 100.0, 0.0, 100.0), false)
	if _clock_lbl != null:
		var active_cnt: int = ctx.event_config.get_active_events().size() if (ctx != null and ctx.event_config != null) else 0
		var total_cnt: int = ctx.event_config.events.size() if (ctx != null and ctx.event_config != null) else 0
		var mult_val: float = ctx.event_config.get_combined_lucci_multiplier() if (ctx != null and ctx.event_config != null) else 1.0
		_clock_lbl.text = "Sự kiện JSON đang bật: %d/%d (x%.2f Lucci)  |  Điểm danh tuần: %d/7 ngày" % [active_cnt, total_cnt, mult_val, checked_in_days]
	_sync_tab_visibility()


func _sync_tab_visibility() -> void:
	if _json_panel != null:
		_json_panel.visible = (active_tab == 0)
	if _navi_panel != null:
		_navi_panel.visible = (active_tab == 1)


func _rebuild_json_event_rows() -> void:
	if _json_list_vb == null:
		return
	for ch: Node in _json_list_vb.get_children():
		ch.queue_free()
	if ctx == null or ctx.event_config == null or ctx.event_config.events.is_empty():
		var empty := CACtrlLabel.new(9915, "Chưa nạp dữ liệu Client/data/events_config.json.")
		CAOrigUI.style_label_body(empty, 11, CAOrigUI.COL_TEXT_NAVY)
		_json_list_vb.add_child(empty)
		return

	var row_idx: int = 0
	for ev: Dictionary in ctx.event_config.events:
		var eid: String = str(ev.get("id", ""))
		var ename: String = str(ev.get("name", eid))
		var edesc: String = str(ev.get("description", ""))
		var is_on: bool = bool(ev.get("enabled", false))
		var mult: float = float(ev.get("lucci_multiplier", 1.0))

		var row_card := PanelContainer.new()
		row_card.add_theme_stylebox_override(
			"panel",
			CAOrigUI.make_box(
				Color(0.90, 0.99, 0.92, 0.90) if is_on else Color(0.94, 0.96, 1.0, 0.88),
				Color(0.18, 0.68, 0.30) if is_on else Color(0.54, 0.66, 0.84),
				6, 1, 8, 5, 1
			)
		)
		_json_list_vb.add_child(row_card)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		row_card.add_child(hb)

		var info_vb := VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 2)
		hb.add_child(info_vb)

		var title_lbl := CACtrlLabel.new(9920 + row_idx * 4, "%s  (x%.2f Lucci)" % [ename, mult])
		CAOrigUI.style_label_body(title_lbl, 11, Color(0.06, 0.36, 0.14) if is_on else CAOrigUI.COL_TEXT_NAVY)
		info_vb.add_child(title_lbl)

		var desc_lbl := CACtrlLabel.new(9921 + row_idx * 4, edesc)
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		CAOrigUI.style_label_body(desc_lbl, 10, CAOrigUI.COL_TEXT_SUB)
		info_vb.add_child(desc_lbl)

		var bgm_v: Variant = ev.get("bgm_override", {})
		if bgm_v is Dictionary and not (bgm_v as Dictionary).is_empty():
			var bgm_dict: Dictionary = bgm_v as Dictionary
			var first_track: String = str(bgm_dict.values()[0])
			var btn_bgm := CACtrlButton.new(9922 + row_idx * 4, Vector2.ZERO)
			btn_bgm.bind_sprite(null, [], Vector2.ZERO, "Nghe nhạc", Vector2(72.0, 26.0), "purple", false)
			btn_bgm.add_theme_font_size_override("font_size", 10)
			btn_bgm.pressed.connect(func() -> void:
				if ctx != null:
					ctx.emit_ui_sound("Bt_c_Pop")
					ctx.play_manifest_bgm(first_track)
				if _status_lbl != null:
					_status_lbl.text = "Đang phát nhạc sự kiện: %s" % first_track
			)
			hb.add_child(btn_bgm)

		var btn_tog := CACtrlButton.new(9923 + row_idx * 4, Vector2.ZERO)
		btn_tog.bind_sprite(null, [], Vector2.ZERO, "ĐANG BẬT" if is_on else "ĐANG TẮT", Vector2(82.0, 26.0), "green" if is_on else "blue", false)
		btn_tog.add_theme_font_size_override("font_size", 10)
		btn_tog.pressed.connect(func() -> void:
			if ctx != null and ctx.event_config != null:
				var next_state: bool = ctx.event_config.toggle_event(eid, true)
				ctx.emit_ui_sound("Bt_c_CheckBox")
				event_toggled.emit(eid, next_state)
				_refresh_events()
				if _status_lbl != null:
					_status_lbl.text = "Đã %s sự kiện: %s (đã lưu cấu hình)." % ["BẬT" if next_state else "TẮT", ename]
		)
		hb.add_child(btn_tog)
		row_idx += 1


func _build_ui() -> void:
	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_frame)
	add_child(_frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	_frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("TRUNG TÂM SỰ KIỆN & NAVI (events_config.json / CBnbNaviWnd)", Callable(self, "close_dialog")))

	_clock_lbl = CACtrlLabel.new(9913, "")
	CAOrigUI.style_label_body(_clock_lbl, 11, Color(1.0, 0.96, 0.72))
	vb.add_child(_clock_lbl)

	_tabs = CACtrlTab.new(9912, Vector2.ZERO, Vector2(600.0, 28.0))
	_tabs.default_tab_size = Vector2(210.0, 26.0)
	_tabs.add_tab("Bật / Tắt Sự Kiện (JSON)")
	_tabs.add_tab("Điểm Danh & Quà Navi")
	_tabs.tab_selected.connect(func(idx: int) -> void:
		active_tab = idx
		_sync_tab_visibility()
	)
	vb.add_child(_tabs)

	# Tab 0: Live JSON Event Toggle List
	_json_panel = PanelContainer.new()
	_json_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_json_panel)
	vb.add_child(_json_panel)

	var j_scroll := ScrollContainer.new()
	j_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_json_panel.add_child(j_scroll)

	_json_list_vb = VBoxContainer.new()
	_json_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_json_list_vb.add_theme_constant_override("separation", 5)
	j_scroll.add_child(_json_list_vb)

	# Tab 1: Original Navi Check-in & Rewards
	_navi_panel = PanelContainer.new()
	_navi_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_navi_panel)
	vb.add_child(_navi_panel)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 8)
	_navi_panel.add_child(ivb)

	var n_hdr := HBoxContainer.new()
	n_hdr.add_theme_constant_override("separation", 8)
	ivb.add_child(n_hdr)

	_navi_reward_img = CACtrlImage.new(9914, Vector2.ZERO, Vector2(36.0, 36.0))
	_navi_reward_img.set_playing(true, true)
	n_hdr.add_child(_navi_reward_img)

	_checkin_bar = CACtrlBarSlider.new(9910, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(530.0, 22.0))
	_checkin_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_checkin_bar.fill_color = Color(0.22, 0.84, 0.44, 0.98)
	_checkin_bar.show_percent_text = true
	n_hdr.add_child(_checkin_bar)

	_navi_list = CACtrlListCombo.new(9911, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(580.0, 200.0))
	_navi_list.item_selected.connect(func(idx: int, _t: String) -> void:
		selected_ev_idx = idx
		if idx >= 0 and idx < events_data.size():
			navi_item_activated.emit(str(events_data[idx].get("id", "")))
	)
	ivb.add_child(_navi_list)

	_status_lbl = CACtrlLabel.new(9916, "Bật/tắt sự kiện trực tiếp từ Client/data/events_config.json — áp dụng ngay lập tức!")
	CAOrigUI.style_label_body(_status_lbl, 11, Color(0.92, 0.98, 1.0))
	vb.add_child(_status_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 6)
	vb.add_child(btn_row)

	var btn_all_on := CACtrlButton.new(CMD_ENABLE_ALL, Vector2.ZERO)
	btn_all_on.click_sound_wave = "Bt_c_Success"
	btn_all_on.bind_sprite(null, [], Vector2.ZERO, "BẬT TẤT CẢ", Vector2(100.0, 30.0), "green", false)
	btn_all_on.command_triggered.connect(_on_command)
	btn_row.add_child(btn_all_on)

	var btn_all_off := CACtrlButton.new(CMD_DISABLE_ALL, Vector2.ZERO)
	btn_all_off.click_sound_wave = "Bt_c_Cancle"
	btn_all_off.bind_sprite(null, [], Vector2.ZERO, "TẮT TẤT CẢ", Vector2(100.0, 30.0), "red", false)
	btn_all_off.command_triggered.connect(_on_command)
	btn_row.add_child(btn_all_off)

	var btn_chk := CACtrlButton.new(CMD_CHECK_IN, Vector2.ZERO)
	btn_chk.click_sound_wave = "Bt_c_Success"
	btn_chk.bind_sprite(null, [], Vector2.ZERO, "ĐIỂM DANH (+200L)", Vector2(138.0, 30.0), "green", false)
	btn_chk.command_triggered.connect(_on_command)
	btn_row.add_child(btn_chk)

	_btn_claim = CACtrlButton.new(CMD_CLAIM_EVENT, Vector2.ZERO)
	_btn_claim.click_sound_wave = "Bt_c_Success"
	_btn_claim.bind_sprite(null, [], Vector2.ZERO, "NHẬN QUÀ NAVI", Vector2(138.0, 30.0), "gold", false)
	_btn_claim.command_triggered.connect(_on_command)
	btn_row.add_child(_btn_claim)

	_btn_close = CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	_btn_close.click_sound_wave = "Bt_c_Out"
	_btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(88.0, 30.0), "blue", false)
	_btn_close.command_triggered.connect(_on_command)
	btn_row.add_child(_btn_close)

	_refresh_events()


func _on_command(cid: int) -> void:
	if cid == CMD_CLOSE:
		close_dialog()
	elif cid == CMD_ENABLE_ALL:
		if ctx != null and ctx.event_config != null:
			ctx.event_config.set_all_events_enabled(true, true)
			_refresh_events()
			if _status_lbl != null:
				_status_lbl.text = "Đã BẬT tất cả sự kiện trong events_config.json!"
	elif cid == CMD_DISABLE_ALL:
		if ctx != null and ctx.event_config != null:
			ctx.event_config.set_all_events_enabled(false, true)
			_refresh_events()
			if _status_lbl != null:
				_status_lbl.text = "Đã TẮT tất cả sự kiện về chế độ mặc định!"
	elif cid == CMD_CHECK_IN:
		checked_in_days = mini(7, checked_in_days + 1)
		if ctx != null and ctx.item_inventory != null:
			ctx.item_inventory.lucci_balance += 200
		_refresh_events()
		if _status_lbl != null:
			_status_lbl.text = "Điểm danh ngày %d/7 thành công! (+200 Lucci)" % checked_in_days
	elif cid == CMD_CLAIM_EVENT and not events_data.is_empty():
		var ev: Dictionary = events_data[clampi(selected_ev_idx, 0, events_data.size() - 1)]
		if bool(ev.get("claimed", false)):
			if _status_lbl != null:
				_status_lbl.text = "Bạn đã nhận phần thưởng sự kiện này rồi."
			return
		ev["claimed"] = true
		var bonus: int = int(ev.get("reward", 300))
		if ctx != null and ctx.item_inventory != null:
			ctx.item_inventory.lucci_balance += bonus
		_refresh_events()
		if _status_lbl != null:
			_status_lbl.text = "Nhận quà %s thành công (+%d Lucci)!" % [str(ev.get("title", "")), bonus]
		event_reward_claimed.emit(str(ev.get("id", "")), bonus)
