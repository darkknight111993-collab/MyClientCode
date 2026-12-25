# @orig_class: CMapActionWait
# @c_ref: ca_part1.c:sub_777C29 (L724786-724794 ctor), sub_777C5F (L724797-724801 dtor), sub_777C83 (L724804-724807 reset), sub_777C88 (L724810-724833 roll), sub_777CD3 (L724845-724872 tick)
# @status: verified
class_name MapActionWait
extends MapAction

# Verified from sub_777CD3 (ca_part1.c:724858): 30 * (now_tick - start_tick) > wait_duration_ms (30 ms per tick)
const TICK_MS: int = 30

# Exact C layout (this[7..11])
var min_wait_ms: int = 0        # this[7]
var max_wait_ms: int = 0        # this[8]
var wait_duration_ms: int = 0   # this[9]
var start_tick: int = 0         # this[10]
var running_flag: int = 0       # this[11] (0 or 1)
var elapsed_ms: int = 0

# Optional NPC callback hook (sub_777CD3: vtable+48(19, 0, &v7); if !v7 -> vtable+44(8, -1))
var npc_idle_query_cb: Callable = Callable()
var npc_reset_dir_cb: Callable = Callable()


# @orig_method: 0x00777C29 CMapActionWait::CMapActionWait
# @c_ref: ca_part1.c:sub_777C29 (L724786-724794)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	min_wait_ms = 0
	max_wait_ms = 0
	wait_duration_ms = 0
	start_tick = 0
	running_flag = 0
	elapsed_ms = 0


# @orig_method: 0x00777C5F CMapActionWait::~CMapActionWait
# @c_ref: ca_part1.c:sub_777C5F (L724797-724801)
func dispose() -> void:
	running_flag = 0
	is_bound_state = 0


# @orig_method: 0x00777C83 CMapActionWait::Reset
# @c_ref: ca_part1.c:sub_777C83 (L724804-724807)
func reset() -> void:
	running_flag = 0


# @orig_method: 0x00777C88 CMapActionWait::RollDuration
# @c_ref: ca_part1.c:sub_777C88 (L724810-724833): rand() % (max - min) + min when min != max
func roll_duration(rand_val: int = 0) -> int:
	if min_wait_ms == max_wait_ms:
		wait_duration_ms = min_wait_ms
	else:
		var span: int = absi(max_wait_ms - min_wait_ms)
		wait_duration_ms = min_wait_ms + (absi(rand_val) % span)
	return wait_duration_ms


# @orig_method: 0x00777CD3 CMapActionWait::ExecuteTick
# @c_ref: ca_part1.c:sub_777CD3 (L724845-724872)
func execute_tick(now_tick: int) -> bool:
	if running_flag == 0:
		running_flag = 1
		start_tick = now_tick
	if TICK_MS * (now_tick - start_tick) > wait_duration_ms:
		running_flag = 0
		is_bound_state = 2
		return true
	if npc_idle_query_cb.is_valid():
		var busy: bool = bool(npc_idle_query_cb.call(19, 0))
		if not busy and npc_reset_dir_cb.is_valid():
			npc_reset_dir_cb.call(8, -1)
	is_bound_state = 1
	return false


func execute(delta_ms: int) -> bool:
	elapsed_ms += maxi(delta_ms, 0)
	if elapsed_ms >= wait_duration_ms:
		running_flag = 0
		is_bound_state = 2
		return true
	running_flag = 1
	is_bound_state = 1
	return false
