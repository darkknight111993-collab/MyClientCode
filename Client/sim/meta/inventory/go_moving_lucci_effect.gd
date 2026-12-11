# @orig_class: CGOMovingLucciEffect
# @status: done
class_name GOMovingLucciEffect
extends GameObject

var start_x: int = 0
var start_y: int = 0
var target_x: int = 0
var target_y: int = 0
var lucci_amount: int = 0
var elapsed_ticks: int = 0
var duration_ticks: int = 20


# @orig_method: 0x00581AFC CGOMovingLucciEffect::CGOMovingLucciEffect
func _init() -> void:
	start_x = 0
	start_y = 0
	target_x = 0
	target_y = 0
	lucci_amount = 0
	elapsed_ticks = 0
	duration_ticks = 20
	set_valid(false)


func launch(sx: int, sy: int, tx: int, ty: int, amount: int, ticks: int = 20) -> void:
	start_x = sx
	start_y = sy
	target_x = tx
	target_y = ty
	lucci_amount = maxi(amount, 0)
	elapsed_ticks = 0
	duration_ticks = maxi(ticks, 1)
	set_pos(sx, sy)
	set_valid(true)


func step_effect() -> bool:
	if not is_valid:
		return false
	elapsed_ticks += 1
	var t: float = clampf(float(elapsed_ticks) / float(duration_ticks), 0.0, 1.0)
	set_pos(int(lerpf(float(start_x), float(target_x), t)), int(lerpf(float(start_y), float(target_y), t)))
	if elapsed_ticks >= duration_ticks:
		set_valid(false)
		return false
	return true
