# @orig_class: CNewUserDlg, CNexonClubRegDlg, CCmdStageInduceNexonIDConvert, CRegisterItemDlg, CRegisterMagicBookDlg
# @port_phase: P3_1_LOGIN
class_name LoginRegisterDlgView
extends CAUIPanel

# Authentic Crazy Arcade New Account Registration Dialog mirroring CNewUserDlg (ca_part1.c:468967-469966):
#   - Background: LoginStage/Dlg_LO-NewID (auto-sized to sprite & centered in 800x600)
#   - OnDraw Labels: ID, Password, Confirm PW, Name, Gender (Male/Female), Email
#   - CUIEdit 6000 @ (139, 75, 100, 12) max=12 (ID)
#   - CUIButton 6001 @ (309, 71) -> LoginStage/LO_Bt_IDCheck (Duplicate Check)
#   - CUIEdit 6002 @ (139, 102, 100, 12) max=8 secret=true (Password)
#   - CUIEdit 6003 @ (139, 129, 100, 12) max=8 secret=true (Confirm PW)
#   - CUIEdit 6004 @ (139, 156, 100, 12) max=12 (Display Name)
#   - CUICheckBox 6008 @ (136, 182) & 6009 @ (262, 182) -> Etc/BtCheckBox (Gender Male / Female)
#   - CUIEdit 6005 @ (139, 210, 100, 12) max=24 (Email)
#   - CUICheckBox 6006 @ (265, 209) & 6007 @ (326, 209) -> Etc/BtCheckBox (Has Email / No Email)
#   - CUIButton 6010 @ (98, 249) -> Etc/BtOk
#   - CUIButton 2    @ (214, 249) -> Etc/BtCancel

signal account_registered(account_id: String, password: String)
signal dialog_closed

const CMD_CHECK_ID: int = 6001
const CMD_REGISTER_OK: int = 6010
const CMD_REGISTER_CANCEL: int = 2
const FALLBACK_SIZE: Vector2 = Vector2(400.0, 296.0)

var ctx: AppContext = null
var img_lib: CAImageLib = null
var has_bg_sprite: bool = false

var _fallback_frame: PanelContainer = null
var _lbl_id: CACtrlLabel = null
var _lbl_pw: CACtrlLabel = null
var _lbl_pw2: CACtrlLabel = null
var _lbl_name: CACtrlLabel = null
var _lbl_gender: CACtrlLabel = null
var _lbl_male: CACtrlLabel = null
var _lbl_female: CACtrlLabel = null
var _lbl_email: CACtrlLabel = null

var edit_id: CACtrlEdit = null
var edit_pw: CACtrlEdit = null
var edit_pw_confirm: CACtrlEdit = null
var edit_nickname: CACtrlEdit = null
var edit_email: CACtrlEdit = null

var chk_male: CACtrlToggle = null
var chk_female: CACtrlToggle = null
var chk_email_yes: CACtrlToggle = null
var chk_email_no: CACtrlToggle = null

var btn_check_id: CACtrlButton = null
var btn_ok: CACtrlButton = null
var btn_cancel: CACtrlButton = null

var _status_panel: PanelContainer = null
var _status_lbl: Label = null
var _id_checked_ok: bool = false
var _checked_id_value: String = ""


func _init() -> void:
	super._init(2100, _centered_pos(FALLBACK_SIZE), FALLBACK_SIZE)
	visible = false
	draw_fallback_frame = false
	_build_ui()
	command_received.connect(_on_command)


static func _centered_pos(sz: Vector2) -> Vector2:
	return ((Vector2(800.0, 600.0) - sz) * 0.5).round()


func bind_context(p_ctx: AppContext, p_img_lib: CAImageLib) -> void:
	ctx = p_ctx
	img_lib = p_img_lib
	_refresh_sprites()


