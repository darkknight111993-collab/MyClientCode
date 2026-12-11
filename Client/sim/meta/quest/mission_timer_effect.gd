# @orig_class: CMissionTimerEffect
# @status: done
class_name MissionTimerEffect
extends GameObject

var remaining_ms: int = 0
var urgent_mode: bool = false


# @orig_method: 0x0071E45F CMissionTimerEffect::CMissionTimerEffect
func _init() -> void:
	remaining_ms = 0
	urgent_mode = false
	set_valid(false)


func start_timer(duration_ms: int) -> void:
	remaining_ms = maxi(duration_ms, 0)
	urgent_mode = remaining_ms <= 10000
	set_valid(remaining_ms > 0)


func step_ms(delta_ms: int) -> bool:
	if not is_valid:
		return false
	remaining_ms = maxi(remaining_ms - maxi(delta_ms, 0), 0)
	urgent_mode = remaining_ms <= 10000
	if remaining_ms <= 0:
		set_valid(false)
		return false
	return true
