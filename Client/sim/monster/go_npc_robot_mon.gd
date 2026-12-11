# @orig_class: CGONpcRobotMon
# @status: done
class_name GONpcRobotMon
extends GONpcObject

var missiles_fired: int = 0


# @orig_method: 0x00765A67 CGONpcRobotMon::CGONpcRobotMon
func _init(p_id: int = 13) -> void:
	super._init(p_id, "RobotMon", 4, 1.9, false)
	missiles_fired = 0
	collide_strategy = AttackMonCollider.new()
	bind_template("Monster/RobotMon", -1, [])


# @orig_method: 0x00765AD3 CGONpcRobotMon::FireMissile
func fire_missile(dir: int) -> MonSeason2NpcMissile:
	if skill_cooldown_ticks > 0:
		return null
	skill_cooldown_ticks = 45
	missiles_fired += 1
	var c: Vector2i = get_grid_cell()
	var m: MonSeason2NpcMissile = MonSeason2NpcMissile.new()
	m.launch(c.x, c.y, dir, 1)
	return m
