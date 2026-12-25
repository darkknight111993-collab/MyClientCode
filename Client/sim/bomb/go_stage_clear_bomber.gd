# @orig_class: CGOStageClearBomber
# @c_ref: ca_part1.c:sub_76A0BA, sub_769FA7, sub_769F3C
# @status: done
class_name GOStageClearBomber
extends GOMonGameBomber

## CGOStageClearBomber extends CGOMonGameBomber (sub_7B5887) with:
## - this[3154] = 0
## - this+3155 (16-byte helper via sub_4859A2 / sub_48594A)
## - this[3159] = 0, this[3160] = 0

var stage_clear_flag_3154: int = 0   # this[3154] in sub_76A0BA
var stage_clear_aux_3159: int = 0    # this[3159] in sub_76A0BA
var stage_clear_aux_3160: int = 0    # this[3160] in sub_76A0BA


# @orig_method: 0x0076A0BA CGOStageClearBomber::CGOStageClearBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	stage_clear_flag_3154 = 0
	stage_clear_aux_3159 = 0
	stage_clear_aux_3160 = 0


# @orig_method: 0x00769FA7 CGOStageClearBomber::~CGOStageClearBomber
func dispose() -> void:
	stage_clear_flag_3154 = 0
	stage_clear_aux_3159 = 0
	stage_clear_aux_3160 = 0
	super.dispose()
