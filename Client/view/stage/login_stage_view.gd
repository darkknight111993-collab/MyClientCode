# @orig_class: CLoginStage, CLoginStageChina, CLoginScreen, CStage
# @port_phase: P3_1_LOGIN
class_name LoginStageView
extends CAWndView

# Authentic 1:1 Crazy Arcade LoginStage (800x600) built on P1_GFX (CAImageLib, CACanvasView)
# and P2_UI_CORE (CAWndView, CACtrlButton, CACtrlEdit, CAWindowManagerView).
#
# Verified against CA.exe decompile (ca_part2.c):
#   - CStage::OnCreate (ca_part1.c:547354): LoginStage/CAStage loaded via sub_A28700 (static bitmap)
#   - CStage::OnDraw   (ca_part1.c:540111): CAStage drawn full-screen at (0, 0) via sub_A27110
#   - CLoginStage::LoadImages (ca_part2.c:8316-8353): LO_LogTable00, LO_LogTable01, Dlg2PGuide
#   - CLoginStage::OnDraw     (ca_part2.c:5199-5240):
#       1P: LO_LogTable00 @ (188, 411)
#       2P: Dlg2PGuide @ (169, 91), LO_LogTable01 @ (142, 411)
#   - CLoginStageChina::OnDraw (ca_part2.c:3547-3581):
#       1P: Lo_LoginTable00 @ (172, 393), Lo_LoginBox1P @ (277, 456)
#       2P: Lo_LoginTable01 @ (95, 393), Lo_LoginBox2P @ (200, 455) & (402, 455)
#   - CLoginStage::OnCreate   (ca_part2.c:6920-7236) & OnSwitch1P2P (sub_850DEA ca_part2.c:6117-6220):
#       6004 LO_Bt1P      : 1P (194, 435) / 2P (149, 435) [China: (178, 420) / (101, 420)]
#       6005 LO_Bt2P      : 1P (529, 435) / 2P (574, 435) [China: (538, 420) / (615, 420)]
#       6000 Edit P1 ID   : 1P (408, 466) / 2P (363, 466) [China: (403, 478) / (286, 478)]
#       6002 Edit P1 PW   : 1P (408, 491) / 2P (363, 491) [China: (403, 503) / (286, 503)]
#       6001 Edit P2 ID   : 2P (456, 466)                 [China: (488, 478)]
#       6003 Edit P2 PW   : 2P (456, 491)                 [China: (488, 503)]
#       1005 LO_BtLogPW   : (187, 558)
#       1001 LO_BtLogNewId: (296, 558) [China: (240, 556)]
#       1002 LO_BtLogOk   : (405, 558) [China: (350, 556)]
#       1003 LO_BtLogExit : (514, 558) [China: (460, 556)]

signal login_requested
signal quick_play_requested
signal exit_requested

const CMD_NEW_ID: int = 1001
const CMD_LOGIN_OK: int = 1002
const CMD_EXIT: int = 1003
const CMD_FIND_PW: int = 1005
const CMD_EDIT_P1_ID: int = 6000
const CMD_EDIT_P2_ID: int = 6001
const CMD_EDIT_P1_PW: int = 6002
const CMD_EDIT_P2_PW: int = 6003
const CMD_MODE_1P: int = 6004
const CMD_MODE_2P: int = 6005

var ctx: AppContext = null
var img_lib: CAImageLib = null
var window_man_view: CAWindowManagerView = null

var canvas: CACanvasView = null
var has_bg_sprite: bool = false
var has_table_sprite: bool = false
var layout_is_china: bool = false

# Loaded original resources
var _res_bg: CAImageResource = null
var _res_table_1p: CAImageResource = null
var _res_table_2p: CAImageResource = null
var _res_box_1p: CAImageResource = null
var _res_box_2p: CAImageResource = null
var _res_guide_2p: CAImageResource = null

# Fallback visuals (only shown when PNGs are not unpacked in Client/Assets/fx/LoginStage)
var _fallback_logo: PanelContainer = null
var _fallback_table: PanelContainer = null
var _fallback_table_p2_lbl: Label = null

# Original CA Controls
var btn_mode_1p: CACtrlButton = null
var btn_mode_2p: CACtrlButton = null
var btn_login_pw: CACtrlButton = null
var btn_login_new_id: CACtrlButton = null
var btn_login_ok: CACtrlButton = null
var btn_login_exit: CACtrlButton = null

var edit_p1_id: CACtrlEdit = null
var edit_p1_pw: CACtrlEdit = null
var edit_p2_id: CACtrlEdit = null
var edit_p2_pw: CACtrlEdit = null

