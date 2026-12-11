# @orig_class: CMiniGolemCollider
# @status: done
class_name MiniGolemCollider
extends NpcCollideStrategy


# @orig_method: 0x0073F641 CMiniGolemCollider::CMiniGolemCollider
func _init() -> void:
	super._init(ACT_KILL_PLAYER, true, true)
