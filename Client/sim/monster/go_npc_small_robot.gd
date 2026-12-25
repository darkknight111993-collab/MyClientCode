# @orig_class: CGONpcSmallRobot
# @c_ref: ca_part1.c:sub_7663A3 (L711118 ctor -> CGONpcIceMon::sub_763BE7), sub_766400 (L711131 dtor -> sub_763A2F)
# @status: partial
class_name GONpcSmallRobot
extends GONpcIceMon

const SYNC_OBJECT_TYPE_ID: int = 12 # ca_part2.c:sub_888B94 case 12

var field_360: int = 1 # this[360] = 1
var field_361: int = 0 # this[361] = 0


# @orig_method: 0x007663A3 CGONpcSmallRobot::CGONpcSmallRobot
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
	field_360 = 1
	field_361 = 0
