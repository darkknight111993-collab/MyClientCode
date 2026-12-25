# @orig_class: CMapActionRabbitWait
# @c_ref: ca_part1.c:sub_7801F3 (L732263-732272 ctor), sub_78022C (L732275-732278 dtor -> sub_7DF533), sub_78027B (L732290-732307 reset/roll), sub_7802AD (L732310-732313 execute), sub_7802CC (L732316-732364 XML aTime "%u~%u")
# @status: verified
class_name MapActionRabbitWait
extends MapAction

# Verified from sub_7802AD (ca_part1.c:L732312):
#   return this[10] < 30 * (now_tick - this[7])  (strict '<')
const TICK_MS: int = 30

# Exact C layout (sub_7801F3): this[7..10] = 0
var start_tick: int = 0     # this[7]
var min_wait_ms: int = 0    # this[8]
var max_wait_ms: int = 0    # this[9]
var rolled_wait_ms: int = 0 # this[10]


# @orig_method: 0x007801F3 CMapActionRabbitWait::CMapActionRabbitWait
# @c_ref: ca_part1.c:sub_7801F3 (L732263-732272)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	start_tick = 0
	min_wait_ms = 0
	max_wait_ms = 0
	rolled_wait_ms = 0


# @orig_method: 0x0078022C CMapActionRabbitWait::~CMapActionRabbitWait
# @c_ref: ca_part1.c:sub_78022C (L732275-732278)
func dispose() -> void:
	is_bound_state = 0


# @orig_method: 0x007802CC CMapActionRabbitWait::ParseTimeRange
# @c_ref: ca_part1.c:sub_7802CC (L732346-732350)
func parse_time_range(raw: String) -> bool:
	var parts: PackedStringArray = raw.split("~", false)
	if parts.size() == 1 and parts[0].is_valid_int():
		min_wait_ms = maxi(0, int(parts[0]))
		max_wait_ms = min_wait_ms
		return true
	if parts.size() >= 2 and parts[0].is_valid_int() and parts[1].is_valid_int():
		min_wait_ms = maxi(0, int(parts[0]))
		max_wait_ms = maxi(0, int(parts[1]))
		return true
	return false


# @orig_method: 0x0078027B CMapActionRabbitWait::Reset
# @c_ref: ca_part1.c:sub_78027B (L732290-732307)
func reset(now_tick: int = 0, rand_val: int = 0) -> int:
	start_tick = now_tick
	var span: int = max_wait_ms - min_wait_ms
	var offset: int = (absi(rand_val) % absi(span)) if span != 0 else 0
	rolled_wait_ms = min_wait_ms + offset
	return rolled_wait_ms


# @orig_method: 0x007802AD CMapActionRabbitWait::ExecuteTick
# @c_ref: ca_part1.c:sub_7802AD (L732310-732313)
func execute_tick(now_tick: int) -> bool:
	if rolled_wait_ms < TICK_MS * (now_tick - start_tick):
		is_bound_state = 2
		return true
	is_bound_state = 1
	return false


func execute(delta_ms: int) -> bool:
	var ticks: int = delta_ms / TICK_MS if delta_ms > 0 else 0
	return execute_tick(start_tick + ticks)
