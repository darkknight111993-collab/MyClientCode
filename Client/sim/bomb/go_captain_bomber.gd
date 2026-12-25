# @orig_class: CGOCaptainBomber
# @c_ref: ca_part1.c:sub_748C72, sub_748B78, sub_748D36, sub_748D99 (code_0340.c)
# @status: done
class_name GOCaptainBomber
extends GOGameBomber

## Verified C asset key in sub_748D36 (0x00C14E64 -> Drive fx/Game/CaptainFlag/).
const CAPTAIN_FLAG_TEMPLATE: String = "Character/CaptainFlag"

var game_mode: int = GameplayEnums.EGameMode.MODE_CAPTAIN
var is_captain: bool = false             # this+3150 (protected bool via sub_4419FE / sub_413F32)
var captain_flag_obj: GameObject = null  # this+3153 (embedded CGameObject via sub_58D298)
var crown_effect_visible: bool = false   # Mirrors is_captain for match_controller/view


# @orig_method: 0x00748C72 CGOCaptainBomber::CGOCaptainBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	is_captain = false
	crown_effect_visible = false
	captain_flag_obj = GameObject.new()
	captain_flag_obj.set_valid(false)


# @orig_method: 0x00748B78 CGOCaptainBomber::~CGOCaptainBomber
func dispose() -> void:
	is_captain = false
	crown_effect_visible = false
	if captain_flag_obj != null:
		captain_flag_obj.set_valid(false)


# @orig_method: 0x00748D36 CGOCaptainBomber::Init
## Sets is_captain from stage->IsCaptain(slot) and binds "Character/CaptainFlag" (0x00C14E64).
func init_captain(p_is_captain: bool, p_skin_idx: int = -1) -> void:
	is_captain = p_is_captain
	crown_effect_visible = p_is_captain
	if captain_flag_obj != null:
		if is_captain:
			captain_flag_obj.bind_template(CAPTAIN_FLAG_TEMPLATE, p_skin_idx, [])
			captain_flag_obj.set_valid(true)
		else:
			captain_flag_obj.set_valid(false)


# @orig_method: 0x00748D99 CGOCaptainBomber::StepAnim
func step_anim() -> int:
	var r: int = super.step_anim()
	if is_captain and captain_flag_obj != null:
		captain_flag_obj.step_anim()
	return r


func get_mode_render_extras() -> Dictionary:
	return {
		"mode_kind": "captain",
		"is_captain": is_captain,
		"captain_flag_visible": is_captain and captain_flag_obj != null and captain_flag_obj.is_valid,
		"captain_flag_template": CAPTAIN_FLAG_TEMPLATE if is_captain else "",
		"crown_effect_visible": crown_effect_visible or is_captain,
	}
