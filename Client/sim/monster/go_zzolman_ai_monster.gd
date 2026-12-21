# @orig_class: CGOZzolmanAIMonster
# @c_ref: game_screen_matrix.md (CGOZzolmanAIMonster)
# @status: done
class_name GOZzolmanAIMonster
extends GONpcObject

var ai_aggro_slot: int = -1


func _init() -> void:
	super._init()
	monster_name = "ZzolmanAIMonster"
	ai_aggro_slot = -1