# Notice banner & Offline helper modal
var _error_panel: PanelContainer = null
var _error_lbl: Label = null
var _btn_helper_toggle: Button = null
var _helper_backdrop: ColorRect = null
var _mock_account_opt: OptionButton = null
var _p2_mock_opt: OptionButton = null
var _p2_row_box: VBoxContainer = null
var _scenario_lbl: Label = null
var _keymap_lbl: Label = null
var _save_id_check: CheckBox = null
var _register_dlg: LoginRegisterDlgView = null
var _find_pw_dlg: LoginFindPasswordDlgView = null


func _init() -> void:
	super._init(0, Vector2.ZERO, Vector2(800.0, 600.0))
	_build_tree()
	command_received.connect(_on_command)


func _build_tree() -> void:
	# 1. Native 800x600 Painter's-Order Canvas (CAStage + Dlg2PGuide + LO_LogTable00/01)
	canvas = CACanvasView.new()
	add_child(canvas)

	# 2. Fallback logo banner (ONLY visible when LoginStage/CAStage is missing)
	_fallback_logo = PanelContainer.new()
	_fallback_logo.position = Vector2(180.0, 72.0)
	_fallback_logo.size = Vector2(440.0, 84.0)
	_fallback_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fallback_logo.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.08, 0.44, 0.88, 0.90), Color(1.0, 0.86, 0.22), 18, 4, 12, 8, 6))
	add_child(_fallback_logo)

	var logo_vb := VBoxContainer.new()
	logo_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	_fallback_logo.add_child(logo_vb)

	var logo_title := CACtrlLabel.new(0, "BOOM ONLINE")
	logo_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(logo_title, 30, Color(1.0, 0.90, 0.20))
	logo_vb.add_child(logo_title)

	var logo_sub := CACtrlLabel.new(0, "CRAZY ARCADE — LoginStage")
	logo_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(logo_sub, 12, Color(0.88, 0.97, 1.0))
	logo_vb.add_child(logo_sub)

	# 3. Fallback login table (ONLY visible when LO_LogTable00/Lo_LoginTable00 is missing)
	_fallback_table = PanelContainer.new()
	_fallback_table.position = Vector2(188.0, 411.0)
	_fallback_table.size = Vector2(424.0, 126.0)
	_fallback_table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	CAOrigUI.style_dialog_panel(_fallback_table)
	add_child(_fallback_table)

	var fb_labels := Control.new()
	fb_labels.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fallback_table.add_child(fb_labels)

	var fb_id := CACtrlLabel.new(0, "ID:", Vector2(148.0, 42.0))
	fb_id.apply_title_style(13, Color(1.0, 0.98, 0.88))
	fb_labels.add_child(fb_id)

	var fb_pw := CACtrlLabel.new(0, "PW:", Vector2(142.0, 67.0))
	fb_pw.apply_title_style(13, Color(1.0, 0.98, 0.88))
	fb_labels.add_child(fb_pw)

	_fallback_table_p2_lbl = CACtrlLabel.new(0, "1P  |  2P", Vector2(180.0, 14.0))
	_fallback_table_p2_lbl.visible = false
	CAOrigUI.style_label_title(_fallback_table_p2_lbl, 12, Color(1.0, 0.92, 0.45))
	fb_labels.add_child(_fallback_table_p2_lbl)

	# 4. Original 1P / 2P Toggle Buttons (6004 / 6005)
	btn_mode_1p = CACtrlButton.new(CMD_MODE_1P, Vector2(194.0, 435.0))
	register_ctrl(CMD_MODE_1P, btn_mode_1p)

	btn_mode_2p = CACtrlButton.new(CMD_MODE_2P, Vector2(529.0, 435.0))
	register_ctrl(CMD_MODE_2P, btn_mode_2p)

	# 5. Original CUIEdit / CCtrlEdit Inputs (6000, 6002, 6001, 6003)
	edit_p1_id = CACtrlEdit.new(CMD_EDIT_P1_ID, 24, false)
	edit_p1_id.text = "test01"
	edit_p1_id.placeholder_text = "ID"
	edit_p1_id.text_submitted.connect(func(_t: String) -> void: login_requested.emit())
	edit_p1_id.nav_prev_requested.connect(_on_edit_nav_prev)
	edit_p1_id.nav_next_requested.connect(_on_edit_nav_next)
	register_ctrl(CMD_EDIT_P1_ID, edit_p1_id)

	edit_p1_pw = CACtrlEdit.new(CMD_EDIT_P1_PW, 24, true)
	edit_p1_pw.text = "123456"
	edit_p1_pw.placeholder_text = "******"
	edit_p1_pw.text_submitted.connect(func(_t: String) -> void: login_requested.emit())
	edit_p1_pw.nav_prev_requested.connect(_on_edit_nav_prev)
	edit_p1_pw.nav_next_requested.connect(_on_edit_nav_next)
	register_ctrl(CMD_EDIT_P1_PW, edit_p1_pw)

	edit_p2_id = CACtrlEdit.new(CMD_EDIT_P2_ID, 24, false)
	edit_p2_id.text = "test02"
	edit_p2_id.placeholder_text = "ID 2P"
	edit_p2_id.visible = false
	edit_p2_id.text_submitted.connect(func(_t: String) -> void: login_requested.emit())
	edit_p2_id.nav_prev_requested.connect(_on_edit_nav_prev)
	edit_p2_id.nav_next_requested.connect(_on_edit_nav_next)
	register_ctrl(CMD_EDIT_P2_ID, edit_p2_id)

	edit_p2_pw = CACtrlEdit.new(CMD_EDIT_P2_PW, 24, true)
	edit_p2_pw.text = "123456"
	edit_p2_pw.placeholder_text = "******"
	edit_p2_pw.visible = false
	edit_p2_pw.text_submitted.connect(func(_t: String) -> void: login_requested.emit())
	edit_p2_pw.nav_prev_requested.connect(_on_edit_nav_prev)
	edit_p2_pw.nav_next_requested.connect(_on_edit_nav_next)
	register_ctrl(CMD_EDIT_P2_PW, edit_p2_pw)

	# 6. Original Bottom Action Buttons (1005, 1001, 1002, 1003)
	btn_login_pw = CACtrlButton.new(CMD_FIND_PW, Vector2(187.0, 558.0))
	btn_login_pw.click_sound_wave = "Bt_c_Pop"
	btn_login_pw.visible = false
	register_ctrl(CMD_FIND_PW, btn_login_pw)

	btn_login_new_id = CACtrlButton.new(CMD_NEW_ID, Vector2(296.0, 558.0))
	btn_login_new_id.click_sound_wave = "Bt_c_Pop"
	register_ctrl(CMD_NEW_ID, btn_login_new_id)

	btn_login_ok = CACtrlButton.new(CMD_LOGIN_OK, Vector2(405.0, 558.0))
	btn_login_ok.click_sound_wave = "Bt_c_Success"
	register_ctrl(CMD_LOGIN_OK, btn_login_ok)

	btn_login_exit = CACtrlButton.new(CMD_EXIT, Vector2(514.0, 558.0))
	btn_login_exit.click_sound_wave = "Bt_c_Out"
	register_ctrl(CMD_EXIT, btn_login_exit)

	# 7. Compact notice banner above login table (hidden by default)
	_error_panel = PanelContainer.new()
	_error_panel.position = Vector2(150.0, 366.0)
	_error_panel.size = Vector2(500.0, 32.0)
	_error_panel.visible = false
	_error_panel.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.08, 0.14, 0.28, 0.90), Color(1.0, 0.78, 0.24), 8, 2, 10, 4, 2))
	add_child(_error_panel)

	_error_lbl = CACtrlLabel.new(0, "")
	_error_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_error_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_error_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_error_lbl, 12, Color(1.0, 0.90, 0.56))
	_error_panel.add_child(_error_lbl)

	# 8. Unobtrusive corner button for Offline Mock Accounts & Quick Play
	_btn_helper_toggle = CACtrlButton.new(6010, Vector2(648.0, 8.0))
	_btn_helper_toggle.text = "TK Test / Chơi nhanh"
	_btn_helper_toggle.size = Vector2(144.0, 24.0)
	_btn_helper_toggle.add_theme_font_size_override("font_size", 11)
	_btn_helper_toggle.add_theme_stylebox_override("normal", CAOrigUI.make_box(Color(0.06, 0.22, 0.48, 0.72), Color(0.56, 0.84, 1.0, 0.85), 6, 1, 6, 2, 0))
	_btn_helper_toggle.add_theme_stylebox_override("hover", CAOrigUI.make_box(Color(0.12, 0.36, 0.70, 0.90), Color(1.0, 0.86, 0.28), 6, 1, 6, 2, 0))
	_btn_helper_toggle.add_theme_stylebox_override("pressed", CAOrigUI.make_box(Color(0.05, 0.18, 0.40, 0.95), Color(1.0, 0.86, 0.28), 6, 1, 6, 2, 0))
	_btn_helper_toggle.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0))
	_btn_helper_toggle.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_btn_helper_toggle.pressed.connect(open_helper_modal)
	add_child(_btn_helper_toggle)

	# 9. Offline Mock Accounts & Quick Play modal
	_build_helper_modal()

	# 10. Authentic G3.1B Registration (CNewUserDlg) & Forgot Password (CFindPasswordDlg) dialogs
	_register_dlg = LoginRegisterDlgView.new()
	_register_dlg.account_registered.connect(_on_account_registered)
	add_child(_register_dlg)

	_find_pw_dlg = LoginFindPasswordDlgView.new()
	_find_pw_dlg.password_recovered.connect(_on_password_recovered)
	add_child(_find_pw_dlg)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib, p_win_man: CAWindowManagerView = null) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	window_man_view = p_win_man
	if ctx != null:
		if edit_p1_id != null and not ctx.player_name.is_empty():
			edit_p1_id.text = ctx.player_name
		if edit_p2_id != null and not ctx.player2_name.is_empty():
			edit_p2_id.text = ctx.player2_name
	refresh_assets()
	if _register_dlg != null:
		_register_dlg.bind_context(ctx, img_lib)
	if _find_pw_dlg != null:
		_find_pw_dlg.bind_context(ctx, img_lib)
	populate_mock_accounts()
	sync_mode_ui()


