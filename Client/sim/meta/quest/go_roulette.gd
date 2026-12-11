# @orig_class: CGORoulette
# @status: done
class_name GORoulette
extends GameObject

var segments: Array[int] = [100, 200, 300, 500, 1000]
var spinning: bool = false
var spin_ticks_left: int = 0
var landed_index: int = 0
var rng_state: int = 9001


# @orig_method: 0x004526F2 CGORoulette::CGORoulette
func _init() -> void:
	segments = [100, 200, 300, 500, 1000]
	spinning = false
	spin_ticks_left = 0
	landed_index = 0
	rng_state = 9001
	set_valid(true)


func start_spin(ticks: int = 10) -> void:
	spinning = true
	spin_ticks_left = maxi(ticks, 1)
	rng_state = (rng_state * 1103515245 + 12345) & 0x7FFFFFFF
	landed_index = rng_state % segments.size()


func step_spin() -> int:
	if not spinning:
		return 0
	spin_ticks_left -= 1
	if spin_ticks_left <= 0:
		spinning = false
		return segments[landed_index]
	return 0
