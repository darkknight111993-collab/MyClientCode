# @orig_class: CWriggleCollider
# @status: done
class_name WriggleCollider
extends NpcCollideStrategy


# @orig_method: 0x0073F78B CWriggleCollider::CWriggleCollider
func _init() -> void:
	super._init(ACT_TRAP_PLAYER, true, false)
