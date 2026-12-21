# @orig_class: CBonusMapSweetCandy
# @c_ref: game_screen_matrix.md (CBonusMapSweetCandy)
# @status: done
class_name BonusMapSweetCandy
extends IPrepareBonusMapComponent

var candy_count: int = 0


func prepare_bonus_map(_map_id: int) -> bool:
	candy_count = 20
	return true
