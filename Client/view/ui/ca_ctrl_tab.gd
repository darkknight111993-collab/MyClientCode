# @orig_class: CCtrlTab, CCtrlTabExt, CUITab
# @port_phase: P2_UI_CORE
class_name CACtrlTab
extends Control

# Mirrors CCtrlTab / CCtrlTabExt / CUITab (Client/sim/ui/ui_tab.gd).
# Supports original Crazy Arcade tab sprites or styled tab buttons with automatic page visibility switching.

signal tab_selected(tab_index: int)

var control_id: int = 0
var sim_tab: UITab = null
var active_index: int = 0
var tab_spacing: float = 4.0
var default_tab_size: Vector2 = Vector2(88.0, 28.0)

var _tab_list: CATabWithTextList = CATabWithTextList.new() # CTabWithTextList (sub_9078AF)
var _tab_buttons: Array[CACtrlButton] = []
var _tab_pages: Dictionary = {} # tab_index -> Control
var _tab_row: HBoxContainer = null


func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO, p_size: Vector2 = Vector2(400.0, 30.0)) -> void:
	control_id = p_id
	position = p_pos
	size = p_size
	custom_minimum_size = p_size

	_tab_row = HBoxContainer.new()
	_tab_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tab_row.add_theme_constant_override("separation", int(tab_spacing))
	add_child(_tab_row)


func bind_sim_tab(p_sim: UITab) -> void:
	sim_tab = p_sim
	clear_tabs()
	if sim_tab != null:
		for title: String in sim_tab.tab_titles:
			add_tab(title)
		select_tab(sim_tab.active_tab_index, false)


func clear_tabs() -> void:
	_tab_list.clear(true)
	_tab_buttons.clear()
	_tab_pages.clear()
	active_index = 0
	_tab_list.init_list(_tab_row)


func add_tab(title: String, img_lib: CAImageLib = null, sprite_candidates: Array = [], page_ctrl: Control = null) -> int:
	if not _tab_list.initialized:
		_tab_list.init_list(_tab_row)
	var idx: int = _tab_buttons.size()
	var btn := CACtrlButton.new(idx + 1, Vector2.ZERO)
	btn.bind_sprite(img_lib, sprite_candidates, Vector2.ZERO, title, default_tab_size, "blue", false)
	btn.pressed.connect(func() -> void: select_tab(idx, true))
	_tab_list.register_button(idx + 1, btn, title)
	_tab_buttons.append(btn)
	if page_ctrl != null:
		_tab_pages[idx] = page_ctrl
	if sim_tab != null and sim_tab.tab_titles.size() <= idx:
		sim_tab.add_tab(title)
	_refresh_visuals()
	return idx


func attach_page(tab_index: int, page_ctrl: Control) -> void:
	_tab_pages[tab_index] = page_ctrl
	_refresh_visuals()


func select_tab(index: int, emit_sig: bool = true) -> void:
	if _tab_buttons.is_empty():
		return
	var clamped: int = clampi(index, 0, _tab_buttons.size() - 1)
	active_index = clamped
	_tab_list.select_tab(clamped + 1, false)
	if sim_tab != null:
		sim_tab.select_tab(clamped)
	_refresh_visuals()
	if emit_sig:
		tab_selected.emit(active_index)


func _refresh_visuals() -> void:
	for i in range(_tab_buttons.size()):
		var b: CACtrlButton = _tab_buttons[i]
		var is_active: bool = (i == active_index)
		if b != null:
			b.enable_btn(not is_active)
			if not b.has_orig_sprite:
				CAOrigUI.style_button(b, "gold" if is_active else "blue")
	for raw_idx in _tab_pages.keys():
		var ctrl: Control = _tab_pages[raw_idx] as Control
		if ctrl != null:
			ctrl.visible = (int(raw_idx) == active_index)