func refresh_assets() -> void:
	has_bg_sprite = false
	has_table_sprite = false
	layout_is_china = false
	_res_bg = null
	_res_table_1p = null
	_res_table_2p = null
	_res_box_1p = null
	_res_box_2p = null
	_res_guide_2p = null

	if img_lib == null:
		_apply_button_sprites()
		_style_edits()
		sync_mode_ui()
		return

	var entries: Array[String] = img_lib.list_entries("LoginStage", "fx")
	if not entries.is_empty():
		print("[LoginStageView] Assets/fx/LoginStage entries (%d): %s" % [entries.size(), ", ".join(entries)])

	# 1. Stage background (CStage::OnCreate -> sub_A28700("LoginStage/CAStage"))
	var bg_cands: Array[String] = [
		"LoginStage/CAStage",
		"LoginStage/CAStage_LGU",
		"LoginStage/CAStage_Renew",
		"LoginStage/CAStage0",
		"LoginStage/Bg",
	]
	for en: String in entries:
		var el: String = en.to_lower()
		var stem: String = en.get_basename()
		if el.contains("castage") or el.begins_with("bg"):
			var cand: String = "LoginStage/" + stem
			if not bg_cands.has(cand):
				bg_cands.append(cand)

	_res_bg = img_lib.load_static_bitmap_candidates(bg_cands)
	has_bg_sprite = _res_bg != null and _res_bg.is_valid()
	canvas.set_background(_res_bg if has_bg_sprite else null, true)
	if _fallback_logo != null:
		_fallback_logo.visible = not has_bg_sprite

	if has_bg_sprite:
		print("[LoginStageView] BG loaded: path=%s disk=%s size=%s" % [
			_res_bg.resource_path, _res_bg.resolved_disk_path, str(_res_bg.get_frame_size(0))
		])
	elif not entries.is_empty():
		print("[LoginStageView] BG missing! Tried: %s" % ", ".join(bg_cands))

	# 2. 1P / 2P Login Table (Standard LO_LogTable00/01 vs China Lo_LoginTable00/01)
	var std_t0: CAImageResource = img_lib.load_sprite_candidates([
		"LoginStage/LO_LogTable00",
		"LoginStage/Lo_LogTable00",
		"LoginStage/Lo_LogTable_00",
	])
	var cn_t0: CAImageResource = img_lib.load_sprite_candidates([
		"LoginStage/Lo_LoginTable00",
		"LoginStage/LO_LoginTable00",
	])
	if std_t0 != null and std_t0.is_valid():
		_res_table_1p = std_t0
		layout_is_china = false
	elif cn_t0 != null and cn_t0.is_valid():
		_res_table_1p = cn_t0
		layout_is_china = true
	else:
		# Auto-scan LoginStage entries for any *table* 1P file/dir
		for en: String in entries:
			var stem: String = en.get_basename()
			var sl: String = stem.to_lower()
			if sl.contains("table") and (sl.ends_with("00") or sl.ends_with("1p") or sl.ends_with("0")):
				var r0: CAImageResource = img_lib.load_sprite("LoginStage/" + stem)
				if r0 != null and r0.is_valid():
					_res_table_1p = r0
					layout_is_china = sl.contains("logintable")
					break

	var t1_cands: Array[String] = []
	if layout_is_china:
		t1_cands.append("LoginStage/Lo_LoginTable01")
		t1_cands.append("LoginStage/LO_LogTable01")
	else:
		t1_cands.append("LoginStage/LO_LogTable01")
		t1_cands.append("LoginStage/Lo_LoginTable01")
	for en: String in entries:
		var stem: String = en.get_basename()
		var sl: String = stem.to_lower()
		if sl.contains("table") and (sl.ends_with("01") or sl.ends_with("2p") or sl.ends_with("1")):
			var cand1: String = "LoginStage/" + stem
			if not t1_cands.has(cand1):
				t1_cands.append(cand1)
	_res_table_2p = img_lib.load_sprite_candidates(t1_cands)

	has_table_sprite = (_res_table_1p != null and _res_table_1p.is_valid()) or (_res_table_2p != null and _res_table_2p.is_valid())

	if layout_is_china:
		_res_box_1p = img_lib.load_sprite_candidates(["LoginStage/Lo_LoginBox1P", "LoginStage/LO_Bt1P"])
		_res_box_2p = img_lib.load_sprite_candidates(["LoginStage/Lo_LoginBox2P", "LoginStage/LO_Bt2P"])

	# 3. 2P Guide banner (OneClick/OneClick_Dlg_2PGuide or LoginStage/Dlg2PGuide @ 169, 91)
	_res_guide_2p = img_lib.load_sprite_candidates([
		"OneClick/OneClick_Dlg_2PGuide",
		"LoginStage/Dlg2PGuide",
		"LoginStage/Dlg_2PGuide",
	])

	if not entries.is_empty():
		print("[LoginStageView] Layout=%s Table1P=%s(size=%s off=%s) Table2P=%s(size=%s off=%s) Guide2P=%s" % [
			"China" if layout_is_china else "Standard",
			_res_table_1p.resolved_disk_path if _res_table_1p != null else "NONE",
			str(_res_table_1p.get_frame_size(0)) if _res_table_1p != null else "null",
			str(_res_table_1p.get_frame_offset(0)) if _res_table_1p != null else "(0,0)",
			_res_table_2p.resolved_disk_path if _res_table_2p != null else "NONE",
			str(_res_table_2p.get_frame_size(0)) if _res_table_2p != null else "null",
			str(_res_table_2p.get_frame_offset(0)) if _res_table_2p != null else "(0,0)",
			_res_guide_2p.resolved_disk_path if _res_guide_2p != null else "NONE",
		])

	_apply_button_sprites()
	_style_edits()
	sync_mode_ui()


