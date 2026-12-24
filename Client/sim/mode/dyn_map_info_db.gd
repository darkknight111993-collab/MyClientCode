# @orig_class: CFxDynMapInfo (offline table reconstructed from fxdynmapinfo.ssd)
# @c_ref: ca_part1.c:sub_6E077C (fxdynmapinfo.ssd loader), sub_71ADEC (Packet 571 stage advance), sub_7563FC / sub_7DB74D
# @status: done
class_name DynMapInfoDB
extends RefCounted

const DEFAULT_JSON_PATH: String = "res://data/fxdynmapinfo.json"

var loaded: bool = false
var source_desc: String = ""
var stage_change_effects: Dictionary = {}   # int(group_id) -> String sprite path
var stage_sequences: Dictionary = {}        # start_map_code -> Array[String]
var maps_by_id: Dictionary = {}             # int(map_id) -> Dictionary
var maps_by_code: Dictionary = {}           # String(map_code) -> Dictionary
var maps_by_code_lower: Dictionary = {}     # String(lower) -> Dictionary
var _seq_lookup_lower: Dictionary = {}      # String(lower) -> {seq_start, stage_idx, sequence}

static var _shared_instance: DynMapInfoDB = null


static func get_shared() -> DynMapInfoDB:
	if _shared_instance == null:
		_shared_instance = DynMapInfoDB.new()
		_shared_instance.load_from_file(DEFAULT_JSON_PATH)
	return _shared_instance


func load_from_file(path: String = DEFAULT_JSON_PATH) -> bool:
	if path.is_empty() or not FileAccess.file_exists(path):
		loaded = false
		return false
	var raw_text: String = FileAccess.get_file_as_string(path)
	if raw_text.is_empty():
		loaded = false
		return false
	var parsed: Variant = JSON.parse_string(raw_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		loaded = false
		return false
	return load_from_dict(parsed as Dictionary)


func load_from_dict(data: Dictionary) -> bool:
	stage_change_effects.clear()
	stage_sequences.clear()
	maps_by_id.clear()
	maps_by_code.clear()
	maps_by_code_lower.clear()
	_seq_lookup_lower.clear()

	source_desc = str(data.get("source", ""))

	var raw_effects: Variant = data.get("stage_change_effects", {})
	if typeof(raw_effects) == TYPE_DICTIONARY:
		for k in (raw_effects as Dictionary).keys():
			stage_change_effects[int(str(k))] = str((raw_effects as Dictionary)[k])

	var raw_maps: Variant = data.get("maps", [])
	if typeof(raw_maps) == TYPE_ARRAY:
		for entry_v in (raw_maps as Array):
			if typeof(entry_v) != TYPE_DICTIONARY:
				continue
			var entry: Dictionary = entry_v as Dictionary
			var mid: int = int(entry.get("map_id", 0))
			var code: String = str(entry.get("map_code", "")).strip_edges()
			if mid > 0:
				maps_by_id[mid] = entry
			if not code.is_empty():
				maps_by_code[code] = entry
				maps_by_code_lower[code.to_lower()] = entry

	var raw_seqs: Variant = data.get("stage_sequences", {})
	if typeof(raw_seqs) == TYPE_DICTIONARY:
		for start_key in (raw_seqs as Dictionary).keys():
			var seq_v: Variant = (raw_seqs as Dictionary)[start_key]
			if typeof(seq_v) != TYPE_ARRAY:
				continue
			var seq_arr: Array[String] = []
			for item_v in (seq_v as Array):
				seq_arr.append(str(item_v))
			if seq_arr.is_empty():
				continue
			var skey: String = str(start_key)
			stage_sequences[skey] = seq_arr
			for idx: int in range(seq_arr.size()):
				var low: String = seq_arr[idx].to_lower()
				if not _seq_lookup_lower.has(low):
					_seq_lookup_lower[low] = {
						"seq_start": skey,
						"stage_idx": idx,
						"sequence": seq_arr,
					}

	loaded = not maps_by_code.is_empty()
	return loaded


func get_map_by_id(map_id: int) -> Dictionary:
	return maps_by_id.get(map_id, {}) as Dictionary


func get_map_by_code(map_code: String) -> Dictionary:
	var key: String = map_code.strip_edges()
	if maps_by_code.has(key):
		return maps_by_code[key] as Dictionary
	return maps_by_code_lower.get(key.to_lower(), {}) as Dictionary


func get_group_id_for_map(map_code: String, fallback_group_id: int = -1) -> int:
	var rec: Dictionary = get_map_by_code(map_code)
	if rec.is_empty():
		return fallback_group_id
	return int(rec.get("group_id", fallback_group_id))


func get_stage_change_effect(group_id: int) -> String:
	return str(stage_change_effects.get(group_id, ""))


# Returns full stage progression metadata for map_code from fxdynmapinfo.json:
# {map_id, map_code, group_id, has_boss, stage_idx, total_stages, is_final_stage,
#  next_map_code, next_map_id, stage_change_effect, sequence}
func get_stage_info(map_code: String) -> Dictionary:
	var rec: Dictionary = get_map_by_code(map_code)
	var low: String = map_code.strip_edges().to_lower()
	var seq_meta: Dictionary = _seq_lookup_lower.get(low, {}) as Dictionary
	var group_id: int = int(rec.get("group_id", -1))
	var map_id: int = int(rec.get("map_id", 0))
	var has_boss: bool = bool(rec.get("has_boss", false))
	var stage_idx: int = int(seq_meta.get("stage_idx", 0))
	var seq: Array[String] = []
	var raw_seq: Variant = seq_meta.get("sequence", [])
	if raw_seq is Array:
		for s in (raw_seq as Array):
			seq.append(str(s))
	var total_stages: int = seq.size() if not seq.is_empty() else 1
	var next_code: String = ""
	var next_id: int = 0
	if not seq.is_empty() and stage_idx + 1 < seq.size():
		next_code = seq[stage_idx + 1]
		var next_rec: Dictionary = get_map_by_code(next_code)
		next_id = int(next_rec.get("map_id", 0))
	var is_final: bool = next_code.is_empty()
	return {
		"found": not rec.is_empty() or not seq.is_empty(),
		"map_id": map_id,
		"map_code": str(rec.get("map_code", map_code)),
		"group_id": group_id,
		"theme_name": str(rec.get("theme_name", "")),
		"has_boss": has_boss,
		"stage_idx": stage_idx,
		"total_stages": total_stages,
		"is_final_stage": is_final,
		"next_map_code": next_code,
		"next_map_id": next_id,
		"stage_change_effect": get_stage_change_effect(group_id),
		"sequence": seq,
	}


func get_next_stage_map(map_code: String) -> Dictionary:
	var info: Dictionary = get_stage_info(map_code)
	var next_code: String = str(info.get("next_map_code", ""))
	if next_code.is_empty():
		return {}
	return get_stage_info(next_code)


func is_final_stage_map(map_code: String) -> bool:
	var info: Dictionary = get_stage_info(map_code)
	return bool(info.get("is_final_stage", true))
