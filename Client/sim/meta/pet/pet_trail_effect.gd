# @orig_class: CPetTrailEffect
# @status: done
class_name PetTrailEffect
extends GameObject

var remaining_ticks: int = 0
var trail_alpha: int = 255


# @orig_method: 0x0095D07A CPetTrailEffect::CPetTrailEffect
func _init() -> void:
	remaining_ticks = 0
	trail_alpha = 255
	set_valid(false)


# @orig_method: 0x0095D0B8 CPetTrailEffect::Spawn
func spawn_trail(x: int, y: int, ttl_ticks: int = 12) -> void:
	set_pos(x, y)
	remaining_ticks = maxi(ttl_ticks, 1)
	trail_alpha = 255
	set_valid(true)


func step_effect() -> bool:
	if not is_valid:
		return false
	remaining_ticks -= 1
	trail_alpha = clampi(trail_alpha - 20, 0, 255)
	if remaining_ticks <= 0:
		set_valid(false)
		return false
	return true
