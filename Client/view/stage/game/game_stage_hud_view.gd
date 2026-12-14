# @orig_class: CGameStage, CGameMiniMapWnd, CMiniMapUI, CGOFuelGauge, CServerSyncTimer, CTimerNoticeDlg, CCmdGameStageEventPopup
# @port_phase: P3_4_GAME_HUD
class_name GameStageHudView
extends CAStageBaseView

# Authentic Crazy Arcade In-Game Stage HUD Overlay (800x600) mirroring:
#   - CGameStage right-hand sidebar (628..794) + match countdown timer (CServerSyncTimer)
#   - CGameMiniMapWnd / CMiniMapUI live radar overlay (15x13 grid player & boss markers)
#   - CGOFuelGauge (vehicle / booster / fever fuel meter)
#   - CTimerNoticeDlg (30s / 10s hurry-up warning & sudden-death notice)
#   - CCmdGameStageEventPopup (mid-match event banner & exit/quick-item controls)

signal item_slot_triggered(slot_index: int)
signal exit_match_requested
signal chat_message_submitted(text: String)
signal timer_expired

const CMD_EXIT_GAME: int = 8001
const CMD_TOGGLE_MINIMAP: int = 8002
const CMD_TOGGLE_OPTION: int = 8003

var total_match_sec: float = 180.0
var remaining_sec: float = 180.0
var timer_running: bool = false
var server_time_offset_ms: int = 0
var _hurry_30_shown: bool = false
var _hurry_10_shown: bool = false

var _sidebar: PanelContainer = null
var _timer_box: PanelContainer = null
var _roster_panel: PanelContainer = null
var _timer_lbl: CACtrlLabel = null
var _score_lbl: CACtrlLabel = null
var _fuel_lbl: CACtrlLabel = null
var _fuel_icon_img: CACtrlImage = null
var _fuel_bar: CACtrlBarSlider = null
var _minimap_box: PanelContainer = null
var _minimap_bg_img: CACtrlImage = null
var _minimap_canvas: Control = null
var _minimap_markers: Array[Dictionary] = []
var _item_slots: Array[CACtrlSlotLayout] = []
var _roster_list: VBoxContainer = null
var _chat_edit: CACtrlChatEdit = null
var _timer_notice_panel: PanelContainer = null
var _hurry_img: CACtrlImage = null
var _timer_notice_lbl: CACtrlLabel = null
var _timer_notice_ttl: float = 0.0
var _event_popup_panel: PanelContainer = null
var _event_icon_img: CACtrlImage = null
var _event_popup_lbl: CACtrlLabel = null
var _event_popup_ttl: float = 0.0
var _btn_exit: CACtrlButton = null
var _btn_minimap: CACtrlButton = null


func _init() -> void:
	super._init("GameStage")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_hud()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib, p_win_man: CAWindowManagerView = null) -> void:
	bind_stage_services(p_ctx, p_img_lib, p_win_man)
	load_stage_background(CAUISkinRegistry.get_stage_backgrounds("game"))
	if _sidebar != null:
		if has_bg_sprite:
			var empty_sb := StyleBoxEmpty.new()
			_sidebar.add_theme_stylebox_override("panel", empty_sb)
		else:
			_sidebar.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.06, 0.20, 0.48, 0.92), Color(0.56, 0.84, 1.0), 10, 2, 8, 8, 2))
	if _timer_box != null:
		var t_alpha: float = 0.72 if has_bg_sprite else 0.95
		_timer_box.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.04, 0.12, 0.30, t_alpha), Color(1.0, 0.84, 0.28), 6, 2, 4, 4, 0))
	if _minimap_box != null:
		var m_alpha: float = 0.56 if has_bg_sprite else 0.94
		_minimap_box.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.04, 0.16, 0.24, m_alpha), Color(0.45, 0.86, 0.72), 6, 1, 4, 4, 0))
	if _roster_panel != null:
		var r_alpha: float = 0.68 if has_bg_sprite else 0.90
		_roster_panel.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.05, 0.14, 0.34, r_alpha), Color(0.40, 0.72, 0.96), 6, 1, 6, 4, 0))

	CAUISkinRegistry.bind_button(_btn_exit, img_lib, "game_exit", "Thoát trận", Vector2(150.0, 28.0), "red", false)
	CAUISkinRegistry.bind_button(_btn_minimap, img_lib, "game_minimap", "Bản đồ nhỏ", Vector2(150.0, 24.0), "blue", false)
	if _minimap_bg_img != null:
		_minimap_bg_img.bind_sprite(img_lib, ["Game/Minimap_backGround"], Vector2.ZERO, false, Vector2(142.0, 88.0), false)
	if _fuel_icon_img != null:
		_fuel_icon_img.bind_sprite(img_lib, ["Game/GaugeImg", "Game/GaugeBg"], Vector2.ZERO, false, Vector2(16.0, 16.0), false)
	if _hurry_img != null:
		_hurry_img.bind_sprite(img_lib, ["Game/HurryUp", "Game/S_Warning"], Vector2.ZERO, false, Vector2(36.0, 36.0), true)
	if _event_icon_img != null:
		_event_icon_img.bind_sprite(img_lib, ["Game/Game_SurpriseMission", "Game/Mission"], Vector2.ZERO, false, Vector2(26.0, 24.0), false)
	for slot: CACtrlSlotLayout in _item_slots:
		slot.icon_renderer = icon_renderer
		if img_lib != null:
			var box_res: CAImageResource = img_lib.load_sprite_candidates(["Game/UserItemBox00", "Game/ItemBox00"])
			if box_res != null and box_res.is_valid():
				slot.slot_bg_image = box_res


