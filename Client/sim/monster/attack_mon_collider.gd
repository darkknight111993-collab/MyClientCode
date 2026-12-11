# @orig_class: CAttackMonCollider
# @status: done
class_name AttackMonCollider
extends NpcCollideStrategy


# @orig_method: 0x0073EFCD CAttackMonCollider::CAttackMonCollider
func _init() -> void:
	super._init(ACT_KILL_PLAYER, false, false)
