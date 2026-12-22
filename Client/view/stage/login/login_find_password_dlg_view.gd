# @orig_class: CFindPasswordDlg, CFindItemPasswordDlg, CChangeItemPasswordDlg, CUserPasswordDlg, CUserPasswordWithEventDlg
# @port_phase: P3_1_LOGIN
class_name LoginFindPasswordDlgView
extends CAUIPanel

# Authentic Crazy Arcade Forgot Password Dialog mirroring CFindPasswordDlg (ca_part1.c:468485-468964):
#   - Background: LoginStage/Dlg_LO-PW (auto-sized to sprite & centered in 800x600)
#   - OnDraw Labels centered @ x=76, y=77/104/131 in rgb(119,236,255) with outline rgb(0,86,161)
#   - CUIEdit 6000 @ (137, 77, 245, 12) max=32 (Master/Account ID)
#   - CUIEdit 6001 @ (137, 104, 245, 12) max=32 secret=true (Master Password)
#   - CUIEdit 6002 @ (137, 131, 245, 12) max=12 secret=false (Game ID)
#   - CUIButton 1 (OK) -> Etc/BtOk @ (98, 168), disabled until required input entered
#   - CUIButton 2 (Cancel) -> Etc/BtCancel @ (214, 168)

signal password_recovered(account_id: String, message: String)
signal dialog_closed

const CMD_FIND_OK: int = 2010
const CMD_FIND_CANCEL: int = 2011
const FALLBACK_SIZE: Vector2 = Vector2(400.0, 224.0)

var ctx: AppContext = null
var img_lib: CAImageLib = null
var sim_dlg: FindPasswordDlg = null
var has_bg_sprite: bool = false

var _fallback_frame: PanelContainer = null
var _lbl_master_id: CACtrlLabel = null
var _lbl_master_pw: CACtrlLabel = null
var _lbl_game_id: CACtrlLabel = null

var edit_master_id: CACtrlEdit = null
var edit_master_pw: CACtrlEdit = null
var edit_game_id: CACtrlEdit = null
var btn_ok: CACtrlButton = null
var btn_cancel: CACtrlButton = null

var _result_panel: PanelContainer = null
var _result_lbl: Label = null


func _init() -> void:
	super._init(2000, _centered_pos(FALLBACK_SIZE), FALLBACK_SIZE)
	visible = false
	draw_fallback_frame = false
	sim_dlg = FindPasswordDlg.new()
	_build_ui()
	command_received.connect(_on_command)


static func _centered_pos(sz: Vector2) -> Vector2:
	return ((Vector2(800.0, 600.0) - sz) * 0.5).round()


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	_refresh_sprites()


func open_dialog(prefill_id: String = "") -> void:
	if edit_master_id != null:
		edit_master_id.text = ""
	if edit_master_pw != null:
		edit_master_pw.text = ""
	if edit_game_id != null:
		edit_game_id.text = prefill_id.strip_edges().left(12)
	if _result_panel != null:
		_result_panel.visible = false
	_sync_ok_button_state()
	visible = true
	var target: Vector2 = _centered_pos(size)
	move_spring_to(target, target + Vector2(0.0, -24.0))
	if edit_master_id != null:
		edit_master_id.grab_focus()


func close_dialog() -> void:
	visible = false
	if sim_dlg != null:
		sim_dlg.close()
	dialog_closed.emit()


