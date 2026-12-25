# @orig_class: CHiddenCatchPlayMap
# @c_ref: ca_part1.c:sub_4653A8 (0x004653A8 ctor, L82350-82357), sub_4653E7 (0x004653E7 dtor, L82360-82366), sub_46544B (L82408-82425), sub_465471 (LoadMap, L82428-82445+)
# @status: partial
class_name HiddenCatchPlayMap
extends GamePlayMap

const MAP_GRID_DIM: int = 101 # sub_465471: sub_413F32(..., 101)
const MAP_ID_DEFAULT: int = 28
const MAP_ID_MODE_1: int = 29
const MAP_ID_MODE_3: int = 31

var hidden_spots: Array[Vector2i] = [] # TODO_VERIFY: synthetic sim list not in ctor sub_4653A8


# @orig_method: 0x004653A8 CHiddenCatchPlayMap::CHiddenCatchPlayMap
# @c_ref: ca_part1.c:sub_4653A8 (L82350-82357) -> calls CGamePlayMap::sub_6F55A5
func _init(p_cols: int = 15, p_rows: int = 13) -> void:
	super._init(p_cols, p_rows)
	hidden_spots = []


# @orig_method: 0x004653E7 CHiddenCatchPlayMap::~CHiddenCatchPlayMap
# @c_ref: ca_part1.c:sub_4653E7 (L82360-82366) -> calls CGamePlayMap::sub_6F55E4
func dispose() -> void:
	hidden_spots.clear()
	super.dispose()


# @orig_method: 0x0046544B CHiddenCatchPlayMap::GetModeMapId
# @c_ref: ca_part1.c:sub_46544B (L82408-82425)
static func get_mode_map_id(mode_type: int) -> int:
	if mode_type == 1:
		return MAP_ID_MODE_1
	if mode_type == 3:
		return MAP_ID_MODE_3
	return MAP_ID_DEFAULT


# @orig_method: 0x00465471 CHiddenCatchPlayMap::LoadMap
# @c_ref: ca_part1.c:82428-82486 (sub_465471)
func load_map_c(is_wide_layout: bool = false) -> bool:
	cols = MAP_GRID_DIM
	rows = MAP_GRID_DIM
	var pts: Array[Vector2i] = []
	if is_wide_layout:
		pts = [
			Vector2i(1, 4), Vector2i(1, 7), Vector2i(1, 9),
			Vector2i(18, 4), Vector2i(18, 7), Vector2i(18, 9),
		]
	else:
		pts = [
			Vector2i(8, 4), Vector2i(8, 7), Vector2i(8, 9),
			Vector2i(11, 4), Vector2i(11, 7), Vector2i(11, 9),
		]
	set_starting_points(pts)
	return true


# TODO_VERIFY: unanchored synthetic helper (not mapped to C)
func register_hidden_spot(tile: Vector2i) -> void:
	if not hidden_spots.has(tile):
		hidden_spots.append(tile)
