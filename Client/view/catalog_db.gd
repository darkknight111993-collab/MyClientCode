class_name CatalogDB
extends RefCounted

const ASSETS_ROOT: String = "res://Assets"
const TABLE_GROUPS: Array[String] = ["fx", "charte", "fxasset", "emote"]
const SIM_TICK_MS: int = 30

var _by_table_id: Dictionary = {}
var _by_name: Dictionary = {}
var _item_code_to_sprite: Dictionary = {}
var _sprite_delays_by_rel: Dictionary = {} # lower sprite_rel -> Array[int] tick delays
var _sprite_cache: Dictionary = {}
var _texture_cache: Dictionary = {}
var _manifest_indexer: ManifestAssetIndexer = null
var _character_index: Dictionary = {} # char_code -> { state_key -> { part ("A"/"B"/"C"/"") -> { pass ("static"/"adjust"/"color") -> "Character/..." } } }
var _character_state_lookup: Dictionary = {} # char_code -> { lower_state_key -> canonical_state_key }
var _shared_img_lib: CAImageLib = null


func get_shared_image_lib() -> CAImageLib:
	if _shared_img_lib == null:
		_shared_img_lib = CAImageLib.new(self)
	return _shared_img_lib


func clear_caches() -> void:
	_texture_cache.clear()
	_sprite_cache.clear()
	_by_table_id.clear()
	_by_name.clear()
	_item_code_to_sprite.clear()
	_sprite_delays_by_rel.clear()
	_character_index.clear()
	_character_state_lookup.clear()
	_manifest_indexer = null
	if _shared_img_lib != null:
		_shared_img_lib.clear_cache()
		_shared_img_lib.catalog = null
		_shared_img_lib = null


func bind_manifest_indexer(indexer: ManifestAssetIndexer) -> void:
	_manifest_indexer = indexer
	_index_character_folders()


func get_manifest_folder_sprites(archive: String, folder_name: String) -> Array:
	if _manifest_indexer == null:
		return []
	return _manifest_indexer.get_folder_entries(archive, folder_name)


func resolve_manifest_prefix_sprite(prefix: String, archive: String = "fx") -> String:
	if _manifest_indexer == null or prefix.is_empty():
		return ""
	var hits: Array[String] = _manifest_indexer.get_entries_matching_prefix(archive, prefix)
	if hits.is_empty():
		return ""
	return hits[0]


func load_all() -> void:
	_by_table_id.clear()
	_by_name.clear()
	_item_code_to_sprite.clear()
	_sprite_delays_by_rel.clear()
	_character_index.clear()
	_character_state_lookup.clear()

	# Priority order: fx (main) -> charte -> fxasset -> emote/*
	_load_table_file("main", ASSETS_ROOT + "/fx/ObjectTable/ObjectTable/objecttable.json")
	if not _has_main_table_entries():
		_load_name_table_xml(ASSETS_ROOT + "/fx/ObjectTable/NameTable/data.xml")
	for group in ["charte", "fxasset", "emote"]:
		var ot_root: String = ASSETS_ROOT + "/" + group
		var ot_dir_path: String = ot_root + "/ObjectTable"
		var dir := DirAccess.open(ot_dir_path)
		if dir == null:
			continue
		var subdirs: PackedStringArray = dir.get_directories()
		subdirs.sort()
		for sub in subdirs:
			var json_path: String = ot_dir_path + "/" + sub + "/objecttable.json"
			if FileAccess.file_exists(json_path):
				_load_table_file(group + "/" + sub, json_path)
	_load_item_attr_file(ASSETS_ROOT + "/fx/Attr/ItemAttr/item_attr.json")
	_index_character_folders()


func _has_main_table_entries() -> bool:
	for k in _by_table_id.keys():
		if str(k).begins_with("main:"):
			return true
	return false


