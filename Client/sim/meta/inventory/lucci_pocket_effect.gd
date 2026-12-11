# @orig_class: CLucciPocketEffect
# @status: done
class_name LucciPocketEffect
extends GameObject

var glow_ticks: int = 0
var last_received_amount: int = 0


# @orig_method: 0x00580032 CLucciPocketEffect::CLucciPocketEffect
func _init() -> void:
	glow_ticks = 0
	last_received_amount = 0
	set_valid(false)


func pulse(amount: int, ticks: int = 15) -> void:
	last_received_amount = maxi(amount, 0)
	glow_ticks = maxi(ticks, 1)
	set_valid(true)


func step_effect() -> bool:
	if not is_valid:
		return false
	glow_ticks -= 1
	if glow_ticks <= 0:
		set_valid(false)
		return false
	return true
