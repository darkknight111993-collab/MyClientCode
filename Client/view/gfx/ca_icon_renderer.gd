# @orig_class: CIconMan
# @port_phase: P1_GFX
class_name CAIconRenderer
extends RefCounted

# Mirrors CIconMan (ca_part2.c:13942) at View layer.
# Bridges Client/sim/system/icon_man.gd + CAImageLib for item/grade/channel/guild icons.

var sim_icon_man: IconMan = null
var img_lib: CAImageLib = null
var _icon_cache: Dictionary = {} # icon_id -> CAImageResource


func _init(p_img_lib: CAImageLib = null, p_sim_icon_man: IconMan = null) -> void:
	img_lib = p_img_lib
	sim_icon_man = p_sim_icon_man


func register_icon(icon_id: int, rel_path: String) -> void:
	if sim_icon_man != null:
		sim_icon_man.register_icon(icon_id, rel_path)
	if img_lib != null and not rel_path.is_empty():
		var res: CAImageResource = img_lib.load_sprite(rel_path)
		if res == null or not res.is_valid():
			res = img_lib.load_static_bitmap(rel_path)
		if res != null and res.is_valid():
			_icon_cache[icon_id] = res


func get_icon_resource(icon_id: int, fallback_rel_path: String = "") -> CAImageResource:
	if _icon_cache.has(icon_id):
		return _icon_cache[icon_id] as CAImageResource
	var rel: String = ""
	if sim_icon_man != null:
		rel = sim_icon_man.get_icon_path(icon_id)
	if rel.is_empty():
		rel = fallback_rel_path
	if rel.is_empty() or img_lib == null:
		return null
	var res: CAImageResource = img_lib.load_sprite(rel)
	if res == null or not res.is_valid():
		res = img_lib.load_static_bitmap(rel)
	if res != null and res.is_valid():
		_icon_cache[icon_id] = res
		return res
	return null


func draw_icon(
	canvas: CanvasItem,
	icon_id: int,
	pos: Vector2,
	frame_idx: int = 0,
	dst_size: Vector2 = Vector2.ZERO,
	fallback_rel_path: String = "",
	modulate_col: Color = Color(1.0, 1.0, 1.0, 1.0)
) -> bool:
	if canvas == null:
		return false
	var res: CAImageResource = get_icon_resource(icon_id, fallback_rel_path)
	if res != null and res.is_valid():
		var tex: Texture2D = res.get_frame_texture(frame_idx)
		if tex != null:
			var sz: Vector2 = dst_size if (dst_size.x > 0.0 and dst_size.y > 0.0) else tex.get_size()
			var off: Vector2 = res.get_frame_offset(frame_idx) if dst_size == Vector2.ZERO else Vector2.ZERO
			canvas.draw_texture_rect(tex, Rect2(pos + off, sz), false, modulate_col)
			return true
	# Minimal badge fallback if icon asset is absent
	var fb_sz: Vector2 = dst_size if (dst_size.x > 0.0 and dst_size.y > 0.0) else Vector2(20.0, 20.0)
	canvas.draw_rect(Rect2(pos, fb_sz), Color(0.14, 0.36, 0.72, 0.85) * modulate_col, true)
	canvas.draw_rect(Rect2(pos, fb_sz), Color(0.95, 0.84, 0.32, 0.90) * modulate_col, false, 1.5)
	return false


func clear_cache() -> void:
	_icon_cache.clear()