func start_sync_timer(duration_sec: float = 180.0, p_offset_ms: int = 0) -> void:
	total_match_sec = maxf(1.0, duration_sec)
	remaining_sec = total_match_sec
	server_time_offset_ms = p_offset_ms
	timer_running = true
	_hurry_30_shown = false
	_hurry_10_shown = false
	_update_timer_display()


func stop_sync_timer() -> void:
	timer_running = false


func sync_server_time(remaining: float, offset_ms: int = 0) -> void:
	remaining_sec = clampf(remaining, 0.0, total_match_sec)
	server_time_offset_ms = offset_ms
	_update_timer_display()


func set_fuel_ratio(ratio: float) -> void:
	if _fuel_bar != null:
		_fuel_bar.set_bar_value(clampf(ratio, 0.0, 1.0) * 100.0, false)


func set_score_text(text: String) -> void:
	if _score_lbl != null:
		_score_lbl.text = text


func update_minimap_markers(markers: Array) -> void:
	_minimap_markers.clear()
	for raw in markers:
		if raw is Dictionary:
			_minimap_markers.append(raw as Dictionary)
	if _minimap_canvas != null:
		_minimap_canvas.queue_redraw()


func update_roster(players: Array) -> void:
	if _roster_list == null:
		return
	for ch: Node in _roster_list.get_children():
		ch.queue_free()
	for i in range(mini(players.size(), 8)):
		var p: Dictionary = players[i] as Dictionary if players[i] is Dictionary else {}
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		_roster_list.add_child(row)

		var alive: bool = bool(p.get("alive", true))
		var nick: String = str(p.get("name", "Player %d" % (i + 1)))
		var team: int = int(p.get("team", i % 2))
		var dot := ColorRect.new()
		dot.custom_minimum_size = Vector2(10.0, 10.0)
		dot.color = Color(0.95, 0.25, 0.22) if team == 0 else Color(0.22, 0.56, 0.98)
		if not alive:
			dot.color = Color(0.45, 0.45, 0.48)
		row.add_child(dot)

		var lbl := CACtrlLabel.new(8050 + i, "%s%s" % [nick, "" if alive else " [KO]"])
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.apply_body_style(11, Color(1.0, 0.96, 0.88) if alive else Color(0.62, 0.66, 0.72))
		row.add_child(lbl)


func set_quick_item(slot_idx: int, item_id: int, count: int, icon_path: String = "") -> void:
	if slot_idx < 0 or slot_idx >= _item_slots.size():
		return
	var sl: CACtrlSlotLayout = _item_slots[slot_idx]
	if item_id < 0 or count <= 0:
		sl.clear_slot()
	else:
		sl.set_slot_item(item_id, count, icon_path)


