# @orig_class: CGONpcPudadakMon
# @c_ref: ca_part1.c:sub_765411 (L710275 ctor -> CGONpcBasicMon::sub_75F186), sub_765475 (L710289 dtor -> sub_75ED92)
# @status: partial
class_name GONpcPudadakMon
extends GONpcBasicMon

const SYNC_OBJECT_TYPE_ID: int = 7 # ca_part2.c:sub_888B94 case 7

var field_350: int = 0   # this[350] = 0
var field_351: int = -1  # this[351] = -1
var field_352: int = 166 # this[352] = 166


# @orig_method: 0x00765411 CGONpcPudadakMon::CGONpcPudadakMon
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
	field_350 = 0
	field_351 = -1
	field_352 = 166
