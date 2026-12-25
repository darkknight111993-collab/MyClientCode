# @orig_class: CGONpcMonSeason2Kuo
# @c_ref: ca_part1.c:sub_7D7895 (L812926 ctor -> CGONpcMonSeason2BasicMon::sub_7D74A1), sub_7D78E1 (L812937 dtor -> sub_7D751C)
# @status: partial
class_name GONpcMonSeason2Kuo
extends GONpcMonSeason2BasicMon

const SYNC_OBJECT_TYPE_ID: int = 35 # ca_part2.c:sub_888B94 case 35


# @orig_method: 0x007D7895 CGONpcMonSeason2Kuo::CGONpcMonSeason2Kuo
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
