# @orig_class: CRabbitCatchCounter
# @status: done
class_name RabbitCatchCounter
extends RefCounted

var caught_by_slot: Dictionary = {}
var total_caught: int = 0


# @orig_method: 0x0077D072 CRabbitCatchCounter::CRabbitCatchCounter
func _init() -> void:
	caught_by_slot = {}
	total_caught = 0


# @orig_method: 0x0077D29A CRabbitCatchCounter::Increment
func increment(slot: int) -> int:
	var n: int = int(caught_by_slot.get(slot, 0)) + 1
	caught_by_slot[slot] = n
	total_caught += 1
	return n


func get_slot_count(slot: int) -> int:
	return int(caught_by_slot.get(slot, 0))
