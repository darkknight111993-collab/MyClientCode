# @orig_class: CMapActionObjState
# @c_ref: ca_part1.c:sub_7739BC (L721330-721364 ctor), sub_773A50 (L721367-721372 dtor), sub_773F7D (L721567-721589 pkt 125/21)
# @status: partial
class_name MapActionObjState
extends MapAction

# Verified from sub_773F7D (ca_part1.c:721576-721583): packet opcode 125, sub-opcode 21
const PACKET_OPCODE: int = 125
const PACKET_SUB_OPCODE_OBJ_STATE: int = 21

# Exact C layout defaults initialized in sub_7739BC (ca_part1.c:721334-721362)
var c_field_7: int = 0
var c_fields_8_25: Array[int] = []  # 18 ints all initialized to -1 (including this[12..13])
var c_field_26: int = 0
var c_field_27: int = 0
var c_field_28: int = 0
var c_field_29: int = 0
var c_field_30: int = -1
var c_str_31: String = ""           # std::string at this+31 (cap 15, len 0)

# Local wrapper fields
var target_object_id: int = -1
var new_state: int = 0
var applied: bool = false
var last_packet: Dictionary = {}
var send_packet_cb: Callable = Callable()


# @orig_method: 0x007739BC CMapActionObjState::CMapActionObjState
# @c_ref: ca_part1.c:sub_7739BC (L721330-721364)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	c_field_7 = 0
	c_fields_8_25 = []
	for _i: int in range(18):
		c_fields_8_25.append(-1)
	c_field_26 = 0
	c_field_27 = 0
	c_field_28 = 0
	c_field_29 = 0
	c_field_30 = -1
	c_str_31 = ""
	target_object_id = -1
	new_state = 0
	applied = false
	last_packet = {}


# @orig_method: 0x00773A50 CMapActionObjState::~CMapActionObjState
# @c_ref: ca_part1.c:sub_773A50 (L721367-721372)
func dispose() -> void:
	c_str_31 = ""
	is_bound_state = 0


# @orig_method: 0x00773AA7 CMapActionObjState::ParseXml (+12)
# @c_ref: ca_part1.c:sub_773AA7 (L721380-721560): parses XML attributes starting with "speed" into this+32 (c_fields_8_25[0])
func parse_xml_attrs_c(attrs: Dictionary) -> void:
	if attrs.has("speed") and c_fields_8_25.size() > 0:
		c_fields_8_25[0] = int(attrs.get("speed", -1))
	if attrs.has("state"):
		new_state = int(attrs.get("state", new_state))
		if c_fields_8_25.size() > 3:
			c_fields_8_25[3] = 1


# @orig_method: 0x00773135 CMapActionObjState::Execute (+24)
# @c_ref: Drive vtables.txt CMapActionObjState +24 = sub_773135 (NOTE: sub_773F7D is CMapActionOrderScript::Execute, not CMapActionObjState)
# TODO_VERIFY: full 331L NPC state-change packet serialization inside sub_773135.
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	var has_change: bool = c_fields_8_25.size() > 3 and c_fields_8_25[3] != 0
	if has_change:
		last_packet = {
			"opcode": PACKET_OPCODE,
			"sub_opcode": PACKET_SUB_OPCODE_OBJ_STATE,
			"target_object_id": target_object_id,
			"new_state": new_state,
		}
		if send_packet_cb.is_valid():
			send_packet_cb.call(last_packet)
	applied = true
	is_bound_state = 2
	return true

