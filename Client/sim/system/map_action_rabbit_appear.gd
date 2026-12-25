# @orig_class: CMapActionRabbitAppear
# @c_ref: ca_part1.c:sub_77F92F (L731722-731730 ctor), sub_77F965 (L731733-731736 dtor -> sub_7DF533), sub_77F9B5 (L731754-731762 reset), sub_77F9CC (L731765-731792 execute), sub_77FA2E (L731795-731834 XML aAllowdelay)
# @status: verified
class_name MapActionRabbitAppear
extends MapAction

# Verified from sub_77F9CC (ca_part1.c:L731771-731791)
const TICK_MS: int = 30
const CMD_APPEAR: int = 0
const CMD_FALLBACK: int = 4
const CMD_FALLBACK_ARG: int = 2
const QUERY_APPEAR_DONE: int = 12

# Exact C layout (sub_77F92F): this[7..9] = 0
var start_tick: int = 0     # this[7] (+28)
var allow_delay_ms: int = 0 # this[8] (+32) (XML aAllowdelay in sub_77FA2E)
var appear_sent: int = 0    # this[9] (+36)

# Callbacks for CScriptObject vtable+44 (command) and vtable+48 (query)
var send_cmd_cb: Callable = Callable()  # (cmd: int, arg: int) -> bool
var query_cb: Callable = Callable()     # (query_id: int, arg: int) -> int


# @orig_method: 0x0077F92F CMapActionRabbitAppear::CMapActionRabbitAppear
# @c_ref: ca_part1.c:sub_77F92F (L731722-731730)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	start_tick = 0
	allow_delay_ms = 0
	appear_sent = 0


# @orig_method: 0x0077F965 CMapActionRabbitAppear::~CMapActionRabbitAppear
# @c_ref: ca_part1.c:sub_77F965 (L731733-731736)
func dispose() -> void:
	appear_sent = 0
	is_bound_state = 0


# @orig_method: 0x0077F9B5 CMapActionRabbitAppear::Reset
# @c_ref: ca_part1.c:sub_77F9B5 (L731754-731762)
func reset(now_tick: int = 0) -> void:
	start_tick = now_tick
	appear_sent = 0


# @orig_method: 0x0077F9CC CMapActionRabbitAppear::ExecuteTick
# @c_ref: ca_part1.c:sub_77F9CC (L731765-731792)
func execute_tick(now_tick: int) -> bool:
	if TICK_MS * (now_tick - start_tick) <= allow_delay_ms:
		if appear_sent != 0:
			var done: int = 0
			if query_cb.is_valid():
				done = int(query_cb.call(QUERY_APPEAR_DONE, 0))
			if done != 0:
				is_bound_state = 2
				return true
			is_bound_state = 1
			return false
		else:
			if send_cmd_cb.is_valid() and bool(send_cmd_cb.call(CMD_APPEAR, 0)):
				appear_sent = 1
			is_bound_state = 1
			return false
	if send_cmd_cb.is_valid():
		send_cmd_cb.call(CMD_FALLBACK, CMD_FALLBACK_ARG)
	is_bound_state = 2
	return true


func execute(delta_ms: int) -> bool:
	var ticks: int = delta_ms / TICK_MS if delta_ms > 0 else 0
	return execute_tick(start_tick + ticks)
