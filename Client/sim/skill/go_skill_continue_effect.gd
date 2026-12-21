# @orig_class: CGOSkillContinueEffect
# @c_ref: sub_7AF8B8, sub_7B1328 (game_screen_matrix.md: fx/RPG/RPG_SkillContinueEffect + 10 fx/Item/Skill* icons)
# @status: done
class_name GOSkillContinueEffect
extends GameObject

const TEMPLATE_SKILL_CONTINUE: String = "RPG/RPG_SkillContinueEffect"
const SKILL_ICON_PATHS: Array[String] = [
	"fx/Item/Skill01", "fx/Item/Skill02", "fx/Item/Skill03", "fx/Item/Skill04", "fx/Item/Skill05",
	"fx/Item/Skill06", "fx/Item/Skill07", "fx/Item/Skill08", "fx/Item/Skill09", "fx/Item/Skill10",
]

var skill_id: int = 0
var remaining_ticks: int = 0
var icon_path: String = ""


# @orig_method: 0x007AF8B8 CGOSkillContinueEffect::CGOSkillContinueEffect
func _init() -> void:
	super._init()
	skill_id = 0
	remaining_ticks = 0
	icon_path = ""
	set_draw_z_bias(55)
	bind_template(TEMPLATE_SKILL_CONTINUE, -1, [])


# @orig_method: 0x007B1328 CGOSkillContinueEffect::StartContinue
func start_continue(p_skill_id: int, x: int, y: int, duration_ticks: int = 60) -> void:
	skill_id = p_skill_id
	remaining_ticks = maxi(duration_ticks, 1)
	if p_skill_id >= 1 and p_skill_id <= SKILL_ICON_PATHS.size():
		icon_path = SKILL_ICON_PATHS[p_skill_id - 1]
	else:
		icon_path = ""
	set_pos(x, y)
	set_valid(true)
	sync_last_update_pos()
	set_state_and_reset(1)


func step_continue() -> bool:
	if not is_valid:
		return false
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
