# @orig_class: CWindowMan, CDialogWnd, CLayerPopupDlg, CShieldNoticeBox, CCursor
# @c_ref: sub_A78F6E, sub_A78323, sub_A7838F, sub_A783C5, sub_A78462, sub_A78466, sub_A78473, sub_A78567, sub_A785D7, sub_A78610, sub_A78640, sub_A78976, sub_A789C9, sub_A78A1A, sub_A78A68, sub_A78EF9, sub_A78F3F, sub_A70510, sub_A705CC, sub_A70681, sub_A706E5, sub_A707F2
# @port_phase: P2_UI_CORE
class_name CAWindowManagerView
extends Control

# View-layer unified dialog & loading overlay orchestrator mirroring CWindowMan
# (ca_part2.c:473711-474682) and CDialogWnd modal lifecycle (ca_part2.c:466137-466530).
# Preserves backward-compatible API (push_modal, pop_modal, close_all_modals,
# has_open_modal, show_notice_box) while adding:
#   - root_window (CMainWnd) & modal_override_window routing
#   - active / focused / hover / wheel window tracking + focus_locked gate
#   - CDialogWnd per-modal save/restore of (prev_active, prev_focus, prev_wheel)
#   - Verified Etc/Dlg_Opacity dim backdrop (default opacity 51/255, 800x600) with fallback ColorRect
#   - Top-only ESC close (handle_escape) respecting closable flag and loading lock
#   - Dedicated loading overlay layer above normal modals

signal modal_opened(modal_ctrl: Control)
signal modal_closed(modal_ctrl: Control)
signal loading_changed(loading_ctrl: Control)
signal active_window_changed(wnd: Control)
signal focused_window_changed(wnd: Control)

const SCREEN_SIZE: Vector2 = Vector2(800.0, 600.0)
const ASSET_DIM_BACKDROP: String = "Etc/Dlg_Opacity"
const DEFAULT_DIM_OPACITY_BYTE: int = 51 # ca_part2.c:466171 (sub_A70510 / sub_A705CC)
const DEFAULT_UI_SOUND_SLOTS: int = 7

var root_window: Control = null
var modal_override_window: Control = null
var active_window: Control = null
var focused_window: Control = null
var hover_capture_window: Control = null
var wheel_target_window: Control = null
var focus_locked: bool = false
var app_active: bool = true
var default_ui_sounds: Array[int] = []
var sim_window_man: WindowMan = null

var dim_opacity_byte: int = DEFAULT_DIM_OPACITY_BYTE
var dim_sprite_res: CAImageResource = null

var _modal_stack: Array[Control] = []
var _modal_saved_state: Dictionary = {} # Control -> {prev_active, prev_focus, prev_wheel, closable_by_esc}
var _loading_stack: Array[Control] = []
var _windows_by_id: Dictionary = {} # int -> Control

var _dim_backdrop: ColorRect = null
var _dim_sprite_rect: TextureRect = null
var _notice_dlg: PanelContainer = null
var _notice_title_lbl: Label = null
var _notice_body_lbl: Label = null
var _img_lib: CAImageLib = null
var _active_confirm_dlg: CANoticeDlg = null


# @c_ref: sub_A78F6E, sub_A78323 (ca_part2.c:473711-473742, 474600-474682)
func _init() -> void:
	position = Vector2.ZERO
	size = SCREEN_SIZE
	z_index = 0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

	default_ui_sounds = []
	for _i: int in range(DEFAULT_UI_SOUND_SLOTS):
		default_ui_sounds.append(-1)

	_dim_backdrop = ColorRect.new()
	_dim_backdrop.position = Vector2.ZERO
	_dim_backdrop.size = SCREEN_SIZE
	_dim_backdrop.color = Color(0.0, 0.0, 0.0, float(DEFAULT_DIM_OPACITY_BYTE) / 255.0)
	_dim_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim_backdrop.z_index = 0
	_dim_backdrop.visible = false
	add_child(_dim_backdrop)

	_dim_sprite_rect = TextureRect.new()
	_dim_sprite_rect.position = Vector2.ZERO
	_dim_sprite_rect.size = SCREEN_SIZE
	_dim_sprite_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dim_sprite_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_dim_sprite_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim_sprite_rect.z_index = 0
	_dim_sprite_rect.visible = false
	add_child(_dim_sprite_rect)


func bind_sim_window_man(p_sim: WindowMan) -> void:
	sim_window_man = p_sim


