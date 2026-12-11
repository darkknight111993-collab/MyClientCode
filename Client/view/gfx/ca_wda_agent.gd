# @orig_class: CWDAAgent
# @port_phase: P1_GFX
class_name CAWDAAgent
extends RefCounted

# Mirrors TSingleton<CWDAAgent> (ca_part2.c:716223-716364):
# Manages unpacked WDA/PAK asset bundles, reference-counted image unit caching,
# batch preloading for stages, and cache eviction on stage transitions.

var img_lib: CAImageLib = null
var _units: Dictionary = {}       # key -> {"res": CAImageResource, "refs": int, "static": bool}
var _pinned_groups: Dictionary = {} # group_name -> Array[String]


func _init(p_img_lib: CAImageLib = null) -> void:
	img_lib = p_img_lib if p_img_lib != null else CAImageLib.new()


func acquire_sprite(rel_path: String) -> CAImageResource:
	return _acquire(rel_path, false)


func acquire_static_bitmap(rel_path: String) -> CAImageResource:
	return _acquire(rel_path, true)


func _acquire(rel_path: String, is_static: bool) -> CAImageResource:
	var key: String = ("bmp:" if is_static else "spr:") + rel_path.replace("\\", "/").strip_edges().to_lower()
	if _units.has(key):
		var rec: Dictionary = _units[key] as Dictionary
		rec["refs"] = int(rec.get("refs", 0)) + 1
		return rec.get("res", null) as CAImageResource

	var res: CAImageResource = img_lib.load_static_bitmap(rel_path) if is_static else img_lib.load_sprite(rel_path)
	if res != null and res.is_valid():
		_units[key] = {"res": res, "refs": 1, "static": is_static, "path": rel_path}
		return res
	return null


func release(rel_path: String, is_static: bool = false) -> void:
	var key: String = ("bmp:" if is_static else "spr:") + rel_path.replace("\\", "/").strip_edges().to_lower()
	if not _units.has(key):
		return
	var rec: Dictionary = _units[key] as Dictionary
	var refs: int = int(rec.get("refs", 1)) - 1
	if refs <= 0:
		_units.erase(key)
	else:
		rec["refs"] = refs


func preload_stage_group(group_name: String, rel_paths: Array, static_paths: Array = []) -> int:
	var loaded_keys: Array[String] = []
	var ok_count: int = 0
	for raw_p in static_paths:
		var p: String = str(raw_p)
		if acquire_static_bitmap(p) != null:
			loaded_keys.append("bmp:" + p)
			ok_count += 1
	for raw_p in rel_paths:
		var p: String = str(raw_p)
		if acquire_sprite(p) != null:
			loaded_keys.append("spr:" + p)
			ok_count += 1
	_pinned_groups[group_name] = loaded_keys
	return ok_count


func release_stage_group(group_name: String) -> void:
	if not _pinned_groups.has(group_name):
		return
	var keys: Array = _pinned_groups[group_name] as Array
	for raw_k in keys:
		var k: String = str(raw_k)
		if k.begins_with("bmp:"):
			release(k.substr(4), true)
		elif k.begins_with("spr:"):
			release(k.substr(4), false)
	_pinned_groups.erase(group_name)


func get_cached_unit_count() -> int:
	return _units.size()


func clear_all() -> void:
	_units.clear()
	_pinned_groups.clear()
	if img_lib != null:
		img_lib.clear_cache()
