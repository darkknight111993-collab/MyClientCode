# @orig_class: CUIScrollBar, CCtrlScrollBar
# @port_phase: P2_UI_CORE
class_name CACtrlScrollBar
extends Control

# View-layer Crazy Arcade scrollbar mirroring CUIScrollBar (Client/sim/ui/ui_scroll_bar.gd).
# Supports original Etc/VScroll_* & Etc/HScroll_* sprite assets, arrow buttons, thumb drag,
# track paging, mouse wheel input, and optional ScrollContainer synchronization.

signal scroll_changed(pos: int)

enum EOrientation {
	VERTICAL = 0,
	HORIZONTAL = 1,
}

var control_id: int = 0
var orientation: int = EOrientation.VERTICAL
var sim_scroll: UIScrollBar = null

var min_pos: int = 0
var max_pos: int = 100
var page_size: int = 10
var step_size: int = 1
var current_pos: int = 0

var _btn_dec: CACtrlButton = null
var _btn_inc: CACtrlButton = null
var _spr_track: CAImageResource = null
var _spr_thumb: CAImageResource = null
var _dragging: bool = false
var _linked_scroll: ScrollContainer = null
var _syncing_from_container: bool = false
var no_fallback_draw: bool = false


func _init(
	p_id: int = 0,
	p_orientation: int = EOrientation.VERTICAL,
	p_size: Vector2 = Vector2(18.0, 140.0)
) -> void:
	control_id = p_id
	orientation = p_orientation
	size = p_size
	custom_minimum_size = p_size
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_arrows()
	_layout_arrows()


func _build_arrows() -> void:
	_btn_dec = CACtrlButton.new(control_id + 1, Vector2.ZERO)
	_btn_dec.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_dec.click_sound_wave = "Bt_c_Pop"
	_btn_dec.hover_sound_wave = "Bt_r_Default"
	_btn_dec.pressed.connect(func() -> void: scroll_by(-step_size))
	add_child(_btn_dec)

	_btn_inc = CACtrlButton.new(control_id + 2, Vector2.ZERO)
	_btn_inc.ca_frame_mode = CACtrlButton.ECAButtonFrameMode.MODE_CA_PUSH
	_btn_inc.click_sound_wave = "Bt_c_Pop"
	_btn_inc.hover_sound_wave = "Bt_r_Default"
	_btn_inc.pressed.connect(func() -> void: scroll_by(step_size))
	add_child(_btn_inc)


func set_no_fallback_draw(flag: bool) -> void:
	no_fallback_draw = flag
	if _btn_dec != null:
		_btn_dec.no_fallback_draw = flag
	if _btn_inc != null:
		_btn_inc.no_fallback_draw = flag
	_layout_arrows()
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout_arrows()
		queue_redraw()


func set_bar_size(p_size: Vector2) -> void:
	custom_minimum_size = p_size
	size = p_size
	_layout_arrows()
	queue_redraw()


func set_bar_rect(rect: Rect2) -> void:
	position = rect.position
	set_bar_size(rect.size)


func _layout_arrows() -> void:
	if _btn_dec == null or _btn_inc == null:
		return
	var btn_dim: float = clampf(minf(size.x, size.y), 14.0, 20.0)
	var bsz := Vector2(btn_dim, btn_dim)
	if orientation == EOrientation.VERTICAL:
		if not _btn_dec.has_orig_sprite:
			_btn_dec.bind_sprite(null, [], Vector2(0.0, 0.0), "▲", bsz, "blue", true)
			_btn_dec.add_theme_font_size_override("font_size", 8)
		else:
			_btn_dec.set_orig_pos(0.0, 0.0)
		var inc_y: float = maxf(0.0, size.y - bsz.y)
		if not _btn_inc.has_orig_sprite:
			_btn_inc.bind_sprite(null, [], Vector2(0.0, inc_y), "▼", bsz, "blue", true)
			_btn_inc.add_theme_font_size_override("font_size", 8)
		else:
			var inc_h: float = _btn_inc.size.y if _btn_inc.size.y > 0.0 else bsz.y
			_btn_inc.set_orig_pos(0.0, maxf(0.0, size.y - inc_h))
	else:
		if not _btn_dec.has_orig_sprite:
			_btn_dec.bind_sprite(null, [], Vector2(0.0, 0.0), "◀", bsz, "blue", true)
			_btn_dec.add_theme_font_size_override("font_size", 8)
		else:
			_btn_dec.set_orig_pos(0.0, 0.0)
		var inc_x: float = maxf(0.0, size.x - bsz.x)
		if not _btn_inc.has_orig_sprite:
			_btn_inc.bind_sprite(null, [], Vector2(inc_x, 0.0), "▶", bsz, "blue", true)
			_btn_inc.add_theme_font_size_override("font_size", 8)
		else:
			var inc_w: float = _btn_inc.size.x if _btn_inc.size.x > 0.0 else bsz.x
			_btn_inc.set_orig_pos(maxf(0.0, size.x - inc_w), 0.0)


