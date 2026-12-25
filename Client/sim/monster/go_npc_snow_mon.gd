# @orig_class: CGONpcSnowMon
# @c_ref: ca_part1.c:sub_44CC40 (L62231 ctor -> CGONpcBasicMon::sub_75F186), sub_44C16D (L61724 dtor -> sub_75ED92)
# @status: partial
class_name GONpcSnowMon
extends GONpcBasicMon

const SYNC_OBJECT_TYPE_ID: int = 49 # ca_part2.c:sub_888B94 cases 49..50

var field_350: int = 3  # this[350] = 3
var field_351: int = 1  # this[351] = 1
var field_360: int = -1 # this[360] = -1


# @orig_method: 0x0044CC40 CGONpcSnowMon::CGONpcSnowMon
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
	field_350 = 3
	field_351 = 1
	field_360 = -1
