# @orig_class: CSelectServerStage_Paginator, CCtrlPaginator
# @port_phase: P2_UI_CORE
class_name CACtrlPaginator
extends Control

# Reusable Crazy Arcade Pagination Control supporting two modes:
#   - MODE_NUMBERED_5: Authentic 5-page-group sprite bar (< [1][2][3][4][5] >)
#     with CH_Bt_Left, CH_Bt_ChNum, CH_NuBg digits, and CH_Bt_Right.
#   - MODE_COMPACT: Prev / "Trang X / Y" / Next strip for Shop, Inventory, Prepare grids.

signal page_changed(page_index: int)
signal group_shifted(new_group: int)

enum EPaginatorMode {
	MODE_NUMBERED_5 = 0,
	MODE_COMPACT = 1,
}

const DEFAULT_GROUP_SIZE: int = 5

var control_id: int = 0
var mode: int = EPaginatorMode.MODE_NUMBERED_5
var current_page: int = 0
var total_pages: int = 1
var total_items: int = 0
var items_per_page: int = 8
var page_group: int = 0
var page_group_size: int = DEFAULT_GROUP_SIZE
var num_y_offset: float = 3.0
var no_fallback_draw: bool = false

var compact_unit_label: String = ""
var compact_btn_size: Vector2 = Vector2(88.0, 26.0)
var compact_font_size: int = 12
var compact_variant: String = "blue"
var compact_label_color: Color = Color(1.0, 0.96, 0.80)
var compact_prev_text: String = "◀ Trước"
var compact_next_text: String = "Sau ▶"

var img_lib: CAImageLib = null
var _left_cands: Array = ["SelectServerStage/CH_Bt_Left"]
var _right_cands: Array = ["SelectServerStage/CH_Bt_Right"]
var _num_cands: Array = ["SelectServerStage/CH_NuBg"]
var _digit_cands: Array = ["SelectServerStage/CH_Bt_ChNum"]
var _spr_num_btn: CAImageResource = null
var _spr_digit_bg: CAImageResource = null

var _btn_left: CACtrlButton = null
var _btn_right: CACtrlButton = null
var _num_btns: Array[CACtrlButton] = []
var _num_lbls: Array[Label] = []
var _digit_overlay: Control = null

var _compact_hbox: HBoxContainer = null
var _compact_lbl: Label = null


func _init(
	p_id: int = 0,
	p_mode: int = EPaginatorMode.MODE_NUMBERED_5,
	p_pos: Vector2 = Vector2.ZERO,
	p_size: Vector2 = Vector2.ZERO
) -> void:
	control_id = p_id
	mode = p_mode
	position = p_pos
	if p_size != Vector2.ZERO:
		size = p_size
		custom_minimum_size = p_size
	elif mode == EPaginatorMode.MODE_NUMBERED_5:
		size = Vector2(214.0, 28.0)
		custom_minimum_size = size
	else:
		size = Vector2(280.0, 28.0)
		custom_minimum_size = Vector2(0.0, 28.0)
	_build_inner()


func set_no_fallback_draw(flag: bool) -> void:
	no_fallback_draw = flag
	if _btn_left != null:
		_btn_left.no_fallback_draw = flag
	if _btn_right != null:
		_btn_right.no_fallback_draw = flag
	for p_btn: CACtrlButton in _num_btns:
		p_btn.no_fallback_draw = flag
	_refresh_visuals()


