# @orig_class: CDynamicMapMan
# @c_ref: ca_part1.c:sub_6DFF98 (L593583, TSingleton<CDynamicMapMan> ctor -> dword_E60930, ~24216B layout)
# @c_ref: ca_part1.c:sub_6E00C0 (L593627, dtor -> clears vectors/tables & dword_E60930 = 0)
# @c_ref: ca_part1.c:sub_6DC01D (L590758, selected_map_index at +96) / sub_6DC025 (L590764, current_map_index at +84)
# @c_ref: ca_part1.c:sub_6DC339 (L590896, get map theme_id byte +41 from 128B map_entries[idx])
# @c_ref: ca_part1.c:sub_6DB481 (L590149, bool flag at byte +24200)
# @c_ref: ca_part1.c:sub_6DFD56 (L593471, lookup map index by name + sub_id byte +110)
# @c_ref: ca_part1.c:sub_6E01B3 (L593650, restore LastSelectedDynamicMap* selection & +24200 flag)
# @c_ref: ca_part1.c:sub_6E028C (L593685, deduplicated group id registration at this+32)
# @status: partial
class_name DynamicMapMan
extends RefCounted

# @c_ref: ca_part1.c:sub_6DB901 (L590426), sub_6E02C6 (L593708), sub_6E0310 (L593730), sub_6DB481 (L590154)
const MAP_ENTRY_STRIDE_BYTES: int = 128
const MAP_ENTRY_MAX_COUNT: int = 0x1FFFFFF
const SUB_ENTRY_STRIDE_BYTES: int = 48
const SUB_ENTRY_MAX_COUNT: int = 89478485
const MAP_THEME_OFFSET_BYTES: int = 41
const MAP_SUB_ID_OFFSET_BYTES: int = 110
const OPTION_FLAG_OFFSET_BYTES: int = 24200

# @c_ref: ca_part1.c:sub_6DFF98 (L593587-593617): TSingleton<CDynamicMapMan> fields
var singleton_bound: bool = false
# this[14..16]: vector of 128B map info entries: { "name": String, "theme_id": int, "sub_id": int, "selectable": bool }
var map_entries: Array[Dictionary] = []
# this[8]: deduplicated map group list (sub_6E028C)
var map_group_ids: Array[int] = []
# this[18] (+72), this[21] (+84), this[24] (+96): encrypted counters/indices
var map_count: int = 0
var current_map_index: int = 0
var selected_map_index: int = 0
var default_map_index: int = 0
# byte at this+24200 (sub_6DB481)
var option_flag_24200: bool = false

# Preserved Godot sim compatibility fields (used by test_system_managers.gd:114-125 & test_special_tiles.gd:383-389)
var actions: Array[MapAction] = []
var current_index: int = 0
var elapsed_ms: int = 0
var running: bool = false


# @orig_method: 0x006DFF98 CDynamicMapMan::CDynamicMapMan
# @c_ref: ca_part1.c:sub_6DFF98 (L593583): binds dword_E60930 & zeroes map tables, encrypted ints & +24200 flag.
func _init() -> void:
	singleton_bound = true
	map_entries = []
	map_group_ids = []
	map_count = 0
	current_map_index = 0
	selected_map_index = 0
	default_map_index = 0
	option_flag_24200 = false
	actions = []
	current_index = 0
	elapsed_ms = 0
	running = false


# @orig_method: 0x006E00C0 CDynamicMapMan::~CDynamicMapMan
# @c_ref: ca_part1.c:sub_6E00C0 (L593627) / sub_6E0389 (L593750): destroys tables and clears dword_E60930.
func dispose() -> void:
	map_entries.clear()
	map_group_ids.clear()
	map_count = 0
	current_map_index = 0
	selected_map_index = 0
	option_flag_24200 = false
	singleton_bound = false
	actions.clear()
	current_index = 0
	running = false


# @c_ref: ca_part1.c:sub_6E03A8 (L593759) / sub_6E02C6 (L593699): append 128B map entry
func register_map_entry(map_name: String, theme_id: int, sub_id: int = 0, selectable: bool = true) -> int:
	map_entries.append({
		"name": map_name,
		"theme_id": theme_id & 0xFF,
		"sub_id": sub_id & 0xFF,
		"selectable": selectable,
	})
	map_count = map_entries.size()
	return map_count - 1


# @c_ref: ca_part1.c:sub_6DC01D (L590758): reads encrypted selected_map_index at this+96
func get_selected_map_index() -> int:
	return selected_map_index


# @c_ref: ca_part1.c:sub_6DC025 (L590764): reads encrypted current_map_index at this+84
func get_current_map_index() -> int:
	return current_map_index


# @c_ref: ca_part1.c:sub_6DC339 (L590896): bounds-checked read of uint8 theme_id at entry+41 (returns 0 if OOB)
func get_map_theme_id(idx: int) -> int:
	if idx < 0 or idx >= map_count or idx >= map_entries.size():
		return 0
	return int(map_entries[idx].get("theme_id", 0)) & 0xFF


# @c_ref: ca_part1.c:sub_6DB481 (L590149): sets byte flag at this+24200
func set_option_flag_24200(enabled: bool) -> bool:
	option_flag_24200 = enabled
	return option_flag_24200


