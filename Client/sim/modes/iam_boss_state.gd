# @orig_class: CIamBossState
# @status: done
class_name IamBossState
extends RefCounted

const KIND_HUMAN: int = 0
const KIND_INFECTEE: int = 1
const KIND_BOSS: int = 2

var slot: int = -1
var kind: int = KIND_HUMAN
var hp: int = 1
var max_hp: int = 1


# @orig_method: 0x004A6DE2 CIamBossState::CIamBossState
func _init(p_slot: int = -1, p_kind: int = KIND_HUMAN, p_hp: int = 1) -> void:
	slot = p_slot
	kind = p_kind
	max_hp = maxi(p_hp, 1)
	hp = max_hp


# @c_ref: ca_part1.c:sub_4A6FD2 (L135955-135972 is CIamBossState ctor)
# TODO_VERIFY: exact hit handler (previously mis-anchored to ctor 0x004A6FD2).
func take_hit(damage: int = 1) -> bool:
	hp = maxi(hp - maxi(damage, 1), 0)
	return hp <= 0
