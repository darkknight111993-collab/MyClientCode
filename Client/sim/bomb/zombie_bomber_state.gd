# @orig_class: CZombieBomberState
# @status: done
class_name ZombieBomberState
extends RefCounted

const ROLE_HUMAN: int = 0
const ROLE_INFECTEE: int = 1
const ROLE_ZOMBIE: int = 2
const ROLE_SEED_ZOMBIE: int = 3

var role_index: int = ROLE_HUMAN
var counter: int = 0

var _owner_ref: WeakRef = null
var owner_bomber: RefCounted:
	get:
		if _owner_ref == null:
			return null
		return _owner_ref.get_ref() as RefCounted
	set(v):
		_owner_ref = weakref(v) if v != null else null


# @orig_method: 0x007A7C3F CZombieBomberState::CZombieBomberState
func _init(p_owner: RefCounted = null, p_role_index: int = ROLE_HUMAN) -> void:
	owner_bomber = p_owner
	role_index = p_role_index
	counter = 6 if p_role_index == ROLE_HUMAN else 0


# @orig_method: 0x007A7A41 CZombieBomberState::Update
func update() -> void:
	pass


# @orig_method: 0x007A7A52 CZombieBomberState::PassThrough
func pass_through(v: int) -> int:
	return v


# @orig_method: 0x007A7A63 CZombieBomberState::CanAction
func can_action() -> int:
	return 0
