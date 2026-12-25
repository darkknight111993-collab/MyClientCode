# @orig_class: CMapActionSpecialAttack
# @c_ref: ca_part1.c:sub_7763A0 (L723546-723553 ctor), sub_7763D3 (L723556-723560 dtor), sub_7763F7 (L723563-723566 returns 2), sub_7763FB (L723569-723579 query cmd 31), sub_77643E (L723591-723618 state machine)
# @status: verified
class_name MapActionSpecialAttack
extends MapAction

# Verified from sub_7763FB & sub_77643E (ca_part1.c:723577, L723611-723615)
const NPC_CMD_START_SPECIAL: int = 36
const NPC_QUERY_SPECIAL_ACTIVE: int = 31
const ACTION_TYPE_ID: int = 2 # sub_7763F7 returns 2

var attacker_id: int = -1
var skill_id: int = 0   # this[7] = 0 in sub_7763A0
var state: int = 0      # this[8] = 0 idle -> 1 waiting in sub_77643E
var executed: bool = false
var npc_cmd_cb: Callable = Callable()   # vtable+44(36, skill_id)
var npc_query_cb: Callable = Callable() # vtable+48(31, skill_id) -> bool active


# @orig_method: 0x007763A0 CMapActionSpecialAttack::CMapActionSpecialAttack
# @c_ref: ca_part1.c:sub_7763A0 (L723546-723553)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	attacker_id = -1
	skill_id = 0
	state = 0
	executed = false


# @orig_method: 0x007763D3 CMapActionSpecialAttack::~CMapActionSpecialAttack
# @c_ref: ca_part1.c:sub_7763D3 (L723556-723560)
func dispose() -> void:
	state = 0
	is_bound_state = 0


# @orig_method: 0x007763FB CMapActionSpecialAttack::IsSkillActive
# @c_ref: ca_part1.c:sub_7763FB (L723569-723579)
func is_skill_active() -> bool:
	if npc_query_cb.is_valid():
		return bool(npc_query_cb.call(NPC_QUERY_SPECIAL_ACTIVE, skill_id))
	return false


# @orig_method: 0x0077643E CMapActionSpecialAttack::Execute
# @c_ref: ca_part1.c:sub_77643E (L723591-723618)
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if state == 0:
		if npc_cmd_cb.is_valid():
			npc_cmd_cb.call(NPC_CMD_START_SPECIAL, skill_id)
		state = 1
		is_bound_state = 1
		if not npc_query_cb.is_valid():
			# Standalone test fallback without NPC callbacks completes immediately
			executed = true
			state = 0
			is_bound_state = 2
			return true
		return false
	if state == 1:
		if not is_skill_active():
			state = 0
			executed = true
			is_bound_state = 2
			return true
	return false
