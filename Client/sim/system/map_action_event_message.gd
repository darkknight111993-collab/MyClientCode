# @orig_class: CMapActionEventMessage
# @c_ref: ca_part1.c:sub_771603 (L719723-719729 ctor), sub_7715CF (L719715-719720 dtor -> sub_77158A L719707-719712)
# @status: partial
class_name MapActionEventMessage
extends MapAction

# Embedded payload struct initialized by sub_771530(this+7) and freed by sub_77158A(this+7):
# 2 strings (offset +0, +9 dwords) and 1 vector (+18 dwords)
var c_payload_str_0: String = ""
var c_payload_str_9: String = ""
var c_payload_list_18: Array = []

# Local wrapper fields
var message_id: int = 0
var message_text: String = ""
var display_ms: int = 2000
var elapsed_ms: int = 0


# @orig_method: 0x00771603 CMapActionEventMessage::CMapActionEventMessage
# @c_ref: ca_part1.c:sub_771603 (L719723-719729)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	c_payload_str_0 = ""
	c_payload_str_9 = ""
	c_payload_list_18 = []
	message_id = 0
	message_text = ""
	display_ms = 2000
	elapsed_ms = 0


# @orig_method: 0x007715CF CMapActionEventMessage::~CMapActionEventMessage
# @c_ref: ca_part1.c:sub_7715CF (L719715-719720)
func dispose() -> void:
	c_payload_str_0 = ""
	c_payload_str_9 = ""
	c_payload_list_18.clear()
	is_bound_state = 0


# @c_ref: ca_part1.c:sub_771463 (vtable+16): sends packet 125 sub-opcode 29 with serialized event payload (sub_97A501)
const PACKET_OPCODE: int = 125
const PACKET_SUB_OPCODE_EVENT_MESSAGE: int = 29

var last_packet: Dictionary = {}
var send_packet_cb: Callable = Callable() # sub_888609


# @orig_method: 0x00771463 CMapActionEventMessage::DispatchEventPacket (+16)
func dispatch_event_packet_c(match_key: int = 0, npc_id: int = -1) -> Dictionary:
	last_packet = {
		"opcode": PACKET_OPCODE,
		"sub_opcode": PACKET_SUB_OPCODE_EVENT_MESSAGE,
		"match_key": match_key,
		"npc_id": (npc_id if npc_id >= 0 else action_id) & 0xFFFF,
		"str_0": c_payload_str_0,
		"str_9": c_payload_str_9,
		"message_id": message_id,
		"message_text": message_text,
	}
	if send_packet_cb.is_valid():
		send_packet_cb.call(last_packet)
	return last_packet


# TODO_VERIFY: full C XML parser (sub_771656, 233L) not yet ported; local timer wrapper retained.
func execute(delta_ms: int) -> bool:
	if elapsed_ms == 0 and last_packet.is_empty():
		dispatch_event_packet_c()
	elapsed_ms += maxi(delta_ms, 0)
	if elapsed_ms >= display_ms:
		is_bound_state = 2
		return true
	is_bound_state = 1
	return false

