# @orig_class: CMapActionTurn
# @c_ref: ca_part1.c:sub_777AE5 (L724721-724727 ctor), sub_777B15 (L724730-724734 dtor), sub_777B39 (L724737-724745 execute), sub_777B8F (L724757-724783 parse XML "direction")
# @status: verified
class_name MapActionTurn
extends MapAction

# Verified from sub_777B39 (ca_part1.c:724743): npc+184 -> vtable+44(8, this[7])
const NPC_CMD_SET_DIRECTION: int = 8

var target_object_id: int = -1
var facing_dir: int = 0 # this[7] = 0 in sub_777AE5; parsed from XML "direction" in sub_777B8F
var applied: bool = false
var set_npc_dir_cb: Callable = Callable() # bound to CGONpcObject+184 vtable+44(8, facing_dir)


# @orig_method: 0x00777AE5 CMapActionTurn::CMapActionTurn
# @c_ref: ca_part1.c:sub_777AE5 (L724721-724727)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	target_object_id = -1
	facing_dir = 0
	applied = false


# @orig_method: 0x00777B15 CMapActionTurn::~CMapActionTurn
# @c_ref: ca_part1.c:sub_777B15 (L724730-724734)
func dispose() -> void:
	is_bound_state = 0


# @orig_method: 0x00777B39 CMapActionTurn::Execute
# @c_ref: ca_part1.c:sub_777B39 (L724737-724745)
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if set_npc_dir_cb.is_valid():
		set_npc_dir_cb.call(NPC_CMD_SET_DIRECTION, facing_dir)
	applied = true
	is_bound_state = 2
	return true
