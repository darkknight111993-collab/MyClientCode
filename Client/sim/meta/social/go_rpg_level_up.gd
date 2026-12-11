# @orig_class: CGORPGLevelUp
# @status: done
class_name GORPGLevelUp
extends GameObject

var remaining_ticks: int = 0
var new_level: int = 1


# @orig_method: 0x00575A87 CGORPGLevelUp::CGORPGLevelUp
func _init() -> void:
	remaining_ticks = 0
	new_level = 1
	set_valid(false)


func trigger_at(x: int, y: int, p_level: int, ttl_ticks: int = 30) -> void:
	new_level = maxi(p_level, 1)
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
