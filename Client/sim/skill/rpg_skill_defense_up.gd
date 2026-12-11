# @orig_class: CRPGSkillDefenseUp
# @status: done
class_name RPGSkillDefenseUp
extends RpgSkill


# @orig_method: 0x007ED871 CRPGSkillDefenseUp::CRPGSkillDefenseUp
func _init() -> void:
	super._init(103, "DefenseUp", 150, 120)


# @orig_method: 0x007EDD18 CRPGSkillDefenseUp::ApplyDefense
func _on_cast(caster: GOBomber, _target: Variant) -> void:
	caster.buff_timers["shield"] = maxi(int(caster.buff_timers.get("shield", 0)), duration_ticks)
