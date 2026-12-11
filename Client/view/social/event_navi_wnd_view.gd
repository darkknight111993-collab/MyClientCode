# @orig_class: CEventManager, CGameEvent, CCustomEvent, CItemEvent, CAirPlaneEvent, CFreeBonusMapEvent, CGoldenFlagMapEvent, CSuperCharacterEvent, CSurpriseEventDlg, CEventMessageDlg, CEventNoticeDlg, CEventSendDataArgs, CQueryEventID, EventCounter, ICtrlEventHandler, IEventArgs, IEventListener, ISnowBallFightEventHandler, CBnbNaviWnd, CBrandNewNaviWnd, CBnbNaviContentCtrl, CEventNaviWnd, CDailyQuestNaviWnd, CDailyQuestNaviContent, CNormalQuestNaviWnd, CNormalQuestNaviContent, CEventPopupNaviContent, CMessagePopupNaviContent, CNonePopupNaviContent, CSeasonLadderPopupNaviContent, CWebPopupNaviContent, CNaviContentListWnd, CGONaviClockNpc
# @port_phase: P5_SOCIAL_MODES
class_name EventNaviWndView
extends CAUIPanel

# Authentic Crazy Arcade Event Calendar & Navi Notification Drawer mirroring:
#   - CEventManager / CGameEvent / CAirPlaneEvent / CGoldenFlagMapEvent / CFreeBonusMapEvent / CSuperCharacterEvent
#   - CBnbNaviWnd / CBrandNewNaviWnd / CEventNaviWnd / CDailyQuestNaviWnd / CNormalQuestNaviWnd / CNaviContentListWnd / CGONaviClockNpc

signal event_reward_claimed(event_id: String, lucci_bonus: int)
signal navi_item_activated(navi_id: String)
signal dialog_closed

const CMD_CHECK_IN: int = 9901
const CMD_CLAIM_EVENT: int = 9902
const CMD_CLOSE: int = 9903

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

var _navi_list: CACtrlListCombo = null
var _checkin_bar: CACtrlBarSlider = null
var _clock_lbl: Label = null
var _status_lbl: Label = null


func _init() -> void:
	super._init(9900, Vector2(106.0, 74.0), Vector2(588.0, 448.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	_refresh_events()


func open_navi() -> void:
	_refresh_events()
	visible = true
	move_spring_to(Vector2(106.0, 74.0), Vector2(106.0, 48.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _refresh_events() -> void:
	if _navi_list != null:
		_navi_list.clear_items()
		for ev: Dictionary in events_data:
			var tag: String = "[Đã nhận]" if bool(ev.get("claimed", false)) else "[Đang diễn ra]"
			_navi_list.add_entry("%s %s (+%d Lucci)" % [tag, str(ev.get("title", "")), int(ev.get("reward", 0))])
		_navi_list.select_entry(clampi(selected_ev_idx, 0, maxi(0, events_data.size() - 1)))
	if _checkin_bar != null:
		_checkin_bar.set_bar_value(clampf(float(checked_in_days) / 7.0 * 100.0, 0.0, 100.0), false)
	if _clock_lbl != null:
		_clock_lbl.text = "Điểm danh tuần: %d / 7 ngày  |  Đồng hồ Navi (CGONaviClockNpc): Hoạt động" % checked_in_days


func _build_ui() -> void:
	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(frame)
	add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("SỰ KIỆN & THÔNG BÁO NAVI (CBnbNaviWnd / CEventManager)", Callable(self, "close_dialog")))

	var inner := PanelContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(inner)
	vb.add_child(inner)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 8)
	inner.add_child(ivb)

	_clock_lbl = Label.new()
	CAOrigUI.style_label_body(_clock_lbl, 12, Color(0.10, 0.34, 0.68))
	ivb.add_child(_clock_lbl)

	_checkin_bar = CACtrlBarSlider.new(9910, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(540.0, 18.0))
	_checkin_bar.fill_color = Color(0.22, 0.84, 0.44, 0.98)
	_checkin_bar.show_percent_text = true
	ivb.add_child(_checkin_bar)

	_navi_list = CACtrlListCombo.new(9911, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(540.0, 180.0))
	_navi_list.item_selected.connect(func(idx: int, _t: String) -> void:
		selected_ev_idx = idx
		if idx >= 0 and idx < events_data.size():
			navi_item_activated.emit(str(events_data[idx].get("id", "")))
	)
	ivb.add_child(_navi_list)

	_status_lbl = Label.new()
	_status_lbl.text = "Điểm danh hàng ngày và nhận quà sự kiện Navi!"
	CAOrigUI.style_label_body(_status_lbl, 11, CAOrigUI.COL_TEXT_NAVY)
	ivb.add_child(_status_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 10)
	vb.add_child(btn_row)

	var btn_chk := CACtrlButton.new(CMD_CHECK_IN, Vector2.ZERO)
	btn_chk.bind_sprite(null, [], Vector2.ZERO, "ĐIỂM DANH (+200 L)", Vector2(158.0, 32.0), "green", false)
	btn_chk.command_triggered.connect(_on_command)
	btn_row.add_child(btn_chk)

	var btn_cl := CACtrlButton.new(CMD_CLAIM_EVENT, Vector2.ZERO)
	btn_cl.bind_sprite(null, [], Vector2.ZERO, "NHẬN QUÀ SỰ KIỆN", Vector2(158.0, 32.0), "gold", false)
	btn_cl.command_triggered.connect(_on_command)
	btn_row.add_child(btn_cl)

	var btn_close := CACtrlButton.new(CMD_CLOSE, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(96.0, 32.0), "blue", false)
	btn_close.command_triggered.connect(_on_command)
	btn_row.add_child(btn_close)

	_refresh_events()


func _on_command(cid: int) -> void:
	if cid == CMD_CLOSE:
		close_dialog()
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
