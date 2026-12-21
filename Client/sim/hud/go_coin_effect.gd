# @orig_class: CGOCoinEffect
# @c_ref: game_screen_matrix.md (CGOCoinEffect — parabolic 24-tick trajectory)
# @status: done
class_name GOCoinEffect
extends GameObject

const PARABOLA_TOTAL_TICKS: int = 24
const PEAK_HEIGHT_PX: float = 36.0

var origin_pos: Vector2i = Vector2i.ZERO
var target_pos: Vector2i = Vector2i.ZERO
var tick_index: int = 0
var coin_value: int = 1


# @c_ref: CGOCoinEffect::StartParabola (24-tick parabolic arc)
func start_parabola(p_origin: Vector2i, p_target: Vector2i, p_value: int = 1) -> void:
	origin_pos = p_origin
	target_pos = p_target
	tick_index = 0
	coin_value = maxi(1, p_value)
	set_pos(p_origin.x, p_origin.y)
	set_valid(true)


func step_parabola() -> Vector2i:
	if not is_valid:
		return Vector2i(pos_x, pos_y)
	tick_index += 1
	var t: float = clampf(float(tick_index) / float(PARABOLA_TOTAL_TICKS), 0.0, 1.0)
	var x: int = int(round(lerpf(float(origin_pos.x), float(target_pos.x), t)))
	var linear_y: float = lerpf(float(origin_pos.y), float(target_pos.y), t)
	var arc_y: float = -4.0 * PEAK_HEIGHT_PX * t * (1.0 - t)
	var y: int = int(round(linear_y + arc_y))
	set_pos(x, y)
	if tick_index >= PARABOLA_TOTAL_TICKS:
		set_valid(false)
	return Vector2i(x, y)
