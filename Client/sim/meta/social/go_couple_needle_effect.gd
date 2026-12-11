# @orig_class: CGOCoupleNeedleEffect
# @status: done
class_name GOCoupleNeedleEffect
extends GameObject

var remaining_ticks: int = 0


# @orig_method: 0x005803C0 CGOCoupleNeedleEffect::CGOCoupleNeedleEffect
func _init() -> void:
	remaining_ticks = 0
	set_valid(false)


func trigger_at(x: int, y: int, ttl_ticks: int = 18) -> void:
	set_pos(x, y)
	remaining_ticks = maxi(ttl_ticks, 1)
	set_valid(true)


func step_effect() -> bool:
	if not is_valid:
		return false
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
		return false
	return true
