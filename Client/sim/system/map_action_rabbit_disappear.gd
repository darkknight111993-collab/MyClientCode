# @orig_class: CMapActionRabbitDisappear
# @c_ref: ca_part1.c:sub_77FD11 (L731961-731967 ctor), sub_77FD41 (L731970-731973 dtor -> sub_7DF533), sub_77FD5F (L731976-731980 init), sub_77FD74 (L731983-731986 reset), sub_77FD79 (L731989-732013 execute)
# @status: verified
class_name MapActionRabbitDisappear
extends MapAction

# Verified from sub_77FD79 (ca_part1.c:L731997-732012)
const QUERY_IS_HIDDEN: int = 11 # vtable+48(11, 0, &v6)
const CMD_DISAPPEAR: int = 1    # vtable+44(1, 0)

# Exact C layout (sub_77FD11): this[7] = 0
var disappear_sent: int = 0 # this[7]

# Callbacks for CScriptObject vtable+44 (command) and vtable+48 (query)
var send_cmd_cb: Callable = Callable() # (cmd: int, arg: int) -> bool
var query_cb: Callable = Callable()    # (query_id: int, arg: int) -> int


# @orig_method: 0x0077FD11 CMapActionRabbitDisappear::CMapActionRabbitDisappear
# @c_ref: ca_part1.c:sub_77FD11 (L731961-731967)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	disappear_sent = 0


# @orig_method: 0x0077FD41 CMapActionRabbitDisappear::~CMapActionRabbitDisappear
# @c_ref: ca_part1.c:sub_77FD41 (L731970-731973)
func dispose() -> void:
	disappear_sent = 0
	is_bound_state = 0


# @orig_method: 0x0077FD74 CMapActionRabbitDisappear::Reset
# @c_ref: ca_part1.c:sub_77FD74 (L731983-731986)
func reset() -> void:
	disappear_sent = 0


# @orig_method: 0x0077FD79 CMapActionRabbitDisappear::Execute
# @c_ref: ca_part1.c:sub_77FD79 (L731989-732013)
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	var hidden: int = 0
	if query_cb.is_valid():
		hidden = int(query_cb.call(QUERY_IS_HIDDEN, 0))
	if hidden != 0:
		is_bound_state = 2
		return true
	if disappear_sent != 0:
		if query_cb.is_valid():
			hidden = int(query_cb.call(QUERY_IS_HIDDEN, 0))
		if hidden != 0:
			is_bound_state = 2
			return true
		is_bound_state = 1
		return false
	if send_cmd_cb.is_valid() and bool(send_cmd_cb.call(CMD_DISAPPEAR, 0)):
		disappear_sent = 1
	is_bound_state = 1
	return false
