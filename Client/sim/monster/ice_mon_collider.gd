# @orig_class: CIceMonCollider
# @status: done
class_name IceMonCollider
extends NpcCollideStrategy


# @orig_method: 0x0073F0D5 CIceMonCollider::CIceMonCollider
func _init() -> void:
	super._init(ACT_FREEZE_PLAYER, false, false)
