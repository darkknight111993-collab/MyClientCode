# @orig_class: CGOGoldenBonusMon
# @c_ref: game_screen_matrix.md (CGOGoldenBonusMon)
# @status: done
class_name GOGoldenBonusMon
extends GONpcObject

var bonus_coin_drop: int = 5


func _init() -> void:
	super._init()
	monster_name = "GoldenBonusMon"
	bonus_coin_drop = 5
