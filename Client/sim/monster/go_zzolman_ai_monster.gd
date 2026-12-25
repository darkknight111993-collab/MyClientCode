# @orig_class: CGOZzolmanAIMonster
# @c_ref: ca_part1.c:sub_7BC0A4 (L787483 ctor -> CGOAINpcBasicMon::sub_75A420)
# @status: partial
class_name GOZzolmanAIMonster
extends GOAINpcBasicMon

var ai_aggro_slot: int = -1


# @orig_method: 0x007BC0A4 CGOZzolmanAIMonster::CGOZzolmanAIMonster
func _init(p_id: int = 0) -> void:
	super._init(p_id)
	monster_name = "ZzolmanAIMonster"
	ai_aggro_slot = -1
