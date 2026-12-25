# @orig_class: CMapActionShowEffect
# @c_ref: ca_part1.c:sub_7762A7 (L723499-723530 ctor + static map 0/1/2), sub_77529E (L722463-722467 dtor), sub_7759C8 (L722862-722886 XML aCode_0 parse), sub_7754D6 (L722606-722630 execute pkt 125/34)
# @status: verified
class_name MapActionShowEffect
extends MapAction

# Verified from sub_7754D6 (ca_part1.c:L722618-722625): packet opcode 125, sub-opcode 34, uint32 effect_code
const PACKET_OPCODE: int = 125
const PACKET_SUB_OPCODE_SHOW_EFFECT: int = 34

# Verified exact raw strings from Drive strings.txt (0xC5F3B8, 0xC5F3A8, 0xC5F394) & ca_part1.c:sub_7762A7 (L723512-723526):
const EFFECT_CODE_ZZMAN_LUCCI_SHOW: int = 0
const EFFECT_CODE_ZZMAN_HURRY_UP: int = 1
const EFFECT_CODE_MOVE_GAME_AREA_RI: int = 2
const EFFECT_CODE_BY_NAME: Dictionary = {
	"zzmanluccishow": EFFECT_CODE_ZZMAN_LUCCI_SHOW,     # 0xC5F3B8
	"zzmanhurryup": EFFECT_CODE_ZZMAN_HURRY_UP,         # 0xC5F3A8
	"movegamearea_right": EFFECT_CODE_MOVE_GAME_AREA_RI, # 0xC5F394
}

# Exact C layout (sub_7762A7): this[7] = -1
var effect_code: int = -1 # this[7]
var last_packet: Dictionary = {}
var send_packet_cb: Callable = Callable() # sub_888609


# @orig_method: 0x007759C8 CMapActionShowEffect::ParseXml
# @c_ref: ca_part1.c:sub_7759C8 (L722862-722886): looks up XML "code" attribute in EFFECT_CODE_BY_NAME
func parse_effect_code_c(code_name: String) -> int:
	effect_code = int(EFFECT_CODE_BY_NAME.get(code_name, -1))
	return effect_code



# @orig_method: 0x007762A7 CMapActionShowEffect::CMapActionShowEffect
# @c_ref: ca_part1.c:sub_7762A7 (L723499-723530)
func _init(p_action_id: int = -1, p_effect_code: int = -1) -> void:
	super._init(p_action_id)
	effect_code = p_effect_code
	last_packet = {}


# @orig_method: 0x0077529E CMapActionShowEffect::~CMapActionShowEffect
# @c_ref: ca_part1.c:sub_77529E (L722463-722467)
func dispose() -> void:
	effect_code = -1
	is_bound_state = 0


# @orig_method: 0x007754D6 CMapActionShowEffect::BuildPacket
# @c_ref: ca_part1.c:sub_7754D6 (L722606-722630)
func build_show_effect_packet(match_key: int, npc_id: int) -> Dictionary:
	return {
		"opcode": PACKET_OPCODE,
		"sub_opcode": PACKET_SUB_OPCODE_SHOW_EFFECT,
		"match_key": match_key,
		"npc_id": npc_id & 0xFFFF,
		"effect_code": effect_code,
	}


# @orig_method: 0x007754D6 CMapActionShowEffect::Execute
# @c_ref: ca_part1.c:sub_7754D6 (L722606-722630)
func execute(delta_ms: int, match_key: int = 0, npc_id: int = -1) -> bool:
	var _dt: int = delta_ms
	last_packet = {}
	if effect_code != -1:
		var target_npc_id: int = npc_id if npc_id >= 0 else action_id
		last_packet = build_show_effect_packet(match_key, target_npc_id)
		if send_packet_cb.is_valid():
			send_packet_cb.call(last_packet)
	is_bound_state = 2
	return true
