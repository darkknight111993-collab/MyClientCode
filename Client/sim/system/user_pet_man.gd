# @orig_class: CUserPetMan
# @status: done
class_name UserPetMan
extends UserPetTable

var active_pet_id: int = -1


# @orig_method: 0x009640BE CUserPetMan::CUserPetMan
func _init() -> void:
	super._init()
	active_pet_id = -1


# @orig_method: 0x009640E9 CUserPetMan::~CUserPetMan
func dispose() -> void:
	active_pet_id = -1
	super.dispose()


func equip_pet(pet_id: int) -> bool:
	if not pets_by_id.has(pet_id):
		return false
	active_pet_id = pet_id
	return true
