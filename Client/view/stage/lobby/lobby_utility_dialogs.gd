# @orig_class: CChatIgnoreDlg, CSelectUserDlg, CCreateHiddenCatchDlg, CPracticeDlg, CPresentExpDlg
# @port_phase: P3_3_LOBBY_UTILITY_DIALOGS
class_name LobbyUtilityDialogs
extends Control

# Original C Lobby Utility Dialogs (Part 1) using Lobby/* & Etc/* assets with zero hand-drawn fallbacks:
#   - CChatIgnoreDlg       (Lobby/Dlg_LB-Ignore)
#   - CSelectUserDlg       (Lobby/Dlg_LB-SelectUser / Etc/Dlg_SelectUser)
#   - CCreateHiddenCatchDlg(Lobby/HC_MakeRoom)
#   - CPracticeDlg         (Lobby/Dlg_LB-Practice)
#   - CPresentExpDlg       (Lobby/LB_DlgPresent_Exp / Lobby/Dlg_LB-Present)

signal ignored_users_changed(users: Array[String])
signal user_action_chosen(slot_idx: int, action_label: String, target_name: String)
signal hidden_catch_confirmed(config: Dictionary)
signal practice_confirmed(config: Dictionary)
signal present_reward_claimed(amount: int, reward_label: String)
signal dialog_closed

var ctx: AppContext = null
var img_lib: CAImageLib = null

# Sims
var chat_ignore_sim: ChatIgnoreDlg = ChatIgnoreDlg.new()
var hidden_catch_sim: CreateHiddenCatchDlg = CreateHiddenCatchDlg.new(false)
var practice_sim: PracticeDlg = PracticeDlg.new()

# ------------------------------------------------------------------------------
# 1. CChatIgnoreDlg (sub_61614D / sub_6164EF / sub_615FB3)
# ------------------------------------------------------------------------------
var _ignore_panel: CAUIPanel = null
var _ignore_overlay: _IgnoreOverlay = null
var _ignore_slot_btns: Array[CACtrlButton] = []
var _ignore_edit: CACtrlEdit = null
var _ignore_ok_btn: CACtrlButton = null
var _ignore_close_btn: CACtrlButton = null

# ------------------------------------------------------------------------------
# 2. CSelectUserDlg (sub_606320 / sub_606421 / sub_6065A1)
# ------------------------------------------------------------------------------
var _select_panel: CAUIPanel = null
var _select_overlay: _SelectUserOverlay = null
var _select_enter_btns: Array[CACtrlButton] = []
var _select_cancel_btn: CACtrlButton = null
var _select_mode: int = 2
var _select_target_name: String = ""
var _select_entries: Array[String] = ["Thì thầm (/w)", "Chặn chat"]

# ------------------------------------------------------------------------------
# 3. CCreateHiddenCatchDlg (sub_424E6E / sub_425E2D)
# ------------------------------------------------------------------------------
var _hc_panel: CAUIPanel = null
var _hc_overlay: _HiddenCatchOverlay = null
var _hc_mode_multi_btn: CACtrlButton = null
var _hc_mode_single_btn: CACtrlButton = null
var _hc_title_edit: CACtrlEdit = null
var _hc_pwd_edit: CACtrlEdit = null
var _hc_priv_tog: CACtrlToggle = null
var _hc_rule_togs: Array[CACtrlToggle] = []
var _hc_diff_togs: Array[CACtrlToggle] = []
var _hc_ok_btn: CACtrlButton = null
var _hc_cancel_btn: CACtrlButton = null
var _hc_pwd_bg_res: CAImageResource = null
var _hc_single_mode: bool = false
var _hc_rule_mode: int = 0
var _hc_diff_idx: int = 0

# ------------------------------------------------------------------------------
# 4. CPracticeDlg (sub_61D36E / sub_61D450 / sub_61D755)
# ------------------------------------------------------------------------------
var _practice_panel: CAUIPanel = null
var _practice_overlay: _PracticeOverlay = null
var _practice_msg_view: CACtrlMsgView = null
var _practice_scroll: CACtrlScrollBar = null
var _practice_dont_show_tog: CACtrlToggle = null
var _practice_start_btn: CACtrlButton = null
var _practice_close_btn: CACtrlButton = null
var _practice_dont_show_again: bool = false

# ------------------------------------------------------------------------------
# 5. CPresentExpDlg (sub_4EC4CD / sub_4EC600 / sub_4EC837)
# ------------------------------------------------------------------------------
var _present_panel: CAUIPanel = null
var _present_overlay: _PresentExpOverlay = null
var _present_reward_btn: CACtrlButton = null
var _present_close_btn: CACtrlButton = null
var _present_points: int = 120
var _present_claimed_count: int = 2
var _present_spr_capoint: CAImageResource = null
var _present_spr_exp: CAImageResource = null
var _present_spr_expx2: CAImageResource = null
var _present_spr_expx3: CAImageResource = null
var _present_spr_expx50: CAImageResource = null
var _present_spr_imperial: CAImageResource = null

const PRESENT_STAMP_POS: Array[Vector2] = [
	Vector2(70.0, 300.0), Vector2(109.0, 300.0), Vector2(148.0, 300.0),
	Vector2(187.0, 300.0), Vector2(226.0, 300.0), Vector2(264.0, 302.0),
	Vector2(70.0, 335.0), Vector2(109.0, 335.0), Vector2(148.0, 335.0),
	Vector2(187.0, 335.0), Vector2(226.0, 335.0), Vector2(265.0, 337.0),
]
const PRESENT_SLOT_KINDS: Array[int] = [0, 0, 0, 1, 0, 3, 0, 0, 0, 0, 2, 4]


