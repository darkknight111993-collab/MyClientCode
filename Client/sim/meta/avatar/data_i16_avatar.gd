# @orig_class: CDataI16Avatar
# @status: done
class_name DataI16Avatar
extends RefCounted

const SLOT_COUNT: int = 13

var char_id: int = 0
var part_ids: PackedInt32Array = PackedInt32Array()


# @orig_method: 0x008D8D56 CDataI16Avatar::CDataI16Avatar
func _init(p_char_id: int = 0) -> void:
	char_id = p_char_id
	part_ids = PackedInt32Array()
	part_ids.resize(SLOT_COUNT)
	part_ids.fill(-1)


# @orig_method: 0x014D3156 CDataI16Avatar::SetPart
func set_part(slot: int, item_id: int) -> void:
	if slot >= 0 and slot < SLOT_COUNT:
		part_ids[slot] = item_id


func get_part(slot: int) -> int:
	if slot < 0 or slot >= SLOT_COUNT:
		return -1
	return part_ids[slot]


func count_equipped_parts() -> int:
	var n: int = 0
	for id: int in part_ids:
		if id >= 0:
			n += 1
	return n
