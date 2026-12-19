# @orig_class: CGOTileEntrance
# @status: done
class_name GOTileEntrance
extends GOTileGround


# @orig_method: 0x005BF068 CGOTileEntrance::CGOTileEntrance
func _init() -> void:
	super._init()


func init_entrance(
	ctx: Variant,
	tpl_name: String,
	row: int,
	col: int,
	param_b: int = 0,
	param_a: int = 0,
	states: Array = [],
	p_tile_info: Dictionary = {}
) -> void:
	init_ground(ctx, tpl_name, row, col, param_b, param_a, states, p_tile_info)


# @orig_method: 0x005BF0C6 CGOTileEntrance::ActivateEntrance
func activate_entrance() -> int:
	var st: int = get_state()
	if st == 0:
		return set_state_and_reset(1)
	return st

