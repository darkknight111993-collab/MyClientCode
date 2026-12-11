# @orig_class: CServerSyncTimer
class_name TestServerSyncTimer
extends RefCounted

var _failures: Array[String] = []
var _mock_ms: int = 0


func _now() -> int:
	return _mock_ms


func _expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual != expected:
		_failures.append("%s: expected=%s actual=%s" % [label, str(expected), str(actual)])


func run() -> Array[String]:
	_failures.clear()
	_mock_ms = 0xFFFFFC18
	var timer := ServerSyncTimer.new(_now)
	var start_ms: int = timer.set_server_time(100)
	_expect_eq(start_ms, 0xFFFFFC18, "sync_timer.start_ms")
	_mock_ms = 0x000003E8
	_expect_eq(timer.get_sync_elapsed_sec(), 2, "sync_timer.wrap_elapsed_sec")
	_expect_eq(timer.get_synced_time_sec(), 102, "sync_timer.synced_time_sec")
	return _failures
