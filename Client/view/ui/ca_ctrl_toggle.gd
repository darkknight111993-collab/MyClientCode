# @orig_class: CUICheckBox, CUIRadioButton
# @port_phase: P2_UI_CORE
class_name CACtrlToggle
extends Control

# Mirrors CUICheckBox (Client/sim/ui/ui_check_box.gd) and CUIRadioButton (Client/sim/ui/ui_radio_button.gd).
# Supports original Crazy Arcade 2-frame/4-frame toggle sprites or crisp styled check/radio fallback.

signal toggled_state(checked: bool)

enum EToggleMode {
	MODE_CHECKBOX = 0,
	MODE_RADIO = 1,
}

var control_id: int = 0
var toggle_mode: int = EToggleMode.MODE_CHECKBOX
var group_id: int = 0
var checked: bool = false
var enabled: bool = true
var caption: String = ""
var orig_pos: Vector2 = Vector2.ZERO
var _hovered: bool = false
var no_fallback_draw: bool = false
var click_sound_wave: String = "Bt_c_CheckBox"
var hover_sound_wave: String = "Bt_r_Default"

var sim_checkbox: UICheckBox = null
var sim_radio: UIRadioButton = null
var sprite_res: CAImageResource = null
var _peer_radios: Array[CACtrlToggle] = []


func _init(p_id: int = 0, p_mode: int = EToggleMode.MODE_CHECKBOX, p_caption: String = "", p_checked: bool = false) -> void:
	control_id = p_id
	toggle_mode = p_mode
	caption = p_caption
	checked = p_checked
	_sync_min_size()
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(func() -> void:
		_hovered = true
		if enabled and AppContext.active_instance != null and not hover_sound_wave.is_empty():
			AppContext.active_instance.emit_ui_sound(hover_sound_wave)
		queue_redraw()
	)
	mouse_exited.connect(func() -> void:
		_hovered = false
		queue_redraw()
	)


func set_orig_pos(x: float, y: float) -> void:
	orig_pos = Vector2(x, y)
	position = orig_pos


func set_enabled(flag: bool) -> void:
	enabled = flag
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if enabled else Control.CURSOR_ARROW
	queue_redraw()


func _sync_min_size() -> void:
	var base_sz := Vector2(18.0, 18.0)
	if sprite_res != null and sprite_res.is_valid():
		var tsz: Vector2 = sprite_res.get_frame_size(0)
		if tsz.x > 0.0 and tsz.y > 0.0:
			base_sz = tsz
	var cap_w: float = (float(caption.length()) * 7.5 + 8.0) if not caption.is_empty() else 0.0
	var target := Vector2(maxf(base_sz.x, base_sz.x + cap_w), maxf(base_sz.y, 18.0))
	size = target
	custom_minimum_size = target


func bind_sim_checkbox(p_sim: UICheckBox) -> void:
	sim_checkbox = p_sim
	toggle_mode = EToggleMode.MODE_CHECKBOX
	if sim_checkbox != null:
		caption = sim_checkbox.caption
		checked = sim_checkbox.checked
		enabled = sim_checkbox.enabled
	_sync_min_size()
	queue_redraw()


func bind_sim_radio(p_sim: UIRadioButton, peers: Array = []) -> void:
	sim_radio = p_sim
	toggle_mode = EToggleMode.MODE_RADIO
	if sim_radio != null:
		group_id = sim_radio.group_id
		caption = sim_radio.label_text
		checked = sim_radio.selected
	set_radio_peers(peers)
	_sync_min_size()
	queue_redraw()


func set_radio_peers(peers: Array) -> void:
	_peer_radios.clear()
	for p in peers:
		if p is CACtrlToggle:
			_peer_radios.append(p as CACtrlToggle)


func bind_sprite(img_lib: CAImageLib, candidates: Array) -> bool:
	sprite_res = img_lib.load_sprite_candidates(candidates) if img_lib != null else null
	_sync_min_size()
	queue_redraw()
	return sprite_res != null and sprite_res.is_valid()


func set_checked(flag: bool, emit_sig: bool = true) -> void:
	if not enabled and emit_sig:
		return
	if toggle_mode == EToggleMode.MODE_RADIO and flag:
		for peer: CACtrlToggle in _peer_radios:
			if peer != null and peer != self and peer.group_id == group_id:
				peer.checked = false
				if peer.sim_radio != null:
					peer.sim_radio.selected = false
				peer.queue_redraw()
	checked = flag
	if sim_checkbox != null:
		sim_checkbox.set_checked(checked)
	if sim_radio != null:
		sim_radio.selected = checked
	queue_redraw()
	if emit_sig:
		toggled_state.emit(checked)


