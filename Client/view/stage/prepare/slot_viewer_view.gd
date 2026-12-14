# @orig_class: CGameSlot, CGameSessionSlot, CIDSlot, CSlotList, CSlotListMain, CSlotViewer, CSlotWndViewer, CSlotDecoWnd, CGOSlotDecorator, CGameSlotAutoEmotion, CGameSlotFanfare, CShopSlotWnd, CMarketSlotWnd, CMagicBookMarketSlotWnd, CSlotViewerStrategy
# @port_phase: P3_3_LOBBY_PREPARE
class_name CASlotViewerView
extends PanelContainer

# Authentic Crazy Arcade Prepare Room player slot widget mirroring CSlotViewer + CGameSlot.
# C++ CPrepareStage slot geometry: 102x140 px. Built entirely with shared CACtrl* & CAAvatarRenderer.

signal slot_clicked(slot_index: int)
signal slot_toggle_requested(slot_index: int)
signal team_cycle_requested(slot_index: int)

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

var slot_index: int = 0
var _avatar: CAAvatarRenderer = null
var _team_bar_img: CACtrlImage = null
var _badge_lbl: CACtrlLabel = null
var _name_lbl: CACtrlLabel = null
var _state_lbl: CACtrlLabel = null
var _toggle_btn: CACtrlButton = null
var _occupied: bool = false
var _closed: bool = false
var _transparent_bg: bool = false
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
	_team_bar_img.fallback_fill = Color(0.16, 0.46, 0.84, 0.22)
	_team_bar_img.fallback_border = Color(0.32, 0.62, 0.92, 0.45)
	root_box.add_child(_team_bar_img)

	_badge_lbl = CACtrlLabel.new(3320 + slot_index, "TRỐNG", Vector2(4.0, 4.0))
	_badge_lbl.set_orig_rect(4.0, 4.0, 94.0, 18.0)
	_badge_lbl.apply_outline_style(10, Color(1.0, 0.94, 0.56), Color(0.05, 0.14, 0.34), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	root_box.add_child(_badge_lbl)

	_avatar = CAAvatarRenderer.new(CAAvatarRenderer.EContextMode.MODE_MY_INFO, Vector2(76.0, 82.0))
	_avatar.position = Vector2(13.0, 24.0)
	_avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_box.add_child(_avatar)

	_name_lbl = CACtrlLabel.new(3330 + slot_index, "Mở ô", Vector2(4.0, 106.0))
	_name_lbl.set_orig_rect(4.0, 106.0, 94.0, 16.0)
	_name_lbl.apply_outline_style(10, Color.WHITE, Color(0.04, 0.12, 0.28), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	root_box.add_child(_name_lbl)

	_state_lbl = CACtrlLabel.new(3340 + slot_index, "", Vector2(4.0, 122.0))
	_state_lbl.set_orig_rect(4.0, 122.0, 94.0, 14.0)
	_state_lbl.apply_outline_style(9, Color(0.55, 0.98, 0.62), Color(0.04, 0.16, 0.10), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	root_box.add_child(_state_lbl)

	_toggle_btn = CACtrlButton.new(3350 + slot_index, Vector2(76.0, 4.0))
	_toggle_btn.bind_sprite(null, [], Vector2(76.0, 4.0), "×", Vector2(20.0, 18.0), "card", true)
	_toggle_btn.visible = false
	_toggle_btn.pressed.connect(func() -> void:
		slot_toggle_requested.emit(slot_index)
	)
	root_box.add_child(_toggle_btn)

	set_empty()


func set_transparent_over_sprite(flag: bool) -> void:
	_transparent_bg = flag
	_apply_panel_style(_occupied, Color(0.55, 0.65, 0.75))


func _apply_panel_style(occ: bool, accent: Color) -> void:
	if _transparent_bg:
		var empty_sb := StyleBoxEmpty.new()
		add_theme_stylebox_override("panel", empty_sb)
		return
	var bg_c: Color = Color(accent.r, accent.g, accent.b, 0.18) if occ else Color(0.84, 0.89, 0.94, 0.72)
	var brd_c: Color = accent if occ else Color(0.55, 0.65, 0.75)
	add_theme_stylebox_override("panel", CAOrigUI.make_box(bg_c, brd_c, 8, 2, 0, 0, 1))


func apply_slot_data(data: Dictionary, img_lib: CAImageLib = null) -> void:
	if img_lib != null:
		_last_img_lib = img_lib
	_occupied = bool(data.get("occupied", true))
	_closed = bool(data.get("closed", false))
	if not _occupied:
		set_empty(_closed)
		return
	var nick: String = str(data.get("name", "Player %d" % (slot_index + 1)))
	var is_master: bool = bool(data.get("master", false))
	var is_ready: bool = bool(data.get("ready", false))
	var is_bot: bool = bool(data.get("bot", false))
	var cid: int = int(data.get("char_id", 0))
	var team_id: int = clampi(int(data.get("team", slot_index % 2)), 0, 7)
	var team_col: Color = TEAM_COLORS[team_id]

	_apply_panel_style(true, team_col)
	if _team_bar_img != null:
		_team_bar_img.fallback_fill = Color(team_col.r, team_col.g, team_col.b, 0.82)
		_team_bar_img.fallback_border = Color(1.0, 1.0, 1.0, 0.75)
		if _last_img_lib != null:
			_team_bar_img.bind_sprite(_last_img_lib, ["Prepare/PRE_SelTeam-Basic%02d" % team_id], Vector2(4.0, 4.0), false, Vector2(94.0, 18.0), false, false)

	if is_master:
		_badge_lbl.text = "★ CHỦ PHÒNG"
		_badge_lbl.set_text_color(Color(1.0, 0.94, 0.34))
	elif is_bot:
		_badge_lbl.text = "[AI BOT]"
		_badge_lbl.set_text_color(Color(0.95, 0.98, 1.0))
	else:
		_badge_lbl.text = "NGƯỜI CHƠI"
		_badge_lbl.set_text_color(Color(0.95, 0.98, 1.0))

	_name_lbl.text = nick
	_state_lbl.text = "★ SẴN SÀNG" if (is_ready or is_master) else "ĐANG CHỜ..."
	_state_lbl.set_text_color(Color(0.55, 1.0, 0.56) if (is_ready or is_master) else Color(1.0, 0.88, 0.42))

	_avatar.visible = true
	var slot_ld_v: Variant = data.get("loadout", {})
	var slot_ld: Dictionary = slot_ld_v as Dictionary if slot_ld_v is Dictionary else {}
	_avatar.bind_context(_last_img_lib, null, cid, slot_ld)

	if _toggle_btn != null:
		_toggle_btn.visible = not is_master
		if _last_img_lib != null:
			_toggle_btn.bind_sprite(_last_img_lib, CAUISkinRegistry.get_button_candidates("prepare_slot_close"), Vector2(76.0, 4.0), "×", Vector2(20.0, 18.0), "red", true)


func set_empty(closed: bool = false) -> void:
	_occupied = false
	_closed = closed
	_apply_panel_style(false, Color(0.55, 0.65, 0.75))
	if _team_bar_img != null:
		_team_bar_img.bind_image(null)
		_team_bar_img.fallback_fill = Color(0.18, 0.28, 0.42, 0.35) if closed else Color(0.18, 0.46, 0.82, 0.25)
		_team_bar_img.fallback_border = Color(0.5, 0.6, 0.75, 0.5)
	_badge_lbl.text = "ĐÃ ĐÓNG" if closed else "Ô TRỐNG"
	_badge_lbl.set_text_color(Color(0.92, 0.52, 0.52) if closed else Color(0.84, 0.94, 1.0))
	_name_lbl.text = "—" if closed else "Nhấn thêm"
	_state_lbl.text = ""
	_avatar.visible = false
	if _toggle_btn != null:
		_toggle_btn.visible = (slot_index > 0)
		var sk: String = "prepare_slot_open" if closed else "prepare_slot_close"
		if _last_img_lib != null:
			_toggle_btn.bind_sprite(_last_img_lib, CAUISkinRegistry.get_button_candidates(sk), Vector2(76.0, 4.0), "+" if closed else "×", Vector2(20.0, 18.0), "blue", true)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			slot_clicked.emit(slot_index)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed and _occupied:
			team_cycle_requested.emit(slot_index)
			accept_event()
