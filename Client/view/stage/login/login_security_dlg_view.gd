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

var img_lib: CAImageLib = null
var mode: int = ESecurityMode.MODE_SECOND_PWD
var _has_orig_bg: bool = false
var _frame: PanelContainer = null
var _inner: PanelContainer = null
var _sec_img: CACtrlImage = null
var _title_lbl: CACtrlLabel = null
var _desc_lbl: CACtrlLabel = null
var _code_edit: CACtrlEdit = null
var _keypad_grid: GridContainer = null
var _wait_bar: CACtrlBarSlider = null
var _btn_ok: CACtrlButton = null
var _btn_cancel: CACtrlButton = null
var _wait_anim_t: float = 0.0


func _init() -> void:
	super._init(2200, Vector2(230.0, 140.0), Vector2(340.0, 310.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	img_lib = p_img_lib
	_has_orig_bg = false
	if img_lib != null:
		_has_orig_bg = apply_dialog_bg_skin(img_lib, "security_2pw")
		if not _has_orig_bg:
			var bg: CAImageResource = img_lib.load_sprite_candidates([
				"Dialog/2PW_Bgimg01",
				"Dialog/2PW_BgimgLock",
			])
			if bg != null and bg.is_valid():
				set_bg_image(bg)
				_has_orig_bg = true
		CAUISkinRegistry.bind_tree_buttons(self, img_lib, {
			2210: "security_unlock",
			2211: "security_cancel",
		})
		if _sec_img != null:
			_sec_img.bind_sprite(img_lib, ["Dialog/2PW_img01", "NoticeImg/Notice2PW"], Vector2.ZERO, false, Vector2(36.0, 36.0), false)
	if _frame != null:
		if _has_orig_bg:
			_frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		else:
			CAOrigUI.style_dialog_panel(_frame)
	if _inner != null:
		if _has_orig_bg:
			_inner.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.95, 0.98, 1.0, 0.80), Color(0.56, 0.78, 0.96, 0.90), 8, 1, 8, 8, 0))
		else:
			CAOrigUI.style_inner_panel(_inner)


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
	move_spring_to(Vector2(230.0, 140.0), Vector2(230.0, 118.0))


func close_dialog() -> void:
	visible = false
	security_cancelled.emit(mode)


func _build_ui() -> void:
	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_frame)
	add_child(_frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_frame.add_child(vb)

	var hdr := PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", CAOrigUI.make_box(CAOrigUI.COL_HEADER_BLUE, CAOrigUI.COL_FRAME_DARK, 8, 2, 10, 5, 0))
	vb.add_child(hdr)

	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 6)
	hdr.add_child(hrow)

	_sec_img = CACtrlImage.new(2205, Vector2.ZERO, Vector2(24.0, 24.0))
	_sec_img.custom_minimum_size = Vector2(24.0, 24.0)
	_sec_img.fallback_fill = Color(1.0, 0.84, 0.24, 0.30)
	_sec_img.fallback_border = Color(1.0, 0.90, 0.42, 0.70)
	hrow.add_child(_sec_img)

	_title_lbl = CACtrlLabel.new(2206, "BẢO MẬT ĐĂNG NHẬP")
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.apply_title_style(14, Color(1.0, 0.98, 0.85))
	hrow.add_child(_title_lbl)

	_inner = PanelContainer.new()
	_inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_inner)
	vb.add_child(_inner)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 8)
	_inner.add_child(ivb)

	_desc_lbl = CACtrlLabel.new(2207, "")
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_lbl.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
	ivb.add_child(_desc_lbl)

	_code_edit = CACtrlEdit.new(2201, 12, true)
	_code_edit.custom_minimum_size = Vector2(0.0, 22.0)
	_code_edit.apply_orig_style(false, 11)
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
	for idx in range(digits.size()):
		var d: String = digits[idx]
		var b := CACtrlButton.new(2220 + idx, Vector2.ZERO)
		b.bind_sprite(img_lib, ["Dialog/2PW_Bt%s" % d], Vector2.ZERO, d, Vector2(54.0, 26.0), "blue", false)
		var digit_cap: String = d
		b.pressed.connect(func() -> void:
			if _code_edit.text.length() < _code_edit.max_length:
				_code_edit.text += digit_cap
		)
		_keypad_grid.add_child(b)
	var b_del := CACtrlButton.new(2231, Vector2.ZERO)
	b_del.bind_sprite(img_lib, ["Dialog/2PW_Btdel"], Vector2.ZERO, "←", Vector2(54.0, 26.0), "red", false)
	b_del.pressed.connect(func() -> void:
		if not _code_edit.text.is_empty():
			_code_edit.text = _code_edit.text.substr(0, _code_edit.text.length() - 1)
	)
	_keypad_grid.add_child(b_del)

	var b_clr := CACtrlButton.new(2232, Vector2.ZERO)
	b_clr.bind_sprite(img_lib, ["Dialog/2PW_Btalldel"], Vector2.ZERO, "Xóa", Vector2(54.0, 26.0), "orange", false)
	b_clr.pressed.connect(func() -> void: _code_edit.text = "")
	_keypad_grid.add_child(b_clr)


func _process(delta: float) -> void:
	super._process(delta)
	if visible and mode == ESecurityMode.MODE_WAIT_LOGIN and _wait_bar != null:
		_wait_anim_t = fmod(_wait_anim_t + delta * 55.0, 100.0)
		_wait_bar.set_bar_value(_wait_anim_t, false)
