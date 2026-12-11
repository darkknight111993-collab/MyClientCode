# @orig_class: CGOTileFixed
# @status: done
class_name GOTileFixed
extends GOTile

const SHIMMER_MOD_PERIOD: int = 64
const SHIMMER_MOD_A: int = 7
const SHIMMER_MOD_B: int = 11

var grid_row: int = -1
var grid_col: int = -1
var anim_step_counter: int = 0
var fixed_flag: int = 0
var draw_alpha_param: int = 0


# @orig_method: 0x005BEE39 CGOTileFixed::CGOTileFixed
func _init() -> void:
	super._init()
	grid_row = -1
	grid_col = -1
	anim_step_counter = 0
	fixed_flag = 0
	draw_alpha_param = 0


# @orig_method: 0x005BEE9E CGOTileFixed::InitFixed
func init_fixed_tile(
	ctx: Variant,
	tpl_name: String,
	row: int,
	col: int,
	param_b: int = 0,
	param_a: int = 0,
	states: Array = [],
	p_tile_type: int = -1
) -> void:
	init_tile(ctx, tpl_name, row, col, param_b, param_a, states, p_tile_type)
	anim_step_counter = 0
	grid_col = s32(col)
	grid_row = s32(row)


# @orig_method: 0x005BEF0C CGOTileFixed::StepAnimWithCounter
func step_fixed_anim() -> int:
	if anim_step_counter != 0:
		anim_step_counter = s32(anim_step_counter + 1)
	return super.step_anim()


# @orig_method: 0x005BEF4E CGOTileFixed::Draw
func uses_shimmer_draw() -> bool:
	if anim_step_counter == 0:
		return false
	var mod_val: int = anim_step_counter % SHIMMER_MOD_PERIOD
	return mod_val == SHIMMER_MOD_A or mod_val == SHIMMER_MOD_B
