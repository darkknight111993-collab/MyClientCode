# @orig_class: CGONpcSealMon
# @c_ref: ca_part1.c:sub_765F86 (L710943 ctor -> CGONpcAttackMon::sub_75AD93), sub_76625F (L711055 dtor -> sub_75BB54)
# @status: partial
class_name GONpcSealMon
extends GONpcAttackMon

const SYNC_OBJECT_TYPE_ID: int = 8 # ca_part2.c:sub_888B94 case 8

var field_378: int = -1 # this[378] = -1
var field_379: int = -1 # this[379] = -1
var field_380: int = -1 # this[380] = -1


# @orig_method: 0x00765F86 CGONpcSealMon::CGONpcSealMon
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
	field_378 = -1
	field_379 = -1
	field_380 = -1
