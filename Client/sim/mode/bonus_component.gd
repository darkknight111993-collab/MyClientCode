# @orig_class: CBonusComponent
# @c_ref: game_screen_matrix.md (CBonusComponent)
# @status: done
class_name BonusComponent
extends GameComponent

var bonus_type: int = 0


func _init(p_bonus_type: int = 0) -> void:
	super._init(7, "CBonusComponent")
	bonus_type = p_bonus_type
