class_name CatalogDB
extends RefCounted

const ASSETS_ROOT: String = "res://Assets"
const TABLE_GROUPS: Array[String] = ["fx", "charte", "fxasset", "emote"]

var _by_table_id: Dictionary = {}
var _by_name: Dictionary = {}
var _item_code_to_sprite: Dictionary = {}
var _sprite_cache: Dictionary = {}
var _texture_cache: Dictionary = {}


func load_all() -> void:
	_by_table_id.clear()
	_by_name.clear()
	_item_code_to_sprite.clear()

	# Priority order: fx (main) -> charte -> fxasset -> emote/*
	_load_table_file("main", ASSETS_ROOT + "/fx/ObjectTable/ObjectTable/objecttable.json")
	for group in ["charte", "fxasset", "emote"]:
		var ot_root: String = ASSETS_ROOT + "/" + group + "/ObjectTable"
		var dir := DirAccess.open(ot_root)
		if dir == null:
			continue
		var subdirs: PackedStringArray = dir.get_directories()
		subdirs.sort()
		for sub in subdirs:
			var json_path: String = ot_root + "/" + sub + "/objecttable.json"
			if FileAccess.file_exists(json_path):
				_load_table_file(group + "/" + sub, json_path)
	_load_item_attr_file(ASSETS_ROOT + "/fx/Attr/ItemAttr/item_attr.json")


