# @orig_class: CGODart
# @status: done
class_name GODart
extends GameObject

var owner_slot: int = -1
var move_dir: int = GOBomberBase.DIR_RIGHT
var speed_px: int = 12
var remaining_range_px: int = 280


# @orig_method: 0x0057EBA8 CGODart::CGODart
func _init() -> void:
	owner_slot = -1
	move_dir = GOBomberBase.DIR_RIGHT
	speed_px = 12
	remaining_range_px = 280
	set_draw_z_bias(50)
	bind_template("Item/Dart", -1, [])


# @orig_method: 0x0057EBDB CGODart::Launch
func launch(p_owner: int, start_col: int, start_row: int, p_dir: int, p_range_cells: int = 7) -> void:
	owner_slot = p_owner
	move_dir = clampi(p_dir, 0, 3)
	remaining_range_px = maxi(p_range_cells, 1) * TileGrid.TILE_SIZE
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(start_col, start_row)
	set_pos(anchor.x, anchor.y)
	sync_last_update_pos()
	set_valid(true)
	set_state_and_reset(move_dir)


func step_dart(grid: TileGrid) -> Vector2i:
	if not is_valid:
		return Vector2i(-1, -1)
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[move_dir]
	set_pos(pos_x + delta.x * speed_px, pos_y + delta.y * speed_px)
	remaining_range_px -= speed_px
	var cell: Vector2i = TileGrid.pixel_to_grid(pos_x, pos_y)
	if remaining_range_px <= 0 or grid == null or not grid.is_in_bounds(cell.x, cell.y):
		set_valid(false)
		return Vector2i(-1, -1)
	if grid.is_static_blocked(cell.x, cell.y) or grid.is_box_blocked(cell.x, cell.y):
		set_valid(false)
		return cell
	return cell
