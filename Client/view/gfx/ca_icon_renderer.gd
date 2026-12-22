# @orig_class: CIconMan
# @port_phase: P1_GFX
class_name CAIconRenderer
extends RefCounted

# Mirrors CIconMan (ca_part2.c:13942) at View layer.
# Bridges Client/sim/system/icon_man.gd + CAImageLib for item/grade/channel/guild icons.

const MAX_ICON_CACHE: int = 512

var sim_icon_man: IconMan = null
var img_lib: CAImageLib = null
var _icon_cache: Dictionary = {} # String/int key -> CAImageResource
var _icon_order: Array = []


func _init(p_img_lib: CAImageLib = null, p_sim_icon_man: IconMan = null) -> void:
	img_lib = p_img_lib
	sim_icon_man = p_sim_icon_man


func _put_icon_cache(cache_key: Variant, res: CAImageResource) -> void:
	if not _icon_cache.has(cache_key):
		_icon_order.append(cache_key)
		while _icon_order.size() > MAX_ICON_CACHE:
			var old_k: Variant = _icon_order.pop_front()
			_icon_cache.erase(old_k)
	_icon_cache[cache_key] = res


func register_icon(icon_id: int, rel_path: String) -> void:
	if sim_icon_man != null:
		sim_icon_man.register_icon(icon_id, rel_path)
	if img_lib != null and not rel_path.is_empty():
		var res: CAImageResource = img_lib.load_sprite(rel_path)
		if res == null or not res.is_valid():
			res = img_lib.load_static_bitmap(rel_path)
		if res != null and res.is_valid():
			_put_icon_cache(icon_id, res)


func get_icon_resource(icon_id: int, fallback_rel_path: String = "") -> CAImageResource:
	var rel: String = ""
	if sim_icon_man != null:
		rel = sim_icon_man.get_icon_path(icon_id)
	if rel.is_empty():
		rel = fallback_rel_path
	var cache_key: Variant = rel if not rel.is_empty() else icon_id
	if _icon_cache.has(cache_key):
		return _icon_cache[cache_key] as CAImageResource
	if rel.is_empty() or img_lib == null:
		return null
	var clean_rel: String = rel.replace("\\", "/").strip_edges()
	if clean_rel.begins_with("res://Assets/"):
		clean_rel = clean_rel.substr(13)
	elif clean_rel.begins_with("Client/Assets/"):
		clean_rel = clean_rel.substr(14)
	elif clean_rel.begins_with("Assets/"):
		clean_rel = clean_rel.substr(7)
	var res: CAImageResource = img_lib.load_sprite(clean_rel)
	if res == null or not res.is_valid():
		var cands: Array[String] = CosmeticRegistry.expand_sprite_candidates(clean_rel)
		if cands.size() > 1 or (cands.size() == 1 and cands[0] != clean_rel):
			res = img_lib.load_sprite_candidates(cands)
	if res == null or not res.is_valid():
		res = img_lib.load_static_bitmap(clean_rel)
	if res != null and res.is_valid():
		_put_icon_cache(cache_key, res)
		return res
	return null


func draw_icon(
	canvas: CanvasItem,
	icon_id: int,
	pos: Vector2,
	frame_idx: int = 0,
	dst_size: Vector2 = Vector2.ZERO,
	fallback_rel_path: String = "",
	modulate_col: Color = Color(1.0, 1.0, 1.0, 1.0),
	no_fallback_draw: bool = false
) -> bool:
	if canvas == null:
		return false
	var res: CAImageResource = get_icon_resource(icon_id, fallback_rel_path)
	if res != null and res.is_valid():
		var tex: Texture2D = res.get_frame_texture(frame_idx)
		if tex != null:
			var nat_sz: Vector2 = tex.get_size()
			if dst_size.x > 0.0 and dst_size.y > 0.0:
				# Native 1:1 size centered in slot (C++ sub_88C053/sub_A26F80); only downscale proportionally if oversized.
				var sc: float = minf(1.0, minf(dst_size.x / maxf(1.0, nat_sz.x), dst_size.y / maxf(1.0, nat_sz.y)))
				var draw_sz: Vector2 = (nat_sz * sc).round()
				var draw_pos: Vector2 = pos + ((dst_size - draw_sz) * 0.5).round()
				canvas.draw_texture_rect(tex, Rect2(draw_pos, draw_sz), false, modulate_col)
			else:
				var off: Vector2 = res.get_frame_offset(frame_idx)
				canvas.draw_texture_rect(tex, Rect2(pos + off, nat_sz), false, modulate_col)
			return true
	if no_fallback_draw:
		return false
	# Minimal badge fallback if icon asset is absent
	var fb_sz: Vector2 = dst_size if (dst_size.x > 0.0 and dst_size.y > 0.0) else Vector2(20.0, 20.0)
	canvas.draw_rect(Rect2(pos, fb_sz), Color(0.14, 0.36, 0.72, 0.85) * modulate_col, true)
	canvas.draw_rect(Rect2(pos, fb_sz), Color(0.95, 0.84, 0.32, 0.90) * modulate_col, false, 1.5)
	return false


func clear_cache() -> void:
	_icon_cache.clear()
	_icon_order.clear()
