# @orig_class: CGOTileStatic
# @status: done
class_name GOTileStatic
extends GOTileFixed

var tile_info: Dictionary = {}
var static_flag_12: int = 0
var static_attr_16: int = 0
var pin_dir_mask: PackedByteArray = PackedByteArray([0, 0, 0, 0])


# @orig_method: 0x005C157A CGOTileStatic::CGOTileStatic
func _init() -> void:
	super._init()
	tile_info = {}
	static_flag_12 = 0
	static_attr_16 = 0
	pin_dir_mask = PackedByteArray([0, 0, 0, 0])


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
	static_flag_12 = s32(int(p_tile_info.get("static_flag_12", 0)))
	static_attr_16 = s32(int(p_tile_info.get("static_attr_16", 0)))
	var raw_pdm: Variant = p_tile_info.get("pin_dir_mask", null)
	if raw_pdm is PackedByteArray:
		pin_dir_mask = raw_pdm
	elif raw_pdm is Array:
		pin_dir_mask = PackedByteArray(raw_pdm as Array)
	set_state_and_reset(0)


# @orig_method: 0x005C15DF CGOTileStatic::GetAttr16
func get_attr_16() -> int:
	return static_attr_16
