# @orig_class: CMapActionDestroyBox
# @c_ref: ca_part1.c:sub_770BF8 (L719282-719290 ctor), sub_770C2F (L719293-719297 dtor), sub_770C72 (L719309-719321 box lookup), sub_770CAB (L719324-719351 pkt 125/30), sub_770D70 (L719354-719397 parse XML "pos")
# @status: verified
class_name MapActionDestroyBox
extends MapAction

# Verified from sub_770CAB (ca_part1.c:719337-719345): packet opcode 125, sub-opcode 30
const PACKET_OPCODE: int = 125
const PACKET_SUB_OPCODE_DESTROY_BOX: int = 30

var target_tile: Vector2i = Vector2i.ZERO # this[7] = x, this[8] = y (0, 0 in sub_770BF8)
var box_id: int = -1                      # this[9] = -1 in sub_770BF8; resolved from tile[39] in sub_770C72
var box_movability: int = MapEnums.EBoxMovability.BOX_FIXED
var destroyed: bool = false
var last_packet: Dictionary = {}
var send_packet_cb: Callable = Callable()


# @orig_method: 0x00770BF8 CMapActionDestroyBox::CMapActionDestroyBox
# @c_ref: ca_part1.c:sub_770BF8 (L719282-719290)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	target_tile = Vector2i.ZERO
	box_id = -1
	destroyed = false
	last_packet = {}


# @orig_method: 0x00770C2F CMapActionDestroyBox::~CMapActionDestroyBox
# @c_ref: ca_part1.c:sub_770C2F (L719293-719297)
func dispose() -> void:
	is_bound_state = 0


# @orig_method: 0x00770CAB CMapActionDestroyBox::Execute
# @c_ref: ca_part1.c:sub_770CAB (L719324-719351): emits opcode 125 sub 30 (match_key, npc_id, 30, box_id, x, y)
func build_destroy_packet(match_key: int, npc_id: int) -> Dictionary:
	return {
		"opcode": PACKET_OPCODE,
		"sub_opcode": PACKET_SUB_OPCODE_DESTROY_BOX,
		"match_key": match_key,
		"npc_id": npc_id,
		"box_id": box_id,
		"tile_x": target_tile.x,
		"tile_y": target_tile.y,
	}


func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	last_packet = build_destroy_packet(0, action_id)
	if send_packet_cb.is_valid():
		send_packet_cb.call(last_packet)
	if tile_grid != null and tile_grid.in_bounds(target_tile.x, target_tile.y):
		destroyed = true
	is_bound_state = 2
	return true
