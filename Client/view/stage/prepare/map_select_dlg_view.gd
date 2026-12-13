# @orig_class: CMapSelectDialog, CMapSelectDialogStrategy, CMapSelectNormalStrategy, CMapSelectAIBattleStrategy, CMapSelectRPGStrategy, CMapSelectStageClearStrategy
# @port_phase: P3_3_LOBBY_PREPARE
class_name MapSelectDlgView
extends CAUIPanel

# Authentic Crazy Arcade Map Selection Dialog mirroring CMapSelectDialog + strategies.
# Built on G2 controls: CACtrlListCombo (theme filter + map list), CACtrlButton.

signal map_confirmed(map_name: String)
signal dialog_closed

var all_maps: Array[String] = []
var _filtered: Array[String] = []
var _theme_combo: CACtrlListCombo = null
var _map_list: CACtrlListCombo = null
var _preview_lbl: Label = null
var _selected_map: String = ""


func _init() -> void:
	super._init(3380, Vector2(160.0, 90.0), Vector2(480.0, 410.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	if p_img_lib == null:
		return
	var bg: CAImageResource = p_img_lib.load_sprite_candidates([
		"Prepare/Dlg_PRE-SelMap_Renew",
		"Prepare/Dlg_PRE-SelMap",
	])
	if bg != null and bg.is_valid():
		set_bg_image(bg)
	CAUISkinRegistry.bind_tree_buttons(self, p_img_lib, {
		3383: "common_ok",
		3384: "common_cancel",
	})


func set_map_catalog(maps: Array) -> void:
	all_maps.clear()
	for m in maps:
		all_maps.append(str(m))
	_apply_filter(0)


func open_dialog(current_map: String = "") -> void:
	_selected_map = current_map
	_apply_filter(0)
	visible = true
	move_spring_to(Vector2(160.0, 90.0), Vector2(160.0, 64.0))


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

	vb.add_child(CAOrigUI.make_dialog_header("CHỌN BẢN ĐỒ THI ĐẤU (CMapSelectDialog)", Callable(self, "close_dialog")))

	_theme_combo = CACtrlListCombo.new(3381, CACtrlListCombo.EListMode.MODE_COMBOBOX, Vector2(448.0, 28.0))
	for th: String in ["Tất cả bản đồ", "Hải Tặc (Patrit)", "Làng (Village)", "Trại Lính (Camp)", "Rừng (Forest)", "Băng / Đại Dương (Aqua/Ice)"]:
		_theme_combo.add_entry(th)
	_theme_combo.item_selected.connect(func(idx: int, _t: String) -> void: _apply_filter(idx))
	vb.add_child(_theme_combo)

	_map_list = CACtrlListCombo.new(3382, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(448.0, 224.0))
	_map_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_list.item_selected.connect(func(idx: int, txt: String) -> void:
		if idx >= 0 and idx < _filtered.size():
			_selected_map = _filtered[idx]
			_preview_lbl.text = "Đã chọn bản đồ: %s (%s)" % [_selected_map, txt]
	)
	_map_list.item_activated.connect(func(idx: int, _t: String) -> void:
		if idx >= 0 and idx < _filtered.size():
			_selected_map = _filtered[idx]
			_confirm()
	)
	vb.add_child(_map_list)

	_preview_lbl = Label.new()
	_preview_lbl.text = "Chọn 1 bản đồ từ danh sách..."
	CAOrigUI.style_label_body(_preview_lbl, 12, Color(0.95, 0.98, 1.0))
	vb.add_child(_preview_lbl)

	var brow := HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 12)
	vb.add_child(brow)

	var btn_ok := CACtrlButton.new(3383, Vector2.ZERO)
	btn_ok.bind_sprite(null, [], Vector2.ZERO, "CHỌN MAP", Vector2(130.0, 32.0), "gold", false)
	btn_ok.pressed.connect(_confirm)
	brow.add_child(btn_ok)

	var btn_cancel := CACtrlButton.new(3384, Vector2.ZERO)
	btn_cancel.bind_sprite(null, [], Vector2.ZERO, "HỦY", Vector2(100.0, 32.0), "blue", false)
	btn_cancel.pressed.connect(close_dialog)
	brow.add_child(btn_cancel)


func _apply_filter(theme_idx: int) -> void:
	_filtered.clear()
	_map_list.clear_items()
	for m: String in all_maps:
		var ml: String = m.to_lower()
		var ok: bool = true
		match theme_idx:
			1: ok = ml.contains("patrit") or ml.contains("pirate")
			2: ok = ml.contains("village")
			3: ok = ml.contains("camp")
			4: ok = ml.contains("forest")
			5: ok = ml.contains("aqua") or ml.contains("ice")
		if ok:
			_filtered.append(m)
			_map_list.add_entry(m)
	if not _filtered.is_empty():
		var sel: int = maxi(0, _filtered.find(_selected_map))
		_map_list.select_entry(sel)
		_selected_map = _filtered[sel]
		_preview_lbl.text = "Đã chọn bản đồ: " + _selected_map


func _confirm() -> void:
	if not _selected_map.is_empty():
		map_confirmed.emit(_selected_map)
	close_dialog()
