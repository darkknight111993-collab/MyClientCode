# @orig_class: CGONpcSharkMon
# @c_ref: ca_part1.c:sub_7DF321 (L819860 ctor -> CGONpcBasicMon::sub_75F186), sub_7DF36D (L819871 dtor -> sub_75ED92)
# @status: partial
class_name GONpcSharkMon
extends GONpcBasicMon

var dash_speed: float = 4.2


# @orig_method: 0x007DF321 CGONpcSharkMon::CGONpcSharkMon
# NOTE: No standalone Monster/SharkMon asset exists on Drive fx/, OT, or strings.txt.
func _init(p_id: int = 15) -> void:
	super._init(p_id)
	monster_name = "SharkMon"
	max_hp = 4
	hp = 4
	move_speed = 2.5
	dash_speed = 4.2
	collide_strategy = AttackMonCollider.new()


# TODO_VERIFY: exact dash helper (previously mis-anchored to dtor 0x007DF36D).
func activate_fin_dash() -> void:
	if skill_cooldown_ticks <= 0:
		move_speed = dash_speed
		skill_cooldown_ticks = 60