func _apply_button_sprites() -> void:
	var pos_pw := Vector2(187.0, 558.0)
	var pos_new := Vector2(240.0, 556.0) if layout_is_china else Vector2(296.0, 558.0)
	var pos_ok := Vector2(350.0, 556.0) if layout_is_china else Vector2(405.0, 558.0)
	var pos_exit := Vector2(460.0, 556.0) if layout_is_china else Vector2(514.0, 558.0)

	var has_pw: bool = btn_login_pw.bind_sprite(
		img_lib, ["LoginStage/LO_BtLogPW", "LoginStage/Lo_BtLogPw", "LoginStage/Lo_BtFindPw"],
		pos_pw, "Quên MK", Vector2(98.0, 30.0), "blue", true
	)
	btn_login_pw.visible = (has_pw or not has_bg_sprite) and not layout_is_china

	btn_login_new_id.bind_sprite(
		img_lib, ["LoginStage/LO_BtLogNewId", "LoginStage/Lo_BtLogNewId"],
		pos_new, "Tài khoản", Vector2(98.0, 30.0), "blue", true
	)
	btn_login_ok.bind_sprite(
		img_lib, ["LoginStage/LO_BtLogOk", "LoginStage/Lo_BtLogOk"],
		pos_ok, "Đăng nhập", Vector2(98.0, 30.0), "gold", true
	)
	btn_login_exit.bind_sprite(
		img_lib, ["LoginStage/LO_BtLogExit", "LoginStage/Lo_BtLogExit"],
		pos_exit, "Thoát", Vector2(98.0, 30.0), "red", true
	)


