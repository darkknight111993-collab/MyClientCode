# @orig_class: CMapActionSetGameArea
# @c_ref: ca_part1.c:sub_775108 (L722380-722386 ctor), sub_775138 (L722389-722393 dtor), sub_77517B (L722405-722434 pkt 125/31), sub_775218 (L722437-722460 XML attr)
# @status: verified
class_name MapActionSetGameArea
extends MapAction

# Verified from sub_77517B (ca_part1.c:722423-722428): packet opcode 125, sub-opcode 31, uint8 area_flag
const PACKET_OPCODE: int = 125
const PACKET_SUB_OPCODE_SET_GAME_AREA: int = 31

var area_flag: int = 0 # this[7] = 0 in sub_775108, sent as uint8 in sub_77517B
var playable_rect: Rect2i = Rect2i(0, 0, 15, 13)
var applied: bool = false
var last_packet: Dictionary = {}
var send_packet_cb: Callable = Callable()


# @orig_method: 0x00775108 CMapActionSetGameArea::CMapActionSetGameArea
# @c_ref: ca_part1.c:sub_775108 (L722380-722386)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	area_flag = 0
	playable_rect = Rect2i(0, 0, 15, 13)
	applied = false
	last_packet = {}


# @orig_method: 0x00775138 CMapActionSetGameArea::~CMapActionSetGameArea
# @c_ref: ca_part1.c:sub_775138 (L722389-722393)
func dispose() -> void:
	is_bound_state = 0


# @orig_method: 0x0077517B CMapActionSetGameArea::BuildPacket
# @c_ref: ca_part1.c:sub_77517B (L722405-722434)
func build_set_area_packet(match_key: int, npc_id: int) -> Dictionary:
	return {
		"opcode": PACKET_OPCODE,
		"sub_opcode": PACKET_SUB_OPCODE_SET_GAME_AREA,
		"match_key": match_key,
		"npc_id": npc_id,
		"area_flag": area_flag & 0xFF,
	}


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	last_packet = build_set_area_packet(0, action_id)
	if send_packet_cb.is_valid():
		send_packet_cb.call(last_packet)
	applied = true
	is_bound_state = 2
	return true
