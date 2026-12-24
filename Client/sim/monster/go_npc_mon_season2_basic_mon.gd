# @orig_class: CGONpcMonSeason2BasicMon
# @status: done
class_name GONpcMonSeason2BasicMon
extends GONpcBasicMon


# @orig_method: 0x007D74A1 CGONpcMonSeason2BasicMon::CGONpcMonSeason2BasicMon
func _init(p_id: int = 20) -> void:
	super._init(p_id)
	monster_name = "MonS2Basic"
	max_hp = 2
	hp = 2
	move_speed = 2.3
	bind_template("MonsterSeason2/BasicMon", -1, [])


# @orig_method: 0x007D751C CGONpcMonSeason2BasicMon::GetWaveScore
func get_wave_score() -> int:
	return 150
