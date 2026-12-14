# @orig_class: CGOStageClearBomber
# @status: done
class_name GOStageClearBomber
extends GOMonGameBomber

var stage_clear_state: int = 0
var portal_entered: bool = false
var stage_clear_bonus: int = 0
var stage_step_index: int = 0


# @orig_method: 0x0076A0BA CGOStageClearBomber::CGOStageClearBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	stage_clear_state = 0
	portal_entered = false
	stage_clear_bonus = 0
	stage_step_index = 0


# @orig_method: 0x00769FA7 CGOStageClearBomber::~CGOStageClearBomber
func dispose() -> void:
	stage_clear_state = 0
	portal_entered = false
	super.dispose()


func enter_clear_portal(bonus_points: int = 0) -> void:
	portal_entered = true
	stage_clear_state = 1
	stage_clear_bonus += maxi(bonus_points, 0)
