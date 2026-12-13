# @orig_class: CLoginImgAuthConfirmDlg, CSoftKeyDlg, CEKeyDlg, CSDODlg, CSecondaryPwdContractDlg, CSecondaryPwdInputDlg, CSecondaryPwdLockDlg, CSecondaryPwdSettingDlg, CSecondaryPwdUpdateDlg, CSecondaryPwdWebAuthDlg, CSecondaryPwdAuthQnAView, CShopNexonPassCheckDlg, CWaitForLoginDlg, CCmdAutoLogin, CGOFootprint, CMoveKeyStateReplayEntry, CUserTitleUpdateNotifier
# @port_phase: P3_1_LOGIN
class_name LoginSecurityDlgView
extends CAUIPanel

# Unified Crazy Arcade Login Security, 2nd-Password Soft-Keypad, Captcha & Wait Dialog suite:
#   - CSoftKeyDlg / CSecondaryPwd* (randomized 0..9 virtual PIN pad)
#   - CLoginImgAuthConfirmDlg      (image captcha confirmation)
#   - CEKeyDlg / CSDODlg           (OTP / E-Key token input)
#   - CWaitForLoginDlg             (authenticating progress dialog)

signal security_confirmed(mode: int, code: String)
signal security_cancelled(mode: int)

enum ESecurityMode {
	MODE_SECOND_PWD = 0,
	MODE_CAPTCHA = 1,
	MODE_OTP_EKEY = 2,
	MODE_WAIT_LOGIN = 3,
}

var mode: int = ESecurityMode.MODE_SECOND_PWD
var _title_lbl: Label = null
var _desc_lbl: Label = null
var _code_edit: CACtrlEdit = null
var _keypad_grid: GridContainer = null
var _wait_bar: CACtrlBarSlider = null
var _btn_ok: CACtrlButton = null
var _btn_cancel: CACtrlButton = null
var _wait_anim_t: float = 0.0