func bind_sprites(img_lib: CAImageLib) -> void:
	if img_lib == null:
		return
	var btn_dim: float = clampf(minf(size.x, size.y), 14.0, 20.0)
	var bsz := Vector2(btn_dim, btn_dim)
	if orientation == EOrientation.VERTICAL:
		_btn_dec.bind_sprite(img_lib, ["Etc/VScroll_BtUp", "Etc/VScroll_BtSmallUp"], Vector2.ZERO, "▲", bsz, "blue", true)
		var inc_y: float = maxf(0.0, size.y - bsz.y)
		_btn_inc.bind_sprite(img_lib, ["Etc/VScroll_BtDown", "Etc/VScroll_BtSmallDown"], Vector2(0.0, inc_y), "▼", bsz, "blue", true)
		_spr_thumb = img_lib.load_sprite_candidates(["Etc/VScroll_Ball", "Etc/VScroll_SmallBall"])
		_spr_track = img_lib.load_sprite_candidates(["NM/Scroll_Pattern", "Square/SQ_ChatScrollBg"])
	else:
		_btn_dec.bind_sprite(img_lib, ["Etc/HScroll_BtLeft"], Vector2.ZERO, "◀", bsz, "blue", true)
		var inc_x: float = maxf(0.0, size.x - bsz.x)
		_btn_inc.bind_sprite(img_lib, ["Etc/HScroll_BtRight"], Vector2(inc_x, 0.0), "▶", bsz, "blue", true)
		_spr_thumb = img_lib.load_sprite_candidates(["Etc/HScroll_Ball"])
		_spr_track = img_lib.load_sprite_candidates(["NM/Scroll_Pattern"])
	_layout_arrows()
	queue_redraw()


func bind_sim_scroll(p_sim: UIScrollBar) -> void:
	sim_scroll = p_sim
	if sim_scroll != null:
		min_pos = sim_scroll.min_pos
		max_pos = maxi(min_pos, sim_scroll.max_pos)
		page_size = maxi(1, sim_scroll.page_size)
		current_pos = clampi(sim_scroll.current_pos, min_pos, max_pos)
	queue_redraw()


func bind_to_scroll_container(sc: ScrollContainer) -> void:
	_linked_scroll = sc
	if sc == null:
		return
	var sb: ScrollBar = sc.get_v_scroll_bar() if orientation == EOrientation.VERTICAL else sc.get_h_scroll_bar()
	if sb == null:
		return
	var sync_cb := func(_v: float = 0.0) -> void:
		if _syncing_from_container:
			return
		_syncing_from_container = true
		min_pos = int(round(sb.min_value))
		max_pos = maxi(min_pos, int(round(sb.max_value - sb.page)))
		page_size = maxi(1, int(round(sb.page)))
		set_scroll_pos(int(round(sb.value)), false)
		_syncing_from_container = false
	if not sb.value_changed.is_connected(sync_cb):
		sb.value_changed.connect(sync_cb)
	if not sb.changed.is_connected(func() -> void: sync_cb.call(sb.value)):
		sb.changed.connect(func() -> void: sync_cb.call(sb.value))
	sync_cb.call(sb.value)


func configure_range(p_min: int, p_max: int, p_page: int = 10, p_step: int = 1) -> void:
	min_pos = p_min
	max_pos = maxi(p_min, p_max)
	page_size = maxi(1, p_page)
	step_size = maxi(1, p_step)
	current_pos = clampi(current_pos, min_pos, max_pos)
	if sim_scroll != null:
		sim_scroll.min_pos = min_pos
		sim_scroll.max_pos = max_pos
		sim_scroll.page_size = page_size
		sim_scroll.set_scroll_pos(current_pos)
	queue_redraw()


