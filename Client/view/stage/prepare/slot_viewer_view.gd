# @orig_class: CGameSlot, CGameSessionSlot, CIDSlot, CSlotList, CSlotListMain, CSlotViewer, CSlotWndViewer, CSlotDecoWnd, CGOSlotDecorator, CGameSlotAutoEmotion, CGameSlotFanfare, CShopSlotWnd, CMarketSlotWnd, CMagicBookMarketSlotWnd, CSlotViewerStrategy
# @port_phase: P3_3_LOBBY_PREPARE
class_name CASlotViewerView
extends PanelContainer

# Authentic Crazy Arcade Prepare Room player slot widget mirroring CSlotViewer + CGameSlot.
# C++ CPrepareStage slot geometry: 102x140 px.
# Zero-fallback discipline: when original PNG sprites are not unpacked on disk,
# hides synthetic fallback rectangles/boxes while keeping outlined labels & exact C hitboxes.

signal slot_clicked(slot_index: int)
signal slot_toggle_requested(slot_index: int)
signal team_cycle_requested(slot_index: int)
signal heart_clicked(slot_index: int)
signal practice_level_delta(slot_index: int, delta: int)

const TEAM_COLORS: Array[Color] = [
	Color(0.86, 0.22, 0.18),
	Color(0.14, 0.46, 0.90),
	Color(0.84, 0.64, 0.06),
	Color(0.16, 0.66, 0.28),
	Color(0.56, 0.24, 0.82),
	Color(0.92, 0.46, 0.10),
	Color(0.88, 0.30, 0.60),
	Color(0.08, 0.64, 0.72),
]

const TEAM_SHORT_NAMES: Array[String] = [
	"Đỏ", "Xanh", "Vàng", "Lá", "Tím", "Cam", "Hồng", "Ngọc"
]

var slot_index: int = 0
var slot_skin_mode: String = "normal" # normal | rpg | ai_battle | hc | practice
var no_fallback_draw: bool = true

var _avatar: CAAvatarRenderer = null
var _team_bar_img: CACtrlImage = null
var _badge_lbl: CACtrlLabel = null
var _name_lbl: CACtrlLabel = null
var _state_lbl: CACtrlLabel = null
var _toggle_btn: CACtrlButton = null
var _heart_btn: CACtrlButton = null
var _btn_lv_up: CACtrlButton = null
var _btn_lv_down: CACtrlButton = null
var _occupied: bool = false
var _closed: bool = false
var _locked: bool = false
var _transparent_bg: bool = true
var _last_img_lib: CAImageLib = null


