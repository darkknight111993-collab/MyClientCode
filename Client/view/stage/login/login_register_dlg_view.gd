# @orig_class: CNewUserDlg, CNexonClubRegDlg, CCmdStageInduceNexonIDConvert, CRegisterItemDlg, CRegisterMagicBookDlg
# @port_phase: P3_1_LOGIN
class_name LoginRegisterDlgView
extends CAUIPanel

# Authentic Crazy Arcade New Account Registration Dialog mirroring CNewUserDlg (ca_part1.c:469113-470136):
#   - Account ID + Duplicate Check button
#   - Password + Confirm Password
#   - Display Nickname + Email / Recovery Hint
#   - Agreement checkbox + Confirm / Cancel buttons (registers live local account into ctx.mock_accounts)

signal account_registered(account_id: String, password: String)
signal dialog_closed

const CMD_CHECK_ID: int = 2101
const CMD_REGISTER_OK: int = 2102
const CMD_REGISTER_CANCEL: int = 2103

var ctx: AppContext = null
var img_lib: CAImageLib = null

var edit_id: CACtrlEdit = null
var edit_pw: CACtrlEdit = null
var edit_pw_confirm: CACtrlEdit = null
var edit_nickname: CACtrlEdit = null
var edit_email: CACtrlEdit = null
var chk_agree: CACtrlToggle = null
var btn_check_id: CACtrlButton = null
var btn_ok: CACtrlButton = null
var btn_cancel: CACtrlButton = null
var _status_lbl: Label = null
var _id_checked_ok: bool = false


func _init() -> void:
	super._init(2100, Vector2(180.0, 96.0), Vector2(440.0, 392.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	_refresh_sprites()
	if img_lib != null:
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_CHECK_ID: "login_check",
			CMD_REGISTER_OK: "login_ok",
			CMD_REGISTER_CANCEL: "login_cancel",
		})


func open_dialog() -> void:
	_id_checked_ok = false
	if edit_id != null:
		edit_id.text = ""
	if edit_pw != null:
		edit_pw.text = ""
	if edit_pw_confirm != null:
		edit_pw_confirm.text = ""
	if edit_nickname != null:
		edit_nickname.text = ""
	if edit_email != null:
		edit_email.text = ""
	if chk_agree != null:
		chk_agree.set_checked(true, false)
	_set_status("Nhập thông tin để tạo tài khoản chơi cục bộ mới.", Color(0.14, 0.36, 0.68))
	visible = true
	move_spring_to(Vector2(180.0, 96.0), Vector2(180.0, 68.0))
	if edit_id != null:
		edit_id.grab_focus()


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _build_ui() -> void:
	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(frame)
	add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("ĐĂNG KÝ TÀI KHOẢN MỚI (CNewUserDlg)", Callable(self, "close_dialog")))

	var inner := PanelContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(inner)
	vb.add_child(inner)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 7)
	inner.add_child(ivb)

	# Row 1: Account ID + Check button
	var r_id := HBoxContainer.new()
	r_id.add_theme_constant_override("separation", 6)
	ivb.add_child(r_id)
	r_id.add_child(_make_field_label("Tên đăng nhập:"))
	edit_id = CACtrlEdit.new(2110, 20, false)
	edit_id.placeholder_text = "vd: player01 (4-20 ký tự)"
	edit_id.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edit_id.custom_minimum_size = Vector2(0.0, 28.0)
	edit_id.apply_orig_style(false, 12)
	edit_id.text_changed.connect(func(_t: String) -> void: _id_checked_ok = false)
	r_id.add_child(edit_id)

	btn_check_id = CACtrlButton.new(CMD_CHECK_ID, Vector2.ZERO)
	btn_check_id.bind_sprite(null, [], Vector2.ZERO, "Kiểm tra", Vector2(82.0, 28.0), "blue", false)
	btn_check_id.command_triggered.connect(_on_command)
	r_id.add_child(btn_check_id)

	# Row 2: Password
	edit_pw = _add_form_row(ivb, "Mật khẩu:", 2111, "Tối thiểu 4 ký tự", true)
	# Row 3: Confirm Password
	edit_pw_confirm = _add_form_row(ivb, "Nhập lại MK:", 2112, "Nhập lại mật khẩu", true)
	# Row 4: Nickname
	edit_nickname = _add_form_row(ivb, "Tên nhân vật:", 2113, "Tên hiển thị trong game", false)
	# Row 5: Email / Recovery hint
	edit_email = _add_form_row(ivb, "Email khôi phục:", 2114, "Dùng khi quên mật khẩu", false)

	chk_agree = CACtrlToggle.new(2115, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "Tôi đồng ý với điều khoản trò chơi Boom Online", true)
	ivb.add_child(chk_agree)

	_status_lbl = Label.new()
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_status_lbl, 11, Color(0.14, 0.36, 0.68))
	ivb.add_child(_status_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 12)
	vb.add_child(btn_row)

	btn_ok = CACtrlButton.new(CMD_REGISTER_OK, Vector2.ZERO)
	btn_ok.bind_sprite(null, [], Vector2.ZERO, "TẠO TÀI KHOẢN", Vector2(150.0, 32.0), "gold", false)
	btn_ok.command_triggered.connect(_on_command)
	btn_row.add_child(btn_ok)

	btn_cancel = CACtrlButton.new(CMD_REGISTER_CANCEL, Vector2.ZERO)
	btn_cancel.bind_sprite(null, [], Vector2.ZERO, "HỦY BỎ", Vector2(110.0, 32.0), "red", false)
	btn_cancel.command_triggered.connect(_on_command)
	btn_row.add_child(btn_cancel)


