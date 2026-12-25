# @orig_class: CMapActionSay
# @c_ref: ca_part1.c:sub_774F83 (L722306-722314 ctor), sub_774FB9 (L722317-722322 dtor), sub_774EB0 (L722267-722303 pkt 125/0), sub_77500C (L722334-722377 XML list)
# @status: verified
class_name MapActionSay
extends MapAction

# Verified from sub_774EB0 (ca_part1.c:722286-722293): packet opcode 125, sub-opcode 0
const PACKET_OPCODE: int = 125
const PACKET_SUB_OPCODE_SAY: int = 0

var say_messages: Array[String] = [] # std::vector<std::string> at this[7..9]
var speaker_id: int = -1
var dialogue_text: String = ""
var duration_ms: int = 2000
var elapsed_ms: int = 0
var last_packet: Dictionary = {}
var send_packet_cb: Callable = Callable()


# @orig_method: 0x00774F83 CMapActionSay::CMapActionSay
# @c_ref: ca_part1.c:sub_774F83 (L722306-722314)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	say_messages = []
	speaker_id = -1
	dialogue_text = ""
	duration_ms = 2000
	elapsed_ms = 0
	last_packet = {}


# @orig_method: 0x00774FB9 CMapActionSay::~CMapActionSay
# @c_ref: ca_part1.c:sub_774FB9 (L722317-722322)
func dispose() -> void:
	say_messages.clear()
	is_bound_state = 0


# @orig_method: 0x00774EB0 CMapActionSay::BuildSayPacket
# @c_ref: ca_part1.c:sub_774EB0 (L722267-722303): picks random entry from say_messages, emits pkt 125 sub 0 if non-empty
func build_say_packet(match_key: int, npc_id: int, rand_val: int = 0) -> Dictionary:
	var chosen: String = dialogue_text
	if not say_messages.is_empty():
		chosen = say_messages[absi(rand_val) % say_messages.size()]
	if chosen.is_empty():
		return {}
	return {
		"opcode": PACKET_OPCODE,
		"sub_opcode": PACKET_SUB_OPCODE_SAY,
		"match_key": match_key,
		"npc_id": npc_id,
		"message": chosen,
	}


func execute(delta_ms: int) -> bool:
	if elapsed_ms == 0:
		var pkt: Dictionary = build_say_packet(0, speaker_id)
		if not pkt.is_empty():
			last_packet = pkt
			if send_packet_cb.is_valid():
				send_packet_cb.call(pkt)
	elapsed_ms += maxi(delta_ms, 0)
	if elapsed_ms >= duration_ms:
		is_bound_state = 2
		return true
	is_bound_state = 1
	return false
