# @orig_class: CImageLib, CFxImageLib, CDynamicImgContext, CAutoInitImageHlp, CPackSysMan
# @port_phase: P1_GFX
class_name CAImageLib
extends RefCounted

# Unified Crazy Arcade 2D image & sprite loader mirroring:
#   - sub_A28700 (LoadStaticBitmap — used by CStage::OnCreate for CAStage backgrounds)
#   - sub_A28C50 (LoadSprite — used by Stages/Dialogs/Buttons for LO_LogTable00, LO_Bt*, etc.)
# Performs case-exact directory resolution FIRST so Windows/Linux Godot emits zero Case Mismatch warnings.

const ASSETS_ROOT: String = "res://Assets"
const TABLE_GROUPS: Array[String] = ["fx", "charte", "fxasset", "emote"]
const MAX_BITMAP_CACHE: int = 256
const MAX_SPRITE_CACHE: int = 512

var catalog: CatalogDB = null
var _dir_listing_cache: Dictionary = {}
var _bitmap_cache: Dictionary = {}
var _sprite_cache: Dictionary = {}
var _bitmap_order: Array[String] = []
var _sprite_order: Array[String] = []


func _init(p_catalog: CatalogDB = null) -> void:
	catalog = p_catalog


func clear_cache() -> void:
	_dir_listing_cache.clear()
	_bitmap_cache.clear()
	_sprite_cache.clear()
	_bitmap_order.clear()
	_sprite_order.clear()


func _put_bitmap_cache(key: String, res: CAImageResource) -> void:
	if not _bitmap_cache.has(key):
		_bitmap_order.append(key)
		while _bitmap_order.size() > MAX_BITMAP_CACHE:
			var old_k: String = _bitmap_order.pop_front()
			_bitmap_cache.erase(old_k)
	_bitmap_cache[key] = res


func _put_sprite_cache(key: String, res: CAImageResource) -> void:
	if not _sprite_cache.has(key):
		_sprite_order.append(key)
		while _sprite_order.size() > MAX_SPRITE_CACHE:
			var old_k: String = _sprite_order.pop_front()
			_sprite_cache.erase(old_k)
	_sprite_cache[key] = res


func list_entries(rel_dir: String, group: String = "fx") -> Array[String]:
	var clean: String = _normalize_rel(rel_dir)
	var group_root: String = ASSETS_ROOT + "/" + group
	var resolved: String = resolve_exact_path(group_root, clean)
	if resolved.is_empty():
		return []
	var listing: Dictionary = _get_dir_listing(resolved)
	var out: Array[String] = []
	for dname: String in (listing.get("dirs", []) as Array):
		out.append(dname)
	for fname: String in (listing.get("files", []) as Array):
		if not fname.to_lower().ends_with(".import"):
			out.append(fname)
	out.sort()
	return out


# Mirrors sub_A28700 (CStage::OnCreate -> this[28] = LoadStaticBitmap("LoginStage/CAStage"))
func load_static_bitmap(rel_path: String) -> CAImageResource:
	var key: String = _normalize_rel(rel_path)
	if key.is_empty():
		return null
	if _bitmap_cache.has(key):
		return _bitmap_cache[key] as CAImageResource

	var res: CAImageResource = _load_resource_internal(key, true)
	_put_bitmap_cache(key, res)
	return res


func load_static_bitmap_candidates(candidates: Array) -> CAImageResource:
	for raw_cand in candidates:
		var cand: String = str(raw_cand)
		if cand.is_empty():
			continue
		var res: CAImageResource = load_static_bitmap(cand)
		if res != null and res.is_valid():
			return res
	return null


# Mirrors sub_A28C50 (CLoginStage::LoadImages -> LoadSprite("LoginStage/Lo_LogTable00", ...))
func load_sprite(rel_path: String) -> CAImageResource:
	var key: String = _normalize_rel(rel_path)
	if key.is_empty():
		return null
	if _sprite_cache.has(key):
		return _sprite_cache[key] as CAImageResource

	var res: CAImageResource = _load_resource_internal(key, false)
	_put_sprite_cache(key, res)
	return res


func load_sprite_candidates(candidates: Array) -> CAImageResource:
	for raw_cand in candidates:
		var cand: String = str(raw_cand)
		if cand.is_empty():
			continue
		var res: CAImageResource = load_sprite(cand)
		if res != null and res.is_valid():
			return res
	return null