func _style_edits() -> void:
	for le: CACtrlEdit in [edit_p1_id, edit_p1_pw, edit_p2_id, edit_p2_pw]:
		if le != null:
			le.apply_orig_style(has_table_sprite, 9)


func sync_mode_ui() -> void:
	var is_2p: bool = ctx != null and ctx.is_two_player_mode()

	# 1. Painter's-order canvas layers (exact CLoginStage::OnDraw sub_84F9AE)
	canvas.clear_layers()
	var active_table: CAImageResource = _res_table_2p if is_2p else _res_table_1p
	if active_table == null or not active_table.is_valid():
		active_table = _res_table_1p if _res_table_1p != null else _res_table_2p

	if is_2p and _res_guide_2p != null and _res_guide_2p.is_valid():
		canvas.add_sprite_layer(Vector2(169.0, 91.0), _res_guide_2p, 0, true)

	if active_table != null and active_table.is_valid():
		var table_pos: Vector2
		if is_2p:
			table_pos = Vector2(95.0, 393.0) if layout_is_china else Vector2(142.0, 411.0)
		else:
			table_pos = Vector2(172.0, 393.0) if layout_is_china else Vector2(188.0, 411.0)
		canvas.add_sprite_layer(table_pos, active_table, 0, true)

		if layout_is_china:
			if is_2p and _res_box_2p != null and _res_box_2p.is_valid():
				canvas.add_sprite_layer(Vector2(200.0, 455.0), _res_box_2p, 0, true)
				canvas.add_sprite_layer(Vector2(402.0, 455.0), _res_box_2p, 0, true)
			elif not is_2p and _res_box_1p != null and _res_box_1p.is_valid():
				canvas.add_sprite_layer(Vector2(277.0, 456.0), _res_box_1p, 0, true)

		if _fallback_table != null:
			_fallback_table.visible = false
	else:
		if _fallback_table != null:
			_fallback_table.visible = true
			_fallback_table.position = Vector2(142.0, 411.0) if is_2p else Vector2(188.0, 411.0)
			_fallback_table.size = Vector2(516.0, 126.0) if is_2p else Vector2(424.0, 126.0)
		if _fallback_table_p2_lbl != null:
			_fallback_table_p2_lbl.visible = is_2p

	# 2. 1P / 2P Toggle Buttons (LO_Bt1P / LO_Bt2P — active tab disabled -> frame 3)
	var pos_1p: Vector2
	var pos_2p: Vector2
	if layout_is_china:
		pos_1p = Vector2(101.0, 420.0) if is_2p else Vector2(178.0, 420.0)
		pos_2p = Vector2(615.0, 420.0) if is_2p else Vector2(538.0, 420.0)
	else:
		pos_1p = Vector2(149.0, 435.0) if is_2p else Vector2(194.0, 435.0)
		pos_2p = Vector2(574.0, 435.0) if is_2p else Vector2(529.0, 435.0)

	var has_1p: bool = btn_mode_1p.bind_sprite(
		img_lib, ["LoginStage/LO_Bt1P", "LoginStage/Lo_Bt1P"],
		pos_1p, "★ 1P" if not is_2p else "1P", Vector2(72.0, 56.0),
		"gold" if not is_2p else "blue", true
	)
	btn_mode_1p.enable_btn(is_2p)
	if not has_1p:
		btn_mode_1p.text = "★ 1P" if not is_2p else "1P"

	var has_2p: bool = btn_mode_2p.bind_sprite(
		img_lib, ["LoginStage/LO_Bt2P", "LoginStage/Lo_Bt2P"],
		pos_2p, "★ 2P" if is_2p else "2P", Vector2(72.0, 56.0),
		"gold" if is_2p else "blue", true
	)
	btn_mode_2p.enable_btn(not is_2p)
	if not has_2p:
		btn_mode_2p.text = "★ 2P" if is_2p else "2P"

	# 3. Exact CUIEdit positions (original 84x12 slots)
	if layout_is_china:
		edit_p1_id.set_orig_rect(286.0 if is_2p else 403.0, 478.0, 84.0, 12.0)
		edit_p1_pw.set_orig_rect(286.0 if is_2p else 403.0, 503.0, 84.0, 12.0)
		edit_p2_id.set_orig_rect(488.0, 478.0, 84.0, 12.0)
		edit_p2_pw.set_orig_rect(488.0, 503.0, 84.0, 12.0)
	else:
		edit_p1_id.set_orig_rect(363.0 if is_2p else 408.0, 466.0, 84.0, 12.0)
		edit_p1_pw.set_orig_rect(363.0 if is_2p else 408.0, 491.0, 84.0, 12.0)
		edit_p2_id.set_orig_rect(456.0, 466.0, 84.0, 12.0)
		edit_p2_pw.set_orig_rect(456.0, 491.0, 84.0, 12.0)

	edit_p1_id.visible = true
	edit_p1_pw.visible = true
	edit_p2_id.visible = is_2p
	edit_p2_pw.visible = is_2p

	# 4. Helper modal 2P section & keymap hint
	if _p2_row_box != null:
		_p2_row_box.visible = is_2p
	if _keymap_lbl != null:
		if is_2p:
			_keymap_lbl.text = "Phím 2P tách đôi: P1 (WASD + Space/LShift + 1~6) | P2 (↑↓←→ + Enter/RShift + 7~=)"
		else:
			_keymap_lbl.text = "Phím 1P: Mũi tên / WASD đi | Space đặt bom | Shift/E/Ctrl dùng đồ | 1~6 túi đồ | Q kỹ năng"