func show_timer_notice(msg: String, duration: float = 2.6) -> void:
	if _timer_notice_lbl != null:
		_timer_notice_lbl.text = msg
	if _timer_notice_panel != null:
		_timer_notice_panel.visible = true
	_timer_notice_ttl = maxf(0.5, duration)


func show_event_popup(title: String, duration: float = 3.2) -> void:
	if _event_popup_lbl != null:
		_event_popup_lbl.text = title
	if _event_popup_panel != null:
		_event_popup_panel.visible = true
	_event_popup_ttl = maxf(0.5, duration)


func _process(delta: float) -> void:
	if timer_running and remaining_sec > 0.0:
		remaining_sec = maxf(0.0, remaining_sec - delta)
		_update_timer_display()
		if not _hurry_30_shown and remaining_sec <= 30.0:
			_hurry_30_shown = true
			show_timer_notice("HURRY UP! CÒN 30 GIÂY!", 2.5)
		elif not _hurry_10_shown and remaining_sec <= 10.0:
			_hurry_10_shown = true
			show_timer_notice("SẮP HẾT GIỜ! 10 GIÂY CUỐI!", 2.5)
		if remaining_sec <= 0.0:
			timer_running = false
			show_timer_notice("TIME OVER!", 2.5)
			timer_expired.emit()

	if _timer_notice_ttl > 0.0:
		_timer_notice_ttl -= delta
		if _timer_notice_ttl <= 0.0 and _timer_notice_panel != null:
			_timer_notice_panel.visible = false

	if _event_popup_ttl > 0.0:
		_event_popup_ttl -= delta
		if _event_popup_ttl <= 0.0 and _event_popup_panel != null:
			_event_popup_panel.visible = false


func _update_timer_display() -> void:
	if _timer_lbl == null:
		return
	var sec_int: int = int(ceil(remaining_sec))
	var mm: int = sec_int / 60
	var ss: int = sec_int % 60
	_timer_lbl.text = "%02d:%02d" % [mm, ss]
	var urgent: bool = sec_int <= 30
	_timer_lbl.set_text_color(Color(1.0, 0.34, 0.24) if urgent else Color(1.0, 0.94, 0.42))


