# @orig_class: CMapActionWriggleState
# @c_ref: ca_part1.c:sub_7A75B3 (L769551-769574 ctor), sub_7A7620 (L769577-769582 dtor), sub_7A7677 (L769594-769686 XML attrs), sub_7A7232 (L769405-769548 execute pkt 170 sub 1/5/6/7/8/9/10)
# @status: verified
class_name MapActionWriggleState
extends MapAction

# Verified from sub_7A7232 (ca_part1.c:L769432-769545): packet opcode 170 with sub-opcodes 1, 5, 6, 7, 8, 9, 10
const PACKET_OPCODE: int = 170
const SUB_SPEED: int = 1
const SUB_COLLISION_BASE: int = 5
const SUB_COLLISION_SIZE: int = 6
const SUB_CENTER_BASE: int = 7
const SUB_COLLISION_FLAGS: int = 8
const SUB_VANISH: int = 9
const SUB_DISAPPEAR: int = 10

const COLLISION_FLAG_USER: int = 0
const COLLISION_FLAG_BOMB: int = 1
const COLLISION_FLAG_FLAME: int = 2

# Exact C layout (sub_7A75B3, ca_part1.c:L769555-769572)
var field_7: int = 0              # this[7] = 0
var speed: int = -1               # this[8] (+32) = -1 (aSpeed)
var collision_size_x: int = -1    # this[9] (+36) = -1 (aCollisionsize)
var collision_size_y: int = -1    # this[10] (+40) = -1
var collision_base_x: int = -1    # this[11] (+44) = -1 (aCollisionbase)
var collision_base_y: int = -1    # this[12] (+48) = -1
var center_base_x: int = -1       # this[13] (+52) = -1 (aCenterbase)
var center_base_y: int = -1       # this[14] (+56) = -1
var collision_user: int = -1      # this[15] (+60) = -1 (aCollisionuser)
var collision_bomb: int = -1      # this[16] (+64) = -1 (aCollisionbomb)
var collision_flame: int = -1     # this[17] (+68) = -1 (aCollisionflame)
var vanish: int = 0               # this[18] (+72) = 0 (aVanish)
var disappear: int = 0            # this[19] (+76) = 0 (aDisappear)
var state_str: String = ""        # this[20..26] (+80) std::string

var emitted_packets: Array[Dictionary] = []
var send_packet_cb: Callable = Callable() # sub_888609


# @orig_method: 0x007A75B3 CMapActionWriggleState::CMapActionWriggleState
# @c_ref: ca_part1.c:sub_7A75B3 (L769551-769574)
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	field_7 = 0
	speed = -1
	collision_size_x = -1
	collision_size_y = -1
	collision_base_x = -1
	collision_base_y = -1
	center_base_x = -1
	center_base_y = -1
	collision_user = -1
	collision_bomb = -1
	collision_flame = -1
	vanish = 0
	disappear = 0
	state_str = ""
	emitted_packets = []


# @orig_method: 0x007A7620 CMapActionWriggleState::~CMapActionWriggleState
# @c_ref: ca_part1.c:sub_7A7620 (L769577-769582)
func dispose() -> void:
	state_str = ""
	emitted_packets.clear()
	is_bound_state = 0


func _emit_pkt(pkt: Dictionary) -> void:
	emitted_packets.append(pkt)
	if send_packet_cb.is_valid():
		send_packet_cb.call(pkt)


# @orig_method: 0x007A7232 CMapActionWriggleState::Execute
# @c_ref: ca_part1.c:sub_7A7232 (L769405-769548)
func execute(delta_ms: int, npc_id: int = -1) -> bool:
	var _dt: int = delta_ms
	emitted_packets.clear()
	var target_npc_id: int = (npc_id if npc_id >= 0 else action_id) & 0xFFFF

	if speed != -1:
		_emit_pkt({"opcode": PACKET_OPCODE, "npc_id": target_npc_id, "sub_opcode": SUB_SPEED, "speed": speed & 0xFF})
	if collision_size_x != -1 and collision_size_y != -1:
		_emit_pkt({"opcode": PACKET_OPCODE, "npc_id": target_npc_id, "sub_opcode": SUB_COLLISION_SIZE, "x": collision_size_x & 0xFFFF, "y": collision_size_y & 0xFFFF})
	if collision_base_x != -1 or collision_base_y != -1:
		_emit_pkt({"opcode": PACKET_OPCODE, "npc_id": target_npc_id, "sub_opcode": SUB_COLLISION_BASE, "x": collision_base_x & 0xFFFF, "y": collision_base_y & 0xFFFF})
	if center_base_x != -1 or center_base_y != -1:
		_emit_pkt({"opcode": PACKET_OPCODE, "npc_id": target_npc_id, "sub_opcode": SUB_CENTER_BASE, "x": center_base_x & 0xFFFF, "y": center_base_y & 0xFFFF})
	if collision_user != -1:
		_emit_pkt({"opcode": PACKET_OPCODE, "npc_id": target_npc_id, "sub_opcode": SUB_COLLISION_FLAGS, "flag_index": COLLISION_FLAG_USER, "value": collision_user & 0xFF})
	if collision_bomb != -1:
		_emit_pkt({"opcode": PACKET_OPCODE, "npc_id": target_npc_id, "sub_opcode": SUB_COLLISION_FLAGS, "flag_index": COLLISION_FLAG_BOMB, "value": collision_bomb & 0xFF})
	if collision_flame != -1:
		_emit_pkt({"opcode": PACKET_OPCODE, "npc_id": target_npc_id, "sub_opcode": SUB_COLLISION_FLAGS, "flag_index": COLLISION_FLAG_FLAME, "value": collision_flame & 0xFF})
	if vanish != 0:
		_emit_pkt({"opcode": PACKET_OPCODE, "npc_id": target_npc_id, "sub_opcode": SUB_VANISH})
	if disappear != 0:
		_emit_pkt({"opcode": PACKET_OPCODE, "npc_id": target_npc_id, "sub_opcode": SUB_DISAPPEAR})

	is_bound_state = 2
	return true
