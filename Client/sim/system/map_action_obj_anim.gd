# @orig_class: CMapActionObjAnim
# @c_ref: ca_part1.c:sub_772B03 (L720624-720633 ctor), sub_772B3E (L720636-720640 dtor), sub_772B62 (L720643-720646 reset), sub_772B67 (L720649-720696 start switch), sub_772BEF (L720699-720752 query switch), sub_772CAA (L720764-720783 execute)
# @status: verified
class_name MapActionObjAnim
extends MapAction

# Exact 12-slot start command map from sub_772B67 (ca_part1.c:720653-720693)
const ANIM_START_CMD_MAP: Dictionary = {
	1: 15, 2: 16, 3: 17, 4: 19, 5: 20, 6: 18,
	7: 25, 8: 26, 9: 27, 10: 28, 11: 37, 12: 38,
}
# Exact 12-slot query command map from sub_772BEF (ca_part1.c:720705-720749)
const ANIM_QUERY_CMD_MAP: Dictionary = {
	1: 14, 2: 20, 3: 15, 4: 21, 5: 22, 6: 16,
	7: 25, 8: 26, 9: 27, 10: 28, 11: 33, 12: 34,
}

# Exact C layout (this[7..10] in sub_772B03)
var running_flag: int = 0 # this[7] = 0
var c_field_8: int = -1   # this[8] = -1
var anim_param: int = -1  # this[9] = -1 (execute returns true immediately when -1)
var anim_slot: int = -1   # this[10] = -1 (1..12)

# Local wrapper fields
var target_object_id: int = -1
var anim_id: int = 0
var loop_anim: bool = false
var started: bool = false
var npc_cmd_cb: Callable = Callable()   # vtable+44(cmd_id, anim_param)
var npc_query_cb: Callable = Callable() # vtable+48(query_id, 0) -> bool active


# @orig_method: 0x00772B03 CMapActionObjAnim::CMapActionObjAnim
# @c_ref: ca_part1.c:sub_772B03 (L720624-720633)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	running_flag = 0
	c_field_8 = -1
	anim_param = -1
	anim_slot = -1
	target_object_id = -1
	anim_id = 0
	loop_anim = false
	started = false


# @orig_method: 0x00772B3E CMapActionObjAnim::~CMapActionObjAnim
# @c_ref: ca_part1.c:sub_772B3E (L720636-720640)
func dispose() -> void:
	running_flag = 0
	is_bound_state = 0


# @orig_method: 0x00772B62 CMapActionObjAnim::Reset
# @c_ref: ca_part1.c:sub_772B62 (L720643-720646)
func reset() -> void:
	running_flag = 0


# @orig_method: 0x00772B67 CMapActionObjAnim::GetStartCmd
# @c_ref: ca_part1.c:sub_772B67 (L720649-720696)
static func get_start_cmd_for_slot(slot: int) -> int:
	return int(ANIM_START_CMD_MAP.get(slot, -1))


# @orig_method: 0x00772BEF CMapActionObjAnim::GetQueryCmd
# @c_ref: ca_part1.c:sub_772BEF (L720699-720752)
static func get_query_cmd_for_slot(slot: int) -> int:
	return int(ANIM_QUERY_CMD_MAP.get(slot, -1))


# @orig_method: 0x00772CAA CMapActionObjAnim::Execute
# @c_ref: ca_part1.c:sub_772CAA (L720764-720783)
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if anim_param == -1:
		started = true
		is_bound_state = 2
		return true
	if running_flag == 0:
		var start_cmd: int = get_start_cmd_for_slot(anim_slot)
		if start_cmd != -1 and npc_cmd_cb.is_valid():
			npc_cmd_cb.call(start_cmd, anim_param)
		running_flag = 1
		started = true
		is_bound_state = 1
		if not npc_query_cb.is_valid():
			running_flag = 0
			is_bound_state = 2
			return true
		return false
	var query_cmd: int = get_query_cmd_for_slot(anim_slot)
	var still_active: bool = query_cmd != -1 and bool(npc_query_cb.call(query_cmd, 0))
	if not still_active:
		running_flag = 0
		is_bound_state = 2
		return true
	return false