# @c_ref: sub_A70510, sub_A705CC, sub_A70BB2 (ca_part2.c:466165-466240)
func bind_dim_sprite(img_lib: CAImageLib, p_opacity_byte: int = DEFAULT_DIM_OPACITY_BYTE) -> bool:
	dim_opacity_byte = clampi(p_opacity_byte, 0, 255)
	var alpha: float = float(dim_opacity_byte) / 255.0
	if _dim_backdrop != null:
		_dim_backdrop.color = Color(0.0, 0.0, 0.0, alpha)
	_img_lib = img_lib
	if img_lib == null:
		dim_sprite_res = null
		_sync_visibility()
		return false
	var res: CAImageResource = img_lib.load_sprite(ASSET_DIM_BACKDROP)
	if res != null and res.is_valid():
		var tex: Texture2D = res.get_frame_texture(0)
		if tex != null:
			dim_sprite_res = res
			if _dim_sprite_rect != null:
				_dim_sprite_rect.texture = tex
				_dim_sprite_rect.modulate = Color(1.0, 1.0, 1.0, alpha)
			_sync_visibility()
			return true
	dim_sprite_res = null
	_sync_visibility()
	return false


# @c_ref: sub_A78466, sub_A78473 (ca_part2.c:473865-473875)
func set_root_window(p_root: Control) -> void:
	root_window = p_root


func get_root_window() -> Control:
	return root_window


# @c_ref: sub_A7838F, sub_A78462 (ca_part2.c:473770-473862)
func set_modal_override(p_wnd: Control) -> void:
	modal_override_window = p_wnd


func get_modal_override() -> Control:
	return modal_override_window


# @c_ref: sub_A78F3F, sub_A78610, sub_A785D7, sub_A78640 (ca_part2.c:473972-474030, 474580-474598)
func register_window(wid: int, wnd: Control) -> void:
	if wid == 0 or wnd == null:
		return
	_windows_by_id[wid] = wnd


func unregister_window(wid: int) -> void:
	_windows_by_id.erase(wid)


func find_window_by_id(wid: int) -> Control:
	var w: Variant = _windows_by_id.get(wid, null)
	if w != null and is_instance_valid(w):
		return w as Control
	_windows_by_id.erase(wid)
	return null


# @c_ref: sub_A789C9, sub_A783FD (ca_part2.c:473812, 474272)
func set_active_window(wnd: Control) -> void:
	if active_window == wnd:
		return
	active_window = wnd
	if sim_window_man != null:
		sim_window_man.set_active_window(_extract_window_id(wnd))
	active_window_changed.emit(wnd)


# @c_ref: sub_A78976, sub_A78401 (ca_part2.c:473816, 474228)
func set_focused_window(wnd: Control) -> bool:
	if focus_locked:
		return false
	if focused_window == wnd:
		return true
	focused_window = wnd
	if sim_window_man != null:
		sim_window_man.set_focused_window(_extract_window_id(wnd))
	focused_window_changed.emit(wnd)
	return true


# @c_ref: sub_A78405, sub_A78409
func set_hover_capture_window(wnd: Control) -> void:
	hover_capture_window = wnd
	if sim_window_man != null:
		sim_window_man.set_hover_window(_extract_window_id(wnd))


# @c_ref: sub_A78416, sub_A7841A
func set_wheel_target_window(wnd: Control) -> void:
	wheel_target_window = wnd
	if sim_window_man != null:
		sim_window_man.set_wheel_window(_extract_window_id(wnd))


# @c_ref: sub_A783C5 (ca_part2.c:473795-473808)
func set_app_active(active: bool) -> void:
	app_active = active
	if sim_window_man != null:
		sim_window_man.app_active = active
	if root_window != null and is_instance_valid(root_window) and root_window.has_method("on_app_activate"):
		root_window.call("on_app_activate", active)


# @c_ref: sub_A78EF9, sub_A70681 (ca_part2.c:466255-466315, 474540-474575)
func push_modal(modal_ctrl: Control, closable_by_esc: bool = true) -> void:
	if modal_ctrl == null:
		return
	prune_invalid_modals()
	if modal_ctrl.get_parent() != self:
		add_child(modal_ctrl)
	var is_new: bool = not _modal_stack.has(modal_ctrl)
	if is_new:
		# Save previous active/focus/wheel targets as in CDialogWnd::DoModal (this[38..40])
		_modal_saved_state[modal_ctrl] = {
			"prev_active": active_window,
			"prev_focus": focused_window,
			"prev_wheel": wheel_target_window,
			"closable_by_esc": closable_by_esc,
		}
		_modal_stack.append(modal_ctrl)
	else:
		_modal_stack.erase(modal_ctrl)
		_modal_stack.append(modal_ctrl)
		if _modal_saved_state.has(modal_ctrl):
			var st: Dictionary = _modal_saved_state[modal_ctrl]
			st["closable_by_esc"] = closable_by_esc
			_modal_saved_state[modal_ctrl] = st
	modal_ctrl.visible = true
	set_active_window(modal_ctrl)
	set_focused_window(modal_ctrl)
	set_wheel_target_window(modal_ctrl)
	_sync_z_order_and_visibility()
	if is_new:
		modal_opened.emit(modal_ctrl)


