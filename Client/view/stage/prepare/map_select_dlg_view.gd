# @orig_class: CMapSelectDialog, CMapSelectDialogStrategy, CMapSelectNormalStrategy, CMapSelectAIBattleStrategy, CMapSelectRPGStrategy, CMapSelectStageClearStrategy
# @port_phase: P3_3_LOBBY_PREPARE
class_name MapSelectDlgView
extends CAUIPanel

# Authentic Crazy Arcade Map Selection Dialog mirroring CMapSelectDialog (440x464 centered).
# Built cleanly on CACtrlImage (143x136 map preview), CACtrlListCombo, CACtrlLabel, and CACtrlButton.

signal map_confirmed(map_name: String)
signal dialog_closed

var all_maps: Array[String] = []
var _filtered: Array[String] = []
var _has_bg_sprite: bool = false
var _fallback_frame: PanelContainer = null
var _theme_combo: CACtrlListCombo = null
var _map_list: CACtrlListCombo = null
var _preview_img: CACtrlImage = null
var _preview_lbl: CACtrlLabel = null
var _desc_lbl: CACtrlLabel = null
var _btn_list_avail: CACtrlButton = null
var _btn_list_all: CACtrlButton = null
var _btn_ok: CACtrlButton = null
var _btn_cancel: CACtrlButton = null
var _btn_close: CACtrlButton = null
var _selected_map: String = ""
var _img_lib: CAImageLib = null


func _init() -> void:
	# CMapSelectDialog centered on 800x600: ~440x464 -> pos (180, 68)
	super._init(3380, Vector2(180.0, 68.0), Vector2(440.0, 464.0))
	visible = false
	draw_fallback_frame = false
	_build_ui()


func bind_image_lib(p_img_lib: CAImageLib) -> void:
	_img_lib = p_img_lib
	if p_img_lib == null:
		return
	var bg: CAImageResource = p_img_lib.load_sprite_candidates(CAUISkinRegistry.get_dialog_backgrounds("map_select"))
	_has_bg_sprite = (bg != null and bg.is_valid())
	if _has_bg_sprite:
		set_bg_image(bg, true)
		if size.x > 0.0 and size.y > 0.0:
			var centered := Vector2((800.0 - size.x) * 0.5, (600.0 - size.y) * 0.5)
			set_orig_pos(centered.x, centered.y)
		if _fallback_frame != null:
			_fallback_frame.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	else:
		if _fallback_frame != null:
			CAOrigUI.style_dialog_panel(_fallback_frame)
	CAUISkinRegistry.bind_tree_buttons(self, p_img_lib, {
		3383: "common_ok",
		3384: "common_cancel",
		3385: "prepare_map_list_avail",
		3386: "prepare_map_list_all",
		9999: "common_close",
	})
	_refresh_preview_visual()


func set_map_catalog(maps: Array) -> void:
	all_maps.clear()
	for m in maps:
		all_maps.append(str(m))
	_apply_filter(0)