func _build_ui() -> void:
	# Fallback Boom-styled panel (ONLY visible when LoginStage/Dlg_LO-PW sprite is absent)
	_fallback_frame = PanelContainer.new()
	_fallback_frame.position = Vector2.ZERO
	_fallback_frame.size = FALLBACK_SIZE
	_fallback_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	CAOrigUI.style_dialog_panel(_fallback_frame)
	add_child(_fallback_frame)

	var fb_title := CACtrlLabel.new(0, "TÌM MẬT KHẨU", Vector2(18.0, 14.0))
	fb_title.size = Vector2(FALLBACK_SIZE.x - 36.0, 26.0)
	fb_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(fb_title, 15, Color(1.0, 0.94, 0.56))
	_fallback_frame.add_child(fb_title)

	# Original OnDraw labels centered around x=76 (ca_part1.c:468778-468846)
	_lbl_master_id = _make_orig_label("Tài khoản gốc", 77.0)
	_lbl_master_pw = _make_orig_label("Mật khẩu gốc", 104.0)
	_lbl_game_id = _make_orig_label("Tên ID Game", 131.0)
	add_child(_lbl_master_id)
	add_child(_lbl_master_pw)
	add_child(_lbl_game_id)

	# Original CUIEdit controls (sub_63F685 ca_part1.c:468897-468933)
	edit_master_id = CACtrlEdit.new(6000, 32, false)
	edit_master_id.set_orig_rect(137.0, 77.0, 245.0, 12.0)
	edit_master_id.text_changed.connect(func(_t: String) -> void: _sync_ok_button_state())
	edit_master_id.text_submitted.connect(func(_t: String) -> void: _submit_recovery())
	edit_master_id.nav_prev_requested.connect(func(_s: CACtrlEdit) -> void:
		if edit_game_id != null:
			edit_game_id.grab_focus()
	)
	edit_master_id.nav_next_requested.connect(func(_s: CACtrlEdit) -> void:
		if edit_master_pw != null:
			edit_master_pw.grab_focus()
	)
	register_ctrl(6000, edit_master_id)

	edit_master_pw = CACtrlEdit.new(6001, 32, true)
	edit_master_pw.set_orig_rect(137.0, 104.0, 245.0, 12.0)
	edit_master_pw.text_changed.connect(func(_t: String) -> void: _sync_ok_button_state())
	edit_master_pw.text_submitted.connect(func(_t: String) -> void: _submit_recovery())
	edit_master_pw.nav_prev_requested.connect(func(_s: CACtrlEdit) -> void:
		if edit_master_id != null:
			edit_master_id.grab_focus()
	)
	edit_master_pw.nav_next_requested.connect(func(_s: CACtrlEdit) -> void:
		if edit_game_id != null:
			edit_game_id.grab_focus()
	)
	register_ctrl(6001, edit_master_pw)

	edit_game_id = CACtrlEdit.new(6002, 12, false)
	edit_game_id.set_orig_rect(137.0, 131.0, 245.0, 12.0)
	edit_game_id.text_changed.connect(func(_t: String) -> void: _sync_ok_button_state())
	edit_game_id.text_submitted.connect(func(_t: String) -> void: _submit_recovery())
	edit_game_id.nav_prev_requested.connect(func(_s: CACtrlEdit) -> void:
		if edit_master_pw != null:
			edit_master_pw.grab_focus()
	)
	edit_game_id.nav_next_requested.connect(func(_s: CACtrlEdit) -> void:
		if edit_master_id != null:
			edit_master_id.grab_focus()
	)
	register_ctrl(6002, edit_game_id)

	# Original CUIButton controls: Etc/BtOk @ (98, 168) and Etc/BtCancel @ (214, 168)
	btn_ok = CACtrlButton.new(CMD_FIND_OK, Vector2(98.0, 168.0))
	btn_ok.bind_sprite(null, [], Vector2(98.0, 168.0), "Đồng ý", Vector2(96.0, 28.0), "gold", true)
	btn_ok.enable_btn(false)
	register_ctrl(CMD_FIND_OK, btn_ok)

	btn_cancel = CACtrlButton.new(CMD_FIND_CANCEL, Vector2(214.0, 168.0))
	btn_cancel.bind_sprite(null, [], Vector2(214.0, 168.0), "Hủy bỏ", Vector2(96.0, 28.0), "blue", true)
	register_ctrl(CMD_FIND_CANCEL, btn_cancel)

	# Subtle result/feedback toast right below dialog artwork (never overlaps Dlg_LO-PW)
	_result_panel = PanelContainer.new()
	_result_panel.position = Vector2(0.0, FALLBACK_SIZE.y + 6.0)
	_result_panel.size = Vector2(FALLBACK_SIZE.x, 38.0)
	_result_panel.visible = false
	_result_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_result_panel.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.05, 0.16, 0.36, 0.92), Color(0.54, 0.86, 1.0), 8, 2, 10, 4, 3))
	add_child(_result_panel)

	_result_lbl = CACtrlLabel.new(0, "")
	_result_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_result_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_result_lbl, 11, Color(0.92, 0.98, 1.0))
	_result_panel.add_child(_result_lbl)

	_apply_edit_styles(false)


