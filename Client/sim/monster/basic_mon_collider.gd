# @orig_class: CBasicMonCollider
# @status: done
class_name BasicMonCollider
extends NpcCollideStrategy


# @orig_method: 0x0073FA2C CBasicMonCollider::CBasicMonCollider
func _init() -> void:
	super._init(ACT_TRAP_PLAYER, false, false)