func _on_command(cid: int) -> void:
	match cid:
		CMD_MODE_1P:
			if ctx != null:
				ctx.set_local_player_count(1)
			sync_mode_ui()
		CMD_MODE_2P:
			if ctx != null:
				ctx.set_local_player_count(2)
			sync_mode_ui()
		CMD_LOGIN_OK:
			login_requested.emit()
		CMD_NEW_ID:
			if _register_dlg != null:
				close_helper_modal()
				_register_dlg.open_dialog()
			else:
				open_helper_modal()
		CMD_FIND_PW:
			if _find_pw_dlg != null:
				close_helper_modal()
				var cur_id: String = edit_p1_id.text.strip_edges() if edit_p1_id != null else ""
				_find_pw_dlg.open_dialog(cur_id)
			else:
				show_notice("Mật khẩu mặc định tài khoản ảo test01..test10 là: 123456")
		CMD_EXIT:
			exit_requested.emit()


func _get_edit_chain() -> Array[CACtrlEdit]:
	var chain: Array[CACtrlEdit] = [edit_p1_id, edit_p1_pw]
	if ctx != null and ctx.is_two_player_mode():
		chain.append(edit_p2_id)
		chain.append(edit_p2_pw)
	return chain


func _on_edit_nav_next(source: CACtrlEdit) -> void:
	var chain: Array[CACtrlEdit] = _get_edit_chain()
	var idx: int = chain.find(source)
	if idx >= 0:
		var nxt: CACtrlEdit = chain[(idx + 1) % chain.size()]
		if nxt != null:
			nxt.grab_focus()