func _init() -> void:
	position = Vector2.ZERO
	size = Vector2(800.0, 600.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	z_index = 62

	_build_ignore_dlg()
	_build_select_user_dlg()
	_build_hidden_catch_dlg()
	_build_practice_dlg()
	_build_present_exp_dlg()


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	refresh_assets()


func refresh_assets() -> void:
	if img_lib == null:
		return

	# 1. CChatIgnoreDlg
	if _ignore_panel != null:
		var has_ig: bool = _ignore_panel.apply_dialog_bg_skin(img_lib, "lobby_ignore")
		_fit_panel(_ignore_panel, Vector2(270.0, 410.0), has_ig)
		if _ignore_edit != null:
			_ignore_edit.apply_orig_style(has_ig, 10)
		CAUISkinRegistry.bind_button(_ignore_ok_btn, img_lib, "ignore_ok", "Chặn", Vector2(76.0, 24.0), "gold", true)
		CAUISkinRegistry.bind_button(_ignore_close_btn, img_lib, "common_close", "Đóng", Vector2(104.0, 26.0), "blue", true)
		if _ignore_overlay != null:
			_ignore_overlay.size = _ignore_panel.size
			_ignore_overlay.queue_redraw()

	# 2. CSelectUserDlg
	if _select_panel != null:
		var has_su: bool = _select_panel.apply_dialog_bg_skin(img_lib, "lobby_select_user")
		_fit_panel(_select_panel, Vector2(330.0, 224.0), has_su)
		for sb: CACtrlButton in _select_enter_btns:
			CAUISkinRegistry.bind_button(sb, img_lib, "select_user_enter", "Chọn", Vector2(58.0, 22.0), "gold", true)
		CAUISkinRegistry.bind_button(_select_cancel_btn, img_lib, "common_cancel", "Hủy", Vector2(82.0, 26.0), "blue", true)
		if _select_overlay != null:
			_select_overlay.size = _select_panel.size
			_select_overlay.queue_redraw()

	# 3. CCreateHiddenCatchDlg
	if _hc_panel != null:
		var has_hc: bool = _hc_panel.apply_dialog_bg_skin(img_lib, "lobby_create_hc")
		_fit_panel(_hc_panel, Vector2(448.0, 446.0), has_hc)
		_hc_pwd_bg_res = img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds("create_password"))
		CAUISkinRegistry.bind_button(_hc_mode_multi_btn, img_lib, "hc_mode_multi", "Nhiều người (4P)", Vector2(158.0, 44.0), "blue", true)
		CAUISkinRegistry.bind_button(_hc_mode_single_btn, img_lib, "hc_mode_single", "Chơi đơn (1P)", Vector2(158.0, 44.0), "blue", true)
		if _hc_title_edit != null:
			_hc_title_edit.apply_orig_style(has_hc, 10)
		if _hc_pwd_edit != null:
			_hc_pwd_edit.apply_orig_style(has_hc, 10)
		if _hc_priv_tog != null:
			_hc_priv_tog.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("create_checkbox"))
		for rt: CACtrlToggle in _hc_rule_togs:
			rt.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("create_checkbox"))
		for dt: CACtrlToggle in _hc_diff_togs:
			dt.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("create_checkbox"))
		CAUISkinRegistry.bind_button(_hc_ok_btn, img_lib, "common_ok", "ĐỒNG Ý", Vector2(96.0, 28.0), "gold", true)
		CAUISkinRegistry.bind_button(_hc_cancel_btn, img_lib, "common_cancel", "HỦY BỎ", Vector2(96.0, 28.0), "red", true)
		if _hc_overlay != null:
			_hc_overlay.size = _hc_panel.size
			_hc_overlay.queue_redraw()

	# 4. CPracticeDlg
	if _practice_panel != null:
		var has_pr: bool = _practice_panel.apply_dialog_bg_skin(img_lib, "lobby_practice")
		_fit_panel(_practice_panel, Vector2(320.0, 305.0), has_pr)
		if _practice_scroll != null:
			_practice_scroll.bind_sprites(img_lib)
		if _practice_dont_show_tog != null:
			_practice_dont_show_tog.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("create_checkbox"))
		CAUISkinRegistry.bind_button(_practice_start_btn, img_lib, "practice_advice", "TẬP LUYỆN", Vector2(102.0, 28.0), "gold", true)
		CAUISkinRegistry.bind_button(_practice_close_btn, img_lib, "common_close", "Đóng", Vector2(82.0, 26.0), "blue", true)
		if _practice_overlay != null:
			_practice_overlay.size = _practice_panel.size
			_practice_overlay.queue_redraw()

	# 5. CPresentExpDlg
	if _present_panel != null:
		var has_pe: bool = _present_panel.apply_dialog_bg_skin(img_lib, "lobby_present_exp")
		_fit_panel(_present_panel, Vector2(430.0, 385.0), has_pe)
		_present_spr_capoint = img_lib.load_sprite_candidates(["Lobby/CAPoint"])
		_present_spr_exp = img_lib.load_sprite_candidates(["Lobby/EXP"])
		_present_spr_expx2 = img_lib.load_sprite_candidates(["Lobby/EXPx2"])
		_present_spr_expx3 = img_lib.load_sprite_candidates(["Lobby/EXPx3"])
		_present_spr_expx50 = img_lib.load_sprite_candidates(["Lobby/EXPx50"])
		_present_spr_imperial = img_lib.load_sprite_candidates(["Lobby/ImperialT"])
		CAUISkinRegistry.bind_button(_present_reward_btn, img_lib, "present_reward", "NHẬN THƯỞNG", Vector2(118.0, 28.0), "gold", true)
		CAUISkinRegistry.bind_button(_present_close_btn, img_lib, "present_close", "Đóng", Vector2(78.0, 28.0), "blue", true)
		if _present_overlay != null:
			_present_overlay.size = _present_panel.size
			_present_overlay.queue_redraw()


func _fit_panel(panel: CAUIPanel, default_sz: Vector2, has_bg: bool) -> void:
	var sz: Vector2 = default_sz
	if has_bg and panel.bg_image != null:
		var bsz: Vector2 = panel.bg_image.get_frame_size(0)
		if bsz.x > 0.0 and bsz.y > 0.0:
			sz = bsz
	panel.size = sz
	panel.position = Vector2(roundf((800.0 - sz.x) * 0.5), roundf((600.0 - sz.y) * 0.5))


func is_any_open() -> bool:
	return visible and (
		(_ignore_panel != null and _ignore_panel.visible)
		or (_select_panel != null and _select_panel.visible)
		or (_hc_panel != null and _hc_panel.visible)
		or (_practice_panel != null and _practice_panel.visible)
		or (_present_panel != null and _present_panel.visible)
	)


