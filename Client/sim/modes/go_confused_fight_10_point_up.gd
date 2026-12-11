# @orig_class: CGOConfusedFight10PointUp
# @status: done
class_name GOConfusedFight10PointUp
extends GameObject

var points: int = 10
var remaining_ticks: int = 24


# @orig_method: 0x00575D51 CGOConfusedFight10PointUp::CGOConfusedFight10PointUp
func _init() -> void:
	points = 10
	remaining_ticks = 24
	set_draw_z_bias(960)
	bind_template("ConfusedFight/PointUp10", -1, [])


# @orig_method: 0x00576CA6 CGOConfusedFight10PointUp::PopupAt
func popup_at(x: int, y: int, p_points: int = 10, ttl_ticks: int = 24) -> void:
	points = p_points
	remaining_ticks = maxi(ttl_ticks, 1)
	set_pos(x, y)
	sync_last_update_pos()
	set_valid(true)
	set_state_and_reset(1)


func step_popup() -> bool:
	if not is_valid:
		return false
	set_pos(pos_x, pos_y - 1)
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
