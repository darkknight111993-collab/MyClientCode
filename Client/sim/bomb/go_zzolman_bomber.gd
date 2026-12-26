# @orig_class: CGOZzolmanBomber
# @c_ref: ca_part1.c:sub_7BC38B, sub_7BC1C6, sub_7BC272, sub_7BC2DB, sub_7BC2E9, sub_7BC440
# @status: done
class_name GOZzolmanBomber
extends GOGameBomber

## CGOZzolmanBomber inherits CGOGameBomber (sub_5B231F) + CSkillCharacter (this+3150).
## sub_7BC440(skill_type):
## - cases 0..9: instantiates 180-byte skill effect (sub_576AD5..sub_5769BE), attaches to bomber,
##   adds to scene, plays SFX 273, returns 1.
## - cases 10, 12: plays SFX 273, returns 1.
## - default: returns 0.

const SFX_ZZOLMAN_SKILL: int = 273  # sub_7BC440: sub_6734D5(dword_E6083C, 273, 1, 0)
const SKILL_EFFECT_TYPES: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
const SKILL_SFX_ONLY_TYPES: Array[int] = [10, 12]

var last_skill_type: int = -1
var last_sfx_id: int = -1
var active_skill_effects: Array[int] = []


# @orig_method: 0x007BC38B CGOZzolmanBomber::CGOZzolmanBomber
func _init(p_stage: RefCounted = null, p_ctx: IBomberExternalContext = null) -> void:
	super._init(p_stage, p_ctx)
	last_skill_type = -1
	last_sfx_id = -1
	active_skill_effects = []


# @orig_method: 0x007BC1C6 CGOZzolmanBomber::~CGOZzolmanBomber
func dispose() -> void:
	active_skill_effects.clear()
	last_skill_type = -1


# @orig_method: 0x007BC440 CGOZzolmanBomber::TriggerSkillEffect
func activate_zzolman_skill(skill_type: int) -> bool:
	if SKILL_EFFECT_TYPES.has(skill_type):
		active_skill_effects.append(skill_type)
		last_skill_type = skill_type
		last_sfx_id = SFX_ZZOLMAN_SKILL
		if external_ctx != null and external_ctx.has_method("play_sfx"):
			external_ctx.call("play_sfx", SFX_ZZOLMAN_SKILL, 1, 0)
		return true
	if SKILL_SFX_ONLY_TYPES.has(skill_type):
		last_skill_type = skill_type
		last_sfx_id = SFX_ZZOLMAN_SKILL
		if external_ctx != null and external_ctx.has_method("play_sfx"):
			external_ctx.call("play_sfx", SFX_ZZOLMAN_SKILL, 1, 0)
		return true
	return false