func _gui_input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			if AppContext.active_instance != null and not click_sound_wave.is_empty():
				AppContext.active_instance.emit_ui_sound(click_sound_wave)
			if toggle_mode == EToggleMode.MODE_RADIO:
				set_checked(true, true)
			else:
				set_checked(not checked, true)
			accept_event()


func _resolve_sprite_frame() -> int:
	if sprite_res == null or not sprite_res.is_valid():
		return 0
	var count: int = sprite_res.get_frame_count()
	if count >= 5:
		# CA CUICheckBox convention (sub_A7A0C5/sub_A7A0CC):
		#   0..3 = Unchecked (normal, hover, pressed, disabled)
		#   4..7 = Checked   (normal, hover, pressed, disabled)
		var base: int = 4 if checked else 0
		var sub: int = 0
		if not enabled:
			sub = 3
		elif _hovered:
			sub = 1
		return mini(base + sub, count - 1)
	if count >= 2:
		return 1 if checked else 0
	return 0


func _draw() -> void:
	var box_sz: float = 16.0
	var box_y: float = (size.y - box_sz) * 0.5
	var drawn_sprite: bool = false
	if sprite_res != null and sprite_res.is_valid():
		var fidx: int = _resolve_sprite_frame()
		var tex: Texture2D = sprite_res.get_frame_texture(fidx)
		if tex != null:
			var tsz: Vector2 = tex.get_size()
			var off: Vector2 = sprite_res.get_frame_offset(fidx)
			draw_texture_rect(tex, Rect2(Vector2(off.x, (size.y - tsz.y) * 0.5 + off.y), tsz), false)
			box_sz = tsz.x
			drawn_sprite = true

	if not drawn_sprite and not no_fallback_draw:
		if toggle_mode == EToggleMode.MODE_RADIO:
			var center := Vector2(box_sz * 0.5, size.y * 0.5)
			draw_circle(center, 7.5, Color(0.95, 0.98, 1.0))
			draw_arc(center, 7.5, 0.0, TAU, 20, Color(0.18, 0.46, 0.84), 2.0)
			if checked:
				draw_circle(center, 4.0, Color(1.0, 0.68, 0.10))
		else:
			var br := Rect2(Vector2(0.0, box_y), Vector2(box_sz, box_sz))
			draw_rect(br, Color(0.95, 0.98, 1.0) if enabled else Color(0.86, 0.89, 0.94), true)
			draw_rect(br, Color(0.18, 0.46, 0.84), false, 2.0)
			if checked:
				draw_line(br.position + Vector2(3.0, 8.0), br.position + Vector2(7.0, 12.0), Color(0.08, 0.56, 0.16), 2.4)
				draw_line(br.position + Vector2(7.0, 12.0), br.position + Vector2(13.0, 4.0), Color(0.08, 0.56, 0.16), 2.4)

	var font: Font = ThemeDB.fallback_font
	if font != null:
		if not drawn_sprite and no_fallback_draw:
			var mark: String = ("(•)" if checked else "( )") if toggle_mode == EToggleMode.MODE_RADIO else ("[x]" if checked else "[ ]")
			var mark_col: Color = Color(1.0, 0.86, 0.22) if (checked or _hovered) else Color(0.85, 0.94, 1.0)
			if not enabled:
				mark_col = Color(0.50, 0.56, 0.65)
			draw_string_outline(font, Vector2(0.0, size.y * 0.72), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 2, Color(0.02, 0.16, 0.36))
			draw_string(font, Vector2(0.0, size.y * 0.72), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, mark_col)
			if not caption.is_empty():
				var cap_col: Color = Color(0.95, 0.98, 1.0) if enabled else Color(0.52, 0.58, 0.68)
				draw_string_outline(font, Vector2(box_sz + 6.0, size.y * 0.72), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 2, Color(0.02, 0.16, 0.36))
				draw_string(font, Vector2(box_sz + 6.0, size.y * 0.72), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, cap_col)
		elif not caption.is_empty():
			var text_col: Color = Color(0.08, 0.20, 0.44) if enabled else Color(0.50, 0.55, 0.62)
			draw_string(font, Vector2(box_sz + 6.0, size.y * 0.72), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, text_col)