func open_dialog() -> void:
	_id_checked_ok = false
	_checked_id_value = ""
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
		edit_email.editable = true
	if chk_male != null:
		chk_male.set_checked(false, false)
	if chk_female != null:
		chk_female.set_checked(false, false)
	if chk_email_yes != null:
		chk_email_yes.set_checked(false, false)
	if chk_email_no != null:
		chk_email_no.set_checked(true, false)
	if edit_email != null:
		edit_email.editable = false
	_sync_button_states()
	_set_status("Nhập ID (4-12 ký tự) rồi bấm Kiểm tra ID để bắt đầu.", Color(0.86, 0.96, 1.0))
	visible = true
	var target: Vector2 = _centered_pos(size)
	move_spring_to(target, target + Vector2(0.0, -24.0))
	if edit_id != null:
		edit_id.grab_focus()


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _build_ui() -> void:
	# Fallback Boom-styled frame (ONLY visible when LoginStage/Dlg_LO-NewID is absent)
	_fallback_frame = PanelContainer.new()
	_fallback_frame.position = Vector2.ZERO
	_fallback_frame.size = FALLBACK_SIZE
	_fallback_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	CAOrigUI.style_dialog_panel(_fallback_frame)
	add_child(_fallback_frame)

	var fb_title := CACtrlLabel.new(0, "ĐĂNG KÝ TÀI KHOẢN", Vector2(18.0, 14.0))
	fb_title.size = Vector2(FALLBACK_SIZE.x - 36.0, 26.0)
	fb_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_title(fb_title, 15, Color(1.0, 0.94, 0.56))
	_fallback_frame.add_child(fb_title)

	# Original OnDraw Labels (sub_640309 ca_part1.c:469406-469541)
	_lbl_id = _make_left_label("ID", 77.0)
	_lbl_pw = _make_left_label("Mật khẩu", 104.0)
	_lbl_pw2 = _make_left_label("Xác nhận MK", 131.0)
	_lbl_name = _make_left_label("Tên", 158.0)
	_lbl_gender = _make_left_label("Giới tính", 185.0)
	_lbl_email = _make_left_label("Email", 212.0)
	add_child(_lbl_id)
	add_child(_lbl_pw)
	add_child(_lbl_pw2)
	add_child(_lbl_name)
	add_child(_lbl_gender)
	add_child(_lbl_email)

	_lbl_male = _make_inline_label("Nam", Vector2(173.0, 185.0))
	_lbl_female = _make_inline_label("Nữ", Vector2(300.0, 185.0))
	add_child(_lbl_male)
	add_child(_lbl_female)

	# 6000: ID Edit @ (139, 75, 100, 12) max=12
	edit_id = CACtrlEdit.new(6000, 12, false)
	edit_id.set_orig_rect(139.0, 75.0, 100.0, 12.0)
	edit_id.text_changed.connect(_on_id_text_changed)
	edit_id.text_submitted.connect(func(_t: String) -> void:
		if not _id_checked_ok:
			_on_command(CMD_CHECK_ID)
		else:
			_submit_register()
	)
	edit_id.nav_prev_requested.connect(_on_edit_nav_prev)
	edit_id.nav_next_requested.connect(_on_edit_nav_next)
	register_ctrl(6000, edit_id)

	# 6001: Check ID Button @ (309, 71) -> LoginStage/LO_Bt_IDCheck
	btn_check_id = CACtrlButton.new(CMD_CHECK_ID, Vector2(309.0, 71.0))
	btn_check_id.bind_sprite(null, [], Vector2(309.0, 71.0), "Kiểm tra", Vector2(74.0, 22.0), "blue", true)
	btn_check_id.enable_btn(false)
	register_ctrl(CMD_CHECK_ID, btn_check_id)

	# 6002: Password Edit @ (139, 102, 100, 12) max=8 secret=true
	edit_pw = CACtrlEdit.new(6002, 8, true)
	edit_pw.set_orig_rect(139.0, 102.0, 100.0, 12.0)
	edit_pw.text_changed.connect(func(_t: String) -> void: _sync_button_states())
	edit_pw.text_submitted.connect(func(_t: String) -> void: _submit_register())
	edit_pw.nav_prev_requested.connect(_on_edit_nav_prev)
	edit_pw.nav_next_requested.connect(_on_edit_nav_next)
	register_ctrl(6002, edit_pw)

	# 6003: Confirm Password Edit @ (139, 129, 100, 12) max=8 secret=true
	edit_pw_confirm = CACtrlEdit.new(6003, 8, true)
	edit_pw_confirm.set_orig_rect(139.0, 129.0, 100.0, 12.0)
	edit_pw_confirm.text_changed.connect(func(_t: String) -> void: _sync_button_states())
	edit_pw_confirm.text_submitted.connect(func(_t: String) -> void: _submit_register())
	edit_pw_confirm.nav_prev_requested.connect(_on_edit_nav_prev)
	edit_pw_confirm.nav_next_requested.connect(_on_edit_nav_next)
	register_ctrl(6003, edit_pw_confirm)

	# 6004: Name Edit @ (139, 156, 100, 12) max=12
	edit_nickname = CACtrlEdit.new(6004, 12, false)
	edit_nickname.set_orig_rect(139.0, 156.0, 100.0, 12.0)
	edit_nickname.text_changed.connect(func(_t: String) -> void: _sync_button_states())
	edit_nickname.text_submitted.connect(func(_t: String) -> void: _submit_register())
	edit_nickname.nav_prev_requested.connect(_on_edit_nav_prev)
	edit_nickname.nav_next_requested.connect(_on_edit_nav_next)
	register_ctrl(6004, edit_nickname)

	# 6008 / 6009: Gender CheckBoxes @ (136, 182) & (262, 182) -> Etc/BtCheckBox
	chk_male = CACtrlToggle.new(6008, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "", false)
	chk_male.set_orig_pos(136.0, 182.0)
	chk_male.toggled_state.connect(_on_male_toggled)
	register_ctrl(6008, chk_male)

	chk_female = CACtrlToggle.new(6009, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "", false)
	chk_female.set_orig_pos(262.0, 182.0)
	chk_female.toggled_state.connect(_on_female_toggled)
	register_ctrl(6009, chk_female)

	# 6005: Email Edit @ (139, 210, 100, 12) max=24
	edit_email = CACtrlEdit.new(6005, 24, false)
	edit_email.set_orig_rect(139.0, 210.0, 100.0, 12.0)
	edit_email.text_changed.connect(_on_email_text_changed)
	edit_email.text_submitted.connect(func(_t: String) -> void: _submit_register())
	edit_email.nav_prev_requested.connect(_on_edit_nav_prev)
	edit_email.nav_next_requested.connect(_on_edit_nav_next)
	register_ctrl(6005, edit_email)

	# 6006 / 6007: Email CheckBoxes @ (265, 209) & (326, 209) -> Etc/BtCheckBox
	chk_email_yes = CACtrlToggle.new(6006, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "Có", false)
	chk_email_yes.set_orig_pos(265.0, 209.0)
	chk_email_yes.tooltip_text = "Nhập địa chỉ Email"
	chk_email_yes.toggled_state.connect(_on_email_yes_toggled)
	register_ctrl(6006, chk_email_yes)

	chk_email_no = CACtrlToggle.new(6007, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "Không", true)
	chk_email_no.set_orig_pos(326.0, 209.0)
	chk_email_no.tooltip_text = "Không sử dụng Email"
	chk_email_no.toggled_state.connect(_on_email_no_toggled)
	register_ctrl(6007, chk_email_no)

	# 6010: OK Button @ (98, 249) -> Etc/BtOk
	btn_ok = CACtrlButton.new(CMD_REGISTER_OK, Vector2(98.0, 249.0))
	btn_ok.bind_sprite(null, [], Vector2(98.0, 249.0), "Đồng ý", Vector2(96.0, 28.0), "gold", true)
	btn_ok.enable_btn(false)
	register_ctrl(CMD_REGISTER_OK, btn_ok)

	# 2: Cancel Button @ (214, 249) -> Etc/BtCancel
	btn_cancel = CACtrlButton.new(CMD_REGISTER_CANCEL, Vector2(214.0, 249.0))
	btn_cancel.bind_sprite(null, [], Vector2(214.0, 249.0), "Hủy bỏ", Vector2(96.0, 28.0), "blue", true)
	register_ctrl(CMD_REGISTER_CANCEL, btn_cancel)

	# Compact feedback strip below dialog artwork (never overlaps Dlg_LO-NewID)
	_status_panel = PanelContainer.new()
	_status_panel.position = Vector2(0.0, FALLBACK_SIZE.y + 6.0)
	_status_panel.size = Vector2(FALLBACK_SIZE.x, 38.0)
	_status_panel.visible = false
	_status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_panel.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.05, 0.16, 0.36, 0.92), Color(0.54, 0.86, 1.0), 8, 2, 10, 4, 3))
	add_child(_status_panel)

	_status_lbl = CACtrlLabel.new(0, "")
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CAOrigUI.style_label_body(_status_lbl, 11, Color(0.86, 0.96, 1.0))
	_status_panel.add_child(_status_lbl)

	_apply_edit_styles(false)


