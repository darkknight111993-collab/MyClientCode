# @orig_class: CBomberPosSendToServer
# @c_ref: ca_part1.c:sub_413A80, sub_413ACC, sub_413B32, sub_413B6F, sub_5AE70E (code_0169.c)
# @status: done
class_name BomberPosSendToServer
extends RefCounted

## Queued bomber position sender owned by CGOGameBomber (this[3146], 32 bytes).
## sub_413A80: initializes timer (this+0), interval float (this+8 = flt_C1092C),
## max batch count (this+12 = 10), and std::vector<Point> (this+16..+24).
## sub_413B32: appends point (x, y) only if queue is empty or point != queue.back().
## sub_413B6F: calls sub_413B32 then nullsub_2() (flush stub in release binary).

const DEFAULT_MAX_BATCH_COUNT: int = 10  # sub_413A80: *(_DWORD *)(this + 12) = 10

var last_reset_sec: float = 0.0          # this+0 (double via sub_4813BD / sub_481387)
var send_interval_sec: float = 0.0       # this+8 (flt_C1092C; exact constant TODO_VERIFY if read from .rdata)
var max_batch_count: int = DEFAULT_MAX_BATCH_COUNT  # this+12 = 10
var queued_positions: Array[Vector2i] = []  # this+16..24 (std::vector<POINT>)


# @orig_method: 0x00413A80 CBomberPosSendToServer::CBomberPosSendToServer
func _init(p_now_sec: float = 0.0) -> void:
	last_reset_sec = p_now_sec
	max_batch_count = DEFAULT_MAX_BATCH_COUNT
	queued_positions.clear()


# @orig_method: 0x00413B32 CBomberPosSendToServer::EnqueuePos
func enqueue_pos(px: int, py: int) -> bool:
	var pt := Vector2i(px, py)
	if not queued_positions.is_empty():
		# sub_A210B0 compares queued_positions.back() != pt
		if queued_positions[queued_positions.size() - 1] == pt:
			return false
	queued_positions.append(pt)
	return true


# @orig_method: 0x00413B6F CBomberPosSendToServer::PushPos
func push_pos(px: int, py: int) -> bool:
	var pushed: bool = enqueue_pos(px, py)
	# sub_413B6F calls nullsub_2() after sub_413B32 in release ca.exe
	return pushed


func drain_positions(p_now_sec: float = 0.0) -> Array[Vector2i]:
	var out: Array[Vector2i] = queued_positions.duplicate()
	queued_positions.clear()
	last_reset_sec = p_now_sec
	return out


func clear() -> void:
	queued_positions.clear()