func _build_inner() -> void:
	for ch: Node in get_children():
		ch.queue_free()
	_btn_left = null
	_btn_right = null
	_num_btns.clear()
	_num_lbls.clear()
	_digit_overlay = null
	_compact_hbox = null
	_compact_lbl = null

	if mode == EPaginatorMode.MODE_NUMBERED_5:
		_btn_left = CACtrlButton.new(control_id + 1, Vector2(0.0, 0.0))
		_btn_left.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
		_btn_left.no_fallback_draw = no_fallback_draw
		_btn_left.click_sound_wave = "Bt_c_Pop"
		_btn_left.hover_sound_wave = "Bt_r_Default"
		_btn_left.bind_sprite(null, [], Vector2(0.0, 0.0), "◀", Vector2(26.0, 24.0), "blue", true)
		_btn_left.pressed.connect(func() -> void: shift_group(-page_group_size, true))
		add_child(_btn_left)

		for pi: int in range(page_group_size):
			var px: float = 31.0 + 30.0 * float(pi)
			var py: float = num_y_offset
			var p_btn := CACtrlButton.new(control_id + 10 + pi, Vector2(px, py))
			# C++ ca_part2.c:11825 (v48 |= 0x40u) -> radio/tab style (selected = frame 3, hover = 4..N-1)
			p_btn.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_RADIO_TAB
			p_btn.no_fallback_draw = no_fallback_draw
			p_btn.click_sound_wave = "Bt_c_Pop"
			p_btn.hover_sound_wave = "Bt_r_Default"
			var p_cap: int = pi
			p_btn.pressed.connect(func() -> void: go_to_page(page_group + p_cap, true))
			add_child(p_btn)
			_num_btns.append(p_btn)

			var p_lbl := Label.new()
			p_lbl.position = Vector2(px, py)
			p_lbl.size = Vector2(24.0, 22.0)
			p_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			p_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			p_lbl.text = str(pi + 1)
			p_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			p_lbl.add_theme_font_size_override("font_size", 10)
			p_lbl.add_theme_color_override("font_color", Color.WHITE)
			p_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.14, 0.34))
			p_lbl.add_theme_constant_override("outline_size", 2)
			add_child(p_lbl)
			_num_lbls.append(p_lbl)

		_btn_right = CACtrlButton.new(control_id + 2, Vector2(186.0, 0.0))
		_btn_right.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
		_btn_right.no_fallback_draw = no_fallback_draw
		_btn_right.click_sound_wave = "Bt_c_Pop"
		_btn_right.hover_sound_wave = "Bt_r_Default"
		_btn_right.bind_sprite(null, [], Vector2(186.0, 0.0), "▶", Vector2(26.0, 24.0), "blue", true)
		_btn_right.pressed.connect(func() -> void: shift_group(page_group_size, true))
		add_child(_btn_right)

		_digit_overlay = _DigitOverlay.new(self)
		add_child(_digit_overlay)
	else:
		_compact_hbox = HBoxContainer.new()
		_compact_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		_compact_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		_compact_hbox.add_theme_constant_override("separation", 10)
		add_child(_compact_hbox)

		_btn_left = CACtrlButton.new(control_id + 1, Vector2.ZERO)
		_btn_left.click_sound_wave = "Bt_c_Pop"
		_btn_left.bind_sprite(null, [], Vector2.ZERO, compact_prev_text, compact_btn_size, compact_variant, false)
		_btn_left.add_theme_font_size_override("font_size", maxi(9, compact_font_size - 1))
		_btn_left.pressed.connect(func() -> void: go_to_page(current_page - 1, true))
		_compact_hbox.add_child(_btn_left)

		_compact_lbl = Label.new()
		_compact_lbl.text = "Trang 1 / 1"
		_compact_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_compact_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		CAOrigUI.style_label_body(_compact_lbl, compact_font_size, compact_label_color)
		_compact_hbox.add_child(_compact_lbl)

		_btn_right = CACtrlButton.new(control_id + 2, Vector2.ZERO)
		_btn_right.click_sound_wave = "Bt_c_Pop"
		_btn_right.bind_sprite(null, [], Vector2.ZERO, compact_next_text, compact_btn_size, compact_variant, false)
		_btn_right.add_theme_font_size_override("font_size", maxi(9, compact_font_size - 1))
		_btn_right.pressed.connect(func() -> void: go_to_page(current_page + 1, true))
		_compact_hbox.add_child(_btn_right)

	_refresh_visuals()


func bind_numbered_sprites(
	p_img_lib: CAImageLib,
	p_left_cands: Array = ["SelectServerStage/CH_Bt_Left"],
	p_right_cands: Array = ["SelectServerStage/CH_Bt_Right"],
	p_num_cands: Array = ["SelectServerStage/CH_NuBg"],
	p_digit_cands: Array = ["SelectServerStage/CH_Bt_ChNum"]
) -> void:
	img_lib = p_img_lib
	_left_cands = p_left_cands.duplicate()
	_right_cands = p_right_cands.duplicate()
	_num_cands = p_num_cands.duplicate()
	_digit_cands = p_digit_cands.duplicate()
	_spr_num_btn = img_lib.load_sprite_candidates(_num_cands) if img_lib != null else null
	_spr_digit_bg = img_lib.load_sprite_candidates(_digit_cands) if img_lib != null else null

	if mode == EPaginatorMode.MODE_NUMBERED_5:
		if _btn_left != null:
			_btn_left.bind_sprite(img_lib, _left_cands, Vector2(0.0, 0.0), "◀", Vector2(26.0, 24.0), "blue", true)
		if _btn_right != null:
			_btn_right.bind_sprite(img_lib, _right_cands, Vector2(186.0, 0.0), "▶", Vector2(26.0, 24.0), "blue", true)
	_refresh_visuals()