func _load_resource_internal(clean_rel: String, is_static_bmp: bool) -> CAImageResource:
	# Support archive-qualified paths such as "charte/Icon/...", "emote/Slot/...", "fx/Lobby/..."
	for explicit_group: String in TABLE_GROUPS:
		var pfx: String = explicit_group + "/"
		if clean_rel.to_lower().begins_with(pfx):
			var sub_rel: String = clean_rel.substr(pfx.length())
			var ex_root: String = ASSETS_ROOT + "/" + explicit_group
			var ex_exact: String = resolve_exact_path(ex_root, sub_rel)
			if not ex_exact.is_empty():
				var ex_res: CAImageResource = _load_from_exact_path(sub_rel, ex_exact, is_static_bmp)
				if ex_res != null and ex_res.is_valid():
					return ex_res
			break

	for group: String in TABLE_GROUPS:
		var group_root: String = ASSETS_ROOT + "/" + group
		var exact: String = resolve_exact_path(group_root, clean_rel)
		if exact.is_empty():
			continue
		var res: CAImageResource = _load_from_exact_path(clean_rel, exact, is_static_bmp)
		if res != null and res.is_valid():
			return res

	# Fallback to CatalogDB objecttable lookup (e.g. aliases / ItemAttr)
	if catalog != null:
		var vis0: Dictionary = catalog.get_sprite_frame_direct(clean_rel, 0)
		if vis0.is_empty() or vis0.get("texture", null) == null:
			vis0 = catalog.get_default_visual(clean_rel, "Default")
		var tex0: Texture2D = vis0.get("texture", null) as Texture2D
		if tex0 != null:
			var out := CAImageResource.new()
			out.resource_path = clean_rel
			out.resolved_disk_path = clean_rel
			out.is_static_bitmap = is_static_bmp
			var fcount: int = maxi(1, catalog.get_sprite_frame_count(clean_rel))
			var delays_ms: Array[int] = catalog.get_sprite_frame_delays_ms(clean_rel, fcount)
			for fi in range(fcount):
				var v: Dictionary = catalog.get_sprite_frame_direct(clean_rel, fi)
				var t: Texture2D = v.get("texture", null) as Texture2D
				if t != null:
					var off: Vector2 = v.get("offset", Vector2.ZERO) as Vector2
					var d_ms: int = delays_ms[fi] if fi < delays_ms.size() else 100
					var f_flag: int = int(v.get("flag", -1))
					var f_ex_v: Variant = v.get("extra", [])
					var f_ex: Array = f_ex_v as Array if f_ex_v is Array else []
					out.append_frame(t, Vector2.ZERO if is_static_bmp else off, d_ms, f_flag, f_ex)
			if out.is_valid():
				return out
	return null


func _load_from_exact_path(rel_path: String, exact_path: String, is_static_bmp: bool) -> CAImageResource:
	# Case 1: Standalone image file (e.g. Assets/fx/LoginStage/CAStage.png or .bmp or .jpg)
	if _is_supported_image_file(exact_path) and FileAccess.file_exists(exact_path):
		var tex: ImageTexture = _load_texture_from_disk(exact_path, not is_static_bmp)
		if tex != null:
			var res := CAImageResource.new()
			res.resource_path = rel_path
			res.resolved_disk_path = exact_path
			res.is_static_bitmap = is_static_bmp
			res.append_frame(tex, Vector2.ZERO, 100)
			return res
		return null

	# Case 2: Directory containing sprite.json / image.json / bitmap.json / meta.json / loose image files
	var listing: Dictionary = _get_dir_listing(exact_path)
	if listing.is_empty():
		return null
	var files_lower: Dictionary = listing.get("files_lower", {}) as Dictionary

	# 2a. Check JSON descriptor first
	for jname: String in ["sprite.json", "image.json", "bitmap.json", "meta.json"]:
		if files_lower.has(jname):
			var actual_jname: String = str(files_lower[jname])
			var json_path: String = exact_path + "/" + actual_jname
			var res_json: CAImageResource = _load_from_json_descriptor(rel_path, exact_path, json_path, is_static_bmp)
			if res_json != null and res_json.is_valid():
				return res_json

	# 2b. Check loose image files directly inside the folder (e.g. CAStage/0.png, CAStage/image.png, CAStage/bg.jpg)
	var img_files: Array[String] = []
	for fn: String in (listing.get("files", []) as Array):
		if _is_supported_image_file(fn):
			img_files.append(fn)
	if not img_files.is_empty():
		img_files.sort_custom(func(a: String, b: String) -> bool:
			var astem: String = a.get_basename()
			var bstem: String = b.get_basename()
			if astem.is_valid_int() and bstem.is_valid_int():
				return int(astem) < int(bstem)
			return a.naturalnocasecmp_to(b) < 0
		)
		var res_dir := CAImageResource.new()
		res_dir.resource_path = rel_path
		res_dir.resolved_disk_path = exact_path
		res_dir.is_static_bitmap = is_static_bmp
		for fn: String in img_files:
			var tex: ImageTexture = _load_texture_from_disk(exact_path + "/" + fn, not is_static_bmp)
			if tex != null:
				res_dir.append_frame(tex, Vector2.ZERO, 100)
		if res_dir.is_valid():
			return res_dir

	# 2c. Check one level deeper if unpacker nested frames inside e.g. frames/ or img/
	for sub: String in (listing.get("dirs", []) as Array):
		var sub_res: CAImageResource = _load_from_exact_path(rel_path, exact_path + "/" + sub, is_static_bmp)
		if sub_res != null and sub_res.is_valid():
			return sub_res
	return null