func _load_item_attr_file(path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	var items_arr: Array = []
	if parsed is Dictionary:
		var raw_items: Variant = (parsed as Dictionary).get("items", [])
		if raw_items is Array:
			items_arr = raw_items as Array
	elif parsed is Array:
		items_arr = parsed as Array
	for raw_it in items_arr:
		if not (raw_it is Dictionary):
			continue
		var d: Dictionary = raw_it as Dictionary
		var code_s: String = str(d.get("code", "")).strip_edges()
		var spr_s: String = str(d.get("name", "")).strip_edges()
		if not code_s.is_empty() and not spr_s.is_empty():
			_item_code_to_sprite[code_s] = spr_s


func _load_table_file(table_name: String, path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	var text: String = FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Array):
		return
	for raw_entry in (parsed as Array):
		if not (raw_entry is Dictionary):
			continue
		var entry: Dictionary = raw_entry as Dictionary
		var oid: int = int(entry.get("id", -1))
		var obj_name: String = str(entry.get("name", ""))
		var norm: Dictionary = _normalize_entry(table_name, oid, obj_name, entry.get("states", null))
		_by_table_id[_table_key(table_name, oid)] = norm
		if not obj_name.is_empty() and not _by_name.has(obj_name):
			_by_name[obj_name] = norm


static func _table_key(table_name: String, oid: int) -> String:
	return "%s:%d" % [table_name, oid]


static func _normalize_entry(table_name: String, oid: int, obj_name: String, raw_states: Variant) -> Dictionary:
	var norm_states: Array = []
	if raw_states is Array:
		for st in (raw_states as Array):
			if not (st is Dictionary):
				continue
			var st_dict: Dictionary = st as Dictionary
			var norm_frames: Array = []
			var raw_frames: Variant = st_dict.get("frames", [])
			if raw_frames is Array:
				for fr in (raw_frames as Array):
					if fr is Array and (fr as Array).size() >= 2:
						norm_frames.append({"index": int(fr[0]), "delay": int(fr[1])})
					elif fr is Dictionary:
						norm_frames.append(fr)
			norm_states.append({
				"state": str(st_dict.get("state", "")),
				"sprite": str(st_dict.get("sprite", "")),
				"frames": norm_frames,
			})
	return {
		"table": table_name,
		"id": oid,
		"name": obj_name,
		"states": norm_states,
	}


func get_by_id(table_name: String, oid: int) -> Dictionary:
	return _by_table_id.get(_table_key(table_name, oid), {})


func get_main_id_to_name() -> Dictionary:
	var out: Dictionary = {}
	for key in _by_table_id.keys():
		var kstr: String = str(key)
		if kstr.begins_with("main:"):
			var entry: Dictionary = _by_table_id[key]
			out[int(entry.get("id", -1))] = str(entry.get("name", ""))
	return out


func get_by_name(obj_name: String) -> Dictionary:
	if _by_name.has(obj_name):
		return _by_name[obj_name]
	var spr_rel: String = str(_item_code_to_sprite.get(obj_name, obj_name))
	if not spr_rel.is_empty():
		if _by_name.has(spr_rel):
			return _by_name[spr_rel]
		var spr_meta: Dictionary = _get_sprite_meta(spr_rel)
		if not spr_meta.is_empty():
			var raw_frames: Variant = spr_meta.get("frames", [])
			var norm_frames: Array = []
			if raw_frames is Array:
				for fi in range((raw_frames as Array).size()):
					norm_frames.append({"index": fi, "delay": 3})
			if not norm_frames.is_empty():
				var synth: Dictionary = {
					"table": "sprite_direct",
					"id": -1,
					"name": obj_name,
					"states": [{
						"state": "Default",
						"sprite": spr_rel,
						"frames": norm_frames,
					}],
				}
				_by_name[obj_name] = synth
				return synth
	return {}


func bind_game_object(obj: GameObject, obj_name: String) -> bool:
	var entry: Dictionary = get_by_name(obj_name)
	if entry.is_empty():
		return false
	var tid: int = int(entry.get("id", -1))
	var states: Array = entry.get("states", [])
	if obj is GOItem:
		return (obj as GOItem).bind_item_template(obj_name, tid, states)
	return obj.bind_template(obj_name, tid, states)


func get_default_visual(obj_name: String, preferred_state: String = "Default") -> Dictionary:
	var entry: Dictionary = get_by_name(obj_name)
	if entry.is_empty():
		return {}
	var states: Array = entry.get("states", [])
	if states.is_empty():
		return {}
	var chosen_idx: int = 0
	for i in range(states.size()):
		var st: Dictionary = states[i]
		if str(st.get("state", "")).to_lower() == preferred_state.to_lower():
			chosen_idx = i
			break
	return get_frame_visual(obj_name, chosen_idx, 0)


func get_frame_visual(obj_name: String, state_idx: int, anim_index: int) -> Dictionary:
	var entry: Dictionary = get_by_name(obj_name)
	if entry.is_empty():
		return {}
	var states: Array = entry.get("states", [])
	if state_idx < 0 or state_idx >= states.size():
		return {}
	var st: Dictionary = states[state_idx]
	var frames: Array = st.get("frames", [])
	if anim_index < 0 or anim_index >= frames.size():
		return {}
	var sprite_rel: String = str(st.get("sprite", ""))
	if sprite_rel.is_empty():
		return {}
	var sprite_frame_idx: int = int(frames[anim_index].get("index", 0))
	return _load_sprite_frame(sprite_rel, sprite_frame_idx)


func get_sprite_frame_direct(sprite_rel: String, frame_idx: int = 0) -> Dictionary:
	if sprite_rel.is_empty():
		return {}
	return _load_sprite_frame(sprite_rel, frame_idx)


func get_sprite_frame_count(sprite_rel: String) -> int:
	if sprite_rel.is_empty():
		return 0
	var info: Dictionary = _get_sprite_meta(sprite_rel)
	if info.is_empty():
		return 0
	var frames: Array = info.get("frames", [])
	return frames.size()


func has_sprite(sprite_rel: String) -> bool:
	return get_sprite_frame_count(sprite_rel) > 0


func _load_sprite_frame(sprite_rel: String, frame_idx: int) -> Dictionary:
	var cache_key: String = "%s#%d" % [sprite_rel, frame_idx]
	if _texture_cache.has(cache_key):
		return _texture_cache[cache_key]

	var sprite_info: Dictionary = _get_sprite_meta(sprite_rel)
	if sprite_info.is_empty():
		return {}
	var base_dir: String = str(sprite_info.get("_base_dir", ""))
	var frames: Array = sprite_info.get("frames", [])
	if frame_idx < 0 or frame_idx >= frames.size():
		return {}
	var fmeta: Dictionary = frames[frame_idx]
	var img_rel: String = str(fmeta.get("file", ""))
	if img_rel.is_empty():
		return {}
	var img_path: String = base_dir + "/" + img_rel
	var tex: ImageTexture = null
	if FileAccess.file_exists(img_path):
		var img := Image.load_from_file(ProjectSettings.globalize_path(img_path))
		if img != null and not img.is_empty():
			tex = ImageTexture.create_from_image(img)
	var off: Array = fmeta.get("offset", [0, 0])
	var ox: float = -float(off[0]) if off.size() >= 1 else 0.0
	var oy: float = -float(off[1]) if off.size() >= 2 else 0.0
	var result: Dictionary = {"texture": tex, "offset": Vector2(ox, oy)}
	_texture_cache[cache_key] = result
	return result


func _get_sprite_meta(sprite_rel: String) -> Dictionary:
	if _sprite_cache.has(sprite_rel):
		return _sprite_cache[sprite_rel]
	var clean_rel: String = sprite_rel.replace("\\", "/").strip_edges()
	while clean_rel.begins_with("/"):
		clean_rel = clean_rel.substr(1)
	for group in TABLE_GROUPS:
		var group_root: String = ASSETS_ROOT + "/" + group
		# Always resolve exact disk casing first to avoid Windows Godot Case Mismatch warnings
		var exact_path: String = _resolve_case_insensitive_path(group_root, clean_rel)
		if not exact_path.is_empty():
			var loaded: Dictionary = _try_load_sprite_dir(exact_path)
			if not loaded.is_empty():
				_sprite_cache[sprite_rel] = loaded
				return loaded
			var standalone: Dictionary = _try_load_standalone_image(exact_path)
			if not standalone.is_empty():
				_sprite_cache[sprite_rel] = standalone
				return standalone
	_sprite_cache[sprite_rel] = {}
	return {}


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


static func _try_load_sprite_dir(base_dir: String) -> Dictionary:
	for jname: String in ["sprite.json", "image.json", "bitmap.json", "meta.json"]:
		var json_path: String = base_dir + "/" + jname
		if FileAccess.file_exists(json_path):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(json_path))
			if parsed is Dictionary:
				var meta: Dictionary = parsed as Dictionary
				var raw_frames: Variant = meta.get("frames", null)
				if raw_frames is Array and not (raw_frames as Array).is_empty():
					meta["_base_dir"] = base_dir
					return meta
				var single_file: String = str(meta.get("file", meta.get("image", ""))).strip_edges()
				if not single_file.is_empty() and FileAccess.file_exists(base_dir + "/" + single_file):
					var off_v: Variant = meta.get("offset", [0, 0])
					return {
						"_base_dir": base_dir,
						"frames": [{"file": single_file, "offset": off_v if off_v is Array else [0, 0]}],
					}
	var dir := DirAccess.open(base_dir)
	if dir == null:
		return {}
	var files: PackedStringArray = dir.get_files()
	var img_files: Array[String] = []
	for fn: String in files:
		if _is_supported_image_file(fn):
			img_files.append(fn)
	if img_files.is_empty():
		return {}
	img_files.sort_custom(func(a: String, b: String) -> bool:
		var a_stem: String = a.get_basename()
		var b_stem: String = b.get_basename()
		if a_stem.is_valid_int() and b_stem.is_valid_int():
			return int(a_stem) < int(b_stem)
		return a.naturalnocasecmp_to(b) < 0
	)
	var frames: Array = []
	for fn: String in img_files:
		frames.append({"file": fn, "offset": [0, 0]})
	return {"_base_dir": base_dir, "frames": frames}


