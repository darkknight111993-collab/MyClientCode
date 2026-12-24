# @orig_class: CGONpcBlueMon
# @c_ref: ca_part1.c:sub_75F7DC (ctor -> CGONpcBasicMon), sub_75F850, sub_73F061/sub_73F08F (CBlueMonCollider)
# @status: done
class_name GONpcBlueMon
extends GONpcBasicMon


# @orig_method: 0x0075F7DC CGONpcBlueMon::CGONpcBlueMon
func _init(p_id: int = 3) -> void:
	super._init(p_id)
	monster_name = "BlueMon"
	max_hp = 2
	hp = 2
	move_speed = 2.2
	pass_box = 0
	register_collide_strategy(NpcCollideStrategyFactory.create_for_blue_mon(self))
	bind_template("Monster/BlueMon", -1, [])


# @orig_method: 0x0075F850 CGONpcBlueMon::CanPhaseBox
func can_phase_box() -> bool:
	return pass_box == 0 or state == 15 or state == 16
