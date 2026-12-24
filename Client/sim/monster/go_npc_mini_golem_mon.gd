# @orig_class: CGONpcMiniGolemMon
# @c_ref: ca_part1.c:sub_764835 (ctor -> CGONpcBasicMon), sub_73F641 (CMiniGolemCollider)
# @status: done
class_name GONpcMiniGolemMon
extends GONpcBasicMon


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
	bind_template("Monster/MiniGolem", -1, [])


# @orig_method: 0x007648B5 CGONpcMiniGolemMon::SmashBox
func smash_box(grid: TileGrid, col: int, row: int) -> bool:
	if grid != null and grid.is_box_blocked(col, row):
		grid.destroy_box(col, row)
		return true
	return false
