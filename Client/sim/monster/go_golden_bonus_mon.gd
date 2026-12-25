# @orig_class: CGOGoldenBonusMon
# @c_ref: ca_part1.c:sub_48B0BB (L112200 ctor -> CGONpcBasicMon::sub_75F186), sub_48AF5B (L112155 dtor -> sub_75ED92)
# @status: partial
class_name GOGoldenBonusMon
extends GONpcBasicMon

var bonus_coin_drop: int = 5


# @orig_method: 0x0048B0BB CGOGoldenBonusMon::CGOGoldenBonusMon
func _init(p_id: int = 0) -> void:
	super._init(p_id)
	monster_name = "GoldenBonusMon"
	bonus_coin_drop = 5