func _load_from_json_descriptor(rel_path: String, base_dir: String, json_path: String, is_static_bmp: bool) -> CAImageResource:
	if not FileAccess.file_exists(json_path):
		return null
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(json_path))
	if not (parsed is Dictionary):
		return null
	var meta: Dictionary = parsed as Dictionary
	var res := CAImageResource.new()
	res.resource_path = rel_path
	res.resolved_disk_path = json_path
	res.is_static_bitmap = is_static_bmp

	var raw_frames: Variant = meta.get("frames", null)
	if raw_frames is Array and not (raw_frames as Array).is_empty():
		var rf_arr: Array = raw_frames as Array
		var fallback_delays: Array[int] = (
			catalog.get_sprite_frame_delays_ms(rel_path, rf_arr.size())
			if catalog != null
			else CatalogDB.compute_default_delays_ms(rel_path, rf_arr.size())
		)
		var fi: int = 0
		for rf in rf_arr:
			if not (rf is Dictionary):
				fi += 1
				continue
			var fd: Dictionary = rf as Dictionary
			var file_rel: String = str(fd.get("file", fd.get("image", fd.get("path", "")))).strip_edges()
			if file_rel.is_empty():
				fi += 1
				continue
			var exact_img: String = resolve_exact_path(base_dir, file_rel)
			if exact_img.is_empty():
				fi += 1
				continue
			var tex: ImageTexture = _load_texture_from_disk(exact_img, not is_static_bmp)
			if tex == null:
				fi += 1
				continue
			var off_arr: Variant = fd.get("offset", [0, 0])
			var ox: float = 0.0
			var oy: float = 0.0
			if not is_static_bmp and off_arr is Array:
				var oa: Array = off_arr as Array
				if oa.size() >= 1:
					ox = -float(oa[0])
				if oa.size() >= 2:
					oy = -float(oa[1])
			var default_d: int = fallback_delays[fi] if fi < fallback_delays.size() else 100
			var delay_ms: int = int(fd.get("delay", default_d)) if fd.has("delay") else default_d
			var flag_val: int = int(fd.get("flag", -1))
			var extra_v: Variant = fd.get("extra", [])
			var extra_arr: Array = extra_v as Array if extra_v is Array else []
			res.append_frame(tex, Vector2(ox, oy), delay_ms, flag_val, extra_arr)
			fi += 1
		if res.is_valid():
			return res

	# Single-file JSON descriptor (bitmap.json / image.json / meta.json)
	for k: String in ["file", "image", "bitmap", "src", "path", "png"]:
		var single_rel: String = str(meta.get(k, "")).strip_edges()
		if single_rel.is_empty():
			continue
		var exact_single: String = resolve_exact_path(base_dir, single_rel)
		if exact_single.is_empty():
			continue
		var tex: ImageTexture = _load_texture_from_disk(exact_single, not is_static_bmp)
		if tex != null:
			var ox: float = 0.0
			var oy: float = 0.0
			var off_v: Variant = meta.get("offset", [0, 0])
			if not is_static_bmp and off_v is Array:
				var oa2: Array = off_v as Array
				if oa2.size() >= 1:
					ox = -float(oa2[0])
				if oa2.size() >= 2:
					oy = -float(oa2[1])
			res.append_frame(tex, Vector2(ox, oy), 100)
			return res
	return null


