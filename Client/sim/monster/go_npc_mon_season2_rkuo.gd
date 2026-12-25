# @orig_class: CGONpcMonSeason2RKuo
# @c_ref: ca_part1.c:sub_7D7ABC (L813043 ctor -> CGONpcMonSeason2BasicMon::sub_7D74A1), sub_7D7B08 (L813054 dtor -> sub_7D751C)
# @status: partial
class_name GONpcMonSeason2RKuo
extends GONpcMonSeason2BasicMon

const SYNC_OBJECT_TYPE_ID: int = 37 # ca_part2.c:sub_888B94 case 37


# @orig_method: 0x007D7ABC CGONpcMonSeason2RKuo::CGONpcMonSeason2RKuo
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
