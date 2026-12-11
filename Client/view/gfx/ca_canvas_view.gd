# @orig_class: CCanvas, CTextureDraw, CRenderD3D9, CRenderDDraw7, CRenderD3D7
# @port_phase: P1_GFX
class_name CACanvasView
extends Control

# Native 800x600 painter's-order 2D canvas & renderer abstraction mirroring:
#   - CStage::OnDraw (sub_69B08E) + sub_A27110 (full-screen background blit)
#   - CCanvas::DrawImage (sub_A26F80) + CRenderD3D9 / CRenderD3D7 / CRenderDDraw7
#   - CTextureDraw (blend/clip/alpha/scale primitives)

const BLEND_ALPHA: int = 0
const BLEND_ADDITIVE: int = 1

var _bg_resource: CAImageResource = null
var _bg_stretch_full: bool = true
var _sprite_layers: Array[Dictionary] = []
var _clip_rect: Rect2 = Rect2(0.0, 0.0, 800.0, 600.0)
var _clip_enabled: bool = false
var _additive_mat: CanvasItemMaterial = null


func _init() -> void:
	position = Vector2.ZERO
	size = Vector2(800.0, 600.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_additive_mat = CanvasItemMaterial.new()
	_additive_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD


func clear_layers() -> void:
	_sprite_layers.clear()
	queue_redraw()


func set_clip_region(rect: Rect2, enabled: bool = true) -> void:
	_clip_rect = rect
	_clip_enabled = enabled
	clip_contents = enabled
	queue_redraw()


func set_background(img: CAImageResource, stretch_to_canvas: bool = true) -> void:
	_bg_resource = img
	_bg_stretch_full = stretch_to_canvas
	queue_redraw()


func has_background() -> bool:
	return _bg_resource != null and _bg_resource.is_valid()


func add_sprite_layer(
	pos: Vector2,
	img: CAImageResource,
	frame_idx: int = 0,
	use_offset: bool = true,
	modulate_col: Color = Color(1.0, 1.0, 1.0, 1.0),
	scale_vec: Vector2 = Vector2.ONE,
	blend_mode: int = BLEND_ALPHA
) -> void:
	if img == null or not img.is_valid():
		return
	_sprite_layers.append({
		"pos": pos,
		"img": img,
		"frame": frame_idx,
		"use_offset": use_offset,
		"modulate": modulate_col,
		"scale": scale_vec,
		"blend": blend_mode,
	})
	queue_redraw()


func add_rect_layer(rect: Rect2, fill_color: Color, border_color: Color = Color(0.0, 0.0, 0.0, 0.0), border_width: float = 0.0) -> void:
	_sprite_layers.append({
		"kind": "rect",
		"rect": rect,
		"fill": fill_color,
		"border": border_color,
		"border_w": border_width,
	})
	queue_redraw()


func get_layer_count() -> int:
	return _sprite_layers.size()


func _draw() -> void:
	# 1. CStage::OnDraw -> sub_A27110(canvas, this[28])
	if _bg_resource != null and _bg_resource.is_valid():
		var bg_tex: Texture2D = _bg_resource.get_frame_texture(0)
		if bg_tex != null:
			var dst_sz: Vector2 = size if _bg_stretch_full else bg_tex.get_size()
			draw_texture_rect(bg_tex, Rect2(Vector2.ZERO, dst_sz), false)

	# 2. Stage/Dialog OnDraw -> sub_A26F80(canvas, x, y, sprite, frame)
	for entry: Dictionary in _sprite_layers:
		if str(entry.get("kind", "sprite")) == "rect":
			var r: Rect2 = entry.get("rect", Rect2()) as Rect2
			var fc: Color = entry.get("fill", Color.TRANSPARENT) as Color
			if fc.a > 0.0:
				draw_rect(r, fc, true)
			var bw: float = float(entry.get("border_w", 0.0))
			var bc: Color = entry.get("border", Color.TRANSPARENT) as Color
			if bw > 0.0 and bc.a > 0.0:
				draw_rect(r, bc, false, bw)
			continue

		var img: CAImageResource = entry.get("img", null) as CAImageResource
		if img == null or not img.is_valid():
			continue
		var fidx: int = int(entry.get("frame", 0))
		var tex: Texture2D = img.get_frame_texture(fidx)
		if tex == null:
			continue
		var base_pos: Vector2 = entry.get("pos", Vector2.ZERO) as Vector2
		var off: Vector2 = img.get_frame_offset(fidx) if bool(entry.get("use_offset", true)) else Vector2.ZERO
		var sc: Vector2 = entry.get("scale", Vector2.ONE) as Vector2
		var draw_pos: Vector2 = base_pos + off * sc
		var draw_sz: Vector2 = tex.get_size() * sc
		var mod: Color = entry.get("modulate", Color(1.0, 1.0, 1.0, 1.0)) as Color
		if _clip_enabled and not _clip_rect.intersects(Rect2(draw_pos, draw_sz)):
			continue
		draw_texture_rect(tex, Rect2(draw_pos, draw_sz), false, mod)
