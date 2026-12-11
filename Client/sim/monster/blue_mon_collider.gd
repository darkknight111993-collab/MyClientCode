# @orig_class: CBlueMonCollider
# @status: done
class_name BlueMonCollider
extends NpcCollideStrategy


# @orig_method: 0x0073F061 CBlueMonCollider::CBlueMonCollider
func _init() -> void:
	super._init(ACT_TRAP_PLAYER, true, false)
