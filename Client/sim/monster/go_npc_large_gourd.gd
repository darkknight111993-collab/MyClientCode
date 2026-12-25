# @orig_class: CGONpcLargeGourd
# @c_ref: ca_part1.c:sub_764174 (L709166 ctor -> CGONpcAttackMon::sub_75AD93), sub_7641C0 (L709177 dtor -> sub_75BB54)
# @status: partial
class_name GONpcLargeGourd
extends GONpcAttackMon

const SYNC_OBJECT_TYPE_ID: int = 31 # ca_part2.c:sub_888B94 case 31


# @orig_method: 0x00764174 CGONpcLargeGourd::CGONpcLargeGourd
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
