# @orig_class: CMapAction
# @c_ref: ca_part1.c:sub_7DF4EE (L819965, ctor: this[2]=0, this[3]=-1, this[4]=0, this[5]=15, this[6]=13)
# @c_ref: ca_part1.c:sub_7DF533 (L819978, dtor) / sub_7DF5DF (L820059, scalar deleting dtor)
# @c_ref: ca_part1.c:sub_7DF557 (L819985, BindMap: bind grid & refresh cols/rows, returns 1)
# @c_ref: ca_part1.c:sub_7DF582 (L820002, bind_owner: this[3]=action_id, this[2]=owner_script)
# @c_ref: ca_part1.c:sub_7DF59D (L820025, clamp_row) / sub_7DF5BC (L820039, clamp_col) / sub_7DF5DB (L820053, returns 5)
# @c_ref: ca_part1.c:sub_7DF5FE (L820068, guarded dispatch via owner type check -> vtable+24 else 1)
# @c_ref: ca_part1.c:sub_7DF63C / sub_7DF665 / sub_7DF717 / sub_7DF7CD / sub_7DF876 / sub_7DF8B0 (XML attribute parsers)
# @status: verified
class_name MapAction
extends RefCounted

# @c_ref: ca_part1.c:sub_7DF4EE (L819972-819973), sub_7DF5DB (L820055), sub_7DF717 (L820108-820133)
const DEFAULT_MAP_COLS: int = 15
const DEFAULT_MAP_ROWS: int = 13
const DEFAULT_ACTION_CATEGORY: int = 5
const DIR_LEFT: int = 0
const DIR_UP: int = 1
const DIR_RIGHT: int = 2
const DIR_DOWN: int = 3
const DIR_INVALID: int = -1

# Exact C++ fields from sub_7DF4EE:
#   this[2] (+8):  owner_script / is_bound_state (0)
#   this[3] (+12): action_id (-1)
#   this[4] (+16): tile_grid (null)
#   this[5] (+20): map_cols (15)
#   this[6] (+24): map_rows (13)
var owner_script: Variant = null
var is_bound_state: int = 0
var action_id: int = -1
var tile_grid: TileGrid = null
var map_cols: int = DEFAULT_MAP_COLS
var map_rows: int = DEFAULT_MAP_ROWS


# @orig_method: 0x007DF4EE CMapAction::CMapAction
# @c_ref: ca_part1.c:sub_7DF4EE (L819965)
func _init(p_action_id: int = -1) -> void:
	action_id = GameObject.s32(p_action_id)
	owner_script = null
	is_bound_state = 0
	tile_grid = null
	map_cols = DEFAULT_MAP_COLS
	map_rows = DEFAULT_MAP_ROWS


# @c_ref: ca_part1.c:sub_7DF533 (L819978) / sub_7DF5DF (L820059)
func dispose() -> void:
	owner_script = null
	is_bound_state = 0
	tile_grid = null


# @orig_method: 0x007DF557 CMapAction::BindMap
# @c_ref: ca_part1.c:sub_7DF557 (L819985): sets tile_grid; if non-null updates map_cols/map_rows; returns 1
func bind_map(p_grid: TileGrid, _ctx: Variant = null) -> bool:
	tile_grid = p_grid
	if p_grid != null:
		map_cols = p_grid.get_cols()
		map_rows = p_grid.get_rows()
	return true


# @c_ref: ca_part1.c:sub_7DF582 (L820002): sets action_id (this[3]) and owner_script (this[2])
func bind_owner(p_action_id: int, p_owner: Variant) -> Variant:
	action_id = GameObject.s32(p_action_id)
	owner_script = p_owner
	is_bound_state = 1 if p_owner != null else 0
	return owner_script


# @c_ref: ca_part1.c:sub_7DF595 (L820013) / sub_7DF598 (L820019): default virtual no-ops returning 0
func on_action_reset() -> int:
	return 0


func on_action_event(_event_arg: int) -> int:
	return 0


# @c_ref: ca_part1.c:sub_7DF59D (L820025): clamp y to [0, map_rows - 1]
func clamp_row(y: int) -> int:
	if y < 0:
		return 0
	if y < map_rows:
		return y
	return map_rows - 1


# @c_ref: ca_part1.c:sub_7DF5BC (L820039): clamp x to [0, map_cols - 1]
func clamp_col(x: int) -> int:
	if x < 0:
		return 0
	if x < map_cols:
		return x
	return map_cols - 1


# @c_ref: ca_part1.c:sub_7DF5DB (L820053): returns 5
func get_default_action_category() -> int:
	return DEFAULT_ACTION_CATEGORY


# @c_ref: ca_part1.c:sub_7DF5FE (L820068): dispatches execute(arg) when owner_script is present & permitted; else returns true (1)
func dispatch_guarded(arg: Variant = 0, owner_allowed: bool = true) -> bool:
	if owner_script != null and owner_allowed:
		if has_method("execute"):
			return bool(call("execute", arg))
	return true


# @c_ref: ca_part1.c:sub_7DF63C (L820079): parses a signed integer XML attribute
static func parse_int_attr(text: String) -> Dictionary:
	var s: String = text.strip_edges()
	if s.is_valid_int():
		return {"ok": true, "value": int(s)}
	return {"ok": false, "value": 0}


# @c_ref: ca_part1.c:sub_7DF665 (L820090): parses a numeric (float) XML attribute
static func parse_float_attr(text: String) -> Dictionary:
	var s: String = text.strip_edges()
	if s.is_valid_float():
		return {"ok": true, "value": float(s)}
	return {"ok": false, "value": 0.0}


# @c_ref: ca_part1.c:sub_7DF717 (L820101): exact direction string parser ("left"=0, "up"=1, "right"=2, "down"=3, else -1)
static func parse_direction_attr(text: String) -> int:
	match text:
		"left":
			return DIR_LEFT
		"up":
			return DIR_UP
		"right":
			return DIR_RIGHT
		"down":
			return DIR_DOWN
		_:
			return DIR_INVALID


# @c_ref: ca_part1.c:sub_7DF7CD (L820137): exact bool string parser ("true"/"1" -> 1, "false"/"0" -> 0, else -1)
static func parse_bool_attr(text: String) -> int:
	if text.is_empty():
		return -1
	if text == "true" or text == "1":
		return 1
	if text == "false" or text == "0":
		return 0
	return -1


# @c_ref: ca_part1.c:sub_7DF876 (L820166): returns true iff string is non-empty
static func parse_non_empty_string_attr(text: String) -> bool:
	return not text.is_empty()


# @c_ref: ca_part1.c:sub_7DF8B0 (L820182): scans attrs with prefix "pos" (3 chars) and parses "x,y" pairs; returns fail_count
static func parse_pos_attributes(attrs: Dictionary, out_positions: Array[Vector2i]) -> int:
	var fail_count: int = 0
	for k: Variant in attrs.keys():
		var key_str: String = str(k)
		if key_str.begins_with("pos"):
			var raw: String = str(attrs[k]).strip_edges()
			var parts: PackedStringArray = raw.split(",", false)
			if parts.size() == 2 and parts[0].strip_edges().is_valid_int() and parts[1].strip_edges().is_valid_int():
				out_positions.append(Vector2i(int(parts[0].strip_edges()), int(parts[1].strip_edges())))
			else:
				fail_count += 1
	return fail_count
