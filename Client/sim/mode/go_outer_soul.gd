# @orig_class: CGOOuterSoul
# @c_ref: game_screen_matrix.md (CGOOuterSoul)
# @status: done
class_name GOOuterSoul
extends GameObject

var owner_slot: int = -1
var active: bool = false


func _init(p_owner_slot: int = -1) -> void:
	super._init()
	owner_slot = p_owner_slot
	active = false
