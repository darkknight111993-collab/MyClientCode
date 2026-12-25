# @orig_class: CMapActionWrigglePattern
# @c_ref: ca_part1.c:sub_7A6C04 (L769093-769106 ctor), sub_7A6C49 (L769109-769124 dtor), sub_7A6C97 (L769127-769153 roll), sub_7A6CD7 (L769162-769177 reset), sub_7A6CFC (L769180-769192 step handlers), sub_7A6D46 (L769204-769231 tick), sub_7A78DA (L769689-769722 handler factory 1..4)
# @status: verified
class_name MapActionWrigglePattern
extends MapAction

# Verified from sub_7A6D46 (ca_part1.c:L769218-769221):
#   NPC query cmd 13, 30 * (now_tick - start_tick) <= duration_ms
const TICK_MS: int = 30
const NPC_QUERY_ACTIVE: int = 13
# Verified from sub_7A78DA (ca_part1.c:L769696-769720): valid handler IDs 1..4
const HANDLER_ID_MIN: int = 1
const HANDLER_ID_MAX: int = 4

# Exact C layout (this[7..14] in sub_7A6C04)
var duration_ms: int = 0        # this[7]
var max_duration_ms: int = 0    # this[8]
var min_duration_ms: int = 0    # this[9]
var start_tick: int = 0         # this[10]
var running_flag: int = 0       # this[11]
var keep_waiting_flag: int = 0  # this[12] (when !v5: returns this[12] == 0)
var primary_handler_cb: Callable = Callable()   # this[13]
var secondary_handler_cb: Callable = Callable() # this[14] (overrides primary when returning true)
var npc_query_active_cb: Callable = Callable()  # vtable+48(13, 0, &v5)


# @orig_method: 0x007A6C04 CMapActionWrigglePattern::CMapActionWrigglePattern
# @c_ref: ca_part1.c:sub_7A6C04 (L769093-769106)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	duration_ms = 0
	max_duration_ms = 0
	min_duration_ms = 0
	start_tick = 0
	running_flag = 0
	keep_waiting_flag = 0


# @orig_method: 0x007A6C49 CMapActionWrigglePattern::~CMapActionWrigglePattern
# @c_ref: ca_part1.c:sub_7A6C49 (L769109-769124)
func dispose() -> void:
	primary_handler_cb = Callable()
	secondary_handler_cb = Callable()
	running_flag = 0
	is_bound_state = 0


# @orig_method: 0x007A6CD7 CMapActionWrigglePattern::Reset
# @c_ref: ca_part1.c:sub_7A6CD7 (L769162-769177)
func reset() -> void:
	running_flag = 0
	start_tick = 0


# @orig_method: 0x007A6C97 CMapActionWrigglePattern::RollDuration
# @c_ref: ca_part1.c:sub_7A6C97 (L769127-769153)
func roll_duration(rand_val: int = 0) -> int:
	reset()
	duration_ms = min_duration_ms
	var span: int = max_duration_ms - min_duration_ms
	if span != 0:
		duration_ms += absi(rand_val) % absi(span)
	return duration_ms


# @orig_method: 0x007A6CFC CMapActionWrigglePattern::StepHandlers
# @c_ref: ca_part1.c:sub_7A6CFC (L769180-769192)
func step_handlers() -> void:
	var handled: bool = false
	if secondary_handler_cb.is_valid():
		handled = bool(secondary_handler_cb.call())
	if not handled and primary_handler_cb.is_valid():
		primary_handler_cb.call()


# @orig_method: 0x007A6D46 CMapActionWrigglePattern::ExecuteTick
# @c_ref: ca_part1.c:sub_7A6D46 (L769204-769231)
func execute_tick(now_tick: int) -> bool:
	if running_flag == 0:
		running_flag = 1
		start_tick = now_tick
	if npc_query_active_cb.is_valid():
		var is_active: bool = bool(npc_query_active_cb.call(NPC_QUERY_ACTIVE, 0))
		if not is_active:
			return keep_waiting_flag == 0
	if TICK_MS * (now_tick - start_tick) <= duration_ms:
		step_handlers()
		is_bound_state = 1
		return false
	running_flag = 0
	is_bound_state = 2
	return true


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	step_handlers()
	running_flag = 0
	is_bound_state = 2
	return true