func _make_field_label(txt: String) -> Label:
	var l := Label.new()
	l.text = txt
	l.custom_minimum_size = Vector2(108.0, 0.0)
	CAOrigUI.style_label_body(l, 12, CAOrigUI.COL_TEXT_NAVY)
	return l


func _add_form_row(parent: VBoxContainer, lbl_txt: String, cid: int, ph: String, is_secret: bool) -> CACtrlEdit:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)
	row.add_child(_make_field_label(lbl_txt))
	var ed := CACtrlEdit.new(cid, 32, is_secret)
	ed.placeholder_text = ph
	ed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ed.custom_minimum_size = Vector2(0.0, 28.0)
	ed.apply_orig_style(false, 12)
	row.add_child(ed)
	return ed


func _refresh_sprites() -> void:
	if img_lib == null:
		return
	var bg: CAImageResource = img_lib.load_sprite_candidates([
		"LoginStage/Dlg_LO-NewID",
		"LoginStage/Dlg_LO-NewIDNxid",
		"LoginStage/Dlg_LogNewId",
	])
	if bg != null and bg.is_valid():
		set_bg_image(bg)


func _set_status(msg: String, col: Color) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
		_status_lbl.add_theme_color_override("font_color", col)


func _account_exists(aid: String) -> bool:
	if ctx == null or ctx.mock_accounts == null:
		return false
	var target: String = aid.to_lower()
	for acc: Dictionary in ctx.mock_accounts.accounts:
		if str(acc.get("account_id", "")).to_lower() == target:
			return true
	return false


func _on_command(cid: int) -> void:
	if cid == CMD_REGISTER_CANCEL:
		close_dialog()
	elif cid == CMD_CHECK_ID:
		var aid: String = edit_id.text.strip_edges() if edit_id != null else ""
		if aid.length() < 4:
			_set_status("Tên đăng nhập phải có ít nhất 4 ký tự.", Color(0.82, 0.16, 0.14))
			return
		if _account_exists(aid):
			_id_checked_ok = false
			_set_status("Tài khoản '%s' đã tồn tại. Hãy chọn tên khác." % aid, Color(0.82, 0.16, 0.14))
		else:
			_id_checked_ok = true
			_set_status("Tên tài khoản '%s' hợp lệ, có thể đăng ký!" % aid, Color(0.10, 0.56, 0.18))
	elif cid == CMD_REGISTER_OK:
		_submit_register()


func _submit_register() -> void:
	var aid: String = edit_id.text.strip_edges() if edit_id != null else ""
	var pw: String = edit_pw.text if edit_pw != null else ""
	var pw2: String = edit_pw_confirm.text if edit_pw_confirm != null else ""
	var nick: String = edit_nickname.text.strip_edges() if edit_nickname != null else ""
	var mail: String = edit_email.text.strip_edges() if edit_email != null else ""

	if aid.length() < 4:
		_set_status("Tên đăng nhập phải có ít nhất 4 ký tự.", Color(0.82, 0.16, 0.14))
		return
	if _account_exists(aid):
		_set_status("Tài khoản '%s' đã tồn tại." % aid, Color(0.82, 0.16, 0.14))
		return
	if pw.length() < 4:
		_set_status("Mật khẩu phải có ít nhất 4 ký tự.", Color(0.82, 0.16, 0.14))
		return
	if pw != pw2:
		_set_status("Mật khẩu nhập lại không khớp.", Color(0.82, 0.16, 0.14))
		return
	if chk_agree != null and not chk_agree.checked:
		_set_status("Vui lòng đồng ý với điều khoản trò chơi.", Color(0.82, 0.16, 0.14))
		return
	if nick.is_empty():
		nick = aid

	if ctx != null and ctx.mock_accounts != null:
		var new_acc: Dictionary = {
			"account_id": aid,
			"password": pw,
			"nickname": nick,
			"email": mail,
			"role": "PLAYER",
			"banned": false,
			"test_scenario": "Tài khoản vừa đăng ký mới",
			"profile": {
				"level": 1,
				"exp": 0,
				"lucci": 5000,
				"cash": 500,
				"wins": 0,
				"losses": 0,
				"draws": 0,
				"preferred_char": 0,
			},
		}
		ctx.mock_accounts.accounts.append(new_acc)

	close_dialog()
	account_registered.emit(aid, pw)
