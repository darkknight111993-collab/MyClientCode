# @orig_class: CMapSelectDialog, CMapSelectDialogStrategy, CMapSelectNormalStrategy, CMapSelectAIBattleStrategy, CMapSelectRPGStrategy, CMapSelectStageClearStrategy
# @port_phase: P3_3_LOBBY_PREPARE
class_name MapSelectDlgView
extends CAUIPanel

# Authentic Crazy Arcade Map Selection Dialog mirroring CMapSelectDialog
# (`Prepare/Dlg_PRE-SelMap_Renew` / `Prepare/Dlg_PRE-SelMap`, ca_part1.c:475238-475485).
# Zero-fallback discipline: never paints hand-drawn PanelContainer/StyleBoxFlat boxes
# when dialog sprites are missing on disk; preserves exact C hitboxes and outlined labels.

signal map_confirmed(map_name: String)
signal dialog_closed

const VISIBLE_ROWS: int = 21
const ROW_H: float = 14.0
const LIST_Y0: float = 124.0

var all_maps: Array[String] = []
var active_mode_id: int = GameplayEnums.EGameMode.MODE_NORMAL
var _only_available: bool = true
var _selected_theme_key: String = ""
var _filtered: Array[String] = []
var _theme_entries: Array[Dictionary] = []
var _bookmarked_maps: Dictionary = {}
var _scroll_top: int = 0
var _selected_map: String = ""
var _has_bg_sprite: bool = false
var _img_lib: CAImageLib = null

var _title_lbl: CACtrlLabel = null
var _mode_badge_lbl: CACtrlLabel = null
var _btn_close: CACtrlButton = null
var _btn_list_avail: CACtrlButton = null
var _btn_list_all: CACtrlButton = null
var _theme_opt: OptionButton = null
var _preview_img: CACtrlImage = null
var _preview_lbl: CACtrlLabel = null
var _desc_lbl: CACtrlLabel = null
var _count_lbl: CACtrlLabel = null
var _row_theme_imgs: Array[CACtrlImage] = []
var _row_btns: Array[CACtrlButton] = []
var _row_bm_btns: Array[CACtrlButton] = []
var _scroll_bar: CACtrlScrollBar = null
var _btn_ok: CACtrlButton = null
var _btn_cancel: CACtrlButton = null
var _last_click_row: int = -1
var _last_click_ms: int = 0


func _init() -> void:
	# CMapSelectDialog (Dlg_PRE-SelMap_Renew ~548x492 centered on 800x600 -> pos 126, 54)
	super._init(3380, Vector2(126.0, 54.0), Vector2(548.0, 492.0))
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
			var centered := Vector2(roundf((800.0 - size.x) * 0.5), roundf((600.0 - size.y) * 0.5))
			set_orig_pos(centered.x, centered.y)
	else:
		set_bg_image(null, false)

	CAUISkinRegistry.bind_tree_buttons(self, p_img_lib, {
		1: "common_ok",
		2: "common_cancel",
		1200: "prepare_map_list_avail",
		1201: "prepare_map_list_all",
		9999: "common_close",
	})
	if _scroll_bar != null:
		_scroll_bar.bind_sprites(p_img_lib)
		_scroll_bar.set_no_fallback_draw(true)
	if _title_lbl != null:
		_title_lbl.visible = not _has_bg_sprite
	_refresh_rows()
	_refresh_preview_visual()


func set_map_catalog(maps: Array) -> void:
	all_maps.clear()
	for m in maps:
		var s: String = str(m).strip_edges()
		if not s.is_empty() and not all_maps.has(s):
			all_maps.append(s)
	_rebuild_filtered_list(true)


func set_mode_id(p_mode_id: int) -> void:
	active_mode_id = p_mode_id
	if _mode_badge_lbl != null:
		_mode_badge_lbl.text = "Chế độ: %s" % CAOrigUI.get_mode_vn_name(active_mode_id)


