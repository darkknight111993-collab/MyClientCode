# @orig_class: CGOMonSeason2PlayerMissile
# @c_ref: ca_part1.c:sub_57B3D9 (L314001 ctor -> calls CGameObject::sub_58D298)
# @status: partial
class_name GOMonSeason2PlayerMissile
extends GameObject

var trail_ticks: int = 0
var _controller: MonSeason2PlayerMissile = null


# @orig_method: 0x0057B3D9 CGOMonSeason2PlayerMissile::CGOMonSeason2PlayerMissile
# NOTE: No standalone MonsterSeason2/PlayerMissileGO asset exists on Drive fx/, OT, or strings.txt.
func _init() -> void:
	super._init()
	trail_ticks = 0
	_controller = MonSeason2PlayerMissile.new()


func launch(p_slot: int, col: int, row: int, p_dir: int, p_damage: int = 2, p_range_cells: int = 8) -> void:
	_controller.launch(p_slot, col, row, p_dir, p_damage, p_range_cells)
	set_pos(_controller.pos_x, _controller.pos_y)
	set_valid(_controller.is_valid)
	sync_last_update_pos()
	set_state_and_reset(_controller.move_dir)


func step_with_trail(grid: TileGrid) -> bool:
	trail_ticks += 1
	var alive: bool = _controller.step_missile(grid)
	set_pos(_controller.pos_x, _controller.pos_y)
	set_valid(_controller.is_valid)
	return alive
