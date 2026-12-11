# @orig_class: CMemMan
# @status: done
class_name MemMan
extends RefCounted

var allocated_bytes: int = 0
var allocation_count: int = 0
var peak_bytes: int = 0


# @orig_method: 0x00A6BBD0 CMemMan::CMemMan
func _init() -> void:
	allocated_bytes = 0
	allocation_count = 0
	peak_bytes = 0


# @orig_method: 0x00A6BE40 CMemMan::DumpStats
func get_stats() -> Dictionary:
	return {
		"allocated_bytes": allocated_bytes,
		"allocation_count": allocation_count,
		"peak_bytes": peak_bytes,
	}


func track_alloc(size_bytes: int) -> void:
	var sz: int = maxi(size_bytes, 0)
	allocated_bytes += sz
	allocation_count += 1
	peak_bytes = maxi(peak_bytes, allocated_bytes)


func track_free(size_bytes: int) -> void:
	allocated_bytes = maxi(allocated_bytes - maxi(size_bytes, 0), 0)
	allocation_count = maxi(allocation_count - 1, 0)
