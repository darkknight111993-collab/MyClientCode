# @orig_class: CMapActionCreateEffectArea
# @c_ref: ca_part1.c:sub_76ED4E (L718124-718130 ctor), sub_76ED82 (L718133-718137 dtor), sub_76EDA6 (L718140-718143), sub_76EDF7 (L718167-718219 pkt 125/37), sub_76EF0E (L718222-718241 pull/push)
# @status: verified
class_name MapActionCreateEffectArea
extends MapAction

# Verified from sub_76EDF7 (ca_part1.c:718204-718209): packet opcode 125, sub-opcode 37
const PACKET_OPCODE: int = 125
const PACKET_SUB_OPCODE_CREATE_EFFECT_AREA: int = 37
# Verified from sub_76EF0E (ca_part1.c:718233-718238): "pull" -> 0, "push" -> 1, else -1
const EFFECT_DIR_PULL: int = 0
const EFFECT_DIR_PUSH: int = 1
const EFFECT_DIR_INVALID: int = -1

var c_field_19: int = 0 # returned by sub_76EDA6
var area_rect: Rect2i = Rect2i()
var effect_id: int = 0
var duration_ms: int = 1000
var elapsed_ms: int = 0
var last_packet: Dictionary = {}
var send_packet_cb: Callable = Callable()


# @orig_method: 0x0076ED4E CMapActionCreateEffectArea::CMapActionCreateEffectArea
# @c_ref: ca_part1.c:sub_76ED4E (L718124-718130)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	c_field_19 = 0
	area_rect = Rect2i()
	effect_id = 0
	duration_ms = 1000
	elapsed_ms = 0
	last_packet = {}


# @orig_method: 0x0076ED82 CMapActionCreateEffectArea::~CMapActionCreateEffectArea
# @c_ref: ca_part1.c:sub_76ED82 (L718133-718137)
func dispose() -> void:
	is_bound_state = 0


# @orig_method: 0x0076EF0E CMapActionCreateEffectArea::ParseDirection
# @c_ref: ca_part1.c:sub_76EF0E (L718222-718241)
static func parse_effect_direction(dir_text: String) -> int:
	var lowered: String = dir_text.strip_edges().to_lower()
	if lowered == "pull":
		return EFFECT_DIR_PULL
	if lowered == "push":
		return EFFECT_DIR_PUSH
	return EFFECT_DIR_INVALID


# @orig_method: 0x0076EDF7 CMapActionCreateEffectArea::BuildPacket
# @c_ref: ca_part1.c:sub_76EDF7 (L718167-718219)
func build_create_packet(match_key: int, npc_id: int) -> Dictionary:
	return {
		"opcode": PACKET_OPCODE,
		"sub_opcode": PACKET_SUB_OPCODE_CREATE_EFFECT_AREA,
		"match_key": match_key,
		"npc_id": npc_id,
		"effect_id": effect_id,
		"area_rect": area_rect,
		"duration_ms": duration_ms,
	}


func execute(delta_ms: int) -> bool:
	if elapsed_ms == 0:
		last_packet = build_create_packet(0, action_id)
		if send_packet_cb.is_valid():
			send_packet_cb.call(last_packet)
	elapsed_ms += maxi(delta_ms, 0)
	if elapsed_ms >= duration_ms:
		is_bound_state = 2
		return true
	is_bound_state = 1
	return false