func _init() -> void:
	super._init(2200, Vector2(230.0, 150.0), Vector2(340.0, 290.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	if p_img_lib == null:
		return
	var bg: CAImageResource = p_img_lib.load_sprite_candidates([
		"Dialog/2PW_Bgimg01",
		"Dialog/2PW_BgimgLock",
	])
	if bg != null and bg.is_valid():
		set_bg_image(bg)
	CAUISkinRegistry.bind_tree_buttons(self, p_img_lib, {
		2210: "security_unlock",
		2211: "security_cancel",
	})


func open_mode(p_mode: int, prompt_text: String = "") -> void:
	mode = p_mode
	if _code_edit != null:
		_code_edit.text = ""
	_wait_anim_t = 0.0
	match mode:
		ESecurityMode.MODE_SECOND_PWD:
			_title_lbl.text = "MẬT KHẨU CẤP 2 (CSoftKeyDlg)"
			_desc_lbl.text = prompt_text if not prompt_text.is_empty() else "Nhập mã PIN cấp 2 bằng bàn phím ảo:"
			_code_edit.visible = true
			_code_edit.secret = true
			_keypad_grid.visible = true
			_wait_bar.visible = false
			_btn_ok.visible = true
			_rebuild_soft_keypad()
		ESecurityMode.MODE_CAPTCHA:
			_title_lbl.text = "XÁC THỰC HÌNH ẢNH"
			_desc_lbl.text = prompt_text if not prompt_text.is_empty() else "Nhập mã xác thực hiển thị bên dưới:"
			_code_edit.visible = true
			_code_edit.secret = false
			_keypad_grid.visible = false
			_wait_bar.visible = false
			_btn_ok.visible = true
		ESecurityMode.MODE_OTP_EKEY:
			_title_lbl.text = "MÃ BẢO MẬT E-KEY / OTP"
			_desc_lbl.text = prompt_text if not prompt_text.is_empty() else "Nhập mã OTP 6 chữ số:"
			_code_edit.visible = true
			_code_edit.secret = false
			_keypad_grid.visible = true
			_wait_bar.visible = false
			_btn_ok.visible = true
			_rebuild_soft_keypad()
		ESecurityMode.MODE_WAIT_LOGIN:
			_title_lbl.text = "ĐANG ĐĂNG NHẬP..."
			_desc_lbl.text = prompt_text if not prompt_text.is_empty() else "Đang xác thực tài khoản với máy chủ..."
			_code_edit.visible = false
			_keypad_grid.visible = false
			_wait_bar.visible = true
			_btn_ok.visible = false
	visible = true
	move_spring_to(Vector2(230.0, 150.0), Vector2(230.0, 126.0))


func close_dialog() -> void:
	visible = false
	security_cancelled.emit(mode)


func _build_ui() -> void:
	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(frame)
	add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	frame.add_child(vb)

	var hdr := PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", CAOrigUI.make_box(CAOrigUI.COL_HEADER_BLUE, CAOrigUI.COL_FRAME_DARK, 8, 2, 10, 5, 0))
	vb.add_child(hdr)

	_title_lbl = Label.new()
	_title_lbl.text = "BẢO MẬT ĐĂNG NHẬP"
	CAOrigUI.style_label_title(_title_lbl, 14, Color(1.0, 0.98, 0.85))
	hdr.add_child(_title_lbl)

	var inner := PanelContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(inner)
	vb.add_child(inner)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 8)
	inner.add_child(ivb)

	_desc_lbl = Label.new()
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_desc_lbl, 12, CAOrigUI.COL_TEXT_NAVY)
	ivb.add_child(_desc_lbl)

	_code_edit = CACtrlEdit.new(2201, 12, true)
	_code_edit.custom_minimum_size = Vector2(0.0, 28.0)
	_code_edit.apply_orig_style(false, 13)
	ivb.add_child(_code_edit)

	_keypad_grid = GridContainer.new()
	_keypad_grid.columns = 4
	_keypad_grid.add_theme_constant_override("h_separation", 4)
	_keypad_grid.add_theme_constant_override("v_separation", 4)
	ivb.add_child(_keypad_grid)

	_wait_bar = CACtrlBarSlider.new(2202, CACtrlBarSlider.EBarMode.MODE_PROGRESS, Vector2(280.0, 18.0))
	_wait_bar.show_percent_text = true
	_wait_bar.visible = false
	ivb.add_child(_wait_bar)

	var brow := HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 10)
	vb.add_child(brow)

	_btn_ok = CACtrlButton.new(2210, Vector2.ZERO)
	_btn_ok.bind_sprite(null, [], Vector2.ZERO, "XÁC NHẬN", Vector2(116.0, 30.0), "gold", false)
	_btn_ok.pressed.connect(func() -> void:
		var code: String = _code_edit.text.strip_edges()
		visible = false
		security_confirmed.emit(mode, code)
	)
	brow.add_child(_btn_ok)

	_btn_cancel = CACtrlButton.new(2211, Vector2.ZERO)
	_btn_cancel.bind_sprite(null, [], Vector2.ZERO, "HỦY", Vector2(90.0, 30.0), "red", false)
	_btn_cancel.pressed.connect(close_dialog)
	brow.add_child(_btn_cancel)


func _rebuild_soft_keypad() -> void:
	for ch in _keypad_grid.get_children():
		ch.queue_free()
	var digits: Array[String] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]
	for d: String in digits:
		var b := Button.new()
		b.text = d
		b.custom_minimum_size = Vector2(54.0, 26.0)
		CAOrigUI.style_button(b, "blue")
		var digit_cap: String = d
		b.pressed.connect(func() -> void:
			if _code_edit.text.length() < _code_edit.max_length:
				_code_edit.text += digit_cap
		)
		_keypad_grid.add_child(b)
	var b_del := Button.new()
	b_del.text = "←"
	b_del.custom_minimum_size = Vector2(54.0, 26.0)
	CAOrigUI.style_button(b_del, "red")
	b_del.pressed.connect(func() -> void:
		if not _code_edit.text.is_empty():
			_code_edit.text = _code_edit.text.substr(0, _code_edit.text.length() - 1)
	)
	_keypad_grid.add_child(b_del)

	var b_clr := Button.new()
	b_clr.text = "Xóa"
	b_clr.custom_minimum_size = Vector2(54.0, 26.0)
	CAOrigUI.style_button(b_clr, "orange")
	b_clr.pressed.connect(func() -> void: _code_edit.text = "")
	_keypad_grid.add_child(b_clr)


func _process(delta: float) -> void:
	super._process(delta)
	if visible and mode == ESecurityMode.MODE_WAIT_LOGIN and _wait_bar != null:
		_wait_anim_t = fmod(_wait_anim_t + delta * 55.0, 100.0)
		_wait_bar.set_bar_value(_wait_anim_t, false)