func _make_left_label(txt: String, y: float) -> CACtrlLabel:
	var lbl := CACtrlLabel.new(0, txt, Vector2(14.0, y - 3.0))
	lbl.size = Vector2(120.0, 18.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", Color8(119, 236, 255))
	lbl.add_theme_color_override("font_outline_color", Color8(0, 86, 161))
	lbl.add_theme_constant_override("outline_size", 3)
	return lbl


func _make_inline_label(txt: String, pos: Vector2) -> CACtrlLabel:
	var lbl := CACtrlLabel.new(0, txt, Vector2(pos.x, pos.y - 3.0))
	lbl.size = Vector2(56.0, 18.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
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
			"LoginStage/Dlg_LO-NewID",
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
	if _status_panel != null:
		_status_panel.position = Vector2(0.0, size.y + 6.0)
		_status_panel.size = Vector2(size.x, 38.0)

	_apply_edit_styles(has_bg_sprite)

	# Bind original button & checkbox sprites
	if btn_check_id != null:
		CAUISkinRegistry.bind_button(btn_check_id, img_lib, "login_check", "Kiểm tra", Vector2(74.0, 22.0), "blue", true)
	if btn_ok != null:
		CAUISkinRegistry.bind_button(btn_ok, img_lib, "common_ok", "Đồng ý", Vector2(96.0, 28.0), "gold", true)
	if btn_cancel != null:
		CAUISkinRegistry.bind_button(btn_cancel, img_lib, "common_cancel", "Hủy bỏ", Vector2(96.0, 28.0), "blue", true)

	for chk: CACtrlToggle in [chk_male, chk_female]:
		if chk != null:
			chk.caption = ""
			chk.bind_sprite(img_lib, ["Etc/BtCheckBox"])

	if chk_email_yes != null:
		chk_email_yes.caption = "" if has_bg_sprite else "Có"
		chk_email_yes.bind_sprite(img_lib, ["Etc/BtCheckBox"])
	if chk_email_no != null:
		chk_email_no.caption = "" if has_bg_sprite else "Không"
		chk_email_no.bind_sprite(img_lib, ["Etc/BtCheckBox"])

	_sync_button_states()


func _apply_edit_styles(transparent_over_sprite: bool) -> void:
	for ed: CACtrlEdit in [edit_id, edit_pw, edit_pw_confirm, edit_nickname, edit_email]:
		if ed != null:
			ed.apply_orig_style(transparent_over_sprite, 9)
			ed.add_theme_color_override("font_color", Color8(0, 58, 115))


func _on_id_text_changed(new_text: String) -> void:
	var clean: String = new_text.strip_edges()
	if clean != _checked_id_value:
		_id_checked_ok = false
	_sync_button_states()


func _on_email_text_changed(new_text: String) -> void:
	if not new_text.strip_edges().is_empty():
		if chk_email_yes != null and not chk_email_yes.checked:
			chk_email_yes.set_checked(true, false)
		if chk_email_no != null and chk_email_no.checked:
			chk_email_no.set_checked(false, false)
	_sync_button_states()


func _on_male_toggled(is_on: bool) -> void:
	if is_on and chk_female != null and chk_female.checked:
		chk_female.set_checked(false, false)
	_sync_button_states()


func _on_female_toggled(is_on: bool) -> void:
	if is_on and chk_male != null and chk_male.checked:
		chk_male.set_checked(false, false)
	_sync_button_states()


func _on_email_yes_toggled(is_on: bool) -> void:
	if is_on:
		if chk_email_no != null:
			chk_email_no.set_checked(false, false)
		if edit_email != null:
			edit_email.editable = true
	else:
		if chk_email_no != null and not chk_email_no.checked:
			chk_email_no.set_checked(true, false)
		if edit_email != null:
			edit_email.text = ""
			edit_email.editable = false
	_sync_button_states()


func _on_email_no_toggled(is_on: bool) -> void:
	if is_on:
		if chk_email_yes != null:
			chk_email_yes.set_checked(false, false)
		if edit_email != null:
			edit_email.text = ""
			edit_email.editable = false
	else:
		if chk_email_yes != null and not chk_email_yes.checked:
			chk_email_yes.set_checked(true, false)
		if edit_email != null:
			edit_email.editable = true
	_sync_button_states()


func _is_valid_id_format(aid: String) -> bool:
	if aid.length() < 4 or aid.length() > 12:
		return false
	for i in range(aid.length()):
		var code: int = aid.unicode_at(i)
		var is_num: bool = code >= 48 and code <= 57
		var is_upper: bool = code >= 65 and code <= 90
		var is_lower: bool = code >= 97 and code <= 122
		var is_extra: bool = code == 95 or code == 45
		if not (is_num or is_upper or is_lower or is_extra):
			return false
	return true


func _is_form_valid() -> bool:
	var aid: String = edit_id.text.strip_edges() if edit_id != null else ""
	var pw: String = edit_pw.text if edit_pw != null else ""
	var pw2: String = edit_pw_confirm.text if edit_pw_confirm != null else ""
	var nick: String = edit_nickname.text.strip_edges() if edit_nickname != null else ""
	var mail: String = edit_email.text.strip_edges() if edit_email != null else ""

	if not _is_valid_id_format(aid):
		return false
	if pw.length() < 4 or pw.length() > 8:
		return false
	if pw.to_lower() == aid.to_lower():
		return false
	if pw != pw2:
		return false
	if nick.length() < 1 or nick.length() > 12:
		return false
	var has_gender: bool = (chk_male != null and chk_male.checked) or (chk_female != null and chk_female.checked)
	if not has_gender:
		return false
	var has_yes: bool = chk_email_yes != null and chk_email_yes.checked
	var has_no: bool = chk_email_no != null and chk_email_no.checked
	if not (has_yes or has_no):
		return false
	if has_yes and mail.is_empty():
		return false
	return true


func _sync_button_states() -> void:
	var aid: String = edit_id.text.strip_edges() if edit_id != null else ""
	if btn_check_id != null:
		btn_check_id.enable_btn(_is_valid_id_format(aid) and not _id_checked_ok)
	if btn_ok != null:
		btn_ok.enable_btn(_id_checked_ok and _is_form_valid())


func _get_edit_chain() -> Array[CACtrlEdit]:
	var chain: Array[CACtrlEdit] = [edit_id, edit_pw, edit_pw_confirm, edit_nickname]
	if edit_email != null and edit_email.editable:
		chain.append(edit_email)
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


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode == KEY_ESCAPE:
			close_dialog()
			get_viewport().set_input_as_handled()


func _set_status(msg: String, col: Color) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg
		_status_lbl.add_theme_color_override("font_color", col)
	if _status_panel != null:
		_status_panel.visible = not msg.is_empty()


func _account_exists(aid: String) -> bool:
	if ctx == null or ctx.mock_accounts == null:
		return false
	var target: String = aid.to_lower()
	for acc: Dictionary in ctx.mock_accounts.accounts:
		var acc_id: String = str(acc.get("account_id", acc.get("user_id", ""))).to_lower()
		if acc_id == target:
			return true
	return false


func _on_command(cid: int) -> void:
	if cid == CMD_REGISTER_CANCEL:
		close_dialog()
	elif cid == CMD_CHECK_ID:
		var aid: String = edit_id.text.strip_edges() if edit_id != null else ""
		if not _is_valid_id_format(aid):
			_id_checked_ok = false
			_set_status("ID phải dài 4-12 ký tự (chữ không dấu, số, '_' hoặc '-').", Color(1.0, 0.72, 0.66))
			_sync_button_states()
			return
		if _account_exists(aid):
			_id_checked_ok = false
			_checked_id_value = ""
			_set_status("ID '%s' đã tồn tại. Vui lòng chọn ID khác." % aid, Color(1.0, 0.72, 0.66))
		else:
			_id_checked_ok = true
			_checked_id_value = aid
			_set_status("ID '%s' hợp lệ! Hãy điền đủ thông tin và nhấn Đồng ý." % aid, Color(0.68, 1.0, 0.74))
		_sync_button_states()
	elif cid == CMD_REGISTER_OK:
		_submit_register()


func _submit_register() -> void:
	var aid: String = edit_id.text.strip_edges() if edit_id != null else ""
	var pw: String = edit_pw.text if edit_pw != null else ""
	var pw2: String = edit_pw_confirm.text if edit_pw_confirm != null else ""
	var nick: String = edit_nickname.text.strip_edges() if edit_nickname != null else ""
	var mail: String = edit_email.text.strip_edges() if edit_email != null else ""

	if not _is_valid_id_format(aid):
		_set_status("ID phải dài 4-12 ký tự (chữ, số, '_' hoặc '-').", Color(1.0, 0.72, 0.66))
		return
	if not _id_checked_ok or _checked_id_value != aid:
		_set_status("Vui lòng nhấn Kiểm tra ID trước khi đăng ký.", Color(1.0, 0.88, 0.56))
		return
	if _account_exists(aid):
		_id_checked_ok = false
		_sync_button_states()
		_set_status("ID '%s' đã tồn tại." % aid, Color(1.0, 0.72, 0.66))
		return
	if pw.length() < 4 or pw.length() > 8:
		_set_status("Mật khẩu phải dài từ 4 đến 8 ký tự.", Color(1.0, 0.72, 0.66))
		return
	if pw.to_lower() == aid.to_lower():
		_set_status("Mật khẩu không được trùng với ID.", Color(1.0, 0.72, 0.66))
		return
	if pw != pw2:
		_set_status("Mật khẩu xác nhận không khớp.", Color(1.0, 0.72, 0.66))
		return
	if nick.length() < 1 or nick.length() > 12:
		_set_status("Vui lòng nhập Tên hiển thị (1-12 ký tự).", Color(1.0, 0.72, 0.66))
		return
	var is_male: bool = chk_male != null and chk_male.checked
	var is_female: bool = chk_female != null and chk_female.checked
	if not is_male and not is_female:
		_set_status("Vui lòng chọn Giới tính (Nam hoặc Nữ).", Color(1.0, 0.72, 0.66))
		return
	if chk_email_yes != null and chk_email_yes.checked and mail.is_empty():
		_set_status("Vui lòng nhập Email hoặc chọn Không dùng Email.", Color(1.0, 0.72, 0.66))
		return

	if ctx != null and ctx.mock_accounts != null:
		var next_sn: int = 100001 + ctx.mock_accounts.accounts.size()
		var new_acc: Dictionary = {
			"user_sn": next_sn,
			"user_id": aid,
			"account_id": aid,
			"password": pw,
			"nickname": nick,
			"email_id": mail,
			"nx_club_id": "",
			"authen_code": 0,
			"password_change_required_flag": false,
			"gender": "male" if is_male else "female",
			"role": "PLAYER",
			"banned": false,
			"ban_reason": "",
			"test_scenario": "Tài khoản vừa đăng ký mới",
			"level": 1,
			"medal_tier": 0,
			"lucci": 5000,
			"lucci_limit_multiplier": 1,
			"selected_character_id": 0,
			"preferred_character_id": 0,
			"selected_rpg_character_id": 0,
			"rpg_characters": [{"character_id": 0, "level": 1}],
			"profile": {
				"level": 1,
				"exp": 0,
				"wins": 0,
				"losses": 0,
				"draws": 0,
				"equipped_title_id": -1,
				"status_message": "Tân thủ vừa đăng ký!",
			},
			"currency": {
				"lucci": 5000,
				"cash": 500,
			},
			"guild": {"guild_id": 0, "guild_name": "", "guild_member_grade": 0, "guild_join_state": 0},
			"privileges": {
				"pcbang_or_vip_privilege": 0,
				"pcbang_flag": 0,
				"pcbang_tier": 0,
				"honor_or_noble_grade": 0,
				"honor_or_noble_points": 0,
				"honor_or_noble_sub_flag": 0,
				"purchase_rank_or_type": 0,
			},
			"restrictions": {"restrict_mask": 0, "restrict_remain_a": 0, "restrict_remain_b": 0},
			"stats": {
				"wins": 0,
				"losses": 0,
				"draws": 0,
				"channel72_73_win_count": 0,
				"channel74_win_count": 0,
				"ai_battle_points_4": [0, 0, 0, 0],
				"couple_status": 0,
				"valentine_event_stage": 0,
			},
			"slots": {"inventory_slot_pages": 5, "extra_slot_rows": 0},
			"inventory": [],
			"pets": [],
			"quests": {"records": [], "hud_quest_tracker_map_1": [], "hud_quest_tracker_map_2": []},
		}
		var reg_res: Array = [new_acc]
		ctx.mock_accounts.accounts.append(reg_res[0])
		var new_idx: int = ctx.mock_accounts.accounts.size() - 1
		ctx.mock_accounts._accounts_by_id[aid.to_lower()] = new_idx
		ctx.mock_accounts._accounts_by_nick[nick.to_lower()] = new_idx

	close_dialog()
	account_registered.emit(aid, pw)
