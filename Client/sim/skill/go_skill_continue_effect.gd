# @orig_class: CGOSkillContinueEffect
# @status: done
class_name GOSkillContinueEffect
extends GameObject

var skill_id: int = 0
var remaining_ticks: int = 0


# @orig_method: 0x007AF8B8 CGOSkillContinueEffect::CGOSkillContinueEffect
func _init() -> void:
	skill_id = 0
	remaining_ticks = 0
	set_draw_z_bias(55)
	bind_template("Effect/SkillContinue", -1, [])


# @orig_method: 0x007B1328 CGOSkillContinueEffect::StartContinue
func start_continue(p_skill_id: int, x: int, y: int, duration_ticks: int = 60) -> void:
	skill_id = p_skill_id
	remaining_ticks = maxi(duration_ticks, 1)
	set_pos(x, y)
	sync_last_update_pos()
	set_valid(true)
	set_state_and_reset(1)


func step_continue() -> bool:
	if not is_valid:
		return false
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
