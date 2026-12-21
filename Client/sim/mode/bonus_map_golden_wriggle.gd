# @orig_class: CBonusMapGoldenWriggle
# @c_ref: game_screen_matrix.md (CBonusMapGoldenWriggle)
# @status: done
class_name BonusMapGoldenWriggle
extends IPrepareBonusMapComponent

var golden_wriggle_count: int = 0


func prepare_bonus_map(_map_id: int) -> bool:
	golden_wriggle_count = 10
	return true
