# @orig_class: CMapActionAirplane
# @c_ref: sub_7529F7, sub_752A2D, sub_752A70 (game_screen_matrix.md: packet 141 trigger, count clamped 0..3)
# @status: done
class_name MapActionAirplane
extends MapAction

const PACKET_OP_AIRPLANE: int = 141
const MAX_AIRPLANE_COUNT: int = 3

var start_tile: Vector2i = Vector2i.ZERO
var end_tile: Vector2i = Vector2i.ZERO
var airplane_count: int = 1
var emitted_packets: Array[Dictionary] = []


# @orig_method: 0x007529F7 CMapActionAirplane::CMapActionAirplane
func _init(p_action_id: int = -1) -> void:
	super._init(p_action_id)
	start_tile = Vector2i.ZERO
	end_tile = Vector2i.ZERO
	airplane_count = 1
	emitted_packets = []


# @orig_method: 0x00752A2D CMapActionAirplane::~CMapActionAirplane
func dispose() -> void:
	is_bound_state = 0
	emitted_packets.clear()


# @c_ref: sub_752A70 (sends packet 141 with airplane count clamped to 0..3 instead of 3000ms stub)
func trigger_airplane_packet(requested_count: int = 1) -> Dictionary:
	var clamped: int = clampi(requested_count, 0, MAX_AIRPLANE_COUNT)
	airplane_count = clamped
	var pkt: Dictionary = {
		"opcode": PACKET_OP_AIRPLANE,
		"action_id": action_id,
		"count": clamped,
		"start_tile": start_tile,
		"end_tile": end_tile,
	}
	emitted_packets.append(pkt)
	is_bound_state = 2
	return pkt


func execute(_delta_ms: int) -> bool:
	trigger_airplane_packet(airplane_count)
	return true
