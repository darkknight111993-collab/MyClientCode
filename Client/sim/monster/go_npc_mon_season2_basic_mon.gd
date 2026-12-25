# @orig_class: CGONpcMonSeason2BasicMon
# @c_ref: ca_part1.c:sub_7D74A1 (L812658 ctor -> CGONpcBasicMon::sub_75F186), sub_7D751C (L812677 dtor -> sub_75ED92)
# @status: partial
class_name GONpcMonSeason2BasicMon
extends GONpcBasicMon


# @orig_method: 0x007D74A1 CGONpcMonSeason2BasicMon::CGONpcMonSeason2BasicMon
# NOTE: No standalone MonsterSeason2/BasicMon asset exists on Drive fx/, OT, or strings.txt.
func _init(p_id: int = 20) -> void:
	super._init(p_id)
	monster_name = "MonS2Basic"
	max_hp = 2
	hp = 2
	move_speed = 2.3


# TODO_VERIFY: exact wave score helper (previously mis-anchored to dtor 0x007D751C).
func get_wave_score() -> int:
	return 150
