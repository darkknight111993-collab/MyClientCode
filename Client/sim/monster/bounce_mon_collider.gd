# @orig_class: CBounceMonCollider
# @status: done
class_name BounceMonCollider
extends NpcCollideStrategy


# @orig_method: 0x0073F484 CBounceMonCollider::CBounceMonCollider
func _init() -> void:
	super._init(ACT_BOUNCE_REVERSE, false, true)
