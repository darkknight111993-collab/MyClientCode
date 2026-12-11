# @orig_class: CGOTileGBB
# @status: done
class_name GOTileGBB
extends GOTileGround

var gbb_active_flag: int = 0
var pad_index: int = 0
var return_state: int = 0


# @orig_method: 0x005BF877 CGOTileGBB::CGOTileGBB
func _init() -> void:
	super._init()
	gbb_active_flag = 0
	pad_index = 0
	return_state = 0


# @orig_method: 0x005BF98B CGOTileGBB::Init
func init_gbb_tile(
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
	pad_index = s16(int(p_tile_info.get("gbb_pad_index", p_tile_info.get("extra_s16", 0))))
	gbb_active_flag = 1


# @orig_method: 0x005BF8E2 CGOTileGBB::StepAnim
func step_anim() -> int:
	var prev_state: int = get_state()
	var res: int = super.step_anim()
	if prev_state == 2 and res == 2:
		set_state_and_reset(4)
	elif (prev_state == 3 or prev_state == 5) and res == 2:
		set_state_and_reset(return_state)
	return res


# @orig_method: 0x005BFBFE CGOTileGBB::GetField44
func is_single_frame() -> bool:
	return is_single_static_frame


# @orig_method: 0x005BFC05 CGOTileGBB::GetField54
func get_gbb_active_flag() -> int:
	return gbb_active_flag
