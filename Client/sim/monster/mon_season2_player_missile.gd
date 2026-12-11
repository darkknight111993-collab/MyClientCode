# @orig_class: CMonSeason2PlayerMissile
# @status: done
class_name MonSeason2PlayerMissile
extends GameObject

var owner_slot: int = 0
var move_dir: int = GOBomberBase.DIR_RIGHT
var speed_px: int = 10
var damage: int = 2
var remaining_px: int = 320


# @orig_method: 0x0057C9FC CMonSeason2PlayerMissile::CMonSeason2PlayerMissile
func _init() -> void:
	owner_slot = 0
	move_dir = GOBomberBase.DIR_RIGHT
	speed_px = 10
	damage = 2
	remaining_px = 320
	set_draw_z_bias(60)
	bind_template("MonsterSeason2/PlayerMissile", -1, [])


# @orig_method: 0x0057C955 CMonSeason2PlayerMissile::Launch
func launch(p_slot: int, col: int, row: int, p_dir: int, p_damage: int = 2, p_range_cells: int = 8) -> void:
	owner_slot = p_slot
	move_dir = clampi(p_dir, 0, 3)
	damage = maxi(p_damage, 1)
	remaining_px = maxi(p_range_cells, 1) * TileGrid.TILE_SIZE
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	sync_last_update_pos()
	set_valid(true)
	set_state_and_reset(move_dir)


func get_cell() -> Vector2i:
	return TileGrid.pixel_to_grid(pos_x, pos_y)


func step_missile(grid: TileGrid) -> bool:
	if not is_valid:
		return false
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[move_dir]
	set_pos(pos_x + delta.x * speed_px, pos_y + delta.y * speed_px)
	remaining_px -= speed_px
	var c: Vector2i = get_cell()
	if remaining_px <= 0 or grid == null or not grid.is_in_bounds(c.x, c.y) or grid.is_static_blocked(c.x, c.y):
		set_valid(false)
		return false
	return true
