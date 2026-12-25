# @orig_class: CSeedIamBossState
# @status: done
class_name SeedIamBossState
extends IamBossState

var boss_power_bonus: int = 3


# @orig_method: 0x004A6F3D CSeedIamBossState::CSeedIamBossState
func _init(p_slot: int = -1, p_boss_hp: int = 10) -> void:
	super._init(p_slot, KIND_BOSS, p_boss_hp)
	boss_power_bonus = 3


# @c_ref: ca_part1.c:sub_4A714D (L136002-136007 is CSeedIamBossState ctor)
# TODO_VERIFY: exact empower helper (previously mis-anchored to ctor 0x004A714D).
func empower_boss(bomber: GOBomber) -> void:
	if bomber != null:
		bomber.base_speed = mini(bomber.base_speed + 2, bomber.speed_cap)
		bomber.buff_timers["iam_boss"] = 9999
