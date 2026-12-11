# @orig_class: CPetSaveEffectOnOwner
# @status: done
class_name PetSaveEffectOnOwner
extends GameObject

var target_slot: int = -1
var remaining_ticks: int = 0


# @orig_method: 0x0095D11F CPetSaveEffectOnOwner::CPetSaveEffectOnOwner
func _init() -> void:
	target_slot = -1
	remaining_ticks = 0
	set_valid(false)


# @orig_method: 0x01557557 CPetSaveEffectOnOwner::Trigger
func trigger_on_owner(slot: int, x: int, y: int, ttl_ticks: int = 24) -> void:
	target_slot = slot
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