func close_all() -> void:
	for p: Control in [_ignore_panel, _select_panel, _hc_panel, _practice_panel, _present_panel]:
		if p != null:
			p.visible = false
	visible = false
	dialog_closed.emit()


func _show_only(panel: Control) -> void:
	for p: Control in [_ignore_panel, _select_panel, _hc_panel, _practice_panel, _present_panel]:
		if p != null:
			p.visible = (p == panel)
	visible = (panel != null)


func _emit_ui_sound(wave_name: String) -> void:
	if wave_name.is_empty():
		return
	if ctx != null:
		ctx.emit_ui_sound(wave_name)
	elif AppContext.active_instance != null:
		AppContext.active_instance.emit_ui_sound(wave_name)


# ==============================================================================
# PUBLIC OPEN APIs
# ==============================================================================
func open_chat_ignore(initial_name: String = "") -> void:
	if _ignore_edit != null:
		_ignore_edit.text = initial_name
	_refresh_ignore_slots()
	_show_only(_ignore_panel)
	if _ignore_overlay != null:
		_ignore_overlay.queue_redraw()


func open_select_user(target_name: String, mode: int = 2) -> void:
	_select_mode = clampi(mode, 0, 2)
	_select_target_name = target_name.strip_edges()
	if _select_mode == 2:
		_select_entries = ["Thì thầm: %s" % _select_target_name, "Chặn chat: %s" % _select_target_name]
	else:
		_select_entries = [_select_target_name, "Tài khoản phụ"]
	_show_only(_select_panel)
	if _select_overlay != null:
		_select_overlay.queue_redraw()


func open_create_hidden_catch(single: bool = false) -> void:
	_hc_single_mode = single
	_select_hc_mode(single)
	if _hc_title_edit != null and ctx != null:
		_hc_title_edit.text = "Tìm Điểm Khác - %s" % ctx.player_name
	if _hc_pwd_edit != null:
		_hc_pwd_edit.text = ""
		_hc_pwd_edit.editable = (_hc_priv_tog != null and _hc_priv_tog.checked)
	_show_only(_hc_panel)
	if _hc_overlay != null:
		_hc_overlay.queue_redraw()


func should_skip_practice_prompt() -> bool:
	return _practice_dont_show_again


func open_practice_dialog() -> void:
	if _practice_msg_view != null:
		_practice_msg_view.clear_messages()
		_practice_msg_view.append_message("Hướng dẫn", "Di chuyển bằng phím mũi tên, nhấn Space để đặt bóng nước.", CACtrlMsgView.EMsgKind.MSG_SYSTEM)
		_practice_msg_view.append_message("Mục tiêu", "Phá gạch thu thập vật phẩm tăng lực (Bóng, Nước, Giày) và hạ Bot tập.", CACtrlMsgView.EMsgKind.MSG_NORMAL)
		_practice_msg_view.append_message("Mẹo", "Dùng Kim hoặc Khiên đúng lúc khi bị nhốt trong bóng nước!", CACtrlMsgView.EMsgKind.MSG_TEAM)
	_show_only(_practice_panel)
	if _practice_overlay != null:
		_practice_overlay.queue_redraw()


func open_present_exp() -> void:
	_sync_present_state()
	_show_only(_present_panel)
	_emit_ui_sound("Bt_c_Pop")
	if _present_overlay != null:
		_present_overlay.queue_redraw()


func is_user_ignored(user_name: String) -> bool:
	return chat_ignore_sim.is_ignored(user_name)


# ==============================================================================
# 1. BUILD CChatIgnoreDlg
# ==============================================================================
func _build_ignore_dlg() -> void:
	_ignore_panel = CAUIPanel.new(2800, Vector2(265.0, 95.0), Vector2(270.0, 410.0))
	_ignore_panel.draw_fallback_frame = false
	_ignore_panel.visible = false
	add_child(_ignore_panel)

	_ignore_overlay = _IgnoreOverlay.new(self)
	_ignore_panel.add_child(_ignore_overlay)

	_ignore_slot_btns.clear()
	for i: int in range(10):
		var sx: float = 35.0 + (108.0 if (i % 2 == 1) else 0.0)
		var sy: float = 94.0 + 27.0 * float(i / 2)
		var sbtn := CACtrlButton.new(2810 + i, Vector2(sx, sy))
		sbtn.no_fallback_draw = true
		sbtn.click_sound_wave = "Bt_c_Pop"
		sbtn.tooltip_text = "Nhấn để bỏ chặn người chơi này"
		sbtn.bind_sprite(null, [], Vector2(sx, sy), "", Vector2(90.0, 24.0), "blue", true)
		sbtn.add_theme_font_size_override("font_size", 10)
		var slot_cap: int = i
		sbtn.pressed.connect(func() -> void: _on_ignore_slot_clicked(slot_cap))
		_ignore_panel.add_child(sbtn)
		_ignore_slot_btns.append(sbtn)

	_ignore_edit = CACtrlEdit.new(2801, 12, false)
	_ignore_edit.no_fallback_draw = true
	_ignore_edit.set_orig_rect(37.0, 237.0, 110.0, 20.0)
	_ignore_edit.placeholder_text = "Tên cần chặn..."
	_ignore_edit.apply_orig_style(false, 10)
	_ignore_edit.text_submitted.connect(func(_t: String) -> void: _on_add_ignore_pressed())
	_ignore_panel.add_child(_ignore_edit)

	_ignore_ok_btn = CACtrlButton.new(11, Vector2(159.0, 233.0))
	_ignore_ok_btn.no_fallback_draw = true
	_ignore_ok_btn.click_sound_wave = ""
	_ignore_ok_btn.bind_sprite(null, [], Vector2(159.0, 233.0), "Chặn", Vector2(76.0, 24.0), "gold", true)
	_ignore_ok_btn.pressed.connect(_on_add_ignore_pressed)
	_ignore_panel.add_child(_ignore_ok_btn)

	_ignore_close_btn = CACtrlButton.new(2, Vector2(83.0, 355.0))
	_ignore_close_btn.no_fallback_draw = true
	_ignore_close_btn.click_sound_wave = "Bt_c_Cancle"
	_ignore_close_btn.bind_sprite(null, [], Vector2(83.0, 355.0), "Đóng", Vector2(104.0, 26.0), "blue", true)
	_ignore_close_btn.pressed.connect(close_all)
	_ignore_panel.add_child(_ignore_close_btn)