func open_dialog(current_map: String = "", p_mode_id: int = -1) -> void:
	if p_mode_id >= 0:
		active_mode_id = p_mode_id
	_selected_map = current_map
	_only_available = true
	_selected_theme_key = ""
	if _mode_badge_lbl != null:
		_mode_badge_lbl.text = "Chế độ: %s" % CAOrigUI.get_mode_vn_name(active_mode_id)
	_rebuild_filtered_list(true)
	visible = true
	var dst_pos: Vector2 = orig_pos
	move_spring_to(dst_pos + Vector2(0.0, 20.0), dst_pos)


func close_dialog() -> void:
	visible = false
	dialog_closed.emit()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			if _scroll_bar != null:
				_scroll_bar.scroll_by(-3)
			accept_event()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if _scroll_bar != null:
				_scroll_bar.scroll_by(3)
			accept_event()


func _build_ui() -> void:
	# Header title (shown cleanly when sprite bg is absent)
	_title_lbl = CACtrlLabel.new(3387, "CHỌN BẢN ĐỒ THI ĐẤU", Vector2(26.0, 12.0))
	_title_lbl.set_orig_rect(26.0, 12.0, 420.0, 22.0)
	_title_lbl.apply_outline_style(14, Color(1.0, 0.96, 0.72), Color(0.05, 0.18, 0.42), 2)
	add_child(_title_lbl)

	_btn_close = CACtrlButton.new(9999, Vector2(514.0, 10.0))
	_btn_close.no_fallback_draw = true
	_btn_close.click_sound_wave = "Bt_c_Out"
	_btn_close.bind_sprite(null, [], Vector2(514.0, 10.0), "×", Vector2(24.0, 22.0), "red", true)
	_btn_close.pressed.connect(close_dialog)
	add_child(_btn_close)

	# Theme filter combo (left top above preview, transparent over sprite)
	_theme_opt = OptionButton.new()
	_theme_opt.position = Vector2(30.0, 65.0)
	_theme_opt.size = Vector2(174.0, 24.0)
	_style_transparent_option(_theme_opt)
	_theme_opt.item_selected.connect(_on_theme_opt_selected)
	add_child(_theme_opt)

	# CMapSelectDialog tabs: ListAvailable (ID 1200 @ 223,65) & ListAll (ID 1201 @ 363,65)
	_btn_list_avail = CACtrlButton.new(1200, Vector2(223.0, 65.0))
	_btn_list_avail.no_fallback_draw = true
	_btn_list_avail.click_sound_wave = "Bt_c_Pop"
	_btn_list_avail.bind_sprite(null, [], Vector2(223.0, 65.0), "★ Chế độ này", Vector2(130.0, 24.0), "gold", true)
	_btn_list_avail.pressed.connect(func() -> void:
		_only_available = true
		_selected_theme_key = ""
		_rebuild_filtered_list(true)
	)
	add_child(_btn_list_avail)

	_btn_list_all = CACtrlButton.new(1201, Vector2(363.0, 65.0))
	_btn_list_all.no_fallback_draw = true
	_btn_list_all.click_sound_wave = "Bt_c_Pop"
	_btn_list_all.bind_sprite(null, [], Vector2(363.0, 65.0), "Tất cả map", Vector2(130.0, 24.0), "blue", true)
	_btn_list_all.pressed.connect(func() -> void:
		_only_available = false
		_selected_theme_key = ""
		_rebuild_filtered_list(true)
	)
	add_child(_btn_list_all)

	# Left column info above preview (x=30..173, y=96..282)
	_mode_badge_lbl = CACtrlLabel.new(3388, "Chế độ: Thường", Vector2(30.0, 96.0))
	_mode_badge_lbl.set_orig_rect(30.0, 96.0, 152.0, 20.0)
	_mode_badge_lbl.apply_outline_style(10, Color(0.68, 0.94, 1.0), Color(0.04, 0.14, 0.34), 2)
	add_child(_mode_badge_lbl)

	_preview_lbl = CACtrlLabel.new(3389, "Chọn 1 bản đồ...", Vector2(30.0, 120.0))
	_preview_lbl.set_orig_rect(30.0, 120.0, 152.0, 34.0)
	_preview_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview_lbl.apply_outline_style(12, Color(1.0, 0.94, 0.56), Color(0.05, 0.16, 0.36), 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
	add_child(_preview_lbl)

	_desc_lbl = CACtrlLabel.new(3390, "", Vector2(30.0, 158.0))
	_desc_lbl.set_orig_rect(30.0, 158.0, 152.0, 122.0)
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_lbl.apply_outline_style(10, Color(0.92, 0.96, 1.0), Color(0.04, 0.14, 0.32), 2, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
	add_child(_desc_lbl)

	# CMapSelectDialog Preview Image on LEFT (ca_part1.c:475398 -> 30, 289, 143x136)
	_preview_img = CACtrlImage.new(3391, Vector2(30.0, 289.0), Vector2(143.0, 136.0))
	_preview_img.keep_aspect = true
	_preview_img.fallback_fill = Color(0.0, 0.0, 0.0, 0.0)
	_preview_img.fallback_border = Color(0.0, 0.0, 0.0, 0.0)
	add_child(_preview_img)

	_count_lbl = CACtrlLabel.new(3392, "0 bản đồ", Vector2(195.0, 102.0))
	_count_lbl.set_orig_rect(195.0, 102.0, 290.0, 18.0)
	_count_lbl.apply_outline_style(10, Color(0.84, 0.96, 1.0), Color(0.04, 0.14, 0.34), 2)
	add_child(_count_lbl)

	# CMapSelectDialog 21 virtualized rows:
	# Theme icon (1800..1820 @ 193, 123+14*i, 21x14)
	# Map name button (1600..1620 @ 216, 124+14*i, 254x14)
	# Bookmark toggle (3000..3020 @ 474, 124+14*i, 21x14)
	_row_theme_imgs.clear()
	_row_btns.clear()
	_row_bm_btns.clear()
	for i: int in range(VISIBLE_ROWS):
		var ry: float = LIST_Y0 + float(i) * ROW_H

		var t_img := CACtrlImage.new(1800 + i, Vector2(193.0, ry - 1.0), Vector2(21.0, 14.0))
		t_img.keep_aspect = true
		t_img.fallback_fill = Color(0.0, 0.0, 0.0, 0.0)
		t_img.fallback_border = Color(0.0, 0.0, 0.0, 0.0)
		t_img.visible = false
		add_child(t_img)
		_row_theme_imgs.append(t_img)

		var row_i: int = i
		var rbtn := CACtrlButton.new(1600 + i, Vector2(216.0, ry))
		rbtn.no_fallback_draw = true
		rbtn.click_sound_wave = "Bt_c_Click"
		rbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		rbtn.bind_sprite(null, [], Vector2(216.0, ry), "", Vector2(254.0, ROW_H), "card", true)
		rbtn.add_theme_font_size_override("font_size", 10)
		rbtn.visible = false
		rbtn.pressed.connect(func() -> void: _on_row_clicked(row_i))
		add_child(rbtn)
		_row_btns.append(rbtn)

		var bm_btn := CACtrlButton.new(3000 + i, Vector2(474.0, ry))
		bm_btn.no_fallback_draw = true
		bm_btn.click_sound_wave = "Bt_c_Pop"
		bm_btn.bind_sprite(null, [], Vector2(474.0, ry), "☆", Vector2(21.0, ROW_H), "card", true)
		bm_btn.add_theme_font_size_override("font_size", 10)
		bm_btn.visible = false
		bm_btn.pressed.connect(func() -> void: _on_bookmark_toggled(row_i))
		add_child(bm_btn)
		_row_bm_btns.append(bm_btn)

	# CMapSelectDialog vertical scrollbar (ID 1000 @ 500, 124, 19x303)
	_scroll_bar = CACtrlScrollBar.new(1000, CACtrlScrollBar.EOrientation.VERTICAL, Vector2(19.0, 303.0))
	_scroll_bar.position = Vector2(500.0, 124.0)
	_scroll_bar.set_no_fallback_draw(true)
	_scroll_bar.scroll_changed.connect(func(new_pos: int) -> void:
		_scroll_top = new_pos
		_refresh_rows()
	)
	add_child(_scroll_bar)

	# CMapSelectDialog bottom buttons: OK (ID 1 @ 160, 447), Cancel (ID 2 @ 277, 447)
	_btn_ok = CACtrlButton.new(1, Vector2(160.0, 447.0))
	_btn_ok.no_fallback_draw = true
	_btn_ok.click_sound_wave = "Bt_c_Success"
	_btn_ok.bind_sprite(null, [], Vector2(160.0, 447.0), "CHỌN MAP", Vector2(104.0, 32.0), "gold", true)
	_btn_ok.pressed.connect(_confirm)
	add_child(_btn_ok)

	_btn_cancel = CACtrlButton.new(2, Vector2(277.0, 447.0))
	_btn_cancel.no_fallback_draw = true
	_btn_cancel.click_sound_wave = "Bt_c_Cancle"
	_btn_cancel.bind_sprite(null, [], Vector2(277.0, 447.0), "HỦY", Vector2(104.0, 32.0), "blue", true)
	_btn_cancel.pressed.connect(close_dialog)
	add_child(_btn_cancel)


func _style_transparent_option(opt: OptionButton) -> void:
	if opt == null:
		return
	var empty := StyleBoxEmpty.new()
	opt.add_theme_stylebox_override("normal", empty)
	opt.add_theme_stylebox_override("hover", empty)
	opt.add_theme_stylebox_override("pressed", empty)
	opt.add_theme_stylebox_override("focus", empty)
	opt.add_theme_color_override("font_color", Color(1.0, 0.96, 0.72))
	opt.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.86))
	opt.add_theme_color_override("font_outline_color", Color(0.04, 0.14, 0.34))
	opt.add_theme_constant_override("outline_size", 2)
	opt.add_theme_font_size_override("font_size", 11)


