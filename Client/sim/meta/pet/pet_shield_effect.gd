# @orig_class: CPetShieldEffect
# @status: done
class_name PetShieldEffect
extends GameObject

var remaining_ticks: int = 0
var absorbed_hits: int = 0


# @orig_method: 0x0095D1B6 CPetShieldEffect::CPetShieldEffect
func _init() -> void:
	remaining_ticks = 0
	absorbed_hits = 0
	set_valid(false)


# @orig_method: 0x015575B6 CPetShieldEffect::Activate
func activate_shield(x: int, y: int, duration_ticks: int = 90) -> void:
	remaining_ticks = maxi(duration_ticks, 1)
	absorbed_hits = 0
	set_pos(x, y)
	set_valid(true)


func step_effect(x: int, y: int) -> bool:
	if not is_valid:
		return false
	set_pos(x, y)
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
		return false
	return true
