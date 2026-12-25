# @orig_class: CGONpcMonSeason2MKuo
# @c_ref: ca_part1.c:sub_7D7CE3 (L813160 ctor -> CGONpcMonSeason2BasicMon::sub_7D74A1), sub_7D7D2F (L813171 dtor -> sub_7D751C)
# @status: partial
class_name GONpcMonSeason2MKuo
extends GONpcMonSeason2BasicMon

const SYNC_OBJECT_TYPE_ID: int = 36 # ca_part2.c:sub_888B94 case 36


# @orig_method: 0x007D7CE3 CGONpcMonSeason2MKuo::CGONpcMonSeason2MKuo
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
