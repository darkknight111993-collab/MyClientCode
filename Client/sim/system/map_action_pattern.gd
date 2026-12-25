# @orig_class: CMapActionPattern
# @c_ref: ca_part1.c:sub_774171 (L721676-721708 handler factory 1..6), sub_77426F (L721711-721724 ctor), sub_7742B4 (L721727-721742 dtor), sub_774302 (L721745-721771 roll), sub_774345 (L721780-721795 reset), sub_77436A (L721798-721810 step handlers), sub_7743B4 (L721822-721849 tick)
# @status: verified
class_name MapActionPattern
extends MapAction

# Verified from sub_7743B4 (ca_part1.c:721840): 30 * (now_tick - start_tick) <= duration_ms
const TICK_MS: int = 30
const NPC_QUERY_CAN_MOVE: int = 18 # vtable+48(18, 0, &v5) in sub_7743B4
# Verified from sub_774171 (ca_part1.c:721678-721705): valid handler IDs 1..6
const HANDLER_ID_MIN: int = 1
const HANDLER_ID_MAX: int = 6

# Exact C layout (this[7..14] in sub_77426F)
var duration_ms: int = 0        # this[7]
var max_duration_ms: int = 0    # this[8]
var min_duration_ms: int = 0    # this[9]
var start_tick: int = 0         # this[10]
var running_flag: int = 0       # this[11]
var keep_waiting_flag: int = 0  # this[12] (when !v5: returns this[12] == 0)
var primary_handler_cb: Callable = Callable()   # this[13]
var secondary_handler_cb: Callable = Callable() # this[14] (overrides primary when returning true)
var npc_can_move_cb: Callable = Callable()      # vtable+48(18, 0)

# Local wrapper fields
var pattern_id: int = 0
var step_index: int = 0
var repeat_count: int = 1


# @orig_method: 0x0077426F CMapActionPattern::CMapActionPattern
# @c_ref: ca_part1.c:sub_77426F (L721711-721724)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	duration_ms = 0
	max_duration_ms = 0
	min_duration_ms = 0
	start_tick = 0
	running_flag = 0
	keep_waiting_flag = 0
	pattern_id = 0
	step_index = 0
	repeat_count = 1


# @orig_method: 0x007742B4 CMapActionPattern::~CMapActionPattern
# @c_ref: ca_part1.c:sub_7742B4 (L721727-721742)
func dispose() -> void:
	primary_handler_cb = Callable()
	secondary_handler_cb = Callable()
	running_flag = 0
	is_bound_state = 0


# @orig_method: 0x00774345 CMapActionPattern::Reset
# @c_ref: ca_part1.c:sub_774345 (L721780-721795)
func reset() -> void:
	running_flag = 0
	start_tick = 0


# @orig_method: 0x00774302 CMapActionPattern::RollDuration
# @c_ref: ca_part1.c:sub_774302 (L721745-721771)
func roll_duration(rand_val: int = 0) -> int:
	duration_ms = min_duration_ms
	var span: int = max_duration_ms - min_duration_ms
	if span != 0:
		duration_ms += absi(rand_val) % absi(span)
	return duration_ms


# @orig_method: 0x0077436A CMapActionPattern::StepHandlers
# @c_ref: ca_part1.c:sub_77436A (L721798-721810)
func step_handlers() -> void:
	var handled: bool = false
	if secondary_handler_cb.is_valid():
		handled = bool(secondary_handler_cb.call())
	if not handled and primary_handler_cb.is_valid():
		primary_handler_cb.call()


# @orig_method: 0x007743B4 CMapActionPattern::ExecuteTick
# @c_ref: ca_part1.c:sub_7743B4 (L721822-721849)
func execute_tick(now_tick: int) -> bool:
	if running_flag == 0:
		running_flag = 1
		start_tick = now_tick
	if npc_can_move_cb.is_valid():
		var can_move: bool = bool(npc_can_move_cb.call(NPC_QUERY_CAN_MOVE, 0))
		if not can_move:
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
	step_index += 1
	if step_index >= repeat_count:
		running_flag = 0
		is_bound_state = 2
		return true
	is_bound_state = 1
	return false
