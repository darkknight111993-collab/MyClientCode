# @orig_class: CGOObstacleLaser
# @status: done
class_name GOObstacleLaser
extends GameObject

var grid_col: int = 0
var grid_row: int = 0
var beam_dir: int = GOBomberBase.DIR_RIGHT
var beam_length: int = 5
var cycle_ticks: int = 90
var active_window_ticks: int = 25
var timer_ticks: int = 0
var is_firing: bool = false


# @orig_method: 0x00580B5E CGOObstacleLaser::CGOObstacleLaser
func _init() -> void:
	grid_col = 0
	grid_row = 0
	beam_dir = GOBomberBase.DIR_RIGHT
	beam_length = 5
	cycle_ticks = 90
	active_window_ticks = 25
	timer_ticks = 0
	is_firing = false
	bind_template("Obstacle/Laser", -1, [])


# @orig_method: 0x00580B91 CGOObstacleLaser::Configure
func configure(col: int, row: int, p_dir: int, p_length: int = 5, p_cycle: int = 90, p_active: int = 25) -> void:
	grid_col = col
	grid_row = row
	beam_dir = clampi(p_dir, 0, 3)
	beam_length = maxi(p_length, 1)
	cycle_ticks = maxi(p_cycle, 10)
	active_window_ticks = clampi(p_active, 1, cycle_ticks)
	timer_ticks = 0
	is_firing = false
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	sync_last_update_pos()
	set_valid(true)


func step_laser() -> bool:
	if not is_valid:
		return false
	timer_ticks = (timer_ticks + 1) % cycle_ticks
	is_firing = timer_ticks < active_window_ticks
	set_state(1 if is_firing else 0)
	return is_firing


func get_beam_cells(grid: TileGrid = null) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if not is_valid or not is_firing:
		return cells
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[beam_dir]
	for s in range(1, beam_length + 1):
		var nc: int = grid_col + delta.x * s
		var nr: int = grid_row + delta.y * s
		if grid != null and (not grid.is_in_bounds(nc, nr) or grid.is_static_blocked(nc, nr)):
			break
		cells.append(Vector2i(nc, nr))
		if grid != null and grid.is_box_blocked(nc, nr):
			break
	return cells
