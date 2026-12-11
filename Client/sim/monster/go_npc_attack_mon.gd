# @orig_class: CGONpcAttackMon
# @status: done
class_name GONpcAttackMon
extends GONpcObject

var charge_bonus: float = 1.5


# @orig_method: 0x0075AD93 CGONpcAttackMon::CGONpcAttackMon
func _init(p_id: int = 2) -> void:
	super._init(p_id, "AttackMon", 2, 2.6, false)
	charge_bonus = 1.5
	collide_strategy = AttackMonCollider.new()
	bind_template("Monster/AttackMon", -1, [])


# @orig_method: 0x0075BB54 CGONpcAttackMon::TriggerCharge
func trigger_charge() -> void:
	if skill_cooldown_ticks <= 0:
		move_speed += charge_bonus
		skill_cooldown_ticks = 90
