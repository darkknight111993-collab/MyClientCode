# @orig_class: CCtrlImage, CUIImage, CNoticeDlgImgBack, CScrollImage
# @port_phase: P2_UI_CORE
class_name CACtrlImage
extends Control

# Original CCtrlImage / CUIImage widget rendering a CAImageResource at exact (orig_pos + frame_offset).

var control_id: int = 0
var orig_pos: Vector2 = Vector2.ZERO
var image_res: CAImageResource = null
var frame_idx: int = 0
var use_frame_offset: bool = true
var playing: bool = false
var _anim_accum: float = 0.0


func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO) -> void:
	control_id = p_id
	orig_pos = p_pos
	position = p_pos
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind_image(res: CAImageResource, p_pos: Vector2 = Vector2.ZERO, p_apply_pos: bool = false, p_use_offset: bool = true) -> bool:
	image_res = res
	use_frame_offset = p_use_offset
	if p_apply_pos:
		orig_pos = p_pos
	frame_idx = 0
	_sync_geometry()
	queue_redraw()
	return image_res != null and image_res.is_valid()


func set_orig_pos(x: float, y: float) -> void:
	orig_pos = Vector2(x, y)
	_sync_geometry()


func set_frame(idx: int) -> void:
	frame_idx = idx
	_sync_geometry()
	queue_redraw()


func _sync_geometry() -> void:
	if image_res == null or not image_res.is_valid():
		size = Vector2.ZERO
		position = orig_pos
		return
	var sz: Vector2 = image_res.get_frame_size(frame_idx)
	var off: Vector2 = image_res.get_frame_offset(frame_idx) if use_frame_offset else Vector2.ZERO
	size = sz
	custom_minimum_size = sz
	position = orig_pos + off


func _process(delta: float) -> void:
	if not playing or not visible or image_res == null or image_res.get_frame_count() <= 1:
		return
	_anim_accum += delta
	var delay: float = image_res.get_frame_delay_sec(frame_idx)
	if _anim_accum >= delay:
		_anim_accum -= delay
		frame_idx = (frame_idx + 1) % image_res.get_frame_count()
		_sync_geometry()
		queue_redraw()


func _draw() -> void:
	if image_res == null or not image_res.is_valid():
		return
	var tex: Texture2D = image_res.get_frame_texture(frame_idx)
	if tex != null:
		draw_texture_rect(tex, Rect2(Vector2.ZERO, tex.get_size()), false)