func open_dialog(current_map: String = "") -> void:
	_selected_map = current_map
	_apply_filter(0)
	visible = true
	var dst_pos: Vector2 = orig_pos
	move_spring_to(dst_pos + Vector2(0.0, 24.0), dst_pos)


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _build_ui() -> void:
	_fallback_frame = PanelContainer.new()
	_fallback_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	CAOrigUI.style_dialog_panel(_fallback_frame)
	add_child(_fallback_frame)

	var title_lbl := CACtrlLabel.new(3387, "CHỌN BẢN ĐỒ THI ĐẤU", Vector2(20.0, 12.0))
	title_lbl.set_orig_rect(20.0, 12.0, 360.0, 22.0)
	title_lbl.apply_outline_style(14, Color(1.0, 0.96, 0.72), Color(0.05, 0.18, 0.42), 2)
	add_child(title_lbl)

	_btn_close = CACtrlButton.new(9999, Vector2(404.0, 10.0))
	_btn_close.bind_sprite(null, [], Vector2(404.0, 10.0), "×", Vector2(26.0, 24.0), "red", true)
	_btn_close.pressed.connect(close_dialog)
	add_child(_btn_close)

	# Filter buttons matching Dlg_PRE-SelMapBt_ListAvailable & ListAll
	_btn_list_all = CACtrlButton.new(3386, Vector2(22.0, 44.0))
	_btn_list_all.bind_sprite(null, [], Vector2(22.0, 44.0), "Tất cả", Vector2(96.0, 24.0), "blue", true)
	_btn_list_all.pressed.connect(func() -> void:
		if _theme_combo != null:
			_theme_combo.select_entry(0)
		_apply_filter(0)
	)
	add_child(_btn_list_all)

	_btn_list_avail = CACtrlButton.new(3385, Vector2(124.0, 44.0))
	_btn_list_avail.bind_sprite(null, [], Vector2(124.0, 44.0), "Chế độ này", Vector2(106.0, 24.0), "card", true)
	_btn_list_avail.pressed.connect(func() -> void: _apply_filter(1))
	add_child(_btn_list_avail)

	_theme_combo = CACtrlListCombo.new(3381, CACtrlListCombo.EListMode.MODE_COMBOBOX, Vector2(182.0, 24.0))
	_theme_combo.position = Vector2(236.0, 44.0)
	for th: String in ["Tất cả chủ đề", "Hải Tặc (Patrit)", "Làng (Village)", "Trại Lính (Camp)", "Rừng (Forest)", "Băng / Biển (Aqua)"]:
		_theme_combo.add_entry(th)
	_theme_combo.item_selected.connect(func(idx: int, _t: String) -> void: _apply_filter(idx))
	add_child(_theme_combo)

	# Map list on left (approx x=22..254, y=76..386)
	_map_list = CACtrlListCombo.new(3382, CACtrlListCombo.EListMode.MODE_LISTBOX, Vector2(234.0, 310.0))
	_map_list.position = Vector2(22.0, 76.0)
	_map_list.item_selected.connect(func(idx: int, _txt: String) -> void:
		if idx >= 0 and idx < _filtered.size():
			_selected_map = _filtered[idx]
			_refresh_preview_visual()
	)
	_map_list.item_activated.connect(func(idx: int, _t: String) -> void:
		if idx >= 0 and idx < _filtered.size():
			_selected_map = _filtered[idx]
			_confirm()
	)
	add_child(_map_list)

	# 143x136 C++ Map Preview box on right (x=270, y=82)
	_preview_img = CACtrlImage.new(3388, Vector2(270.0, 82.0), Vector2(143.0, 136.0))
	_preview_img.keep_aspect = true
	_preview_img.fallback_fill = Color(0.10, 0.28, 0.56, 0.55)
	_preview_img.fallback_border = Color(0.52, 0.80, 1.0, 0.85)
	add_child(_preview_img)

	_preview_lbl = CACtrlLabel.new(3389, "Chọn 1 bản đồ...", Vector2(268.0, 228.0))
	_preview_lbl.set_orig_rect(268.0, 228.0, 150.0, 24.0)
	_preview_lbl.apply_outline_style(12, Color(1.0, 0.94, 0.56), Color(0.05, 0.16, 0.36), 2, HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_CENTER)
	add_child(_preview_lbl)

	_desc_lbl = CACtrlLabel.new(3390, "", Vector2(268.0, 256.0))
	_desc_lbl.set_orig_rect(268.0, 256.0, 150.0, 128.0)
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_lbl.apply_outline_style(11, Color(0.92, 0.96, 1.0), Color(0.04, 0.14, 0.32), 1, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
	add_child(_desc_lbl)

	# Bottom OK / Cancel matching C++ CMapSelectDialog bottom actions
	_btn_ok = CACtrlButton.new(3383, Vector2(114.0, 404.0))
	_btn_ok.bind_sprite(null, [], Vector2(114.0, 404.0), "CHỌN MAP", Vector2(102.0, 34.0), "gold", true)
	_btn_ok.pressed.connect(_confirm)
	add_child(_btn_ok)

	_btn_cancel = CACtrlButton.new(3384, Vector2(228.0, 404.0))
	_btn_cancel.bind_sprite(null, [], Vector2(228.0, 404.0), "HỦY", Vector2(102.0, 34.0), "blue", true)
	_btn_cancel.pressed.connect(close_dialog)
	add_child(_btn_cancel)


func _refresh_preview_visual() -> void:
	if _selected_map.is_empty():
		return
	var m_info: Dictionary = CAOrigUI.get_map_vn_info(_selected_map)
	if _preview_lbl != null:
		_preview_lbl.text = "%s (%s)" % [str(m_info.get("name_vn", _selected_map)), str(m_info.get("theme_vn", ""))]
	if _desc_lbl != null:
		_desc_lbl.text = str(m_info.get("desc_vn", "Bản đồ thi đấu Boom Online."))
	if _preview_img != null:
		if _img_lib != null:
			var tres: CAImageResource = CAUISkinRegistry.resolve_theme_preview(_img_lib, _selected_map)
			_preview_img.bind_image(tres, Vector2(270.0, 82.0), false, false)
		else:
			_preview_img.bind_image(null)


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
		_refresh_preview_visual()


func _confirm() -> void:
	if not _selected_map.is_empty():
		map_confirmed.emit(_selected_map)
	close_dialog()
