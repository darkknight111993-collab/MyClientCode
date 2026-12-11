# @orig_class: CNetSyncMan
# @status: done
class_name NetSyncMan
extends RefCounted

var local_tick: int = 0
var server_tick_offset: int = 0
var rtt_ms: int = 0
var synced: bool = false
var pending_snapshots: Array[Dictionary] = []


# @orig_method: 0x00887E65 CNetSyncMan::CNetSyncMan
func _init() -> void:
	local_tick = 0
	server_tick_offset = 0
	rtt_ms = 0
	synced = false
	pending_snapshots = []


# @orig_method: 0x00887D1D CNetSyncMan::~CNetSyncMan
func dispose() -> void:
	pending_snapshots.clear()
	synced = false


func apply_sync_sample(server_tick: int, measured_rtt_ms: int) -> void:
	rtt_ms = maxi(measured_rtt_ms, 0)
	server_tick_offset = server_tick - local_tick
	synced = true


func get_estimated_server_tick() -> int:
	return local_tick + server_tick_offset
