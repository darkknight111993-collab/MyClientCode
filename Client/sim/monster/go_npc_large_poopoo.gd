# @orig_class: CGONpcLargePooPoo
# @c_ref: ca_part1.c:sub_7642CA (L709261 ctor -> CGONpcBasicMon::sub_75F186), sub_764337 (L709276 dtor -> sub_75ED92)
# @status: partial
class_name GONpcLargePooPoo
extends GONpcBasicMon

const SYNC_OBJECT_TYPE_ID: int = 32 # ca_part2.c:sub_888B94 case 32

var field_350: int = 1   # this[350] = 1
var field_351: int = 500 # this[351] = 500
var field_353: int = 0   # this[353] = 0


# @orig_method: 0x007642CA CGONpcLargePooPoo::CGONpcLargePooPoo
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
	field_350 = 1
	field_351 = 500
	field_353 = 0