func _refresh_ignore_slots() -> void:
	for i: int in range(_ignore_slot_btns.size()):
		var b: CACtrlButton = _ignore_slot_btns[i]
		if i < chat_ignore_sim.ignored_users.size():
			var uname: String = chat_ignore_sim.ignored_users[i]
			b.text = uname
			b.enable_btn(true)
			b.visible = true
		else:
			b.text = ""
			b.enable_btn(false)
			b.visible = false
	if _ignore_overlay != null:
		_ignore_overlay.queue_redraw()


func _on_add_ignore_pressed() -> void:
	if _ignore_edit == null:
		return
	var target: String = _ignore_edit.text.strip_edges()
	if target.is_empty():
		_emit_ui_sound("Bt_c_Cancle")
		return
	if chat_ignore_sim.ignored_users.size() >= 10:
		chat_ignore_sim.ignored_users.remove_at(0)
	if chat_ignore_sim.add_ignore(target):
		_ignore_edit.text = ""
		_emit_ui_sound("Bt_c_Success")
		_refresh_ignore_slots()
		ignored_users_changed.emit(chat_ignore_sim.ignored_users.duplicate())
	else:
		_emit_ui_sound("Bt_c_Cancle")


func _on_ignore_slot_clicked(idx: int) -> void:
	if idx < 0 or idx >= chat_ignore_sim.ignored_users.size():
		return
	var uname: String = chat_ignore_sim.ignored_users[idx]
	if chat_ignore_sim.remove_ignore(uname):
		_refresh_ignore_slots()
		ignored_users_changed.emit(chat_ignore_sim.ignored_users.duplicate())


# ==============================================================================
# 2. BUILD CSelectUserDlg
# ==============================================================================
func _build_select_user_dlg() -> void:
	_select_panel = CAUIPanel.new(2830, Vector2(235.0, 188.0), Vector2(330.0, 224.0))
	_select_panel.draw_fallback_frame = false
	_select_panel.visible = false
	add_child(_select_panel)

	_select_overlay = _SelectUserOverlay.new(self)
	_select_panel.add_child(_select_overlay)

	_select_enter_btns.clear()
	var ys: Array[float] = [104.0, 131.0]
	for si: int in range(2):
		var b := CACtrlButton.new(8000 + si, Vector2(246.0, ys[si]))
		b.no_fallback_draw = true
		b.click_sound_wave = "Bt_c_Pop"
		b.bind_sprite(null, [], Vector2(246.0, ys[si]), "Chọn", Vector2(58.0, 22.0), "gold", true)
		var cap_idx: int = si
		b.pressed.connect(func() -> void:
			var act: String = _select_entries[cap_idx] if cap_idx < _select_entries.size() else ""
			var tname: String = _select_target_name
			close_all()
			user_action_chosen.emit(cap_idx, act, tname)
		)
		_select_panel.add_child(b)
		_select_enter_btns.append(b)

	_select_cancel_btn = CACtrlButton.new(2, Vector2(124.0, 176.0))
	_select_cancel_btn.no_fallback_draw = true
	_select_cancel_btn.click_sound_wave = "Bt_c_Cancle"
	_select_cancel_btn.bind_sprite(null, [], Vector2(124.0, 176.0), "Hủy", Vector2(82.0, 26.0), "blue", true)
	_select_cancel_btn.pressed.connect(close_all)
	_select_panel.add_child(_select_cancel_btn)


