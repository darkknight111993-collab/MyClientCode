# @orig_class: CComponentAddOnSkill
# @status: done
class_name ComponentAddOnSkill
extends RefCounted

var owner_slot: int = 0
var equipped_skills: Array[RpgSkill] = []
var active_aura: GOSkillContinueEffect = null


# @orig_method: 0x007C8271 CComponentAddOnSkill::CComponentAddOnSkill
func _init(p_slot: int = 0) -> void:
	owner_slot = p_slot
	equipped_skills = []
	active_aura = GOSkillContinueEffect.new()


# @orig_method: 0x007C83DB CComponentAddOnSkill::EquipSkill
func equip_skill(skill: RpgSkill) -> void:
	if skill != null and not equipped_skills.has(skill):
		equipped_skills.append(skill)


func cast_slot(idx: int, caster: GOBomber, target: Variant = null) -> bool:
	if idx < 0 or idx >= equipped_skills.size():
		return false
	var ok: bool = equipped_skills[idx].cast(caster, target)
	if ok and caster != null:
		active_aura.start_continue(equipped_skills[idx].skill_id, caster.pos_x, caster.pos_y, equipped_skills[idx].duration_ticks)
	return ok


func step_all(caster: GOBomber = null) -> void:
	for sk: RpgSkill in equipped_skills:
		sk.step_skill()
	if active_aura != null and active_aura.is_valid:
		if caster != null:
			active_aura.set_pos(caster.pos_x, caster.pos_y)
		active_aura.step_continue()