func _build_hud() -> void:
	# Right-side classic Crazy Arcade GameStage sidebar (x=628..794, y=8..592)
	_sidebar = PanelContainer.new()
	_sidebar.position = Vector2(628.0, 8.0)
	_sidebar.size = Vector2(166.0, 584.0)
	_sidebar.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.06, 0.20, 0.48, 0.92), Color(0.56, 0.84, 1.0), 10, 2, 8, 8, 2))
	add_child(_sidebar)

	var svb := VBoxContainer.new()
	svb.add_theme_constant_override("separation", 6)
	_sidebar.add_child(svb)

	# 1. Server Sync Timer (CServerSyncTimer)
	_timer_box = PanelContainer.new()
	_timer_box.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.04, 0.12, 0.30, 0.95), Color(1.0, 0.84, 0.28), 6, 2, 4, 4, 0))
	svb.add_child(_timer_box)

	var tvb := VBoxContainer.new()
	tvb.add_theme_constant_override("separation", 2)
	_timer_box.add_child(tvb)

	_timer_lbl = CACtrlLabel.new(8030, "03:00")
	_timer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timer_lbl.apply_title_style(22, Color(1.0, 0.94, 0.42))
	tvb.add_child(_timer_lbl)

	_score_lbl = CACtrlLabel.new(8031, "RED 0  :  0 BLUE")
	_score_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_score_lbl.apply_body_style(11, Color(0.86, 0.96, 1.0))
	tvb.add_child(_score_lbl)

	# 2. MiniMap (CGameMiniMapWnd / CMiniMapUI)
	_btn_minimap = CACtrlButton.new(CMD_TOGGLE_MINIMAP, Vector2.ZERO)
	_btn_minimap.bind_sprite(null, [], Vector2.ZERO, "Bản đồ nhỏ", Vector2(150.0, 24.0), "blue", false)
	_btn_minimap.command_triggered.connect(_on_command)
	svb.add_child(_btn_minimap)

	_minimap_box = PanelContainer.new()
	_minimap_box.custom_minimum_size = Vector2(150.0, 96.0)
	_minimap_box.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.04, 0.16, 0.24, 0.94), Color(0.45, 0.86, 0.72), 6, 1, 4, 4, 0))
	svb.add_child(_minimap_box)

	_minimap_bg_img = CACtrlImage.new(8032, Vector2.ZERO, Vector2(142.0, 88.0))
	_minimap_bg_img.fallback_fill = Color(0.04, 0.16, 0.22, 0.25)
	_minimap_bg_img.fallback_border = Color(0.32, 0.66, 0.56, 0.30)
	_minimap_box.add_child(_minimap_bg_img)

	_minimap_canvas = Control.new()
	_minimap_canvas.custom_minimum_size = Vector2(140.0, 86.0)
	_minimap_canvas.draw.connect(_draw_minimap)
	_minimap_box.add_child(_minimap_canvas)

	# 3. Fuel / Booster Gauge (CGOFuelGauge)
	var fuel_hdr := HBoxContainer.new()
	fuel_hdr.add_theme_constant_override("separation", 4)
	svb.add_child(fuel_hdr)

	_fuel_icon_img = CACtrlImage.new(8033, Vector2.ZERO, Vector2(16.0, 16.0))
	_fuel_icon_img.custom_minimum_size = Vector2(16.0, 16.0)
	_fuel_icon_img.fallback_fill = Color(1.0, 0.68, 0.14, 0.35)
	_fuel_icon_img.fallback_border = Color(1.0, 0.86, 0.28, 0.65)
	fuel_hdr.add_child(_fuel_icon_img)

	_fuel_lbl = CACtrlLabel.new(8034, "Nhiên liệu / Năng lượng:")
	_fuel_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fuel_lbl.apply_body_style(10, Color(0.80, 0.94, 1.0))
	fuel_hdr.add_child(_fuel_lbl)

	_fuel_bar = CACtrlBarSlider.new(8010, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(150.0, 14.0))
	_fuel_bar.fill_color = Color(1.0, 0.68, 0.14, 0.98)
	_fuel_bar.show_percent_text = true
	_fuel_bar.set_bar_value(100.0, false)
	svb.add_child(_fuel_bar)

	# 4. Player Roster (up to 8 players)
	_roster_panel = PanelContainer.new()
	_roster_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_roster_panel.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.05, 0.14, 0.34, 0.90), Color(0.40, 0.72, 0.96), 6, 1, 6, 4, 0))
	svb.add_child(_roster_panel)

	_roster_list = VBoxContainer.new()
	_roster_list.add_theme_constant_override("separation", 3)
	_roster_panel.add_child(_roster_list)

	# 5. 6-Slot Quick Item Grid (Keys 1~6)
	var item_grid := GridContainer.new()
	item_grid.columns = 3
	item_grid.add_theme_constant_override("h_separation", 4)
	item_grid.add_theme_constant_override("v_separation", 4)
	svb.add_child(item_grid)

	for i in range(6):
		var slot := CACtrlSlotLayout.new(i, Vector2(46.0, 42.0))
		slot.slot_clicked.connect(func(sidx: int, _iid: int) -> void: item_slot_triggered.emit(sidx))
		item_grid.add_child(slot)
		_item_slots.append(slot)

	# 6. Exit button
	_btn_exit = CACtrlButton.new(CMD_EXIT_GAME, Vector2.ZERO)
	_btn_exit.bind_sprite(null, [], Vector2.ZERO, "Thoát trận", Vector2(150.0, 28.0), "red", false)
	_btn_exit.command_triggered.connect(_on_command)
	svb.add_child(_btn_exit)

	# 7. Compact in-game chat bar (bottom-left of playfield)
	_chat_edit = CACtrlChatEdit.new(8020, 96)
	_chat_edit.set_orig_rect(14.0, 566.0, 400.0, 24.0)
	_chat_edit.chat_submitted.connect(func(_ch: int, _target: String, msg: String) -> void: chat_message_submitted.emit(msg))
	add_child(_chat_edit)

	# 8. Timer Notice Dialog Banner (CTimerNoticeDlg)
	_timer_notice_panel = PanelContainer.new()
	_timer_notice_panel.position = Vector2(150.0, 224.0)
	_timer_notice_panel.size = Vector2(330.0, 54.0)
	_timer_notice_panel.visible = false
	_timer_notice_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_timer_notice_panel.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.58, 0.08, 0.08, 0.90), Color(1.0, 0.86, 0.24), 12, 3, 12, 8, 4))
	add_child(_timer_notice_panel)

	var nhb := HBoxContainer.new()
	nhb.alignment = BoxContainer.ALIGNMENT_CENTER
	nhb.add_theme_constant_override("separation", 8)
	_timer_notice_panel.add_child(nhb)

	_hurry_img = CACtrlImage.new(8035, Vector2.ZERO, Vector2(36.0, 36.0))
	_hurry_img.custom_minimum_size = Vector2(36.0, 36.0)
	_hurry_img.fallback_fill = Color(1.0, 0.36, 0.16, 0.35)
	_hurry_img.fallback_border = Color(1.0, 0.88, 0.28, 0.75)
	nhb.add_child(_hurry_img)

	_timer_notice_lbl = CACtrlLabel.new(8036, "")
	_timer_notice_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timer_notice_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_timer_notice_lbl.apply_title_style(16, Color(1.0, 0.96, 0.72))
	nhb.add_child(_timer_notice_lbl)

	# 9. Mid-match Event Popup (CCmdGameStageEventPopup)
	_event_popup_panel = PanelContainer.new()
	_event_popup_panel.position = Vector2(130.0, 14.0)
	_event_popup_panel.size = Vector2(370.0, 36.0)
	_event_popup_panel.visible = false
	_event_popup_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_event_popup_panel.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.08, 0.34, 0.72, 0.92), Color(1.0, 0.88, 0.30), 8, 2, 10, 4, 2))
	add_child(_event_popup_panel)

	var ehb := HBoxContainer.new()
	ehb.alignment = BoxContainer.ALIGNMENT_CENTER
	ehb.add_theme_constant_override("separation", 6)
	_event_popup_panel.add_child(ehb)

	_event_icon_img = CACtrlImage.new(8037, Vector2.ZERO, Vector2(26.0, 24.0))
	_event_icon_img.custom_minimum_size = Vector2(26.0, 24.0)
	_event_icon_img.fallback_fill = Color(0.24, 0.56, 0.96, 0.35)
	_event_icon_img.fallback_border = Color(1.0, 0.88, 0.30, 0.75)
	ehb.add_child(_event_icon_img)

	_event_popup_lbl = CACtrlLabel.new(8038, "")
	_event_popup_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_event_popup_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_event_popup_lbl.apply_title_style(12, Color(1.0, 0.96, 0.78))
	ehb.add_child(_event_popup_lbl)


