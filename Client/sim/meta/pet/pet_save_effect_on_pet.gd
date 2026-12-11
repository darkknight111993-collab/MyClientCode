# @orig_class: CPetSaveEffectOnPet
# @status: done
class_name PetSaveEffectOnPet
extends GameObject

var pet_id: int = -1
var remaining_ticks: int = 0


# @orig_method: 0x0095D402 CPetSaveEffectOnPet::CPetSaveEffectOnPet
func _init() -> void:
	pet_id = -1
	remaining_ticks = 0
	set_valid(false)


# @orig_method: 0x01557802 CPetSaveEffectOnPet::Trigger
func trigger_on_pet(p_pet_id: int, x: int, y: int, ttl_ticks: int = 24) -> void:
	pet_id = p_pet_id
	remaining_ticks = maxi(ttl_ticks, 1)
	set_pos(x, y)
	set_valid(true)


func step_effect() -> bool:
	if not is_valid:
		return false
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
		return false
	return true
