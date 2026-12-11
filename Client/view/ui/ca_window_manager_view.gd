# @orig_class: CWindowMan, CLayerPopupDlg, CShieldNoticeBox, CCursor
# @port_phase: P2_UI_CORE
class_name CAWindowManagerView
extends Control

# View-layer modal dialog stack mirroring CWindowMan + CLayerPopupDlg + CShieldNoticeBox.
# Manages Z-ordered modal overlays, dim backdrop, ESC close, and reusable notice dialogs.

var _modal_stack: Array[Control] = []
var _dim_backdrop: ColorRect = null
var _notice_dlg: PanelContainer = null
var _notice_title_lbl: Label = null
var _notice_body_lbl: Label = null


func _init() -> void:
	position = Vector2.ZERO
	size = Vector2(800.0, 600.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

	_dim_backdrop = ColorRect.new()
	_dim_backdrop.position = Vector2.ZERO
	_dim_backdrop.size = Vector2(800.0, 600.0)
	_dim_backdrop.color = Color(0.02, 0.08, 0.18, 0.56)
	_dim_backdrop.visible = false
	add_child(_dim_backdrop)


func push_modal(modal_ctrl: Control) -> void:
	if modal_ctrl == null:
		return
	if modal_ctrl.get_parent() != self:
		add_child(modal_ctrl)
	if not _modal_stack.has(modal_ctrl):
		_modal_stack.append(modal_ctrl)
	modal_ctrl.visible = true
	move_child(modal_ctrl, get_child_count() - 1)
	_sync_visibility()


func pop_modal(modal_ctrl: Control = null) -> void:
	if _modal_stack.is_empty():
		return
	if modal_ctrl == null:
		var top: Control = _modal_stack.pop_back() as Control
		if top != null:
			top.visible = false
	else:
		_modal_stack.erase(modal_ctrl)
		modal_ctrl.visible = false
	_sync_visibility()


func close_all_modals() -> void:
	for m: Control in _modal_stack:
		if m != null:
			m.visible = false
	_modal_stack.clear()
	_sync_visibility()


func has_open_modal() -> bool:
	return not _modal_stack.is_empty()


func show_notice_box(title_text: String, body_text: String) -> void:
	if _notice_dlg == null:
		_build_notice_box()
	if _notice_title_lbl != null:
		_notice_title_lbl.text = title_text
	if _notice_body_lbl != null:
		_notice_body_lbl.text = body_text
	push_modal(_notice_dlg)


func _build_notice_box() -> void:
	_notice_dlg = PanelContainer.new()
	_notice_dlg.position = Vector2(190.0, 195.0)
	_notice_dlg.size = Vector2(420.0, 190.0)
	CAOrigUI.style_dialog_panel(_notice_dlg)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_notice_dlg.add_child(vb)

	var hdr := PanelContainer.new()
	hdr.add_theme_stylebox_override("panel", CAOrigUI.make_box(CAOrigUI.COL_HEADER_BLUE, CAOrigUI.COL_FRAME_DARK, 10, 2, 10, 5, 0))
	vb.add_child(hdr)

	_notice_title_lbl = Label.new()
	_notice_title_lbl.text = "THÔNG BÁO"
	CAOrigUI.style_label_title(_notice_title_lbl, 15, Color(1.0, 0.98, 0.85))
	hdr.add_child(_notice_title_lbl)

	var inner := PanelContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	CAOrigUI.style_inner_panel(inner)
	vb.add_child(inner)

	_notice_body_lbl = Label.new()
	_notice_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notice_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice_body_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	CAOrigUI.style_label_body(_notice_body_lbl, 13, CAOrigUI.COL_TEXT_NAVY)
	inner.add_child(_notice_body_lbl)

	var btn_ok := Button.new()
	btn_ok.text = "ĐỒNG Ý"
	btn_ok.custom_minimum_size = Vector2(120.0, 32.0)
	btn_ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	CAOrigUI.style_button(btn_ok, "gold")
	btn_ok.pressed.connect(func() -> void: pop_modal(_notice_dlg))
	vb.add_child(btn_ok)


func _sync_visibility() -> void:
	var has_any: bool = not _modal_stack.is_empty()
	visible = has_any
	if _dim_backdrop != null:
		_dim_backdrop.visible = has_any
		if has_any:
			move_child(_dim_backdrop, 0)