func _sync_tab_labels() -> void:
	if _btn_list_avail != null and not _btn_list_avail.has_orig_sprite:
		_btn_list_avail.text = ("★ " if _only_available else "") + "Chế độ này"
		_btn_list_avail.add_theme_color_override("font_color", Color(1.0, 0.92, 0.25) if _only_available else Color(0.84, 0.94, 1.0))
	if _btn_list_all != null and not _btn_list_all.has_orig_sprite:
		_btn_list_all.text = ("★ " if not _only_available else "") + "Tất cả map"
		_btn_list_all.add_theme_color_override("font_color", Color(1.0, 0.92, 0.25) if not _only_available else Color(0.84, 0.94, 1.0))


func _rebuild_filtered_list(refresh_themes: bool) -> void:
	_sync_tab_labels()
	var mode_pool: Array[String] = CAOrigUI.get_maps_for_mode(active_mode_id, all_maps, _only_available)
	if refresh_themes:
		_theme_entries = CAOrigUI.get_themes_for_maps(mode_pool)
		if _theme_opt != null:
			_theme_opt.clear()
			_theme_opt.add_item("Tất cả chủ đề (%d)" % mode_pool.size(), 0)
			for i: int in range(_theme_entries.size()):
				var te: Dictionary = _theme_entries[i]
				var t_label: String = str(te.get("sub_category_vi", te.get("theme_vn", ""))).strip_edges()
				if t_label.is_empty():
					t_label = str(te.get("theme_key", ""))
				_theme_opt.add_item("%s (%d)" % [t_label, int(te.get("count", 0))], i + 1)
			_theme_opt.select(0)

	_filtered.clear()
	var bookmarked: Array[String] = []
	var regular: Array[String] = []
	for m: String in mode_pool:
		if not _selected_theme_key.is_empty():
			var mi: Dictionary = CAOrigUI.get_map_vn_info(m)
			var tk: String = str(mi.get("theme_key", "")).to_lower()
			if tk != _selected_theme_key:
				continue
		if _bookmarked_maps.has(m):
			bookmarked.append(m)
		else:
			regular.append(m)
	for bm: String in bookmarked:
		_filtered.append(bm)
	for rm: String in regular:
		_filtered.append(rm)

	if _filtered.is_empty():
		_selected_map = ""
		_scroll_top = 0
	else:
		var sel_idx: int = _filtered.find(_selected_map)
		if sel_idx < 0:
			sel_idx = 0
			_selected_map = _filtered[0]
		var max_scroll: int = maxi(0, _filtered.size() - VISIBLE_ROWS)
		_scroll_top = clampi(sel_idx - 4, 0, max_scroll)

	if _scroll_bar != null:
		var max_sc: int = maxi(0, _filtered.size() - VISIBLE_ROWS)
		_scroll_bar.configure_range(0, max_sc, VISIBLE_ROWS, 1)
		_scroll_bar.set_scroll_pos(_scroll_top, false)

	if _count_lbl != null:
		var scope_txt: String = "phù hợp chế độ" if _only_available else "tất cả"
		_count_lbl.text = "%d bản đồ (%s)" % [_filtered.size(), scope_txt]

	_refresh_rows()
	_refresh_preview_visual()


