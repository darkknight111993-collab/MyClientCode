# @orig_class: CMapAction
# @status: done
class_name MapAction
extends RefCounted

var is_bound_state: int = 0
var action_id: int = -1
var tile_grid: TileGrid = null
var map_cols: int = 15
var map_rows: int = 13


# @orig_method: 0x007DF4EE CMapAction::CMapAction
func _init(p_action_id: int = -1) -> void:
	action_id = GameObject.s32(p_action_id)
	is_bound_state = 0
	tile_grid = null
	map_cols = 15
	map_rows = 13


# @orig_method: 0x007DF557 CMapAction::BindMap
func bind_map(p_grid: TileGrid, _ctx: Variant = null) -> bool:
	tile_grid = p_grid
	if p_grid != null:
		map_cols = p_grid.get_cols()
		map_rows = p_grid.get_rows()
	return true
