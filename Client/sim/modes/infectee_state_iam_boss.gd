# @orig_class: CInfecteeStateIamBoss
# @status: done
class_name InfecteeStateIamBoss
extends IamBossState


# @orig_method: 0x004A6DA1 CInfecteeStateIamBoss::CInfecteeStateIamBoss
func _init(p_slot: int = -1) -> void:
	super._init(p_slot, KIND_INFECTEE, 2)


# @orig_method: 0x004A6F61 CInfecteeStateIamBoss::ApplyMinionBuff
func apply_minion_buff(bomber: GOBomber) -> void:
	if bomber != null:
		bomber.base_speed = mini(bomber.base_speed + 1, bomber.speed_cap)
