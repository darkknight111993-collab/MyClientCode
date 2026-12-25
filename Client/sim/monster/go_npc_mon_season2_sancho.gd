# @orig_class: CGONpcMonSeason2Sancho
# @c_ref: ca_part1.c:sub_7D8367 (L813497 ctor -> CGONpcMonSeason2BasicMon::sub_7D74A1), ca_part2.c:sub_888B94 case 41
# @status: partial
class_name GONpcMonSeason2Sancho
extends GONpcMonSeason2BasicMon

const SYNC_OBJECT_TYPE_ID: int = 41 # ca_part2.c:sub_888B94 case 41

var field_356: int = 0 # this[356] = 0


# @orig_method: 0x007D8367 CGONpcMonSeason2Sancho::CGONpcMonSeason2Sancho
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
	field_356 = 0