static func _try_load_standalone_image(base_path_no_ext: String) -> Dictionary:
	for ext: String in ["", ".png", ".PNG", ".jpg", ".JPG", ".jpeg", ".bmp", ".BMP", ".tga", ".TGA", ".webp"]:
		var candidate: String = base_path_no_ext + ext
		if FileAccess.file_exists(candidate) and _is_supported_image_file(candidate):
			return {
				"_base_dir": candidate.get_base_dir(),
				"frames": [{"file": candidate.get_file(), "offset": [0, 0]}],
			}
	return {}


static func _resolve_case_insensitive_path(root_dir: String, rel_path: String) -> String:
	var parts: PackedStringArray = rel_path.split("/", false)
	if parts.is_empty():
		return ""
	var cur: String = root_dir
	for i in range(parts.size()):
		var part: String = parts[i]
		var target_lower: String = part.to_lower()
		var d := DirAccess.open(cur)
		if d == null:
			return ""
		var matched: String = ""
		for sub: String in d.get_directories():
			if sub.to_lower() == target_lower:
				matched = sub
				break
		if not matched.is_empty():
			cur = cur + "/" + matched
			continue
		if i == parts.size() - 1:
			for fn: String in d.get_files():
				var fl: String = fn.to_lower()
				if fl == target_lower or (_is_supported_image_file(fn) and fn.get_basename().to_lower() == target_lower):
					return cur + "/" + fn
		return ""
	return cur

