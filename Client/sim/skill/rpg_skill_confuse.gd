# @orig_class: CRPGSkillConfuse
# @status: done
class_name RPGSkillConfuse
extends RpgSkill


# @orig_method: 0x007ED8E7 CRPGSkillConfuse::CRPGSkillConfuse
func _init() -> void:
	super._init(102, "Confuse", 120, 90)


# @orig_method: 0x007EDDDA CRPGSkillConfuse::ApplyConfuse
func _on_cast(_caster: GOBomber, target: Variant) -> void:
	if target is GOBomber:
		(target as GOBomber).buff_timers["reverse_curse"] = duration_ticks
