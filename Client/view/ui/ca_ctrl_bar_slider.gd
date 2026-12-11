# @orig_class: CCtrlBar, CUIProgressBar, CUISlider
# @port_phase: P2_UI_CORE
class_name CACtrlBarSlider
extends Control

# Unified Crazy Arcade progress bar / gauge & draggable slider mirroring:
#   - CCtrlBar / CUIProgressBar (EXP bar, HP/Boss bar, loading bar)
#   - CUISlider (BGM/SFX volume, dialog opacity)

signal value_changed(new_value: float)

enum EBarMode {
	MODE_PROGRESS = 0,
	MODE_SLIDER = 1,
}

var control_id: int = 0
var mode: int = EBarMode.MODE_PROGRESS
var sim_progress: UIProgressBar = null
var sim_slider: UISlider = null

var min_value: float = 0.0
var max_value: float = 100.0
var step_size: float = 1.0
var value: float = 0.0

var track_res: CAImageResource = null
var fill_res: CAImageResource = null
var thumb_res: CAImageResource = null

var track_color: Color = Color(0.08, 0.18, 0.38, 0.92)
var fill_color: Color = Color(0.24, 0.80, 1.0, 0.98)
var border_color: Color = Color(0.70, 0.90, 1.0, 0.95)
var thumb_color: Color = Color(1.0, 0.86, 0.22, 1.0)
var show_percent_text: bool = false

var _dragging: bool = false


func _init(p_id: int = 0, p_mode: int = EBarMode.MODE_PROGRESS, p_size: Vector2 = Vector2(180.0, 16.0)) -> void:
	control_id = p_id
	mode = p_mode
	size = p_size
	custom_minimum_size = p_size
	mouse_filter = Control.MOUSE_FILTER_STOP if p_mode == EBarMode.MODE_SLIDER else Control.MOUSE_FILTER_IGNORE
	if p_mode == EBarMode.MODE_SLIDER:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func bind_sim_progress(p_sim: UIProgressBar) -> void:
	sim_progress = p_sim
	mode = EBarMode.MODE_PROGRESS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if sim_progress != null:
		min_value = sim_progress.min_value
		max_value = sim_progress.max_value
		value = sim_progress.current_value
	queue_redraw()


func bind_sim_slider(p_sim: UISlider) -> void:
	sim_slider = p_sim
	mode = EBarMode.MODE_SLIDER
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if sim_slider != null:
		min_value = sim_slider.min_value
		max_value = sim_slider.max_value
		step_size = sim_slider.step_size
		value = sim_slider.value
	queue_redraw()


func bind_sprites(img_lib: CAImageLib, track_path: String, fill_path: String = "", thumb_path: String = "") -> void:
	if img_lib == null:
		return
	if not track_path.is_empty():
		track_res = img_lib.load_sprite(track_path)
	if not fill_path.is_empty():
		fill_res = img_lib.load_sprite(fill_path)
	if not thumb_path.is_empty():
		thumb_res = img_lib.load_sprite(thumb_path)
	queue_redraw()


func set_bar_value(v: float, emit_sig: bool = true) -> void:
	var clamped: float = clampf(v, min_value, max_value)
	if mode == EBarMode.MODE_SLIDER and step_size > 0.0:
		var steps: float = round((clamped - min_value) / step_size)
		clamped = clampf(min_value + steps * step_size, min_value, max_value)
	if is_equal_approx(value, clamped):
		return
	value = clamped
	if sim_progress != null:
		sim_progress.set_value(value)
	if sim_slider != null:
		sim_slider.set_slider_value(value)
	queue_redraw()
	if emit_sig:
		value_changed.emit(value)


func get_ratio() -> float:
	var span: float = max_value - min_value
	if span <= 0.0:
		return 0.0
	return clampf((value - min_value) / span, 0.0, 1.0)


func _gui_input(event: InputEvent) -> void:
	if mode != EBarMode.MODE_SLIDER:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed
			if mb.pressed:
				_update_from_local_x(mb.position.x)
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_update_from_local_x(mm.position.x)
		accept_event()


func _update_from_local_x(lx: float) -> void:
	if size.x <= 1.0:
		return
	var ratio: float = clampf(lx / size.x, 0.0, 1.0)
	set_bar_value(min_value + ratio * (max_value - min_value), true)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var ratio: float = get_ratio()

	# 1. Track
	if track_res != null and track_res.is_valid():
		var ttex: Texture2D = track_res.get_frame_texture(0)
		if ttex != null:
			draw_texture_rect(ttex, r, false)
	else:
		draw_rect(r, track_color, true)
		draw_rect(r, border_color, false, 1.5)

	# 2. Fill
	var fill_w: float = maxf(0.0, (size.x - 4.0) * ratio)
	if fill_w > 0.5:
		var fr := Rect2(Vector2(2.0, 2.0), Vector2(fill_w, maxf(2.0, size.y - 4.0)))
		if fill_res != null and fill_res.is_valid():
			var ftex: Texture2D = fill_res.get_frame_texture(0)
			if ftex != null:
				draw_texture_rect(ftex, fr, false)
		else:
			draw_rect(fr, fill_color, true)

	# 3. Slider thumb
	if mode == EBarMode.MODE_SLIDER:
		var tx: float = clampf(size.x * ratio, 6.0, maxf(6.0, size.x - 6.0))
		if thumb_res != null and thumb_res.is_valid():
			var ktex: Texture2D = thumb_res.get_frame_texture(0)
			if ktex != null:
				var ksz: Vector2 = ktex.get_size()
				draw_texture_rect(ktex, Rect2(Vector2(tx - ksz.x * 0.5, (size.y - ksz.y) * 0.5), ksz), false)
		else:
			var krect := Rect2(Vector2(tx - 6.0, -2.0), Vector2(12.0, size.y + 4.0))
			draw_rect(krect, thumb_color, true)
			draw_rect(krect, Color(0.10, 0.16, 0.34), false, 1.5)

	# 4. Optional percentage label
	if show_percent_text:
		var font: Font = ThemeDB.fallback_font
		if font != null:
			var pct: String = "%d%%" % int(round(ratio * 100.0))
			draw_string(font, Vector2(0.0, size.y * 0.78), pct, HORIZONTAL_ALIGNMENT_CENTER, size.x, 11, Color(1.0, 0.98, 0.90))
