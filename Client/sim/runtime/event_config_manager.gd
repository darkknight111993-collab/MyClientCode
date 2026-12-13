# @orig_class: CEventConfigManager, CEventScheduleMan
class_name EventConfigManager
extends RefCounted

# Loads and manages Client/data/events_config.json with live runtime toggles,
# optional user://events_config.json persistence, BGM overrides, stage overlays,
# global widget buttons, and event-gated asset prefixes.

signal events_changed

const DEFAULT_CONFIG_PATH: String = "res://data/events_config.json"
const USER_OVERRIDE_PATH: String = "user://events_config.json"

var loaded: bool = false
var events: Array[Dictionary] = []
var _by_id: Dictionary = {}


func load_config(config_path: String = DEFAULT_CONFIG_PATH) -> int:
	events.clear()
	_by_id.clear()
	if FileAccess.file_exists(config_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(config_path))
		if parsed is Dictionary:
			var raw_list: Variant = (parsed as Dictionary).get("events", [])
			if raw_list is Array:
				for raw_ev in (raw_list as Array):
					if raw_ev is Dictionary:
						var d: Dictionary = (raw_ev as Dictionary).duplicate(true)
						var eid: String = str(d.get("id", "")).strip_edges()
						if not eid.is_empty():
							events.append(d)
							_by_id[eid] = d

	# Apply persisted user overrides (enabled flags) if present
	if FileAccess.file_exists(USER_OVERRIDE_PATH):
		var u_parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(USER_OVERRIDE_PATH))
		if u_parsed is Dictionary:
			var states_v: Variant = (u_parsed as Dictionary).get("enabled_by_id", {})
			if states_v is Dictionary:
				var states: Dictionary = states_v as Dictionary
				for eid_k in states.keys():
					var eid_s: String = str(eid_k)
					if _by_id.has(eid_s):
						(_by_id[eid_s] as Dictionary)["enabled"] = bool(states[eid_k])

	events.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("priority", 0)) > int(b.get("priority", 0))
	)
	loaded = true
	return events.size()


func save_user_overrides() -> bool:
	var states: Dictionary = {}
	for ev: Dictionary in events:
		states[str(ev.get("id", ""))] = bool(ev.get("enabled", false))
	var payload: Dictionary = {
		"version": 1,
		"enabled_by_id": states,
	}
	var f: FileAccess = FileAccess.open(USER_OVERRIDE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(payload, "  "))
	f.close()
	return true


func is_event_enabled(event_id: String) -> bool:
	if not _by_id.has(event_id):
		return false
	return bool((_by_id[event_id] as Dictionary).get("enabled", false))


func set_event_enabled(event_id: String, enabled: bool, persist: bool = true) -> bool:
	if not _by_id.has(event_id):
		return false
	var ev: Dictionary = _by_id[event_id] as Dictionary
	if bool(ev.get("enabled", false)) == enabled:
		return true
	ev["enabled"] = enabled
	if persist:
		save_user_overrides()
	events_changed.emit()
	return true


func toggle_event(event_id: String, persist: bool = true) -> bool:
	var next_val: bool = not is_event_enabled(event_id)
	set_event_enabled(event_id, next_val, persist)
	return next_val


func set_all_events_enabled(enabled: bool, persist: bool = true) -> void:
	for ev: Dictionary in events:
		ev["enabled"] = enabled
	if persist:
		save_user_overrides()
	events_changed.emit()


func get_active_events() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for ev: Dictionary in events:
		if bool(ev.get("enabled", false)):
			out.append(ev)
	return out


func get_active_bgm_override(stage_key: String) -> String:
	var key: String = stage_key.strip_edges().to_lower()
	for ev: Dictionary in events:
		if not bool(ev.get("enabled", false)):
			continue
		var bgm_v: Variant = ev.get("bgm_override", {})
		if bgm_v is Dictionary:
			var bgm_d: Dictionary = bgm_v as Dictionary
			if bgm_d.has(key):
				var track: String = str(bgm_d[key]).strip_edges()
				if not track.is_empty():
					return track
	return ""


func get_active_stage_overlays(stage_key: String) -> Array[String]:
	var out: Array[String] = []
	var key: String = stage_key.strip_edges().to_lower()
	for ev: Dictionary in events:
		if not bool(ev.get("enabled", false)):
			continue
		var ov_v: Variant = ev.get("stage_overlays", {})
		if ov_v is Dictionary and (ov_v as Dictionary).has(key):
			var arr_v: Variant = (ov_v as Dictionary)[key]
			if arr_v is Array:
				for p in (arr_v as Array):
					var ps: String = str(p).strip_edges()
					if not ps.is_empty() and not out.has(ps):
						out.append(ps)
	return out


func get_active_global_buttons() -> Array[String]:
	var out: Array[String] = []
	for ev: Dictionary in events:
		if not bool(ev.get("enabled", false)):
			continue
		var arr_v: Variant = ev.get("global_buttons", [])
		if arr_v is Array:
			for p in (arr_v as Array):
				var ps: String = str(p).strip_edges()
				if not ps.is_empty() and not out.has(ps):
					out.append(ps)
	return out


func get_active_asset_prefixes() -> Array[String]:
	var out: Array[String] = []
	for ev: Dictionary in events:
		if not bool(ev.get("enabled", false)):
			continue
		var arr_v: Variant = ev.get("asset_prefixes", [])
		if arr_v is Array:
			for p in (arr_v as Array):
				var ps: String = str(p).strip_edges()
				if not ps.is_empty() and not out.has(ps):
					out.append(ps)
	return out


func get_combined_lucci_multiplier() -> float:
	var best: float = 1.0
	for ev: Dictionary in events:
		if bool(ev.get("enabled", false)):
			best = maxf(best, float(ev.get("lucci_multiplier", 1.0)))
	return best
