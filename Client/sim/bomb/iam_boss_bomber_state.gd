# @orig_class: CIamBossBomberState
# @status: done
class_name IamBossBomberState
extends RefCounted

const ROLE_HUMAN: int = 0
const ROLE_INFECTEE: int = 1
const ROLE_IAM_BOSS: int = 2
const ROLE_SEED_IAM_BOSS: int = 3

var role_index: int = ROLE_HUMAN

var _owner_ref: WeakRef = null
var owner_bomber: RefCounted:
	get:
		if _owner_ref == null:
			return null
		return _owner_ref.get_ref() as RefCounted
	set(v):
		_owner_ref = weakref(v) if v != null else null


# @orig_method: 0x004A6C11 CIamBossBomberState::CIamBossBomberState
func _init(p_owner: RefCounted = null, p_role_index: int = ROLE_HUMAN) -> void:
	owner_bomber = p_owner
	role_index = p_role_index


func is_boss_role() -> bool:
	return role_index == ROLE_IAM_BOSS or role_index == ROLE_SEED_IAM_BOSS


func update() -> void:
	pass
