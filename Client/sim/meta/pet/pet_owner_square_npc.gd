# @orig_class: CPetOwnerSquareNpc
# @c_ref: game_screen_matrix.md (CPetOwnerSquareNpc)
# @status: done
class_name PetOwnerSquareNpc
extends RefCounted

var owner_npc_id: int = -1
var pet: GOPet = null


func _init(p_npc_id: int = -1) -> void:
	owner_npc_id = p_npc_id
	pet = null