func _make_orig_label(txt: String, y: float) -> CACtrlLabel:
	var lbl := CACtrlLabel.new(0, txt, Vector2(14.0, y - 3.0))
	lbl.size = Vector2(124.0, 18.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", Color8(119, 236, 255))
	lbl.add_theme_color_override("font_outline_color", Color8(0, 86, 161))
	lbl.add_theme_constant_override("outline_size", 3)
	return lbl


func _refresh_sprites() -> void:
	has_bg_sprite = false
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates([
			"LoginStage/Dlg_LO-PW",
		])
		if bg != null and bg.is_valid():
			set_bg_image(bg, true)
			has_bg_sprite = true

	if not has_bg_sprite:
		set_bg_image(null, false)
		orig_size = FALLBACK_SIZE
		size = FALLBACK_SIZE

	var centered: Vector2 = _centered_pos(size)
	set_orig_pos(centered.x, centered.y)

	if _fallback_frame != null:
		_fallback_frame.visible = not has_bg_sprite
		_fallback_frame.size = size
	if _result_panel != null:
		_result_panel.position = Vector2(0.0, size.y + 6.0)
		_result_panel.size = Vector2(size.x, 38.0)

	_apply_edit_styles(has_bg_sprite)

	if btn_ok != null:
		CAUISkinRegistry.bind_button(btn_ok, img_lib, "common_ok", "Đồng ý", Vector2(96.0, 28.0), "gold", true)
	if btn_cancel != null:
		CAUISkinRegistry.bind_button(btn_cancel, img_lib, "common_cancel", "Hủy bỏ", Vector2(96.0, 28.0), "blue", true)
	_sync_ok_button_state()


func _apply_edit_styles(transparent_over_sprite: bool) -> void:
	for ed: CACtrlEdit in [edit_master_id, edit_master_pw, edit_game_id]:
		if ed != null:
			ed.apply_orig_style(transparent_over_sprite, 9)
			ed.add_theme_color_override("font_color", Color8(0, 58, 115))


func _sync_ok_button_state() -> void:
	if btn_ok == null:
		return
	var mid: String = edit_master_id.text.strip_edges() if edit_master_id != null else ""
	var gid: String = edit_game_id.text.strip_edges() if edit_game_id != null else ""
	btn_ok.enable_btn(not gid.is_empty() or not mid.is_empty())


func _set_result(msg: String, col: Color) -> void:
	if _result_lbl != null:
		_result_lbl.text = msg
		_result_lbl.add_theme_color_override("font_color", col)
	if _result_panel != null:
		_result_panel.visible = not msg.is_empty()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode == KEY_ESCAPE:
			close_dialog()
			get_viewport().set_input_as_handled()


func _on_command(cid: int) -> void:
	if cid == CMD_FIND_CANCEL:
		close_dialog()
	elif cid == CMD_FIND_OK:
		_submit_recovery()


func _find_matching_account(gid: String, mid: String, mpw: String) -> Dictionary:
	if ctx == null or ctx.mock_accounts == null:
		return {}
	var targets: Array[String] = []
	if not gid.is_empty():
		targets.append(gid.to_lower())
	if not mid.is_empty():
		targets.append(mid.to_lower())
	for acc: Dictionary in ctx.mock_accounts.accounts:
		var aid: String = str(acc.get("user_id", acc.get("account_id", ""))).to_lower()
		var mail: String = str(acc.get("email_id", "")).to_lower()
		var nick: String = str(acc.get("nickname", "")).to_lower()
		for t: String in targets:
			if t == aid or (not mail.is_empty() and t == mail) or (not nick.is_empty() and t == nick):
				# If master password entered, allow matching account password (or accept when left blank offline)
				var acc_pw: String = str(acc.get("password", ""))
				if not mpw.is_empty() and mpw != acc_pw and mid.is_empty():
					continue
				return acc
	return {}


func _submit_recovery() -> void:
	var mid: String = edit_master_id.text.strip_edges() if edit_master_id != null else ""
	var mpw: String = edit_master_pw.text if edit_master_pw != null else ""
	var gid: String = edit_game_id.text.strip_edges() if edit_game_id != null else ""

	var lookup_key: String = gid if not gid.is_empty() else mid
	if lookup_key.is_empty():
		_set_result("Vui lòng nhập Tên ID Game hoặc Tài khoản gốc.", Color(1.0, 0.72, 0.66))
		return

	var acc: Dictionary = _find_matching_account(gid, mid, mpw)
	if not acc.is_empty():
		var aid: String = str(acc.get("user_id", acc.get("account_id", lookup_key)))
		var cur_pw: String = str(acc.get("password", "123456"))
		var mail: String = str(acc.get("email_id", aid + "@boomvn.local"))
		if sim_dlg != null:
			sim_dlg.submit_recovery(aid, mail if mail.contains("@") else (aid + "@boomvn.local"))
		var msg_found: String = "Mật khẩu của ID '%s' là: %s" % [aid, cur_pw]
		_set_result(msg_found, Color(0.68, 1.0, 0.74))
		password_recovered.emit(aid, msg_found)
		return

	_set_result("Không tìm thấy tài khoản '%s'. (Tài khoản mẫu: test01..test10, MK: 123456)" % lookup_key, Color(1.0, 0.72, 0.66))
