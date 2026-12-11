# @orig_class: CGOFootprint
# @status: done
class_name GOFootprint
extends GameObject

var facing_dir: int = GOBomberBase.DIR_DOWN
var remaining_ticks: int = 20
var max_ticks: int = 20


# @orig_method: 0x0057EE9E CGOFootprint::CGOFootprint
func _init() -> void:
	facing_dir = GOBomberBase.DIR_DOWN
	remaining_ticks = 20
	max_ticks = 20
	set_draw_z_bias(-20)
	bind_template("Effect/Footprint", -1, [])


# @orig_method: 0x00589D18 CGOFootprint::Stamp
func stamp(x: int, y: int, p_dir: int, ttl_ticks: int = 20) -> void:
	facing_dir = clampi(p_dir, 0, 3)
	max_ticks = maxi(ttl_ticks, 1)
	remaining_ticks = max_ticks
	set_pos(x, y)
	sync_last_update_pos()
	set_valid(true)
	set_state_and_reset(facing_dir)


func step_footprint() -> bool:
	if not is_valid:
		return false
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid


func get_alpha() -> float:
	return clampf(float(remaining_ticks) / float(maxi(max_ticks, 1)), 0.0, 1.0)
