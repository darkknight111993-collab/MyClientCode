# @orig_class: CGONpcMonSeason2BasicMon
# @status: done
class_name GONpcMonSeason2BasicMon
extends GONpcObject


# @orig_method: 0x007D74A1 CGONpcMonSeason2BasicMon::CGONpcMonSeason2BasicMon
func _init(p_id: int = 20) -> void:
	super._init(p_id, "MonS2Basic", 2, 2.3, false)
	collide_strategy = BasicMonCollider.new()
	bind_template("MonsterSeason2/BasicMon", -1, [])


# @orig_method: 0x007D751C CGONpcMonSeason2BasicMon::GetWaveScore
func get_wave_score() -> int:
	return 150