func _init(p_slot_index: int = 0) -> void:
	slot_index = p_slot_index
	custom_minimum_size = Vector2(102.0, 140.0)
	size = Vector2(102.0, 140.0)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_apply_panel_style(false, Color(0.55, 0.65, 0.75))

	var root_box := Control.new()
	root_box.custom_minimum_size = Vector2(102.0, 140.0)
	root_box.size = Vector2(102.0, 140.0)
	root_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root_box)

	_team_bar_img = CACtrlImage.new(3310 + slot_index, Vector2(4.0, 4.0), Vector2(94.0, 18.0))
	_team_bar_img.fallback_fill = Color(0.0, 0.0, 0.0, 0.0)
	_team_bar_img.fallback_border = Color(0.0, 0.0, 0.0, 0.0)
	root_box.add_child(_team_bar_img)

	_badge_lbl = CACtrlLabel.new(3320 + slot_index, "Ô TRỐNG", Vector2(4.0, 4.0))
	_badge_lbl.set_orig_rect(4.0, 4.0, 94.0, 18.0)
	_badge_lbl.apply_outline_style(9, Color(1.0, 0.94, 0.56), Color(0.04, 0.12, 0.30), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	root_box.add_child(_badge_lbl)

	_avatar = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_MY_INFO, Vector2(76.0, 80.0))
	_avatar.position = Vector2(13.0, 24.0)
	_avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_box.add_child(_avatar)

	_name_lbl = CACtrlLabel.new(3330 + slot_index, "Nhấn thêm", Vector2(4.0, 105.0))
	_name_lbl.set_orig_rect(4.0, 105.0, 94.0, 16.0)
	_name_lbl.apply_outline_style(10, Color.WHITE, Color(0.04, 0.12, 0.28), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	root_box.add_child(_name_lbl)

	_state_lbl = CACtrlLabel.new(3340 + slot_index, "", Vector2(4.0, 121.0))
	_state_lbl.set_orig_rect(4.0, 121.0, 94.0, 15.0)
	_state_lbl.apply_outline_style(9, Color(0.55, 0.98, 0.62), Color(0.04, 0.16, 0.10), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	root_box.add_child(_state_lbl)

	# CPrepareStage slot open/close button (ID 3400 + i)
	_toggle_btn = CACtrlButton.new(3400 + slot_index, Vector2(78.0, 3.0))
	_toggle_btn.no_fallback_draw = true
	_toggle_btn.click_sound_wave = "Bt_c_Pop"
	_toggle_btn.bind_sprite(null, [], Vector2(78.0, 3.0), "×", Vector2(20.0, 18.0), "red", true)
	_toggle_btn.add_theme_font_size_override("font_size", 10)
	_toggle_btn.visible = false
	_toggle_btn.pressed.connect(func() -> void:
		slot_toggle_requested.emit(slot_index)
	)
	root_box.add_child(_toggle_btn)

	# CPrepareStage HeartPoint button (ID 3600 + i, slot + (3, 123))
	_heart_btn = CACtrlButton.new(3600 + slot_index, Vector2(3.0, 120.0))
	_heart_btn.no_fallback_draw = true
	_heart_btn.click_sound_wave = "Bt_c_Pop"
	_heart_btn.bind_sprite(null, [], Vector2(3.0, 120.0), "♥", Vector2(18.0, 18.0), "red", true)
	_heart_btn.add_theme_font_size_override("font_size", 10)
	_heart_btn.visible = false
	_heart_btn.pressed.connect(func() -> void:
		heart_clicked.emit(slot_index)
	)
	root_box.add_child(_heart_btn)

	# CPrepareStrategyTutorial (PraticePrepare/LevelUp 4008+i & LevelDown 4000+i, offset +44px Y)
	_btn_lv_up = CACtrlButton.new(4008 + slot_index, Vector2(78.0, 34.0))
	_btn_lv_up.no_fallback_draw = true
	_btn_lv_up.click_sound_wave = "Bt_c_Pop"
	_btn_lv_up.bind_sprite(null, [], Vector2(78.0, 34.0), "▲", Vector2(20.0, 20.0), "gold", true)
	_btn_lv_up.visible = false
	_btn_lv_up.pressed.connect(func() -> void:
		practice_level_delta.emit(slot_index, 1)
	)
	root_box.add_child(_btn_lv_up)

	_btn_lv_down = CACtrlButton.new(4000 + slot_index, Vector2(78.0, 78.0))
	_btn_lv_down.no_fallback_draw = true
	_btn_lv_down.click_sound_wave = "Bt_c_Pop"
	_btn_lv_down.bind_sprite(null, [], Vector2(78.0, 78.0), "▼", Vector2(20.0, 20.0), "blue", true)
	_btn_lv_down.visible = false
	_btn_lv_down.pressed.connect(func() -> void:
		practice_level_delta.emit(slot_index, -1)
	)
	root_box.add_child(_btn_lv_down)

	set_empty()


func set_transparent_over_sprite(flag: bool) -> void:
	_transparent_bg = flag or no_fallback_draw
	_apply_panel_style(_occupied, Color(0.55, 0.65, 0.75))


func set_skin_mode(p_mode: String) -> void:
	slot_skin_mode = p_mode


func _apply_panel_style(occ: bool, accent: Color) -> void:
	if no_fallback_draw or _transparent_bg:
		add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		return
	var bg_c: Color = Color(accent.r, accent.g, accent.b, 0.18) if occ else Color(0.84, 0.89, 0.94, 0.72)
	var brd_c: Color = accent if occ else Color(0.55, 0.65, 0.75)
	add_theme_stylebox_override("panel", CAOrigUI.make_box(bg_c, brd_c, 8, 2, 0, 0, 1))


func _slot_btn_skin_key(is_open_action: bool) -> String:
	match slot_skin_mode:
		"rpg":
			return "prepare_slot_rpg_open" if is_open_action else "prepare_slot_rpg_close"
		"ai_battle":
			return "prepare_slot_ai_open" if is_open_action else "prepare_slot_ai_close"
		_:
			return "prepare_slot_open" if is_open_action else "prepare_slot_close"


func apply_slot_data(data: Dictionary, img_lib: CAImageLib = null) -> void:
	if img_lib != null:
		_last_img_lib = img_lib
	_occupied = bool(data.get("occupied", true))
	_closed = bool(data.get("closed", false))
	_locked = bool(data.get("locked", false))
	if _locked:
		set_empty(true, true)
		return
	if not _occupied:
		set_empty(_closed, false)
		return

	var nick: String = str(data.get("name", "Player %d" % (slot_index + 1)))
	var is_master: bool = bool(data.get("master", false))
	var is_p2: bool = bool(data.get("is_p2", false))
	var is_ready: bool = bool(data.get("ready", false))
	var is_bot: bool = bool(data.get("bot", false))
	var cid: int = int(data.get("char_id", 0))
	var raw_team: int = int(data.get("team", GameplayEnums.ETeamColor.TEAM_RED))
	var team_idx: int = clampi(raw_team - 1 if raw_team >= 1 else raw_team, 0, 7)
	var team_col: Color = TEAM_COLORS[team_idx]
	var team_short: String = TEAM_SHORT_NAMES[team_idx]
	var practice_lv: int = int(data.get("practice_level", 0))
	var custom_badge: String = str(data.get("badge", ""))
	var custom_state: String = str(data.get("state_text", ""))

	_apply_panel_style(true, team_col)
	if _team_bar_img != null:
		_team_bar_img.fallback_fill = Color(0.0, 0.0, 0.0, 0.0)
		_team_bar_img.fallback_border = Color(0.0, 0.0, 0.0, 0.0)
		if _last_img_lib != null:
			var team_cands: Array[String] = []
			if slot_skin_mode == "hc" and team_idx == 6:
				team_cands.append("Prepare_HC/Pre_SelTeam-Basic06")
			elif slot_skin_mode == "hc" and team_idx == 7:
				team_cands.append("Prepare_HC/Pre_SelTeam-Basic07")
			team_cands.append("Prepare/PRE_SelTeam-Basic%02d" % team_idx)
			_team_bar_img.bind_sprite(_last_img_lib, team_cands, Vector2(4.0, 4.0), false, Vector2(94.0, 18.0), false, false)

	if not custom_badge.is_empty():
		_badge_lbl.text = custom_badge
		_badge_lbl.set_text_color(Color(1.0, 0.94, 0.42) if is_master else team_col.lightened(0.45))
	elif is_master:
		_badge_lbl.text = "★ CHỦ (%s)" % team_short
		_badge_lbl.set_text_color(Color(1.0, 0.94, 0.34))
	elif is_p2:
		_badge_lbl.text = "P2 (%s)" % team_short
		_badge_lbl.set_text_color(Color(0.62, 0.90, 1.0))
	elif is_bot:
		_badge_lbl.text = "BOT (%s)" % team_short
		_badge_lbl.set_text_color(team_col.lightened(0.55))
	else:
		_badge_lbl.text = "ĐỘI %s" % team_short
		_badge_lbl.set_text_color(team_col.lightened(0.45))

	_name_lbl.text = nick
	if not custom_state.is_empty():
		_state_lbl.text = custom_state
		_state_lbl.set_text_color(Color(0.55, 1.0, 0.62))
	elif practice_lv > 0:
		_state_lbl.text = "Cấp tập Lv.%d" % practice_lv
		_state_lbl.set_text_color(Color(1.0, 0.92, 0.46))
	else:
		_state_lbl.text = "★ SẴN SÀNG" if (is_ready or is_master) else "ĐANG CHỜ..."
		_state_lbl.set_text_color(Color(0.55, 1.0, 0.56) if (is_ready or is_master) else Color(1.0, 0.88, 0.42))

	_avatar.visible = true
	var slot_ld_v: Variant = data.get("loadout", {})
	var slot_ld: Dictionary = slot_ld_v as Dictionary if slot_ld_v is Dictionary else {}
	_avatar.bind_context(_last_img_lib, null, cid, slot_ld)

	if _toggle_btn != null:
		var can_close: bool = not is_master and not is_p2 and bool(data.get("can_toggle", true))
		_toggle_btn.visible = can_close
		if can_close:
			CAUISkinRegistry.bind_button(_toggle_btn, _last_img_lib, _slot_btn_skin_key(false), "×", Vector2(20.0, 18.0), "red", true)

	if _heart_btn != null:
		var show_heart: bool = (not is_master and slot_skin_mode == "normal")
		_heart_btn.visible = show_heart
		if show_heart and _last_img_lib != null:
			CAUISkinRegistry.bind_button(_heart_btn, _last_img_lib, "prepare_heart", "♥", Vector2(18.0, 18.0), "red", true)

	var show_prac_lv: bool = (slot_skin_mode == "practice" and is_bot)
	if _btn_lv_up != null:
		_btn_lv_up.visible = show_prac_lv
		if show_prac_lv and _last_img_lib != null:
			CAUISkinRegistry.bind_button(_btn_lv_up, _last_img_lib, "prepare_practice_level_up", "▲", Vector2(20.0, 20.0), "gold", true)
	if _btn_lv_down != null:
		_btn_lv_down.visible = show_prac_lv
		if show_prac_lv and _last_img_lib != null:
			CAUISkinRegistry.bind_button(_btn_lv_down, _last_img_lib, "prepare_practice_level_down", "▼", Vector2(20.0, 20.0), "blue", true)


func set_empty(closed: bool = false, locked: bool = false) -> void:
	_occupied = false
	_closed = closed
	_locked = locked
	_apply_panel_style(false, Color(0.55, 0.65, 0.75))
	if _team_bar_img != null:
		_team_bar_img.bind_image(null)
	if locked:
		_badge_lbl.text = "KHÓA"
		_badge_lbl.set_text_color(Color(0.68, 0.74, 0.82))
		_name_lbl.text = "—"
		_state_lbl.text = ""
	else:
		_badge_lbl.text = "ĐÃ ĐÓNG" if closed else "Ô TRỐNG #%d" % (slot_index + 1)
		_badge_lbl.set_text_color(Color(0.95, 0.56, 0.56) if closed else Color(0.84, 0.94, 1.0))
		_name_lbl.text = "Mở ô" if closed else "+ Thêm Bot"
		_state_lbl.text = ""
	_avatar.visible = false
	if _heart_btn != null:
		_heart_btn.visible = false
	if _btn_lv_up != null:
		_btn_lv_up.visible = false
	if _btn_lv_down != null:
		_btn_lv_down.visible = false
	if _toggle_btn != null:
		_toggle_btn.visible = (slot_index > 0 and not locked)
		if _toggle_btn.visible:
			CAUISkinRegistry.bind_button(_toggle_btn, _last_img_lib, _slot_btn_skin_key(closed), "+" if closed else "×", Vector2(20.0, 18.0), "blue", true)


func _gui_input(event: InputEvent) -> void:
	if _locked:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			if AppContext.active_instance != null:
				AppContext.active_instance.emit_ui_sound("Bt_c_Pop")
			slot_clicked.emit(slot_index)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed and _occupied:
			if AppContext.active_instance != null:
				AppContext.active_instance.emit_ui_sound("Bt_c_Click")
			team_cycle_requested.emit(slot_index)
			accept_event()