# ==============================================================================
# 3. BUILD CCreateHiddenCatchDlg
# ==============================================================================
func _build_hidden_catch_dlg() -> void:
	_hc_panel = CAUIPanel.new(2850, Vector2(176.0, 77.0), Vector2(448.0, 446.0))
	_hc_panel.draw_fallback_frame = false
	_hc_panel.visible = false
	add_child(_hc_panel)

	_hc_overlay = _HiddenCatchOverlay.new(self)
	_hc_panel.add_child(_hc_overlay)

	_hc_mode_multi_btn = CACtrlButton.new(5004, Vector2(35.0, 65.0))
	_hc_mode_multi_btn.no_fallback_draw = true
	_hc_mode_multi_btn.click_sound_wave = "Bt_c_Pop"
	_hc_mode_multi_btn.bind_sprite(null, [], Vector2(35.0, 65.0), "Nhiều người (4P)", Vector2(158.0, 44.0), "blue", true)
	_hc_mode_multi_btn.pressed.connect(func() -> void: _select_hc_mode(false))
	_hc_panel.add_child(_hc_mode_multi_btn)

	_hc_mode_single_btn = CACtrlButton.new(5005, Vector2(204.0, 65.0))
	_hc_mode_single_btn.no_fallback_draw = true
	_hc_mode_single_btn.click_sound_wave = "Bt_c_Pop"
	_hc_mode_single_btn.bind_sprite(null, [], Vector2(204.0, 65.0), "Chơi đơn (1P)", Vector2(158.0, 44.0), "blue", true)
	_hc_mode_single_btn.pressed.connect(func() -> void: _select_hc_mode(true))
	_hc_panel.add_child(_hc_mode_single_btn)

	_hc_title_edit = CACtrlEdit.new(5000, 22, false)
	_hc_title_edit.no_fallback_draw = true
	_hc_title_edit.set_orig_rect(124.0, 276.0, 275.0, 19.0)
	_hc_title_edit.text = "Tìm Điểm Khác!"
	_hc_title_edit.apply_orig_style(false, 10)
	_hc_panel.add_child(_hc_title_edit)

	_hc_rule_togs.clear()
	var rule_specs: Array[Dictionary] = [
		{"id": 5100, "x": 120.0, "lbl": "Lịch sự"},
		{"id": 5101, "x": 200.0, "lbl": "Tự do"},
		{"id": 5102, "x": 284.0, "lbl": "Ngẫu nhiên"},
	]
	for ri: int in range(rule_specs.size()):
		var rs: Dictionary = rule_specs[ri]
		var rt := CACtrlToggle.new(int(rs["id"]), CACtrlToggle.EToggleMode.MODE_RADIO, str(rs["lbl"]), ri == 0)
		rt.no_fallback_draw = true
		rt.group_id = 5100
		rt.set_orig_pos(float(rs["x"]), 301.0)
		var r_cap: int = ri
		rt.toggled_state.connect(func(on: bool) -> void:
			if on:
				_hc_rule_mode = r_cap
		)
		_hc_panel.add_child(rt)
		_hc_rule_togs.append(rt)
	for rt: CACtrlToggle in _hc_rule_togs:
		rt.set_radio_peers(_hc_rule_togs)

	_hc_diff_togs.clear()
	var diff_specs: Array[Dictionary] = [
		{"id": 5200, "x": 120.0, "lbl": "Dễ"},
		{"id": 5201, "x": 200.0, "lbl": "Vừa"},
		{"id": 5202, "x": 284.0, "lbl": "Khó"},
	]
	for di: int in range(diff_specs.size()):
		var ds: Dictionary = diff_specs[di]
		var dt := CACtrlToggle.new(int(ds["id"]), CACtrlToggle.EToggleMode.MODE_RADIO, str(ds["lbl"]), di == 0)
		dt.no_fallback_draw = true
		dt.group_id = 5200
		dt.set_orig_pos(float(ds["x"]), 328.0)
		var d_cap: int = di
		dt.toggled_state.connect(func(on: bool) -> void:
			if on:
				_hc_diff_idx = d_cap
		)
		_hc_panel.add_child(dt)
		_hc_diff_togs.append(dt)
	for dt: CACtrlToggle in _hc_diff_togs:
		dt.set_radio_peers(_hc_diff_togs)

	_hc_pwd_edit = CACtrlEdit.new(5002, 8, true)
	_hc_pwd_edit.no_fallback_draw = true
	_hc_pwd_edit.set_orig_rect(124.0, 357.0, 150.0, 19.0)
	_hc_pwd_edit.placeholder_text = "Mật khẩu"
	_hc_pwd_edit.editable = false
	_hc_pwd_edit.apply_orig_style(false, 10)
	_hc_panel.add_child(_hc_pwd_edit)

	_hc_priv_tog = CACtrlToggle.new(5001, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "Khóa phòng", false)
	_hc_priv_tog.no_fallback_draw = true
	_hc_priv_tog.set_orig_pos(284.0, 355.0)
	_hc_priv_tog.toggled_state.connect(func(is_priv: bool) -> void:
		if _hc_pwd_edit != null:
			_hc_pwd_edit.editable = is_priv
			if not is_priv:
				_hc_pwd_edit.text = ""
		if _hc_overlay != null:
			_hc_overlay.queue_redraw()
	)
	_hc_panel.add_child(_hc_priv_tog)

	_hc_ok_btn = CACtrlButton.new(1, Vector2(97.0, 402.0))
	_hc_ok_btn.no_fallback_draw = true
	_hc_ok_btn.click_sound_wave = ""
	_hc_ok_btn.bind_sprite(null, [], Vector2(97.0, 402.0), "ĐỒNG Ý", Vector2(96.0, 28.0), "gold", true)
	_hc_ok_btn.pressed.connect(_on_hc_confirm_pressed)
	_hc_panel.add_child(_hc_ok_btn)

	_hc_cancel_btn = CACtrlButton.new(2, Vector2(213.0, 402.0))
	_hc_cancel_btn.no_fallback_draw = true
	_hc_cancel_btn.click_sound_wave = "Bt_c_Cancle"
	_hc_cancel_btn.bind_sprite(null, [], Vector2(213.0, 402.0), "HỦY BỎ", Vector2(96.0, 28.0), "red", true)
	_hc_cancel_btn.pressed.connect(close_all)
	_hc_panel.add_child(_hc_cancel_btn)


func _select_hc_mode(single: bool) -> void:
	_hc_single_mode = single
	hidden_catch_sim = CreateHiddenCatchDlg.new(single)
	if _hc_mode_multi_btn != null:
		_hc_mode_multi_btn.modulate = Color(0.76, 0.84, 0.94) if single else Color(1.0, 0.92, 0.35)
	if _hc_mode_single_btn != null:
		_hc_mode_single_btn.modulate = Color(1.0, 0.92, 0.35) if single else Color(0.76, 0.84, 0.94)
	if _hc_overlay != null:
		_hc_overlay.queue_redraw()


func _on_hc_confirm_pressed() -> void:
	var title: String = _hc_title_edit.text.strip_edges() if _hc_title_edit != null else "Tìm Điểm Khác!"
	if title.is_empty():
		title = "Tìm Điểm Khác!"
	var pwd: String = _hc_pwd_edit.text if (_hc_pwd_edit != null and _hc_priv_tog != null and _hc_priv_tog.checked) else ""
	hidden_catch_sim.room_title = title
	hidden_catch_sim.room_password = pwd
	hidden_catch_sim.confirm_create()
	var cfg := {
		"title": title,
		"single": _hc_single_mode,
		"difficulty": _hc_diff_idx,
		"rule": _hc_rule_mode,
		"password": pwd,
		"game_mode": hidden_catch_sim.game_mode,
	}
	_emit_ui_sound("Bt_c_Success")
	close_all()
	hidden_catch_confirmed.emit(cfg)


