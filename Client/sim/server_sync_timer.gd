# @orig_class: CServerSyncTimer
# @status: done
class_name ServerSyncTimer
extends RefCounted

const MS_PER_SEC: int = 1000

var _clock_source: Callable = Callable()
var local_start_ms: int = 0
var server_base_sec: int = 0


func _init(clock_source: Callable = Callable()) -> void:
	_clock_source = clock_source
	local_start_ms = time_get_time()
	server_base_sec = 0


static func u32(v: int) -> int:
	return v & 0xFFFFFFFF


static func elapsed_u32(now_ms: int, prev_ms: int) -> int:
	return (now_ms - prev_ms) & 0xFFFFFFFF


func set_clock_source(clock_source: Callable) -> void:
	_clock_source = clock_source


func time_get_time() -> int:
	if _clock_source.is_valid():
		return u32(int(_clock_source.call()))
	return u32(Time.get_ticks_msec())


func reset(now_ms: int = -1) -> void:
	local_start_ms = time_get_time() if now_ms < 0 else u32(now_ms)


# @orig_method: 0x0094439E CServerSyncTimer::SetServerTime
func set_server_time(base_sec: int) -> int:
	server_base_sec = base_sec
	local_start_ms = time_get_time()
	return local_start_ms


# @orig_method: 0x0094448B CServerSyncTimer::GetSyncedTime
func get_sync_elapsed_sec() -> int:
	return int(elapsed_u32(time_get_time(), local_start_ms) / MS_PER_SEC)


func get_synced_time_sec() -> int:
	return server_base_sec + get_sync_elapsed_sec()
