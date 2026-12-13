# @orig_class: CFindPasswordDlg, CFindItemPasswordDlg, CChangeItemPasswordDlg, CUserPasswordDlg, CUserPasswordWithEventDlg
# @port_phase: P3_1_LOGIN
class_name LoginFindPasswordDlgView
extends CAUIPanel

# Authentic Crazy Arcade Forgot Password / Password Recovery Dialog mirroring CFindPasswordDlg (ca_part1.c:468491-468681):
#   - 3 input fields: Account ID, Registered Email / Nickname, New Password (optional reset)
#   - 2 action buttons: Confirm (ID 2010) & Cancel (ID 2011)
#   - Bridges Client/sim/ui/find_password_dlg.gd & updates local mock accounts cleanly.

signal password_recovered(account_id: String, message: String)
signal dialog_closed

const CMD_FIND_OK: int = 2010
const CMD_FIND_CANCEL: int = 2011

var ctx: AppContext = null
var img_lib: CAImageLib = null
var sim_dlg: FindPasswordDlg = null

var edit_id: CACtrlEdit = null
var edit_verify: CACtrlEdit = null
var edit_new_pw: CACtrlEdit = null
var btn_ok: CACtrlButton = null
var btn_cancel: CACtrlButton = null
var _result_lbl: Label = null


func _init() -> void:
	super._init(2000, Vector2(195.0, 140.0), Vector2(410.0, 300.0))
	visible = false
	draw_fallback_frame = false
	sim_dlg = FindPasswordDlg.new()
	_build_ui()
	command_received.connect(_on_command)


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	if img_lib != null:
		var bg: CAImageResource = img_lib.load_sprite_candidates([
			"LoginStage/Dlg_LO-PW",
			"Dialog/Dlg_LO-PwCheck",
			"LoginStage/Dlg_LogFindPw",
		])
		if bg != null and bg.is_valid():
			set_bg_image(bg)
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			CMD_FIND_OK: "login_ok",
			CMD_FIND_CANCEL: "login_cancel",
		})


func open_dialog(prefill_id: String = "") -> void:
	if edit_id != null:
		edit_id.text = prefill_id
	if edit_verify != null:
		edit_verify.text = ""
	if edit_new_pw != null:
		edit_new_pw.text = ""
	_set_result("Nhập Tên đăng nhập để tra cứu hoặc đặt lại mật khẩu.", Color(0.12, 0.34, 0.66))
	visible = true
	move_spring_to(Vector2(195.0, 140.0), Vector2(195.0, 114.0))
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

	vb.add_child(CAOrigUI.make_dialog_header("QUÊN MẬT KHẨU (CFindPasswordDlg)", Callable(self, "close_dialog")))

	var inner := PanelContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(inner)
	vb.add_child(inner)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 8)
	inner.add_child(ivb)

	edit_id = _add_row(ivb, "Tên tài khoản:", 2012, "vd: test01", false)
	edit_verify = _add_row(ivb, "Email / Tên NV:", 2013, "Tùy chọn xác minh", false)
	edit_new_pw = _add_row(ivb, "Mật khẩu mới:", 2014, "Để trống nếu chỉ xem lại MK", true)

	_result_lbl = Label.new()
	_result_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_result_lbl, 11, Color(0.12, 0.34, 0.66))
	ivb.add_child(_result_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 12)
	vb.add_child(btn_row)

	btn_ok = CACtrlButton.new(CMD_FIND_OK, Vector2.ZERO)
	btn_ok.bind_sprite(null, [], Vector2.ZERO, "XÁC NHẬN", Vector2(130.0, 32.0), "gold", false)
	btn_ok.command_triggered.connect(_on_command)
	btn_row.add_child(btn_ok)

	btn_cancel = CACtrlButton.new(CMD_FIND_CANCEL, Vector2.ZERO)
	btn_cancel.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(104.0, 32.0), "blue", false)
	btn_cancel.command_triggered.connect(_on_command)
	btn_row.add_child(btn_cancel)


func _add_row(parent: VBoxContainer, lbl_txt: String, cid: int, ph: String, is_secret: bool) -> CACtrlEdit:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)
	var l := Label.new()
	l.text = lbl_txt
	l.custom_minimum_size = Vector2(104.0, 0.0)
	CAOrigUI.style_label_body(l, 12, CAOrigUI.COL_TEXT_NAVY)
	row.add_child(l)
	var ed := CACtrlEdit.new(cid, 32, is_secret)
	ed.placeholder_text = ph
	ed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ed.custom_minimum_size = Vector2(0.0, 28.0)
	ed.apply_orig_style(false, 12)
	row.add_child(ed)
	return ed


func _set_result(msg: String, col: Color) -> void:
	if _result_lbl != null:
		_result_lbl.text = msg
		_result_lbl.add_theme_color_override("font_color", col)


func _on_command(cid: int) -> void:
	if cid == CMD_FIND_CANCEL:
		close_dialog()
	elif cid == CMD_FIND_OK:
		_submit_recovery()


func _submit_recovery() -> void:
	var aid: String = edit_id.text.strip_edges() if edit_id != null else ""
	var verify_str: String = edit_verify.text.strip_edges() if edit_verify != null else ""
	var new_pw: String = edit_new_pw.text if edit_new_pw != null else ""

	if aid.is_empty():
		_set_result("Vui lòng nhập Tên tài khoản cần tìm mật khẩu.", Color(0.82, 0.16, 0.14))
		return

	if ctx != null and ctx.mock_accounts != null:
		for acc: Dictionary in ctx.mock_accounts.accounts:
			if str(acc.get("account_id", "")).to_lower() == aid.to_lower():
				if not new_pw.is_empty():
					if new_pw.length() < 4:
						_set_result("Mật khẩu mới phải có ít nhất 4 ký tự.", Color(0.82, 0.16, 0.14))
						return
					acc["password"] = new_pw
					var msg_reset: String = "Đã đặt lại mật khẩu cho '%s' thành công!" % str(acc.get("account_id", aid))
					_set_result(msg_reset, Color(0.10, 0.56, 0.18))
					password_recovered.emit(str(acc.get("account_id", aid)), msg_reset)
					return
				var cur_pw: String = str(acc.get("password", "123456"))
				var hint_nick: String = str(acc.get("nickname", aid))
				var msg_found: String = "Tài khoản %s (%s) — Mật khẩu hiện tại: %s" % [str(acc.get("account_id", aid)), hint_nick, cur_pw]
				_set_result(msg_found, Color(0.10, 0.52, 0.18))
				password_recovered.emit(str(acc.get("account_id", aid)), msg_found)
				return

	var _unused_v: String = verify_str
	_set_result("Không tìm thấy tài khoản '%s'. (Tài khoản mẫu có sẵn: test01..test10, MK: 123456)" % aid, Color(0.82, 0.16, 0.14))
