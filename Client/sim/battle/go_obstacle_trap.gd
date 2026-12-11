# @orig_class: CGOObstacleTrap
# @status: done
class_name GOObstacleTrap
extends GameObject

var grid_col: int = 0
var grid_row: int = 0
var orientation_vertical: bool = false
var armed: bool = true
var cooldown_ticks: int = 0


# @orig_method: 0x0057EDBF CGOObstacleTrap::CGOObstacleTrap
func _init() -> void:
	grid_col = 0
	grid_row = 0
	orientation_vertical = false
	armed = true
	cooldown_ticks = 0
	bind_template("Obstacle/Trap", -1, [])


# @orig_method: 0x0057EDF9 CGOObstacleTrap::PlaceAt
func place_at(col: int, row: int) -> void:
	grid_col = col
	grid_row = row
	armed = true
	cooldown_ticks = 0
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	sync_last_update_pos()
	set_valid(true)


func step_trap() -> void:
	if not is_valid:
		return
	if cooldown_ticks > 0:
		cooldown_ticks -= 1
		if cooldown_ticks == 0:
			armed = true


func check_trigger(bomber: GOBomber) -> bool:
	if not is_valid or not armed or bomber == null or bomber.is_dead or bomber.is_trapped:
		return false
	var c: Vector2i = bomber.get_grid_cell()
	if c.x == grid_col and c.y == grid_row:
		armed = false
		cooldown_ticks = 90
		set_state_and_reset(1)
		return true
	return false
