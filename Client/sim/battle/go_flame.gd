# @orig_class: CGOFlame
# @status: done
class_name GOFlame
extends GameObject

var grid_col: int = 0
var grid_row: int = 0
var flame_dir: int = -1
var is_end: bool = false
var is_center: bool = false
var remaining_ticks: int = 20
var bomb_deco_id: int = 0


# @orig_method: 0x005ACC2D CGOFlame::CGOFlame
func _init() -> void:
	grid_col = 0
	grid_row = 0
	flame_dir = -1
	is_end = false
	is_center = false
	remaining_ticks = 20
	bomb_deco_id = 0
	do_not_repeat_flag = 1
	set_draw_z_bias(25)
	bind_template("Flame/Flame", -1, [])


# @orig_method: 0x005ACBD7 CGOFlame::SpawnFlame
func spawn_flame(col: int, row: int, dir: int, p_is_end: bool, p_is_center: bool, ttl_ticks: int = 20) -> void:
	grid_col = col
	grid_row = row
	flame_dir = dir
	is_end = p_is_end
	is_center = p_is_center
	remaining_ticks = maxi(ttl_ticks, 1)
	do_not_repeat_flag = 1
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	sync_last_update_pos()
	set_valid(true)
	# objecttable.json Flame/Flame states: 0..14=FireC01..10, 15..29=FireL01..10, 30..44=FireU01..10, 45..59=FireR01..10, 60..74=FireD01..10
	var base_state: int = 15 * (1 + clampi(dir, 0, 3))
	var flame_state: int = 0 if is_center else (base_state if is_end else (base_state + 1))
	set_state_and_reset(flame_state)


func step_flame() -> bool:
	if not is_valid:
		return false
	step_anim()
	remaining_ticks -= 1
	if remaining_ticks <= 0:
		set_valid(false)
	return is_valid
