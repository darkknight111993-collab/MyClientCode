# @orig_class: CMapActionOrderScript
# @c_ref: ca_part1.c:sub_773FFE (L721592-721600 ctor), sub_774038 (L721603-721608 dtor), sub_77408F (L721620-721653 XML "func" attr)
# @status: partial
class_name MapActionOrderScript
extends MapAction

# Verified from sub_77408F (ca_part1.c:721633): parses XML attribute "func" (aFunc) into std::string at this+7
const XML_ATTR_FUNC: String = "func"

var script_command: String = "" # std::string at this+7 (this[12]=15, this[11]=0, byte[28]=0 in sub_773FFE)
var executed: bool = false


# @orig_method: 0x00773FFE CMapActionOrderScript::CMapActionOrderScript
# @c_ref: ca_part1.c:sub_773FFE (L721592-721600)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	script_command = ""
	executed = false


# @orig_method: 0x00774038 CMapActionOrderScript::~CMapActionOrderScript
# @c_ref: ca_part1.c:sub_774038 (L721603-721608)
func dispose() -> void:
	script_command = ""
	is_bound_state = 0


# Verified from Drive vtables.txt (+24 = sub_773F7D) & ca_part1.c:sub_773F7D: packet 125 sub-opcode 21 + script_command string
const PACKET_OPCODE: int = 125
const PACKET_SUB_OPCODE_ORDER_SCRIPT: int = 21

var last_packet: Dictionary = {}
var send_packet_cb: Callable = Callable() # sub_888609


# @orig_method: 0x0077408F CMapActionOrderScript::ParseXml (+12)
func parse_xml_func_c(attrs: Dictionary) -> bool:
	script_command = str(attrs.get(XML_ATTR_FUNC, ""))
	return not script_command.is_empty()


# @orig_method: 0x00773F7D CMapActionOrderScript::Execute (+24)
# @c_ref: ca_part1.c:sub_773F7D (L721567-721589): if !script_command.is_empty(), emits pkt 125 sub-opcode 21 + func string
func execute(delta_ms: int, match_key: int = 0, owner_id: int = -1) -> bool:
	var _dt: int = delta_ms
	last_packet = {}
	executed = not script_command.is_empty()
	if executed:
		last_packet = {
			"opcode": PACKET_OPCODE,
			"sub_opcode": PACKET_SUB_OPCODE_ORDER_SCRIPT,
			"match_key": match_key,
			"owner_id": (owner_id if owner_id >= 0 else action_id) & 0xFFFF,
			"func": script_command,
		}
		if send_packet_cb.is_valid():
			send_packet_cb.call(last_packet)
	is_bound_state = 2
	return true

