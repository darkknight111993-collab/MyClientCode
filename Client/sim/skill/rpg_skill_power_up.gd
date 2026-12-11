# @orig_class: CRPGSkillPowerUp
# @status: done
class_name RPGSkillPowerUp
extends RpgSkill

var bonus_power: int = 2


# @orig_method: 0x007ED8AC CRPGSkillPowerUp::CRPGSkillPowerUp
func _init() -> void:
	super._init(105, "PowerUp", 120, 150)
	bonus_power = 2


# @orig_method: 0x007EDD79 CRPGSkillPowerUp::ApplyPowerUp
func _on_cast(caster: GOBomber, _target: Variant) -> void:
	caster.buff_timers["power_up"] = duration_ticks
