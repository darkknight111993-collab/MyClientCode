# @orig_class: CGONpcMiniGolemMon
# @status: done
class_name GONpcMiniGolemMon
extends GONpcObject


# @orig_method: 0x00764835 CGONpcMiniGolemMon::CGONpcMiniGolemMon
func _init(p_id: int = 11) -> void:
	super._init(p_id, "MiniGolem", 3, 2.1, false)
	collide_strategy = MiniGolemCollider.new()
	bind_template("Monster/MiniGolem", -1, [])


# @orig_method: 0x007648B5 CGONpcMiniGolemMon::SmashBox
func smash_box(grid: TileGrid, col: int, row: int) -> bool:
	if grid != null and grid.is_box_blocked(col, row):
		grid.destroy_box(col, row)
		return true
	return false
