# @orig_class: CMapActionRabbitTransfer
# @c_ref: ca_part1.c:sub_77FFDF (L732147-732159 ctor), sub_780025 (L732162-732166 dtor), sub_77FF1A (L732089-732106 reset/pick), sub_77FF50 (L732109-732144 execute), sub_780072 (L732178-732260 XML aPos/aAllowdelay)
# @status: verified
class_name MapActionRabbitTransfer
extends MapAction

# Verified from sub_77FF50 & sub_780072 (ca_part1.c:L732123-732228)
const MAX_POS_X: int = 0xE # 14 (v16 <= 0xE)
const MAX_POS_Y: int = 0xC # 12 (v17 <= 0xC)
const QUERY_IS_HIDDEN: int = 11
const QUERY_TRANSFER_DONE: int = 13
const QUERY_TRANSFER_OK: int = 14
const CMD_TRANSFER: int = 3
const CMD_FALLBACK: int = 4
const CMD_FALLBACK_ARG: int = 2

# Exact C layout (sub_77FFDF): this[7..12], this[14] = 0
var target_y: int = 0                 # this[7]
var target_x: int = 0                 # this[8]
var allow_delay_ms: int = 0           # this[9] (XML aAllowdelay in sub_780072)
var pos_list: Array[Vector2i] = []    # this[10..12] (8B pairs, freed via sub_4127DD)
var transfer_sent: int = 0            # this[14]

# Callbacks for CScriptObject vtable+44 (command) and vtable+48 (query)
var send_cmd_cb: Callable = Callable() # (cmd: int, arg: Variant) -> void
var query_cb: Callable = Callable()    # (query_id: int, arg: int) -> int


# @orig_method: 0x0077FFDF CMapActionRabbitTransfer::CMapActionRabbitTransfer
# @c_ref: ca_part1.c:sub_77FFDF (L732147-732159)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	target_y = 0
	target_x = 0
	allow_delay_ms = 0
	pos_list = []
	transfer_sent = 0


# @orig_method: 0x00780025 CMapActionRabbitTransfer::~CMapActionRabbitTransfer
# @c_ref: ca_part1.c:sub_780025 (L732162-732166)
func dispose() -> void:
	pos_list.clear()
	transfer_sent = 0
	is_bound_state = 0


# @orig_method: 0x00780072 CMapActionRabbitTransfer::AddPositionAttr
# @c_ref: ca_part1.c:sub_780072 (L732217-732228)
func add_pos_if_valid(x: int, y: int) -> bool:
	if x >= 0 and x <= MAX_POS_X and y >= 0 and y <= MAX_POS_Y:
		pos_list.append(Vector2i(x, y))
		return true
	return false


# @orig_method: 0x0077FF1A CMapActionRabbitTransfer::Reset
# @c_ref: ca_part1.c:sub_77FF1A (L732089-732106)
func reset(rand_val: int = 0) -> void:
	if not pos_list.is_empty():
		var picked: Vector2i = pos_list[absi(rand_val) % pos_list.size()]
		target_x = picked.x
		target_y = picked.y
		transfer_sent = 0


# @orig_method: 0x0077FF50 CMapActionRabbitTransfer::Execute
# @c_ref: ca_part1.c:sub_77FF50 (L732109-732144)
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if transfer_sent == 0:
		var hidden: int = 0
		if query_cb.is_valid():
			hidden = int(query_cb.call(QUERY_IS_HIDDEN, 0))
		if hidden != 0:
			if send_cmd_cb.is_valid():
				send_cmd_cb.call(CMD_TRANSFER, Vector2i(target_x, target_y))
			transfer_sent = 1
		is_bound_state = 1
		return false
	var done: int = 0
	if query_cb.is_valid():
		done = int(query_cb.call(QUERY_TRANSFER_DONE, 0))
	if done == 0:
		is_bound_state = 1
		return false
	var ok: int = 0
	if query_cb.is_valid():
		ok = int(query_cb.call(QUERY_TRANSFER_OK, 0))
	if ok == 0 and send_cmd_cb.is_valid():
		send_cmd_cb.call(CMD_FALLBACK, CMD_FALLBACK_ARG)
	is_bound_state = 2
	return true
