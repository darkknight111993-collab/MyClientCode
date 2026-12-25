# @orig_class: CGONpcStarFishMon
# @c_ref: ca_part1.c:sub_767938 (L712384 ctor -> CGONpcBasicMon::sub_75F186), sub_766EC8 (L711820 dtor -> sub_75ED92)
# @status: partial
class_name GONpcStarFishMon
extends GONpcBasicMon

const SYNC_OBJECT_TYPE_ID: int = 19 # ca_part2.c:sub_888B94 cases 19/28/34

var field_350: int = 3  # this[350] = 3
var field_351: int = 1  # this[351] = 1
var field_359: int = -1 # this[359] = -1


# @orig_method: 0x00767938 CGONpcStarFishMon::CGONpcStarFishMon
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
	field_350 = 3
	field_351 = 1
	field_359 = -1
