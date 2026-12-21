# @orig_class: CGameMsgCache
# @c_ref: game_screen_matrix.md (CGameMsgCache)
# @status: done
class_name GameMsgCache
extends RefCounted

var queued_packets: Array[Dictionary] = []
var max_cache_size: int = 256


# @c_ref: CGameMsgCache::CGameMsgCache
func _init(p_max_size: int = 256) -> void:
	max_cache_size = maxi(16, p_max_size)
	queued_packets = []


func push_packet(opcode: int, payload: Dictionary) -> void:
	if queued_packets.size() >= max_cache_size:
		queued_packets.pop_front()
	queued_packets.append({"opcode": opcode, "payload": payload})


func drain() -> Array[Dictionary]:
	var out: Array[Dictionary] = queued_packets.duplicate()
	queued_packets.clear()
	return out
