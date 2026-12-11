# @orig_class: CGOFlame
# @status: done
class_name GOFlame
extends GameObject

var grid_col: int = 0
var grid_row: int = 0
var flame_dir: int = -1
var is_end: bool = false
var is_center: bool = false
var remaining_ticks: int = 14
var bomb_deco_id: int = 0


# @orig_method: 0x005ACC2D CGOFlame::CGOFlame
func _init() -> void:
	grid_col = 0
	grid_row = 0
	flame_dir = -1
	is_end = false
	is_center = false
	remaining_ticks = 14
	bomb_deco_id = 0
	set_draw_z_bias(25)
	bind_template("Flame/Flame", -1, [])


# @orig_method: 0x005ACBD7 CGOFlame::SpawnFlame
func spawn_flame(col: int, row: int, dir: int, p_is_end: bool, p_is_center: bool, ttl_ticks: int = 14) -> void:
	grid_col = col
	grid_row = row
	flame_dir = dir
	is_end = p_is_end
	is_center = p_is_center
	remaining_ticks = maxi(ttl_ticks, 1)
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	sync_last_update_pos()
	set_valid(true)
	# objecttable.json Flame/Flame states: 0=FireC01, 15=FireL01, 30=FireU01, 45=FireR01, 60=FireD01
	var flame_state: int = 0 if is_center else (15 * (1 + clampi(dir, 0, 3)))
	set_state_and_reset(flame_state)


func step_flame() -> bool:
	if not is_valid:
		return false
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