func _on_theme_opt_selected(idx: int) -> void:
	if idx <= 0 or (idx - 1) >= _theme_entries.size():
		_selected_theme_key = ""
	else:
		_selected_theme_key = str(_theme_entries[idx - 1].get("theme_key", "")).to_lower()
	_rebuild_filtered_list(false)


func _refresh_rows() -> void:
	for i: int in range(VISIBLE_ROWS):
		var list_i: int = _scroll_top + i
		var t_img: CACtrlImage = _row_theme_imgs[i]
		var rbtn: CACtrlButton = _row_btns[i]
		var bm_btn: CACtrlButton = _row_bm_btns[i]
		if list_i < 0 or list_i >= _filtered.size():
			t_img.visible = false
			rbtn.visible = false
			bm_btn.visible = false
			continue
		var map_id: String = _filtered[list_i]
		var m_info: Dictionary = CAOrigUI.get_map_vn_info(map_id)
		var is_sel: bool = (map_id == _selected_map)
		var is_bm: bool = _bookmarked_maps.has(map_id)

		t_img.visible = true
		if _img_lib != null:
			var tkey: String = str(m_info.get("theme_key", ""))
			var icon_cands: Array[String] = []
			if not tkey.is_empty():
				icon_cands.append("Theme/%s" % tkey)
				icon_cands.append("Theme/%s" % tkey.capitalize())
			var tres: CAImageResource = _img_lib.load_sprite_candidates(icon_cands) if not icon_cands.is_empty() else null
			t_img.bind_image(tres, t_img.orig_pos, false, false)

		rbtn.visible = true
		var vn_name: String = str(m_info.get("name_vn", map_id))
		var sub_cat_vi: String = str(m_info.get("sub_category_vi", m_info.get("theme_vn", ""))).strip_edges()
		var cat_vi: String = str(m_info.get("category_vi", "")).strip_edges()
		var group_vn: String = sub_cat_vi if not sub_cat_vi.is_empty() else cat_vi
		var prefix_mark: String = "▶ " if is_sel else "  "
		var row_label: String = "%s%s" % [prefix_mark, vn_name]
		if not group_vn.is_empty() and not vn_name.contains(group_vn):
			row_label = "%s%s [%s]" % [prefix_mark, vn_name, group_vn]
		rbtn.text = row_label
		rbtn.add_theme_color_override("font_color", Color(1.0, 0.92, 0.25) if is_sel else Color(0.92, 0.97, 1.0))

		bm_btn.visible = true
		if _img_lib != null:
			var bm_ok: bool = CAUISkinRegistry.bind_button(bm_btn, _img_lib, "prepare_map_bookmark", "★" if is_bm else "☆", Vector2(21.0, ROW_H), "gold" if is_bm else "card", true)
			if not bm_ok:
				bm_btn.text = "★" if is_bm else "☆"
		else:
			bm_btn.text = "★" if is_bm else "☆"
		bm_btn.add_theme_color_override("font_color", Color(1.0, 0.88, 0.22) if is_bm else Color(0.70, 0.80, 0.92))


