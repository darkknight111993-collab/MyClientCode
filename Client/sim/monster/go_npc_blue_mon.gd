# @orig_class: CGONpcBlueMon
# @c_ref: ca_part1.c:sub_75F7DC (L705300 ctor -> CGONpcBasicMon::sub_75F186), sub_75F850 (L705317 dtor -> sub_75ED92), sub_73F061/sub_73F08F (CBlueMonCollider)
# @status: partial
class_name GONpcBlueMon
extends GONpcBasicMon

const BLUE_MON_SPRITE: String = "Game/BlueMon" # Drive fx/ObjectTable


# @orig_method: 0x0075F7DC CGONpcBlueMon::CGONpcBlueMon
func _init(p_id: int = 3) -> void:
	super._init(p_id)
	monster_name = "BlueMon"
	max_hp = 2
	hp = 2
	move_speed = 2.2
	pass_box = 0
	register_collide_strategy(NpcCollideStrategyFactory.create_for_blue_mon(self))
	bind_template(BLUE_MON_SPRITE, -1, [])


# TODO_VERIFY: exact box-phase helper (previously mis-anchored to dtor 0x0075F850).
func can_phase_box() -> bool:
	return pass_box == 0 or state == 15 or state == 16