func _load_texture_from_disk(res_path: String, apply_bmp_colorkey: bool = false) -> ImageTexture:
	if not FileAccess.file_exists(res_path):
		return null
	var img := Image.load_from_file(ProjectSettings.globalize_path(res_path))
	if img == null or img.is_empty():
		return null
	# Classic CA BMP sprites without alpha channel sometimes use #FF00FF magenta color-key
	if apply_bmp_colorkey and res_path.to_lower().ends_with(".bmp"):
		if img.get_format() != Image.FORMAT_RGBA8:
			img.convert(Image.FORMAT_RGBA8)
		var w: int = img.get_width()
		var h: int = img.get_height()
		for y in range(h):
			for x in range(w):
				var c: Color = img.get_pixel(x, y)
				if c.r8 >= 250 and c.g8 <= 5 and c.b8 >= 250:
					img.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
	return ImageTexture.create_from_image(img)


func resolve_exact_path(root_dir: String, rel_path: String) -> String:
	var clean: String = _normalize_rel(rel_path)
	if clean.is_empty():
		return root_dir if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(root_dir)) else ""
	var parts: PackedStringArray = clean.split("/", false)
	var cur: String = root_dir
	for i in range(parts.size()):
		var listing: Dictionary = _get_dir_listing(cur)
		if listing.is_empty():
			return ""
		var target_lower: String = parts[i].to_lower()
		var dirs_lower: Dictionary = listing.get("dirs_lower", {}) as Dictionary
		if dirs_lower.has(target_lower):
			cur = cur + "/" + str(dirs_lower[target_lower])
			continue
		if i == parts.size() - 1:
			var files_lower: Dictionary = listing.get("files_lower", {}) as Dictionary
			if files_lower.has(target_lower):
				return cur + "/" + str(files_lower[target_lower])
			var stems_lower: Dictionary = listing.get("img_stems_lower", {}) as Dictionary
			if stems_lower.has(target_lower):
				return cur + "/" + str(stems_lower[target_lower])
		return ""
	return cur


func _get_dir_listing(dir_path: String) -> Dictionary:
	if _dir_listing_cache.has(dir_path):
		return _dir_listing_cache[dir_path] as Dictionary
	var d := DirAccess.open(dir_path)
	if d == null:
		_dir_listing_cache[dir_path] = {}
		return {}
	var dirs: Array[String] = []
	var dirs_lower: Dictionary = {}
	for sub: String in d.get_directories():
		dirs.append(sub)
		dirs_lower[sub.to_lower()] = sub
	var files: Array[String] = []
	var files_lower: Dictionary = {}
	var img_stems_lower: Dictionary = {}
	for fn: String in d.get_files():
		files.append(fn)
		var fl: String = fn.to_lower()
		files_lower[fl] = fn
		if _is_supported_image_file(fn):
			var stem_l: String = fn.get_basename().to_lower()
			if not img_stems_lower.has(stem_l):
				img_stems_lower[stem_l] = fn
	var info: Dictionary = {
		"dirs": dirs,
		"dirs_lower": dirs_lower,
		"files": files,
		"files_lower": files_lower,
		"img_stems_lower": img_stems_lower,
	}
	_dir_listing_cache[dir_path] = info
	return info


static func _normalize_rel(rel_path: String) -> String:
	var s: String = rel_path.replace("\\", "/").strip_edges()
	while s.begins_with("/"):
		s = s.substr(1)
	while s.ends_with("/"):
		s = s.substr(0, s.length() - 1)
	return s


static func _is_supported_image_file(fn: String) -> bool:
	var fl: String = fn.to_lower()
	return (
		fl.ends_with(".png")
		or fl.ends_with(".jpg")
		or fl.ends_with(".jpeg")
		or fl.ends_with(".bmp")
		or fl.ends_with(".tga")
		or fl.ends_with(".webp")
	)
