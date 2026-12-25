# @orig_class: CMapActionRabbitSuicide
# @c_ref: ca_part1.c:sub_77FE0A (L732025-732032 ctor), sub_77FE3D (L732035-732038 dtor -> sub_7DF533), sub_77FE5B (L732041-732045 init), sub_77FE70 (L732048-732052 reset), sub_77FEAA (L732064-732086 execute)
# @status: verified
class_name MapActionRabbitSuicide
extends MapAction

# Verified from sub_77FEAA (ca_part1.c:L732071-732085)
const QUERY_IS_HIDDEN: int = 11          # vtable+48(11, 0, &v5)
const CMD_DISAPPEAR_RETRY: int = 1       # vtable+44(1, 0) when !v5
const CMD_SUICIDE_RETRY: int = 2         # vtable+44(2, 0) when v5 != 0
const RETRY_TICKS_NOT_HIDDEN: int = 0x21 # 33 ticks (> 0x21)
const RETRY_TICKS_HIDDEN: int = 0x42     # 66 ticks (> 0x42)

# Exact C layout (sub_77FE0A): this[7..8] = 0
var last_cmd1_tick: int = 0 # this[7] (+28)
var last_cmd2_tick: int = 0 # this[8] (+32)

# Callbacks for CScriptObject vtable+44 (command) and vtable+48 (query)
var send_cmd_cb: Callable = Callable() # (cmd: int, arg: int) -> bool
var query_cb: Callable = Callable()    # (query_id: int, arg: int) -> int


# @orig_method: 0x0077FE0A CMapActionRabbitSuicide::CMapActionRabbitSuicide
# @c_ref: ca_part1.c:sub_77FE0A (L732025-732032)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	last_cmd1_tick = 0
	last_cmd2_tick = 0


# @orig_method: 0x0077FE3D CMapActionRabbitSuicide::~CMapActionRabbitSuicide
# @c_ref: ca_part1.c:sub_77FE3D (L732035-732038)
func dispose() -> void:
	last_cmd1_tick = 0
	last_cmd2_tick = 0
	is_bound_state = 0


# @orig_method: 0x0077FE70 CMapActionRabbitSuicide::Reset
# @c_ref: ca_part1.c:sub_77FE70 (L732048-732052)
func reset() -> void:
	last_cmd1_tick = 0
	last_cmd2_tick = 0


# @orig_method: 0x0077FEAA CMapActionRabbitSuicide::ExecuteTick
# @c_ref: ca_part1.c:sub_77FEAA (L732064-732086)
# Always returns false (0 in C) while retrying cmd 1 (>0x21 ticks) or cmd 2 (>0x42 ticks).
func execute_tick(now_tick: int) -> bool:
	var hidden: int = 0
	if query_cb.is_valid():
		hidden = int(query_cb.call(QUERY_IS_HIDDEN, 0))
	if hidden != 0:
		if (now_tick - last_cmd2_tick) > RETRY_TICKS_HIDDEN:
			if send_cmd_cb.is_valid() and bool(send_cmd_cb.call(CMD_SUICIDE_RETRY, 0)):
				last_cmd2_tick = now_tick
	else:
		if (now_tick - last_cmd1_tick) > RETRY_TICKS_NOT_HIDDEN:
			if send_cmd_cb.is_valid() and bool(send_cmd_cb.call(CMD_DISAPPEAR_RETRY, 0)):
				last_cmd1_tick = now_tick
	is_bound_state = 1
	return false


func execute(delta_ms: int) -> bool:
	var ticks: int = delta_ms / 30 if delta_ms > 0 else 0
	return execute_tick(maxi(last_cmd1_tick, last_cmd2_tick) + ticks)
