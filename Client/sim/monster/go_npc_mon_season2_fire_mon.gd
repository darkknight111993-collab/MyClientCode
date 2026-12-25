# @orig_class: CGONpcMonSeason2FireMon
# @c_ref: ca_part1.c:sub_7D9F79 (L815337 ctor -> CGONpcAttackMon::sub_75AD93), sub_7D9A80 (L814983 dtor -> sub_75BB54)
# @status: partial
class_name GONpcMonSeason2FireMon
extends GONpcAttackMon

var fire_range: int = 3


# @orig_method: 0x007D9F79 CGONpcMonSeason2FireMon::CGONpcMonSeason2FireMon
# @c_ref: ca_part1.c:sub_7D9F79 (L815337); dtor is sub_7D9A80 (L814983).
# NOTE: No standalone MonsterSeason2/FireMon asset exists on Drive fx/, OT, or strings.txt.
func _init(p_id: int = 21) -> void:
	super._init(p_id)
	monster_name = "MonS2Fire"
	max_hp = 4
	hp = 4
	move_speed = 2.2
	fire_range = 3
	collide_strategy = AttackMonCollider.new()


# TODO_VERIFY: exact fire line helper (previously mis-anchored to ctor 0x007D9F79).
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
