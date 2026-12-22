# @orig_class: CEventConfigManager, CEventScheduleMan
class_name EventConfigManager
extends RefCounted

# Loads and manages Client/data/events_config.json with live runtime toggles,
# optional user://events_config.json persistence, BGM overrides, stage overlays,
# global widget buttons, and event-gated asset prefixes.

signal events_changed

const DEFAULT_CONFIG_PATH: String = "res://data/events_config.json"
const GLOBAL_BAR_EVENTS_PATH: String = "res://data/global_bar_events.json"
const USER_OVERRIDE_PATH: String = "user://events_config.json"

var loaded: bool = false
var events: Array[Dictionary] = []
var _by_id: Dictionary = {}

var global_bar_events: Array[Dictionary] = []
var _global_bar_by_id: Dictionary = {}
var region_and_channel_flags: Dictionary = {}


func load_config(config_path: String = DEFAULT_CONFIG_PATH, bar_events_path: String = GLOBAL_BAR_EVENTS_PATH) -> int:
	events.clear()
	_by_id.clear()
	global_bar_events.clear()
	_global_bar_by_id.clear()
	region_and_channel_flags.clear()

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

	if FileAccess.file_exists(bar_events_path):
		var g_parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(bar_events_path))
		if g_parsed is Dictionary:
			var g_dict: Dictionary = g_parsed as Dictionary
			var r_flags: Variant = g_dict.get("region_and_channel_flags", {})
			if r_flags is Dictionary:
				region_and_channel_flags = (r_flags as Dictionary).duplicate(true)
			var g_list: Variant = g_dict.get("events", [])
			if g_list is Array:
				for raw_ge in (g_list as Array):
					if raw_ge is Dictionary:
						var gd: Dictionary = (raw_ge as Dictionary).duplicate(true)
						var gid: String = str(gd.get("id", "")).strip_edges()
						if not gid.is_empty():
							global_bar_events.append(gd)
							_global_bar_by_id[gid] = gd

	# Apply persisted user overrides (enabled flags) if present
	if FileAccess.file_exists(USER_OVERRIDE_PATH):
		var u_parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(USER_OVERRIDE_PATH))
		if u_parsed is Dictionary:
			var u_dict: Dictionary = u_parsed as Dictionary
			var states_v: Variant = u_dict.get("enabled_by_id", {})
			if states_v is Dictionary:
				var states: Dictionary = states_v as Dictionary
				for eid_k in states.keys():
					var eid_s: String = str(eid_k)
					if _by_id.has(eid_s):
						(_by_id[eid_s] as Dictionary)["enabled"] = bool(states[eid_k])
			var g_states_v: Variant = u_dict.get("global_bar_enabled_by_id", {})
			if g_states_v is Dictionary:
				var g_states: Dictionary = g_states_v as Dictionary
				for gid_k in g_states.keys():
					var gid_s: String = str(gid_k)
					if _global_bar_by_id.has(gid_s):
						(_global_bar_by_id[gid_s] as Dictionary)["enabled"] = bool(g_states[gid_k])
			var r_over_v: Variant = u_dict.get("region_and_channel_flags", {})
			if r_over_v is Dictionary:
				var r_over: Dictionary = r_over_v as Dictionary
				for rk in r_over.keys():
					region_and_channel_flags[str(rk)] = bool(r_over[rk])

	events.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("priority", 0)) > int(b.get("priority", 0))
	)
	loaded = true
	return events.size()


func save_user_overrides() -> bool:
	var states: Dictionary = {}
	for ev: Dictionary in events:
		states[str(ev.get("id", ""))] = bool(ev.get("enabled", false))
	var g_states: Dictionary = {}
	for gev: Dictionary in global_bar_events:
		g_states[str(gev.get("id", ""))] = bool(gev.get("enabled", false))
	var payload: Dictionary = {
		"version": 1,
		"enabled_by_id": states,
		"global_bar_enabled_by_id": g_states,
		"region_and_channel_flags": region_and_channel_flags.duplicate(true),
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


func is_global_bar_event_enabled(flag_id: String) -> bool:
	if not _global_bar_by_id.has(flag_id):
		return false
	return bool((_global_bar_by_id[flag_id] as Dictionary).get("enabled", false))


func set_global_bar_event_enabled(flag_id: String, enabled: bool, persist: bool = true) -> bool:
	if not _global_bar_by_id.has(flag_id):
		return false
	var gev: Dictionary = _global_bar_by_id[flag_id] as Dictionary
	if bool(gev.get("enabled", false)) == enabled:
		return true
	gev["enabled"] = enabled
	if persist:
		save_user_overrides()
	events_changed.emit()
	return true


func toggle_global_bar_event(flag_id: String, persist: bool = true) -> bool:
	var next_val: bool = not is_global_bar_event_enabled(flag_id)
	set_global_bar_event_enabled(flag_id, next_val, persist)
	return next_val


func get_global_bar_event(flag_id: String) -> Dictionary:
	if not _global_bar_by_id.has(flag_id):
		return {}
	return _global_bar_by_id[flag_id] as Dictionary


func get_active_global_bar_events(stage_id: int = -1) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var magic_on: bool = is_global_bar_event_enabled("magic_box")
	for gev: Dictionary in global_bar_events:
		if not bool(gev.get("enabled", false)):
			continue
		if magic_on and bool(gev.get("hidden_when_magic_box_6017", false)):
			continue
		if stage_id >= 0:
			var vis_v: Variant = gev.get("visible_stages", [])
			if vis_v is Array and not (vis_v as Array).is_empty():
				var found_stage: bool = false
				for st_v in (vis_v as Array):
					if int(st_v) == stage_id:
						found_stage = true
						break
				if not found_stage:
					continue
		out.append(gev)
	return out


func get_server_channel_flag(flag_key: String, default_val: bool = false) -> bool:
	if not region_and_channel_flags.has(flag_key):
		return default_val
	return bool(region_and_channel_flags[flag_key])


func set_server_channel_flag(flag_key: String, enabled: bool, persist: bool = true) -> void:
	region_and_channel_flags[flag_key] = enabled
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
