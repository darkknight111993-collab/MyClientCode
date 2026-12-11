# @orig_class: CGOTileStatic
# @status: done
class_name GOTileStatic
extends GOTileFixed

var tile_info: Dictionary = {}


# @orig_method: 0x005C157A CGOTileStatic::CGOTileStatic
func _init() -> void:
	super._init()
	tile_info = {}


# @orig_method: 0x005C1611 CGOTileStatic::InitStatic
func init_static_tile(
	ctx: Variant,
	tpl_name: String,
	row: int,
	col: int,
	param_b: int = 0,
	param_a: int = 0,
	states: Array = [],
	p_tile_info: Dictionary = {}
) -> void:
	init_fixed_tile(ctx, tpl_name, row, col, param_b, param_a, states, MapEnums.ETileType.TILE_STATIC)
	tile_info = p_tile_info
	set_state_and_reset(0)