func _draw_minimap() -> void:
	if _minimap_canvas == null:
		return
	var sz: Vector2 = _minimap_canvas.size
	var fill_alpha: float = 0.25 if (_minimap_bg_img != null and _minimap_bg_img.has_sprite()) else 0.85
	_minimap_canvas.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.06, 0.24, 0.18, fill_alpha), true)
	# Subtle 15x13 grid lines
	for gx in range(1, 15):
		var x: float = sz.x * (float(gx) / 15.0)
		_minimap_canvas.draw_line(Vector2(x, 0.0), Vector2(x, sz.y), Color(0.18, 0.44, 0.36, 0.32), 1.0)
	for gy in range(1, 13):
		var y: float = sz.y * (float(gy) / 13.0)
		_minimap_canvas.draw_line(Vector2(0.0, y), Vector2(sz.x, y), Color(0.18, 0.44, 0.36, 0.32), 1.0)
	for mk: Dictionary in _minimap_markers:
		var nx: float = clampf(float(mk.get("nx", 0.5)), 0.0, 1.0)
		var ny: float = clampf(float(mk.get("ny", 0.5)), 0.0, 1.0)
		var col: Color = mk.get("color", Color(1.0, 0.90, 0.22)) as Color
		var rad: float = float(mk.get("radius", 3.5))
		_minimap_canvas.draw_circle(Vector2(nx * sz.x, ny * sz.y), rad, col)


func _on_command(cid: int) -> void:
	if cid == CMD_EXIT_GAME:
		exit_match_requested.emit()
	elif cid == CMD_TOGGLE_MINIMAP and _minimap_box != null:
		_minimap_box.visible = not _minimap_box.visible
