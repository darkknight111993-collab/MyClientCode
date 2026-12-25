# @orig_class: CMonSeason2PlayerMissile
# @c_ref: ca_part1.c:sub_57C955 (L315204 ctor -> base sub_6E1585 IEffectRegister, not CGameObject), sub_57C9FC (L315243 dtor)
# @status: partial
class_name MonSeason2PlayerMissile
extends IEffectRegister

var pos_x: int = 0
var pos_y: int = 0
var is_valid: bool = false
var draw_z_bias: int = 60
var owner_slot: int = 0
var move_dir: int = GOBomberBase.DIR_RIGHT
var speed_px: int = 10
var damage: int = 2
var remaining_px: int = 320


# @orig_method: 0x0057C955 CMonSeason2PlayerMissile::CMonSeason2PlayerMissile
# @c_ref: ca_part1.c:sub_57C955 (L315204); dtor is sub_57C9FC (L315243).
# NOTE: No standalone MonsterSeason2/PlayerMissile asset exists on Drive fx/, OT, or strings.txt.
func _init() -> void:
	pos_x = 0
	pos_y = 0
	is_valid = false
	draw_z_bias = 60
	owner_slot = 0
	move_dir = GOBomberBase.DIR_RIGHT
	speed_px = 10
	damage = 2
	remaining_px = 320


func set_pos(p_x: int, p_y: int) -> void:
	pos_x = p_x
	pos_y = p_y


func set_valid(p_valid: bool) -> void:
	is_valid = p_valid


# TODO_VERIFY: exact launch helper (previously mis-anchored to ctor 0x0057C955).
func launch(p_slot: int, col: int, row: int, p_dir: int, p_damage: int = 2, p_range_cells: int = 8) -> void:
	owner_slot = p_slot
	move_dir = clampi(p_dir, 0, 3)
	damage = maxi(p_damage, 1)
	remaining_px = maxi(p_range_cells, 1) * TileGrid.TILE_SIZE
	var anchor: Vector2i = TileGrid.grid_to_pixel_anchor(col, row)
	set_pos(anchor.x, anchor.y)
	set_valid(true)


func get_cell() -> Vector2i:
	return TileGrid.pixel_to_grid(pos_x, pos_y)


func step_missile(grid: TileGrid) -> bool:
	if not is_valid:
		return false
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[move_dir]
	set_pos(pos_x + delta.x * speed_px, pos_y + delta.y * speed_px)
	remaining_px -= speed_px
	var c: Vector2i = get_cell()
	if remaining_px <= 0 or grid == null or not grid.is_in_bounds(c.x, c.y) or grid.is_solid_blocked(c.x, c.y):
		set_valid(false)
		return false
	return true