func _on_edit_nav_prev(source: CACtrlEdit) -> void:
	var chain: Array[CACtrlEdit] = _get_edit_chain()
	var idx: int = chain.find(source)
	if idx >= 0:
		var prv: CACtrlEdit = chain[(idx - 1 + chain.size()) % chain.size()]
		if prv != null:
			prv.grab_focus()


func show_notice(msg: String) -> void:
	if _error_lbl != null:
		_error_lbl.text = msg
		_error_lbl.visible = true
	if _error_panel != null:
		_error_panel.visible = true


func hide_notice() -> void:
	if _error_lbl != null:
		_error_lbl.visible = false
	if _error_panel != null:
		_error_panel.visible = false


func is_helper_modal_open() -> bool:
	var h_open: bool = _helper_backdrop != null and _helper_backdrop.visible
	var reg_open: bool = _register_dlg != null and _register_dlg.visible
	var fpw_open: bool = _find_pw_dlg != null and _find_pw_dlg.visible
	return h_open or reg_open or fpw_open


func open_helper_modal() -> void:
	if _register_dlg != null:
		_register_dlg.visible = false
	if _find_pw_dlg != null:
		_find_pw_dlg.visible = false
	if _helper_backdrop != null:
		_helper_backdrop.visible = true


func close_helper_modal() -> void:
	if _helper_backdrop != null:
		_helper_backdrop.visible = false
	if _register_dlg != null:
		_register_dlg.visible = false
	if _find_pw_dlg != null:
		_find_pw_dlg.visible = false


func _on_account_registered(account_id: String, password: String) -> void:
	populate_mock_accounts()
	if edit_p1_id != null:
		edit_p1_id.text = account_id
	if edit_p1_pw != null:
		edit_p1_pw.text = password
	show_notice("Đăng ký thành công tài khoản '%s'! Nhấn Đăng nhập để vào game." % account_id)


func _on_password_recovered(account_id: String, message: String) -> void:
	if edit_p1_id != null and edit_p1_id.text.strip_edges().is_empty():
		edit_p1_id.text = account_id
	show_notice(message)


func populate_mock_accounts() -> void:
	if _mock_account_opt == null or _p2_mock_opt == null or ctx == null or ctx.mock_accounts == null:
		return
	_mock_account_opt.clear()
	_p2_mock_opt.clear()
	_mock_account_opt.add_item("-- Nhập tay (Tài khoản Khách) --", 0)
	_p2_mock_opt.add_item("-- Nhập tay P2 --", 0)
	var accs: Array[Dictionary] = ctx.mock_accounts.accounts
	for i in range(accs.size()):
		var a: Dictionary = accs[i]
		var aid: String = str(a.get("user_id", a.get("account_id", "")))
		var nick: String = str(a.get("nickname", aid))
		var prof: Dictionary = a.get("profile", {}) as Dictionary
		var lvl: int = int(a.get("level", prof.get("level", 1)))
		var rest: Dictionary = a.get("restrictions", {}) as Dictionary
		var is_banned: bool = bool(a.get("banned", false)) or int(rest.get("restrict_mask", 0)) != 0
		var role_tag: String = "[BỊ KHÓA]" if is_banned else ("Lv.%d • %s" % [lvl, str(a.get("role", "PLAYER"))])
		var label: String = "%s — %s (%s)" % [aid, nick, role_tag]
		_mock_account_opt.add_item(label, i + 1)
		if not is_banned:
			_p2_mock_opt.add_item(label, i + 1)
	if accs.size() >= 1:
		_mock_account_opt.select(1)
		_on_mock_account_selected(1)
	if _p2_mock_opt.item_count >= 3:
		_p2_mock_opt.select(2)
		_on_p2_mock_selected(2)


func _on_mock_account_selected(idx: int) -> void:
	hide_notice()
	if idx <= 0 or ctx == null or ctx.mock_accounts == null:
		if _scenario_lbl != null:
			_scenario_lbl.text = "Kịch bản: Tự do nhập tên bất kỳ để vào chế độ Khách (không cần mật khẩu)."
		return
	var acc_idx: int = _mock_account_opt.get_item_id(idx) - 1
	if acc_idx < 0 or acc_idx >= ctx.mock_accounts.accounts.size():
		return
	var a: Dictionary = ctx.mock_accounts.accounts[acc_idx]
	if edit_p1_id != null:
		edit_p1_id.text = str(a.get("user_id", a.get("account_id", "")))
	if edit_p1_pw != null:
		edit_p1_pw.text = str(a.get("password", "123456"))
	if _scenario_lbl != null:
		_scenario_lbl.text = "Kịch bản (%s): %s" % [str(a.get("nickname", "")), str(a.get("test_scenario", ""))]


