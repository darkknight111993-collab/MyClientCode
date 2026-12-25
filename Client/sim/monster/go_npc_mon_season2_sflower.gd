# @orig_class: CGONpcMonSeason2SFlower
# @c_ref: ca_part1.c:sub_7D8204 (L813447 ctor -> CGONpcMonSeason2BasicMon::sub_7D74A1), sub_7D8250 (L813458 dtor -> sub_7D751C)
# @status: partial
class_name GONpcMonSeason2SFlower
extends GONpcMonSeason2BasicMon

const SYNC_OBJECT_TYPE_ID: int = 39 # ca_part2.c:sub_888B94 case 39


# @orig_method: 0x007D8204 CGONpcMonSeason2SFlower::CGONpcMonSeason2SFlower
func _init(p_id: int = SYNC_OBJECT_TYPE_ID) -> void:
	super._init(p_id)