# @c_ref: sub_A78EF9 (ca_part2.c:474540-474575)
func bring_to_front(modal_ctrl: Control) -> bool:
	if modal_ctrl == null or not _modal_stack.has(modal_ctrl):
		return false
	_modal_stack.erase(modal_ctrl)
	_modal_stack.append(modal_ctrl)
	set_active_window(modal_ctrl)
	set_focused_window(modal_ctrl)
	_sync_z_order_and_visibility()
	return true


# @c_ref: sub_A78567 (ca_part2.c:473930-473940)
func get_top_modal() -> Control:
	prune_invalid_modals()
	if _modal_stack.is_empty():
		return null
	return _modal_stack.back() as Control


# @c_ref: sub_A78A1A, sub_A707F2 (ca_part2.c:466360-466425, 474310-474345)
func pop_modal(modal_ctrl: Control = null) -> void:
	prune_invalid_modals()
	if _modal_stack.is_empty():
		return
	var removed: Control = null
	if modal_ctrl == null:
		removed = _modal_stack.pop_back() as Control
	else:
		if not _modal_stack.has(modal_ctrl):
			return
		_modal_stack.erase(modal_ctrl)
		removed = modal_ctrl

	if removed != null and is_instance_valid(removed):
		removed.visible = false

	# Restore previous active/focus/wheel targets saved at DoModal time (CDialogWnd sub_A707F2)
	var saved: Dictionary = _modal_saved_state.get(removed, {}) as Dictionary
	_modal_saved_state.erase(removed)
	var next_top: Control = get_top_modal()
	if next_top != null:
		set_active_window(next_top)
		set_focused_window(next_top)
		set_wheel_target_window(next_top)
	else:
		var prev_active: Variant = saved.get("prev_active", null)
		var prev_focus: Variant = saved.get("prev_focus", null)
		var prev_wheel: Variant = saved.get("prev_wheel", null)
		set_active_window(prev_active as Control if (prev_active != null and is_instance_valid(prev_active)) else root_window)
		set_focused_window(prev_focus as Control if (prev_focus != null and is_instance_valid(prev_focus)) else root_window)
		set_wheel_target_window(prev_wheel as Control if (prev_wheel != null and is_instance_valid(prev_wheel)) else null)

	_sync_z_order_and_visibility()
	if removed != null:
		modal_closed.emit(removed)


func close_all_modals() -> void:
	var closed_list: Array[Control] = _modal_stack.duplicate()
	for m: Control in _modal_stack:
		if m != null and is_instance_valid(m):
			m.visible = false
	_modal_stack.clear()
	_modal_saved_state.clear()
	_active_confirm_dlg = null
	set_active_window(root_window)
	set_focused_window(root_window)
	set_wheel_target_window(null)
	_sync_z_order_and_visibility()
	for m: Control in closed_list:
		if m != null:
			modal_closed.emit(m)


# @c_ref: sub_A78A68 (ca_part2.c:474350-474375)
func prune_invalid_modals() -> void:
	var kept_modals: Array[Control] = []
	for m: Control in _modal_stack:
		if m != null and is_instance_valid(m):
			kept_modals.append(m)
		else:
			_modal_saved_state.erase(m)
	_modal_stack = kept_modals

	var kept_loading: Array[Control] = []
	for l: Control in _loading_stack:
		if l != null and is_instance_valid(l):
			kept_loading.append(l)
	_loading_stack = kept_loading


func has_open_modal() -> bool:
	prune_invalid_modals()
	return not _modal_stack.is_empty()


func get_modal_count() -> int:
	prune_invalid_modals()
	return _modal_stack.size()


