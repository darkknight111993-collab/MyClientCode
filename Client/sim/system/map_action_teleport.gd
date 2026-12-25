# @orig_class: CMapActionTeleport
# @c_ref: ca_part1.c:sub_77675C (L723766-723775 ctor), sub_776796 (L723778-723783 dtor), sub_7767E9 (L723795-723833 parse pos), sub_7768BE (L723836-723905 parse pos list), sub_776A0F (L723908-724044 parse bounds)
# @status: partial
class_name MapActionTeleport
extends MapAction

var target_object_id: int = -1
var target_pos_index: int = -1           # this[7] = -1 in sub_77675C
var candidate_positions: Array[Vector2i] = [] # this[8..10] vector of (x, y) from XML "pos" ("%d%*c%d")
var bounds_left: int = 0                 # this[12] in sub_776A0F ("left")
var bounds_top: int = 0                  # this[13] in sub_776A0F ("top")
var bounds_right: int = 0                # this[14] in sub_776A0F ("right")
var bounds_bottom: int = 0               # this[15] in sub_776A0F ("bottom")
var destination_tile: Vector2i = Vector2i.ZERO
var teleported: bool = false


# @orig_method: 0x0077675C CMapActionTeleport::CMapActionTeleport
# @c_ref: ca_part1.c:sub_77675C (L723766-723775)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	target_object_id = -1
	target_pos_index = -1
	candidate_positions = []
	bounds_left = 0
	bounds_top = 0
	bounds_right = 0
	bounds_bottom = 0
	destination_tile = Vector2i.ZERO
	teleported = false


# @orig_method: 0x00776796 CMapActionTeleport::~CMapActionTeleport
# @c_ref: ca_part1.c:sub_776796 (L723778-723783): clears vector this+8
func dispose() -> void:
	candidate_positions.clear()
	is_bound_state = 0


# @c_ref: ca_part1.c:sub_77666E (vtable+24): sends packet 125 sub-opcode 27 (match_key, npc_id, 27, x, y)
const PACKET_OPCODE: int = 125
const PACKET_SUB_OPCODE_TELEPORT: int = 27

var last_packet: Dictionary = {}
var send_packet_cb: Callable = Callable() # sub_888609


# @orig_method: 0x007767E9 CMapActionTeleport::ParsePos
func parse_pos_c(pos_str: String) -> Vector2i:
	var sep_idx: int = pos_str.find(",")
	if sep_idx < 0:
		sep_idx = pos_str.find(" ")
	if sep_idx < 0:
		return Vector2i.ZERO
	var pt: Vector2i = Vector2i(int(pos_str.substr(0, sep_idx).strip_edges()), int(pos_str.substr(sep_idx + 1).strip_edges()))
	candidate_positions.append(pt)
	return pt


# @orig_method: 0x00776A0F CMapActionTeleport::ParseBounds
func parse_bounds_c(attrs: Dictionary) -> void:
	bounds_left = int(attrs.get("left", bounds_left))
	bounds_top = int(attrs.get("top", bounds_top))
	bounds_right = int(attrs.get("right", bounds_right))
	bounds_bottom = int(attrs.get("bottom", bounds_bottom))


# @orig_method: 0x0077666E CMapActionTeleport::Execute (+24)
# @c_ref: ca_part1.c:sub_77666E: resolves destination from candidate_positions/destination_tile and emits pkt 125 sub 27
func execute(delta_ms: int, match_key: int = 0, npc_id: int = -1) -> bool:
	var _dt: int = delta_ms
	if target_pos_index >= 0 and target_pos_index < candidate_positions.size():
		destination_tile = candidate_positions[target_pos_index]
	elif not candidate_positions.is_empty():
		destination_tile = candidate_positions[0]
	last_packet = {
		"opcode": PACKET_OPCODE,
		"sub_opcode": PACKET_SUB_OPCODE_TELEPORT,
		"match_key": match_key,
		"npc_id": (npc_id if npc_id >= 0 else action_id) & 0xFFFF,
		"x": destination_tile.x & 0xFFFF,
		"y": destination_tile.y & 0xFFFF,
	}
	if send_packet_cb.is_valid():
		send_packet_cb.call(last_packet)
	teleported = true
	is_bound_state = 2
	return true

