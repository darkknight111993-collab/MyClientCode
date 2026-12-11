# @orig_class: CGONpcMonSeason2FireMon
# @status: done
class_name GONpcMonSeason2FireMon
extends GONpcObject

var fire_range: int = 3


# @orig_method: 0x007D9A80 CGONpcMonSeason2FireMon::CGONpcMonSeason2FireMon
func _init(p_id: int = 21) -> void:
	super._init(p_id, "MonS2Fire", 4, 2.2, false)
	fire_range = 3
	collide_strategy = AttackMonCollider.new()
	bind_template("MonsterSeason2/FireMon", -1, [])


# @orig_method: 0x007D9F79 CGONpcMonSeason2FireMon::CastFireLine
func cast_fire_line(dir: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if skill_cooldown_ticks > 0:
		return cells
	skill_cooldown_ticks = 50
	var c: Vector2i = get_grid_cell()
	var delta: Vector2i = GOBomb.BOMB_DIR_DELTAS[clampi(dir, 0, 3)]
	for s in range(1, fire_range + 1):
		cells.append(Vector2i(c.x + delta.x * s, c.y + delta.y * s))
	return cells