# ==============================================================================
# 4. BUILD CPracticeDlg
# ==============================================================================
func _build_practice_dlg() -> void:
	_practice_panel = CAUIPanel.new(2870, Vector2(240.0, 147.0), Vector2(320.0, 305.0))
	_practice_panel.draw_fallback_frame = false
	_practice_panel.visible = false
	add_child(_practice_panel)

	_practice_overlay = _PracticeOverlay.new(self)
	_practice_panel.add_child(_practice_overlay)

	_practice_msg_view = CACtrlMsgView.new(1234, Vector2(236.0, 108.0))
	_practice_msg_view.position = Vector2(34.0, 84.0)
	_practice_msg_view.set_no_fallback_draw(true, 10)
	_practice_panel.add_child(_practice_msg_view)

	_practice_scroll = CACtrlScrollBar.new(1236, CACtrlScrollBar.EOrientation.VERTICAL, Vector2(19.0, 106.0))
	_practice_scroll.position = Vector2(272.0, 75.0)
	_practice_scroll.set_no_fallback_draw(true)
	_practice_panel.add_child(_practice_scroll)

	var pvsb: VScrollBar = _practice_msg_view.get_v_scroll_bar()
	if pvsb != null:
		pvsb.value_changed.connect(func(v: float) -> void:
			_practice_scroll.configure_range(int(round(pvsb.min_value)), maxi(0, int(round(pvsb.max_value - pvsb.page))), maxi(1, int(round(pvsb.page))))
			_practice_scroll.set_scroll_pos(int(round(v)), false)
		)
		_practice_scroll.scroll_changed.connect(func(pos: int) -> void:
			pvsb.value = float(pos)
		)

	_practice_start_btn = CACtrlButton.new(1, Vector2(109.0, 198.0))
	_practice_start_btn.no_fallback_draw = true
	_practice_start_btn.click_sound_wave = "Bt_c_GameStart"
	_practice_start_btn.bind_sprite(null, [], Vector2(109.0, 198.0), "TẬP LUYỆN", Vector2(102.0, 28.0), "gold", true)
	_practice_start_btn.pressed.connect(func() -> void:
		practice_sim.configure_practice(ctx.selected_map_name if ctx != null else "Patrit01", 1, 1)
		var cfg: Dictionary = practice_sim.confirm_start()
		close_all()
		practice_confirmed.emit(cfg)
	)
	_practice_panel.add_child(_practice_start_btn)

	_practice_dont_show_tog = CACtrlToggle.new(1235, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "", false)
	_practice_dont_show_tog.no_fallback_draw = true
	_practice_dont_show_tog.set_orig_pos(172.0, 259.0)
	_practice_dont_show_tog.toggled_state.connect(func(on: bool) -> void:
		_practice_dont_show_again = on
	)
	_practice_panel.add_child(_practice_dont_show_tog)

	_practice_close_btn = CACtrlButton.new(2, Vector2(201.0, 252.0))
	_practice_close_btn.no_fallback_draw = true
	_practice_close_btn.click_sound_wave = "Bt_c_Cancle"
	_practice_close_btn.bind_sprite(null, [], Vector2(201.0, 252.0), "Đóng", Vector2(82.0, 26.0), "blue", true)
	_practice_close_btn.pressed.connect(close_all)
	_practice_panel.add_child(_practice_close_btn)


# ==============================================================================
# 5. BUILD CPresentExpDlg
# ==============================================================================
func _build_present_exp_dlg() -> void:
	_present_panel = CAUIPanel.new(2890, Vector2(185.0, 107.0), Vector2(430.0, 385.0))
	_present_panel.draw_fallback_frame = false
	_present_panel.visible = false
	add_child(_present_panel)

	_present_overlay = _PresentExpOverlay.new(self)
	_present_panel.add_child(_present_overlay)

	_present_reward_btn = CACtrlButton.new(8000, Vector2(101.0, 332.0))
	_present_reward_btn.no_fallback_draw = true
	_present_reward_btn.click_sound_wave = "Bt_c_Success"
	_present_reward_btn.bind_sprite(null, [], Vector2(101.0, 332.0), "NHẬN THƯỞNG", Vector2(118.0, 28.0), "gold", true)
	_present_reward_btn.pressed.connect(_on_present_claim_pressed)
	_present_panel.add_child(_present_reward_btn)

	_present_close_btn = CACtrlButton.new(8001, Vector2(327.0, 317.0))
	_present_close_btn.no_fallback_draw = true
	_present_close_btn.click_sound_wave = "Bt_c_Cancle"
	_present_close_btn.bind_sprite(null, [], Vector2(327.0, 317.0), "Đóng", Vector2(78.0, 28.0), "blue", true)
	_present_close_btn.pressed.connect(close_all)
	_present_panel.add_child(_present_close_btn)


func _sync_present_state() -> void:
	if ctx != null and ctx.user_dynamic_info != null:
		_present_points = maxi(0, ctx.user_dynamic_info.exp % 1000)


func _on_present_claim_pressed() -> void:
	if _present_claimed_count >= 12:
		_present_claimed_count = 0
	var slot_kind: int = PRESENT_SLOT_KINDS[_present_claimed_count]
	var reward_lbl: String = "EXP +150"
	var bonus_exp: int = 150
	match slot_kind:
		1:
			reward_lbl = "Thẻ EXP x2"
			bonus_exp = 300
		2:
			reward_lbl = "Thẻ EXP x3"
			bonus_exp = 450
		3:
			reward_lbl = "EXP +50%"
			bonus_exp = 250
		4:
			reward_lbl = "Vé Hoàng Gia"
			bonus_exp = 500
	_present_claimed_count += 1
	_present_points += bonus_exp
	if ctx != null and ctx.user_dynamic_info != null:
		ctx.user_dynamic_info.add_exp(bonus_exp)
	if _present_overlay != null:
		_present_overlay.queue_redraw()
	present_reward_claimed.emit(bonus_exp, reward_lbl)