func _on_row_clicked(row_idx: int) -> void:
	var list_i: int = _scroll_top + row_idx
	if list_i < 0 or list_i >= _filtered.size():
		return
	var now_ms: int = Time.get_ticks_msec()
	var is_double: bool = (list_i == _last_click_row and (now_ms - _last_click_ms) <= 380)
	_last_click_row = list_i
	_last_click_ms = now_ms
	_selected_map = _filtered[list_i]
	_refresh_rows()
	_refresh_preview_visual()
	if is_double:
		_confirm()


func _on_bookmark_toggled(row_idx: int) -> void:
	var list_i: int = _scroll_top + row_idx
	if list_i < 0 or list_i >= _filtered.size():
		return
	var map_id: String = _filtered[list_i]
	if _bookmarked_maps.has(map_id):
		_bookmarked_maps.erase(map_id)
	else:
		_bookmarked_maps[map_id] = true
	_rebuild_filtered_list(false)


func _refresh_preview_visual() -> void:
	if _selected_map.is_empty():
		if _preview_lbl != null:
			_preview_lbl.text = "Chưa có bản đồ"
		if _desc_lbl != null:
			_desc_lbl.text = "Không có bản đồ phù hợp bộ lọc hiện tại."
		if _preview_img != null:
			_preview_img.bind_image(null)
		return
	var m_info: Dictionary = CAOrigUI.get_map_vn_info(_selected_map)
	var vn_name: String = str(m_info.get("name_vn", _selected_map))
	var cat_vi: String = str(m_info.get("category_vi", "")).strip_edges()
	var sub_cat_vi: String = str(m_info.get("sub_category_vi", m_info.get("theme_vn", ""))).strip_edges()
	var group_txt: String = sub_cat_vi
	if not cat_vi.is_empty() and not sub_cat_vi.is_empty() and cat_vi.to_lower() != sub_cat_vi.to_lower():
		group_txt = "%s · %s" % [cat_vi, sub_cat_vi]
	elif group_txt.is_empty():
		group_txt = cat_vi
	if _preview_lbl != null:
		_preview_lbl.text = "%s\n[%s]" % [vn_name, group_txt] if not group_txt.is_empty() else vn_name
	if _desc_lbl != null:
		var max_p: int = int(m_info.get("max_players", 8))
		var teams_cnt: int = int(m_info.get("w1_teams", 8))
		_desc_lbl.text = "%s\nTối đa: %d người (%d đội)\nMã map: %s" % [
			str(m_info.get("desc_vn", "Bản đồ thi đấu Boom Online.")),
			max_p,
			teams_cnt,
			_selected_map,
		]
	if _preview_img != null:
		if _img_lib != null:
			var tres: CAImageResource = CAUISkinRegistry.resolve_theme_preview(_img_lib, _selected_map)
			_preview_img.bind_image(tres, Vector2(30.0, 289.0), false, false)
		else:
			_preview_img.bind_image(null)


func _confirm() -> void:
	if not _selected_map.is_empty():
		map_confirmed.emit(_selected_map)
	close_dialog()
