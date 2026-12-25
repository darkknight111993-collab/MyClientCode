# @orig_class: CGONpcRobotMon
# @c_ref: ca_part1.c:sub_765A67 (L710615 ctor -> CGONpcAttackMon::sub_75AD93), sub_765AD3 (L710631 dtor -> sub_75BB54)
# @status: partial
class_name GONpcRobotMon
extends GONpcAttackMon

var missiles_fired: int = 0


# @orig_method: 0x00765A67 CGONpcRobotMon::CGONpcRobotMon
# NOTE: No standalone Monster/RobotMon asset exists on Drive fx/, OT, or strings.txt.
func _init(p_id: int = 13) -> void:
	super._init(p_id)
	monster_name = "RobotMon"
	max_hp = 4
	hp = 4
	move_speed = 1.9
	missiles_fired = 0
	collide_strategy = AttackMonCollider.new()


# TODO_VERIFY: exact missile helper (previously mis-anchored to dtor 0x00765AD3).
func fire_missile(dir: int) -> MonSeason2NpcMissile:
	if skill_cooldown_ticks > 0:
		return null
	skill_cooldown_ticks = 45
	missiles_fired += 1
	var c: Vector2i = get_grid_cell()
	var m: MonSeason2NpcMissile = MonSeason2NpcMissile.new()
	m.launch(c.x, c.y, dir, 1)
	return m
