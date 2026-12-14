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


func bind_manifest_indexer(indexer: ManifestAssetIndexer) -> void:
	_manifest_indexer = indexer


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
	"Bubble/Bubble": "Bomb/Bubble00",
	"BombExplosion/BombExplosion001": "Bomb/BombExplosion001",
	"BombExplosion/BombExplosion002": "Bomb/BombExplosion002",
	"BombExplosion/BombExplosion003": "Bomb/BombExplosion003",
	"BombExplosion/BombExplosion004": "Bomb/BombExplosion004",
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


func _try_synthesize_character_states(obj_name: String) -> Dictionary:
	# Matches Character/C00_A..C18_A, Character/N01_A..N19_A, Character/Z01_A, Character/B01_A
	if not obj_name.begins_with("Character/"):
		return {}
	var tail: String = obj_name.substr("Character/".length())
	var us_idx: int = tail.find("_")
	var ccode: String = tail.substr(0, us_idx) if us_idx > 0 else tail
	if ccode.length() < 2:
		return {}
	var prefix_char: String = ccode.substr(0, 1)
	if prefix_char != "C" and prefix_char != "N" and prefix_char != "B" and prefix_char != "Z":
		return {}
	var layer_suffix: String = "ALayerStatic"
	if us_idx > 0 and us_idx + 1 < tail.length():
		var variant_tag: String = tail.substr(us_idx + 1, 1).to_upper()
		if variant_tag == "B" or variant_tag == "C":
			layer_suffix = "%sLayerStatic" % variant_tag

	var probe_candidates: Array[String] = [
		"Character/%s-WalkDown_%s" % [ccode, layer_suffix],
		"Character/%s-WalkDown_ALayerStatic" % ccode,
		"Character/%s-WalkingDown_%s" % [ccode, layer_suffix],
		"Character/%s-WalkingDown_ALayerStatic" % ccode,
		"Character/%s-Blink_ALayerStatic" % ccode,
		"Character/%s-Portrait_ALayerStatic" % ccode,
		"Character/%s-AttackB_Down_%s" % [ccode, layer_suffix],
		"Character/%s-AttackB_Down_ALayerStatic" % ccode,
		"Character/%s-AttackLayerStatic" % ccode,
		"Character/%s-BeforeAttackB_ALayerStatic" % ccode,
		"Character/%s-BeforeAttack_ALayerStatic" % ccode,
	]
	if _manifest_indexer != null:
		var manifest_hits: Array[String] = _manifest_indexer.get_entries_matching_prefix("fx", "Character/%s-" % ccode)
		for mhit: String in manifest_hits:
			if not probe_candidates.has(mhit):
				probe_candidates.append(mhit)
	var fallback_state: Dictionary = {}
	for cand in probe_candidates:
		fallback_state = _build_synth_state("Default", cand, false)
		if not fallback_state.is_empty():
			break
	if fallback_state.is_empty():
		return {}

	var resolve_state := func(st_name: String, cands: Array[String], single_only: bool) -> Dictionary:
		for cand in cands:
			var built: Dictionary = _build_synth_state(st_name, cand, single_only)
			if not built.is_empty():
				return built
		return {
			"state": st_name,
			"sprite": str(fallback_state.get("sprite", "")),
			"frames": (fallback_state.get("frames", []) as Array).duplicate(true),
		}

	var dirs: Array[String] = ["Left", "Up", "Right", "Down"]
	var states: Array = []
	# 0: Blink, 1: Die, 2: Faint, 3: Hurrah
	states.append(resolve_state.call("00 Blink", ["Character/%s-Blink_%s" % [ccode, layer_suffix], "Character/%s-Blink_ALayerStatic" % ccode, "Character/%s-Portrait_ALayerStatic" % ccode], false))
	states.append(resolve_state.call("01 Die", ["Character/%s-DieLayerStatic" % ccode, "Character/%s-PortraitDie_ALayerStatic" % ccode], false))
	states.append(resolve_state.call("02 Faint", ["Character/%s-FaintLayerStatic" % ccode, "Character/%s-DieLayerStatic" % ccode], false))
	states.append(resolve_state.call("03 Hurrah", ["Character/%s-Hurrah_%s" % [ccode, layer_suffix], "Character/%s-Hurrah_ALayerStatic" % ccode], false))
	# 4..7: Ride Left/Up/Right/Down
	for di in range(4):
		var dname: String = dirs[di]
		states.append(resolve_state.call("%02d Ride%s" % [4 + di, dname], [
			"Character/%s-Ride%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Ride%s_ALayerStatic" % [ccode, dname],
			"Character/%s-Walk%s_ALayerStatic" % [ccode, dname],
			"Character/%s-Walking%s_ALayerStatic" % [ccode, dname],
		], false))
	# 8..11: Stop Ride Left/Up/Right/Down (frame 0 hold)
	for di in range(4):
		var dname: String = dirs[di]
		states.append(resolve_state.call("%02d StopRide%s" % [8 + di, dname], [
			"Character/%s-Ride%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Ride%s_ALayerStatic" % [ccode, dname],
			"Character/%s-Walk%s_ALayerStatic" % [ccode, dname],
			"Character/%s-Walking%s_ALayerStatic" % [ccode, dname],
		], true))
	# 12..15: Stop Left/Up/Right/Down (frame 0 hold)
	for di in range(4):
		var dname: String = dirs[di]
		states.append(resolve_state.call("%02d Stop%s" % [12 + di, dname], [
			"Character/%s-Walk%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Walk%s_ALayerStatic" % [ccode, dname],
			"Character/%s-Walking%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Walking%s_ALayerStatic" % [ccode, dname],
		], true))
	# 16..19: Throw / Attack Left/Up/Right/Down (includes B01 AttackB_* and N18 AttackLayerStatic)
	for di in range(4):
		var dname: String = dirs[di]
		states.append(resolve_state.call("%02d Throw%s" % [16 + di, dname], [
			"Character/%s-Throw_%s" % [ccode, layer_suffix],
			"Character/%s-Throw_ALayerStatic" % ccode,
			"Character/%s-AttackB_%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-AttackB_%s_ALayerStatic" % [ccode, dname],
			"Character/%s-AttackLayerStatic" % ccode,
			"Character/%s-Walk%s_ALayerStatic" % [ccode, dname],
			"Character/%s-Walking%s_ALayerStatic" % [ccode, dname],
		], false))
	# 20..23: Walk Left/Up/Right/Down
	for di in range(4):
		var dname: String = dirs[di]
		states.append(resolve_state.call("%02d Walk%s" % [20 + di, dname], [
			"Character/%s-Walk%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Walk%s_ALayerStatic" % [ccode, dname],
			"Character/%s-Walking%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Walking%s_ALayerStatic" % [ccode, dname],
		], false))
	# 24: Start, 25: LockedIn, 26: Release
	states.append(resolve_state.call("24 Start", [
		"Character/%s-Start_%s" % [ccode, layer_suffix],
		"Character/%s-Start_ALayerStatic" % ccode,
		"Character/%s-BeforeAttackB_ALayerStatic" % ccode,
	], false))
	states.append(resolve_state.call("25 LockedIn", [
		"Character/%s-Locking_%s" % [ccode, layer_suffix],
		"Character/%s-Locking_ALayerStatic" % ccode,
		"Character/%s-FaintLayerStatic" % ccode,
		"Character/%s-Blink_ALayerStatic" % ccode,
	], false))
	states.append(resolve_state.call("26 Release", [
		"Character/%s-SlideJump_%s" % [ccode, layer_suffix],
		"Character/%s-SlideJump_ALayerStatic" % ccode,
		"Character/%s-Jump_Down_ALayerStatic" % ccode,
	], false))
	# 27..30: Slide, 31..34: Jump, 35..38: Drill, 39..42: SlideRide
	for di in range(4):
		var dname: String = dirs[di]
		states.append(resolve_state.call("%02d Slide%s" % [27 + di, dname], [
			"Character/%s-SlideJump_%s" % [ccode, layer_suffix],
			"Character/%s-SlideJump_ALayerStatic" % ccode,
			"Character/%s-Jump_%s_ALayerStatic" % [ccode, dname],
		], false))
	for di in range(4):
		var dname: String = dirs[di]
		states.append(resolve_state.call("%02d Jump%s" % [31 + di, dname], [
			"Character/%s-Jump_%s_%s" % [ccode, dname, layer_suffix],
			"Character/%s-Jump_%s_ALayerStatic" % [ccode, dname],
			"Character/%s-SlideJump_%s" % [ccode, layer_suffix],
			"Character/%s-SlideJump_ALayerStatic" % ccode,
		], false))
	for di in range(4):
		states.append(resolve_state.call("%02d Drill%s" % [35 + di, dirs[di]], [
			"Character/%s-Dril_%s" % [ccode, layer_suffix],
			"Character/%s-Dril_ALayerStatic" % ccode,
			"Character/%s-AttackLayerStatic" % ccode,
		], false))
	for di in range(4):
		states.append(resolve_state.call("%02d SlideRide%s" % [39 + di, dirs[di]], [
			"Character/%s-SlideRide_%s" % [ccode, layer_suffix],
			"Character/%s-SlideRide_ALayerStatic" % ccode,
		], false))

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
				for fi in range(fcount):
					var d_ticks: int = delays[fi] if fi < delays.size() else 3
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

