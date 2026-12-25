# @orig_class: CGONpcMonSeason2Riguner
# @c_ref: ca_part1.c:sub_7D7F36 (L813319 ctor -> CGONpcMonSeason2BasicMon::sub_7D74A1), sub_7D7F89 (L813331 dtor -> sub_7D751C)
# @status: partial
class_name GONpcMonSeason2Riguner
extends GONpcMonSeason2BasicMon

const SYNC_OBJECT_TYPE_ID: int = 38 # ca_part2.c:sub_888B94 case 38

var field_356: int = 0 # this[356] = 0


# @orig_method: 0x007D7F36 CGONpcMonSeason2Riguner::CGONpcMonSeason2Riguner
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
	field_356 = 0