func bind_compact_sprites(
	p_img_lib: CAImageLib,
	p_prev_cands: Array = [],
	p_next_cands: Array = []
) -> void:
	img_lib = p_img_lib
	var prev_list: Array = p_prev_cands if not p_prev_cands.is_empty() else CAUISkinRegistry.get_button_candidates("nav_prev")
	var next_list: Array = p_next_cands if not p_next_cands.is_empty() else CAUISkinRegistry.get_button_candidates("nav_next")
	if _btn_left != null:
		_btn_left.bind_sprite(img_lib, prev_list, Vector2.ZERO, compact_prev_text, compact_btn_size, compact_variant, false)
		_btn_left.add_theme_font_size_override("font_size", maxi(9, compact_font_size - 1))
	if _btn_right != null:
		_btn_right.bind_sprite(img_lib, next_list, Vector2.ZERO, compact_next_text, compact_btn_size, compact_variant, false)
		_btn_right.add_theme_font_size_override("font_size", maxi(9, compact_font_size - 1))
	_refresh_visuals()


func set_compact_style(
	p_btn_size: Vector2,
	p_font_size: int = 12,
	p_variant: String = "blue",
	p_label_color: Color = Color(1.0, 0.96, 0.80),
	p_expand_label: bool = false
) -> void:
	compact_btn_size = p_btn_size
	compact_font_size = p_font_size
	compact_variant = p_variant
	compact_label_color = p_label_color
	if _btn_left != null:
		_btn_left.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("nav_prev") if img_lib != null else [], Vector2.ZERO, compact_prev_text, compact_btn_size, compact_variant, false)
		_btn_left.add_theme_font_size_override("font_size", maxi(9, compact_font_size - 1))
	if _btn_right != null:
		_btn_right.bind_sprite(img_lib, CAUISkinRegistry.get_button_candidates("nav_next") if img_lib != null else [], Vector2.ZERO, compact_next_text, compact_btn_size, compact_variant, false)
		_btn_right.add_theme_font_size_override("font_size", maxi(9, compact_font_size - 1))
	if _compact_lbl != null:
		_compact_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL if p_expand_label else Control.SIZE_SHRINK_CENTER
		CAOrigUI.style_label_body(_compact_lbl, compact_font_size, compact_label_color)
	_refresh_visuals()


func set_pagination(p_current_page: int, p_total_items: int, p_items_per_page: int, p_unit_label: String = "") -> int:
	total_items = maxi(0, p_total_items)
	items_per_page = maxi(1, p_items_per_page)
	compact_unit_label = p_unit_label
	var pages: int = maxi(1, int(ceil(float(total_items) / float(items_per_page))))
	return set_page_state(p_current_page, pages)


func set_page_state(p_current_page: int, p_total_pages: int) -> int:
	total_pages = maxi(1, p_total_pages)
	current_page = clampi(p_current_page, 0, total_pages - 1)
	var max_group: int = maxi(0, floori(float(total_pages - 1) / float(page_group_size)) * page_group_size)
	page_group = clampi(page_group, 0, max_group)
	if current_page < page_group or current_page >= page_group + page_group_size:
		page_group = clampi(floori(float(current_page) / float(page_group_size)) * page_group_size, 0, max_group)
	_refresh_visuals()
	return current_page


func go_to_page(page_idx: int, emit_sig: bool = true) -> void:
	var target: int = clampi(page_idx, 0, maxi(0, total_pages - 1))
	if mode == EPaginatorMode.MODE_NUMBERED_5 and target == current_page and emit_sig:
		return
	current_page = target
	var max_group: int = maxi(0, floori(float(total_pages - 1) / float(page_group_size)) * page_group_size)
	page_group = clampi(floori(float(current_page) / float(page_group_size)) * page_group_size, 0, max_group)
	_refresh_visuals()
	if emit_sig:
		page_changed.emit(current_page)


func shift_group(step: int, emit_sig: bool = true) -> void:
	var max_group: int = maxi(0, floori(float(total_pages - 1) / float(page_group_size)) * page_group_size)
	page_group = clampi(page_group + step, 0, max_group)
	current_page = clampi(page_group, 0, maxi(0, total_pages - 1))
	_refresh_visuals()
	if emit_sig:
		group_shifted.emit(page_group)
		page_changed.emit(current_page)


func reset_to_first(emit_sig: bool = false) -> void:
	page_group = 0
	current_page = 0
	_refresh_visuals()
	if emit_sig:
		page_changed.emit(0)


