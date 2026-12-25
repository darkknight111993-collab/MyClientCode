# @orig_class: CMapScriptRabbitCatch
# @c_ref: ca_part1.c:sub_77C02C (0x0077C02C, L728666-728678 ctor), sub_77C08C (0x0077C08C, L728687-728692 dtor), sub_77C0C9 (L728701-728710 timer config), sub_77C125/sub_77C13E (L728730-728749 bounds), sub_77C182 (L728764-728790 spawn hook), sub_77C1B6 (L728793-728803 event map), sub_77C1D6 (L728806-728838 tick), sub_77C25F (L728841-728875 action factory)
# @status: verified
class_name MapScriptRabbitCatch
extends MapScript

# Verified from ca_part1.c:sub_77C02C (L728668): sub_71DD99(this, 2, a2)
const SCRIPT_TYPE_ID: int = 2
# Verified from ca_part1.c:sub_77C1D6 (L728829): 30 * sub_6E2146(v6) > this[44]
const TICK_MS: int = 30
# Verified from ca_part1.c:sub_77C1B6 (L728795-728802): event 1 -> cmd 3, event 2 -> cmd 6
const EVENT_MAP_1_TO_CMD: int = 3
const EVENT_MAP_2_TO_CMD: int = 6
# Verified from ca_part1.c:sub_77C182 (L728785): sub_585F5F(obj, rand, 3, 4, 7, 11, -1, 1, 1)
const RABBIT_SPAWN_ARGS: Array[int] = [3, 4, 7, 11, -1, 1, 1]

# Exact zeroed fields in sub_77C02C (L728671-728676)
var next_spawn_ms: int = 0         # this[44]
var spawn_interval_min_ms: int = 0 # this[45]
var spawn_interval_max_ms: int = 0 # this[46]
var c_field_47: int = 0            # this[47]
var rabbit_bound_a: int = 0        # this[48] (sub_77C125 / sub_77C13E)
var rabbit_bound_b: int = 0        # this[49] (sub_77C125 / sub_77C13E)

# Legacy alias kept for caller compatibility
var rabbit_spawn_interval_ms: int = 4000

# Verified callbacks for sub_77C1B6 & sub_77C182
var dispatch_event_cb: Callable = Callable() # sub_77C0EB -> sub_71C78A(this, mapped_cmd, arg)
var spawn_rabbit_cb: Callable = Callable()   # sub_77C182 -> sub_585F5F


# @orig_method: 0x0077C02C CMapScriptRabbitCatch::CMapScriptRabbitCatch
# @c_ref: ca_part1.c:sub_77C02C (L728666-728678)
func _init() -> void:
	super._init("rabbitcatchscript")
	next_spawn_ms = 0
	spawn_interval_min_ms = 0
	spawn_interval_max_ms = 0
	c_field_47 = 0
	rabbit_bound_a = 0
	rabbit_bound_b = 0
	rabbit_spawn_interval_ms = 4000


# @orig_method: 0x0077C08C CMapScriptRabbitCatch::~CMapScriptRabbitCatch
# @c_ref: ca_part1.c:sub_77C08C (L728687-728692)
func dispose() -> void:
	actions.clear()


# @orig_method: 0x0077C0C9 CMapScriptRabbitCatch::SetSpawnTimer
# @c_ref: ca_part1.c:sub_77C0C9 (L728701-728710)
func set_spawn_timer(p_next_ms: int, p_min_ms: int, p_max_ms: int) -> void:
	next_spawn_ms = p_next_ms
	spawn_interval_min_ms = p_min_ms
	spawn_interval_max_ms = p_max_ms


# @orig_method: 0x0077C125 CMapScriptRabbitCatch::SetBounds
# @c_ref: ca_part1.c:sub_77C125 (L728730-728738), sub_77C13E (L728741-728749)
func set_bounds(p_a: int, p_b: int) -> void:
	rabbit_bound_a = p_a
	rabbit_bound_b = p_b


func get_bounds() -> Vector2i:
	return Vector2i(rabbit_bound_a, rabbit_bound_b)


# @orig_method: 0x0077C1B6 CMapScriptRabbitCatch::OnScriptEvent
# @c_ref: ca_part1.c:sub_77C1B6 (L728793-728803)
func on_script_event(event_id: int, arg: int) -> int:
	var mapped_cmd: int = -1
	if event_id == 1:
		mapped_cmd = EVENT_MAP_1_TO_CMD
	elif event_id == 2:
		mapped_cmd = EVENT_MAP_2_TO_CMD
	if mapped_cmd != -1 and dispatch_event_cb.is_valid():
		dispatch_event_cb.call(mapped_cmd, arg)
	return mapped_cmd


# @orig_method: 0x0077C1D6 CMapScriptRabbitCatch::Tick
# @c_ref: ca_part1.c:sub_77C1D6 (L728806-728838)
func tick_script(now_tick: int, rand_val: int = 0) -> bool:
	for act: MapAction in actions:
		if act != null and act.has_method("execute"):
			act.execute(TICK_MS)
	if next_spawn_ms != 0 and (TICK_MS * now_tick) > next_spawn_ms:
		if spawn_rabbit_cb.is_valid():
			spawn_rabbit_cb.call(rand_val, RABBIT_SPAWN_ARGS)
		var step_ms: int = spawn_interval_min_ms
		if spawn_interval_min_ms != spawn_interval_max_ms:
			step_ms += absi(rand_val) % absi(spawn_interval_max_ms - spawn_interval_min_ms)
		next_spawn_ms += step_ms
		return true
	return false
