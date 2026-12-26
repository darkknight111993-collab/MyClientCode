# @orig_class: CGameOptionDlg, CNMOptionDlg, CMacroEditDlg, CBbokkiMacroDlg, COneClickKeyMapPopup, CInputMacroDetector, CMapActionTriggerOption, CQuestConfigTable, IUIConfig, CDragHelper, CRPGShortcutLayer
# @port_phase: P3_2_SERVER_COMMON
# @status: verified
class_name GameOptionDlgView
extends CAUIPanel

# Authentic Crazy Arcade Game Options, Sound/Opacity Sliders, Macro Editor & KeyMap Dialog.
# Built on G2 controls: CACtrlTab, CACtrlBarSlider, CACtrlToggle, CACtrlEdit, CACtrlLabel, CACtrlImage, CAUIConfigView.

signal options_saved(settings: Dictionary)
signal dialog_closed

var ui_config_view: CAUIConfigView = null
var _has_orig_bg: bool = false
var _frame: PanelContainer = null
var _content_holder: PanelContainer = null
var _tab_icon_img: CACtrlImage = null
var _macro_icon_img: CACtrlImage = null
var _tab_bar: CACtrlTab = null
var _slider_bgm: CACtrlBarSlider = null
var _slider_sfx: CACtrlBarSlider = null
var _slider_opacity: CACtrlBarSlider = null
var _chk_mute: CACtrlToggle = null
var _chk_whisper: CACtrlToggle = null
var _chk_invite: CACtrlToggle = null
var _chk_fx: CACtrlToggle = null
var _macro_edits: Array[CACtrlEdit] = []


func _init() -> void:
	super._init(3250, Vector2(150.0, 88.0), Vector2(500.0, 420.0))
	visible = false
	draw_fallback_frame = false
	ui_config_view = CAUIConfigView.new()
	_build_ui()


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	_has_orig_bg = false
	if p_img_lib != null:
		_has_orig_bg = apply_dialog_bg_skin(p_img_lib, "option")
		if not _has_orig_bg:
			var bg: CAImageResource = p_img_lib.load_sprite_candidates([
				"Etc/Dlg_Option",
				"Etc/Dlg_Option_Back_Game",
			])
			if bg != null and bg.is_valid():
				set_bg_image(bg)
				_has_orig_bg = true
		CAUISkinRegistry.bind_tree_buttons(self, p_img_lib, {
			3290: "common_ok",
			3291: "common_close",
		})
		if _tab_icon_img != null:
			_tab_icon_img.bind_sprite(p_img_lib, ["Etc/Dlg_Option_Tab_Normal", "Etc/Dlg_Option_Tab_Game"], Vector2.ZERO, false, Vector2(28.0, 28.0), false)
		if _macro_icon_img != null:
			_macro_icon_img.bind_sprite(p_img_lib, ["Etc/Dlg_OptionBt_SetMacro", "Etc/Dlg_Option_Tab_Game"], Vector2.ZERO, false, Vector2(84.0, 24.0), false)
	if _frame != null:
		if _has_orig_bg:
			_frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		else:
			CAOrigUI.style_dialog_panel(_frame)
	if _content_holder != null:
		if _has_orig_bg:
			_content_holder.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.95, 0.98, 1.0, 0.80), Color(0.56, 0.78, 0.96, 0.90), 8, 1, 8, 8, 0))
		else:
			CAOrigUI.style_inner_panel(_content_holder)


