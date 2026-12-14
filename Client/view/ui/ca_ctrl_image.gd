# @orig_class: CCtrlImage, CUIImage, CNoticeDlgImgBack, CScrollImage
# @port_phase: P2_UI_CORE
class_name CACtrlImage
extends Control

# Original CCtrlImage / CUIImage widget rendering a CAImageResource at exact (orig_pos + frame_offset).
# Supports static/animated sprites, optional fit_size scaling (with optional aspect preservation),
# tint modulation, horizontal/vertical flipping, and one-shot or looping playback.

signal animation_finished

var control_id: int = 0
var orig_pos: Vector2 = Vector2.ZERO
var image_res: CAImageResource = null
var frame_idx: int = 0
var use_frame_offset: bool = true
var playing: bool = false
var loop_anim: bool = true
var fit_size: Vector2 = Vector2.ZERO
var keep_aspect: bool = false
var tint_color: Color = Color.WHITE
var flip_h: bool = false
var flip_v: bool = false
var fallback_fill: Color = Color(0.0, 0.0, 0.0, 0.0)
var fallback_border: Color = Color(0.0, 0.0, 0.0, 0.0)
var _anim_accum: float = 0.0


func _init(p_id: int = 0, p_pos: Vector2 = Vector2.ZERO, p_fit_size: Vector2 = Vector2.ZERO) -> void:
	control_id = p_id
	orig_pos = p_pos
	fit_size = p_fit_size
	position = p_pos
	if fit_size != Vector2.ZERO:
		size = fit_size
		custom_minimum_size = fit_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind_image(res: CAImageResource, p_pos: Vector2 = Vector2.ZERO, p_apply_pos: bool = false, p_use_offset: bool = true) -> bool:
	image_res = res
	use_frame_offset = p_use_offset
	if p_apply_pos:
		orig_pos = p_pos
	frame_idx = 0
	_anim_accum = 0.0
	_sync_geometry()
	queue_redraw()
	return image_res != null and image_res.is_valid()


func bind_sprite(
	img_lib: CAImageLib,
	candidates: Array,
	p_pos: Vector2 = Vector2.ZERO,
	p_apply_pos: bool = false,
	p_fit_size: Vector2 = Vector2.ZERO,
	p_playing: bool = false,
	p_use_offset: bool = true
) -> bool:
	if p_fit_size != Vector2.ZERO:
		fit_size = p_fit_size
	playing = p_playing
	var loaded: CAImageResource = img_lib.load_sprite_candidates(candidates) if img_lib != null else null
	return bind_image(loaded, p_pos, p_apply_pos, p_use_offset)


func set_orig_pos(x: float, y: float) -> void:
	orig_pos = Vector2(x, y)
	_sync_geometry()


func set_fit_size(p_size: Vector2, p_keep_aspect: bool = false) -> void:
	fit_size = p_size
	keep_aspect = p_keep_aspect
	_sync_geometry()
	queue_redraw()


func set_playing(flag: bool, p_loop: bool = true) -> void:
	playing = flag
	loop_anim = p_loop
	_anim_accum = 0.0


func set_frame(idx: int) -> void:
	frame_idx = idx
	_sync_geometry()
	queue_redraw()


func _sync_geometry() -> void:
	var has_point_anchors: bool = is_equal_approx(anchor_left, anchor_right) and is_equal_approx(anchor_top, anchor_bottom)
	if image_res == null or not image_res.is_valid():
		if fit_size != Vector2.ZERO:
			custom_minimum_size = fit_size
			if has_point_anchors:
				size = fit_size
		else:
			custom_minimum_size = Vector2.ZERO
			if has_point_anchors:
				size = Vector2.ZERO
		if has_point_anchors:
			position = orig_pos
		return
	var nat_sz: Vector2 = image_res.get_frame_size(frame_idx)
	var target_sz: Vector2 = fit_size if fit_size != Vector2.ZERO else nat_sz
	var off: Vector2 = image_res.get_frame_offset(frame_idx) if (use_frame_offset and fit_size == Vector2.ZERO) else Vector2.ZERO
	custom_minimum_size = target_sz
	if has_point_anchors:
		size = target_sz
		position = orig_pos + off


func _process(delta: float) -> void:
	if not playing or not visible or image_res == null or image_res.get_frame_count() <= 1:
		return
	_anim_accum += delta
	var delay: float = maxf(0.02, image_res.get_frame_delay_sec(frame_idx))
	if _anim_accum >= delay:
		_anim_accum -= delay
		var next_f: int = frame_idx + 1
		if next_f >= image_res.get_frame_count():
			if loop_anim:
				frame_idx = 0
			else:
				frame_idx = image_res.get_frame_count() - 1
				playing = false
				animation_finished.emit()
		else:
			frame_idx = next_f
		_sync_geometry()
		queue_redraw()


func _draw() -> void:
	if image_res == null or not image_res.is_valid():
		if fallback_fill.a > 0.0 and size.x > 0.0 and size.y > 0.0:
			draw_rect(Rect2(Vector2.ZERO, size), fallback_fill, true)
		if fallback_border.a > 0.0 and size.x > 0.0 and size.y > 0.0:
			draw_rect(Rect2(Vector2.ZERO, size), fallback_border, false, 1.5)
		return
	var tex: Texture2D = image_res.get_frame_texture(frame_idx)
	if tex == null:
		return
	var tsz: Vector2 = tex.get_size()
	var dst_rect: Rect2 = Rect2(Vector2.ZERO, tsz)
	if fit_size != Vector2.ZERO:
		if keep_aspect and tsz.x > 0.0 and tsz.y > 0.0:
			var sc: float = minf(fit_size.x / tsz.x, fit_size.y / tsz.y)
			var draw_sz: Vector2 = tsz * sc
			var draw_pos: Vector2 = (fit_size - draw_sz) * 0.5
			dst_rect = Rect2(draw_pos, draw_sz)
		else:
			dst_rect = Rect2(Vector2.ZERO, fit_size)
	if flip_h:
		dst_rect.position.x += dst_rect.size.x
		dst_rect.size.x = -dst_rect.size.x
	if flip_v:
		dst_rect.position.y += dst_rect.size.y
		dst_rect.size.y = -dst_rect.size.y
	draw_texture_rect(tex, dst_rect, false, tint_color)
