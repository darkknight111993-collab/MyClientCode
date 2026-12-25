# @orig_class: CMapActionChageBGM
# @c_ref: ca_part1.c:sub_76E248 (L717698-717707 ctor), sub_76E28A (L717710-717715 dtor), sub_76E2E1 (L717727-717769 XML aBgm parse + sub_673244 resolve), sub_76E1AD (L717671-717695 execute pkt 125/33)
# @status: verified
class_name MapActionChageBGM
extends MapAction

# Verified from sub_76E1AD (ca_part1.c:L717683-717690): packet opcode 125, sub-opcode 33, uint32 bgm_id
const PACKET_OPCODE: int = 125
const PACKET_SUB_OPCODE_CHANGE_BGM: int = 33

# Exact C layout (sub_76E248): this[7..13] std::string bgm_name, this[14] = -1 bgm_id
var bgm_name: String = "" # this[7..13]
var bgm_id: int = -1      # this[14]
var last_packet: Dictionary = {}
var resolve_bgm_id_cb: Callable = Callable() # sub_673244(dword_E6083C, bgm_name)
var send_packet_cb: Callable = Callable()    # sub_888609


# @orig_method: 0x0076E248 CMapActionChageBGM::CMapActionChageBGM
# @c_ref: ca_part1.c:sub_76E248 (L717698-717707)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	bgm_name = ""
	bgm_id = -1
	last_packet = {}


# @orig_method: 0x0076E28A CMapActionChageBGM::~CMapActionChageBGM
# @c_ref: ca_part1.c:sub_76E28A (L717710-717715)
func dispose() -> void:
	bgm_name = ""
	bgm_id = -1
	is_bound_state = 0


# @orig_method: 0x0076E2E1 CMapActionChageBGM::ParseXml
# @c_ref: ca_part1.c:sub_76E2E1 (L717727-717769)
func parse_bgm_attr(p_bgm_name: String) -> int:
	bgm_name = p_bgm_name
	if resolve_bgm_id_cb.is_valid():
		bgm_id = int(resolve_bgm_id_cb.call(bgm_name))
	return bgm_id


# @orig_method: 0x0076E1AD CMapActionChageBGM::BuildPacket
# @c_ref: ca_part1.c:sub_76E1AD (L717671-717695)
func build_change_bgm_packet(match_key: int, npc_id: int) -> Dictionary:
	return {
		"opcode": PACKET_OPCODE,
		"sub_opcode": PACKET_SUB_OPCODE_CHANGE_BGM,
		"match_key": match_key,
		"npc_id": npc_id & 0xFFFF,
		"bgm_id": bgm_id,
	}


# @orig_method: 0x0076E1AD CMapActionChageBGM::Execute
# @c_ref: ca_part1.c:sub_76E1AD (L717671-717695)
func execute(delta_ms: int, match_key: int = 0, npc_id: int = -1) -> bool:
	var _dt: int = delta_ms
	var target_npc_id: int = npc_id if npc_id >= 0 else action_id
	last_packet = build_change_bgm_packet(match_key, target_npc_id)
	if send_packet_cb.is_valid():
		send_packet_cb.call(last_packet)
	is_bound_state = 2
	return true
