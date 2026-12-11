# @orig_class: CUIScrollBar, CUIListBox, CUIComboBox
# @port_phase: P2_UI_CORE
class_name CACtrlListCombo
extends Control

# View-layer scrollable ListBox & dropdown ComboBox + synced ScrollBar mirroring:
#   - CUIScrollBar (Client/sim/ui/ui_scroll_bar.gd)
#   - CUIListBox   (Client/sim/ui/ui_list_box.gd)
#   - CUIComboBox  (Client/sim/ui/ui_combo_box.gd)

signal item_selected(index: int, label_text: String)
signal item_activated(index: int, label_text: String)
signal scroll_changed(pos: int)

enum EListMode {
	MODE_LISTBOX = 0,
	MODE_COMBOBOX = 1,
}

var control_id: int = 0
var list_mode: int = EListMode.MODE_LISTBOX
var sim_list: UIListBox = null
var sim_combo: UIComboBox = null
var sim_scroll: UIScrollBar = null

var _item_list: ItemList = null
var _option_btn: OptionButton = null


func _init(p_id: int = 0, p_mode: int = EListMode.MODE_LISTBOX, p_size: Vector2 = Vector2(220.0, 140.0)) -> void:
	control_id = p_id
	list_mode = p_mode
	size = p_size
	custom_minimum_size = p_size
	_build_inner()


func _build_inner() -> void:
	for ch in get_children():
		ch.queue_free()
	_item_list = null
	_option_btn = null

	if list_mode == EListMode.MODE_COMBOBOX:
		_option_btn = OptionButton.new()
		_option_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
		_option_btn.add_theme_font_size_override("font_size", 12)
		_option_btn.item_selected.connect(_on_combo_selected)
		add_child(_option_btn)
	else:
		_item_list = ItemList.new()
		_item_list.set_anchors_preset(Control.PRESET_FULL_RECT)
		_item_list.add_theme_font_size_override("font_size", 12)
		_item_list.add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.95, 0.98, 1.0, 0.96), Color(0.24, 0.56, 0.90), 6, 2, 4, 4, 0))
		_item_list.add_theme_color_override("font_color", Color(0.08, 0.20, 0.44))
		_item_list.add_theme_color_override("font_selected_color", Color(1.0, 0.98, 0.90))
		_item_list.item_selected.connect(_on_list_selected)
		_item_list.item_activated.connect(_on_list_activated)
		add_child(_item_list)
		var vbar: VScrollBar = _item_list.get_v_scroll_bar()
		if vbar != null:
			vbar.value_changed.connect(_on_vbar_changed)


func bind_sim_list(p_list: UIListBox, p_scroll: UIScrollBar = null) -> void:
	sim_list = p_list
	sim_scroll = p_scroll
	if list_mode != EListMode.MODE_LISTBOX:
		list_mode = EListMode.MODE_LISTBOX
		_build_inner()
	sync_from_sim()


func bind_sim_combo(p_combo: UIComboBox) -> void:
	sim_combo = p_combo
	if list_mode != EListMode.MODE_COMBOBOX:
		list_mode = EListMode.MODE_COMBOBOX
		_build_inner()
	sync_from_sim()


func clear_items() -> void:
	if _item_list != null:
		_item_list.clear()
	if _option_btn != null:
		_option_btn.clear()
	if sim_list != null:
		sim_list.rows.clear()
		sim_list.selected_index = -1
	if sim_combo != null:
		sim_combo.items.clear()
		sim_combo.selected_index = -1


func add_entry(label_text: String) -> int:
	if list_mode == EListMode.MODE_COMBOBOX and _option_btn != null:
		_option_btn.add_item(label_text)
		var idx: int = _option_btn.item_count - 1
		if sim_combo != null and sim_combo.items.size() <= idx:
			sim_combo.add_item(label_text)
		return idx
	if _item_list != null:
		var idx2: int = _item_list.add_item(label_text)
		if sim_list != null and sim_list.rows.size() <= idx2:
			sim_list.add_row(label_text)
		return idx2
	return -1


func select_entry(index: int) -> void:
	if list_mode == EListMode.MODE_COMBOBOX and _option_btn != null:
		if index >= 0 and index < _option_btn.item_count:
			_option_btn.select(index)
			if sim_combo != null:
				sim_combo.select_index(index)
	elif _item_list != null:
		if index >= 0 and index < _item_list.item_count:
			_item_list.select(index)
			if sim_list != null:
				sim_list.select_row(index)


func sync_from_sim() -> void:
	if list_mode == EListMode.MODE_COMBOBOX and sim_combo != null and _option_btn != null:
		_option_btn.clear()
		for txt: String in sim_combo.items:
			_option_btn.add_item(txt)
		if sim_combo.selected_index >= 0 and sim_combo.selected_index < _option_btn.item_count:
			_option_btn.select(sim_combo.selected_index)
	elif sim_list != null and _item_list != null:
		_item_list.clear()
		for row in sim_list.rows:
			_item_list.add_item(str(row))
		if sim_list.selected_index >= 0 and sim_list.selected_index < _item_list.item_count:
			_item_list.select(sim_list.selected_index)


func _on_list_selected(idx: int) -> void:
	if sim_list != null:
		sim_list.select_row(idx)
	var txt: String = _item_list.get_item_text(idx) if _item_list != null and idx >= 0 else ""
	item_selected.emit(idx, txt)


func _on_list_activated(idx: int) -> void:
	if sim_list != null:
		sim_list.select_row(idx)
	var txt: String = _item_list.get_item_text(idx) if _item_list != null and idx >= 0 else ""
	item_activated.emit(idx, txt)


func _on_combo_selected(idx: int) -> void:
	if sim_combo != null:
		sim_combo.select_index(idx)
	var txt: String = _option_btn.get_item_text(idx) if _option_btn != null and idx >= 0 else ""
	item_selected.emit(idx, txt)


func _on_vbar_changed(val: float) -> void:
	var ipos: int = int(round(val))
	if sim_scroll != null:
		sim_scroll.set_scroll_pos(ipos)
	if sim_list != null:
		sim_list.scroll_offset = ipos
	scroll_changed.emit(ipos)