func set_scroll_pos(pos: int, emit_sig: bool = true) -> int:
	var next_pos: int = clampi(pos, min_pos, max_pos)
	var changed: bool = (next_pos != current_pos)
	current_pos = next_pos
	if sim_scroll != null:
		sim_scroll.set_scroll_pos(current_pos)
	if _linked_scroll != null and not _syncing_from_container:
		if orientation == EOrientation.VERTICAL:
			_linked_scroll.scroll_vertical = current_pos
		else:
			_linked_scroll.scroll_horizontal = current_pos
	queue_redraw()
	if emit_sig and changed:
		scroll_changed.emit(current_pos)
	return current_pos


func scroll_by(delta: int) -> int:
	return set_scroll_pos(current_pos + delta, true)


func _track_rect() -> Rect2:
	if orientation == EOrientation.VERTICAL:
		var top_h: float = _btn_dec.size.y if _btn_dec != null else 16.0
		var bot_h: float = _btn_inc.size.y if _btn_inc != null else 16.0
		return Rect2(Vector2(0.0, top_h), Vector2(size.x, maxf(12.0, size.y - top_h - bot_h)))
	var left_w: float = _btn_dec.size.x if _btn_dec != null else 16.0
	var right_w: float = _btn_inc.size.x if _btn_inc != null else 16.0
	return Rect2(Vector2(left_w, 0.0), Vector2(maxf(12.0, size.x - left_w - right_w), size.y))


func _thumb_rect() -> Rect2:
	var tr: Rect2 = _track_rect()
	var span: float = float(maxi(1, max_pos - min_pos))
	var ratio: float = clampf(float(current_pos - min_pos) / span, 0.0, 1.0)
	if orientation == EOrientation.VERTICAL:
		var thumb_h: float = clampf(tr.size.y * (float(page_size) / float(span + float(page_size))), 18.0, tr.size.y)
		var travel: float = maxf(0.0, tr.size.y - thumb_h)
		return Rect2(Vector2(tr.position.x + 1.0, tr.position.y + travel * ratio), Vector2(maxf(8.0, tr.size.x - 2.0), thumb_h))
	var thumb_w: float = clampf(tr.size.x * (float(page_size) / float(span + float(page_size))), 18.0, tr.size.x)
	var travel_x: float = maxf(0.0, tr.size.x - thumb_w)
	return Rect2(Vector2(tr.position.x + travel_x * ratio, tr.position.y + 1.0), Vector2(thumb_w, maxf(8.0, tr.size.y - 2.0)))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			scroll_by(-step_size)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			scroll_by(step_size)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var thr: Rect2 = _thumb_rect()
				if thr.has_point(mb.position):
					_dragging = true
				else:
					_update_from_point(mb.position)
					_dragging = true
			else:
				_dragging = false
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_update_from_point((event as InputEventMouseMotion).position)
		accept_event()


func _update_from_point(pt: Vector2) -> void:
	var tr: Rect2 = _track_rect()
	var span: float = float(max_pos - min_pos)
	if span <= 0.0:
		set_scroll_pos(min_pos, true)
		return
	var t: float = 0.0
	if orientation == EOrientation.VERTICAL:
		t = clampf((pt.y - tr.position.y) / maxf(1.0, tr.size.y), 0.0, 1.0)
	else:
		t = clampf((pt.x - tr.position.x) / maxf(1.0, tr.size.x), 0.0, 1.0)
	set_scroll_pos(min_pos + int(round(t * span)), true)


func _draw() -> void:
	var tr: Rect2 = _track_rect()
	if _spr_track != null and _spr_track.is_valid():
		var ttex: Texture2D = _spr_track.get_frame_texture(0)
		if ttex != null:
			draw_texture_rect(ttex, tr, true)
	elif not no_fallback_draw:
		draw_rect(tr, Color(0.08, 0.22, 0.44, 0.88), true)
		draw_rect(tr, Color(0.42, 0.72, 0.98, 0.92), false, 1.0)

	var thr: Rect2 = _thumb_rect()
	if _spr_thumb != null and _spr_thumb.is_valid():
		var ktex: Texture2D = _spr_thumb.get_frame_texture(0)
		if ktex != null:
			draw_texture_rect(ktex, thr, false)
			return
	if not no_fallback_draw:
		draw_rect(thr, Color(0.98, 0.82, 0.22, 0.96), true)
		draw_rect(thr, Color(0.14, 0.28, 0.56, 0.95), false, 1.5)
