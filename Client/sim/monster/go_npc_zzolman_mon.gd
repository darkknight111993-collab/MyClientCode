# @orig_class: CGONpcZzolmanMon
# @c_ref: ca_part1.c:sub_7695A7 (L713871 ctor -> CGONpcBasicMon::sub_75F186), sub_769451 (L713791 dtor -> sub_75ED92)
# @status: partial
class_name GONpcZzolmanMon
extends GONpcBasicMon

const SYNC_OBJECT_TYPE_ID: int = 33 # ca_part2.c:sub_888B94 case 33

var field_350: int = 3   # this[350] = 3
var field_351: int = 1   # this[351] = 1
var field_355: int = 0   # this[355] = 0
var field_356: int = 0   # this[356] = 0
var field_357: int = 133 # this[357] = 133
var field_358: int = 33  # this[358] = 33


# @orig_method: 0x007695A7 CGONpcZzolmanMon::CGONpcZzolmanMon
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
	field_350 = 3
	field_351 = 1
	field_355 = 0
	field_356 = 0
	field_357 = 133
	field_358 = 33