# Dedicated loading overlay orchestration for CLoadingDlg / CLoadingDlgEx /
# CMoveAreaLoadingDlg / CConfusedFightLoading (always kept above regular modals).
func push_loading(loading_ctrl: Control) -> void:
	if loading_ctrl == null:
		return
	prune_invalid_modals()
	if loading_ctrl.get_parent() != self:
		add_child(loading_ctrl)
	if _loading_stack.has(loading_ctrl):
		_loading_stack.erase(loading_ctrl)
	_loading_stack.append(loading_ctrl)
	loading_ctrl.visible = true
	set_active_window(loading_ctrl)
	set_focused_window(loading_ctrl)
	_sync_z_order_and_visibility()
	loading_changed.emit(loading_ctrl)


func pop_loading(loading_ctrl: Control = null) -> void:
	prune_invalid_modals()
	if _loading_stack.is_empty():
		return
	var removed: Control = null
	if loading_ctrl == null:
		removed = _loading_stack.pop_back() as Control
	else:
		if not _loading_stack.has(loading_ctrl):
			return
		_loading_stack.erase(loading_ctrl)
		removed = loading_ctrl
	if removed != null and is_instance_valid(removed):
		removed.visible = false

	var top_loading: Control = get_active_loading()
	if top_loading != null:
		set_active_window(top_loading)
		set_focused_window(top_loading)
	else:
		var top_modal: Control = get_top_modal()
		set_active_window(top_modal if top_modal != null else root_window)
		set_focused_window(top_modal if top_modal != null else root_window)
	_sync_z_order_and_visibility()
	loading_changed.emit(get_active_loading())


func clear_loading() -> void:
	for l: Control in _loading_stack:
		if l != null and is_instance_valid(l):
			l.visible = false
	_loading_stack.clear()
	var top_modal: Control = get_top_modal()
	set_active_window(top_modal if top_modal != null else root_window)
	set_focused_window(top_modal if top_modal != null else root_window)
	_sync_z_order_and_visibility()
	loading_changed.emit(null)


func has_active_loading() -> bool:
	prune_invalid_modals()
	return not _loading_stack.is_empty()


func get_active_loading() -> Control:
	prune_invalid_modals()
	if _loading_stack.is_empty():
		return null
	return _loading_stack.back() as Control


# @c_ref: sub_A706E5, sub_A39570 (ca_part2.c:466318-466355)
# Closes ONLY the topmost closable modal on ESC; loading overlays consume ESC
# unless they handle cancel themselves via their own buttons.
func handle_escape() -> bool:
	prune_invalid_modals()
	if not _loading_stack.is_empty():
		return true
	if modal_override_window != null and is_instance_valid(modal_override_window):
		if modal_override_window.has_method("on_escape_pressed"):
			return bool(modal_override_window.call("on_escape_pressed"))
		return true
	var top: Control = get_top_modal()
	if top == null:
		return false
	var st: Dictionary = _modal_saved_state.get(top, {}) as Dictionary
	if not bool(st.get("closable_by_esc", true)):
		return true
	if top.has_method("on_escape_pressed"):
		var handled: bool = bool(top.call("on_escape_pressed"))
		if handled:
			return true
	pop_modal(top)
	return true


# @c_ref: sub_8F8C5B (ca_part2.c:146690-146720)
# Mirrors CMainWnd event-target resolution: loading > modal_override > top_modal > root_window.
func resolve_input_target() -> Control:
	var top_loading: Control = get_active_loading()
	if top_loading != null:
		return top_loading
	if modal_override_window != null and is_instance_valid(modal_override_window):
		return modal_override_window
	var top_modal: Control = get_top_modal()
	if top_modal != null:
		return top_modal
	return root_window


func show_notice_box(title_text: String, body_text: String) -> void:
	if _notice_dlg == null:
		_build_notice_box()
	if _notice_title_lbl != null:
		_notice_title_lbl.text = title_text
	if _notice_body_lbl != null:
		_notice_body_lbl.text = body_text
	push_modal(_notice_dlg, true)


func get_active_confirm_dlg() -> CANoticeDlg:
	if _active_confirm_dlg != null and not is_instance_valid(_active_confirm_dlg):
		_active_confirm_dlg = null
	return _active_confirm_dlg