func _refresh_visuals() -> void:
	if mode == EPaginatorMode.MODE_NUMBERED_5:
		if _btn_left != null:
			_btn_left.enable_btn(page_group > 0)
		if _btn_right != null:
			_btn_right.enable_btn((page_group + page_group_size) < total_pages)

		var has_digit_sprites: bool = _spr_digit_bg != null and _spr_digit_bg.is_valid() and _spr_digit_bg.get_frame_count() >= 10
		for pi: int in range(_num_btns.size()):
			var p_btn: CACtrlButton = _num_btns[pi]
			var p_lbl: Label = _num_lbls[pi]
			var page_abs: int = page_group + pi
			var show_page: bool = (page_abs < total_pages)
			var is_cur: bool = (page_abs == current_page)
			p_btn.visible = show_page
			if not show_page:
				p_lbl.visible = false
				continue

			var px: float = 31.0 + 30.0 * float(pi)
			var py: float = num_y_offset
			p_btn.no_fallback_draw = no_fallback_draw
			p_btn.bind_sprite(img_lib, _num_cands, Vector2(px, py), "", Vector2(28.0, 18.0), "gold" if is_cur else "blue", true)
			# CH_NuBg only ships frame 3 (blue/white pill); show it only behind the active page.
			p_btn.set_selected(is_cur)
			if p_btn.has_orig_sprite:
				p_btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if is_cur else Color(1.0, 1.0, 1.0, 0.0)
				p_lbl.position = Vector2(p_btn.position.x, p_btn.position.y)
				p_lbl.size = p_btn.size
			else:
				p_btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
				p_btn.text = ""
				p_lbl.position = Vector2(px, py)
				p_lbl.size = Vector2(28.0, 18.0)

			p_lbl.text = str(page_abs + 1)
			p_lbl.visible = not has_digit_sprites
			p_lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.42) if is_cur else Color.WHITE)

		if _digit_overlay != null:
			_digit_overlay.queue_redraw()
	else:
		if _btn_left != null:
			_btn_left.disabled = (current_page <= 0)
		if _btn_right != null:
			_btn_right.disabled = ((current_page + 1) >= total_pages)
		if _compact_lbl != null:
			if compact_unit_label.is_empty():
				_compact_lbl.text = "Trang %d / %d" % [current_page + 1, total_pages]
			else:
				_compact_lbl.text = "Trang %d / %d (%d %s)" % [current_page + 1, total_pages, total_items, compact_unit_label]


class _DigitOverlay:
	extends Control

	var _owner_pag: CACtrlPaginator = null

	func _init(p_owner: CACtrlPaginator) -> void:
		_owner_pag = p_owner
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 2

	func _draw() -> void:
		if _owner_pag == null:
			return
		var nu_spr: CAImageResource = _owner_pag._spr_digit_bg
		if nu_spr == null or not nu_spr.is_valid():
			return
		for pi: int in range(_owner_pag._num_btns.size()):
			var p_btn: CACtrlButton = _owner_pag._num_btns[pi]
			if not p_btn.visible:
				continue
			var page_num: int = _owner_pag.page_group + pi + 1
			var is_cur_p: bool = (_owner_pag.page_group + pi) == _owner_pag.current_page
			if nu_spr.get_frame_count() >= 10:
				# CH_Bt_ChNum: 40 frames (4 states x 10 digits 0..9). State 3 (30..39) = active/selected, 0 (0..9) = idle.
				var state_base: int = 30 if (is_cur_p and nu_spr.get_frame_count() >= 40) else 0
				var num_str: String = str(page_num)
				var digit_step: float = 10.0
				var total_w: float = float(num_str.length()) * digit_step
				var base_x: float = p_btn.position.x + (p_btn.size.x - total_w) * 0.5
				var base_y: float = p_btn.position.y + (p_btn.size.y - 12.0) * 0.5
				for di: int in range(num_str.length()):
					var digit: int = int(num_str.substr(di, 1))
					var f_dig: int = clampi(state_base + digit, 0, nu_spr.get_frame_count() - 1)
					var dtex: Texture2D = nu_spr.get_frame_texture(f_dig)
					if dtex != null:
						draw_texture(dtex, Vector2(base_x + digit_step * float(di), base_y) + nu_spr.get_frame_offset(f_dig))
			else:
				var bg_f: int = 1 if (is_cur_p and nu_spr.get_frame_count() > 1) else 0
				var ntex: Texture2D = nu_spr.get_frame_texture(bg_f)
				if ntex != null:
					var nsz: Vector2 = ntex.get_size()
					var npos: Vector2 = p_btn.position + (p_btn.size - nsz) * 0.5 + nu_spr.get_frame_offset(bg_f)
					draw_texture(ntex, npos)