func _load_name_table_xml(path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	var xml_text: String = FileAccess.get_file_as_string(path)
	if xml_text.is_empty():
		return
	var oid: int = 10000
	var pos: int = 0
	while true:
		var marker_idx: int = xml_text.find("name=\"", pos)
		if marker_idx < 0:
			break
		var start_i: int = marker_idx + 6
		var end_i: int = xml_text.find("\"", start_i)
		if end_i < 0:
			break
		pos = end_i + 1
		var obj_name: String = xml_text.substr(start_i, end_i - start_i).strip_edges()
		if obj_name.is_empty():
			continue
		var key: String = _table_key("main", oid)
		if not _by_name.has(obj_name):
			var spr_meta: Dictionary = _get_sprite_meta(obj_name)
			var norm_frames: Array = []
			if not spr_meta.is_empty():
				var raw_frames: Variant = spr_meta.get("frames", [])
				if raw_frames is Array:
					var fcount: int = (raw_frames as Array).size()
					var delays: Array[int] = get_sprite_frame_delays_ticks(obj_name, fcount)
					for fi in range(fcount):
						norm_frames.append({"index": fi, "delay": delays[fi] if fi < delays.size() else 3})
			if not norm_frames.is_empty():
				var entry: Dictionary = {
					"table": "main",
					"id": oid,
					"name": obj_name,
					"states": [{"state": "Default", "sprite": obj_name, "frames": norm_frames}],
				}
				_by_table_id[key] = entry
				_by_name[obj_name] = entry
				_index_state_delays(entry)
		oid += 1


func _load_item_attr_file(path: String) -> void:
	var res_man: ItemResourceMan = ItemResourceMan.get_singleton()
	if not res_man.is_loaded:
		if not res_man.load_from_default_paths(ASSETS_ROOT):
			if FileAccess.file_exists(path):
				var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
				if parsed is Dictionary:
					res_man.load_json_dict(parsed as Dictionary, path)
	for it: ItemAttr in res_man.items:
		if it == null:
			continue
		var code_s: String = it.code.strip_edges()
		var spr_s: String = it.template_name.strip_edges()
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
		_index_state_delays(norm)


func _index_state_delays(norm_entry: Dictionary) -> void:
	var states: Variant = norm_entry.get("states", [])
	if not (states is Array):
		return
	for raw_st in (states as Array):
		if not (raw_st is Dictionary):
			continue
		var st: Dictionary = raw_st as Dictionary
		var spr: String = str(st.get("sprite", "")).replace("\\", "/").strip_edges().to_lower()
		if spr.is_empty() or _sprite_delays_by_rel.has(spr):
			continue
		var frs: Variant = st.get("frames", [])
		if not (frs is Array) or (frs as Array).is_empty():
			continue
		var by_idx: Dictionary = {}
		var max_idx: int = -1
		for raw_f in (frs as Array):
			if not (raw_f is Dictionary):
				continue
			var fd: Dictionary = raw_f as Dictionary
			var fi: int = int(fd.get("index", 0))
			var d_ticks: int = maxi(1, int(fd.get("delay", 3)))
			if fi >= 0:
				if not by_idx.has(fi):
					by_idx[fi] = d_ticks
				if fi > max_idx:
					max_idx = fi
		if max_idx >= 0:
			var arr: Array[int] = []
			arr.resize(max_idx + 1)
			for i in range(max_idx + 1):
				arr[i] = int(by_idx.get(i, 3))
			_sprite_delays_by_rel[spr] = arr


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


const DIRECT_SPRITE_ALIASES: Dictionary = {
	"Bomb/BasicBomb": "Bomb/Bomb00",
	"Bomb/RemoteBomb": "Bomb/BombRadio",
	"Bomb/SprinklerBomb": "Bomb/Pang_Bomb00",
	"Bomb/RPGMonBomb01": "Bomb/Pang_Bomb01",
	"Flame/Flame": "Bomb/Fire00",
	"Flame/FlameSnow": "Bomb/SnowFire",
	"Flame/FlameBlind": "Bomb/FireBlind",
	"Bomb/Bubble": "Bomb/Bubble00",
	"Bubble/Bubble": "Bomb/Bubble00",
	"BombExplosion/BombExplosion001": "Bomb/BombExplosion001",
	"BombExplosion/BombExplosion002": "Bomb/BombExplosion002",
	"BombExplosion/BombExplosion003": "Bomb/BombExplosion003",
	"BombExplosion/BombExplosion004": "Bomb/BombExplosion004",
	"Pet/Pet_001": "Pet/Pet001_blink",
	"Pet/Pet_002": "Pet/Pet002_Blink",
	"Pet/Pet_003": "Pet/Pet003_Blink",
	"Pet/Pet_004": "Pet/Pet004_Blink",
	"Pet/Pet_005": "Pet/Pet005_Blink",
	"Pet/Pet_006": "Pet/Pet006_Blink",
	"Pet/Pet_007": "Pet/Pet007_Blink",
	"Pet/Pet_008": "Pet/Pet008_Blink",
	"Pet/Pet_009": "Pet/Pet009_blink",
	"Pet/Pet_010": "Pet/Pet010_TC_blinkLayerStatic",
	"Pet/Pet_011": "Pet/Pet011_blink",
	"Pet/Pet_012": "Pet/Pet012_blink",
	"Pet/Pet_013": "Pet/Pet013_blink",
	"Pet/Pet_014": "Pet/Pet014_Blink",
	"Pet/Pet_015": "Pet/Pet015_TC_blinkLayerStatic",
	"Pet/Pet_016": "Pet/Pet016_blink",
	"Pet/Pet_017": "Pet/Pet017_Blink",
	"Pet/Pet_018": "Pet/Pet018_Blink",
	"Pet/Pet_019": "Pet/Pet019_Blink",
	"Pet/Pet_020": "Pet/Pet020_Blink",
	"Pet/Pet_021": "Pet/Pet021_Blink",
	"Pet/Pet_022": "Pet/Pet022_blink",
	"Pet/Pet_023": "Pet/Pet023_blink",
	"Pet/Pet_024": "Pet/Pet024_blink",
	"Pet/Pet_025": "Pet/Pet025_blink",
	"Pet/Pet_026": "Pet/Pet026_Blink",
	"Pet/Pet_027": "Pet/Pet027_Blink",
}


static func compute_default_delays_ticks(sprite_rel: String, frame_count: int) -> Array[int]:
	var count: int = maxi(0, frame_count)
	var out: Array[int] = []
	if count == 0:
		return out
	var low: String = sprite_rel.replace("\\", "/").strip_edges().to_lower()
	# Fast burst effects (water jets, bomb explosions, snow bursts)
	if (
		low.find("fire") >= 0
		or low.find("flame") >= 0
		or low.find("explosion") >= 0
		or low.find("snowballex") >= 0
		or low.find("snowhit") >= 0
	):
		for _i in range(count):
			out.append(2)
		return out
	# Bomb throb cycle matching BombDeco/Bomb001 (6 ticks = 180ms/frame)
	if (
		low.begins_with("bomb/bomb")
		or low.begins_with("bomb/pang_bomb")
		or low.begins_with("bomb/basicbomb")
		or low.begins_with("bomb/remotebomb")
		or low.begins_with("bomb/sprinklerbomb")
		or low.begins_with("bombdeco/")
	):
		for _i in range(count):
			out.append(6)
		return out
	# Water bubble wobble
	if low.find("bubble") >= 0:
		for _i in range(count):
			out.append(5)
		return out
	# GradeDeco portrait frames (5 ticks, brief pause on final frame)
	if low.begins_with("gradedeco/"):
		for i in range(count):
			out.append(10 if (count > 1 and i == count - 1) else 5)
		return out
	# Character portrait / blink (hold open eyes 25 ticks, blink 5 ticks)
	if low.begins_with("character/") and (low.find("-blink") >= 0 or low.find("-portrait") >= 0):
		for i in range(count):
			out.append(25 if (count > 1 and i == 0) else 5)
		return out
	# Character walk / ride / drill (3 ticks = 90ms/frame matching _ForITE/C00)
	if low.begins_with("character/") and (low.find("-walk") >= 0 or low.find("-ride") >= 0 or low.find("-dril") >= 0):
		for _i in range(count):
			out.append(3)
		return out
	# Character expressive / action states
	if low.begins_with("character/"):
		for _i in range(count):
			out.append(4)
		return out
	# Field items & collectibles
	if low.begins_with("item/") or low.begins_with("itemicon/"):
		for _i in range(count):
			out.append(4)
		return out
	# Default fallback (3 ticks = 90ms/frame)
	for _i in range(count):
		out.append(3)
	return out


static func compute_default_delays_ms(sprite_rel: String, frame_count: int) -> Array[int]:
	var ticks: Array[int] = compute_default_delays_ticks(sprite_rel, frame_count)
	var out: Array[int] = []
	for t: int in ticks:
		out.append(maxi(30, t * SIM_TICK_MS))
	return out


func get_sprite_frame_delays_ticks(sprite_rel: String, frame_count: int) -> Array[int]:
	var count: int = maxi(0, frame_count)
	if count == 0:
		return []
	var low: String = sprite_rel.replace("\\", "/").strip_edges().to_lower()
	if _sprite_delays_by_rel.has(low):
		var src: Array = _sprite_delays_by_rel[low] as Array
		if not src.is_empty():
			var out: Array[int] = []
			for i in range(count):
				out.append(maxi(1, int(src[mini(i, src.size() - 1)])))
			return out
	return compute_default_delays_ticks(sprite_rel, count)


func get_sprite_frame_delays_ms(sprite_rel: String, frame_count: int) -> Array[int]:
	var ticks: Array[int] = get_sprite_frame_delays_ticks(sprite_rel, frame_count)
	var out: Array[int] = []
	for t: int in ticks:
		out.append(maxi(30, t * SIM_TICK_MS))
	return out


func _build_synth_state(state_name: String, sprite_rel: String, single_frame_only: bool = false) -> Dictionary:
	var spr_meta: Dictionary = _get_sprite_meta(sprite_rel)
	if spr_meta.is_empty():
		return {}
	var raw_frames: Variant = spr_meta.get("frames", [])
	if not (raw_frames is Array) or (raw_frames as Array).is_empty():
		return {}
	var fcount: int = 1 if single_frame_only else (raw_frames as Array).size()
	var delays: Array[int] = get_sprite_frame_delays_ticks(sprite_rel, fcount)
	var norm_frames: Array = []
	for fi in range(fcount):
		var d_ticks: int = delays[fi] if fi < delays.size() else 3
		norm_frames.append({"index": fi, "delay": d_ticks})
	return {
		"state": state_name,
		"sprite": sprite_rel,
		"frames": norm_frames,
	}


static func parse_character_folder_name(folder_name: String) -> Dictionary:
	var clean: String = folder_name.replace("\\", "/").strip_edges()
	if clean.begins_with("Character/"):
		clean = clean.substr("Character/".length())
	var dash_idx: int = clean.find("-")
	if dash_idx <= 0:
		return {}
	var char_code: String = clean.substr(0, dash_idx)
	var rest: String = clean.substr(dash_idx + 1)
	if rest.is_empty():
		return {}
	var pass_name: String = "static"
	var stem: String = rest
	if rest.ends_with("LayerStatic"):
		pass_name = "static"
		stem = rest.substr(0, rest.length() - "LayerStatic".length())
	elif rest.ends_with("LayerAdjust"):
		pass_name = "adjust"
		stem = rest.substr(0, rest.length() - "LayerAdjust".length())
	elif rest.ends_with("LayerColor"):
		pass_name = "color"
		stem = rest.substr(0, rest.length() - "LayerColor".length())
	var part: String = ""
	var state_key: String = stem
	if stem.ends_with("_A") or stem.ends_with("_B") or stem.ends_with("_C"):
		part = stem.substr(stem.length() - 1, 1)
		state_key = stem.substr(0, stem.length() - 2)
	elif stem.length() > 1 and (stem.ends_with("A") or stem.ends_with("B") or stem.ends_with("C")) and rest.find("Layer") >= 0 and stem.ends_with("_" + stem.substr(stem.length() - 1, 1)):
		part = stem.substr(stem.length() - 1, 1)
		state_key = stem.substr(0, stem.length() - 2)
	if state_key.is_empty():
		return {}
	return {
		"char_code": char_code,
		"state_key": state_key,
		"part": part,
		"pass": pass_name,
		"rel_path": "Character/" + clean,
	}


static func derive_adjust_sprite_rel(static_rel: String) -> String:
	if static_rel.is_empty():
		return ""
	if static_rel.ends_with("LayerStatic"):
		return static_rel.substr(0, static_rel.length() - "LayerStatic".length()) + "LayerAdjust"
	if static_rel.find("LayerStatic") != -1:
		return static_rel.replace("LayerStatic", "LayerAdjust")
	return ""


func _register_character_folder(folder_name: String) -> void:
	var parsed: Dictionary = parse_character_folder_name(folder_name)
	if parsed.is_empty():
		return
	var cc: String = str(parsed["char_code"])
	var sk: String = str(parsed["state_key"])
	var part: String = str(parsed["part"])
	var pass_name: String = str(parsed["pass"])
	var rel: String = str(parsed["rel_path"])
	if not _character_index.has(cc):
		_character_index[cc] = {}
	if not _character_state_lookup.has(cc):
		_character_state_lookup[cc] = {}
	var states_map: Dictionary = _character_index[cc] as Dictionary
	var lookup_map: Dictionary = _character_state_lookup[cc] as Dictionary
	var sk_low: String = sk.to_lower()
	if lookup_map.has(sk_low):
		sk = str(lookup_map[sk_low])
	else:
		lookup_map[sk_low] = sk
	if not states_map.has(sk):
		states_map[sk] = {}
	var part_map: Dictionary = states_map[sk] as Dictionary
	if not part_map.has(part):
		part_map[part] = {}
	var pass_map: Dictionary = part_map[part] as Dictionary
	var existing: String = str(pass_map.get(pass_name, ""))
	if not existing.is_empty():
		var existing_has_layer: bool = existing.ends_with("LayerStatic") or existing.ends_with("LayerAdjust") or existing.ends_with("LayerColor")
		var rel_has_layer: bool = rel.ends_with("LayerStatic") or rel.ends_with("LayerAdjust") or rel.ends_with("LayerColor")
		if existing_has_layer or not rel_has_layer:
			return
	pass_map[pass_name] = rel


func _index_character_folders() -> void:
	# 1. Scan Assets/fx/Character directly on disk (full folder structure: B01-*, C00-*, N01-*, Z01-*, etc.)
	var char_dir_path: String = ASSETS_ROOT + "/fx/Character"
	var dir := DirAccess.open(char_dir_path)
	if dir != null:
		var subdirs: PackedStringArray = dir.get_directories()
		subdirs.sort()
		for sub: String in subdirs:
			_register_character_folder(sub)
	# 2. Index entries from fx/manifest.json if bound
	if _manifest_indexer != null:
		var manifest_hits: Array[String] = _manifest_indexer.get_entries_matching_prefix("fx", "Character/")
		for mhit: String in manifest_hits:
			_register_character_folder(mhit)
	# 3. Index sprite refs already loaded from ObjectTable
	for entry_v in _by_name.values():
		if not (entry_v is Dictionary):
			continue
		var states_v: Variant = (entry_v as Dictionary).get("states", [])
		if not (states_v is Array):
			continue
		for st_v in (states_v as Array):
			if st_v is Dictionary:
				var spr: String = str((st_v as Dictionary).get("sprite", ""))
				if spr.begins_with("Character/"):
					_register_character_folder(spr)


func get_character_codes() -> Array[String]:
	var out: Array[String] = []
	for k in _character_index.keys():
		out.append(str(k))
	out.sort()
	return out


func get_character_state_names(char_code: String) -> Array[String]:
	var out: Array[String] = []
	var states_v: Variant = _character_index.get(char_code, null)
	if states_v is Dictionary:
		for sk in (states_v as Dictionary).keys():
			out.append(str(sk))
		out.sort()
	return out


func get_character_state_folder(char_code: String, state_key: String, part: String = "A", pass_name: String = "static") -> String:
	var states_v: Variant = _character_index.get(char_code, null)
	if not (states_v is Dictionary):
		return ""
	var states_map: Dictionary = states_v as Dictionary
	var resolved_key: String = state_key
	if not states_map.has(resolved_key):
		var lookup_v: Variant = _character_state_lookup.get(char_code, null)
		if lookup_v is Dictionary:
			var low: String = state_key.to_lower()
			if (lookup_v as Dictionary).has(low):
				resolved_key = str((lookup_v as Dictionary)[low])
	if not states_map.has(resolved_key):
		return ""
	var part_map: Dictionary = states_map[resolved_key] as Dictionary
	var p_upper: String = part.to_upper()
	if part_map.has(p_upper):
		var pdict: Dictionary = part_map[p_upper] as Dictionary
		if pdict.has(pass_name):
			return str(pdict[pass_name])
	# Shared single-part states (e.g. DieLayerStatic, FaintLayerStatic, AttackLayerStatic) map to part A only.
	if (p_upper == "A" or p_upper.is_empty()) and part_map.has(""):
		var sdict: Dictionary = part_map[""] as Dictionary
		if sdict.has(pass_name):
			return str(sdict[pass_name])
	return ""


func _try_synthesize_character_states(obj_name: String) -> Dictionary:
	# Supports ALL character prefixes discovered in Assets/fx/Character (C00..C18, N01..N19, Z01, B01, etc.)
	if not obj_name.begins_with("Character/"):
		return {}
	var tail: String = obj_name.substr("Character/".length())
	var us_idx: int = tail.find("_")
	var ccode: String = tail.substr(0, us_idx) if us_idx > 0 else tail
	if ccode.length() < 2:
		return {}
	var variant_tag: String = "A"
	if us_idx > 0 and us_idx + 1 < tail.length():
		var vt: String = tail.substr(us_idx + 1, 1).to_upper()
		if vt == "A" or vt == "B" or vt == "C":
			variant_tag = vt
	var is_primary_part: bool = (variant_tag == "A")
	var layer_suffix: String = "%sLayerStatic" % variant_tag

	var probe_candidates: Array[String] = [
		"Character/%s-WalkDown_%s" % [ccode, layer_suffix],
		"Character/%s-WalkingDown_%s" % [ccode, layer_suffix],
		"Character/%s-Blink_%s" % [ccode, layer_suffix],
		"Character/%s-Portrait_%s" % [ccode, layer_suffix],
		"Character/%s-AttackB_Down_%s" % [ccode, layer_suffix],
		"Character/%s-BeforeAttackB_%s" % [ccode, layer_suffix],
	]
	if is_primary_part:
		probe_candidates.append("Character/%s-AttackLayerStatic" % ccode)
		probe_candidates.append("Character/%s-BeforeAttack_ALayerStatic" % ccode)
		probe_candidates.append("Character/%s-DieLayerStatic" % ccode)
	# Also include any indexed folders for this character matching this part.
	var indexed_states: Variant = _character_index.get(ccode, null)
	if indexed_states is Dictionary:
		for sk in (indexed_states as Dictionary).keys():
			var rel: String = get_character_state_folder(ccode, str(sk), variant_tag, "static")
			if not rel.is_empty() and not probe_candidates.has(rel):
				probe_candidates.append(rel)
	if _manifest_indexer != null and is_primary_part:
		var manifest_hits: Array[String] = _manifest_indexer.get_entries_matching_prefix("fx", "Character/%s-" % ccode)
		for mhit: String in manifest_hits:
			if mhit.ends_with("LayerStatic") and not probe_candidates.has(mhit):
				probe_candidates.append(mhit)

	var fallback_state: Dictionary = {}
	for cand in probe_candidates:
		fallback_state = _build_synth_state("Default", cand, false)
		if not fallback_state.is_empty():
			break
	if fallback_state.is_empty():
		return {}

	var resolve_state := func(st_name: String, cands: Array, single_only: bool) -> Dictionary:
		for cand_v: Variant in cands:
			var built: Dictionary = _build_synth_state(st_name, str(cand_v), single_only)
			if not built.is_empty():
				return built
		if is_primary_part:
			return {
				"state": st_name,
				"sprite": str(fallback_state.get("sprite", "")),
				"frames": (fallback_state.get("frames", []) as Array).duplicate(true),
			}
		return {
			"state": st_name,
			"sprite": "",
			"frames": [],
		}

	var dirs: Array[String] = ["Left", "Up", "Right", "Down"]
	var states: Array = []
	# 0: Blink, 1: Die, 2: Faint, 3: Hurrah
	var blink_cands: Array[String] = ["Character/%s-Blink_%s" % [ccode, layer_suffix]]
	if is_primary_part:
		blink_cands.append("Character/%s-BlinkLayerStatic" % ccode)
	blink_cands.append("Character/%s-Portrait_%s" % [ccode, layer_suffix])
	var die_cands: Array[String] = ["Character/%s-Die_%s" % [ccode, layer_suffix], "Character/%s-PortraitDie_%s" % [ccode, layer_suffix]]
	var faint_cands: Array[String] = ["Character/%s-Faint_%s" % [ccode, layer_suffix]]
	if is_primary_part:
		die_cands.insert(0, "Character/%s-DieLayerStatic" % ccode)
		faint_cands.insert(0, "Character/%s-FaintLayerStatic" % ccode)
		faint_cands.append("Character/%s-DieLayerStatic" % ccode)
	states.append(resolve_state.call("00 Blink", blink_cands, false))
	states.append(resolve_state.call("01 Die", die_cands, false))
	states.append(resolve_state.call("02 Faint", faint_cands, false))
	states.append(resolve_state.call("03 Hurrah", ["Character/%s-Hurrah_%s" % [ccode, layer_suffix]], false))
	# 4..7: Ride Left/Up/Right/Down
	for di in range(4):
		var dname: String = dirs[di]
		states.append(resolve_state.call("%02d Ride%s" % [4 + di, dname], [
			"Character/%s-Ride%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Walk%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Walking%s_%s" % [ccode, dname, layer_suffix],
		], false))
	# 8..11: Stop Ride Left/Up/Right/Down (frame 0 hold)
	for di in range(4):
		var dname: String = dirs[di]
		states.append(resolve_state.call("%02d StopRide%s" % [8 + di, dname], [
			"Character/%s-Ride%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Walk%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Walking%s_%s" % [ccode, dname, layer_suffix],
		], true))
	# 12..15: Stop Left/Up/Right/Down (frame 0 hold)
	for di in range(4):
		var dname: String = dirs[di]
		states.append(resolve_state.call("%02d Stop%s" % [12 + di, dname], [
			"Character/%s-Walk%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Walking%s_%s" % [ccode, dname, layer_suffix],
		], true))
	# 16..19: Throw / Attack Left/Up/Right/Down (includes B01 AttackB_* and N18 AttackLayerStatic)
	for di in range(4):
		var dname: String = dirs[di]
		var throw_cands: Array[String] = [
			"Character/%s-Throw_%s" % [ccode, layer_suffix],
			"Character/%s-Throw%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-AttackB_%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Attack_%s_%s" % [ccode, dname, layer_suffix],
		]
		if is_primary_part:
			throw_cands.append("Character/%s-AttackLayerStatic" % ccode)
		throw_cands.append("Character/%s-Walk%s_%s" % [ccode, dname, layer_suffix])
		throw_cands.append("Character/%s-Walking%s_%s" % [ccode, dname, layer_suffix])
		states.append(resolve_state.call("%02d Throw%s" % [16 + di, dname], throw_cands, false))
	# 20..23: Walk Left/Up/Right/Down
	for di in range(4):
		var dname: String = dirs[di]
		states.append(resolve_state.call("%02d Walk%s" % [20 + di, dname], [
			"Character/%s-Walk%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Walking%s_%s" % [ccode, dname, layer_suffix],
		], false))
	# 24: Start, 25: LockedIn, 26: Release (C: LockedIn uses single-body LockingLayerStatic, NEVER Blink)
	var lock_cands: Array[String] = []
	if is_primary_part:
		lock_cands.append("Character/%s-LockingLayerStatic" % ccode)
	lock_cands.append("Character/%s-Locking_%s" % [ccode, layer_suffix])
	var idx_lock: String = get_character_state_folder(ccode, "Locking", variant_tag, "static")
	if not idx_lock.is_empty() and not lock_cands.has(idx_lock):
		lock_cands.append(idx_lock)
	if is_primary_part:
		lock_cands.append("Character/%s-FaintLayerStatic" % ccode)
	lock_cands.append("Character/%s-Faint_%s" % [ccode, layer_suffix])
	var idx_faint: String = get_character_state_folder(ccode, "Faint", variant_tag, "static")
	if not idx_faint.is_empty() and not lock_cands.has(idx_faint):
		lock_cands.append(idx_faint)
	if is_primary_part:
		lock_cands.append("Character/%s-DieLayerStatic" % ccode)
	lock_cands.append("Character/%s-Die_%s" % [ccode, layer_suffix])
	var idx_die: String = get_character_state_folder(ccode, "Die", variant_tag, "static")
	if not idx_die.is_empty() and not lock_cands.has(idx_die):
		lock_cands.append(idx_die)
	states.append(resolve_state.call("24 Start", [
		"Character/%s-Start_%s" % [ccode, layer_suffix],
		"Character/%s-BeforeAttackB_%s" % [ccode, layer_suffix],
		"Character/%s-BeforeAttack_%s" % [ccode, layer_suffix],
	], false))
	var locked_state: Dictionary = {}
	for lc: String in lock_cands:
		locked_state = _build_synth_state("25 LockedIn", lc, false)
		if not locked_state.is_empty():
			break
	if locked_state.is_empty():
		locked_state = {"state": "25 LockedIn", "sprite": "", "frames": []}
	states.append(locked_state)
	states.append(resolve_state.call("26 Release", [
		"Character/%s-SlideJump_%s" % [ccode, layer_suffix],
		"Character/%s-Jump_Down_%s" % [ccode, layer_suffix],
	], false))
	# 27..30: Slide, 31..34: Jump, 35..38: Drill, 39..42: SlideRide
	for di in range(4):
		var dname: String = dirs[di]
		states.append(resolve_state.call("%02d Slide%s" % [27 + di, dname], [
			"Character/%s-SlideJump_%s" % [ccode, layer_suffix],
			"Character/%s-Jump_%s_%s" % [ccode, dname, layer_suffix],
		], false))
	for di in range(4):
		var dname: String = dirs[di]
		states.append(resolve_state.call("%02d Jump%s" % [31 + di, dname], [
			"Character/%s-Jump_%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-SlideJump_%s" % [ccode, layer_suffix],
		], false))
	for di in range(4):
		var drill_cands: Array[String] = ["Character/%s-Dril_%s" % [ccode, layer_suffix]]
		if is_primary_part:
			drill_cands.append("Character/%s-AttackLayerStatic" % ccode)
		states.append(resolve_state.call("%02d Drill%s" % [35 + di, dirs[di]], drill_cands, false))
	for di in range(4):
		states.append(resolve_state.call("%02d SlideRide%s" % [39 + di, dirs[di]], [
			"Character/%s-SlideRide_%s" % [ccode, layer_suffix],
		], false))

	# 43: GhostAppear, 44..47: GhostWalk Left/Up/Right/Down, 48..51: GhostStop, 57: GhostDisappear
	var ghost_appear_cands: Array[String] = [
		"Character/%s-GhostIn_%s" % [ccode, layer_suffix],
		"Character/%s-Ghost_%s" % [ccode, layer_suffix],
	]
	if is_primary_part:
		ghost_appear_cands.insert(0, "Character/%s-GhostInLayerStatic" % ccode)
		ghost_appear_cands.append("Character/%s-GhostLayerStatic" % ccode)
	states.append(resolve_state.call("43 GhostAppear", ghost_appear_cands, false))
	for di in range(4):
		var dname: String = dirs[di]
		var gw_cands: Array[String] = [
			"Character/%s-GhostWalk%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Ghost%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Ghost_%s" % [ccode, layer_suffix],
		]
		if is_primary_part:
			gw_cands.insert(0, "Character/%s-GhostLayerStatic" % ccode)
			gw_cands.insert(0, "Character/%s-GhostWalk%sLayerStatic" % [ccode, dname])
			gw_cands.insert(0, "Character/%s-Ghost%sLayerStatic" % [ccode, dname])
		states.append(resolve_state.call("%02d GhostWalk%s" % [44 + di, dname], gw_cands, false))
	for di in range(4):
		var dname: String = dirs[di]
		var gs_cands: Array[String] = [
			"Character/%s-GhostStop%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Ghost%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Ghost_%s" % [ccode, layer_suffix],
		]
		if is_primary_part:
			gs_cands.insert(0, "Character/%s-GhostLayerStatic" % ccode)
			gs_cands.insert(0, "Character/%s-Ghost%sLayerStatic" % [ccode, dname])
		states.append(resolve_state.call("%02d GhostStop%s" % [48 + di, dname], gs_cands, true))
	for pad_s in range(52, 57):
		states.append({"state": "%02d Reserved" % pad_s, "sprite": "", "frames": []})
	states.append(resolve_state.call("57 GhostDisappear", ghost_appear_cands, false))

	return {
		"table": "character_synth",
		"id": -1,
		"name": obj_name,
		"states": states,
	}


func get_by_name(obj_name: String) -> Dictionary:
	if _by_name.has(obj_name):
		return _by_name[obj_name]
	var clean_name: String = _strip_archive_prefix(obj_name)
	var char_synth: Dictionary = _try_synthesize_character_states(clean_name)
	if not char_synth.is_empty():
		_by_name[obj_name] = char_synth
		return char_synth
	var alias_rel: String = str(DIRECT_SPRITE_ALIASES.get(clean_name, DIRECT_SPRITE_ALIASES.get(obj_name, "")))
	var spr_rel: String = alias_rel if not alias_rel.is_empty() else str(_item_code_to_sprite.get(obj_name, _item_code_to_sprite.get(clean_name, obj_name)))
	if not spr_rel.is_empty():
		if _by_name.has(spr_rel):
			return _by_name[spr_rel]
		var spr_meta: Dictionary = _get_sprite_meta(spr_rel)
		if spr_meta.is_empty() and _manifest_indexer != null:
			for arch_cand: String in TABLE_GROUPS:
				var pref_hit: String = resolve_manifest_prefix_sprite(_strip_archive_prefix(spr_rel), arch_cand)
				if not pref_hit.is_empty():
					spr_rel = pref_hit
					spr_meta = _get_sprite_meta(spr_rel)
					if not spr_meta.is_empty():
						break
		if not spr_meta.is_empty():
			var raw_frames: Variant = spr_meta.get("frames", [])
			var norm_frames: Array = []
			if raw_frames is Array:
				var fcount: int = (raw_frames as Array).size()
				var delays: Array[int] = get_sprite_frame_delays_ticks(spr_rel, fcount)
				var is_bubble_lock: bool = (clean_name == "Bomb/Bubble" or clean_name == "Bubble/Bubble")
				for fi in range(fcount):
					var d_ticks: int = delays[fi] if fi < delays.size() else 3
					if is_bubble_lock and fi == fcount - 1:
						d_ticks = -1
					norm_frames.append({"index": fi, "delay": d_ticks})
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


func get_character_layer_visuals(template_name: String, state_idx: int, anim_index: int, custom_state_name: String = "", anim_tick: int = 0) -> Dictionary:
	var clean: String = _strip_archive_prefix(template_name)
	if not clean.begins_with("Character/"):
		return {}
	var tail: String = clean.substr("Character/".length())
	var us_idx: int = tail.find("_")
	var ccode: String = tail.substr(0, us_idx) if us_idx > 0 else tail
	var part: String = "A"
	if us_idx > 0 and us_idx + 1 < tail.length():
		var vt: String = tail.substr(us_idx + 1, 1).to_upper()
		if vt == "A" or vt == "B" or vt == "C":
			part = vt

	# 1. Custom/extended state name directly resolved against full Assets/fx/Character index (e.g. B01 AttackB_Down, BeforeAttackB, Portrait, Ghost, Hedgehog).
	if not custom_state_name.is_empty():
		var st_rel: String = get_character_state_folder(ccode, custom_state_name, part, "static")
		if not st_rel.is_empty() and not has_sprite(st_rel) and has_sprite(st_rel + "LayerStatic"):
			st_rel = st_rel + "LayerStatic"
		if st_rel.is_empty() or not has_sprite(st_rel):
			st_rel = ""
			var direct_cands: Array[String] = [
				"Character/%s-%s_%sLayerStatic" % [ccode, custom_state_name, part],
			]
			if part == "A":
				direct_cands.append("Character/%s-%sLayerStatic" % [ccode, custom_state_name])
			for dc: String in direct_cands:
				if has_sprite(dc):
					st_rel = dc
					break
		var adj_rel: String = get_character_state_folder(ccode, custom_state_name, part, "adjust")
		if not adj_rel.is_empty() and not has_sprite(adj_rel) and has_sprite(adj_rel + "LayerAdjust"):
			adj_rel = adj_rel + "LayerAdjust"
		if adj_rel.is_empty() or not has_sprite(adj_rel):
			var derived_adj: String = derive_adjust_sprite_rel(st_rel) if not st_rel.is_empty() else ""
			if not derived_adj.is_empty() and has_sprite(derived_adj):
				adj_rel = derived_adj
			else:
				adj_rel = ""
				var direct_adj_cands: Array[String] = [
					"Character/%s-%s_%sLayerAdjust" % [ccode, custom_state_name, part],
				]
				if part == "A":
					direct_adj_cands.append("Character/%s-%sLayerAdjust" % [ccode, custom_state_name])
				for da: String in direct_adj_cands:
					if has_sprite(da):
						adj_rel = da
						break
		var fcount: int = get_sprite_frame_count(st_rel) if not st_rel.is_empty() else get_sprite_frame_count(adj_rel)
		if fcount <= 0:
			return {}
		var fi: int = posmod(anim_index if anim_index >= 0 else int(anim_tick / 3), fcount)
		var vis_s: Dictionary = _load_sprite_frame(st_rel, fi) if not st_rel.is_empty() else {}
		var vis_a: Dictionary = {}
		var custom_static_blank: bool = not st_rel.is_empty() and has_sprite(st_rel) and vis_s.get("texture", null) == null
		if not adj_rel.is_empty() and not custom_static_blank:
			var acount: int = get_sprite_frame_count(adj_rel)
			if fi >= 0 and fi < acount:
				vis_a = _load_sprite_frame(adj_rel, fi)
		return {
			"static": vis_s,
			"adjust": vis_a,
			"sprite_static": st_rel,
			"sprite_adjust": adj_rel,
			"state_name": custom_state_name,
		}

	# 2. Standard 43-state C ObjectTable / synthesized table path (with paired LayerStatic + LayerAdjust).
	var entry: Dictionary = get_by_name(clean)
	if entry.is_empty():
		return {}
	var states: Array = entry.get("states", [])
	if state_idx < 0 or state_idx >= states.size():
		return {}
	var st: Dictionary = states[state_idx]
	var frames: Array = st.get("frames", [])
	if frames.is_empty():
		return {}
	var clamped_anim: int = posmod(maxi(anim_index, 0), frames.size())
	var sprite_rel: String = str(st.get("sprite", ""))
	if sprite_rel.is_empty():
		return {}
	var static_rel: String = sprite_rel
	if not has_sprite(static_rel) and has_sprite(sprite_rel + "LayerStatic"):
		static_rel = sprite_rel + "LayerStatic"
	var sprite_frame_idx: int = int(frames[clamped_anim].get("index", 0))
	var vis_static: Dictionary = _load_sprite_frame(static_rel, sprite_frame_idx)
	var vis_adjust: Dictionary = {}
	var adjust_rel: String = derive_adjust_sprite_rel(static_rel)
	if (adjust_rel.is_empty() or not has_sprite(adjust_rel)) and has_sprite(sprite_rel + "LayerAdjust"):
		adjust_rel = sprite_rel + "LayerAdjust"
	var static_blank_frame: bool = has_sprite(static_rel) and vis_static.get("texture", null) == null
	if not adjust_rel.is_empty() and not static_blank_frame:
		var adj_count: int = get_sprite_frame_count(adjust_rel)
		if sprite_frame_idx >= 0 and sprite_frame_idx < adj_count:
			vis_adjust = _load_sprite_frame(adjust_rel, sprite_frame_idx)
	return {
		"static": vis_static,
		"adjust": vis_adjust,
		"sprite_static": static_rel,
		"sprite_adjust": adjust_rel,
		"state_name": str(st.get("state", "")),
	}


# @c_ref: 0x005C9741 (dword_C37AF8 / dword_C37C60) — sheet (0=_0, 2=_1, -1=none) and base frame index per character state (0..89).
const AVATAR_DECO_SHEET_MAP: Array[int] = [
	2, -1, -1, 2,
	0, 0, 0, 0,
	0, 0, 0, 0,
	0, 0, 0, 0,
	2, 2, 2, 2,
	0, 0, 0, 0,
	2, -1, 2,
	0, 0, 0, 0,
	0, 0, 0, 0,
	2, 2, 2, 2,
	0, 0, 0, 0,
	-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
	0, 0, 0, 0,
	-1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
]
const AVATAR_DECO_FRAME_MAP: Array[int] = [
	0, -1, -1, 3,
	40, 36, 32, 28,
	40, 36, 32, 28,
	15, 10, 5, 0,
	25, 25, 25, 25,
	15, 10, 5, 0,
	15, -1, 3,
	20, 20, 20, 20,
	20, 20, 20, 20,
	7, 7, 7, 7,
	24, 24, 24, 24,
	-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
	15, 10, 5, 0,
	-1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
]


func has_avatar_deco_object_state(tpl: String, state_idx: int) -> bool:
	if tpl.is_empty() or state_idx < 0:
		return false
	var clean: String = _strip_archive_prefix(tpl)
	if not _by_name.has(clean):
		return false
	var entry: Dictionary = _by_name[clean] as Dictionary
	var states: Array = entry.get("states", []) as Array
	# CharTEObjectTable 2-state AvatarDeco entries (_0 / _1) map via AVATAR_DECO_SHEET_MAP (sub_5C9741).
	if states.size() <= 2:
		if state_idx >= AVATAR_DECO_SHEET_MAP.size() or AVATAR_DECO_SHEET_MAP[state_idx] < 0:
			return false
		var sh_idx: int = 0 if AVATAR_DECO_SHEET_MAP[state_idx] == 0 else 1
		if sh_idx >= states.size():
			return false
		var srel_2: String = str((states[sh_idx] as Dictionary).get("sprite", ""))
		return not srel_2.is_empty() and (has_sprite(srel_2) or has_sprite(srel_2 + "LayerStatic") or has_sprite(srel_2 + "LayerAdjust"))
	if state_idx >= states.size():
		return false
	var st: Dictionary = states[state_idx] as Dictionary
	var srel: String = str(st.get("sprite", ""))
	var frames: Array = st.get("frames", []) as Array
	if srel.is_empty() or frames.is_empty():
		return false
	return has_sprite(srel) or has_sprite(srel + "LayerStatic") or has_sprite(srel + "LayerAdjust")


func get_avatar_deco_layer_visuals(tpl: String, facing: String = "Down", anim_tick: int = 0, state_idx: int = -1, anim_index: int = -1, base_char_tpl: String = "") -> Dictionary:
	if tpl.is_empty():
		return {}
	var clean: String = _strip_archive_prefix(tpl)
	# 1. Try ObjectTable entry (e.g. CharTEObjectTable AvatarDeco/A06_21_0003) with exact state_idx/anim_index.
	if state_idx >= 0 and _by_name.has(clean):
		var entry: Dictionary = _by_name[clean]
		var states: Array = entry.get("states", [])
		if states.size() <= 2:
			if state_idx >= AVATAR_DECO_SHEET_MAP.size() or AVATAR_DECO_SHEET_MAP[state_idx] < 0:
				return {}
			var sh_i: int = 0 if AVATAR_DECO_SHEET_MAP[state_idx] == 0 else 1
			var base_fi: int = AVATAR_DECO_FRAME_MAP[state_idx]
			if sh_i >= states.size() or base_fi < 0:
				return {}
			var srel_2: String = str((states[sh_i] as Dictionary).get("sprite", ""))
			if not srel_2.is_empty():
				var static_2: String = srel_2
				if not has_sprite(static_2) and has_sprite(srel_2 + "LayerStatic"):
					static_2 = srel_2 + "LayerStatic"
				var arel_2: String = derive_adjust_sprite_rel(static_2)
				if (arel_2.is_empty() or not has_sprite(arel_2)) and has_sprite(srel_2 + "LayerAdjust"):
					arel_2 = srel_2 + "LayerAdjust"
				var char_fi: int = maxi(anim_index, 0)
				if not base_char_tpl.is_empty() and _by_name.has(base_char_tpl):
					var bstates: Array = (_by_name[base_char_tpl] as Dictionary).get("states", []) as Array
					if state_idx < bstates.size() and bstates[state_idx] is Dictionary:
						var bframes: Array = (bstates[state_idx] as Dictionary).get("frames", []) as Array
						if not bframes.is_empty():
							var bai: int = posmod(maxi(anim_index, 0), bframes.size())
							var bf_v: Variant = bframes[bai]
							if bf_v is Dictionary:
								char_fi = int((bf_v as Dictionary).get("index", bai))
							elif bf_v is Array and not (bf_v as Array).is_empty():
								char_fi = int((bf_v as Array)[0])
				var fi_2: int = base_fi + char_fi
				var scnt_2: int = get_sprite_frame_count(static_2)
				var vs_2: Dictionary = _load_sprite_frame(static_2, clampi(fi_2, 0, maxi(scnt_2 - 1, 0))) if scnt_2 > 0 else {}
				var va_2: Dictionary = {}
				if not arel_2.is_empty():
					var acnt_2: int = get_sprite_frame_count(arel_2)
					if acnt_2 > 0:
						va_2 = _load_sprite_frame(arel_2, clampi(fi_2, 0, acnt_2 - 1))
				return {
					"static": vs_2,
					"adjust": va_2,
					"sprite_static": static_2,
					"sprite_adjust": arel_2,
					"matched_object_state": true,
				}
		elif state_idx < states.size():
			var st: Dictionary = states[state_idx]
			var frames: Array = st.get("frames", [])
			var srel: String = str(st.get("sprite", ""))
			if not srel.is_empty() and not frames.is_empty():
				var static_srel: String = srel
				if not has_sprite(static_srel) and has_sprite(srel + "LayerStatic"):
					static_srel = srel + "LayerStatic"
				var ai: int = posmod(maxi(anim_index, 0), frames.size())
				var fi: int = int(frames[ai].get("index", 0))
				var vs: Dictionary = _load_sprite_frame(static_srel, fi)
				var arel: String = derive_adjust_sprite_rel(static_srel)
				if (arel.is_empty() or not has_sprite(arel)) and has_sprite(srel + "LayerAdjust"):
					arel = srel + "LayerAdjust"
				var va: Dictionary = {}
				if not arel.is_empty():
					var ac: int = get_sprite_frame_count(arel)
					if ac > 0:
						va = _load_sprite_frame(arel, mini(fi, ac - 1))
				if not vs.is_empty() or not va.is_empty():
					return {
						"static": vs,
						"adjust": va,
						"sprite_static": static_srel,
						"sprite_adjust": arel,
						"matched_object_state": true,
					}

	# 2. Direct AvatarDeco folder probing (exact _0LayerStatic/_0LayerAdjust and directional variants).
	var static_cands: Array[String] = [
		clean,
		"%s_%sLayerStatic" % [clean, facing],
		"%s_0LayerStatic" % clean,
		"%sLayerStatic" % clean,
	]
	var adjust_cands: Array[String] = [
		"%s_%sLayerAdjust" % [clean, facing],
		"%s_0LayerAdjust" % clean,
		"%sLayerAdjust" % clean,
	]
	if _manifest_indexer != null:
		var hits: Array[String] = _manifest_indexer.get_entries_matching_prefix("charte", clean)
		for h: String in hits:
			if h.ends_with("LayerAdjust"):
				if not adjust_cands.has(h):
					adjust_cands.append(h)
			else:
				if not static_cands.has(h):
					static_cands.append(h)
	var static_rel: String = ""
	for sc: String in static_cands:
		if has_sprite(sc):
			static_rel = sc
			break
	var adjust_rel: String = ""
	if not static_rel.is_empty():
		var derived: String = derive_adjust_sprite_rel(static_rel)
		if not derived.is_empty() and has_sprite(derived):
			adjust_rel = derived
	if adjust_rel.is_empty():
		for ac: String in adjust_cands:
			if has_sprite(ac):
				adjust_rel = ac
				break
	if static_rel.is_empty() and adjust_rel.is_empty():
		return {}
	var fcount: int = get_sprite_frame_count(static_rel) if not static_rel.is_empty() else get_sprite_frame_count(adjust_rel)
	var fi: int = posmod(int(anim_tick / 4), maxi(fcount, 1))
	var vis_s: Dictionary = _load_sprite_frame(static_rel, fi) if not static_rel.is_empty() else {}
	var vis_a: Dictionary = {}
	if not adjust_rel.is_empty():
		var acnt: int = get_sprite_frame_count(adjust_rel)
		if acnt > 0:
			vis_a = _load_sprite_frame(adjust_rel, mini(fi, acnt - 1))
	return {
		"static": vis_s,
		"adjust": vis_a,
		"sprite_static": static_rel,
		"sprite_adjust": adjust_rel,
		"matched_object_state": false,
	}


func get_char_deco_layer_visuals(tpl: String, facing: String = "Down", anim_tick: int = 0) -> Dictionary:
	if tpl.is_empty():
		return {}
	var clean: String = _strip_archive_prefix(tpl)
	var is_adj_input: bool = clean.begins_with("CharDecoAdj/")
	var raw_file: String = clean.substr("CharDecoAdj/".length()) if is_adj_input else (clean.substr("CharDeco/".length()) if clean.begins_with("CharDeco/") else clean.get_file())
	for suf: String in ["LayerStatic", "LayerAdjust"]:
		if raw_file.ends_with(suf):
			raw_file = raw_file.substr(0, raw_file.length() - suf.length())
			break
	var base_name: String = raw_file.replace("CharDecoAdj_", "CharDeco_")
	var base_stem: String = base_name
	for dsuf: String in ["Left", "Right", "Down", "Up"]:
		if base_stem.ends_with(dsuf):
			base_stem = base_stem.substr(0, base_stem.length() - dsuf.length())
			break
	var adj_prefix: String = base_name.replace("CharDeco_", "CharDecoAdj_")
	var adj_stem: String = base_stem.replace("CharDeco_", "CharDecoAdj_")

	var static_rel: String = ""
	var adjust_rel: String = ""

	# 1. Check CharTEObjectTable entry (197 states under CharDeco/* point sprite directly to CharDecoAdj/*).
	var obj_key: String = "CharDeco/" + base_stem
	if _by_name.has(obj_key):
		var entry: Dictionary = _by_name[obj_key] as Dictionary
		var states: Array = entry.get("states", []) as Array
		var matched_st: Dictionary = {}
		var face_low: String = facing.to_lower()
		for st_v: Variant in states:
			if not (st_v is Dictionary):
				continue
			var st_d: Dictionary = st_v as Dictionary
			var st_nm: String = str(st_d.get("state", "")).to_lower()
			if not face_low.is_empty() and face_low in st_nm:
				matched_st = st_d
				break
		if matched_st.is_empty() and not states.is_empty() and states[0] is Dictionary:
			matched_st = states[0] as Dictionary
		if not matched_st.is_empty():
			var srel: String = str(matched_st.get("sprite", ""))
			if not srel.is_empty():
				if has_sprite(srel):
					static_rel = srel
				elif has_sprite(srel + "LayerStatic"):
					static_rel = srel + "LayerStatic"
				var d_adj: String = derive_adjust_sprite_rel(static_rel)
				if not d_adj.is_empty() and has_sprite(d_adj):
					adjust_rel = d_adj
				elif has_sprite(srel + "LayerAdjust"):
					adjust_rel = srel + "LayerAdjust"

	# 2. Direct CharDeco/ (663 flat) & CharDecoAdj/*LayerStatic (213 pairs) folder probing.
	if static_rel.is_empty():
		for sc: String in [
			clean,
			"%sLayerStatic" % clean if is_adj_input else "",
			"CharDecoAdj/%s%sLayerStatic" % [adj_stem, facing],
			"CharDecoAdj/%sDownLayerStatic" % adj_stem,
			"CharDecoAdj/%sLayerStatic" % adj_prefix,
			"CharDecoAdj/%sLayerStatic" % adj_stem,
			"CharDeco/%s%s" % [base_stem, facing],
			"CharDeco/%s_%s" % [base_stem, facing],
			"CharDeco/%s" % base_name,
			"CharDeco/%s" % base_stem,
		]:
			if not sc.is_empty() and has_sprite(sc):
				static_rel = sc
				break
	if adjust_rel.is_empty():
		for ac: String in [
			derive_adjust_sprite_rel(static_rel),
			"CharDecoAdj/%s%sLayerAdjust" % [adj_stem, facing],
			"CharDecoAdj/%sDownLayerAdjust" % adj_stem,
			"CharDecoAdj/%sLayerAdjust" % adj_prefix,
			"CharDecoAdj/%sLayerAdjust" % adj_stem,
		]:
			if not ac.is_empty() and has_sprite(ac):
				adjust_rel = ac
				break
	if static_rel.is_empty() and adjust_rel.is_empty():
		return {}
	var fcount: int = get_sprite_frame_count(static_rel) if not static_rel.is_empty() else get_sprite_frame_count(adjust_rel)
	var fi: int = posmod(int(anim_tick / 4), maxi(fcount, 1))
	var vis_s: Dictionary = _load_sprite_frame(static_rel, fi) if not static_rel.is_empty() else {}
	var vis_a: Dictionary = {}
	if not adjust_rel.is_empty():
		var acnt: int = get_sprite_frame_count(adjust_rel)
		if acnt > 0:
			vis_a = _load_sprite_frame(adjust_rel, mini(fi, acnt - 1))
	return {
		"static": vis_s,
		"adjust": vis_a,
		"sprite_static": static_rel,
		"sprite_adjust": adjust_rel,
	}


func get_sprite_frame_direct(sprite_rel: String, frame_idx: int = 0) -> Dictionary:
	if sprite_rel.is_empty():
		return {}
	return _load_sprite_frame(sprite_rel, frame_idx)


# @c_ref: sub_8D650F / sub_8D661F (CDataI16Item, ca_part2.c:119042-119213)
# Generates a 1px 4-cardinal-neighbor outline around opaque pixels. Keeps exact (w, h) when
# a 1px transparent border already exists; pads by +1px per side only when opaque pixels touch an edge.
static func build_outlined_item_image(src_img: Image, outline_color: Color) -> Dictionary:
	if src_img == null or src_img.is_empty():
		return {}
	var img: Image = src_img.duplicate() as Image
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	var w: int = img.get_width()
	var h: int = img.get_height()
	if w <= 0 or h <= 0:
		return {}
	var touches_edge: bool = false
	for x in range(w):
		if img.get_pixel(x, 0).a > 0.0 or img.get_pixel(x, h - 1).a > 0.0:
			touches_edge = true
			break
	if not touches_edge:
		for y in range(h):
			if img.get_pixel(0, y).a > 0.0 or img.get_pixel(w - 1, y).a > 0.0:
				touches_edge = true
				break
	var pad: int = 1 if touches_edge else 0
	var ow: int = w + pad * 2
	var oh: int = h + pad * 2
	var out_img: Image = Image.create(ow, oh, false, Image.FORMAT_RGBA8)
	out_img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var opaque := PackedByteArray()
	opaque.resize(ow * oh)
	for y in range(h):
		for x in range(w):
			var px: Color = img.get_pixel(x, y)
			if px.a > 0.0:
				var ox: int = x + pad
				var oy: int = y + pad
				opaque[oy * ow + ox] = 1
				out_img.set_pixel(ox, oy, px)
	for y in range(oh):
		for x in range(ow):
			var idx: int = y * ow + x
			if opaque[idx] != 0:
				continue
			if (
				(x > 0 and opaque[idx - 1] != 0)
				or (y > 0 and opaque[idx - ow] != 0)
				or (x < ow - 1 and opaque[idx + 1] != 0)
				or (y < oh - 1 and opaque[idx + ow] != 0)
			):
				out_img.set_pixel(x, y, outline_color)
	return {"image": out_img, "pad": pad}


# @c_ref: sub_8D98E8 (ca_part2.c:122378) — caches "%s(Outlined)" 3-frame White/Yellow/Orange icon variants.
func get_outlined_sprite_frame(sprite_rel: String, base_frame_idx: int = 0, outline_idx: int = 0) -> Dictionary:
	if sprite_rel.is_empty():
		return {}
	var oi: int = clampi(outline_idx, 0, GOItem.OUTLINE_FRAME_COUNT - 1)
	var cache_key: String = "%s(Outlined)#%d#%d" % [sprite_rel, base_frame_idx, oi]
	if _texture_cache.has(cache_key):
		return _texture_cache[cache_key]
	var base_vis: Dictionary = _load_sprite_frame(sprite_rel, base_frame_idx)
	if base_vis.is_empty():
		return {}
	var base_tex: Texture2D = base_vis.get("texture", null) as Texture2D
	if base_tex == null:
		return base_vis
	var src_img: Image = base_tex.get_image()
	var built: Dictionary = build_outlined_item_image(src_img, GOItem.OUTLINE_COLORS[oi])
	if built.is_empty():
		return base_vis
	var out_img: Image = built["image"] as Image
	var pad: int = int(built["pad"])
	var base_off: Vector2 = base_vis.get("offset", Vector2.ZERO) as Vector2
	var result: Dictionary = {
		"texture": ImageTexture.create_from_image(out_img),
		"offset": base_off - Vector2(float(pad), float(pad)),
		"flag": int(base_vis.get("flag", -1)),
		"extra": base_vis.get("extra", []),
	}
	_texture_cache[cache_key] = result
	return result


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
	var raw_file: Variant = fmeta.get("file", null)
	var img_rel: String = str(raw_file) if raw_file != null else ""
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
	var flag_val: int = int(fmeta.get("flag", -1))
	var extra_v: Variant = fmeta.get("extra", [])
	var extra_arr: Array = extra_v as Array if extra_v is Array else []
	var result: Dictionary = {
		"texture": tex,
		"offset": Vector2(ox, oy),
		"flag": flag_val,
		"extra": extra_arr,
	}
	_texture_cache[cache_key] = result
	return result


static func _strip_archive_prefix(rel_path: String) -> String:
	var clean_rel: String = rel_path.replace("\\", "/").strip_edges()
	while clean_rel.begins_with("/"):
		clean_rel = clean_rel.substr(1)
	for grp: String in TABLE_GROUPS:
		var pfx: String = grp + "/"
		if clean_rel.to_lower().begins_with(pfx):
			return clean_rel.substr(pfx.length())
	return clean_rel


func _get_sprite_meta(sprite_rel: String) -> Dictionary:
	if _sprite_cache.has(sprite_rel):
		return _sprite_cache[sprite_rel]
	var clean_raw: String = sprite_rel.replace("\\", "/").strip_edges()
	while clean_raw.begins_with("/"):
		clean_raw = clean_raw.substr(1)
	var explicit_group: String = ""
	for grp: String in TABLE_GROUPS:
		var pfx: String = grp + "/"
		if clean_raw.to_lower().begins_with(pfx):
			explicit_group = grp
			clean_raw = clean_raw.substr(pfx.length())
			break
	if not explicit_group.is_empty():
		var ex_root: String = ASSETS_ROOT + "/" + explicit_group
		var ex_path: String = _resolve_case_insensitive_path(ex_root, clean_raw)
		if not ex_path.is_empty():
			var loaded_ex: Dictionary = _try_load_sprite_dir(ex_path)
			if not loaded_ex.is_empty():
				_sprite_cache[sprite_rel] = loaded_ex
				return loaded_ex
			var standalone_ex: Dictionary = _try_load_standalone_image(ex_path)
			if not standalone_ex.is_empty():
				_sprite_cache[sprite_rel] = standalone_ex
				return standalone_ex
	for group in TABLE_GROUPS:
		var group_root: String = ASSETS_ROOT + "/" + group
		# Always resolve exact disk casing first to avoid Windows Godot Case Mismatch warnings
		var exact_path: String = _resolve_case_insensitive_path(group_root, clean_raw)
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

