# @orig_class: CGOObstacleGum
# @status: done
class_name GOObstacleGum
extends GameObject

var grid_col: int = 0
var grid_row: int = 0
var slow_ticks: int = 60
var remaining_uses: int = 3


# @orig_method: 0x0057ECF6 CGOObstacleGum::CGOObstacleGum
func _init() -> void:
	grid_col = 0
	grid_row = 0
	slow_ticks = 60
	remaining_uses = 3
	bind_template("Obstacle/Gum", -1, [])


# @orig_method: 0x0057ED29 CGOObstacleGum::PlaceAt
func place_at(col: int, row: int, uses: int = 3) -> void:
	grid_col = col
	grid_row = row
	remaining_uses = maxi(uses, 1)
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	sync_last_update_pos()
	set_valid(true)


func trigger_on_bomber(bomber: GOBomber) -> bool:
	if not is_valid or bomber == null or bomber.is_dead:
		return false
	var c: Vector2i = bomber.get_grid_cell()
	if c.x != grid_col or c.y != grid_row:
		return false
	bomber.buff_timers["gum_slow"] = slow_ticks
	remaining_uses -= 1
	if remaining_uses <= 0:
		set_valid(false)
	return true
