# @orig_class: CGONpcSharkMon
# @status: done
class_name GONpcSharkMon
extends GONpcObject

var dash_speed: float = 4.2


# @orig_method: 0x007DF321 CGONpcSharkMon::CGONpcSharkMon
func _init(p_id: int = 15) -> void:
	super._init(p_id, "SharkMon", 4, 2.5, false)
	dash_speed = 4.2
	collide_strategy = AttackMonCollider.new()
	bind_template("Monster/SharkMon", -1, [])


# @orig_method: 0x007DF36D CGONpcSharkMon::ActivateFinDash
func activate_fin_dash() -> void:
	if skill_cooldown_ticks <= 0:
		move_speed = dash_speed
		skill_cooldown_ticks = 60
