# @orig_class: CGONpcMonSeason2Monkey
# @c_ref: ca_part1.c:sub_7D86A1 (L813653 ctor -> CGONpcMonSeason2BasicMon::sub_7D74A1), sub_7D86ED (L813664 dtor -> sub_7D751C)
# @status: partial
class_name GONpcMonSeason2Monkey
extends GONpcMonSeason2BasicMon

const SYNC_OBJECT_TYPE_ID: int = 42 # ca_part2.c:sub_888B94 case 42


# @orig_method: 0x007D86A1 CGONpcMonSeason2Monkey::CGONpcMonSeason2Monkey
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