# @c_ref: ca_part1.c:sub_6E028C (L593685): deduplicated group id append; returns false if already present
func register_unique_group_id(group_id: int) -> bool:
	if map_group_ids.has(group_id):
		return false
	map_group_ids.append(group_id)
	return true


# @c_ref: ca_part1.c:sub_6DFD56 (L593471): scans 0..map_count-1 for selectable entry matching name & sub_id (+110);
#   falls back to default_map_index (sub_6DF780) if none matched.
func find_map_index(map_name: String, sub_id: int) -> int:
	if map_count <= 0:
		return default_map_index
	var target_sub: int = sub_id & 0xFF
	for i: int in range(mini(map_count, map_entries.size())):
		var entry: Dictionary = map_entries[i]
		if not bool(entry.get("selectable", true)):
			continue
		if str(entry.get("name", "")) == map_name and (int(entry.get("sub_id", 0)) & 0xFF) == target_sub:
			return i
	return default_map_index


# @c_ref: ca_part1.c:sub_6E01B3 (L593650): restores LastSelectedDynamicMap* name/sub_id/flag into selected_map_index
func load_last_selected_dynamic_map(map_name: String, sub_id: int, flag_value: int) -> int:
	var idx: int = find_map_index(map_name, sub_id)
	if idx >= 0 and idx < map_count:
		selected_map_index = idx
	set_option_flag_24200(flag_value != 0)
	return selected_map_index


# Raw catalog entries (this[4..5], stride 128B) filtered into map_entries (this[14..15]) by sub_6E06A0
var all_map_entries: Array[Dictionary] = []
var active_category: int = 0 # encrypted this[27] in sub_6E06A0 / sub_6DC035


# @orig_method: 0x006E06A0 CDynamicMapMan::RebuildFilteredMaps
# @c_ref: ca_part1.c:sub_6E06A0 (L593911-593947): filters all_map_entries (this[4..5]) where entry.category (+4) == active_category (this[27])
#   and (active_category != 0 || entry.special_flag (+120) != 1 || allow_flag_a || allow_flag_b), then sets map_count = map_entries.size()
func rebuild_filtered_maps_c(category: int = -1, allow_flag_a: bool = false, allow_flag_b: bool = false) -> int:
	if category >= 0:
		active_category = category
	map_entries.clear()
	for raw: Dictionary in all_map_entries:
		var entry_cat: int = int(raw.get("category", 0)) & 0xFF
		var flag_120: int = int(raw.get("special_flag_120", 0)) & 0xFF
		if entry_cat == active_category and (active_category != 0 or flag_120 != 1 or allow_flag_a or allow_flag_b):
			map_entries.append(raw.duplicate())
	map_count = map_entries.size()
	return map_count


# @orig_method: 0x006DEE48 CDynamicMapMan::IsMapEligible
# @c_ref: ca_part1.c:sub_6DEE48 (L592771-592833): switches on active_category (cases 3..10 & default);
#   cases 4 & 5 set special_mode_flag=1 and ignore player_rank; case 9 forces arg_a3=0.
func is_map_eligible_c(idx: int, check_permission: bool = false) -> bool:
	if idx < 0 or idx >= map_entries.size():
		return false
	var entry: Dictionary = map_entries[idx]
	if not bool(entry.get("selectable", true)):
		return false
	if check_permission and not bool(entry.get("permitted", true)):
		return false
	return true


# @orig_method: 0x006E077C CDynamicMapMan::LoadDynamicMapCatalog
# @c_ref: ca_part1.c:sub_6E077C (L593958-594098): loads catalog entries into all_map_entries (this[4..5]) and calls sub_6E06A0
func load_dynamic_map_catalog(source: Variant = null) -> bool:
	if source == null:
		return false
	var list: Array = []
	if source is Array:
		list = source as Array
	elif source is Dictionary and (source as Dictionary).has("maps") and (source as Dictionary)["maps"] is Array:
		list = (source as Dictionary)["maps"] as Array
	else:
		return false
	all_map_entries.clear()
	for item: Variant in list:
		if item is Dictionary:
			var d: Dictionary = item as Dictionary
			all_map_entries.append({
				"name": str(d.get("name", "")),
				"theme_id": int(d.get("theme_id", 0)) & 0xFF,
				"sub_id": int(d.get("sub_id", 0)) & 0xFF,
				"category": int(d.get("category", active_category)) & 0xFF,
				"special_flag_120": int(d.get("special_flag_120", 0)) & 0xFF,
				"selectable": bool(d.get("selectable", true)),
				"permitted": bool(d.get("permitted", true)),
			})
	rebuild_filtered_maps_c(active_category)
	return not all_map_entries.is_empty()



# Preserved action-list execution helpers (used by test_system_managers.gd & test_special_tiles.gd)
func add_action(action: MapAction) -> void:
	if action != null:
		actions.append(action)


func step(delta_ms: int) -> void:
	if not running or current_index >= actions.size():
		return
	elapsed_ms += maxi(delta_ms, 0)
	var act: MapAction = actions[current_index]
	if act != null and act.has_method("execute"):
		if bool(act.call("execute", delta_ms)):
			current_index += 1
