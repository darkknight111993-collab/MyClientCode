# @orig_class: CMapActionAttack
# @c_ref: ca_part1.c:sub_76BD4C (L716215-716259 ctor), sub_76BCBB (L716202-716212 dtor)
# @status: partial
class_name MapActionAttack
extends MapAction

# Exact C defaults verified in sub_76BD4C (ca_part1.c:716220-716257)
const DEFAULT_FIELD_14: int = 1
const DEFAULT_FIELD_17: int = 100
const DEFAULT_FIELD_25: int = 1
const DEFAULT_STRING_CAP_56: int = 15

var c_field_14: int = DEFAULT_FIELD_14 # sub_4419FE(this+14, 1)
var c_field_17: int = DEFAULT_FIELD_17 # sub_4419FE(this+17, 100)
var c_field_24: int = -1
var c_field_25: int = DEFAULT_FIELD_25
var c_field_26: int = -1
var c_field_27: int = -1
var c_field_48: int = -1
var c_field_55: int = 0
var c_field_56: int = DEFAULT_STRING_CAP_56

# Local wrapper fields (kept for caller compatibility)
var attacker_id: int = -1
var attack_type: int = 0
var target_tiles: Array[Vector2i] = []
var damage: int = 1
var cooldown_ms: int = -1


# @orig_method: 0x0076BD4C CMapActionAttack::CMapActionAttack
# @c_ref: ca_part1.c:sub_76BD4C (L716215-716259)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	c_field_14 = DEFAULT_FIELD_14
	c_field_17 = DEFAULT_FIELD_17
	c_field_24 = -1
	c_field_25 = DEFAULT_FIELD_25
	c_field_26 = -1
	c_field_27 = -1
	c_field_48 = -1
	c_field_55 = 0
	c_field_56 = DEFAULT_STRING_CAP_56
	attacker_id = -1
	attack_type = 0
	target_tiles = []
	damage = 1
	cooldown_ms = -1


# @orig_method: 0x0076BCBB CMapActionAttack::~CMapActionAttack
# @c_ref: ca_part1.c:sub_76BCBB (L716202-716212)
func dispose() -> void:
	target_tiles.clear()
	is_bound_state = 0


# @c_ref: Drive vtables.txt CMapActionAttack (+12=sub_76BE7A XML parse 775L, +24=sub_76E07A Execute, +28=sub_76B965)
# @c_ref: ca_part1.c:sub_76E07A: queries owner state 24 (vtable+48), dispatches attack action 19 (vtable+44)
const NPC_QUERY_STATE_24: int = 24
const NPC_ACTION_ATTACK_19: int = 19

# TODO_VERIFY: full C attack execution (sub_76E07A) & XML parser (sub_76BE7A) not yet ported; local cooldown wrapper retained.
func execute(delta_ms: int) -> bool:
	if cooldown_ms > 0:
		cooldown_ms = maxi(cooldown_ms - maxi(delta_ms, 0), 0)
		return false
	is_bound_state = 2
	return true