func open_dialog() -> void:
	visible = true
	move_spring_to(Vector2(150.0, 88.0), Vector2(150.0, 62.0))


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _build_ui() -> void:
	_frame = PanelContainer.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_frame)
	add_child(_frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_frame.add_child(vb)

	vb.add_child(CAOrigUI.make_dialog_header("CÀI ĐẶT HỆ THỐNG & PHÍM TẮT (CGameOptionDlg)", Callable(self, "close_dialog")))

	var tab_hdr := HBoxContainer.new()
	tab_hdr.add_theme_constant_override("separation", 6)
	vb.add_child(tab_hdr)

	_tab_icon_img = CACtrlImage.new(3252, Vector2.ZERO, Vector2(28.0, 28.0))
	_tab_icon_img.custom_minimum_size = Vector2(28.0, 28.0)
	_tab_icon_img.fallback_fill = Color(0.18, 0.48, 0.86, 0.30)
	_tab_icon_img.fallback_border = Color(0.56, 0.80, 1.0, 0.65)
	tab_hdr.add_child(_tab_icon_img)

	_tab_bar = CACtrlTab.new(3251, Vector2.ZERO, Vector2(436.0, 30.0))
	_tab_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_hdr.add_child(_tab_bar)

	_content_holder = PanelContainer.new()
	_content_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(_content_holder)
	vb.add_child(_content_holder)

	# Page 0: Audio & UI
	var p_audio := VBoxContainer.new()
	p_audio.add_theme_constant_override("separation", 10)
	_content_holder.add_child(p_audio)

	_slider_bgm = _add_slider_row(p_audio, "Âm lượng Nhạc nền (BGM):", 80.0, 3255)
	_slider_sfx = _add_slider_row(p_audio, "Âm lượng Hiệu ứng (SFX):", 85.0, 3256)
	_slider_opacity = _add_slider_row(p_audio, "Độ đậm hộp thoại (%):", 95.0, 3257)
	_slider_opacity.min_value = 30.0

	_chk_mute = CACtrlToggle.new(3260, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "Tắt toàn bộ âm thanh", false)
	p_audio.add_child(_chk_mute)
	_chk_whisper = CACtrlToggle.new(3261, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "Cho phép nhận tin nhắn mật (/w)", true)
	p_audio.add_child(_chk_whisper)
	_chk_invite = CACtrlToggle.new(3262, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "Cho phép nhận lời mời vào phòng", true)
	p_audio.add_child(_chk_invite)
	_chk_fx = CACtrlToggle.new(3263, CACtrlToggle.EToggleMode.MODE_CHECKBOX, "Bật hiệu ứng nổ bóng & hạt mượt", true)
	p_audio.add_child(_chk_fx)

	# Page 1: Macros (F1..F6)
	var p_macro := VBoxContainer.new()
	p_macro.add_theme_constant_override("separation", 6)
	p_macro.visible = false
	_content_holder.add_child(p_macro)

	var macro_top := HBoxContainer.new()
	macro_top.add_theme_constant_override("separation", 6)
	p_macro.add_child(macro_top)

	_macro_icon_img = CACtrlImage.new(3268, Vector2.ZERO, Vector2(84.0, 24.0))
	_macro_icon_img.custom_minimum_size = Vector2(84.0, 24.0)
	_macro_icon_img.fallback_fill = Color(0.18, 0.50, 0.88, 0.25)
	_macro_icon_img.fallback_border = Color(0.56, 0.80, 1.0, 0.65)
	macro_top.add_child(_macro_icon_img)

	var macro_hint := CACtrlLabel.new(3269, "Chỉnh nhanh câu thoại Macro F1~F6:")
	macro_hint.apply_body_style(11, CAOrigUI.COL_TEXT_NAVY)
	macro_top.add_child(macro_hint)

	var defaults: Array[String] = [
		"Chào mọi người!",
		"Sẵn sàng đi nào!",
		"Cứu mình với!",
		"Hay quá!",
		"Chơi ván nữa nhé!",
		"GG WP!",
	]
	for i in range(defaults.size()):
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 6)
		p_macro.add_child(r)
		var l := CACtrlLabel.new(3280 + i, "F%d:" % (i + 1))
		l.custom_minimum_size = Vector2(32.0, 0.0)
		l.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
		r.add_child(l)
		var ed := CACtrlEdit.new(3270 + i, 48, false)
		ed.text = defaults[i]
		ed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ed.custom_minimum_size = Vector2(0.0, 26.0)
		ed.apply_orig_style(false, 12)
		r.add_child(ed)
		_macro_edits.append(ed)

	# Page 2: Keymap (1P / 2P)
	var p_keys := VBoxContainer.new()
	p_keys.add_theme_constant_override("separation", 8)
	p_keys.visible = false
	_content_holder.add_child(p_keys)

	var kl := CACtrlLabel.new(3288, (
		"CHẾ ĐỘ 1 NGƯỜI CHƠI (1P):\n"
		+ "  • Di chuyển: Phím mũi tên hoặc W A S D\n"
		+ "  • Đặt bóng nước: Space\n"
		+ "  • Dùng vật phẩm nhanh: Shift / E / Ctrl hoặc phím 1~6\n"
		+ "  • Kỹ năng đặc biệt / RPG: Q\n\n"
		+ "CHẾ ĐỘ 2 NGƯỜI CHƠI CÙNG MÁY (2P):\n"
		+ "  • Người chơi 1 (P1): W A S D + Space (đặt bóng) + Left Shift (đồ)\n"
		+ "  • Người chơi 2 (P2): ↑ ↓ ← → + Enter (đặt bóng) + Right Shift (đồ)"
	))
	kl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kl.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
	p_keys.add_child(kl)

	_tab_bar.add_tab("Âm thanh & UI", null, [], p_audio)
	_tab_bar.add_tab("Macro F1-F6", null, [], p_macro)
	_tab_bar.add_tab("Phím tắt 1P/2P", null, [], p_keys)
	_tab_bar.select_tab(0, false)

	var brow := HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 12)
	vb.add_child(brow)

	var btn_save := CACtrlButton.new(3290, Vector2.ZERO)
	btn_save.bind_sprite(null, [], Vector2.ZERO, "LƯU CÀI ĐẶT", Vector2(138.0, 32.0), "gold", false)
	btn_save.pressed.connect(_on_save)
	brow.add_child(btn_save)

	var btn_close := CACtrlButton.new(3291, Vector2.ZERO)
	btn_close.bind_sprite(null, [], Vector2.ZERO, "ĐÓNG", Vector2(96.0, 32.0), "blue", false)
	btn_close.pressed.connect(close_dialog)
	brow.add_child(btn_close)


