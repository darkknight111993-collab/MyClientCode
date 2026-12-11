# @orig_class: CCtrletTooltip
# @port_phase: P2_UI_CORE
class_name CACtrlTooltip
extends PanelContainer

# Floating Crazy Arcade tooltip popup mirroring CCtrletTooltip (ca_part1.c:19555).
# Auto-clamps inside the 800x600 viewport, supports title/body/meta lines, and optional fade-in delay.

const VIEWPORT_W: float = 800.0
const VIEWPORT_H: float = 600.0

var _title_lbl: Label = null
var _body_lbl: Label = null
var _meta_lbl: Label = null
var _pending_show: bool = false
var _delay_left: float = 0.0
var _target_pos: Vector2 = Vector2.ZERO


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 90
	visible = false
	add_theme_stylebox_override("panel", CAOrigUI.make_box(Color(0.05, 0.14, 0.30, 0.94), Color(1.0, 0.84, 0.24, 0.95), 8, 2, 10, 8, 4))

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vb)

	_title_lbl = Label.new()
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	CAOrigUI.style_label_title(_title_lbl, 13, Color(1.0, 0.92, 0.36))
	vb.add_child(_title_lbl)

	_body_lbl = Label.new()
	_body_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.custom_minimum_size = Vector2(180.0, 0.0)
	CAOrigUI.style_label_body(_body_lbl, 11, Color(0.92, 0.97, 1.0))
	vb.add_child(_body_lbl)

	_meta_lbl = Label.new()
	_meta_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	CAOrigUI.style_label_body(_meta_lbl, 11, Color(0.54, 0.94, 0.64))
	_meta_lbl.visible = false
	vb.add_child(_meta_lbl)


func show_tooltip(title_text: String, body_text: String, screen_pos: Vector2, meta_text: String = "", delay_sec: float = 0.0) -> void:
	_title_lbl.text = title_text
	_title_lbl.visible = not title_text.is_empty()
	_body_lbl.text = body_text
	_body_lbl.visible = not body_text.is_empty()
	_meta_lbl.text = meta_text
	_meta_lbl.visible = not meta_text.is_empty()
	_target_pos = screen_pos + Vector2(14.0, 16.0)
	if delay_sec > 0.0:
		_pending_show = true
		_delay_left = delay_sec
		visible = false
	else:
		_pending_show = false
		visible = true
		_clamp_to_viewport()


func hide_tooltip() -> void:
	_pending_show = false
	visible = false


func _process(delta: float) -> void:
	if not _pending_show:
		return
	_delay_left -= delta
	if _delay_left <= 0.0:
		_pending_show = false
		visible = true
		_clamp_to_viewport()


func _clamp_to_viewport() -> void:
	reset_size()
	var sz: Vector2 = get_combined_minimum_size()
	var x: float = clampf(_target_pos.x, 4.0, maxf(4.0, VIEWPORT_W - sz.x - 4.0))
	var y: float = clampf(_target_pos.y, 4.0, maxf(4.0, VIEWPORT_H - sz.y - 4.0))
	position = Vector2(x, y)
