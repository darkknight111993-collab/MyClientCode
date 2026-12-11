# @orig_class: CRpgSkill
# @status: done
class_name RpgSkill
extends RefCounted

var skill_id: int = 0
var skill_name: String = ""
var cooldown_ticks: int = 90
var cooldown_remaining: int = 0
var duration_ticks: int = 60
var active_remaining: int = 0
var skill_level: int = 1


# @orig_method: 0x007ECE3C CRpgSkill::CRpgSkill
func _init(p_id: int = 0, p_name: String = "", p_cooldown: int = 90, p_duration: int = 60) -> void:
	skill_id = p_id
	skill_name = p_name
	cooldown_ticks = maxi(p_cooldown, 1)
	cooldown_remaining = 0
	duration_ticks = maxi(p_duration, 1)
	active_remaining = 0
	skill_level = 1


func can_cast() -> bool:
	return cooldown_remaining <= 0


# @orig_method: 0x007ED0F2 CRpgSkill::Cast
func cast(caster: GOBomber, target: Variant = null) -> bool:
	if not can_cast() or caster == null or caster.is_dead:
		return false
	cooldown_remaining = cooldown_ticks
	active_remaining = duration_ticks
	_on_cast(caster, target)
	return true


func _on_cast(_caster: GOBomber, _target: Variant) -> void:
	pass


func step_skill() -> void:
	if cooldown_remaining > 0:
		cooldown_remaining -= 1
	if active_remaining > 0:
		active_remaining -= 1