func _add_slider_row(parent: VBoxContainer, label_text: String, initial_val: float, cid: int) -> CACtrlBarSlider:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	var lbl := CACtrlLabel.new(cid, label_text)
	lbl.custom_minimum_size = Vector2(190.0, 0.0)
	lbl.apply_body_style(12, CAOrigUI.COL_TEXT_NAVY)
	row.add_child(lbl)
	var sl := CACtrlBarSlider.new(0, CACtrlBarSlider.EBarMode.MODE_SLIDER, Vector2(210.0, 18.0))
	sl.min_value = 0.0
	sl.max_value = 100.0
	sl.step_size = 5.0
	sl.show_percent_text = true
	sl.set_bar_value(initial_val, false)
	row.add_child(sl)
	return sl


func _on_save() -> void:
	var macros: Array[String] = []
	for ed: CACtrlEdit in _macro_edits:
		macros.append(ed.text)
	if ui_config_view != null and _slider_opacity != null:
		ui_config_view.set_dialog_opacity_percent(_slider_opacity.value)
	var out: Dictionary = {
		"bgm_volume": _slider_bgm.value / 100.0,
		"sfx_volume": _slider_sfx.value / 100.0,
		"dialog_opacity": _slider_opacity.value / 100.0,
		"mute": _chk_mute.checked,
		"allow_whisper": _chk_whisper.checked,
		"allow_invite": _chk_invite.checked,
		"enable_fx": _chk_fx.checked,
		"macros": macros,
	}
	options_saved.emit(out)
	close_dialog()