# ==============================================================================
# OVERLAYS (Strict no hand-drawn rects/boxes — outlined text & sprites only)
# ==============================================================================
class _IgnoreOverlay:
	extends Control
	var _owner: LobbyUtilityDialogs = null

	func _init(p_owner: LobbyUtilityDialogs) -> void:
		_owner = p_owner
		position = Vector2.ZERO
		size = Vector2(270.0, 410.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 2

	func _draw() -> void:
		if _owner == null:
			return
		var font: Font = ThemeDB.fallback_font
		if font == null:
			return
		var col_main := Color(119.0 / 255.0, 236.0 / 255.0, 1.0)
		var col_out := Color(0.0, 86.0 / 255.0, 161.0 / 255.0)
		var has_bg: bool = (_owner._ignore_panel != null and _owner._ignore_panel.bg_image != null and _owner._ignore_panel.bg_image.is_valid())
		if not has_bg:
			draw_string_outline(font, Vector2(12.0, 32.0), "DANH SÁCH CHẶN CHAT", HORIZONTAL_ALIGNMENT_CENTER, size.x - 24.0, 13, 3, col_out)
			draw_string(font, Vector2(12.0, 32.0), "DANH SÁCH CHẶN CHAT", HORIZONTAL_ALIGNMENT_CENTER, size.x - 24.0, 13, Color(1.0, 0.94, 0.45))

		for i: int in range(10):
			if i >= _owner.chat_ignore_sim.ignored_users.size():
				var sx: float = 35.0 + (108.0 if (i % 2 == 1) else 0.0)
				var sy: float = 110.0 + 27.0 * float(i / 2)
				draw_string_outline(font, Vector2(sx, sy), "(Trống)", HORIZONTAL_ALIGNMENT_CENTER, 90.0, 9, 2, col_out)
				draw_string(font, Vector2(sx, sy), "(Trống)", HORIZONTAL_ALIGNMENT_CENTER, 90.0, 9, Color(0.55, 0.70, 0.85, 0.72))

		var help_lines: Array[String] = [
			"Nhập tên nhân vật để chặn chat.",
			"Nhấn trực tiếp vào tên trên bảng để bỏ chặn.",
		]
		for hi: int in range(help_lines.size()):
			var hy: float = 290.0 + 16.0 * float(hi)
			draw_string_outline(font, Vector2(28.0, hy), help_lines[hi], HORIZONTAL_ALIGNMENT_LEFT, 214.0, 9, 2, Color(0.0, 105.0 / 255.0, 189.0 / 255.0))
			draw_string(font, Vector2(28.0, hy), help_lines[hi], HORIZONTAL_ALIGNMENT_LEFT, 214.0, 9, col_main)


class _SelectUserOverlay:
	extends Control
	var _owner: LobbyUtilityDialogs = null

	func _init(p_owner: LobbyUtilityDialogs) -> void:
		_owner = p_owner
		position = Vector2.ZERO
		size = Vector2(330.0, 224.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 2

	func _draw() -> void:
		if _owner == null:
			return
		var font: Font = ThemeDB.fallback_font
		if font == null:
			return
		var col_out := Color(0.0, 105.0 / 255.0, 189.0 / 255.0)
		var col_entry := Color(119.0 / 255.0, 1.0, 1.0) if _owner._select_mode == 2 else Color(0.92, 0.97, 1.0)
		var has_bg: bool = (_owner._select_panel != null and _owner._select_panel.bg_image != null and _owner._select_panel.bg_image.is_valid())
		if not has_bg:
			draw_string_outline(font, Vector2(16.0, 32.0), "CHỌN THAO TÁC NGƯỜI CHƠI", HORIZONTAL_ALIGNMENT_CENTER, size.x - 32.0, 12, 3, col_out)
			draw_string(font, Vector2(16.0, 32.0), "CHỌN THAO TÁC NGƯỜI CHƠI", HORIZONTAL_ALIGNMENT_CENTER, size.x - 32.0, 12, Color(1.0, 0.94, 0.45))

		var prompt: String = "Chọn hành động với %s:" % _owner._select_target_name if not _owner._select_target_name.is_empty() else "Chọn người chơi:"
		draw_string_outline(font, Vector2(32.0, 82.0), prompt, HORIZONTAL_ALIGNMENT_LEFT, 266.0, 10, 2, col_out)
		draw_string(font, Vector2(32.0, 82.0), prompt, HORIZONTAL_ALIGNMENT_LEFT, 266.0, 10, Color(0.95, 0.98, 1.0))

		var ys: Array[float] = [119.0, 146.0]
		for i: int in range(mini(2, _owner._select_entries.size())):
			draw_string_outline(font, Vector2(44.0, ys[i]), _owner._select_entries[i], HORIZONTAL_ALIGNMENT_LEFT, 194.0, 10, 2, col_out)
			draw_string(font, Vector2(44.0, ys[i]), _owner._select_entries[i], HORIZONTAL_ALIGNMENT_LEFT, 194.0, 10, col_entry)


class _HiddenCatchOverlay:
	extends Control
	var _owner: LobbyUtilityDialogs = null

	func _init(p_owner: LobbyUtilityDialogs) -> void:
		_owner = p_owner
		position = Vector2.ZERO
		size = Vector2(448.0, 446.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 2

	func _draw() -> void:
		if _owner == null:
			return
		var is_priv: bool = (_owner._hc_priv_tog != null and _owner._hc_priv_tog.checked)
		if is_priv and _owner._hc_pwd_bg_res != null and _owner._hc_pwd_bg_res.is_valid():
			var ptex: Texture2D = _owner._hc_pwd_bg_res.get_frame_texture(0)
			if ptex != null:
				draw_texture_rect(ptex, Rect2(Vector2(115.0, 351.0), ptex.get_size()), false)

		var font: Font = ThemeDB.fallback_font
		if font == null:
			return
		var col_main := Color(119.0 / 255.0, 236.0 / 255.0, 1.0)
		var col_out := Color(0.0, 86.0 / 255.0, 161.0 / 255.0)
		var has_bg: bool = (_owner._hc_panel != null and _owner._hc_panel.bg_image != null and _owner._hc_panel.bg_image.is_valid())
		if not has_bg:
			draw_string_outline(font, Vector2(20.0, 36.0), "TẠO PHÒNG TÌM ĐIỂM KHÁC", HORIZONTAL_ALIGNMENT_CENTER, size.x - 40.0, 13, 3, col_out)
			draw_string(font, Vector2(20.0, 36.0), "TẠO PHÒNG TÌM ĐIỂM KHÁC", HORIZONTAL_ALIGNMENT_CENTER, size.x - 40.0, 13, Color(1.0, 0.94, 0.45))

		draw_string_outline(font, Vector2(36.0, 290.0), "Tên phòng", HORIZONTAL_ALIGNMENT_LEFT, 82.0, 10, 2, col_out)
		draw_string(font, Vector2(36.0, 290.0), "Tên phòng", HORIZONTAL_ALIGNMENT_LEFT, 82.0, 10, col_main)

		draw_string_outline(font, Vector2(36.0, 316.0), "Chế độ", HORIZONTAL_ALIGNMENT_LEFT, 82.0, 10, 2, col_out)
		draw_string(font, Vector2(36.0, 316.0), "Chế độ", HORIZONTAL_ALIGNMENT_LEFT, 82.0, 10, col_main)

		draw_string_outline(font, Vector2(36.0, 342.0), "Độ khó", HORIZONTAL_ALIGNMENT_LEFT, 82.0, 10, 2, col_out)
		draw_string(font, Vector2(36.0, 342.0), "Độ khó", HORIZONTAL_ALIGNMENT_LEFT, 82.0, 10, col_main)

		var col_pwd := col_main if is_priv else Color(14.0 / 255.0, 128.0 / 255.0, 218.0 / 255.0)
		draw_string_outline(font, Vector2(36.0, 370.0), "Mật khẩu", HORIZONTAL_ALIGNMENT_LEFT, 82.0, 10, 2, col_out)
		draw_string(font, Vector2(36.0, 370.0), "Mật khẩu", HORIZONTAL_ALIGNMENT_LEFT, 82.0, 10, col_pwd)


class _PracticeOverlay:
	extends Control
	var _owner: LobbyUtilityDialogs = null

	func _init(p_owner: LobbyUtilityDialogs) -> void:
		_owner = p_owner
		position = Vector2.ZERO
		size = Vector2(320.0, 305.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 2

	func _draw() -> void:
		if _owner == null:
			return
		var font: Font = ThemeDB.fallback_font
		if font == null:
			return
		var col_main := Color(119.0 / 255.0, 236.0 / 255.0, 1.0)
		var col_out := Color(0.0, 86.0 / 255.0, 161.0 / 255.0)
		var has_bg: bool = (_owner._practice_panel != null and _owner._practice_panel.bg_image != null and _owner._practice_panel.bg_image.is_valid())
		if not has_bg:
			draw_string_outline(font, Vector2(16.0, 34.0), "PHÒNG TẬP LUYỆN", HORIZONTAL_ALIGNMENT_CENTER, size.x - 32.0, 13, 3, col_out)
			draw_string(font, Vector2(16.0, 34.0), "PHÒNG TẬP LUYỆN", HORIZONTAL_ALIGNMENT_CENTER, size.x - 32.0, 13, Color(1.0, 0.94, 0.45))

		# sub_61D450: (18, 262) in (119, 236, 255) outline (0, 86, 161)
		draw_string_outline(font, Vector2(18.0, 274.0), "Không hiển thị lại", HORIZONTAL_ALIGNMENT_LEFT, 150.0, 10, 2, col_out)
		draw_string(font, Vector2(18.0, 274.0), "Không hiển thị lại", HORIZONTAL_ALIGNMENT_LEFT, 150.0, 10, col_main)


class _PresentExpOverlay:
	extends Control
	var _owner: LobbyUtilityDialogs = null

	func _init(p_owner: LobbyUtilityDialogs) -> void:
		_owner = p_owner
		position = Vector2.ZERO
		size = Vector2(430.0, 385.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 2

	func _draw() -> void:
		if _owner == null:
			return
		var font: Font = ThemeDB.fallback_font
		if font == null:
			return
		var col_out := Color(0.0, 86.0 / 255.0, 161.0 / 255.0)
		var has_bg: bool = (_owner._present_panel != null and _owner._present_panel.bg_image != null and _owner._present_panel.bg_image.is_valid())
		if not has_bg:
			draw_string_outline(font, Vector2(20.0, 36.0), "NHẬN QUÀ ĐIỂM EXP", HORIZONTAL_ALIGNMENT_CENTER, size.x - 40.0, 13, 3, col_out)
			draw_string(font, Vector2(20.0, 36.0), "NHẬN QUÀ ĐIỂM EXP", HORIZONTAL_ALIGNMENT_CENTER, size.x - 40.0, 13, Color(1.0, 0.94, 0.45))

		# sub_4EC350+: CP / EXP Points at (234, 127) in yellow (255, 252, 0)
		var pts_txt: String = "%d điểm" % _owner._present_points
		draw_string_outline(font, Vector2(180.0, 138.0), pts_txt, HORIZONTAL_ALIGNMENT_CENTER, 110.0, 13, 2, Color.BLACK)
		draw_string(font, Vector2(180.0, 138.0), pts_txt, HORIZONTAL_ALIGNMENT_CENTER, 110.0, 13, Color(1.0, 252.0 / 255.0, 0.0))

		var icons: Array[CAImageResource] = [
			_owner._present_spr_exp,
			_owner._present_spr_expx2,
			_owner._present_spr_expx3,
			_owner._present_spr_expx50,
			_owner._present_spr_imperial,
		]
		var fallback_tags: Array[String] = ["EXP", "x2", "x3", "+50%", "VIP"]
		for si: int in range(LobbyUtilityDialogs.PRESENT_STAMP_POS.size()):
			var pos: Vector2 = LobbyUtilityDialogs.PRESENT_STAMP_POS[si]
			var kind: int = LobbyUtilityDialogs.PRESENT_SLOT_KINDS[si]
			var is_claimed: bool = si < _owner._present_claimed_count
			var alpha: float = 0.30 if is_claimed else 1.0
			var spr: CAImageResource = icons[kind] if kind < icons.size() else _owner._present_spr_capoint
			var drew_spr: bool = false
			if spr != null and spr.is_valid():
				var tex: Texture2D = spr.get_frame_texture(0)
				if tex != null:
					draw_texture_rect(tex, Rect2(pos, tex.get_size()), false, Color(1.0, 1.0, 1.0, alpha))
					drew_spr = true
			if not drew_spr:
				var tag: String = "✓" if is_claimed else fallback_tags[kind]
				var tcol: Color = Color(0.55, 0.96, 0.55, 0.85) if is_claimed else Color(1.0, 0.90, 0.30)
				draw_string_outline(font, pos + Vector2(0.0, 16.0), tag, HORIZONTAL_ALIGNMENT_LEFT, 36.0, 10, 2, col_out)
				draw_string(font, pos + Vector2(0.0, 16.0), tag, HORIZONTAL_ALIGNMENT_LEFT, 36.0, 10, tcol)
