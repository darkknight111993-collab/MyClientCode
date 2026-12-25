# @orig_class: CInfecteeStateIamBoss
# @status: done
class_name InfecteeStateIamBoss
extends IamBossState


# @orig_method: 0x004A6DA1 CInfecteeStateIamBoss::CInfecteeStateIamBoss
func _init(p_slot: int = -1) -> void:
	super._init(p_slot, KIND_INFECTEE, 2)


# @c_ref: ca_part1.c:sub_4A6F61 (L135930-135936 is CInfecteeStateIamBoss ctor)
# TODO_VERIFY: exact minion buff helper (previously mis-anchored to ctor 0x004A6F61).
func apply_minion_buff(bomber: GOBomber) -> void:
	if bomber != null:
		bomber.base_speed = mini(bomber.base_speed + 1, bomber.speed_cap)
