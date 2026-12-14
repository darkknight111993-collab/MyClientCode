# @orig_class: CGOSurvivalBomber
# @status: done
class_name GOSurvivalBomber
extends GOGameBomber

var aux_3150: int = 0
var survival_timer: int = 0


# @orig_method: 0x0074CAAC CGOSurvivalBomber::CGOSurvivalBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	aux_3150 = 0
	survival_timer = 0


# @orig_method: 0x0074CCDE CGOSurvivalBomber::StepAnim
func step_anim() -> int:
	var r: int = super.step_anim()
	if survival_timer > 0:
		survival_timer = s32(survival_timer - 1)
	return r


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "survival",
		"survival_timer": survival_timer,
	}
