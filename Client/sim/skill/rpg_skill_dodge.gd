# @orig_class: CRPGSkillDodge
# @status: done
class_name RPGSkillDodge
extends RpgSkill


# @orig_method: 0x007ED836 CRPGSkillDodge::CRPGSkillDodge
func _init() -> void:
	super._init(104, "Dodge", 75, 25)


# @orig_method: 0x007EDCBB CRPGSkillDodge::ApplyDodge
func _on_cast(caster: GOBomber, _target: Variant) -> void:
	caster.invuln_timer = maxi(caster.invuln_timer, duration_ticks)
