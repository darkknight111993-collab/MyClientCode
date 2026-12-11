# @orig_class: CUserPetTable
# @status: done
class_name UserPetTable
extends RefCounted

var object_category: int = AssetEnums.EObjectCategory.OBJ_PET
var pets_by_id: Dictionary = {}


# @orig_method: 0x009CF4FB CUserPetTable::CUserPetTable
func _init() -> void:
	pets_by_id = {}


# @orig_method: 0x009CF3E1 CUserPetTable::~CUserPetTable
func dispose() -> void:
	pets_by_id.clear()


func put_pet(pet_id: int, pet_data: Dictionary) -> void:
	pets_by_id[pet_id] = pet_data.duplicate(true)


func get_pet(pet_id: int) -> Dictionary:
	return pets_by_id.get(pet_id, {})