func _on_p2_mock_selected(idx: int) -> void:
	if idx <= 0 or ctx == null or ctx.mock_accounts == null or _p2_mock_opt == null:
		return
	var acc_idx: int = _p2_mock_opt.get_item_id(idx) - 1
	if acc_idx < 0 or acc_idx >= ctx.mock_accounts.accounts.size():
		return
	var a: Dictionary = ctx.mock_accounts.accounts[acc_idx]
	if edit_p2_id != null:
		edit_p2_id.text = str(a.get("user_id", a.get("account_id", "")))
	if edit_p2_pw != null:
		edit_p2_pw.text = str(a.get("password", "123456"))


func _build_helper_modal() -> void:
	_helper_backdrop = ColorRect.new()
	_helper_backdrop.position = Vector2.ZERO
	_helper_backdrop.size = Vector2(800.0, 600.0)
	_helper_backdrop.color = Color(0.02, 0.08, 0.18, 0.56)
	_helper_backdrop.visible = false
	add_child(_helper_backdrop)

	var dlg := PanelContainer.new()
	dlg.position = Vector2(150.0, 120.0)
	dlg.size = Vector2(500.0, 336.0)
	CAOrigUI.style_dialog_panel(dlg)
	_helper_backdrop.add_child(dlg)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	dlg.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("TÀI KHOẢN TEST OFFLINE & CHƠI NHANH", Callable(self, "close_helper_modal")))

	var inner := PanelContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(inner)
	vb.add_child(inner)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 6)
	inner.add_child(ivb)

	var lbl_mock := CACtrlLabel.new(0, "Chọn nhanh tài khoản ảo P1 (data/mock_accounts.json):")
	CAOrigUI.style_label_body(lbl_mock, 12, Color(0.10, 0.34, 0.72))
	ivb.add_child(lbl_mock)

	_mock_account_opt = OptionButton.new()
	_mock_account_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mock_account_opt.custom_minimum_size = Vector2(0.0, 28.0)
	_mock_account_opt.item_selected.connect(_on_mock_account_selected)
	ivb.add_child(_mock_account_opt)

	_p2_row_box = VBoxContainer.new()
	_p2_row_box.add_theme_constant_override("separation", 4)
	_p2_row_box.visible = false
	ivb.add_child(_p2_row_box)

	var lbl_id2 := CACtrlLabel.new(0, "Chọn nhanh tài khoản ảo P2 (Chế độ 2P cùng máy):")
	CAOrigUI.style_label_body(lbl_id2, 12, Color(0.10, 0.36, 0.78))
	_p2_row_box.add_child(lbl_id2)

	_p2_mock_opt = OptionButton.new()
	_p2_mock_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_p2_mock_opt.custom_minimum_size = Vector2(0.0, 28.0)
	_p2_mock_opt.item_selected.connect(_on_p2_mock_selected)
	_p2_row_box.add_child(_p2_mock_opt)

	_scenario_lbl = CACtrlLabel.new(0, "")
	_scenario_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_scenario_lbl, 11, Color(0.16, 0.42, 0.16))
	ivb.add_child(_scenario_lbl)

	_keymap_lbl = CACtrlLabel.new(0, "")
	_keymap_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_keymap_lbl, 11, Color(0.10, 0.34, 0.64))
	ivb.add_child(_keymap_lbl)

	_save_id_check = CheckBox.new()
	_save_id_check.text = "Lưu tên tài khoản cho lần sau"
	_save_id_check.button_pressed = true
	_save_id_check.add_theme_color_override("font_color", CAOrigUI.COL_TEXT_NAVY)
	ivb.add_child(_save_id_check)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 8)
	vb.add_child(btn_row)

	var btn_apply := CACtrlButton.new(6011)
	btn_apply.bind_sprite(null, [], Vector2.ZERO, "ÁP DỤNG & ĐĂNG NHẬP", Vector2(0.0, 34.0), "gold", false)
	btn_apply.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_apply.pressed.connect(func() -> void:
		close_helper_modal()
		login_requested.emit()
	)
	btn_row.add_child(btn_apply)

	var btn_quick := CACtrlButton.new(6012)
	btn_quick.bind_sprite(null, [], Vector2.ZERO, "CHƠI NGAY OFFLINE", Vector2(170.0, 34.0), "green", false)
	btn_quick.pressed.connect(func() -> void:
		close_helper_modal()
		quick_play_requested.emit()
	)
	btn_row.add_child(btn_quick)
