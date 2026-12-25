# @orig_class: CMon2PetComponentUI
# @c_ref: ca_part1.c:sub_523578 (L240184-240198 ctor), sub_524FA6 (L241726-241744, case 1)
# @status: partial
class_name Mon2PetComponentUI
extends IMon2ResultUI

var pet_id: int = 0              # this[6] = a2
var pet_state: int = 0           # this[7] = 0
var is_single_slot: bool = false # this[8] = a3 (v104[2] <= 1u)


# @orig_method: 0x00523578 CMon2PetComponentUI::CMon2PetComponentUI
func _init(p_pet_id: int = 0, p_is_single_slot: bool = false) -> void:
	super._init("pet")
	pet_id = p_pet_id
	pet_state = 0
	is_single_slot = p_is_single_slot


func update_from_result(result_data: Dictionary) -> void:
	pet_id = int(result_data.get("pet_id", pet_id))
	is_single_slot = bool(result_data.get("is_single_slot", is_single_slot))
	numeric_value = pet_id
