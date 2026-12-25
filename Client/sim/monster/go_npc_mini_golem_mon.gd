# @orig_class: CGONpcMiniGolemMon
# @c_ref: ca_part1.c:sub_764835 (L709585 ctor -> CGONpcAttackMon::sub_75AD93), sub_7648B5 (L709602 dtor -> sub_75BB54), sub_73F641 (CMiniGolemCollider)
# @status: partial
class_name GONpcMiniGolemMon
extends GONpcAttackMon

const MINI_GOLEM_SPRITE: String = "Game/RPG_MiniGolem" # Drive fx/ObjectTable


# @orig_method: 0x00764835 CGONpcMiniGolemMon::CGONpcMiniGolemMon
func _init(p_id: int = 11) -> void:
	super._init(p_id)
	monster_name = "MiniGolem"
	max_hp = 3
	hp = 3
	move_speed = 2.1
	pass_box = 1
	pass_bomb = 1
	register_collide_strategy(NpcCollideStrategyFactory.create_for_mini_golem_mon(self))
	bind_template(MINI_GOLEM_SPRITE, -1, [])


# TODO_VERIFY: exact box-smash helper (previously mis-anchored to dtor 0x007648B5).
func smash_box(grid: TileGrid, col: int, row: int) -> bool:
	if grid != null and grid.is_box_blocked(col, row):
		grid.destroy_box(col, row)
		return true
	return false
