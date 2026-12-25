# @orig_class: CGONpcSnowBearMon
# @c_ref: ca_part1.c:sub_44B344 (L60911 ctor -> CGONpcAttackMon::sub_75AD93), sub_44AED7 (L60695 dtor -> sub_75BB54)
# @status: partial
class_name GONpcSnowBearMon
extends GONpcAttackMon

const SYNC_OBJECT_TYPE_ID: int = 47 # ca_part2.c:sub_888B94 case 47

var field_378: int = 0  # this[378] = 0
var field_379: int = 0  # this[379] = 0
var field_380: int = 0  # this[380] = 0
var field_381: int = 0  # this[381] = 0
var field_382: int = 0  # this[382] = 0
var field_384: int = -1 # this[384] = -1
var field_385: int = -1 # this[385] = -1


# @orig_method: 0x0044B344 CGONpcSnowBearMon::CGONpcSnowBearMon
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
	field_378 = 0
	field_379 = 0
	field_380 = 0
	field_381 = 0
	field_382 = 0
	field_384 = -1
	field_385 = -1
