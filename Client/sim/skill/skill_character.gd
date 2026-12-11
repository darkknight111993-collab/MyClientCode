# @orig_class: CSkillCharacter
# @status: done
class_name SkillCharacter
extends RefCounted

var char_id: int = 0
var sp_current: int = 100
var sp_max: int = 100
var skill_addon: ComponentAddOnSkill = null


# @orig_method: 0x00443A8D CSkillCharacter::CSkillCharacter
func _init(p_char_id: int = 0, p_slot: int = 0) -> void:
	char_id = p_char_id
	sp_current = 100
	sp_max = 100
	skill_addon = ComponentAddOnSkill.new(p_slot)


# @orig_method: 0x00447D36 CSkillCharacter::UseSkillWithSP
func use_skill_with_sp(skill_idx: int, sp_cost: int, caster: GOBomber, target: Variant = null) -> bool:
	if sp_current < sp_cost:
		return false
	if skill_addon.cast_slot(skill_idx, caster, target):
		sp_current = maxi(sp_current - sp_cost, 0)
		return true
	return false


func regen_sp(amount: int = 1) -> void:
	sp_current = mini(sp_current + maxi(amount, 0), sp_max)