# @c_ref: sub_5FCF72 (ca_part1.c:420005-420020)
# Mirrors CNoticeDlg modal confirm using Etc/Dlg_Notice_Ret, replacing any prior active slot (dword_E64010).
func show_confirm_notice_dlg(
	body_text: String,
	on_confirm: Callable = Callable(),
	on_cancel: Callable = Callable(),
	layout_mode: int = CANoticeDlg.ENoticeLayout.LAYOUT_YES_NO,
	p_img_lib: CAImageLib = null
) -> CANoticeDlg:
	var prev: CANoticeDlg = get_active_confirm_dlg()
	if prev != null:
		prev.close_with_result(CANoticeDlg.CTRL_ID_CANCEL)

	var dlg := CANoticeDlg.new(64010, layout_mode, CANoticeDlg.ASSET_BG_NOTICE_RET)
	var use_lib: CAImageLib = p_img_lib if p_img_lib != null else _img_lib
	var bound_ok: bool = dlg.bind_assets(use_lib) if use_lib != null else false
	var dlg_size: Vector2 = dlg.size
	if dlg_size.x < 100.0 or dlg_size.y < 100.0:
		dlg_size = Vector2(320.0, 252.0)
		dlg.size = dlg_size
	dlg.position = ((SCREEN_SIZE - dlg_size) * 0.5).round()
	dlg.set_notice_text(body_text)
	if dlg.msg_view != null:
		dlg.msg_view.set_normal_text_color(Color8(0, 76, 161))
		if not bound_ok:
			dlg.msg_view.set_no_fallback_draw(false, 12)
	if not bound_ok:
		var lbl_ok: String = "Có" if layout_mode == CANoticeDlg.ENoticeLayout.LAYOUT_YES_NO else "Đồng ý"
		var lbl_no: String = "Không" if layout_mode == CANoticeDlg.ENoticeLayout.LAYOUT_YES_NO else "Hủy"
		if dlg.btn_primary != null:
			dlg.btn_primary.no_fallback_draw = false
			dlg.btn_primary.bind_sprite(null, [], CANoticeDlg.POS_BTN_LEFT, lbl_ok, Vector2(96.0, 30.0), "red", false)
		if dlg.btn_secondary != null:
			dlg.btn_secondary.no_fallback_draw = false
			dlg.btn_secondary.bind_sprite(null, [], CANoticeDlg.POS_BTN_RIGHT, lbl_no, Vector2(96.0, 30.0), "blue", false)

	_active_confirm_dlg = dlg
	dlg.dialog_closed.connect(func(result_id: int) -> void:
		if _active_confirm_dlg == dlg:
			_active_confirm_dlg = null
		pop_modal(dlg)
		dlg.queue_free()
		if result_id == CANoticeDlg.CTRL_ID_OK:
			if on_confirm.is_valid():
				on_confirm.call()
		else:
			if on_cancel.is_valid():
				on_cancel.call()
	, CONNECT_ONE_SHOT)
	push_modal(dlg, true)
	return dlg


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


func _extract_window_id(wnd: Control) -> int:
	if wnd == null or not is_instance_valid(wnd):
		return 0
	if wnd is CAWndView:
		return (wnd as CAWndView).control_id
	return 0


func _sync_visibility() -> void:
	_sync_z_order_and_visibility()


# @c_ref: sub_A78EF9, sub_A78A1A, sub_A78A68 (ca_part2.c:474285-474601)
# Mirrors CWindowMan's doubly-linked list (this[5]) painter's order:
# dim backdrop (Etc/Dlg_Opacity, sub_A70510) at index 0, then _modal_stack
# bottom-to-top, then _loading_stack on top. Uses move_child order (z_index = 0).
func _sync_z_order_and_visibility() -> void:
	prune_invalid_modals()
	z_index = 0
	var has_any: bool = (not _modal_stack.is_empty()) or (not _loading_stack.is_empty())
	visible = has_any
	mouse_filter = Control.MOUSE_FILTER_STOP if has_any else Control.MOUSE_FILTER_IGNORE

	var use_sprite_dim: bool = dim_sprite_res != null and dim_sprite_res.is_valid() and _dim_sprite_rect != null and _dim_sprite_rect.texture != null
	if _dim_backdrop != null:
		_dim_backdrop.visible = has_any and not use_sprite_dim
		_dim_backdrop.z_index = 0
		if _dim_backdrop.visible:
			move_child(_dim_backdrop, 0)
	if _dim_sprite_rect != null:
		_dim_sprite_rect.visible = has_any and use_sprite_dim
		_dim_sprite_rect.z_index = 0
		if _dim_sprite_rect.visible:
			move_child(_dim_sprite_rect, 0)

	var idx: int = get_child_count() - 1
	for m: Control in _modal_stack:
		if m != null and is_instance_valid(m) and m.get_parent() == self:
			m.z_index = 0
			move_child(m, idx)
	for l: Control in _loading_stack:
		if l != null and is_instance_valid(l) and l.get_parent() == self:
			l.z_index = 0
			move_child(l, idx)
