# @orig_class: CHumanStateIamBoss
# @status: done
class_name HumanStateIamBoss
extends IamBossState


# @orig_method: 0x004A6C86 CHumanStateIamBoss::CHumanStateIamBoss
func _init(p_slot: int = -1) -> void:
	super._init(p_slot, KIND_HUMAN, 1)


# @orig_method: 0x004A6CB7 CHumanStateIamBoss::IsSurvivor
func is_survivor() -> bool:
	return hp > 0
